import '../domain_guard/financial_constraint.dart';
import '../planning/planning_context.dart';
import '../resolution/resolution.dart';
import '../interpretation/normalized_intent.dart';
import 'operation_kind.dart';

abstract class FinancialOperation {
  final Resolution? resolution;

  const FinancialOperation({this.resolution});

  bool get hasResolution => resolution != null;

  /// Explicit, typed identity of this operation class. Every subclass must
  /// declare it; the Engine admits or rejects by this value (D-13).
  OperationKind get operationKind;

  FinancialOperation resolve(Resolution resolution);

  PlanningContext createPlanningContext({
    required NormalizedIntent intent,
    required List<FinancialConstraint> constraints,
  });
}
