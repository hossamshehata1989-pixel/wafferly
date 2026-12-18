import '../../config/category_config.dart';
import '../../financial_engine/domain_guard/domain_guard_pipeline.dart';
import '../../financial_engine/engine/financial_operation_engine.dart';
import '../../financial_engine/execution/operation_execution_envelope.dart';
import '../../financial_engine/execution_context/execution_context.dart';
import '../../financial_engine/idempotency/idempotency_guard.dart';
import '../../financial_engine/integrity/default_financial_integrity_checker.dart';
import '../../financial_engine/interpretation/default_financial_interpreter.dart';
import '../../financial_engine/memory/memory_traceability_port.dart';
import '../../financial_engine/operations/financial_operation.dart';
import '../../financial_engine/operations/operation_kind.dart';
import '../../financial_engine/planning/account_mapping.dart';
import '../../financial_engine/planning/chart_of_accounts.dart';
import '../../financial_engine/planning/default_financial_planner.dart';
import '../../financial_engine/policies/operation_namespace_policy.dart';
import '../../financial_engine/ports/traceability_port.dart';
import '../../financial_engine/results/operation_result.dart';
import 'drift_account_opening_service.dart';
import 'drift_book_access_policy.dart';
import 'drift_idempotency_store.dart';
import 'drift_operation_persistence_coordinator.dart';
import 'drift_persistence_mappers.dart';
import 'drift_time_zone_resolver.dart';
import 'wafferly_database_holder.dart';

/// The Drift-path Engine (Phase 3 Steps 4a/4b). Only
/// [DriftFinancialEngineFactory] can create it. Every call carries the
/// required [OperationScope] (D2).
///
/// Not wired into `main.dart`, the bootstrap, UI or any application caller;
/// Hive remains the source of truth.
final class DriftFinancialEngine {
  DriftFinancialEngine._(this._engine, this._accountOpening, this._bookAccess);

  final FinancialOperationEngine _engine;
  final DriftAccountOpeningService _accountOpening;
  final DriftBookAccessPolicy _bookAccess;

  Future<OperationResult> execute(
    FinancialOperation operation,
    ExecutionContext context, {
    required OperationScope scope,
  }) async {
    // Owner decision D4: an Opening Balance exists only as part of Account
    // creation ([openAccount]). A standalone one fails closed before any
    // read or write.
    if (operation.operationKind == OperationKind.openingBalance) {
      return OperationFailed(
        error: DriftOperationNotYetSupportedException(operation.operationKind),
      );
    }
    // D-13 §5 step 1: authorization comes before the Engine and its Guard, so
    // a denied request can neither replay a stored result nor share an
    // in-flight one. A failed check is not an allowed one.
    final DriftBookAccess access;
    try {
      access = await _bookAccess.check(scope);
    } catch (error) {
      return OperationFailed(error: error);
    }
    return switch (access) {
      DriftBookAccess.denied => const OperationRejected(
        reason: bookAccessDeniedReason,
      ),
      DriftBookAccess.bookNotFound => const OperationRejected(
        reason: bookNotFoundReason,
      ),
      DriftBookAccess.allowed => await _engine.execute(
        operation,
        context,
        scope: scope,
      ),
    };
  }

  /// Creates a user Account with its Ledger Account, Tracking Start and, for
  /// a positive opening, its D-13 Opening Balance in ONE transaction (Step
  /// 4b, Option B). The service checks Book access inside that transaction.
  Future<DriftAccountOpeningResult> openAccount(
    DriftAccountOpeningRequest request,
    ExecutionContext context, {
    required OperationScope scope,
  }) => _accountOpening.openAccount(request, context, scope: scope);
}

/// The single composition point of the Drift path. It pairs, and only it may
/// pair, the holder's database, the Drift coordinator/executor, a dedicated
/// Drift idempotency store and Guard, the account-opening service and the
/// D-13 First Slice policy.
final class DriftFinancialEngineFactory {
  const DriftFinancialEngineFactory._();

  /// [holder] must already be opened; its exact database instance is used
  /// (no second connection). [timeZoneResolver] and [utcClock] are required
  /// and have no default (D8).
  static DriftFinancialEngine create({
    required WafferlyDatabaseHolder holder,
    required BookTimeZoneResolver timeZoneResolver,
    required DateTime Function() utcClock,
    TraceabilityPort? traceabilityPort,
  }) {
    final database = holder.database;
    if (holder.state != WafferlyDatabaseState.opened || database == null) {
      throw StateError(
        'The Drift financial engine requires an opened WafferlyDatabaseHolder.',
      );
    }

    // Dedicated store and Guard: never the Hive store or a shared instance.
    final idempotencyGuard = IdempotencyGuard(
      store: DriftIdempotencyStore(database),
    );
    final openingBalanceExpectations = DriftOpeningBalanceExpectations();
    final executor = DriftFinancialExecutor(
      DriftOperationPersistenceCoordinator(
        database: database,
        timeZoneResolver: timeZoneResolver,
        utcClock: utcClock,
        // Read-only use: re-validates a D-2 key committed by another Engine
        // instance inside the coordinator's transaction.
        committedResults: DriftIdempotencyStore(database),
        openingBalanceExpectations: openingBalanceExpectations,
      ),
    );

    final engine = FinancialOperationEngine(
      interpreter: const DefaultFinancialInterpreter(),
      domainGuardPipeline: const DomainGuardPipeline(),
      planner: DefaultFinancialPlanner(
        chartOfAccounts: ChartOfAccounts(
          mappings: [
            for (final category in expenseCategories)
              AccountMapping(
                categoryId: category.id,
                accountId: driftExpenseAccountSymbol,
              ),
          ],
        ),
      ),
      integrityChecker: const DefaultFinancialIntegrityChecker(),
      executor: executor,
      idempotencyGuard: idempotencyGuard,
      traceabilityPort: traceabilityPort ?? MemoryTraceabilityPort(),
      namespacePolicy: const OperationNamespacePolicy.d13FirstSlice(),
    );
    final accountOpening = DriftAccountOpeningService(
      database: database,
      engine: engine,
      openingBalanceExpectations: openingBalanceExpectations,
      timeZoneResolver: timeZoneResolver,
      utcClock: utcClock,
    );
    return DriftFinancialEngine._(
      engine,
      accountOpening,
      DriftBookAccessPolicy(database),
    );
  }
}
