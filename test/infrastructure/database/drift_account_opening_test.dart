// Phase 3 Step 4b: Account creation with its Opening Balance on the Drift
// path (Option B), end to end through the single Drift factory, on a real
// file-backed database opened by WafferlyDatabaseHolder with its production
// settings (background isolate, readPool 0). Desktop only.
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/core/money/money.dart';
import 'package:wafferly/financial_engine/commands/expense/expense_intent.dart';
import 'package:wafferly/financial_engine/commands/opening_balance/opening_balance_intent.dart';
import 'package:wafferly/financial_engine/commands/shared/transaction_metadata.dart';
import 'package:wafferly/financial_engine/domain/financial_transaction_record.dart';
import 'package:wafferly/financial_engine/execution/operation_execution_envelope.dart';
import 'package:wafferly/financial_engine/execution_context/execution_context.dart';
import 'package:wafferly/financial_engine/idempotency/financial_operation_fingerprint.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_guard.dart';
import 'package:wafferly/financial_engine/idempotency/operation_identity_key.dart';
import 'package:wafferly/financial_engine/mutations/create_transaction_mutation.dart';
import 'package:wafferly/financial_engine/mutations/journal_entry_mutation.dart';
import 'package:wafferly/financial_engine/operations/expense_operation.dart';
import 'package:wafferly/financial_engine/operations/opening_balance_operation.dart';
import 'package:wafferly/financial_engine/operations/operation_kind.dart';
import 'package:wafferly/financial_engine/operations/operation_namespace.dart';
import 'package:wafferly/financial_engine/planning/entry_line.dart';
import 'package:wafferly/financial_engine/planning/financial_execution_plan.dart';
import 'package:wafferly/financial_engine/results/financial_operation_replay_result.dart';
import 'package:wafferly/financial_engine/results/operation_result.dart';
import 'package:wafferly/infrastructure/database/drift_account_opening_service.dart';
import 'package:wafferly/infrastructure/database/drift_financial_engine_factory.dart';
import 'package:wafferly/infrastructure/database/drift_idempotency_store.dart';
import 'package:wafferly/infrastructure/database/drift_operation_persistence_coordinator.dart';
import 'package:wafferly/infrastructure/database/drift_persistence_mappers.dart';
import 'package:wafferly/infrastructure/database/drift_time_zone_resolver.dart';
import 'package:wafferly/infrastructure/database/wafferly_database.dart'
    show WafferlyDatabase;
import 'package:wafferly/infrastructure/database/wafferly_database_holder.dart';

const _created = '2026-12-01T00:00:00.000Z';
final _clockValue = DateTime.utc(2026, 12, 18, 8);

/// 23:30 UTC on 17 Dec is 01:30 on 18 Dec in Etc/GMT-2 (UTC+02:00).
final _openedAt = DateTime.utc(2026, 12, 17, 23, 30);

/// Every table the account-opening unit may write.
const _unitTables = [
  'ledger_accounts',
  'accounts',
  'tracking_starts',
  'financial_idempotency_receipts',
  'transactions',
  'opening_balance_details',
  'journals',
  'ledger_entries',
  'idempotency_transactions',
];

const _d13Tables = [
  'financial_idempotency_receipts',
  'transactions',
  'opening_balance_details',
  'journals',
  'ledger_entries',
  'idempotency_transactions',
];

final class _Env {
  _Env(this.directory, this.holder);

  final Directory directory;
  final WafferlyDatabaseHolder holder;

  WafferlyDatabase get db => holder.database!;

  DriftFinancialEngine engine() => DriftFinancialEngineFactory.create(
    holder: holder,
    timeZoneResolver: const FixedOffsetTimeZoneResolver(),
    utcClock: () => _clockValue,
  );

  Future<void> sql(String statement, [List<Object?> args = const []]) =>
      db.customStatement(statement, args);

  Future<List<Map<String, Object?>>> rows(
    String query, [
    List<Object?> args = const [],
  ]) async => [
    for (final row in await db
        .customSelect(query, variables: [for (final a in args) _variable(a)])
        .get())
      row.data,
  ];

  Future<Map<String, int>> counts() async => {
    for (final table in _unitTables)
      table: (await db.customSelect('SELECT COUNT(*) AS c FROM $table')
              .getSingle())
          .read<int>('c'),
  };

  Future<void> seedBook(
    String bookId, {
    String timeZone = 'Etc/GMT-2',
    bool openingBalanceEquity = true,
  }) async {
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
    if (openingBalanceEquity) {
      await sql(
        'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
        "chart_account_id, currency_code) VALUES (?, 'la_obe', "
        "'opening_balance_equity', 'EGP')",
        [bookId],
      );
    }
  }

  Future<void> expectDatabaseIntegrity() async {
    expect(await rows('PRAGMA foreign_key_check'), isEmpty);
    expect(await rows('PRAGMA integrity_check'), [
      {'integrity_check': 'ok'},
    ]);
  }
}

Variable<Object> _variable(Object? value) => switch (value) {
  final String s => Variable<String>(s),
  final int i => Variable<int>(i),
  _ => throw ArgumentError.value(value),
};

Future<_Env> _openEnv() async {
  final directory = await Directory.systemTemp.createTemp(
    'wafferly_account_opening_test_',
  );
  final path = '${directory.path}${Platform.pathSeparator}wafferly.sqlite';
  final holder = WafferlyDatabaseHolder(
    resolveDatabaseFilePath: () async => path,
    log: (_) {},
  );
  expect(await holder.open(), WafferlyDatabaseState.opened);
  final env = _Env(directory, holder);
  await env.seedBook('b1');
  await env.seedBook('b2');
  await env.seedBook('b3', timeZone: 'Africa/Cairo');
  await env.seedBook('b4', openingBalanceEquity: false);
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
  commandType: 'DriftAccountOpeningTest',
);

OperationScope _scope(String book, [String principal = 'p1']) =>
    OperationScope(bookId: book, initiatedByPrincipalId: principal);

DriftOpeningState _positive([String amount = '1500.25']) =>
    DriftPositiveOpening(
      amount: Money.parse(amount),
      occurredAt: _openedAt,
      paymentMethod: 'cash',
      note: 'opening',
    );

DriftAccountOpeningRequest _request(
  String accountId, {
  DriftOpeningState? opening,
  String name = 'Cash box',
  String type = 'cash',
  String group = 'liquidity',
  String nature = 'asset',
  String currency = 'EGP',
}) => DriftAccountOpeningRequest(
  accountId: accountId,
  name: name,
  typeCode: type,
  groupCode: group,
  natureCode: nature,
  currencyCode: currency,
  opening: opening ?? _positive(),
);

Future<DriftAccountOpeningResult> _open(
  DriftFinancialEngine engine,
  DriftAccountOpeningRequest request, {
  String key = 'ob-1',
  String book = 'b1',
  String principal = 'p1',
}) => engine.openAccount(request, _ctx(key), scope: _scope(book, principal));

List<String> _createdIds(FinancialOperationReplayResult result) => [
  for (final created in result.createdTransactions) created.transactionId,
];

Matcher _rejected(String reason) =>
    isA<DriftAccountOpeningRejected>().having((r) => r.reason, 'reason', reason);

Matcher _conflict(String reason) =>
    isA<DriftAccountOpeningConflict>().having((r) => r.reason, 'reason', reason);

Matcher _integrity(String reason) => isA<DriftAccountOpeningIntegrityFailure>()
    .having((r) => r.reason, 'reason', reason);

/// A non-positive Account `wallet` (liquidity asset) in [book], used as the
/// Expense source.
Future<void> _seedWallet(_Env env, DriftFinancialEngine engine, String book) =>
    _open(
      engine,
      _request(
        'wallet',
        name: 'Wallet',
        opening: DriftNotEnteredOpening(occurredAt: _openedAt),
      ),
      book: book,
    );

ExpenseOperation _expense(String key, {String amount = '25.75'}) =>
    ExpenseOperation(
      intent: ExpenseIntent(
        sourceAccountId: 'wallet',
        amount: Money.parse(amount),
        categoryId: 'dailyTransport',
        isExceptional: false,
        actorMemberId: 'owner',
      ),
      metadata: TransactionMetadata(
        occurredAt: _openedAt,
        note: 'bus',
        paymentMethod: 'cash',
        currencyCode: 'EGP',
      ),
      context: _ctx(key),
    );

DriftOperationPersistenceCoordinator _coordinator(
  _Env env,
  DriftOpeningBalanceExpectations expectations,
) => DriftOperationPersistenceCoordinator(
  database: env.db,
  timeZoneResolver: const FixedOffsetTimeZoneResolver(),
  utcClock: () => _clockValue,
  committedResults: DriftIdempotencyStore(env.db),
  openingBalanceExpectations: expectations,
);

FinancialTransactionRecord _txRecord({
  required String type,
  String? from,
  String? to,
  String? category,
  String amount = '10',
  String source = 'manual',
}) => FinancialTransactionRecord(
  transactionId: 'txn-direct',
  type: type,
  fromAccountId: from,
  toAccountId: to,
  categoryId: category,
  amount: Money.parse(amount),
  currencyCode: 'EGP',
  paymentMethod: 'cash',
  occurredAt: _openedAt,
  isExceptional: false,
  source: source,
);

FinancialExecutionPlan _plan(
  List<EntryLine> lines,
  FinancialTransactionRecord record,
) => FinancialExecutionPlan(
  planId: 'plan-direct',
  operationId: 'operation',
  idempotencyKey: 'temporary',
  mutations: [
    JournalEntryMutation(
      journalEntryId: 'journal-direct',
      description: 'direct',
      lines: lines,
    ),
    CreateTransactionMutation(record: record),
  ],
);

OperationExecutionEnvelope _envelope(
  OperationKind kind,
  OperationNamespace namespace,
  String operationId, {
  String fingerprint = 'fp-direct',
  String principal = 'p1',
}) => OperationExecutionEnvelope(
  kind: kind,
  namespace: namespace,
  operationId: operationId,
  requestFingerprint: fingerprint,
  scope: _scope('b1', principal),
  context: _ctx(operationId),
);

Matcher _persistenceFailure(String reason) => throwsA(
  isA<DriftPersistenceException>().having((e) => e.reason, 'reason', reason),
);

void main() {
  late _Env env;

  setUp(() async => env = await _openEnv());
  tearDown(() async => _closeEnv(env));

  group('8.2 Create: positive Opening Balance at Account creation', () {
    test('Asset: Ledger Account, Account, Tracking Start and every D-13 row, '
        'in one transaction', () async {
      final engine = env.engine();
      final result = await _open(engine, _request('cash1'));

      expect(result, isA<DriftAccountOpened>());
      final opened = result as DriftAccountOpened;
      expect(opened.replayed, isFalse);
      expect(opened.account.openingStateCode, 'positive_confirmed');
      expect(opened.account.ledgerAccountId, 'la_cash1');
      final ids = opened.openingBalance!.summary.createdTransactionIds;
      expect(ids, hasLength(1));
      final txId = ids.single;

      expect(
        await env.rows(
          'SELECT chart_account_id, currency_code, linked_account_id, '
          "linked_account_nature FROM ledger_accounts WHERE book_id = 'b1' "
          "AND ledger_account_id = 'la_cash1'",
        ),
        [
          {
            'chart_account_id': 'account_asset',
            'currency_code': 'EGP',
            'linked_account_id': 'cash1',
            'linked_account_nature': 'asset',
          },
        ],
      );
      expect(
        await env.rows(
          'SELECT name, group_code, type_code, nature_code, currency_code, '
          'account_origin, system_key, ledger_account_id, lifecycle_state, '
          "created_at_utc FROM accounts WHERE book_id = 'b1' "
          "AND account_id = 'cash1'",
        ),
        [
          {
            'name': 'Cash box',
            'group_code': 'liquidity',
            'type_code': 'cash',
            'nature_code': 'asset',
            'currency_code': 'EGP',
            'account_origin': 'user',
            'system_key': null,
            'ledger_account_id': 'la_cash1',
            'lifecycle_state': 'active',
            'created_at_utc': _clockValue.toIso8601String(),
          },
        ],
      );
      expect(
        await env.rows(
          'SELECT tracking_started_at_utc, local_date, time_zone_id, '
          'opening_state_code, provenance_type, provenance_reference, '
          'opening_balance_operation_namespace, opening_balance_operation_id, '
          'opening_balance_result_ordinal FROM tracking_starts '
          "WHERE book_id = 'b1' AND account_id = 'cash1'",
        ),
        [
          {
            'tracking_started_at_utc': _openedAt.toIso8601String(),
            'local_date': '2026-12-18',
            'time_zone_id': 'Etc/GMT-2',
            'opening_state_code': 'positive_confirmed',
            'provenance_type': 'account_creation',
            'provenance_reference': null,
            'opening_balance_operation_namespace': 'opening_balance',
            'opening_balance_operation_id': 'ob-1',
            'opening_balance_result_ordinal': 1,
          },
        ],
      );

      final receipt = await env.rows(
        'SELECT request_fingerprint, initiated_by_principal_id, '
        'fingerprint_version, result_version FROM '
        "financial_idempotency_receipts WHERE book_id = 'b1' "
        "AND operation_namespace = 'opening_balance' AND operation_id = 'ob-1'",
      );
      final request = _request('cash1');
      final positive = request.opening as DriftPositiveOpening;
      final operation = OpeningBalanceOperation(
        intent: OpeningBalanceIntent(
          accountId: 'cash1',
          amount: positive.amount,
          isLiability: false,
        ),
        metadata: TransactionMetadata(
          occurredAt: _openedAt,
          note: 'opening',
          paymentMethod: 'cash',
          currencyCode: 'EGP',
        ),
        context: _ctx('ob-1'),
      );
      expect(receipt, [
        {
          'request_fingerprint': FinancialOperationFingerprint.compute(
            operation: operation,
            executionContext: _ctx('ob-1'),
          ),
          'initiated_by_principal_id': 'p1',
          'fingerprint_version': 1,
          'result_version': 1,
        },
      ]);

      expect(
        await env.rows(
          'SELECT transaction_type, source_code, from_account_id, '
          'to_account_id, amount_minor, currency_code, category_id, '
          'subcategory_id, payment_method, note, actor_member_id, '
          'initiated_by_principal_id, occurred_at_utc, local_date, '
          'time_zone_id, posting_state, operation_namespace, operation_id '
          "FROM transactions WHERE book_id = 'b1' AND transaction_id = ?",
          [txId],
        ),
        [
          {
            'transaction_type': 'initial_balance',
            'source_code': 'account_creation',
            'from_account_id': null,
            'to_account_id': null,
            'amount_minor': 150025,
            'currency_code': 'EGP',
            'category_id': null,
            'subcategory_id': null,
            'payment_method': 'cash',
            'note': 'opening',
            'actor_member_id': null,
            'initiated_by_principal_id': 'p1',
            'occurred_at_utc': _openedAt.toIso8601String(),
            'local_date': '2026-12-18',
            'time_zone_id': 'Etc/GMT-2',
            'posting_state': 'posted',
            'operation_namespace': 'opening_balance',
            'operation_id': 'ob-1',
          },
        ],
      );
      expect(
        await env.rows(
          'SELECT account_id, amount_minor, currency_code, effective_at_utc, '
          'local_date, time_zone_id FROM opening_balance_details '
          "WHERE book_id = 'b1' AND transaction_id = ?",
          [txId],
        ),
        [
          {
            'account_id': 'cash1',
            'amount_minor': 150025,
            'currency_code': 'EGP',
            'effective_at_utc': _openedAt.toIso8601String(),
            'local_date': '2026-12-18',
            'time_zone_id': 'Etc/GMT-2',
          },
        ],
      );
      expect(
        await env.rows(
          'SELECT journal_role, status FROM journals '
          "WHERE book_id = 'b1' AND transaction_id = ?",
          [txId],
        ),
        [
          {'journal_role': 'primary', 'status': 'posted'},
        ],
      );
      expect(
        await env.rows(
          'SELECT e.line_number, e.ledger_account_id, e.entry_side, '
          'e.amount_minor FROM ledger_entries e JOIN journals j '
          'ON j.book_id = e.book_id AND j.journal_id = e.journal_id '
          "WHERE j.book_id = 'b1' AND j.transaction_id = ? "
          'ORDER BY e.line_number',
          [txId],
        ),
        [
          {
            'line_number': 1,
            'ledger_account_id': 'la_cash1',
            'entry_side': 'debit',
            'amount_minor': 150025,
          },
          {
            'line_number': 2,
            'ledger_account_id': 'la_obe',
            'entry_side': 'credit',
            'amount_minor': 150025,
          },
        ],
      );
      expect(
        await env.rows(
          'SELECT ordinal, transaction_id FROM idempotency_transactions '
          "WHERE book_id = 'b1' AND operation_namespace = 'opening_balance' "
          "AND operation_id = 'ob-1'",
        ),
        [
          {'ordinal': 1, 'transaction_id': txId},
        ],
      );
      await env.expectDatabaseIntegrity();
    });

    for (final (type, name) in [('loan', 'Car loan'), ('creditCard', 'Visa')]) {
      test('Liability ($type): debit Opening Balance Equity, credit the '
          'Account', () async {
        final result = await _open(
          env.engine(),
          _request(
            'l_$type',
            name: name,
            type: type,
            group: 'liabilities',
            nature: 'liability',
            opening: _positive('800'),
          ),
          key: 'ob-$type',
        );
        expect(result, isA<DriftAccountOpened>());
        final txId = (result as DriftAccountOpened)
            .openingBalance!
            .summary
            .createdTransactionIds
            .single;
        expect(
          await env.rows(
            "SELECT chart_account_id, linked_account_nature FROM "
            "ledger_accounts WHERE book_id = 'b1' AND ledger_account_id = ?",
            ['la_l_$type'],
          ),
          [
            {
              'chart_account_id': 'account_liability',
              'linked_account_nature': 'liability',
            },
          ],
        );
        expect(
          await env.rows(
            'SELECT e.ledger_account_id, e.entry_side, e.amount_minor '
            'FROM ledger_entries e JOIN journals j ON j.book_id = e.book_id '
            "AND j.journal_id = e.journal_id WHERE j.book_id = 'b1' "
            'AND j.transaction_id = ? ORDER BY e.line_number',
            [txId],
          ),
          [
            {
              'ledger_account_id': 'la_obe',
              'entry_side': 'debit',
              'amount_minor': 80000,
            },
            {
              'ledger_account_id': 'la_l_$type',
              'entry_side': 'credit',
              'amount_minor': 80000,
            },
          ],
        );
        expect(
          await env.rows(
            'SELECT from_account_id, to_account_id, category_id FROM '
            "transactions WHERE book_id = 'b1' AND transaction_id = ?",
            [txId],
          ),
          [
            {
              'from_account_id': null,
              'to_account_id': null,
              'category_id': null,
            },
          ],
        );
        await env.expectDatabaseIntegrity();
      });
    }

    for (final (label, opening, state) in [
      (
        'zero_confirmed',
        DriftZeroConfirmedOpening(occurredAt: _openedAt),
        'zero_confirmed',
      ),
      (
        'not_entered',
        DriftNotEnteredOpening(occurredAt: _openedAt),
        'not_entered',
      ),
    ]) {
      test('$label: Ledger Account + Account + Tracking Start only; no D-13 '
          'operation and no fabricated result', () async {
        final before = await env.counts();
        final result = await _open(
          env.engine(),
          _request('acct_$label', opening: opening),
        );
        expect(result, isA<DriftAccountOpened>());
        final opened = result as DriftAccountOpened;
        expect(opened.openingBalance, isNull);
        expect(opened.replayed, isFalse);
        expect(opened.account.openingStateCode, state);
        expect(opened.account.openingBalanceOperationId, isNull);

        final after = await env.counts();
        expect(after['ledger_accounts'], before['ledger_accounts']! + 1);
        expect(after['accounts'], before['accounts']! + 1);
        expect(after['tracking_starts'], before['tracking_starts']! + 1);
        for (final table in _d13Tables) {
          expect(after[table], before[table], reason: table);
        }
        expect(
          await env.rows(
            'SELECT opening_state_code, opening_balance_operation_namespace, '
            'opening_balance_operation_id, opening_balance_result_ordinal '
            "FROM tracking_starts WHERE book_id = 'b1' AND account_id = ?",
            ['acct_$label'],
          ),
          [
            {
              'opening_state_code': state,
              'opening_balance_operation_namespace': null,
              'opening_balance_operation_id': null,
              'opening_balance_result_ordinal': null,
            },
          ],
        );
        await env.expectDatabaseIntegrity();
      });
    }
  });

  group('R1/R2 Replay, Conflict, Integrity failure, Id collision', () {
    test('Replay: same key, Principal, payload and Account attributes → the '
        'stored result, zero new rows', () async {
      final engine = env.engine();
      final first = await _open(engine, _request('cash1')) as DriftAccountOpened;
      final before = await env.counts();

      final replay = await _open(env.engine(), _request('cash1'));
      expect(replay, isA<DriftAccountOpened>());
      final opened = replay as DriftAccountOpened;
      expect(opened.replayed, isTrue);
      expect(
        opened.openingBalance!.summary.createdTransactionIds,
        first.openingBalance!.summary.createdTransactionIds,
      );
      expect(opened.account.ledgerAccountId, 'la_cash1');
      expect(await env.counts(), before);
    });

    test('zero_confirmed replay returns the Account with no operation result; '
        'another instant is a conflict', () async {
      final engine = env.engine();
      final request = _request(
        'z1',
        opening: DriftZeroConfirmedOpening(occurredAt: _openedAt),
      );
      await _open(engine, request);
      final before = await env.counts();

      final replay = await _open(engine, request);
      expect(replay, isA<DriftAccountOpened>());
      expect((replay as DriftAccountOpened).replayed, isTrue);
      expect(replay.openingBalance, isNull);

      final other = await _open(
        engine,
        _request(
          'z1',
          opening: DriftZeroConfirmedOpening(
            occurredAt: _openedAt.add(const Duration(minutes: 1)),
          ),
        ),
      );
      expect(other, _conflict('tracking_start_differs'));
      expect(await env.counts(), before);
    });

    test('conflicts on a complete stored chain write nothing', () async {
      final engine = env.engine();
      await _open(engine, _request('cash1'));
      await _open(
        engine,
        _request('z1', opening: DriftZeroConfirmedOpening(occurredAt: _openedAt)),
      );
      final before = await env.counts();

      // Another amount under the same D-2 key (the Guard's fingerprint).
      expect(
        await _open(engine, _request('cash1', opening: _positive('99'))),
        _conflict('opening_balance_request_differs'),
      );
      // Another Principal is denied before stored state is classified (D-4),
      // so it learns nothing about the stored chain.
      expect(
        await _open(engine, _request('cash1'), principal: 'p2'),
        _rejected('book_access_denied'),
      );
      // Each of the five Account attributes (Q7) and the ledger identity.
      for (final request in [
        _request('cash1', name: 'Other'),
        _request('cash1', type: 'bank'),
        _request('cash1', type: 'realSaving', group: 'savings'),
        _request(
          'cash1',
          type: 'loan',
          group: 'liabilities',
          nature: 'liability',
        ),
        _request('cash1', currency: 'USD'),
      ]) {
        expect(
          await _open(engine, request),
          _conflict('account_attributes_differ'),
          reason: '${request.name}/${request.typeCode}/${request.currencyCode}',
        );
      }
      // A positive request for an existing zero_confirmed Account (D4).
      expect(
        await _open(engine, _request('z1'), key: 'ob-z1'),
        _conflict('opening_state_differs'),
      );
      // A positive Tracking Start for another operation id.
      expect(
        await _open(engine, _request('cash1'), key: 'ob-other'),
        _conflict('opening_balance_operation_differs'),
      );
      // The operation id already belongs to another Account's opening.
      expect(
        await _open(engine, _request('cash2'), key: 'ob-1'),
        _conflict('operation_id_already_used'),
      );
      expect(await env.counts(), before);
    });

    test('the same Principal and Account id in another Book is independent',
        () async {
      final engine = env.engine();
      await _open(engine, _request('cash1'));
      final other = await _open(engine, _request('cash1'), book: 'b2');
      expect(other, isA<DriftAccountOpened>());
      expect((other as DriftAccountOpened).replayed, isFalse);
      expect(
        await env.rows(
          'SELECT book_id FROM transactions '
          "WHERE operation_id = 'ob-1' ORDER BY book_id",
        ),
        [
          {'book_id': 'b1'},
          {'book_id': 'b2'},
        ],
      );
    });

    test('Ledger Account id collision is distinct from Replay and from '
        'incomplete data', () async {
      final before = await env.counts();
      // Account id `expense` is free, but `la_expense` is the Book's Expense
      // Ledger Account.
      final result = await _open(env.engine(), _request('expense'));
      expect(
        result,
        isA<DriftAccountOpeningIdCollision>().having(
          (r) => r.reason,
          'reason',
          'ledger_account_id_collision',
        ),
      );
      expect(await env.counts(), before);
    });

    test('a Receipt without a complete Result is an integrity failure, never '
        '"nothing happened"', () async {
      await env.sql(
        'INSERT INTO financial_idempotency_receipts(book_id, '
        'operation_namespace, operation_id, fingerprint_version, '
        'request_fingerprint, initiated_by_principal_id, result_version, '
        "created_at_utc) VALUES ('b1', 'opening_balance', 'ob-orphan', 1, "
        "'fp', 'p1', 1, '$_created')",
      );
      final before = await env.counts();
      final result = await _open(
        env.engine(),
        _request('cash9'),
        key: 'ob-orphan',
      );
      expect(result, _integrity('receipt_without_result'));
      expect(await env.counts(), before);
    });

    test('an Account with a missing part of the chain is never replayed or '
        'auto-completed', () async {
      // Test-only corruption with FK enforcement off: an Account and its
      // Ledger Account without a Tracking Start, and a positive Tracking
      // Start without its D-13 result.
      await env.sql('PRAGMA foreign_keys = OFF');
      await env.sql(
        'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
        'chart_account_id, currency_code, linked_account_id, '
        "linked_account_nature) VALUES ('b1', 'la_broken1', 'account_asset', "
        "'EGP', 'broken1', 'asset'), ('b1', 'la_broken2', 'account_asset', "
        "'EGP', 'broken2', 'asset')",
      );
      await env.sql(
        'INSERT INTO accounts(book_id, account_id, name, group_code, '
        'type_code, nature_code, currency_code, ledger_account_id, '
        "created_at_utc) VALUES ('b1', 'broken1', 'Cash box', 'liquidity', "
        "'cash', 'asset', 'EGP', 'la_broken1', '$_created'), ('b1', "
        "'broken2', 'Cash box', 'liquidity', 'cash', 'asset', 'EGP', "
        "'la_broken2', '$_created')",
      );
      await env.sql(
        'INSERT INTO tracking_starts(book_id, account_id, '
        'tracking_started_at_utc, local_date, time_zone_id, '
        'opening_state_code, provenance_type, '
        'opening_balance_operation_namespace, opening_balance_operation_id, '
        'opening_balance_result_ordinal, created_at_utc) VALUES '
        "('b1', 'broken2', ?, '2026-12-18', 'Etc/GMT-2', "
        "'positive_confirmed', 'account_creation', 'opening_balance', "
        "'ob-broken2', 1, '$_created')",
        [_openedAt.toIso8601String()],
      );
      await env.sql('PRAGMA foreign_keys = ON');
      final before = await env.counts();
      final engine = env.engine();

      expect(
        await _open(engine, _request('broken1'), key: 'ob-broken1'),
        _integrity('tracking_start_missing'),
      );
      expect(
        await _open(engine, _request('broken2'), key: 'ob-broken2'),
        _integrity('opening_balance_chain_incomplete'),
      );
      expect(await env.counts(), before);
    });
  });

  group('R6 typed failures, all before any write', () {
    for (final (label, request, book, reason) in [
      (
        'positive(0)',
        _request('a', opening: _positive('0')),
        'b1',
        'positive_opening_amount_zero',
      ),
      (
        'negative amount',
        _request('a', opening: _positive('-5')),
        'b1',
        'negative_opening_amount',
      ),
      (
        'non-UTC instant',
        _request(
          'a',
          opening: DriftPositiveOpening(
            amount: Money.parse('5'),
            occurredAt: DateTime(2026, 12, 17, 23, 30),
            paymentMethod: 'cash',
          ),
        ),
        'b1',
        'non_utc_instant',
      ),
      (
        'non-UTC zero instant',
        _request(
          'a',
          opening: DriftZeroConfirmedOpening(
            occurredAt: DateTime(2026, 12, 17),
          ),
        ),
        'b1',
        'non_utc_instant',
      ),
      (
        'moneyBorrowed',
        _request(
          'a',
          type: 'moneyBorrowed',
          group: 'liabilities',
          nature: 'liability',
        ),
        'b1',
        'unsupported_account_type',
      ),
      (
        'missing Opening Balance Equity',
        _request('a'),
        'b4',
        'opening_balance_equity_unresolved',
      ),
      (
        'Africa/Cairo (fixed-offset resolver)',
        _request('a'),
        'b3',
        'unsupported_time_zone',
      ),
      (
        'excess precision',
        _request('a', opening: _positive('10.001')),
        'b1',
        'excess_minor_unit_precision',
      ),
      ('unknown type', _request('a', type: 'foo'), 'b1',
          'account_classification_not_in_catalog'),
      (
        'type/group/nature not one catalog row',
        _request('a', group: 'liabilities', nature: 'liability'),
        'b1',
        'account_classification_not_in_catalog',
      ),
      ('unknown currency', _request('a', currency: 'XXX'), 'b1',
          'currency_not_found'),
    ]) {
      test('$label → $reason, zero rows', () async {
        final before = await env.counts();
        expect(await _open(env.engine(), request, book: book), _rejected(reason));
        expect(await env.counts(), before);
      });
    }

    test('zero_confirmed / not_entered never need the Opening Balance Equity '
        'Ledger Account', () async {
      final result = await _open(
        env.engine(),
        _request('a', opening: DriftZeroConfirmedOpening(occurredAt: _openedAt)),
        book: 'b4',
      );
      expect(result, isA<DriftAccountOpened>());
    });
  });

  group('8.5 Forced failure rolls back the whole unit', () {
    test('an abort at posting the Opening Balance removes Account, Ledger '
        'Account, Tracking Start and every D-13 row', () async {
      final engine = env.engine();
      final before = await env.counts();
      await env.sql(
        'CREATE TEMP TRIGGER inject_failure BEFORE UPDATE OF posting_state ON '
        "transactions BEGIN SELECT RAISE(ABORT, 'forced failure'); END",
      );

      final result = await _open(engine, _request('cash1'));
      expect(result, isA<DriftAccountOpeningFailed>());
      expect(
        (result as DriftAccountOpeningFailed).error.toString(),
        contains('forced failure'),
      );
      expect(await env.counts(), before);
      expect(
        await DriftIdempotencyStore(env.db).findRecord(
          OperationIdentityKey(
            bookId: 'b1',
            namespace: OperationNamespace.openingBalance,
            operationId: 'ob-1',
          ).encode(),
        ),
        isNull,
      );

      await env.sql('DROP TRIGGER inject_failure');
      final retry = await _open(engine, _request('cash1'));
      expect(retry, isA<DriftAccountOpened>());
      expect((retry as DriftAccountOpened).replayed, isFalse);
      await env.expectDatabaseIntegrity();
    });
  });

  group('D4: an Opening Balance exists only at Account creation', () {
    test('a standalone Opening Balance through the Drift Engine fails closed',
        () async {
      final engine = env.engine();
      await _seedWallet(env, engine, 'b1');
      final before = await env.counts();
      final operation = OpeningBalanceOperation(
        intent: OpeningBalanceIntent(
          accountId: 'wallet',
          amount: Money.parse('10'),
          isLiability: false,
        ),
        metadata: TransactionMetadata(
          occurredAt: _openedAt,
          paymentMethod: 'cash',
          currencyCode: 'EGP',
        ),
        context: _ctx('ob-standalone'),
      );
      final result = await engine.execute(
        operation,
        operation.context,
        scope: _scope('b1'),
      );
      expect(result, isA<OperationFailed>());
      expect(
        (result as OperationFailed).error,
        isA<DriftOperationNotYetSupportedException>(),
      );
      expect(await env.counts(), before);
    });

    test('the coordinator refuses an Opening Balance without the service '
        'expectation or without its positive Tracking Start', () async {
      final engine = env.engine();
      await _seedWallet(env, engine, 'b1');
      final before = await env.counts();
      final expectations = DriftOpeningBalanceExpectations();
      final coordinator = _coordinator(env, expectations);
      final plan = _plan(
        [
          EntryLine(accountId: 'wallet', debit: Money.parse('10')),
          EntryLine(
            accountId: driftOpeningBalanceEquitySymbol,
            credit: Money.parse('10'),
          ),
        ],
        _txRecord(
          type: 'initial_balance',
          to: 'wallet',
          category: 'initial_balance',
          source: 'account_creation',
        ),
      );
      final envelope = _envelope(
        OperationKind.openingBalance,
        OperationNamespace.openingBalance,
        'ob-direct',
      );

      await expectLater(
        coordinator.persist(plan, envelope),
        _persistenceFailure('opening_balance_requires_account_opening'),
      );
      // An expectation alone is not enough: `wallet` has no positive
      // Tracking Start for this operation.
      expectations.register(
        DriftOpeningBalanceExpectation(
          bookId: 'b1',
          operationId: 'ob-direct',
          accountId: 'wallet',
          amount: Money.parse('10'),
          currencyCode: 'EGP',
          natureCode: 'asset',
          occurredAtUtc: _openedAt,
        ),
      );
      await expectLater(
        coordinator.persist(plan, envelope),
        _persistenceFailure('opening_balance_requires_account_opening'),
      );
      expect(await env.counts(), before);
    });
  });

  group('R4 semantic plan validation (content, not line count)', () {
    /// Runs [body] inside a transaction that already holds a positive
    /// Tracking Start for `acct_r4` (asset) and operation `ob-r4`, then rolls
    /// it back.
    Future<void> withOpeningAccount(
      Future<void> Function(DriftOperationPersistenceCoordinator) body,
    ) async {
      final expectations = DriftOpeningBalanceExpectations();
      final coordinator = _coordinator(env, expectations);
      expectations.register(
        DriftOpeningBalanceExpectation(
          bookId: 'b1',
          operationId: 'ob-r4',
          accountId: 'acct_r4',
          amount: Money.parse('10'),
          currencyCode: 'EGP',
          natureCode: 'asset',
          occurredAtUtc: _openedAt,
        ),
      );
      await expectLater(
        env.db.transaction(() async {
          await env.sql(
            'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
            'chart_account_id, currency_code, linked_account_id, '
            "linked_account_nature) VALUES ('b1', 'la_acct_r4', "
            "'account_asset', 'EGP', 'acct_r4', 'asset')",
          );
          await env.sql(
            'INSERT INTO accounts(book_id, account_id, name, group_code, '
            'type_code, nature_code, currency_code, ledger_account_id, '
            "created_at_utc) VALUES ('b1', 'acct_r4', 'R4', 'liquidity', "
            "'cash', 'asset', 'EGP', 'la_acct_r4', '$_created')",
          );
          await env.sql(
            'INSERT INTO tracking_starts(book_id, account_id, '
            'tracking_started_at_utc, local_date, time_zone_id, '
            'opening_state_code, provenance_type, '
            'opening_balance_operation_namespace, '
            'opening_balance_operation_id, opening_balance_result_ordinal, '
            "created_at_utc) VALUES ('b1', 'acct_r4', ?, '2026-12-18', "
            "'Etc/GMT-2', 'positive_confirmed', 'test', 'opening_balance', "
            "'ob-r4', 1, '$_created')",
            [_openedAt.toIso8601String()],
          );
          await body(coordinator);
          throw const _Rollback();
        }),
        throwsA(isA<_Rollback>()),
      );
    }

    final envelope = _envelope(
      OperationKind.openingBalance,
      OperationNamespace.openingBalance,
      'ob-r4',
    );

    test('a liability-shaped plan for an asset Account (isLiability mismatch) '
        'is rejected', () async {
      final before = await env.counts();
      await withOpeningAccount((coordinator) async {
        await expectLater(
          coordinator.persist(
            _plan(
              [
                EntryLine(
                  accountId: driftOpeningBalanceEquitySymbol,
                  debit: Money.parse('10'),
                ),
                EntryLine(accountId: 'acct_r4', credit: Money.parse('10')),
              ],
              _txRecord(
                type: 'initial_balance',
                from: 'acct_r4',
                source: 'account_creation',
              ),
            ),
            envelope,
          ),
          _persistenceFailure('opening_balance_plan_semantics'),
        );
      });
      expect(await env.counts(), before);
    });

    test('another amount, another account or a non-equity counter line is '
        'rejected', () async {
      final before = await env.counts();
      await withOpeningAccount((coordinator) async {
        for (final (lines, record) in [
          (
            [
              EntryLine(accountId: 'acct_r4', debit: Money.parse('11')),
              EntryLine(
                accountId: driftOpeningBalanceEquitySymbol,
                credit: Money.parse('11'),
              ),
            ],
            _txRecord(
              type: 'initial_balance',
              to: 'acct_r4',
              amount: '11',
              source: 'account_creation',
            ),
          ),
          (
            [
              EntryLine(accountId: 'acct_r4', debit: Money.parse('10')),
              EntryLine(
                accountId: driftExpenseAccountSymbol,
                credit: Money.parse('10'),
              ),
            ],
            _txRecord(
              type: 'initial_balance',
              to: 'acct_r4',
              source: 'account_creation',
            ),
          ),
          (
            [
              EntryLine(accountId: 'wallet', debit: Money.parse('10')),
              EntryLine(
                accountId: driftOpeningBalanceEquitySymbol,
                credit: Money.parse('10'),
              ),
            ],
            _txRecord(
              type: 'initial_balance',
              to: 'wallet',
              source: 'account_creation',
            ),
          ),
        ]) {
          await expectLater(
            coordinator.persist(_plan(lines, record), envelope),
            _persistenceFailure('opening_balance_plan_semantics'),
          );
        }
      });
      expect(await env.counts(), before);
    });

    /// Persists an otherwise valid asset Opening Balance plan for `acct_r4`
    /// with [record], expects the R4 'transaction record' failure, and checks
    /// that no row was written before the failure or after the rollback.
    Future<void> expectRecordRejected(FinancialTransactionRecord record) async {
      final before = await env.counts();
      await withOpeningAccount((coordinator) async {
        final inside = await env.counts();
        await expectLater(
          coordinator.persist(
            _plan([
              EntryLine(accountId: 'acct_r4', debit: Money.parse('10')),
              EntryLine(
                accountId: driftOpeningBalanceEquitySymbol,
                credit: Money.parse('10'),
              ),
            ], record),
            envelope,
          ),
          throwsA(
            isA<DriftPersistenceException>()
                .having(
                  (e) => e.reason,
                  'reason',
                  'opening_balance_plan_semantics',
                )
                .having((e) => e.detail, 'detail', 'transaction record'),
          ),
        );
        expect(await env.counts(), inside);
      });
      expect(await env.counts(), before);
    }

    test('a real category on an Opening Balance plan is rejected, never '
        'silently stored as NULL; zero rows written', () async {
      await expectRecordRejected(
        _txRecord(
          type: 'initial_balance',
          to: 'acct_r4',
          category: 'groceries',
          source: 'account_creation',
        ),
      );
    });

    test('an Opening Balance plan whose source is not account_creation is '
        'rejected; zero rows written', () async {
      await expectRecordRejected(
        _txRecord(
          type: 'initial_balance',
          to: 'acct_r4',
          category: 'initial_balance',
          source: 'manual',
        ),
      );
    });

    test('Expense: wrong accounts, directions, amounts or line count are '
        'rejected before any write', () async {
      final engine = env.engine();
      await _seedWallet(env, engine, 'b1');
      final coordinator = _coordinator(env, DriftOpeningBalanceExpectations());
      final record = _txRecord(
        type: 'expense',
        from: 'wallet',
        category: 'dailyTransport',
      );
      final expenseEnvelope = _envelope(
        OperationKind.expense,
        OperationNamespace.expense,
        'exp-r4',
      );
      final before = await env.counts();
      for (final lines in [
        // Directions swapped.
        [
          EntryLine(accountId: 'wallet', debit: Money.parse('10')),
          EntryLine(
            accountId: driftExpenseAccountSymbol,
            credit: Money.parse('10'),
          ),
        ],
        // Amount differs from the Transaction.
        [
          EntryLine(
            accountId: driftExpenseAccountSymbol,
            debit: Money.parse('9'),
          ),
          EntryLine(accountId: 'wallet', credit: Money.parse('9')),
        ],
        // Credit to an account other than the source.
        [
          EntryLine(
            accountId: driftExpenseAccountSymbol,
            debit: Money.parse('10'),
          ),
          EntryLine(
            accountId: driftOpeningBalanceEquitySymbol,
            credit: Money.parse('10'),
          ),
        ],
        // Three balanced lines.
        [
          EntryLine(
            accountId: driftExpenseAccountSymbol,
            debit: Money.parse('10'),
          ),
          EntryLine(accountId: 'wallet', credit: Money.parse('5')),
          EntryLine(accountId: 'wallet', credit: Money.parse('5')),
        ],
      ]) {
        await expectLater(
          coordinator.persist(_plan(lines, record), expenseEnvelope),
          _persistenceFailure('expense_plan_semantics'),
        );
      }
      expect(await env.counts(), before);

      // The valid content persists.
      expect(
        _createdIds(await coordinator.persist(
          _plan([
            EntryLine(
              accountId: driftExpenseAccountSymbol,
              debit: Money.parse('10'),
            ),
            EntryLine(accountId: 'wallet', credit: Money.parse('10')),
          ], record),
          expenseEnvelope,
        )),
        ['txn-direct'],
      );
    });
  });

  group('Gate B: concurrent requests with the same D-2 key', () {
    Matcher noRawSqliteError() => isNot(
      anyOf(
        contains('SqliteException'),
        contains('UNIQUE constraint failed'),
        contains('constraint failed'),
      ),
    );

    test('two factory engines open the same Account at once: one Create, one '
        'Replay', () async {
      for (var i = 0; i < 5; i++) {
        final results = await Future.wait([
          _open(env.engine(), _request('race$i'), key: 'ob-race$i'),
          _open(env.engine(), _request('race$i'), key: 'ob-race$i'),
        ]);
        expect(results, everyElement(isA<DriftAccountOpened>()));
        final opened = results.cast<DriftAccountOpened>();
        expect(opened.where((r) => r.replayed), hasLength(1));
        expect(
          opened[0].openingBalance!.summary.createdTransactionIds,
          opened[1].openingBalance!.summary.createdTransactionIds,
        );
        expect(
          await env.rows(
            'SELECT COUNT(*) AS c FROM transactions WHERE operation_id = ?',
            ['ob-race$i'],
          ),
          [
            {'c': 1},
          ],
        );
      }
      await env.expectDatabaseIntegrity();
    });

    test('two factory engines open the same Account with different amounts: '
        'one Create, one Conflict, never a raw SQLite error', () async {
      for (var i = 0; i < 5; i++) {
        final results = await Future.wait([
          _open(env.engine(), _request('race$i'), key: 'ob-race$i'),
          _open(
            env.engine(),
            _request('race$i', opening: _positive('7')),
            key: 'ob-race$i',
          ),
        ]);
        expect(results.whereType<DriftAccountOpened>(), hasLength(1));
        expect(
          results.whereType<DriftAccountOpeningConflict>(),
          hasLength(1),
        );
        for (final result in results) {
          expect(result.toString(), noRawSqliteError());
        }
      }
      await env.expectDatabaseIntegrity();
    });

    test('two factory engines run the same Expense at once: both succeed with '
        'the same Transaction, written once', () async {
      await _seedWallet(env, env.engine(), 'b1');
      for (var i = 0; i < 5; i++) {
        final a = env.engine();
        final b = env.engine();
        final opA = _expense('exp-race$i');
        final opB = _expense('exp-race$i');
        final results = await Future.wait([
          a.execute(opA, opA.context, scope: _scope('b1')),
          b.execute(opB, opB.context, scope: _scope('b1')),
        ]);
        expect(results, everyElement(isA<OperationSucceeded>()));
        final ids = results
            .cast<OperationSucceeded>()
            .map((r) => r.summary.createdTransactionIds)
            .toList();
        expect(ids[0], ids[1]);
        expect(
          await env.rows(
            'SELECT COUNT(*) AS c FROM transactions WHERE operation_id = ?',
            ['exp-race$i'],
          ),
          [
            {'c': 1},
          ],
        );
      }
    });

    test('two factory engines run the same Expense key with different '
        'amounts: one succeeds, the other is a conflict', () async {
      await _seedWallet(env, env.engine(), 'b1');
      for (var i = 0; i < 5; i++) {
        final opA = _expense('exp-race$i');
        final opB = _expense('exp-race$i', amount: '3');
        final results = await Future.wait([
          env.engine().execute(opA, opA.context, scope: _scope('b1')),
          env.engine().execute(opB, opB.context, scope: _scope('b1')),
        ]);
        expect(results.whereType<OperationSucceeded>(), hasLength(1));
        final failed = results.whereType<OperationFailed>().single;
        expect(
          failed.error.toString(),
          startsWith('IdempotencyConflictException'),
        );
        expect(failed.error.toString(), noRawSqliteError());
      }
    });

    test('the coordinator re-reads a D-2 key committed by another Engine: '
        'matching request → stored result, other request → conflict, no '
        'write', () async {
      final engine = env.engine();
      await _seedWallet(env, engine, 'b1');
      final operation = _expense('exp-committed');
      final first = await engine.execute(
        operation,
        operation.context,
        scope: _scope('b1'),
      );
      final ids = (first as OperationSucceeded).summary.createdTransactionIds;
      final fingerprint = FinancialOperationFingerprint.compute(
        operation: operation,
        executionContext: operation.context,
      );
      final coordinator = _coordinator(env, DriftOpeningBalanceExpectations());
      final plan = _plan(
        [
          EntryLine(
            accountId: driftExpenseAccountSymbol,
            debit: Money.parse('25.75'),
          ),
          EntryLine(accountId: 'wallet', credit: Money.parse('25.75')),
        ],
        _txRecord(
          type: 'expense',
          from: 'wallet',
          category: 'dailyTransport',
          amount: '25.75',
        ),
      );
      final before = await env.counts();

      expect(
        _createdIds(await coordinator.persist(
          plan,
          _envelope(
            OperationKind.expense,
            OperationNamespace.expense,
            'exp-committed',
            fingerprint: fingerprint,
          ),
        )),
        ids,
      );
      await expectLater(
        coordinator.persist(
          plan,
          _envelope(
            OperationKind.expense,
            OperationNamespace.expense,
            'exp-committed',
            fingerprint: fingerprint,
            principal: 'p2',
          ),
        ),
        throwsA(isA<IdempotencyConflictException>()),
      );
      expect(await env.counts(), before);
    });
  });
}

final class _Rollback implements Exception {
  const _Rollback();
}
