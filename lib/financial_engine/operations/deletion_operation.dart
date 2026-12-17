import '../commands/correction/deletion_transaction_intent.dart';
import '../adapters/transaction_record_mapper.dart';
import '../commands/shared/transaction_metadata.dart';
import '../domain_guard/financial_constraint.dart';
import '../execution_context/execution_context.dart';
import '../interpretation/normalized_intent.dart';
import '../planning/deletion_context.dart';
import '../planning/planning_context.dart';
import '../resolution/resolution.dart';
import 'financial_operation.dart';
import 'operation_kind.dart';

final class DeleteOperation extends FinancialOperation {
  final DeleteTransactionIntent intent;
  final TransactionMetadata metadata;
  final ExecutionContext context;

  const DeleteOperation({
    required this.intent,
    required this.metadata,
    required this.context,
    super.resolution,
  });

  @override
  OperationKind get operationKind => OperationKind.deletion;

  @override
  DeleteOperation resolve(Resolution resolution) {
    return DeleteOperation(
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
      deletion: DeletionContext(
        transactionId: this.intent.transaction.id,
        before: const TransactionRecordMapper().fromTransaction(
          this.intent.transaction,
        ),
      ),
    );
  }
}
