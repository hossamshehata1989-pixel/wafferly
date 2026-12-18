import 'package:drift/drift.dart';

import '../../core/money/money.dart';
import '../../financial_engine/commands/opening_balance/opening_balance_intent.dart';
import '../../financial_engine/commands/shared/transaction_metadata.dart';
import '../../financial_engine/engine/financial_operation_engine.dart';
import '../../financial_engine/execution/operation_execution_envelope.dart';
import '../../financial_engine/execution_context/execution_context.dart';
import '../../financial_engine/operations/opening_balance_operation.dart';
import '../../financial_engine/results/operation_result.dart';
import 'drift_book_access_policy.dart';
import 'drift_operation_persistence_coordinator.dart';
import 'drift_persistence_mappers.dart';
import 'drift_time_zone_resolver.dart';
import 'wafferly_database.dart';

// ---------------------------------------------------------------------------
// Request
// ---------------------------------------------------------------------------

/// The opening information of a new Account (Owner decision Q10): explicit,
/// with no default. Every instant must already be UTC; nothing is converted.
sealed class DriftOpeningState {
  final DateTime occurredAt;

  const DriftOpeningState(this.occurredAt);
}

/// A positive opening amount: the only state with a D-13 Opening Balance.
final class DriftPositiveOpening extends DriftOpeningState {
  final Money amount;
  final String paymentMethod;
  final String? note;

  const DriftPositiveOpening({
    required this.amount,
    required DateTime occurredAt,
    required this.paymentMethod,
    this.note,
  }) : super(occurredAt);
}

/// The user confirmed a zero opening balance. No D-13 operation (ADR-021).
final class DriftZeroConfirmedOpening extends DriftOpeningState {
  const DriftZeroConfirmedOpening({required DateTime occurredAt})
    : super(occurredAt);
}

/// The user will enter the opening balance later. No D-13 operation.
final class DriftNotEnteredOpening extends DriftOpeningState {
  const DriftNotEnteredOpening({required DateTime occurredAt})
    : super(occurredAt);
}

/// A new user Account on the Drift path. The Book and the initiating
/// Principal come only from the required `OperationScope` (D2).
final class DriftAccountOpeningRequest {
  final String accountId;
  final String name;
  final String typeCode;
  final String groupCode;
  final String natureCode;
  final String currencyCode;
  final DriftOpeningState opening;

  const DriftAccountOpeningRequest({
    required this.accountId,
    required this.name,
    required this.typeCode,
    required this.groupCode,
    required this.natureCode,
    required this.currencyCode,
    required this.opening,
  });
}

// ---------------------------------------------------------------------------
// Result (R3)
// ---------------------------------------------------------------------------

/// The stored state of an opened Account.
final class DriftAccountSnapshot {
  final String bookId;
  final String accountId;
  final String name;
  final String typeCode;
  final String groupCode;
  final String natureCode;
  final String currencyCode;
  final String accountOrigin;
  final String ledgerAccountId;
  final String chartAccountId;

  /// `positive_confirmed`, `zero_confirmed` or `not_entered`.
  final String openingStateCode;
  final String trackingStartedAtUtc;

  /// The D-13 operation id of a positive opening, otherwise `null`.
  final String? openingBalanceOperationId;

  const DriftAccountSnapshot({
    required this.bookId,
    required this.accountId,
    required this.name,
    required this.typeCode,
    required this.groupCode,
    required this.natureCode,
    required this.currencyCode,
    required this.accountOrigin,
    required this.ledgerAccountId,
    required this.chartAccountId,
    required this.openingStateCode,
    required this.trackingStartedAtUtc,
    required this.openingBalanceOperationId,
  });
}

sealed class DriftAccountOpeningResult {
  const DriftAccountOpeningResult();
}

/// The Account exists as requested: newly created, or a validated replay.
final class DriftAccountOpened extends DriftAccountOpeningResult {
  final DriftAccountSnapshot account;

  /// The Opening Balance D-13 result. Present only for a positive opening;
  /// `null` for zero_confirmed / not_entered, which have no D-13 operation
  /// (ADR-021). Never fabricated.
  final OperationSucceeded? openingBalance;

  /// `true` when nothing was written because the stored chain already
  /// matched this request.
  final bool replayed;

  const DriftAccountOpened({
    required this.account,
    required this.openingBalance,
    required this.replayed,
  });
}

/// Invalid input or a missing prerequisite (R6). Nothing was written.
final class DriftAccountOpeningRejected extends DriftAccountOpeningResult {
  final String reason;
  final String detail;

  const DriftAccountOpeningRejected(this.reason, [this.detail = '']);
}

/// A complete stored chain that differs from this request. Nothing written.
final class DriftAccountOpeningConflict extends DriftAccountOpeningResult {
  final String reason;

  const DriftAccountOpeningConflict(this.reason);
}

/// The Account id is free, but its deterministic Ledger Account id (or the
/// Ledger link) is already used by another row. Distinct from a replay and
/// from incomplete data. Nothing was written.
final class DriftAccountOpeningIdCollision extends DriftAccountOpeningResult {
  final String reason;

  const DriftAccountOpeningIdCollision(this.reason);
}

/// Stored state that is present but incomplete or inconsistent (R1). It is
/// never treated as a replay and never auto-completed. Nothing was written.
final class DriftAccountOpeningIntegrityFailure
    extends DriftAccountOpeningResult {
  final String reason;

  const DriftAccountOpeningIntegrityFailure(this.reason);
}

/// The Opening Balance operation (or an unexpected error) failed. The whole
/// unit — Account, Ledger Account, Tracking Start and every D-13 row — was
/// rolled back.
final class DriftAccountOpeningFailed extends DriftAccountOpeningResult {
  final Object error;

  const DriftAccountOpeningFailed(this.error);
}

// ---------------------------------------------------------------------------
// Service
// ---------------------------------------------------------------------------

/// The only writer of a new Account on the Drift path (Step 4b, Option B).
///
/// It owns ONE SQLite transaction in which it classifies the stored state
/// before any write (R1), then writes the Account's Ledger Account, the
/// Account and its Tracking Start and, for a positive opening only, runs the
/// D-13 Opening Balance through the Drift Engine, whose own transaction is a
/// savepoint inside this one (Gate 8.0). A failed Opening Balance throws
/// inside the transaction, so SQLite rolls back the whole unit; a positive
/// Tracking Start without its result also fails the deferred FK at COMMIT.
///
/// Built only by `DriftFinancialEngineFactory`.
final class DriftAccountOpeningService {
  DriftAccountOpeningService({
    required WafferlyDatabase database,
    required FinancialOperationEngine engine,
    required DriftOpeningBalanceExpectations openingBalanceExpectations,
    required BookTimeZoneResolver timeZoneResolver,
    required DateTime Function() utcClock,
    DriftLedgerAccountResolver ledgerAccountResolver =
        const DriftLedgerAccountResolver(),
  }) : _db = database,
       _bookAccess = DriftBookAccessPolicy(database),
       _engine = engine,
       _expectations = openingBalanceExpectations,
       _timeZones = timeZoneResolver,
       _utcClock = utcClock,
       _ledgerAccounts = ledgerAccountResolver;

  final WafferlyDatabase _db;
  final DriftBookAccessPolicy _bookAccess;
  final FinancialOperationEngine _engine;
  final DriftOpeningBalanceExpectations _expectations;
  final BookTimeZoneResolver _timeZones;
  final DateTime Function() _utcClock;
  final DriftLedgerAccountResolver _ledgerAccounts;

  /// Deterministic Ledger Account id of a user Account (Owner decision Q3).
  static String ledgerAccountIdFor(String accountId) => 'la_$accountId';

  static String _chartAccountFor(String natureCode) =>
      natureCode == 'asset' ? 'account_asset' : 'account_liability';

  static String _stateCodeOf(DriftOpeningState opening) => switch (opening) {
    DriftPositiveOpening() => 'positive_confirmed',
    DriftZeroConfirmedOpening() => 'zero_confirmed',
    DriftNotEnteredOpening() => 'not_entered',
  };

  Future<DriftAccountOpeningResult> openAccount(
    DriftAccountOpeningRequest request,
    ExecutionContext context, {
    required OperationScope scope,
  }) async {
    final inputFailure = _validateInput(request, context);
    if (inputFailure != null) return inputFailure;
    final createdAt = _utcClock();
    if (!createdAt.isUtc) {
      return const DriftAccountOpeningRejected('clock_not_utc');
    }

    try {
      return await _db.transaction(
        () => _openInTransaction(request, context, scope, createdAt),
      );
    } on _OpeningBalanceAborted catch (aborted) {
      return _fromOperationFailure(aborted.result);
    } on DriftPersistenceException catch (error) {
      return DriftAccountOpeningRejected(error.reason, error.detail);
    } on UnsupportedTimeZoneException catch (error) {
      return DriftAccountOpeningRejected(
        'unsupported_time_zone',
        error.timeZoneId,
      );
    } catch (error) {
      return DriftAccountOpeningFailed(error);
    }
  }

  /// R6 input checks, before any read or write.
  DriftAccountOpeningRejected? _validateInput(
    DriftAccountOpeningRequest request,
    ExecutionContext context,
  ) {
    if (request.accountId.trim().isEmpty) {
      return const DriftAccountOpeningRejected('account_id_required');
    }
    if (request.name.trim().isEmpty) {
      return const DriftAccountOpeningRejected('account_name_required');
    }
    if (request.typeCode == 'moneyBorrowed') {
      // Not in the account_types catalog; no mapping is invented (Q9, (i)).
      return const DriftAccountOpeningRejected(
        'unsupported_account_type',
        'moneyBorrowed',
      );
    }
    final opening = request.opening;
    if (!opening.occurredAt.isUtc) {
      return const DriftAccountOpeningRejected('non_utc_instant');
    }
    if (opening is DriftPositiveOpening) {
      if (opening.amount.isNegative) {
        return const DriftAccountOpeningRejected('negative_opening_amount');
      }
      if (opening.amount.isZero) {
        // Zero comes only from an explicit DriftZeroConfirmedOpening.
        return const DriftAccountOpeningRejected('positive_opening_amount_zero');
      }
      if (context.idempotencyKey.trim().isEmpty) {
        return const DriftAccountOpeningRejected(operationIdRequiredReason);
      }
    }
    return null;
  }

  Future<DriftAccountOpeningResult> _openInTransaction(
    DriftAccountOpeningRequest request,
    ExecutionContext context,
    OperationScope scope,
    DateTime createdAt,
  ) async {
    final bookId = scope.bookId;
    final opening = request.opening;

    // ---- Authorization (D-4), before any stored state is classified, for
    // creation and replay of every opening state.
    switch (await _bookAccess.check(scope)) {
      case DriftBookAccess.denied:
        return const DriftAccountOpeningRejected(bookAccessDeniedReason);
      case DriftBookAccess.bookNotFound:
        return DriftAccountOpeningRejected(bookNotFoundReason, bookId);
      case DriftBookAccess.allowed:
        break;
    }

    // ---- Reads and validation (no writes).
    final book = await _db
        .customSelect(
          'SELECT time_zone_id FROM books WHERE book_id = ?',
          variables: [Variable<String>(bookId)],
        )
        .getSingle();
    final timeZoneId = book.read<String>('time_zone_id');
    final localDate = _timeZones.localDateOf(opening.occurredAt, timeZoneId);
    final currency = await _db
        .customSelect(
          'SELECT minor_unit_scale FROM currencies WHERE code = ?',
          variables: [Variable<String>(request.currencyCode)],
        )
        .getSingleOrNull();
    if (currency == null) {
      return DriftAccountOpeningRejected(
        'currency_not_found',
        request.currencyCode,
      );
    }
    if (opening is DriftPositiveOpening) {
      // Excess precision / range: typed failure before any write.
      MinorUnits.fromMoney(opening.amount, currency.read<int>('minor_unit_scale'));
    }
    final catalog = await _db
        .customSelect(
          'SELECT 1 FROM account_types WHERE type_code = ? AND group_code = ? '
          'AND nature_code = ?',
          variables: [
            Variable<String>(request.typeCode),
            Variable<String>(request.groupCode),
            Variable<String>(request.natureCode),
          ],
        )
        .getSingleOrNull();
    if (catalog == null) {
      return DriftAccountOpeningRejected(
        'account_classification_not_in_catalog',
        '${request.typeCode}/${request.groupCode}/${request.natureCode}',
      );
    }

    // ---- R1: classify the stored state before any write.
    final stored = await _db
        .customSelect(
          'SELECT * FROM accounts WHERE book_id = ? AND account_id = ?',
          variables: [
            Variable<String>(bookId),
            Variable<String>(request.accountId),
          ],
        )
        .getSingleOrNull();
    if (stored != null) {
      return _existingAccount(request, context, scope, stored);
    }
    final absentFailure = await _classifyAbsentAccount(request, context, bookId);
    if (absentFailure != null) return absentFailure;

    // ---- Create. Prerequisites of a positive opening, still before writes.
    if (opening is DriftPositiveOpening) {
      try {
        await _ledgerAccounts.resolve(
          _db,
          bookId: bookId,
          currencyCode: request.currencyCode,
          accountId: driftOpeningBalanceEquitySymbol,
        );
      } on DriftPersistenceException {
        return DriftAccountOpeningRejected(
          'opening_balance_equity_unresolved',
          request.currencyCode,
        );
      }
    }

    // ---- Writes, in FK/trigger-safe order (plan §4).
    final ledgerAccountId = ledgerAccountIdFor(request.accountId);
    final chartAccountId = _chartAccountFor(request.natureCode);
    final createdAtUtc = createdAt.toIso8601String();
    final occurredAtUtc = opening.occurredAt.toIso8601String();
    final stateCode = _stateCodeOf(opening);
    final isPositive = opening is DriftPositiveOpening;
    final operationId = isPositive ? context.idempotencyKey : null;

    // 1. The Account's Ledger Account (its FK to accounts is deferred).
    await _db.customStatement(
      'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
      'chart_account_id, currency_code, linked_account_id, '
      'linked_account_nature) VALUES (?, ?, ?, ?, ?, ?)',
      [
        bookId,
        ledgerAccountId,
        chartAccountId,
        request.currencyCode,
        request.accountId,
        request.natureCode,
      ],
    );
    // 2. The Account (FKs to Ledger Account and Tracking Start deferred).
    await _db.customStatement(
      'INSERT INTO accounts(book_id, account_id, name, group_code, type_code, '
      'nature_code, currency_code, account_origin, ledger_account_id, '
      "created_at_utc) VALUES (?, ?, ?, ?, ?, ?, ?, 'user', ?, ?)",
      [
        bookId,
        request.accountId,
        request.name,
        request.groupCode,
        request.typeCode,
        request.natureCode,
        request.currencyCode,
        ledgerAccountId,
        createdAtUtc,
      ],
    );
    // 3. The Tracking Start; a positive one already references its D-13
    //    result, which must exist by COMMIT (deferred FK).
    await _db.customStatement(
      'INSERT INTO tracking_starts(book_id, account_id, '
      'tracking_started_at_utc, local_date, time_zone_id, opening_state_code, '
      'provenance_type, opening_balance_operation_namespace, '
      'opening_balance_operation_id, opening_balance_result_ordinal, '
      "created_at_utc) VALUES (?, ?, ?, ?, ?, ?, 'account_creation', ?, ?, ?, "
      '?)',
      [
        bookId,
        request.accountId,
        occurredAtUtc,
        localDate,
        timeZoneId,
        stateCode,
        isPositive ? 'opening_balance' : null,
        operationId,
        isPositive ? 1 : null,
        createdAtUtc,
      ],
    );

    final account = DriftAccountSnapshot(
      bookId: bookId,
      accountId: request.accountId,
      name: request.name,
      typeCode: request.typeCode,
      groupCode: request.groupCode,
      natureCode: request.natureCode,
      currencyCode: request.currencyCode,
      accountOrigin: 'user',
      ledgerAccountId: ledgerAccountId,
      chartAccountId: chartAccountId,
      openingStateCode: stateCode,
      trackingStartedAtUtc: occurredAtUtc,
      openingBalanceOperationId: operationId,
    );
    if (opening is! DriftPositiveOpening) {
      return DriftAccountOpened(
        account: account,
        openingBalance: null,
        replayed: false,
      );
    }

    // 4. The D-13 Opening Balance, nested in this transaction.
    final expectation = DriftOpeningBalanceExpectation(
      bookId: bookId,
      operationId: context.idempotencyKey,
      accountId: request.accountId,
      amount: opening.amount,
      currencyCode: request.currencyCode,
      natureCode: request.natureCode,
      occurredAtUtc: opening.occurredAt,
    );
    _expectations.register(expectation);
    final OperationResult result;
    try {
      result = await _engine.execute(
        _openingBalanceOperation(request, opening, context),
        context,
        scope: scope,
      );
    } finally {
      _expectations.remove(expectation);
    }
    if (result is! OperationSucceeded ||
        result.summary.createdTransactionIds.length != 1) {
      // Roll back the whole unit, including Account and Tracking Start.
      throw _OpeningBalanceAborted(result);
    }
    return DriftAccountOpened(
      account: account,
      openingBalance: result,
      replayed: false,
    );
  }

  /// R1 for an absent Account: Create only when no Ledger Account id/link and
  /// no Receipt/Result for the D-2 key exist.
  Future<DriftAccountOpeningResult?> _classifyAbsentAccount(
    DriftAccountOpeningRequest request,
    ExecutionContext context,
    String bookId,
  ) async {
    final ledgerRows = await _db
        .customSelect(
          'SELECT 1 FROM ledger_accounts WHERE book_id = ? '
          'AND (ledger_account_id = ? OR linked_account_id = ?)',
          variables: [
            Variable<String>(bookId),
            Variable<String>(ledgerAccountIdFor(request.accountId)),
            Variable<String>(request.accountId),
          ],
        )
        .get();
    if (ledgerRows.isNotEmpty) {
      return const DriftAccountOpeningIdCollision('ledger_account_id_collision');
    }
    final trackingStart = await _db
        .customSelect(
          'SELECT 1 FROM tracking_starts WHERE book_id = ? AND account_id = ?',
          variables: [
            Variable<String>(bookId),
            Variable<String>(request.accountId),
          ],
        )
        .getSingleOrNull();
    if (trackingStart != null) {
      return const DriftAccountOpeningIntegrityFailure(
        'tracking_start_without_account',
      );
    }
    if (request.opening is DriftPositiveOpening) {
      final receipts = await _countD2(bookId, context.idempotencyKey);
      if (receipts.receipt) {
        // The operation id already belongs to another Account's opening.
        return receipts.results > 0
            ? const DriftAccountOpeningConflict('operation_id_already_used')
            : const DriftAccountOpeningIntegrityFailure(
                'receipt_without_result',
              );
      }
    }
    return null;
  }

  /// R1/R2 for an existing Account: Replay, Conflict or Integrity failure.
  /// Never writes, never completes a partial chain.
  Future<DriftAccountOpeningResult> _existingAccount(
    DriftAccountOpeningRequest request,
    ExecutionContext context,
    OperationScope scope,
    QueryRow stored,
  ) async {
    final bookId = scope.bookId;
    final ledger = await _db
        .customSelect(
          'SELECT * FROM ledger_accounts WHERE book_id = ? '
          'AND ledger_account_id = ?',
          variables: [
            Variable<String>(bookId),
            Variable<String>(stored.read<String>('ledger_account_id')),
          ],
        )
        .getSingleOrNull();
    final tracking = await _db
        .customSelect(
          'SELECT * FROM tracking_starts WHERE book_id = ? AND account_id = ?',
          variables: [
            Variable<String>(bookId),
            Variable<String>(request.accountId),
          ],
        )
        .getSingleOrNull();
    if (ledger == null) {
      return const DriftAccountOpeningIntegrityFailure('ledger_account_missing');
    }
    if (tracking == null) {
      return const DriftAccountOpeningIntegrityFailure(
        'tracking_start_missing',
      );
    }
    final natureCode = stored.read<String>('nature_code');
    if (ledger.read<String?>('linked_account_id') != request.accountId ||
        ledger.read<String?>('linked_account_nature') != natureCode ||
        ledger.read<String>('currency_code') !=
            stored.read<String>('currency_code')) {
      return const DriftAccountOpeningIntegrityFailure(
        'ledger_identity_mismatch',
      );
    }
    final storedState = tracking.read<String>('opening_state_code');
    final storedOperationId = tracking.read<String?>(
      'opening_balance_operation_id',
    );
    if (storedState == 'positive_confirmed') {
      final chain = await _countD2(bookId, storedOperationId ?? '');
      final detailAccount = await _db
          .customSelect(
            'SELECT d.account_id FROM idempotency_transactions r '
            'JOIN opening_balance_details d ON d.book_id = r.book_id '
            'AND d.transaction_id = r.transaction_id '
            "WHERE r.book_id = ? AND r.operation_namespace = 'opening_balance' "
            'AND r.operation_id = ? AND r.ordinal = 1',
            variables: [
              Variable<String>(bookId),
              Variable<String>(storedOperationId ?? ''),
            ],
          )
          .getSingleOrNull();
      if (!chain.receipt ||
          chain.results != 1 ||
          detailAccount?.read<String>('account_id') != request.accountId) {
        return const DriftAccountOpeningIntegrityFailure(
          'opening_balance_chain_incomplete',
        );
      }
    }

    // R2: account-opening replay validation (the shared Engine fingerprint
    // is not involved).
    final expectedLedgerId = ledgerAccountIdFor(request.accountId);
    final sameAccount =
        stored.read<String>('name') == request.name &&
        stored.read<String>('type_code') == request.typeCode &&
        stored.read<String>('group_code') == request.groupCode &&
        natureCode == request.natureCode &&
        stored.read<String>('currency_code') == request.currencyCode &&
        stored.read<String>('account_origin') == 'user' &&
        stored.read<String>('ledger_account_id') == expectedLedgerId &&
        ledger.read<String>('ledger_account_id') == expectedLedgerId &&
        ledger.read<String>('chart_account_id') ==
            _chartAccountFor(request.natureCode) &&
        ledger.read<String>('currency_code') == request.currencyCode;
    if (!sameAccount) {
      return const DriftAccountOpeningConflict('account_attributes_differ');
    }
    final opening = request.opening;
    if (storedState != _stateCodeOf(opening)) {
      return const DriftAccountOpeningConflict('opening_state_differs');
    }
    final trackingStartedAtUtc = tracking.read<String>(
      'tracking_started_at_utc',
    );
    if (trackingStartedAtUtc != opening.occurredAt.toIso8601String()) {
      return const DriftAccountOpeningConflict('tracking_start_differs');
    }

    final account = DriftAccountSnapshot(
      bookId: bookId,
      accountId: request.accountId,
      name: stored.read<String>('name'),
      typeCode: stored.read<String>('type_code'),
      groupCode: stored.read<String>('group_code'),
      natureCode: natureCode,
      currencyCode: stored.read<String>('currency_code'),
      accountOrigin: stored.read<String>('account_origin'),
      ledgerAccountId: expectedLedgerId,
      chartAccountId: ledger.read<String>('chart_account_id'),
      openingStateCode: storedState,
      trackingStartedAtUtc: trackingStartedAtUtc,
      openingBalanceOperationId: storedOperationId,
    );
    if (opening is! DriftPositiveOpening) {
      // zero_confirmed / not_entered: no D-13 identity, no Principal record
      // (open item (g)).
      return DriftAccountOpened(
        account: account,
        openingBalance: null,
        replayed: true,
      );
    }
    if (storedOperationId != context.idempotencyKey) {
      return const DriftAccountOpeningConflict(
        'opening_balance_operation_differs',
      );
    }
    // The stored chain is complete: the real Guard compares Principal and
    // fingerprint and replays or reports a conflict. No expectation is
    // registered, so the coordinator could never write here.
    final result = await _engine.execute(
      _openingBalanceOperation(request, opening, context),
      context,
      scope: scope,
    );
    if (result is OperationSucceeded) {
      return DriftAccountOpened(
        account: account,
        openingBalance: result,
        replayed: true,
      );
    }
    return _fromOperationFailure(result);
  }

  Future<({bool receipt, int results})> _countD2(
    String bookId,
    String operationId,
  ) async {
    final row = await _db
        .customSelect(
          'SELECT '
          '(SELECT COUNT(*) FROM financial_idempotency_receipts '
          "WHERE book_id = ? AND operation_namespace = 'opening_balance' "
          'AND operation_id = ?) AS receipts, '
          '(SELECT COUNT(*) FROM idempotency_transactions '
          "WHERE book_id = ? AND operation_namespace = 'opening_balance' "
          'AND operation_id = ?) AS results',
          variables: [
            Variable<String>(bookId),
            Variable<String>(operationId),
            Variable<String>(bookId),
            Variable<String>(operationId),
          ],
        )
        .getSingle();
    return (
      receipt: row.read<int>('receipts') > 0,
      results: row.read<int>('results'),
    );
  }

  static OpeningBalanceOperation _openingBalanceOperation(
    DriftAccountOpeningRequest request,
    DriftPositiveOpening opening,
    ExecutionContext context,
  ) => OpeningBalanceOperation(
    intent: OpeningBalanceIntent(
      accountId: request.accountId,
      amount: opening.amount,
      // The Account's catalog nature is authoritative on Drift.
      isLiability: request.natureCode == 'liability',
    ),
    metadata: TransactionMetadata(
      occurredAt: opening.occurredAt,
      note: opening.note,
      paymentMethod: opening.paymentMethod,
      currencyCode: request.currencyCode,
    ),
    context: context,
  );

  /// Maps a non-success Engine result. A Guard conflict (another Principal or
  /// payload under the same D-2 key) is a conflict, not a generic failure.
  static DriftAccountOpeningResult _fromOperationFailure(
    OperationResult result,
  ) {
    if (result is OperationRejected) {
      return DriftAccountOpeningRejected(result.reason);
    }
    if (result is OperationFailed) {
      final error = result.error;
      if (error is DriftPersistenceException) {
        return DriftAccountOpeningRejected(error.reason, error.detail);
      }
      if (error.toString().startsWith('IdempotencyConflictException')) {
        return const DriftAccountOpeningConflict(
          'opening_balance_request_differs',
        );
      }
      return DriftAccountOpeningFailed(error);
    }
    return DriftAccountOpeningFailed(result);
  }
}

/// Thrown inside the service transaction so SQLite rolls back the unit.
final class _OpeningBalanceAborted implements Exception {
  final OperationResult result;

  const _OpeningBalanceAborted(this.result);
}
