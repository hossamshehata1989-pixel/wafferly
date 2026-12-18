import 'package:drift/drift.dart';

import '../../financial_engine/execution/financial_execution_summary.dart';
import '../../financial_engine/idempotency/idempotency_record.dart';
import '../../financial_engine/idempotency/idempotency_store.dart';
import '../../financial_engine/idempotency/operation_identity_key.dart';
import '../../financial_engine/results/operation_result.dart';
import 'drift_operation_persistence_coordinator.dart';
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
    final transactionIds = await _resultTransactionIds(identity);
    if (transactionIds.isEmpty) {
      throw const DriftIdempotencyIntegrityException('receipt_without_result');
    }
    return IdempotencyRecord(
      key: key,
      // The Guard compares this with the caller's (Principal, fingerprint):
      // another Principal or another payload under the same D-2 key is a
      // conflict, never a replay.
      requestFingerprint: ScopedRequestIdentity(
        principalId: receipt.read<String>('initiated_by_principal_id'),
        requestFingerprint: receipt.read<String>('request_fingerprint'),
      ).encode(),
      result: OperationSucceeded(
        summary: FinancialExecutionSummary(
          createdTransactionIds: List.unmodifiable(transactionIds),
          balanceChanges: const {},
          createdMutationIds: const [],
        ),
      ),
    );
  }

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
    final committed = await _resultTransactionIds(identity);
    final expected = result.summary.createdTransactionIds;
    if (committed.length != expected.length ||
        !Iterable<int>.generate(committed.length)
            .every((i) => committed[i] == expected[i])) {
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
