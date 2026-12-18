import '../execution_context/execution_context.dart';
import '../operations/operation_kind.dart';
import '../operations/operation_namespace.dart';
import '../planning/financial_execution_plan.dart';
import '../results/operation_result.dart';
import 'financial_executor.dart';

/// `OperationRejected.reason` when a scoped (Drift-path) Engine is called
/// without an [OperationScope].
const String operationScopeRequiredReason = 'operation_scope_required';

/// `OperationRejected.reason` when an [OperationScope] is passed to an Engine
/// whose executor is not scoped (the Hive path).
const String operationScopeNotSupportedReason = 'operation_scope_not_supported';

/// `OperationRejected.reason` when a scoped call has no usable operation id
/// (D1: the operation id is `ExecutionContext.idempotencyKey`).
const String operationIdRequiredReason = 'operation_id_required';

/// Required per-call D-13 scope on the Drift path (Owner decision D2).
///
/// There is no fallback: the Book and the initiating Principal are never
/// derived from `actor_member_id`, from an Account or from the Book owner.
final class OperationScope {
  final String bookId;
  final String initiatedByPrincipalId;

  OperationScope({required this.bookId, required this.initiatedByPrincipalId}) {
    if (bookId.trim().isEmpty) {
      throw ArgumentError.value(bookId, 'bookId', 'must not be empty');
    }
    if (initiatedByPrincipalId.trim().isEmpty) {
      throw ArgumentError.value(
        initiatedByPrincipalId,
        'initiatedByPrincipalId',
        'must not be empty',
      );
    }
  }
}

/// Typed operation-execution envelope (Owner decision D3).
///
/// Built by `FinancialOperationEngine` for a scoped executor and handed to it
/// together with the plan, so the receipt, the financial rows and the result
/// mapping can be written by one transactional coordinator.
final class OperationExecutionEnvelope {
  final OperationKind kind;
  final OperationNamespace namespace;

  /// D-2 operation id (D1: `ExecutionContext.idempotencyKey`). The Planner
  /// placeholders `operationId` / `idempotencyKey` are never used instead.
  final String operationId;
  final String requestFingerprint;
  final OperationScope scope;
  final ExecutionContext context;

  const OperationExecutionEnvelope({
    required this.kind,
    required this.namespace,
    required this.operationId,
    required this.requestFingerprint,
    required this.scope,
    required this.context,
  });
}

/// Capability of an executor that persists a plan together with its
/// [OperationExecutionEnvelope] (the Drift path). An Engine constructed with
/// such an executor requires an [OperationScope] on every call.
abstract interface class ScopedFinancialExecutor implements FinancialExecutor {
  Future<OperationResult> executeScoped(
    FinancialExecutionPlan plan,
    OperationExecutionEnvelope envelope,
  );
}
