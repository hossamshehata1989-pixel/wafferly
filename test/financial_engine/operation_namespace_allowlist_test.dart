// Phase 3 Step 3 — D-13 path-scoped allow-list in FinancialOperationEngine.
//
// Drift-path Engines are built directly with
// `OperationNamespacePolicy.d13FirstSlice()` and recording collaborators. The
// UnitOfWork spy is wired through the real DefaultFinancialExecutor, and the
// positive tests prove that wiring before the negative tests rely on it.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:wafferly/bootstrap/financial_engine_bootstrap.dart';
import 'package:wafferly/constants/transaction_constants.dart';
import 'package:wafferly/core/money/money.dart';
import 'package:wafferly/core/planning/infrastructure/repositories/memory_allocation_repository.dart';
import 'package:wafferly/core/planning/services/available_balance_projection_service.dart';
import 'package:wafferly/financial_engine/commands/balance_reconciliation/balance_reconciliation_intent.dart';
import 'package:wafferly/financial_engine/commands/balance_reconciliation/reconciliation_reason.dart';
import 'package:wafferly/financial_engine/commands/correction/correction_intent.dart';
import 'package:wafferly/financial_engine/commands/correction/deletion_transaction_intent.dart';
import 'package:wafferly/financial_engine/commands/credit_card/credit_card_charge_intent.dart';
import 'package:wafferly/financial_engine/commands/expense/expense_intent.dart';
import 'package:wafferly/financial_engine/commands/income/income_intent.dart';
import 'package:wafferly/financial_engine/commands/opening_balance/opening_balance_intent.dart';
import 'package:wafferly/financial_engine/commands/shared/transaction_metadata.dart';
import 'package:wafferly/financial_engine/commands/transfer/transfer_intent.dart';
import 'package:wafferly/financial_engine/domain/financial_transaction_record.dart';
import 'package:wafferly/financial_engine/domain_guard/domain_guard_pipeline.dart';
import 'package:wafferly/financial_engine/engine/financial_operation_engine.dart';
import 'package:wafferly/financial_engine/execution/default_financial_executor.dart';
import 'package:wafferly/financial_engine/execution/financial_mutation_handler.dart';
import 'package:wafferly/financial_engine/execution/financial_transaction_context.dart';
import 'package:wafferly/financial_engine/execution/financial_unit_of_work.dart';
import 'package:wafferly/financial_engine/execution/memory_financial_unit_of_work.dart';
import 'package:wafferly/financial_engine/execution/mutation_handler_registry.dart';
import 'package:wafferly/financial_engine/execution_context/execution_context.dart';
import 'package:wafferly/financial_engine/idempotency/financial_operation_fingerprint.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_guard.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_record.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_store.dart';
import 'package:wafferly/financial_engine/integrity/default_financial_integrity_checker.dart';
import 'package:wafferly/financial_engine/interpretation/default_financial_interpreter.dart';
import 'package:wafferly/financial_engine/interpretation/financial_interpreter.dart';
import 'package:wafferly/financial_engine/interpretation/normalized_intent.dart';
import 'package:wafferly/financial_engine/memory/memory_idempotency_store.dart';
import 'package:wafferly/financial_engine/memory/memory_traceability_port.dart';
import 'package:wafferly/financial_engine/mutations/create_correction_mutation.dart';
import 'package:wafferly/financial_engine/mutations/create_transaction_mutation.dart';
import 'package:wafferly/financial_engine/mutations/goal_activity_mutation.dart';
import 'package:wafferly/financial_engine/mutations/invalidate_transaction_mutation.dart';
import 'package:wafferly/financial_engine/mutations/journal_entry_mutation.dart';
import 'package:wafferly/financial_engine/mutations/release_allocation_mutation.dart';
import 'package:wafferly/financial_engine/operations/balance_reconciliation_operation.dart';
import 'package:wafferly/financial_engine/operations/commitment_payment_operation.dart';
import 'package:wafferly/financial_engine/operations/correction_financial_operation.dart';
import 'package:wafferly/financial_engine/operations/create_allocation_mutation.dart';
import 'package:wafferly/financial_engine/operations/create_goal_allocation_operation.dart';
import 'package:wafferly/financial_engine/operations/credit_card_charge_operation.dart';
import 'package:wafferly/financial_engine/operations/credit_card_payment_operation.dart';
import 'package:wafferly/financial_engine/operations/deletion_operation.dart';
import 'package:wafferly/financial_engine/operations/expense_operation.dart';
import 'package:wafferly/financial_engine/operations/financial_operation.dart';
import 'package:wafferly/financial_engine/operations/goal_saving_transfer_operation.dart';
import 'package:wafferly/financial_engine/operations/goal_transfer_operation.dart';
import 'package:wafferly/financial_engine/operations/income_operation.dart';
import 'package:wafferly/financial_engine/operations/opening_balance_operation.dart';
import 'package:wafferly/financial_engine/operations/operation_kind.dart';
import 'package:wafferly/financial_engine/operations/operation_namespace.dart';
import 'package:wafferly/financial_engine/operations/transfer_operation.dart';
import 'package:wafferly/financial_engine/planning/account_mapping.dart';
import 'package:wafferly/financial_engine/planning/chart_of_accounts.dart';
import 'package:wafferly/financial_engine/planning/default_financial_planner.dart';
import 'package:wafferly/financial_engine/planning/financial_execution_plan.dart';
import 'package:wafferly/financial_engine/planning/financial_planner.dart';
import 'package:wafferly/financial_engine/planning/planning_context.dart';
import 'package:wafferly/financial_engine/policies/operation_namespace_policy.dart';
import 'package:wafferly/financial_engine/ports/traceability_port.dart';
import 'package:wafferly/financial_engine/results/operation_result.dart';
import 'package:wafferly/financial_engine/traceability/traceability_record.dart';
import 'package:wafferly/models/account.dart';
import 'package:wafferly/models/enums/account_enums.dart';
import 'package:wafferly/models/enums/entry_type.dart';
import 'package:wafferly/models/enums/ledger_account_type.dart';
import 'package:wafferly/models/enums/ledger_purpose.dart';
import 'package:wafferly/models/ledger_account.dart';
import 'package:wafferly/models/ledger_entry.dart';
import 'package:wafferly/models/transaction.dart';
import 'package:wafferly/services/balance_service.dart';
import 'package:wafferly/services/ledger_account_seeder.dart';

// ---------------------------------------------------------------------------
// Operation samples (same shapes as financial_operation_fingerprint_test.dart)
// ---------------------------------------------------------------------------

final _occurredAt = DateTime(2026, 10, 30, 12, 30);

/// Same attribution as financial_operation_fingerprint_test.dart, so that
/// `_allOperations` with key `golden-key` reproduces the captured inputs.
ExecutionContext _context(String key) => ExecutionContext(
  idempotencyKey: key,
  actorMemberId: 'owner',
  source: 'manual',
  commandType: 'FingerprintTest',
);

TransactionMetadata _metadata() => TransactionMetadata(
  occurredAt: _occurredAt,
  paymentMethod: 'cash',
  currencyCode: 'EGP',
);

FinancialTransactionRecord _record({
  String transactionId = 'txn-1',
  String type = 'expense',
  String categoryId = 'dailyTransport',
}) => FinancialTransactionRecord(
  transactionId: transactionId,
  type: type,
  fromAccountId: 'wallet',
  categoryId: categoryId,
  amount: Money.parse('20.50'),
  currencyCode: 'EGP',
  paymentMethod: 'cash',
  occurredAt: _occurredAt,
  note: 'record note',
  isExceptional: false,
  source: 'manual',
  actorMemberId: 'owner',
);

ExpenseOperation _expense(ExecutionContext ctx) => ExpenseOperation(
  intent: ExpenseIntent(
    sourceAccountId: 'wallet',
    amount: Money.parse('25.75'),
    categoryId: 'dailyTransport',
    isExceptional: false,
    actorMemberId: 'owner',
  ),
  metadata: _metadata(),
  context: ctx,
);

OpeningBalanceOperation _openingBalance(ExecutionContext ctx) =>
    OpeningBalanceOperation(
      intent: OpeningBalanceIntent(
        accountId: 'wallet',
        amount: Money.parse('100'),
        isLiability: false,
      ),
      metadata: _metadata(),
      context: ctx,
    );

IncomeOperation _income(ExecutionContext ctx) => IncomeOperation(
  intent: IncomeIntent(
    sourceAccountId: 'wallet',
    amount: Money.parse('1000'),
    categoryId: 'salary',
    isExceptional: false,
    actorMemberId: 'owner',
  ),
  metadata: _metadata(),
  context: ctx,
);

TransferOperation _transfer(ExecutionContext ctx) => TransferOperation(
  intent: TransferIntent(
    fromAccountId: 'wallet',
    toAccountId: 'savings',
    amount: Money.parse('15'),
  ),
  metadata: _metadata(),
  context: ctx,
);

CorrectionOperation _correctionOf(
  ExecutionContext ctx, {
  required String originalType,
  required String categoryId,
}) => CorrectionOperation(
  intent: CorrectionIntent(
    transactionId: 'txn-original',
    before: _record(
      transactionId: 'txn-original',
      type: originalType,
      categoryId: categoryId,
    ),
    after: _record(
      transactionId: 'txn-original',
      type: originalType,
      categoryId: categoryId,
    ),
  ),
  metadata: _metadata(),
  context: ctx,
);

DeleteOperation _deletionOf(
  ExecutionContext ctx, {
  required String originalType,
}) => DeleteOperation(
  intent: DeleteTransactionIntent(
    transaction: Transaction(
      id: 'txn-original',
      amount: 20.5,
      type: originalType,
      fromAccountId: 'wallet',
      categoryId: 'dailyTransport',
      date: _occurredAt,
      paymentMethod: 'cash',
      currencyCode: 'EGP',
      actorMemberId: 'owner',
    ),
  ),
  metadata: _metadata(),
  context: ctx,
);

/// One instance of each of the 13 operation classes, keyed by expected kind.
/// Shapes and values are identical to `allSupportedOperations` in
/// financial_operation_fingerprint_test.dart (inputs of the golden values).
Map<OperationKind, FinancialOperation> _allOperations(ExecutionContext ctx) => {
  OperationKind.balanceReconciliation: BalanceReconciliationOperation(
    intent: BalanceReconciliationIntent(
      accountId: 'wallet',
      systemBalance: Money.parse('100'),
      observedBalance: Money.parse('125'),
      isLiability: false,
      reason: ReconciliationReason.other,
    ),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.commitmentPayment: CommitmentPaymentOperation(
    sourceAccountId: 'wallet',
    liabilityAccountId: 'loan',
    commitmentId: 'commitment-1',
    amount: Money.parse('50'),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.correction: CorrectionOperation(
    intent: CorrectionIntent(
      transactionId: 'txn-1',
      before: _record(),
      after: _record(categoryId: 'bills'),
    ),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.createGoalAllocation: CreateGoalAllocationOperation(
    accountId: 'wallet',
    goalId: 'goal-1',
    amount: Money.parse('10'),
    occurredAt: _occurredAt,
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.creditCardCharge: CreditCardChargeOperation(
    intent: CreditCardChargeIntent(
      creditCardAccountId: 'card-1',
      categoryId: 'supermarket',
      subCategoryId: 'groceries',
      amount: Money.parse('75'),
      isExceptional: false,
      actorMemberId: 'owner',
    ),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.creditCardPayment: CreditCardPaymentOperation(
    sourceAssetAccountId: 'wallet',
    creditCardAccountId: 'card-1',
    amount: Money.parse('75'),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.deletion: DeleteOperation(
    intent: DeleteTransactionIntent(
      transaction: Transaction(
        id: 'txn-delete-1',
        amount: 20.5,
        type: 'expense',
        fromAccountId: 'wallet',
        categoryId: 'dailyTransport',
        date: _occurredAt,
        paymentMethod: 'cash',
        currencyCode: 'EGP',
        actorMemberId: 'owner',
      ),
    ),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.expense: _expense(ctx),
  OperationKind.goalSavingTransfer: GoalSavingTransferOperation(
    sourceAccountId: 'wallet',
    savingsAccountId: 'savings',
    goalId: 'goal-1',
    amount: Money.parse('30'),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.goalTransfer: GoalTransferOperation(
    sourceAccountId: 'wallet',
    savingsAccountId: 'savings',
    goalId: 'goal-1',
    amount: Money.parse('30'),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.income: _income(ctx),
  OperationKind.openingBalance: _openingBalance(ctx),
  OperationKind.transfer: _transfer(ctx),
};

/// The discriminator strings in FinancialOperationFingerprint._operationType
/// (lib/financial_engine/idempotency/financial_operation_fingerprint.dart),
/// copied verbatim. The fingerprint file is not edited in Step 3.
const Map<Type, String> _fingerprintDiscriminators = {
  BalanceReconciliationOperation: 'balance_reconciliation',
  CommitmentPaymentOperation: 'commitment_payment',
  CorrectionOperation: 'correction',
  CreateGoalAllocationOperation: 'create_goal_allocation',
  CreditCardChargeOperation: 'credit_card_charge',
  CreditCardPaymentOperation: 'credit_card_payment',
  DeleteOperation: 'deletion',
  ExpenseOperation: 'expense',
  GoalSavingTransferOperation: 'goal_saving_transfer',
  GoalTransferOperation: 'goal_transfer',
  IncomeOperation: 'income',
  OpeningBalanceOperation: 'opening_balance',
  TransferOperation: 'transfer',
};

/// SHA-256 fingerprints of `_allOperations(_context('golden-key'))`, captured
/// at HEAD 3a9b04f before any Step 3 code change.
const Map<OperationKind, String> _goldenFingerprints = {
  OperationKind.balanceReconciliation:
      '0010b2990bb87ed2ae598d44203a8696047358e3a674ca50b32b9b38ffa172dd',
  OperationKind.commitmentPayment:
      'b9aced221c46c7d18738dbb28471744eeb8db3c58dc4f9f495d68afc0cfd53c5',
  OperationKind.correction:
      '25295524b43535fffff364d0a7a53be34a45e7ada32ad5f4b9861c2d70d13173',
  OperationKind.createGoalAllocation:
      '10531d1f5b6457a3e88021519588ec194d8c5dc227ebbc9890789926dc71c712',
  OperationKind.creditCardCharge:
      '61d0824bc23408d7e02cd58419896ce9987741c099e84495265bf869d1b80a97',
  OperationKind.creditCardPayment:
      'ede4bb295d775b716ffabb6015a4c710a2a10c61ad0765c056e165c1db5f2b07',
  OperationKind.deletion:
      'ebb943baac6a9fa67831509beb7c4ec3f5af716b7e89641826fd2beaa021546c',
  OperationKind.expense:
      '34e45dc3847f01c45f1620ffb818fdf2f620a48fc193d0caeff0735ac957e9b6',
  OperationKind.goalSavingTransfer:
      '3ac81730cc7f4724d1ae5e744e0e5d587a15af88f8e4f21c2708e029fcee1021',
  OperationKind.goalTransfer:
      'f6338e338549a0bec9931b3a971b08427b4ed62e2b6c68034474515f0937f484',
  OperationKind.income:
      'bca316d7ed4c9d21f9039460c35de22b6e6f1ccd6885d12463a83313480bcce2',
  OperationKind.openingBalance:
      '78f53ac4a66d0098d7272991fd8bacea5c913b2599746223715cd363abc0effc',
  OperationKind.transfer:
      '7c1ad2ab7c7fde35d966cee066bca81e8a82989af88ce6bb76e54162e8b64504',
};

String _reasonFor(OperationKind kind) =>
    '$operationNamespaceNotAllowedReason:${kind.wireName}';

// ---------------------------------------------------------------------------
// Recording collaborators
// ---------------------------------------------------------------------------

final class _RecordingStore implements IdempotencyStore {
  final MemoryIdempotencyStore _inner = MemoryIdempotencyStore();
  int findCalls = 0;
  int saveCalls = 0;

  @override
  Future<IdempotencyRecord?> findRecord(String key) {
    findCalls++;
    return _inner.findRecord(key);
  }

  @override
  Future<void> saveRecord(IdempotencyRecord record) {
    saveCalls++;
    return _inner.saveRecord(record);
  }
}

final class _RecordingInterpreter implements FinancialInterpreter {
  final FinancialInterpreter _inner = const DefaultFinancialInterpreter();
  int calls = 0;

  @override
  NormalizedIntent interpret(FinancialOperation operation) {
    calls++;
    return _inner.interpret(operation);
  }
}

final class _RecordingPlanner implements FinancialPlanner {
  final FinancialPlanner _inner = const DefaultFinancialPlanner(
    chartOfAccounts: ChartOfAccounts(
      mappings: [
        AccountMapping(
          categoryId: 'dailyTransport',
          accountId: 'expense_account',
        ),
        AccountMapping(categoryId: 'salary', accountId: 'income_account'),
      ],
    ),
  );
  int calls = 0;

  @override
  Future<FinancialExecutionPlan> build(PlanningContext context) {
    calls++;
    return _inner.build(context);
  }
}

/// Wraps the real MemoryFinancialUnitOfWork; injected into the real
/// DefaultFinancialExecutor that the Engine under test uses.
final class _RecordingUnitOfWork implements FinancialUnitOfWork {
  final FinancialUnitOfWork _inner = const MemoryFinancialUnitOfWork();
  int calls = 0;

  @override
  Future<void> execute(
    Future<void> Function(FinancialTransactionContext context) action,
  ) {
    calls++;
    return _inner.execute(action);
  }
}

final class _RecordingHandler implements FinancialMutationHandler<Object> {
  final List<Object> executed;

  _RecordingHandler(this.executed);

  @override
  Future<void> execute(
    Object mutation,
    FinancialTransactionContext context,
  ) async {
    executed.add(mutation);
  }
}

final class _RecordingTracePort implements TraceabilityPort {
  final MemoryTraceabilityPort _inner = MemoryTraceabilityPort();
  final List<TraceabilityRecord> saved = [];

  @override
  Future<void> save(TraceabilityRecord record) {
    saved.add(record);
    return _inner.save(record);
  }

  @override
  Future<TraceabilityRecord?> findById(String traceId) =>
      _inner.findById(traceId);

  @override
  Future<List<TraceabilityRecord>> findByIdempotencyKey(String key) =>
      _inner.findByIdempotencyKey(key);

  @override
  Future<List<TraceabilityRecord>> findByTransactionId(String transactionId) =>
      _inner.findByTransactionId(transactionId);
}

final class _Harness {
  final store = _RecordingStore();
  final interpreter = _RecordingInterpreter();
  final planner = _RecordingPlanner();
  final unitOfWork = _RecordingUnitOfWork();
  final traces = _RecordingTracePort();
  final List<Object> handledMutations = [];
  late final IdempotencyGuard guard = IdempotencyGuard(store: store);

  FinancialOperationEngine engine(OperationNamespacePolicy policy) {
    final handler = _RecordingHandler(handledMutations);
    return FinancialOperationEngine(
      interpreter: interpreter,
      domainGuardPipeline: const DomainGuardPipeline(),
      planner: planner,
      integrityChecker: const DefaultFinancialIntegrityChecker(),
      executor: DefaultFinancialExecutor(
        registry: MutationHandlerRegistry(
          handlers: {
            JournalEntryMutation: handler,
            CreateTransactionMutation: handler,
            CreateCorrectionMutation: handler,
            InvalidateTransactionMutation: handler,
            CreateAllocationMutation: handler,
            ReleaseAllocationMutation: handler,
            GoalActivityMutation: handler,
          },
        ),
        unitOfWork: unitOfWork,
      ),
      idempotencyGuard: guard,
      traceabilityPort: traces,
      namespacePolicy: policy,
    );
  }

  FinancialOperationEngine get drift =>
      engine(const OperationNamespacePolicy.d13FirstSlice());

  void expectNoSideEffects(String reason) {
    expect(store.findCalls, 0, reason: '$reason: findRecord');
    expect(store.saveCalls, 0, reason: '$reason: saveRecord');
    expect(interpreter.calls, 0, reason: '$reason: interpreter');
    expect(planner.calls, 0, reason: '$reason: planner');
    expect(unitOfWork.calls, 0, reason: '$reason: unit of work');
    expect(handledMutations, isEmpty, reason: '$reason: mutation handlers');
    expect(traces.saved, isEmpty, reason: '$reason: trace writes');
  }
}

void main() {
  group('Drift path (d13FirstSlice) — admitted kinds', () {
    for (final entry in <String, FinancialOperation Function(ExecutionContext)>{
      'ExpenseOperation': _expense,
      'OpeningBalanceOperation': _openingBalance,
    }.entries) {
      test('${entry.key} runs the full pipeline through the spied UoW', () async {
        final harness = _Harness();
        final ctx = _context('admitted-${entry.key}');

        final result = await harness.drift.execute(entry.value(ctx), ctx);

        expect(result, isA<OperationSucceeded>());
        // Wiring proof: the spies observed the real pipeline and executor.
        expect(harness.store.findCalls, 1);
        expect(harness.store.saveCalls, 1);
        expect(harness.interpreter.calls, 1);
        expect(harness.planner.calls, 1);
        expect(harness.unitOfWork.calls, 1);
        // Exact mutation list and order handed to the executor.
        expect(
          harness.handledMutations.map((m) => m.runtimeType).toList(),
          [JournalEntryMutation, CreateTransactionMutation],
        );
        expect(harness.traces.saved, hasLength(1));
        expect(harness.traces.saved.single.status, 'succeeded');
      });
    }
  });

  group('Drift path (d13FirstSlice) — rejected kinds', () {
    test('IncomeOperation is rejected with zero side effects', () async {
      final harness = _Harness();
      final ctx = _context('reject-income');

      final result = await harness.drift.execute(_income(ctx), ctx);

      expect(result, isA<OperationRejected>());
      expect(
        (result as OperationRejected).reason,
        'operation_namespace_not_allowed:income',
      );
      harness.expectNoSideEffects('income');
    });

    test('TransferOperation is rejected with zero side effects', () async {
      final harness = _Harness();
      final ctx = _context('reject-transfer');

      final result = await harness.drift.execute(_transfer(ctx), ctx);

      expect(
        (result as OperationRejected).reason,
        'operation_namespace_not_allowed:transfer',
      );
      harness.expectNoSideEffects('transfer');
    });

    test('all 11 non-D-13 kinds are rejected with zero side effects, '
        'and leave no in-flight reservation', () async {
      final nonD13 = OperationKind.values
          .where(
            (k) => k != OperationKind.expense && k != OperationKind.openingBalance,
          )
          .toList();
      expect(nonD13, hasLength(11));

      for (final kind in nonD13) {
        final harness = _Harness();
        final ctx = _context('reject-${kind.wireName}');
        final operation = _allOperations(ctx)[kind]!;

        final result = await harness.drift.execute(operation, ctx);

        expect(result, isA<OperationRejected>(), reason: kind.wireName);
        expect(
          (result as OperationRejected).reason,
          _reasonFor(kind),
          reason: kind.wireName,
        );
        harness.expectNoSideEffects(kind.wireName);
      }

      // No in-flight entry remains: the same key, on an unrestricted Engine
      // sharing the same IdempotencyGuard, runs normally.
      final harness = _Harness();
      final ctx = _context('reject-then-retry');
      final rejected = await harness.drift.execute(_income(ctx), ctx);
      expect(rejected, isA<OperationRejected>());
      harness.expectNoSideEffects('before retry');

      final retried = await harness
          .engine(const OperationNamespacePolicy.unrestricted())
          .execute(_income(ctx), ctx);
      expect(retried, isA<OperationSucceeded>());
      expect(harness.store.findCalls, 1);
      expect(harness.store.saveCalls, 1);
      expect(harness.unitOfWork.calls, 1);
    });

    test('Correction is rejected even when the original transaction is an '
        'expense or opening_balance transaction', () async {
      final originals = {
        'expense': 'dailyTransport',
        TransactionType.initialBalance: 'initial_balance',
      };
      for (final original in originals.entries) {
        final harness = _Harness();
        final ctx = _context('reject-correction-${original.key}');

        final result = await harness.drift.execute(
          _correctionOf(
            ctx,
            originalType: original.key,
            categoryId: original.value,
          ),
          ctx,
        );

        expect(
          (result as OperationRejected).reason,
          'operation_namespace_not_allowed:correction',
          reason: original.key,
        );
        harness.expectNoSideEffects('correction of ${original.key}');
      }
    });

    test('Delete is rejected even when the original transaction is an '
        'expense or opening_balance transaction', () async {
      for (final originalType in ['expense', TransactionType.initialBalance]) {
        final harness = _Harness();
        final ctx = _context('reject-deletion-$originalType');

        final result = await harness.drift.execute(
          _deletionOf(ctx, originalType: originalType),
          ctx,
        );

        expect(
          (result as OperationRejected).reason,
          'operation_namespace_not_allowed:deletion',
          reason: originalType,
        );
        harness.expectNoSideEffects('deletion of $originalType');
      }
    });

    test('precedence: a disallowed kind with mismatched idempotency keys '
        'returns the policy rejection, not the fingerprint failure', () async {
      final operation = _income(_context('operation-level-key'));
      final executionContext = _context('execution-context-key');

      // The pair is genuinely invalid for the fingerprint.
      expect(
        () => FinancialOperationFingerprint.compute(
          operation: operation,
          executionContext: executionContext,
        ),
        throwsArgumentError,
      );

      final harness = _Harness();
      final result = await harness.drift.execute(operation, executionContext);

      expect(result, isA<OperationRejected>());
      expect(
        (result as OperationRejected).reason,
        'operation_namespace_not_allowed:income',
      );
      harness.expectNoSideEffects('precedence');
    });

    test('an admitted kind with mismatched keys keeps the existing failed '
        'path (trace written, no store call)', () async {
      final harness = _Harness();
      final result = await harness.drift.execute(
        _expense(_context('operation-level-key')),
        _context('execution-context-key'),
      );

      expect(result, isA<OperationFailed>());
      expect(harness.store.findCalls, 0);
      expect(harness.unitOfWork.calls, 0);
      expect(harness.traces.saved, hasLength(1));
      expect(harness.traces.saved.single.status, 'failed');
    });

    test('rejection is deterministic and side-effect free when repeated', () async {
      final harness = _Harness();
      final ctx = _context('reject-twice');
      final engine = harness.drift;

      final first = await engine.execute(_transfer(ctx), ctx);
      final second = await engine.execute(_transfer(ctx), ctx);

      expect(first, isA<OperationRejected>());
      expect(second, isA<OperationRejected>());
      expect(
        (second as OperationRejected).reason,
        (first as OperationRejected).reason,
      );
      harness.expectNoSideEffects('repeated rejection');
    });
  });

  group('OperationNamespacePolicy', () {
    test('unrestricted admits all 13 kinds', () {
      const policy = OperationNamespacePolicy.unrestricted();
      expect(policy.isRestricted, isFalse);
      for (final kind in OperationKind.values) {
        expect(policy.admits(kind), isTrue, reason: kind.wireName);
      }
    });

    test('d13FirstSlice admits exactly expense and opening_balance, each '
        'mapped to its fixed namespace', () {
      const policy = OperationNamespacePolicy.d13FirstSlice();
      expect(policy.isRestricted, isTrue);
      expect(
        OperationKind.values.where(policy.admits).toSet(),
        {OperationKind.expense, OperationKind.openingBalance},
      );
      expect(
        policy.namespaceFor(OperationKind.expense),
        OperationNamespace.expense,
      );
      expect(
        policy.namespaceFor(OperationKind.openingBalance),
        OperationNamespace.openingBalance,
      );
      expect(policy.namespaceFor(OperationKind.correction), isNull);
      expect(policy.namespaceFor(OperationKind.deletion), isNull);
      expect(policy.namespaceFor(OperationKind.income), isNull);
    });

    test('wire-level check is exact and case-sensitive', () {
      for (final value in [
        '',
        '   ',
        'not_registered',
        'Expense',
        'expense ',
        ' expense',
        'OPENING_BALANCE',
        'income',
        'correction',
        'deletion',
      ]) {
        expect(
          OperationNamespacePolicy.d13AdmitsWireName(value),
          isFalse,
          reason: "'$value'",
        );
      }
      expect(OperationNamespacePolicy.d13AdmitsWireName('expense'), isTrue);
      expect(
        OperationNamespacePolicy.d13AdmitsWireName('opening_balance'),
        isTrue,
      );
    });

    test('OperationNamespace holds only catalog values (no correction or '
        'deletion)', () {
      expect(
        OperationNamespace.values.map((n) => n.wireName).toList(),
        ['expense', 'opening_balance'],
      );
    });
  });

  group('Identity hygiene', () {
    test('OperationKind has 13 unique, lower-snake-case wire names', () {
      final names = OperationKind.values.map((k) => k.wireName).toList();
      expect(names, hasLength(13));
      expect(names.toSet(), hasLength(13));
      for (final name in names) {
        expect(name, matches(RegExp(r'^[a-z]+(_[a-z]+)*$')), reason: name);
      }
    });

    test('each of the 13 operation classes declares its expected kind', () {
      final operations = _allOperations(_context('identity'));
      expect(operations.keys.toSet(), OperationKind.values.toSet());
      for (final entry in operations.entries) {
        expect(
          entry.value.operationKind,
          entry.key,
          reason: entry.value.runtimeType.toString(),
        );
      }
    });

    test('OperationKind.wireName equals the fingerprint discriminator for all '
        '13 classes', () {
      final operations = _allOperations(_context('discriminators'));
      expect(_fingerprintDiscriminators, hasLength(13));
      for (final operation in operations.values) {
        expect(
          operation.operationKind.wireName,
          _fingerprintDiscriminators[operation.runtimeType],
          reason: operation.runtimeType.toString(),
        );
      }
    });

    test('fingerprint outputs are unchanged from HEAD 3a9b04f', () {
      final ctx = _context('golden-key');
      final operations = _allOperations(ctx);
      expect(_goldenFingerprints.keys.toSet(), OperationKind.values.toSet());
      for (final entry in operations.entries) {
        expect(
          FinancialOperationFingerprint.compute(
            operation: entry.value,
            executionContext: ctx,
          ),
          _goldenFingerprints[entry.key],
          reason: entry.key.wireName,
        );
      }
    });
  });

  group('Hive path regression (bootstrap, unrestricted)', () {
    late Directory testDirectory;
    late Box<Transaction> transactionBox;
    late Box<Account> accountsBox;
    late Box<LedgerEntry> ledgerBox;

    setUpAll(() async {
      testDirectory = await Directory.systemTemp.createTemp(
        'wafferly_operation_namespace_allowlist_test_',
      );
      Hive.init(testDirectory.path);
      if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(AccountAdapter());
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(AccountNatureAdapter());
      }
      if (!Hive.isAdapterRegistered(3)) {
        Hive.registerAdapter(AccountGroupAdapter());
      }
      if (!Hive.isAdapterRegistered(10)) {
        Hive.registerAdapter(TransactionAdapter());
      }
      if (!Hive.isAdapterRegistered(20)) {
        Hive.registerAdapter(EntryTypeAdapter());
      }
      if (!Hive.isAdapterRegistered(21)) {
        Hive.registerAdapter(LedgerPurposeAdapter());
      }
      if (!Hive.isAdapterRegistered(22)) {
        Hive.registerAdapter(LedgerEntryAdapter());
      }
      if (!Hive.isAdapterRegistered(30)) {
        Hive.registerAdapter(LedgerAccountTypeAdapter());
      }
      if (!Hive.isAdapterRegistered(31)) {
        Hive.registerAdapter(LedgerAccountAdapter());
      }
      transactionBox = await Hive.openBox<Transaction>('transactions');
      accountsBox = await Hive.openBox<Account>('accounts');
      ledgerBox = await Hive.openBox<LedgerEntry>('ledger_entries');
      await Hive.openBox<LedgerAccount>('ledger_accounts');
      await LedgerAccountSeeder().seedIfNeeded();
    });

    tearDownAll(() async {
      await Hive.close();
      if (await testDirectory.exists()) {
        await testDirectory.delete(recursive: true);
      }
    });

    setUp(() async {
      await transactionBox.clear();
      await accountsBox.clear();
      await ledgerBox.clear();
      for (final id in ['wallet', 'bank']) {
        await accountsBox.put(
          id,
          Account(
            id: id,
            bookId: 'default',
            memberId: 'owner',
            name: id,
            type: id,
            nature: AccountNature.asset,
            currency: 'EGP',
            createdAt: DateTime(2026, 1, 1),
            group: AccountGroup.values.first,
          ),
        );
      }
      await transactionBox.put(
        'initial-wallet-balance',
        Transaction(
          id: 'initial-wallet-balance',
          amount: 1000,
          type: TransactionType.initialBalance,
          toAccountId: 'wallet',
          date: DateTime(2026, 1, 1),
          paymentMethod: 'cash',
          currencyCode: 'EGP',
        ),
      );
    });

    BalanceService balanceService() => BalanceService(
      availableBalanceProjectionService: AvailableBalanceProjectionService(
        allocationRepository: MemoryAllocationRepository(),
      ),
    );

    TransactionMetadata metadata() => TransactionMetadata(
      occurredAt: DateTime(2026, 1, 1),
      paymentMethod: 'cash',
      currencyCode: 'EGP',
    );

    test('IncomeOperation still succeeds through the bootstrap Engine', () async {
      final engineContext = FinancialEngineBootstrap.create(
        balanceService: balanceService(),
        transactionBox: transactionBox,
      );
      const ctx = ExecutionContext(idempotencyKey: 'hive-income');

      final result = await engineContext.engine.execute(
        IncomeOperation(
          intent: IncomeIntent(
            sourceAccountId: 'wallet',
            categoryId: 'salary',
            amount: Money.fromDouble(500),
            isExceptional: false,
          ),
          metadata: metadata(),
          context: ctx,
        ),
        ctx,
      );

      expect(result, isA<OperationSucceeded>());
      expect(engineContext.repository.entries, hasLength(1));
      expect(
        transactionBox.values.where((t) => t.type == TransactionType.income),
        hasLength(1),
      );
    });

    test('TransferOperation still succeeds through the bootstrap Engine', () async {
      final engineContext = FinancialEngineBootstrap.create(
        balanceService: balanceService(),
        transactionBox: transactionBox,
      );
      const ctx = ExecutionContext(idempotencyKey: 'hive-transfer');

      final result = await engineContext.engine.execute(
        TransferOperation(
          intent: TransferIntent(
            fromAccountId: 'wallet',
            toAccountId: 'bank',
            amount: Money.fromDouble(100),
          ),
          metadata: metadata(),
          context: ctx,
        ),
        ctx,
      );

      expect(result, isA<OperationSucceeded>());
      expect(engineContext.repository.entries, hasLength(1));
      expect(
        transactionBox.values.where((t) => t.type == TransactionType.transfer),
        hasLength(1),
      );
    });
  });
}
