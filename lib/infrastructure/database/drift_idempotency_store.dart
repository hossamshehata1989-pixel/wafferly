import 'package:drift/drift.dart';

import '../../financial_engine/execution/financial_execution_summary.dart';
import '../../financial_engine/idempotency/idempotency_record.dart';
import '../../financial_engine/idempotency/idempotency_store.dart';
import '../../financial_engine/idempotency/operation_identity_key.dart';
import '../../financial_engine/results/financial_operation_replay_result.dart';
import '../../financial_engine/results/operation_result.dart';
import 'drift_operation_persistence_coordinator.dart';
import 'drift_persistence_mappers.dart';
import 'wafferly_database.dart';

/// Inconsistent durable idempotency state. The store fails closed: it never
/// treats such state as a cache miss that would re-run the operation.
final class DriftIdempotencyIntegrityException implements Exception {
  final String reason;

  const DriftIdempotencyIntegrityException(this.reason);

  @override
  String toString() => 'DriftIdempotencyIntegrityException($reason)';
}

/// Drift idempotency store keyed by the D-2 identity
/// `(book_id, operation_namespace, operation_id)`, encoded by
/// [OperationIdentityKey]. It is used only by the Drift Engine and never
/// shares state with the Hive store.
///
/// The Receipt and its result rows are written by
/// [DriftOperationPersistenceCoordinator] inside the operation's SQLite
/// transaction (Owner decision D3). [saveRecord] therefore writes nothing: it
/// only verifies that the committed rows match the successful result.
///
/// [readReplayResult] is the one reader of the D-13 result: the coordinator
/// uses it before commit, and [findRecord] and [saveRecord] after it.
final class DriftIdempotencyStore implements IdempotencyStore {
  const DriftIdempotencyStore(this._db);

  final WafferlyDatabase _db;

  @override
  Future<IdempotencyRecord?> findRecord(String key) async {
    final identity = OperationIdentityKey.decode(key);
    final receipt = await _receipt(identity);
    if (receipt == null) return null;

    if (receipt.read<int>('fingerprint_version') != driftFingerprintVersion ||
        receipt.read<int>('result_version') != driftResultVersion) {
      throw const DriftIdempotencyIntegrityException('unsupported_version');
    }
    final replayResult = await readReplayResult(identity);
    return IdempotencyRecord(
      key: key,
      // The Guard compares this with the caller's (Principal, fingerprint):
      // another Principal or another payload under the same D-2 key is a
      // conflict, never a replay.
      requestFingerprint: ScopedRequestIdentity(
        principalId: receipt.read<String>('initiated_by_principal_id'),
        requestFingerprint: receipt.read<String>('request_fingerprint'),
      ).encode(),
      result: succeeded(replayResult),
    );
  }

  /// The Drift success result. The legacy summary carries only the created
  /// Transaction ids; its other fields are Hive-format fields (D-13 §3.3).
  static OperationSucceeded succeeded(FinancialOperationReplayResult result) =>
      OperationSucceeded(
        summary: FinancialExecutionSummary(
          createdTransactionIds: List.unmodifiable([
            for (final created in result.createdTransactions)
              created.transactionId,
          ]),
          balanceChanges: const {},
          createdMutationIds: const [],
        ),
        replayResult: result,
      );

  @override
  Future<void> saveRecord(IdempotencyRecord record) async {
    final identity = OperationIdentityKey.decode(record.key);
    final result = record.result;
    if (result is! OperationSucceeded) {
      throw const DriftIdempotencyIntegrityException('non_success_record');
    }
    final requested = ScopedRequestIdentity.decode(
      record.requestFingerprint ?? '',
    );
    final receipt = await _receipt(identity);
    if (receipt == null ||
        receipt.read<String>('request_fingerprint') !=
            requested.requestFingerprint ||
        receipt.read<String>('initiated_by_principal_id') !=
            requested.principalId) {
      throw const DriftIdempotencyIntegrityException(
        'receipt_missing_after_commit',
      );
    }
    final committed = await readReplayResult(identity);
    final committedIds = committed.createdTransactions;
    final expectedIds = result.summary.createdTransactionIds;
    if (committed != result.replayResult ||
        committedIds.length != expectedIds.length ||
        !Iterable<int>.generate(committedIds.length)
            .every((i) => committedIds[i].transactionId == expectedIds[i])) {
      throw const DriftIdempotencyIntegrityException(
        'result_mismatch_after_commit',
      );
    }
  }

  Future<QueryRow?> _receipt(OperationIdentityKey identity) => _db
      .customSelect(
        'SELECT request_fingerprint, initiated_by_principal_id, '
        'fingerprint_version, result_version '
        'FROM financial_idempotency_receipts WHERE book_id = ? '
        'AND operation_namespace = ? AND operation_id = ?',
        variables: _identityVariables(identity),
      )
      .getSingleOrNull();

  /// Rebuilds the D-13 result of [identity] from its stored rows and checks
  /// that it is complete (D-13 §5 step 9). Reads only; inside a transaction it
  /// reads that transaction's state. Anything missing, extra or inconsistent
  /// is a [DriftIdempotencyIntegrityException].
  Future<FinancialOperationReplayResult> readReplayResult(
    OperationIdentityKey identity,
  ) async {
    final linkedIds = await _resultTransactionIds(identity);
    if (linkedIds.isEmpty) {
      throw const DriftIdempotencyIntegrityException('receipt_without_result');
    }

    // Both full sets are compared, so a created Transaction without a result
    // link is found too. No schema rule prevents that case.
    final transactions = await _db
        .customSelect(
          'SELECT transaction_id, posting_state FROM transactions '
          'WHERE book_id = ? AND operation_namespace = ? AND operation_id = ?',
          variables: _identityVariables(identity),
        )
        .get();
    final createdIds = {
      for (final row in transactions) row.read<String>('transaction_id'),
    };
    if (linkedIds.toSet().length != linkedIds.length) {
      throw const DriftIdempotencyIntegrityException(
        'duplicate_result_transaction',
      );
    }
    if (!createdIds.containsAll(linkedIds)) {
      throw const DriftIdempotencyIntegrityException(
        'result_transaction_identity_mismatch',
      );
    }
    if (createdIds.length != linkedIds.length) {
      throw const DriftIdempotencyIntegrityException(
        'transaction_without_result',
      );
    }
    if (transactions.any(
      (row) => row.read<String>('posting_state') != 'posted',
    )) {
      throw const DriftIdempotencyIntegrityException(
        'result_transaction_not_posted',
      );
    }

    final journals = await _db
        .customSelect(
          'SELECT j.transaction_id, j.journal_id, j.status FROM journals j '
          'JOIN transactions t ON t.book_id = j.book_id '
          'AND t.transaction_id = j.transaction_id '
          'WHERE t.book_id = ? AND t.operation_namespace = ? '
          "AND t.operation_id = ? AND j.journal_role = 'primary'",
          variables: _identityVariables(identity),
        )
        .get();
    final primaryJournalIds = <String, String>{};
    for (final row in journals) {
      if (row.read<String>('status') != 'posted') {
        throw const DriftIdempotencyIntegrityException(
          'primary_journal_not_posted',
        );
      }
      final transactionId = row.read<String>('transaction_id');
      if (primaryJournalIds.containsKey(transactionId)) {
        throw const DriftIdempotencyIntegrityException(
          'multiple_primary_journals',
        );
      }
      primaryJournalIds[transactionId] = row.read<String>('journal_id');
    }

    return FinancialOperationReplayResult(
      bookId: identity.bookId,
      operationNamespace: identity.namespace.wireName,
      operationId: identity.operationId,
      createdTransactions: [
        for (final (index, transactionId) in linkedIds.indexed)
          CreatedTransactionResult(
            ordinal: index + 1,
            transactionId: transactionId,
            primaryJournalId:
                primaryJournalIds[transactionId] ??
                (throw const DriftIdempotencyIntegrityException(
                  'primary_journal_missing',
                )),
          ),
      ],
      balanceDeltas: await _balanceDeltas(identity),
    );
  }

  /// The operation's effect on each user Account and currency (D-13 §3.2),
  /// from the posted primary Journals of its own Transactions only: a later
  /// reversal or operation never changes it. Summed exactly in `BigInt`; a
  /// total outside the persisted money range (ADR-081) is a failure.
  Future<List<AccountBalanceDelta>> _balanceDeltas(
    OperationIdentityKey identity,
  ) async {
    final entries = await _db
        .customSelect(
          'SELECT a.account_id, e.currency_code, e.entry_side, '
          'e.amount_minor, c.normal_side '
          'FROM transactions t '
          'JOIN journals j ON j.book_id = t.book_id '
          'AND j.transaction_id = t.transaction_id '
          "AND j.journal_role = 'primary' AND j.status = 'posted' "
          'JOIN ledger_entries e ON e.book_id = j.book_id '
          'AND e.journal_id = j.journal_id '
          'JOIN ledger_accounts la ON la.book_id = e.book_id '
          'AND la.ledger_account_id = e.ledger_account_id '
          'JOIN chart_accounts c ON c.chart_account_id = la.chart_account_id '
          'JOIN accounts a ON a.book_id = la.book_id '
          'AND a.account_id = la.linked_account_id '
          "AND a.account_origin = 'user' "
          'WHERE t.book_id = ? AND t.operation_namespace = ? '
          'AND t.operation_id = ?',
          variables: _identityVariables(identity),
        )
        .get();
    final totals = <(String, String), BigInt>{};
    for (final entry in entries) {
      final amount = BigInt.from(entry.read<int>('amount_minor'));
      final increases =
          entry.read<String>('entry_side') == entry.read<String>('normal_side');
      totals.update(
        (
          entry.read<String>('account_id'),
          entry.read<String>('currency_code'),
        ),
        (total) => increases ? total + amount : total - amount,
        ifAbsent: () => increases ? amount : -amount,
      );
    }
    final keys = totals.keys.toList()
      ..sort((a, b) {
        final byAccount = a.$1.compareTo(b.$1);
        return byAccount != 0 ? byAccount : a.$2.compareTo(b.$2);
      });
    return [
      for (final key in keys)
        if (totals[key]!.abs() > MinorUnits.maxMagnitude)
          throw const DriftIdempotencyIntegrityException(
            'balance_delta_out_of_range',
          )
        else
          AccountBalanceDelta(
            accountId: key.$1,
            currencyCode: key.$2,
            amountMinor: totals[key]!.toInt(),
          ),
    ];
  }

  /// Result transaction ids in ordinal order; ordinals must be 1..n.
  Future<List<String>> _resultTransactionIds(
    OperationIdentityKey identity,
  ) async {
    final rows = await _db
        .customSelect(
          'SELECT ordinal, transaction_id FROM idempotency_transactions '
          'WHERE book_id = ? AND operation_namespace = ? AND operation_id = ? '
          'ORDER BY ordinal',
          variables: _identityVariables(identity),
        )
        .get();
    for (var i = 0; i < rows.length; i++) {
      if (rows[i].read<int>('ordinal') != i + 1) {
        throw const DriftIdempotencyIntegrityException(
          'non_contiguous_result_ordinals',
        );
      }
    }
    return [for (final row in rows) row.read<String>('transaction_id')];
  }

  List<Variable<Object>> _identityVariables(OperationIdentityKey identity) => [
    Variable<String>(identity.bookId),
    Variable<String>(identity.namespace.wireName),
    Variable<String>(identity.operationId),
  ];
}
