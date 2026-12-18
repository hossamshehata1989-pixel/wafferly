import 'package:drift/drift.dart';

import '../../financial_engine/execution/financial_execution_summary.dart';
import '../../financial_engine/execution/operation_execution_envelope.dart';
import '../../financial_engine/mutations/create_transaction_mutation.dart';
import '../../financial_engine/mutations/journal_entry_mutation.dart';
import '../../financial_engine/operations/operation_kind.dart';
import '../../financial_engine/operations/operation_namespace.dart';
import '../../financial_engine/planning/financial_execution_plan.dart';
import '../../financial_engine/results/operation_result.dart';
import 'drift_persistence_mappers.dart';
import 'drift_time_zone_resolver.dart';
import 'wafferly_database.dart';

/// `fingerprint_version` / `result_version` of every Drift receipt written by
/// this coordinator (Owner decision D9).
const int driftFingerprintVersion = 1;
const int driftResultVersion = 1;

/// Raised for an operation kind the Drift path does not support yet (4a:
/// Expense only). Raised before any write.
final class DriftOperationNotYetSupportedException implements Exception {
  final OperationKind kind;

  const DriftOperationNotYetSupportedException(this.kind);

  @override
  String toString() =>
      'DriftOperationNotYetSupportedException: ${kind.wireName} is not yet '
      'supported on the Drift path.';
}

/// Drift-specific, FK-safe transactional coordinator (Owner decisions D3,
/// D10). Writes the Receipt, the financial rows and the result mapping of one
/// D-13 operation inside ONE SQLite transaction. It does not iterate the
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
    DriftLedgerAccountResolver ledgerAccountResolver =
        const DriftLedgerAccountResolver(),
  }) : _db = database,
       _timeZones = timeZoneResolver,
       _utcClock = utcClock,
       _ledgerAccounts = ledgerAccountResolver;

  final WafferlyDatabase _db;
  final BookTimeZoneResolver _timeZones;
  final DateTime Function() _utcClock;
  final DriftLedgerAccountResolver _ledgerAccounts;

  /// Persists [plan] for [envelope]; returns the created transaction ids in
  /// result-ordinal order.
  Future<List<String>> persist(
    FinancialExecutionPlan plan,
    OperationExecutionEnvelope envelope,
  ) async {
    if (envelope.kind != OperationKind.expense ||
        envelope.namespace != OperationNamespace.expense) {
      throw DriftOperationNotYetSupportedException(envelope.kind);
    }
    final (journal, transaction) = _expenseShape(plan);
    final record = transaction.record;
    if (record.type != 'expense') {
      throw DriftPersistenceException('unexpected_transaction_type', record.type);
    }

    final createdAt = _utcClock();
    if (!createdAt.isUtc) {
      throw const DriftPersistenceException('clock_not_utc');
    }
    final createdAtUtc = createdAt.toIso8601String();
    final occurredAtUtc = record.occurredAt.toUtc().toIso8601String();
    final bookId = envelope.scope.bookId;
    final principalId = envelope.scope.initiatedByPrincipalId;
    final namespace = envelope.namespace.wireName;
    final operationId = envelope.operationId;
    final journalId = journal.journalEntryId;

    return _db.transaction(() async {
      // ---- Preparation: reads and validation only. Every typed failure
      // (unsupported time zone, excess precision, unresolved Ledger Account,
      // unknown source) is raised here, before the first write.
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
      final localDate = _timeZones.localDateOf(
        record.occurredAt.toUtc(),
        timeZoneId,
      );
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

      final entries = <_EntryRow>[];
      var lineNumber = 0;
      for (final line in journal.lines) {
        lineNumber++;
        final isDebit = line.debit.isPositive;
        if (isDebit == line.credit.isPositive) {
          throw const DriftPersistenceException('entry_line_not_one_sided');
        }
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
              currencyCode: record.currencyCode,
              accountId: line.accountId,
            ),
          ),
        );
      }

      // ---- Writes, in FK/trigger-safe order.
      // 1. Receipt (root of the D-2 identity; required by the Transaction FK).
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
      // 2. Draft Transaction.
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
          record.fromAccountId,
          record.toAccountId,
          amountMinor,
          record.currencyCode,
          record.categoryId,
          record.subCategoryId,
          record.paymentMethod,
          record.note,
          record.isExceptional ? 1 : 0,
          record.actorMemberId,
          principalId,
          record.commitmentId,
          record.scheduleRuleId,
          record.occurrenceId,
          occurredAtUtc,
          localDate,
          timeZoneId,
          createdAtUtc,
        ],
      );
      // 3. Draft primary Journal.
      await _db.customStatement(
        'INSERT INTO journals(book_id, journal_id, transaction_id, '
        'journal_role, occurred_at_utc, local_date, time_zone_id, '
        "created_at_utc) VALUES (?, ?, ?, 'primary', ?, ?, ?, ?)",
        [
          bookId,
          journalId,
          record.transactionId,
          occurredAtUtc,
          localDate,
          timeZoneId,
          createdAtUtc,
        ],
      );
      // 4. Ledger Entries (draft Journal only).
      for (final entry in entries) {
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
            occurredAtUtc,
            localDate,
            timeZoneId,
          ],
        );
      }
      // 5. Post the Journal (journal_posting_validation).
      await _db.customStatement(
        "UPDATE journals SET status = 'posted' "
        'WHERE book_id = ? AND journal_id = ?',
        [bookId, journalId],
      );
      // 6. Post the Transaction (requires the posted primary Journal).
      await _db.customStatement(
        "UPDATE transactions SET posting_state = 'posted' "
        'WHERE book_id = ? AND transaction_id = ?',
        [bookId, record.transactionId],
      );
      // 7. Result mapping, ordinal 1 (requires the posted Transaction).
      await _db.customStatement(
        'INSERT INTO idempotency_transactions(book_id, operation_namespace, '
        'operation_id, ordinal, transaction_id) VALUES (?, ?, ?, 1, ?)',
        [bookId, namespace, operationId, record.transactionId],
      );
      return <String>[record.transactionId];
    });
  }

  /// 4a accepts exactly the current Expense plan shape:
  /// `[JournalEntryMutation, CreateTransactionMutation]`.
  (JournalEntryMutation, CreateTransactionMutation) _expenseShape(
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
