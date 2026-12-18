import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/money/money.dart';
import '../../financial_engine/domain/financial_transaction_record.dart';
import '../../financial_engine/execution/financial_execution_summary.dart';
import '../../financial_engine/execution/operation_execution_envelope.dart';
import '../../financial_engine/idempotency/idempotency_guard.dart';
import '../../financial_engine/idempotency/operation_identity_key.dart';
import '../../financial_engine/mutations/create_transaction_mutation.dart';
import '../../financial_engine/mutations/journal_entry_mutation.dart';
import '../../financial_engine/operations/operation_kind.dart';
import '../../financial_engine/operations/operation_namespace.dart';
import '../../financial_engine/planning/entry_line.dart';
import '../../financial_engine/planning/financial_execution_plan.dart';
import '../../financial_engine/results/operation_result.dart';
import 'drift_idempotency_store.dart';
import 'drift_persistence_mappers.dart';
import 'drift_time_zone_resolver.dart';
import 'wafferly_database.dart';

/// `fingerprint_version` / `result_version` of every Drift receipt written by
/// this coordinator (Owner decision D9).
const int driftFingerprintVersion = 1;
const int driftResultVersion = 1;

/// Raised for an operation kind the Drift path does not support. Raised
/// before any write.
final class DriftOperationNotYetSupportedException implements Exception {
  final OperationKind kind;

  const DriftOperationNotYetSupportedException(this.kind);

  @override
  String toString() =>
      'DriftOperationNotYetSupportedException: ${kind.wireName} is not yet '
      'supported on the Drift path.';
}

/// What the account-opening service expects the one Opening Balance it is
/// about to run to contain (Step 4b R4). The coordinator validates the plan
/// against it, so the persisted Opening Balance matches the opened Account,
/// amount, currency, nature and instant exactly.
final class DriftOpeningBalanceExpectation {
  final String bookId;
  final String operationId;
  final String accountId;
  final Money amount;
  final String currencyCode;
  final String natureCode;
  final DateTime occurredAtUtc;

  DriftOpeningBalanceExpectation({
    required this.bookId,
    required this.operationId,
    required this.accountId,
    required this.amount,
    required this.currencyCode,
    required this.natureCode,
    required this.occurredAtUtc,
  }) {
    if (!occurredAtUtc.isUtc) {
      throw ArgumentError.value(occurredAtUtc, 'occurredAtUtc', 'must be UTC');
    }
  }
}

/// Opening Balance expectations registered by the account-opening service
/// for the duration of one `openAccount` call. Without a registered
/// expectation the coordinator refuses an Opening Balance (Owner decision D4:
/// only at Account creation).
final class DriftOpeningBalanceExpectations {
  DriftOpeningBalanceExpectations();

  final Map<String, DriftOpeningBalanceExpectation> _byOperation = {};

  static String _key(String bookId, String operationId) =>
      jsonEncode([bookId, operationId]);

  void register(DriftOpeningBalanceExpectation expectation) {
    final key = _key(expectation.bookId, expectation.operationId);
    if (_byOperation.containsKey(key)) {
      throw StateError('An Opening Balance expectation is already registered.');
    }
    _byOperation[key] = expectation;
  }

  void remove(DriftOpeningBalanceExpectation expectation) {
    final key = _key(expectation.bookId, expectation.operationId);
    if (identical(_byOperation[key], expectation)) _byOperation.remove(key);
  }

  DriftOpeningBalanceExpectation? lookup(String bookId, String operationId) =>
      _byOperation[_key(bookId, operationId)];
}

/// Drift-specific, FK-safe transactional coordinator (Owner decisions D3,
/// D10). Writes the Receipt, the financial rows and the result mapping of one
/// D-13 operation inside ONE SQLite transaction (a savepoint when it runs
/// inside the account-opening service's transaction). It does not iterate the
/// Planner's mutation list in order (Journal before Transaction would violate
/// the FKs); the shared Hive Planner/executor order is unchanged.
///
/// Rollback is owned by SQLite: nothing registers compensating callbacks, and
/// every failure escapes the transaction callback so the whole transaction,
/// including the Receipt, is rolled back.
final class DriftOperationPersistenceCoordinator {
  DriftOperationPersistenceCoordinator({
    required WafferlyDatabase database,
    required BookTimeZoneResolver timeZoneResolver,
    required DateTime Function() utcClock,
    required DriftIdempotencyStore committedResults,
    required DriftOpeningBalanceExpectations openingBalanceExpectations,
    DriftLedgerAccountResolver ledgerAccountResolver =
        const DriftLedgerAccountResolver(),
  }) : _db = database,
       _timeZones = timeZoneResolver,
       _utcClock = utcClock,
       _committed = committedResults,
       _expectations = openingBalanceExpectations,
       _ledgerAccounts = ledgerAccountResolver;

  final WafferlyDatabase _db;
  final BookTimeZoneResolver _timeZones;
  final DateTime Function() _utcClock;
  final DriftIdempotencyStore _committed;
  final DriftOpeningBalanceExpectations _expectations;
  final DriftLedgerAccountResolver _ledgerAccounts;

  /// Persists [plan] for [envelope]; returns the created transaction ids in
  /// result-ordinal order.
  Future<List<String>> persist(
    FinancialExecutionPlan plan,
    OperationExecutionEnvelope envelope,
  ) async {
    final isExpense =
        envelope.kind == OperationKind.expense &&
        envelope.namespace == OperationNamespace.expense;
    final isOpeningBalance =
        envelope.kind == OperationKind.openingBalance &&
        envelope.namespace == OperationNamespace.openingBalance;
    if (!isExpense && !isOpeningBalance) {
      throw DriftOperationNotYetSupportedException(envelope.kind);
    }
    final (journal, transaction) = _planShape(plan);
    final record = transaction.record;
    final expectedType = isExpense ? 'expense' : 'initial_balance';
    if (record.type != expectedType) {
      throw DriftPersistenceException('unexpected_transaction_type', record.type);
    }

    final createdAt = _utcClock();
    if (!createdAt.isUtc) {
      throw const DriftPersistenceException('clock_not_utc');
    }
    final bookId = envelope.scope.bookId;
    final identityKey = OperationIdentityKey(
      bookId: bookId,
      namespace: envelope.namespace,
      operationId: envelope.operationId,
    ).encode();

    return _db.transaction(() async {
      // ---- 0. The D-2 key may have been committed by another Engine
      // instance after this Engine's Guard lookup. Re-read and validate the
      // stored state: a matching request replays it, anything else is a
      // conflict or an integrity failure. Never a constraint error, never a
      // second write, never completion of partial data.
      final committed = await _committedResult(identityKey, envelope);
      if (committed != null) return committed;

      // ---- 1. Preparation: reads and validation only. Every typed failure
      // (unsupported time zone, excess precision, plan semantics, unresolved
      // Ledger Account, unknown source, missing account opening) is raised
      // here, before the first write.
      final book = await _db
          .customSelect(
            'SELECT time_zone_id FROM books WHERE book_id = ?',
            variables: [Variable<String>(bookId)],
          )
          .getSingleOrNull();
      if (book == null) {
        throw DriftPersistenceException('book_not_found', bookId);
      }
      final timeZoneId = book.read<String>('time_zone_id');
      final occurredAtUtc = record.occurredAt.toUtc();
      final localDate = _timeZones.localDateOf(occurredAtUtc, timeZoneId);
      final currency = await _db
          .customSelect(
            'SELECT minor_unit_scale FROM currencies WHERE code = ?',
            variables: [Variable<String>(record.currencyCode)],
          )
          .getSingleOrNull();
      if (currency == null) {
        throw DriftPersistenceException(
          'currency_not_found',
          record.currencyCode,
        );
      }
      final scale = currency.read<int>('minor_unit_scale');
      final amountMinor = MinorUnits.fromMoney(record.amount, scale);
      final sourceCode = TransactionSourceCodes.toCode(record.source);

      final _Prepared prepared = isExpense
          ? await _prepareExpense(journal, record, bookId, scale)
          : await _prepareOpeningBalance(
              journal,
              record,
              envelope,
              scale,
              occurredAtUtc,
            );

      // ---- 2. Writes, in FK/trigger-safe order.
      final namespace = envelope.namespace.wireName;
      final operationId = envelope.operationId;
      final principalId = envelope.scope.initiatedByPrincipalId;
      final createdAtUtc = createdAt.toIso8601String();
      final occurredAtText = occurredAtUtc.toIso8601String();
      final journalId = journal.journalEntryId;

      // Receipt (root of the D-2 identity; required by the Transaction FK).
      await _db.customStatement(
        'INSERT INTO financial_idempotency_receipts(book_id, '
        'operation_namespace, operation_id, fingerprint_version, '
        'request_fingerprint, initiated_by_principal_id, result_version, '
        'created_at_utc) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [
          bookId,
          namespace,
          operationId,
          driftFingerprintVersion,
          envelope.requestFingerprint,
          principalId,
          driftResultVersion,
          createdAtUtc,
        ],
      );
      // Draft Transaction. An Opening Balance is normalized to the schema's
      // initial_balance shape: from/to/category/subcategory NULL; the Account
      // identity lives in opening_balance_details.
      await _db.customStatement(
        'INSERT INTO transactions(book_id, transaction_id, '
        'operation_namespace, operation_id, transaction_type, source_code, '
        'from_account_id, to_account_id, amount_minor, currency_code, '
        'category_id, subcategory_id, payment_method, note, is_exceptional, '
        'actor_member_id, initiated_by_principal_id, commitment_id, '
        'schedule_rule_id, occurrence_id, occurred_at_utc, local_date, '
        'time_zone_id, created_at_utc) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, '
        '?, ?, ?, ?)',
        [
          bookId,
          record.transactionId,
          namespace,
          operationId,
          record.type,
          sourceCode,
          isExpense ? record.fromAccountId : null,
          isExpense ? record.toAccountId : null,
          amountMinor,
          record.currencyCode,
          isExpense ? record.categoryId : null,
          isExpense ? record.subCategoryId : null,
          record.paymentMethod,
          record.note,
          record.isExceptional ? 1 : 0,
          record.actorMemberId,
          principalId,
          record.commitmentId,
          record.scheduleRuleId,
          record.occurrenceId,
          occurredAtText,
          localDate,
          timeZoneId,
          createdAtUtc,
        ],
      );
      // Opening Balance details (needed by the details guard, Journal
      // validation and the result guards).
      final openingAccountId = prepared.openingBalanceAccountId;
      if (openingAccountId != null) {
        await _db.customStatement(
          'INSERT INTO opening_balance_details(book_id, transaction_id, '
          'account_id, amount_minor, currency_code, effective_at_utc, '
          'local_date, time_zone_id) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
          [
            bookId,
            record.transactionId,
            openingAccountId,
            amountMinor,
            record.currencyCode,
            occurredAtText,
            localDate,
            timeZoneId,
          ],
        );
      }
      // Draft primary Journal.
      await _db.customStatement(
        'INSERT INTO journals(book_id, journal_id, transaction_id, '
        'journal_role, occurred_at_utc, local_date, time_zone_id, '
        "created_at_utc) VALUES (?, ?, ?, 'primary', ?, ?, ?, ?)",
        [
          bookId,
          journalId,
          record.transactionId,
          occurredAtText,
          localDate,
          timeZoneId,
          createdAtUtc,
        ],
      );
      // Ledger Entries (draft Journal only).
      for (final entry in prepared.entries) {
        await _db.customStatement(
          'INSERT INTO ledger_entries(book_id, journal_id, entry_id, '
          'line_number, ledger_account_id, entry_side, amount_minor, '
          'currency_code, occurred_at_utc, local_date, time_zone_id) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [
            bookId,
            journalId,
            '$journalId:${entry.lineNumber}',
            entry.lineNumber,
            entry.ledgerAccountId,
            entry.side,
            entry.amountMinor,
            record.currencyCode,
            occurredAtText,
            localDate,
            timeZoneId,
          ],
        );
      }
      // Post the Journal (journal_posting_validation).
      await _db.customStatement(
        "UPDATE journals SET status = 'posted' "
        'WHERE book_id = ? AND journal_id = ?',
        [bookId, journalId],
      );
      // Post the Transaction (requires the posted primary Journal).
      await _db.customStatement(
        "UPDATE transactions SET posting_state = 'posted' "
        'WHERE book_id = ? AND transaction_id = ?',
        [bookId, record.transactionId],
      );
      // Result mapping, ordinal 1 (requires the posted Transaction and, for
      // an Opening Balance, its positive Tracking Start).
      await _db.customStatement(
        'INSERT INTO idempotency_transactions(book_id, operation_namespace, '
        'operation_id, ordinal, transaction_id) VALUES (?, ?, ?, 1, ?)',
        [bookId, namespace, operationId, record.transactionId],
      );
      return <String>[record.transactionId];
    });
  }

  /// The committed result of [identityKey] when it matches this request,
  /// `null` when nothing is committed. Another Principal or payload is an
  /// [IdempotencyConflictException]; incomplete state is a
  /// `DriftIdempotencyIntegrityException`.
  Future<List<String>?> _committedResult(
    String identityKey,
    OperationExecutionEnvelope envelope,
  ) async {
    final stored = await _committed.findRecord(identityKey);
    if (stored == null) return null;
    final requested = ScopedRequestIdentity(
      principalId: envelope.scope.initiatedByPrincipalId,
      requestFingerprint: envelope.requestFingerprint,
    ).encode();
    if (stored.requestFingerprint != requested) {
      throw IdempotencyConflictException(
        key: identityKey,
        message: 'The key was already committed for a different request.',
      );
    }
    return List<String>.unmodifiable(
      (stored.result as OperationSucceeded).summary.createdTransactionIds,
    );
  }

  /// Expense semantics (R4): debit the Book's Expense Ledger Account and
  /// credit the source Account, both for the Transaction amount.
  Future<_Prepared> _prepareExpense(
    JournalEntryMutation journal,
    FinancialTransactionRecord record,
    String bookId,
    int scale,
  ) async {
    final sourceAccountId = record.fromAccountId;
    if (sourceAccountId == null ||
        record.toAccountId != null ||
        record.categoryId == null) {
      throw const DriftPersistenceException(
        'expense_plan_semantics',
        'transaction accounts/category',
      );
    }
    final lines = journal.lines;
    final debit = _singleLine(lines, driftExpenseAccountSymbol);
    final credit = _singleLine(lines, sourceAccountId);
    if (lines.length != 2 ||
        debit == null ||
        credit == null ||
        !_isOneSided(debit, debitSide: true, amount: record.amount) ||
        !_isOneSided(credit, debitSide: false, amount: record.amount)) {
      throw const DriftPersistenceException(
        'expense_plan_semantics',
        'journal lines',
      );
    }
    return _Prepared(
      entries: await _entries(lines, bookId, record.currencyCode, scale),
    );
  }

  /// Opening Balance semantics (R4) and the D4 precondition: only inside the
  /// account-opening service's transaction, for its registered expectation
  /// and its positive Tracking Start.
  Future<_Prepared> _prepareOpeningBalance(
    JournalEntryMutation journal,
    FinancialTransactionRecord record,
    OperationExecutionEnvelope envelope,
    int scale,
    DateTime occurredAtUtc,
  ) async {
    final bookId = envelope.scope.bookId;
    final expectation = _expectations.lookup(bookId, envelope.operationId);
    if (expectation == null) {
      throw const DriftPersistenceException(
        'opening_balance_requires_account_opening',
      );
    }
    final accountId = expectation.accountId;
    final trackingStart = await _db
        .customSelect(
          'SELECT 1 FROM tracking_starts WHERE book_id = ? AND account_id = ? '
          "AND opening_state_code = 'positive_confirmed' "
          "AND opening_balance_operation_namespace = 'opening_balance' "
          'AND opening_balance_operation_id = ? '
          'AND opening_balance_result_ordinal = 1',
          variables: [
            Variable<String>(bookId),
            Variable<String>(accountId),
            Variable<String>(envelope.operationId),
          ],
        )
        .getSingleOrNull();
    if (trackingStart == null) {
      throw const DriftPersistenceException(
        'opening_balance_requires_account_opening',
        'no positive Tracking Start for this operation',
      );
    }

    final account = await _db
        .customSelect(
          'SELECT a.nature_code, a.currency_code, la.chart_account_id, '
          'la.linked_account_id, la.linked_account_nature, '
          'la.currency_code AS ledger_currency_code '
          'FROM accounts a JOIN ledger_accounts la '
          'ON la.book_id = a.book_id '
          'AND la.ledger_account_id = a.ledger_account_id '
          'WHERE a.book_id = ? AND a.account_id = ?',
          variables: [Variable<String>(bookId), Variable<String>(accountId)],
        )
        .getSingleOrNull();
    final nature = account?.read<String>('nature_code');
    if (account == null ||
        nature != expectation.natureCode ||
        account.read<String>('currency_code') != expectation.currencyCode ||
        account.read<String>('ledger_currency_code') !=
            expectation.currencyCode ||
        account.read<String?>('linked_account_id') != accountId ||
        account.read<String?>('linked_account_nature') != nature ||
        account.read<String>('chart_account_id') !=
            (nature == 'asset' ? 'account_asset' : 'account_liability')) {
      throw const DriftPersistenceException(
        'opening_balance_plan_semantics',
        'account identity',
      );
    }

    final isAsset = nature == 'asset';
    // 'initial_balance' is the shared Planner's category marker for Opening
    // Balance plans. It is stored as NULL by design: the schema CHECK requires
    // a NULL category on initial_balance rows. Any other category is rejected
    // here rather than silently dropped.
    final category = record.categoryId;
    if (record.amount != expectation.amount ||
        record.currencyCode != expectation.currencyCode ||
        occurredAtUtc != expectation.occurredAtUtc ||
        (category != null && category != 'initial_balance') ||
        record.subCategoryId != null ||
        record.source != 'account_creation' ||
        (isAsset
            ? (record.toAccountId != accountId || record.fromAccountId != null)
            : (record.fromAccountId != accountId ||
                  record.toAccountId != null))) {
      throw const DriftPersistenceException(
        'opening_balance_plan_semantics',
        'transaction record',
      );
    }

    // Asset: debit the Account, credit Opening Balance Equity.
    // Liability: debit Opening Balance Equity, credit the Account.
    final lines = journal.lines;
    final accountLine = _singleLine(lines, accountId);
    final equityLine = _singleLine(lines, driftOpeningBalanceEquitySymbol);
    if (lines.length != 2 ||
        accountLine == null ||
        equityLine == null ||
        !_isOneSided(accountLine, debitSide: isAsset, amount: record.amount) ||
        !_isOneSided(equityLine, debitSide: !isAsset, amount: record.amount)) {
      throw const DriftPersistenceException(
        'opening_balance_plan_semantics',
        'journal lines',
      );
    }
    return _Prepared(
      entries: await _entries(lines, bookId, record.currencyCode, scale),
      openingBalanceAccountId: accountId,
    );
  }

  static EntryLine? _singleLine(List<EntryLine> lines, String accountId) {
    final matches = lines.where((line) => line.accountId == accountId);
    return matches.length == 1 ? matches.single : null;
  }

  static bool _isOneSided(
    EntryLine line, {
    required bool debitSide,
    required Money amount,
  }) => debitSide
      ? line.debit == amount && line.credit == Money.zero
      : line.credit == amount && line.debit == Money.zero;

  Future<List<_EntryRow>> _entries(
    List<EntryLine> lines,
    String bookId,
    String currencyCode,
    int scale,
  ) async {
    final entries = <_EntryRow>[];
    var lineNumber = 0;
    for (final line in lines) {
      lineNumber++;
      final isDebit = line.debit.isPositive;
      entries.add(
        _EntryRow(
          lineNumber: lineNumber,
          side: isDebit ? 'debit' : 'credit',
          amountMinor: MinorUnits.fromMoney(
            isDebit ? line.debit : line.credit,
            scale,
          ),
          ledgerAccountId: await _ledgerAccounts.resolve(
            _db,
            bookId: bookId,
            currencyCode: currencyCode,
            accountId: line.accountId,
          ),
        ),
      );
    }
    return entries;
  }

  /// The Drift path accepts exactly the current Expense / Opening Balance
  /// plan shape: `[JournalEntryMutation, CreateTransactionMutation]`.
  (JournalEntryMutation, CreateTransactionMutation) _planShape(
    FinancialExecutionPlan plan,
  ) {
    final mutations = plan.mutations;
    if (mutations.length == 2 &&
        mutations[0] is JournalEntryMutation &&
        mutations[1] is CreateTransactionMutation) {
      return (
        mutations[0] as JournalEntryMutation,
        mutations[1] as CreateTransactionMutation,
      );
    }
    throw DriftPersistenceException(
      'unexpected_plan_shape',
      mutations.map((m) => m.runtimeType).join(','),
    );
  }
}

final class _Prepared {
  final List<_EntryRow> entries;

  /// Set only for an Opening Balance: the Account its details identify.
  final String? openingBalanceAccountId;

  const _Prepared({required this.entries, this.openingBalanceAccountId});
}

final class _EntryRow {
  final int lineNumber;
  final String side;
  final int amountMinor;
  final String ledgerAccountId;

  const _EntryRow({
    required this.lineNumber,
    required this.side,
    required this.amountMinor,
    required this.ledgerAccountId,
  });
}

/// Scoped executor of the Drift path. It only accepts a plan together with
/// its envelope; an unscoped call fails closed.
final class DriftFinancialExecutor implements ScopedFinancialExecutor {
  const DriftFinancialExecutor(this._coordinator);

  final DriftOperationPersistenceCoordinator _coordinator;

  @override
  Future<OperationResult> execute(FinancialExecutionPlan plan) async =>
      OperationFailed(
        error: StateError(
          'The Drift executor requires an OperationExecutionEnvelope.',
        ),
      );

  @override
  Future<OperationResult> executeScoped(
    FinancialExecutionPlan plan,
    OperationExecutionEnvelope envelope,
  ) async {
    try {
      final transactionIds = await _coordinator.persist(plan, envelope);
      return OperationSucceeded(
        summary: FinancialExecutionSummary(
          createdTransactionIds: List.unmodifiable(transactionIds),
          balanceChanges: const {},
          createdMutationIds: const [],
        ),
      );
    } catch (error) {
      return OperationFailed(error: error);
    }
  }
}
