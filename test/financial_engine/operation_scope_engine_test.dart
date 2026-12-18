// Phase 3 Step 4a: Engine scope rules (D1, D2, D3) with a recording scoped
// executor. The Hive path (unscoped executor, no scope) is unchanged.
import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/core/money/money.dart';
import 'package:wafferly/financial_engine/commands/expense/expense_intent.dart';
import 'package:wafferly/financial_engine/commands/income/income_intent.dart';
import 'package:wafferly/financial_engine/commands/shared/transaction_metadata.dart';
import 'package:wafferly/financial_engine/domain_guard/domain_guard_pipeline.dart';
import 'package:wafferly/financial_engine/engine/financial_operation_engine.dart';
import 'package:wafferly/financial_engine/execution/default_financial_executor.dart';
import 'package:wafferly/financial_engine/execution/financial_execution_summary.dart';
import 'package:wafferly/financial_engine/execution/financial_executor.dart';
import 'package:wafferly/financial_engine/execution/memory_financial_unit_of_work.dart';
import 'package:wafferly/financial_engine/execution/mutation_handler_registry.dart';
import 'package:wafferly/financial_engine/execution/operation_execution_envelope.dart';
import 'package:wafferly/financial_engine/execution_context/execution_context.dart';
import 'package:wafferly/financial_engine/idempotency/financial_operation_fingerprint.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_guard.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_record.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_store.dart';
import 'package:wafferly/financial_engine/idempotency/operation_identity_key.dart';
import 'package:wafferly/financial_engine/integrity/default_financial_integrity_checker.dart';
import 'package:wafferly/financial_engine/interpretation/default_financial_interpreter.dart';
import 'package:wafferly/financial_engine/memory/memory_idempotency_store.dart';
import 'package:wafferly/financial_engine/memory/memory_traceability_port.dart';
import 'package:wafferly/financial_engine/mutations/create_transaction_mutation.dart';
import 'package:wafferly/financial_engine/mutations/journal_entry_mutation.dart';
import 'package:wafferly/financial_engine/operations/expense_operation.dart';
import 'package:wafferly/financial_engine/operations/income_operation.dart';
import 'package:wafferly/financial_engine/operations/operation_kind.dart';
import 'package:wafferly/financial_engine/operations/operation_namespace.dart';
import 'package:wafferly/financial_engine/planning/account_mapping.dart';
import 'package:wafferly/financial_engine/planning/chart_of_accounts.dart';
import 'package:wafferly/financial_engine/planning/default_financial_planner.dart';
import 'package:wafferly/financial_engine/planning/financial_execution_plan.dart';
import 'package:wafferly/financial_engine/policies/operation_namespace_policy.dart';
import 'package:wafferly/financial_engine/results/operation_result.dart';

final class _RecordingStore implements IdempotencyStore {
  final _inner = MemoryIdempotencyStore();
  final List<String> findKeys = [];
  int saveCalls = 0;

  @override
  Future<IdempotencyRecord?> findRecord(String key) {
    findKeys.add(key);
    return _inner.findRecord(key);
  }

  @override
  Future<void> saveRecord(IdempotencyRecord record) {
    saveCalls++;
    return _inner.saveRecord(record);
  }
}

final class _RecordingScopedExecutor implements ScopedFinancialExecutor {
  final List<(FinancialExecutionPlan, OperationExecutionEnvelope)> scoped = [];
  int unscopedCalls = 0;

  @override
  Future<OperationResult> execute(FinancialExecutionPlan plan) async {
    unscopedCalls++;
    return OperationFailed(error: StateError('unscoped'));
  }

  @override
  Future<OperationResult> executeScoped(
    FinancialExecutionPlan plan,
    OperationExecutionEnvelope envelope,
  ) async {
    scoped.add((plan, envelope));
    return const OperationSucceeded(
      summary: FinancialExecutionSummary(
        createdTransactionIds: ['txn-1'],
        balanceChanges: {},
        createdMutationIds: [],
      ),
    );
  }
}

const _planner = DefaultFinancialPlanner(
  chartOfAccounts: ChartOfAccounts(
    mappings: [
      AccountMapping(categoryId: 'dailyTransport', accountId: 'expense_account'),
      AccountMapping(categoryId: 'salary', accountId: 'income_account'),
    ],
  ),
);

FinancialOperationEngine _engine({
  required FinancialExecutor executor,
  required IdempotencyStore store,
  required MemoryTraceabilityPort traces,
  OperationNamespacePolicy policy =
      const OperationNamespacePolicy.d13FirstSlice(),
}) => FinancialOperationEngine(
  interpreter: const DefaultFinancialInterpreter(),
  domainGuardPipeline: const DomainGuardPipeline(),
  planner: _planner,
  integrityChecker: const DefaultFinancialIntegrityChecker(),
  executor: executor,
  idempotencyGuard: IdempotencyGuard(store: store),
  traceabilityPort: traces,
  namespacePolicy: policy,
);

ExecutionContext _ctx(String key) => ExecutionContext(idempotencyKey: key);

TransactionMetadata _metadata() => TransactionMetadata(
  occurredAt: DateTime.utc(2026, 12, 17),
  paymentMethod: 'cash',
  currencyCode: 'EGP',
);

ExpenseOperation _expense(ExecutionContext ctx) => ExpenseOperation(
  intent: ExpenseIntent(
    sourceAccountId: 'wallet',
    amount: Money.parse('10'),
    categoryId: 'dailyTransport',
    isExceptional: false,
  ),
  metadata: _metadata(),
  context: ctx,
);

final _scope = OperationScope(bookId: 'b1', initiatedByPrincipalId: 'p1');

void main() {
  test('scoped Engine without a scope is rejected before any effect',
      () async {
    final store = _RecordingStore();
    final executor = _RecordingScopedExecutor();
    final traces = MemoryTraceabilityPort();
    final ctx = _ctx('op-1');

    final result = await _engine(
      executor: executor,
      store: store,
      traces: traces,
    ).execute(_expense(ctx), ctx);

    expect((result as OperationRejected).reason, operationScopeRequiredReason);
    expect(store.findKeys, isEmpty);
    expect(executor.scoped, isEmpty);
    expect(traces.records, isEmpty);
  });

  test('a scope passed to the Hive (unscoped) Engine is rejected', () async {
    final store = _RecordingStore();
    final traces = MemoryTraceabilityPort();
    final ctx = _ctx('op-1');

    final result = await _engine(
      executor: const DefaultFinancialExecutor(
        registry: MutationHandlerRegistry(),
        unitOfWork: MemoryFinancialUnitOfWork(),
      ),
      store: store,
      traces: traces,
      policy: const OperationNamespacePolicy.unrestricted(),
    ).execute(_expense(ctx), ctx, scope: _scope);

    expect(
      (result as OperationRejected).reason,
      operationScopeNotSupportedReason,
    );
    expect(store.findKeys, isEmpty);
    expect(traces.records, isEmpty);
  });

  test('scoped Engine requires a non-empty operation id (D1)', () async {
    final store = _RecordingStore();
    final executor = _RecordingScopedExecutor();
    final ctx = _ctx('  ');

    final result = await _engine(
      executor: executor,
      store: store,
      traces: MemoryTraceabilityPort(),
    ).execute(_expense(ctx), ctx, scope: _scope);

    expect((result as OperationRejected).reason, operationIdRequiredReason);
    expect(store.findKeys, isEmpty);
    expect(executor.scoped, isEmpty);
  });

  test('scoped Engine with a permissive policy still rejects kinds that have '
      'no D-13 namespace', () async {
    final store = _RecordingStore();
    final executor = _RecordingScopedExecutor();
    final ctx = _ctx('op-income');

    final result = await _engine(
      executor: executor,
      store: store,
      traces: MemoryTraceabilityPort(),
      policy: const OperationNamespacePolicy.unrestricted(),
    ).execute(
      IncomeOperation(
        intent: IncomeIntent(
          sourceAccountId: 'wallet',
          amount: Money.parse('5'),
          categoryId: 'salary',
          isExceptional: false,
        ),
        metadata: _metadata(),
        context: ctx,
      ),
      ctx,
      scope: _scope,
    );

    expect(
      (result as OperationRejected).reason,
      'operation_namespace_not_allowed:income',
    );
    expect(store.findKeys, isEmpty);
    expect(executor.scoped, isEmpty);
  });

  test('scoped execution passes the typed envelope, keys the Guard by the D-2 '
      'tuple and never uses the Planner placeholders', () async {
    final store = _RecordingStore();
    final executor = _RecordingScopedExecutor();
    final traces = MemoryTraceabilityPort();
    final ctx = _ctx('op-envelope');
    final operation = _expense(ctx);

    final result = await _engine(
      executor: executor,
      store: store,
      traces: traces,
    ).execute(operation, ctx, scope: _scope);

    expect(result, isA<OperationSucceeded>());
    expect(executor.unscopedCalls, 0);
    final (plan, envelope) = executor.scoped.single;
    expect(envelope.kind, OperationKind.expense);
    expect(envelope.namespace, OperationNamespace.expense);
    expect(envelope.operationId, 'op-envelope');
    expect(envelope.scope, same(_scope));
    expect(envelope.context, same(ctx));
    expect(
      envelope.requestFingerprint,
      FinancialOperationFingerprint.compute(
        operation: operation,
        executionContext: ctx,
      ),
    );
    // The plan still carries the placeholders; the envelope replaces them.
    expect(plan.operationId, 'operation');
    expect(plan.idempotencyKey, 'temporary');
    expect(
      plan.mutations.map((m) => m.runtimeType).toList(),
      [JournalEntryMutation, CreateTransactionMutation],
    );

    expect(store.findKeys, [
      OperationIdentityKey(
        bookId: 'b1',
        namespace: OperationNamespace.expense,
        operationId: 'op-envelope',
      ).encode(),
    ]);
    expect(store.saveCalls, 1);
    expect(traces.records.values.single.operationId, 'op-envelope');
  });

  test('in flight, the same D-2 key from another Principal is a conflict '
      'before any store access and does not share the first Future', () async {
    final store = _RecordingStore();
    final executor = _RecordingScopedExecutor();
    final traces = MemoryTraceabilityPort();
    final engine = _engine(executor: executor, store: store, traces: traces);
    final ctx = _ctx('op-inflight');

    final firstFuture = engine.execute(_expense(ctx), ctx, scope: _scope);
    final secondFuture = engine.execute(
      _expense(ctx),
      ctx,
      scope: OperationScope(bookId: 'b1', initiatedByPrincipalId: 'p2'),
    );
    final first = await firstFuture;
    final second = await secondFuture;

    expect(first, isA<OperationSucceeded>());
    expect(second, isA<OperationFailed>());
    expect(
      (second as OperationFailed).error.toString(),
      contains('IdempotencyConflictException'),
    );
    // Only the first call reached the store and the executor.
    expect(store.findKeys, hasLength(1));
    expect(store.saveCalls, 1);
    expect(executor.scoped, hasLength(1));
    expect(executor.scoped.single.$2.scope.initiatedByPrincipalId, 'p1');
  });

  test('the Hive path still compares the plain fingerprint under the plain '
      'key', () async {
    final store = _RecordingStore();
    final ctx = _ctx('op-hive');
    final operation = _expense(ctx);
    const cached = OperationSucceeded(
      summary: FinancialExecutionSummary(
        createdTransactionIds: ['txn-cached'],
        balanceChanges: {},
        createdMutationIds: [],
      ),
    );
    // A record saved under the plain key with the plain fingerprint replays
    // only if the Hive path still uses both unchanged.
    await store.saveRecord(
      IdempotencyRecord(
        key: 'op-hive',
        requestFingerprint: FinancialOperationFingerprint.compute(
          operation: operation,
          executionContext: ctx,
        ),
        result: cached,
      ),
    );

    final result = await _engine(
      executor: const DefaultFinancialExecutor(
        registry: MutationHandlerRegistry(),
        unitOfWork: MemoryFinancialUnitOfWork(),
      ),
      store: store,
      traces: MemoryTraceabilityPort(),
      policy: const OperationNamespacePolicy.unrestricted(),
    ).execute(operation, ctx);

    expect(result, same(cached));
    expect(store.findKeys, ['op-hive']);
  });
}
