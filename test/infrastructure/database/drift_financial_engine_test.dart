// Phase 3 Step 4a: Expense-only Drift path, end to end through the single
// Drift factory, on a real file-backed database opened by
// WafferlyDatabaseHolder with its production settings (background isolate,
// readPool 0). Desktop only; no device or emulator.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/core/money/money.dart';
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
import 'package:wafferly/financial_engine/execution/operation_execution_envelope.dart';
import 'package:wafferly/financial_engine/execution_context/execution_context.dart';
import 'package:wafferly/financial_engine/idempotency/financial_operation_fingerprint.dart';
import 'package:wafferly/financial_engine/idempotency/operation_identity_key.dart';
import 'package:wafferly/financial_engine/memory/memory_traceability_port.dart';
import 'package:wafferly/financial_engine/operations/balance_reconciliation_operation.dart';
import 'package:wafferly/financial_engine/operations/commitment_payment_operation.dart';
import 'package:wafferly/financial_engine/operations/correction_financial_operation.dart';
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
import 'package:wafferly/financial_engine/results/operation_result.dart';
import 'package:wafferly/infrastructure/database/drift_financial_engine_factory.dart';
import 'package:wafferly/infrastructure/database/drift_idempotency_store.dart';
import 'package:wafferly/infrastructure/database/drift_operation_persistence_coordinator.dart';
import 'package:wafferly/infrastructure/database/drift_persistence_mappers.dart';
import 'package:wafferly/infrastructure/database/drift_time_zone_resolver.dart';
import 'package:wafferly/infrastructure/database/wafferly_database.dart'
    show WafferlyDatabase;
import 'package:wafferly/infrastructure/database/wafferly_database_holder.dart';
import 'package:wafferly/models/transaction.dart';

const _created = '2026-12-01T00:00:00.000Z';
final _clockValue = DateTime.utc(2026, 12, 18, 8);

/// Tables an operation may write. Every rejection/failure test asserts that
/// none of them changed.
const _operationTables = [
  'financial_idempotency_receipts',
  'transactions',
  'journals',
  'ledger_entries',
  'opening_balance_details',
  'idempotency_transactions',
  'tracking_starts',
  'accounts',
];

final class _Env {
  _Env(this.directory, this.holder);

  final Directory directory;
  final WafferlyDatabaseHolder holder;
  final traces = MemoryTraceabilityPort();

  WafferlyDatabase get db => holder.database!;

  DriftFinancialEngine engine() => DriftFinancialEngineFactory.create(
    holder: holder,
    timeZoneResolver: const FixedOffsetTimeZoneResolver(),
    utcClock: () => _clockValue,
    traceabilityPort: traces,
  );

  Future<void> sql(String statement, [List<Object?> args = const []]) =>
      db.customStatement(statement, args);

  Future<List<Map<String, Object?>>> rows(String query) async => [
    for (final row in await db.customSelect(query).get()) row.data,
  ];

  Future<Map<String, int>> counts() async => {
    for (final table in _operationTables)
      table: (await db.customSelect('SELECT COUNT(*) AS c FROM $table')
              .getSingle())
          .read<int>('c'),
  };

  /// Principals, Book [bookId] in [timeZone] with member `owner`, category
  /// `dailyTransport` (open items b/c: inserted explicitly), the Book's EGP
  /// Expense Ledger Account and a liquidity Account `wallet` with its Ledger
  /// Account and a non-positive Tracking Start.
  Future<void> seedBook(String bookId, {required String timeZone}) async {
    await sql(
      'INSERT OR IGNORE INTO principals(principal_id, created_at_utc) '
      "VALUES ('p1', '$_created'), ('p2', '$_created')",
    );
    await sql(
      'INSERT INTO books(book_id, owner_principal_id, name, '
      'base_currency_code, time_zone_id, created_at_utc) '
      "VALUES (?, 'p1', 'Book', 'EGP', ?, '$_created')",
      [bookId, timeZone],
    );
    await sql(
      'INSERT INTO members(book_id, member_id, display_name) '
      "VALUES (?, 'owner', 'Owner')",
      [bookId],
    );
    await sql(
      'INSERT INTO categories(book_id, category_id, name, created_at_utc) '
      "VALUES (?, 'dailyTransport', 'Daily transport', '$_created')",
      [bookId],
    );
    await sql(
      'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
      "chart_account_id, currency_code) VALUES (?, 'la_expense', 'expense', "
      "'EGP')",
      [bookId],
    );
    await db.transaction(() async {
      await sql(
        'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
        'chart_account_id, currency_code, linked_account_id, '
        "linked_account_nature) VALUES (?, 'la_wallet', 'account_asset', "
        "'EGP', 'wallet', 'asset')",
        [bookId],
      );
      await sql(
        'INSERT INTO accounts(book_id, account_id, name, group_code, '
        'type_code, nature_code, currency_code, ledger_account_id, '
        "created_at_utc) VALUES (?, 'wallet', 'Wallet', 'liquidity', 'cash', "
        "'asset', 'EGP', 'la_wallet', '$_created')",
        [bookId],
      );
      await sql(
        'INSERT INTO tracking_starts(book_id, account_id, '
        'tracking_started_at_utc, local_date, time_zone_id, '
        'opening_state_code, provenance_type, created_at_utc) '
        "VALUES (?, 'wallet', '$_created', '2026-12-01', ?, 'not_entered', "
        "'test', '$_created')",
        [bookId, timeZone],
      );
    });
  }

  Future<void> expectDatabaseIntegrity() async {
    expect(await rows('PRAGMA foreign_key_check'), isEmpty);
    expect(await rows('PRAGMA integrity_check'), [
      {'integrity_check': 'ok'},
    ]);
  }
}

Future<_Env> _openEnv() async {
  final directory = await Directory.systemTemp.createTemp(
    'wafferly_drift_engine_test_',
  );
  final path = '${directory.path}${Platform.pathSeparator}wafferly.sqlite';
  final holder = WafferlyDatabaseHolder(
    resolveDatabaseFilePath: () async => path,
    log: (_) {},
  );
  expect(await holder.open(), WafferlyDatabaseState.opened);
  final env = _Env(directory, holder);
  await env.seedBook('b1', timeZone: 'Etc/GMT-2');
  await env.seedBook('b2', timeZone: 'Etc/GMT-2');
  await env.seedBook('b3', timeZone: 'Africa/Cairo');
  return env;
}

Future<void> _closeEnv(_Env env) async {
  await env.holder.database?.close();
  if (await env.directory.exists()) {
    await env.directory.delete(recursive: true);
  }
}

ExecutionContext _ctx(String key) => ExecutionContext(
  idempotencyKey: key,
  actorMemberId: 'owner',
  source: 'manual',
  commandType: 'DriftEngineTest',
);

OperationScope _scope(String book, [String principal = 'p1']) =>
    OperationScope(bookId: book, initiatedByPrincipalId: principal);

/// 23:30 UTC on 17 Dec is 01:30 on 18 Dec in Etc/GMT-2 (UTC+02:00), so the
/// Book-local date differs from the UTC date.
TransactionMetadata _metadata() => TransactionMetadata(
  occurredAt: DateTime.utc(2026, 12, 17, 23, 30),
  note: 'bus',
  paymentMethod: 'cash',
  currencyCode: 'EGP',
);

ExpenseOperation _expense(ExecutionContext ctx, {String amount = '25.75'}) =>
    ExpenseOperation(
      intent: ExpenseIntent(
        sourceAccountId: 'wallet',
        amount: Money.parse(amount),
        categoryId: 'dailyTransport',
        isExceptional: false,
        actorMemberId: 'owner',
      ),
      metadata: _metadata(),
      context: ctx,
    );

FinancialTransactionRecord _record() => FinancialTransactionRecord(
  transactionId: 'txn-x',
  type: 'expense',
  fromAccountId: 'wallet',
  categoryId: 'dailyTransport',
  amount: Money.parse('1'),
  currencyCode: 'EGP',
  paymentMethod: 'cash',
  occurredAt: DateTime.utc(2026, 12, 1),
  isExceptional: false,
  source: 'manual',
);

/// One operation of each of the 11 non-D-13 kinds.
Map<OperationKind, FinancialOperation> _nonD13(ExecutionContext ctx) => {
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
    commitmentId: 'c1',
    amount: Money.parse('50'),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.correction: CorrectionOperation(
    intent: CorrectionIntent(
      transactionId: 'txn-x',
      before: _record(),
      after: _record(),
    ),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.createGoalAllocation: CreateGoalAllocationOperation(
    accountId: 'wallet',
    goalId: 'g1',
    amount: Money.parse('10'),
    occurredAt: DateTime.utc(2026, 12, 1),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.creditCardCharge: CreditCardChargeOperation(
    intent: CreditCardChargeIntent(
      creditCardAccountId: 'card',
      categoryId: 'dailyTransport',
      amount: Money.parse('75'),
      isExceptional: false,
    ),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.creditCardPayment: CreditCardPaymentOperation(
    sourceAssetAccountId: 'wallet',
    creditCardAccountId: 'card',
    amount: Money.parse('75'),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.deletion: DeleteOperation(
    intent: DeleteTransactionIntent(
      transaction: Transaction(
        id: 'txn-x',
        amount: 1,
        type: 'expense',
        fromAccountId: 'wallet',
        categoryId: 'dailyTransport',
        date: DateTime.utc(2026, 12, 1),
        paymentMethod: 'cash',
        currencyCode: 'EGP',
      ),
    ),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.goalSavingTransfer: GoalSavingTransferOperation(
    sourceAccountId: 'wallet',
    savingsAccountId: 'savings',
    goalId: 'g1',
    amount: Money.parse('30'),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.goalTransfer: GoalTransferOperation(
    sourceAccountId: 'wallet',
    savingsAccountId: 'savings',
    goalId: 'g1',
    amount: Money.parse('30'),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.income: IncomeOperation(
    intent: IncomeIntent(
      sourceAccountId: 'wallet',
      amount: Money.parse('1000'),
      categoryId: 'salary',
      isExceptional: false,
    ),
    metadata: _metadata(),
    context: ctx,
  ),
  OperationKind.transfer: TransferOperation(
    intent: TransferIntent(
      fromAccountId: 'wallet',
      toAccountId: 'savings',
      amount: Money.parse('15'),
    ),
    metadata: _metadata(),
    context: ctx,
  ),
};

Matcher _failedWith(String fragment) => isA<OperationFailed>().having(
  (result) => result.error.toString(),
  'error',
  contains(fragment),
);

void main() {
  late _Env env;

  setUp(() async => env = await _openEnv());
  tearDown(() => _closeEnv(env));

  group('8.1 Expense positive write', () {
    test('writes Receipt, posted Transaction, Journal, two Ledger Entries and '
        'the ordinal-1 result in one transaction', () async {
      final ctx = _ctx('op-expense-1');
      final operation = _expense(ctx);
      final expectedFingerprint = FinancialOperationFingerprint.compute(
        operation: operation,
        executionContext: ctx,
      );

      final result = await env.engine().execute(
        operation,
        ctx,
        scope: _scope('b1'),
      );

      expect(result, isA<OperationSucceeded>());
      final ids = (result as OperationSucceeded).summary.createdTransactionIds;
      expect(ids, hasLength(1));
      final transactionId = ids.single;

      expect(await env.rows('SELECT * FROM financial_idempotency_receipts'), [
        {
          'book_id': 'b1',
          'operation_namespace': 'expense',
          'operation_id': 'op-expense-1',
          'fingerprint_version': 1,
          'request_fingerprint': expectedFingerprint,
          'initiated_by_principal_id': 'p1',
          'result_version': 1,
          'created_at_utc': '2026-12-18T08:00:00.000Z',
        },
      ]);

      final transactions = await env.rows('SELECT * FROM transactions');
      expect(transactions, hasLength(1));
      expect(transactions.single, {
        'book_id': 'b1',
        'transaction_id': transactionId,
        'operation_namespace': 'expense',
        'operation_id': 'op-expense-1',
        'transaction_type': 'expense',
        'source_code': 'manual',
        'from_account_id': 'wallet',
        'to_account_id': null,
        'amount_minor': 2575,
        'currency_code': 'EGP',
        'category_id': 'dailyTransport',
        'subcategory_id': null,
        'payment_method': 'cash',
        'note': 'bus',
        'is_exceptional': 0,
        'actor_member_id': 'owner',
        'initiated_by_principal_id': 'p1',
        'commitment_id': null,
        'schedule_rule_id': null,
        'occurrence_id': null,
        'origin_reference': null,
        'occurred_at_utc': '2026-12-17T23:30:00.000Z',
        'local_date': '2026-12-18',
        'time_zone_id': 'Etc/GMT-2',
        'created_at_utc': '2026-12-18T08:00:00.000Z',
        'posting_state': 'posted',
      });

      final journals = await env.rows('SELECT * FROM journals');
      expect(journals, hasLength(1));
      final journalId = journals.single['journal_id']! as String;
      expect(journals.single, {
        'book_id': 'b1',
        'journal_id': journalId,
        'transaction_id': transactionId,
        'correction_id': null,
        'invalidation_id': null,
        'journal_role': 'primary',
        'status': 'posted',
        'occurred_at_utc': '2026-12-17T23:30:00.000Z',
        'local_date': '2026-12-18',
        'time_zone_id': 'Etc/GMT-2',
        'created_at_utc': '2026-12-18T08:00:00.000Z',
      });

      expect(
        await env.rows(
          'SELECT entry_id, line_number, ledger_account_id, entry_side, '
          'amount_minor, currency_code, local_date, time_zone_id '
          'FROM ledger_entries ORDER BY line_number',
        ),
        [
          {
            'entry_id': '$journalId:1',
            'line_number': 1,
            'ledger_account_id': 'la_expense',
            'entry_side': 'debit',
            'amount_minor': 2575,
            'currency_code': 'EGP',
            'local_date': '2026-12-18',
            'time_zone_id': 'Etc/GMT-2',
          },
          {
            'entry_id': '$journalId:2',
            'line_number': 2,
            'ledger_account_id': 'la_wallet',
            'entry_side': 'credit',
            'amount_minor': 2575,
            'currency_code': 'EGP',
            'local_date': '2026-12-18',
            'time_zone_id': 'Etc/GMT-2',
          },
        ],
      );

      expect(await env.rows('SELECT * FROM idempotency_transactions'), [
        {
          'book_id': 'b1',
          'operation_namespace': 'expense',
          'operation_id': 'op-expense-1',
          'ordinal': 1,
          'transaction_id': transactionId,
        },
      ]);

      // Placeholders never reach Drift.
      expect(
        await env.rows(
          'SELECT operation_id FROM transactions '
          "WHERE operation_id IN ('operation', 'temporary')",
        ),
        isEmpty,
      );
      expect(env.traces.records.values.single.operationId, 'op-expense-1');
      await env.expectDatabaseIntegrity();
    });
  });

  group('8.3 Replay', () {
    test('same D-2 key and fingerprint replays the durable result without '
        'new rows, on the same and on a fresh factory engine', () async {
      final ctx = _ctx('op-replay');
      final engine = env.engine();

      final first = await engine.execute(_expense(ctx), ctx, scope: _scope('b1'));
      final afterFirst = await env.counts();
      final second = await engine.execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1'),
      );
      final fresh = await env.engine().execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1'),
      );

      final firstIds = (first as OperationSucceeded).summary.createdTransactionIds;
      expect(
        (second as OperationSucceeded).summary.createdTransactionIds,
        firstIds,
      );
      expect(
        (fresh as OperationSucceeded).summary.createdTransactionIds,
        firstIds,
      );
      expect(await env.counts(), afterFirst);
      expect(afterFirst['financial_idempotency_receipts'], 1);
      expect(afterFirst['transactions'], 1);
      expect(afterFirst['ledger_entries'], 2);
      expect(afterFirst['idempotency_transactions'], 1);
      await env.expectDatabaseIntegrity();
    });
  });

  group('8.4 Fingerprint conflict and key isolation', () {
    test('same D-2 key with a different payload is a conflict with no new '
        'rows', () async {
      final ctx = _ctx('op-conflict');
      await env.engine().execute(_expense(ctx), ctx, scope: _scope('b1'));
      final before = await env.counts();

      final result = await env.engine().execute(
        _expense(ctx, amount: '99'),
        ctx,
        scope: _scope('b1'),
      );

      expect(result, _failedWith('IdempotencyConflictException'));
      expect(await env.counts(), before);
    });

    test('the same operation id in another Book is a different identity',
        () async {
      final ctx = _ctx('op-shared-id');
      final inB1 = await env.engine().execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1'),
      );
      final inB2 = await env.engine().execute(
        _expense(ctx, amount: '99'),
        ctx,
        scope: _scope('b2'),
      );

      expect(inB1, isA<OperationSucceeded>());
      expect(inB2, isA<OperationSucceeded>());
      expect(
        await env.rows(
          'SELECT book_id, operation_id FROM financial_idempotency_receipts '
          'ORDER BY book_id',
        ),
        [
          {'book_id': 'b1', 'operation_id': 'op-shared-id'},
          {'book_id': 'b2', 'operation_id': 'op-shared-id'},
        ],
      );
      expect(
        await env.rows(
          'SELECT book_id, amount_minor FROM transactions ORDER BY book_id',
        ),
        [
          {'book_id': 'b1', 'amount_minor': 2575},
          {'book_id': 'b2', 'amount_minor': 9900},
        ],
      );
      await env.expectDatabaseIntegrity();
    });

    test('the same operation id in another namespace is a different identity',
        () async {
      final ctx = _ctx('op-ns');
      await env.engine().execute(_expense(ctx), ctx, scope: _scope('b1'));
      // A bare opening_balance Receipt with the same operation id (test data).
      await env.sql(
        'INSERT INTO financial_idempotency_receipts(book_id, '
        'operation_namespace, operation_id, fingerprint_version, '
        'request_fingerprint, initiated_by_principal_id, result_version, '
        "created_at_utc) VALUES ('b1', 'opening_balance', 'op-ns', 1, "
        "'other', 'p1', 1, '$_created')",
      );
      final store = DriftIdempotencyStore(env.db);
      String key(OperationNamespace namespace) => OperationIdentityKey(
        bookId: 'b1',
        namespace: namespace,
        operationId: 'op-ns',
      ).encode();

      final expenseRecord = await store.findRecord(
        key(OperationNamespace.expense),
      );
      expect(
        expenseRecord!.requestFingerprint,
        ScopedRequestIdentity(
          principalId: 'p1',
          requestFingerprint: FinancialOperationFingerprint.compute(
            operation: _expense(ctx),
            executionContext: ctx,
          ),
        ).encode(),
      );
      await expectLater(
        store.findRecord(key(OperationNamespace.openingBalance)),
        throwsA(isA<DriftIdempotencyIntegrityException>()),
      );
      // The Expense identity still replays.
      final replay = await env.engine().execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1'),
      );
      expect(replay, isA<OperationSucceeded>());
      expect(await env.counts().then((c) => c['transactions']), 1);
    });

    test('a Receipt without a result fails closed and is not re-run',
        () async {
      await env.sql(
        'INSERT INTO financial_idempotency_receipts(book_id, '
        'operation_namespace, operation_id, fingerprint_version, '
        'request_fingerprint, initiated_by_principal_id, result_version, '
        "created_at_utc) VALUES ('b1', 'expense', 'op-orphan', 1, 'fp', "
        "'p1', 1, '$_created')",
      );
      final before = await env.counts();
      final ctx = _ctx('op-orphan');

      final result = await env.engine().execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1'),
      );

      expect(result, _failedWith('receipt_without_result'));
      expect(await env.counts(), before);
    });
  });

  group('Principal isolation', () {
    const financialTables = [
      'financial_idempotency_receipts',
      'transactions',
      'journals',
      'ledger_entries',
      'idempotency_transactions',
    ];
    Future<Map<String, int>> financialCounts() async {
      final all = await env.counts();
      return {for (final table in financialTables) table: all[table]!};
    }

    test('same D-2 key, same Principal, same fingerprint replays', () async {
      final ctx = _ctx('op-p-same');
      final engine = env.engine();
      final first = await engine.execute(_expense(ctx), ctx, scope: _scope('b1'));
      final before = await financialCounts();

      final replay = await engine.execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1'),
      );

      expect(
        (replay as OperationSucceeded).summary.createdTransactionIds,
        (first as OperationSucceeded).summary.createdTransactionIds,
      );
      expect(await financialCounts(), before);
    });

    test('same D-2 key and fingerprint from another Principal after commit is '
        'a conflict with zero new financial rows', () async {
      final ctx = _ctx('op-p-stored');
      final first = await env.engine().execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1', 'p1'),
      );
      expect(first, isA<OperationSucceeded>());
      final before = await financialCounts();
      final tracesBefore = env.traces.records.length;

      final other = await env.engine().execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1', 'p2'),
      );

      expect(other, _failedWith('IdempotencyConflictException'));
      expect(await financialCounts(), before);
      expect(
        await env.rows(
          'SELECT initiated_by_principal_id FROM financial_idempotency_receipts',
        ),
        [
          {'initiated_by_principal_id': 'p1'},
        ],
      );
      // The existing conflict trace is the only new record.
      expect(env.traces.records.length, tracesBefore + 1);
      expect(
        env.traces.records.values.where(
          (r) => r.status == 'idempotency_conflict',
        ),
        hasLength(1),
      );
    });

    test('another Principal while the first is in flight is a conflict and '
        'does not share its result; the first succeeds once', () async {
      final ctx = _ctx('op-p-inflight');
      final engine = env.engine();

      // Both calls start before either completes; the first reserves the D-2
      // key synchronously.
      final firstFuture = engine.execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1', 'p1'),
      );
      final secondFuture = engine.execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1', 'p2'),
      );
      final first = await firstFuture;
      final second = await secondFuture;

      expect(first, isA<OperationSucceeded>());
      expect(second, _failedWith('already executing a different request'));
      expect(await financialCounts(), {
        'financial_idempotency_receipts': 1,
        'transactions': 1,
        'journals': 1,
        'ledger_entries': 2,
        'idempotency_transactions': 1,
      });
      expect(
        await env.rows(
          'SELECT initiated_by_principal_id FROM transactions',
        ),
        [
          {'initiated_by_principal_id': 'p1'},
        ],
      );
    });

    test('the same Principal and operation id in another Book is an '
        'independent operation', () async {
      final ctx = _ctx('op-p-books');
      final engine = env.engine();

      final inB1 = await engine.execute(_expense(ctx), ctx, scope: _scope('b1'));
      final inB2 = await engine.execute(_expense(ctx), ctx, scope: _scope('b2'));

      expect(inB1, isA<OperationSucceeded>());
      expect(inB2, isA<OperationSucceeded>());
      expect(
        (inB2 as OperationSucceeded).summary.createdTransactionIds,
        isNot((inB1 as OperationSucceeded).summary.createdTransactionIds),
      );
      expect(
        await env.rows(
          'SELECT book_id, initiated_by_principal_id '
          'FROM financial_idempotency_receipts ORDER BY book_id',
        ),
        [
          {'book_id': 'b1', 'initiated_by_principal_id': 'p1'},
          {'book_id': 'b2', 'initiated_by_principal_id': 'p1'},
        ],
      );
      await env.expectDatabaseIntegrity();
    });
  });

  group('8.5 Forced mid-operation failure', () {
    test('an abort after the Receipt, Transaction, Journal and entries rolls '
        'everything back, including the Receipt', () async {
      final before = await env.counts();
      // Test-only TEMP trigger on this connection: fails step 6 (posting the
      // Transaction), after steps 1-5 have been executed.
      await env.sql(
        'CREATE TEMP TRIGGER inject_failure BEFORE UPDATE OF posting_state '
        "ON transactions BEGIN SELECT RAISE(ABORT, 'injected failure'); END",
      );
      final ctx = _ctx('op-fail');

      final result = await env.engine().execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1'),
      );

      expect(result, _failedWith('injected failure'));
      expect(await env.counts(), before);

      // Nothing was persisted, so the same key runs normally afterwards.
      await env.sql('DROP TRIGGER temp.inject_failure');
      final retry = await env.engine().execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1'),
      );
      expect(retry, isA<OperationSucceeded>());
      await env.expectDatabaseIntegrity();
    });
  });

  group('8.6 D-13 rejection through the Drift factory', () {
    test('all 11 non-D-13 kinds are rejected with zero rows and no trace',
        () async {
      final before = await env.counts();
      final operations = _nonD13(_ctx('op-reject'));
      expect(operations, hasLength(11));

      for (final entry in operations.entries) {
        final result = await env.engine().execute(
          entry.value,
          _ctx('op-reject'),
          scope: _scope('b1'),
        );
        expect(result, isA<OperationRejected>(), reason: entry.key.wireName);
        expect(
          (result as OperationRejected).reason,
          'operation_namespace_not_allowed:${entry.key.wireName}',
        );
      }

      expect(await env.counts(), before);
      expect(env.traces.records, isEmpty);
    });

    test('precedence: a disallowed kind with mismatched keys is rejected by '
        'the policy, with zero rows and no trace', () async {
      final before = await env.counts();
      final income = _nonD13(_ctx('operation-key'))[OperationKind.income]!;

      final result = await env.engine().execute(
        income,
        _ctx('context-key'),
        scope: _scope('b1'),
      );

      expect(
        (result as OperationRejected).reason,
        'operation_namespace_not_allowed:income',
      );
      expect(await env.counts(), before);
      expect(env.traces.records, isEmpty);
    });
  });

  group('Fail-closed cases before any write', () {
    test('Opening Balance is not yet supported on Drift (zero rows, no trace)',
        () async {
      final before = await env.counts();
      final ctx = _ctx('op-ob');

      final result = await env.engine().execute(
        OpeningBalanceOperation(
          intent: OpeningBalanceIntent(
            accountId: 'wallet',
            amount: Money.parse('100'),
            isLiability: false,
          ),
          metadata: _metadata(),
          context: ctx,
        ),
        ctx,
        scope: _scope('b1'),
      );

      expect(result, isA<OperationFailed>());
      expect(
        (result as OperationFailed).error,
        isA<DriftOperationNotYetSupportedException>().having(
          (e) => e.kind,
          'kind',
          OperationKind.openingBalance,
        ),
      );
      expect(await env.counts(), before);
      expect(env.traces.records, isEmpty);
    });

    test('a Book in Africa/Cairo is rejected with UnsupportedTimeZoneException',
        () async {
      final before = await env.counts();
      final ctx = _ctx('op-cairo');

      final result = await env.engine().execute(
        _expense(ctx),
        ctx,
        scope: _scope('b3'),
      );

      expect(
        (result as OperationFailed).error,
        isA<UnsupportedTimeZoneException>().having(
          (e) => e.timeZoneId,
          'timeZoneId',
          'Africa/Cairo',
        ),
      );
      expect(await env.counts(), before);
    });

    test('excess minor-unit precision is rejected, never rounded', () async {
      final before = await env.counts();
      final ctx = _ctx('op-precision');

      final result = await env.engine().execute(
        _expense(ctx, amount: '25.755'),
        ctx,
        scope: _scope('b1'),
      );

      expect(
        (result as OperationFailed).error,
        isA<DriftPersistenceException>().having(
          (e) => e.reason,
          'reason',
          'excess_minor_unit_precision',
        ),
      );
      expect(await env.counts(), before);
    });

    test('a Principal that does not exist fails without partial rows',
        () async {
      final before = await env.counts();
      final ctx = _ctx('op-no-principal');

      final result = await env.engine().execute(
        _expense(ctx),
        ctx,
        scope: _scope('b1', 'p-unknown'),
      );

      expect(result, isA<OperationFailed>());
      expect(await env.counts(), before);
    });
  });

  group('Factory', () {
    test('requires an opened holder', () async {
      final holder = WafferlyDatabaseHolder(log: (_) {});
      expect(
        () => DriftFinancialEngineFactory.create(
          holder: holder,
          timeZoneResolver: const FixedOffsetTimeZoneResolver(),
          utcClock: () => _clockValue,
        ),
        throwsStateError,
      );
    });

    test('uses the holder database instance (no second connection)', () async {
      final ctx = _ctx('op-same-db');
      await env.engine().execute(_expense(ctx), ctx, scope: _scope('b1'));
      // Visible through the holder's own database object.
      expect(
        await env.rows(
          "SELECT operation_id FROM transactions WHERE operation_id = 'op-same-db'",
        ),
        hasLength(1),
      );
      expect(driftFingerprintVersion, 1);
      expect(driftResultVersion, 1);
    });
  });
}
