import '../commands/shared/transaction_metadata.dart';
import '../commands/transfer/transfer_intent.dart';
import '../domain_guard/financial_constraint.dart';
import '../execution_context/execution_context.dart';
import '../interpretation/normalized_intent.dart';
import '../planning/planning_context.dart';
import '../resolution/resolution.dart';
import 'financial_operation.dart';
import 'operation_kind.dart';

final class TransferOperation extends FinancialOperation {
  final TransferIntent intent;
  final TransactionMetadata metadata;
  final ExecutionContext context;

  const TransferOperation({
    required this.intent,
    required this.metadata,
    required this.context,
    super.resolution,
  });

  @override
  OperationKind get operationKind => OperationKind.transfer;

  @override
  TransferOperation resolve(Resolution resolution) {
    return TransferOperation(
      intent: intent,
      metadata: metadata,
      context: context,
      resolution: resolution,
    );
  }

  @override
  PlanningContext createPlanningContext({
    required NormalizedIntent intent,
    required List<FinancialConstraint> constraints,
  }) {
    return PlanningContext(
      intent: intent,
      metadata: metadata,
      executionContext: context,
      constraints: constraints,
    );
  }
}
