// Phase 3 Step 4b, Gate 8.0 (Option B precondition). Real path only: a
// file-backed database opened by WafferlyDatabaseHolder with its production
// settings (background isolate, readPool 0), the factory-built Drift Engine
// with its real IdempotencyGuard, DriftIdempotencyStore and coordinator, and
// one WafferlyDatabase instance shared by the outer (account-service)
// transaction, the Engine and the store. No mocked Guard or store.
//
// The outer transaction writes the rows the account-opening service will
// write (Ledger Account, Account, Tracking Start). The Engine then runs a
// real D-13 operation (Expense, the operation the Drift coordinator persists
// today) inside that outer transaction, so its own transaction is nested.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/core/money/money.dart';
import 'package:wafferly/financial_engine/commands/expense/expense_intent.dart';
import 'package:wafferly/financial_engine/commands/shared/transaction_metadata.dart';
import 'package:wafferly/financial_engine/execution/operation_execution_envelope.dart';
import 'package:wafferly/financial_engine/execution_context/execution_context.dart';
import 'package:wafferly/financial_engine/idempotency/operation_identity_key.dart';
import 'package:wafferly/financial_engine/operations/expense_operation.dart';
import 'package:wafferly/financial_engine/operations/operation_namespace.dart';
import 'package:wafferly/financial_engine/results/operation_result.dart';
import 'package:wafferly/infrastructure/database/drift_financial_engine_factory.dart';
import 'package:wafferly/infrastructure/database/drift_idempotency_store.dart';
import 'package:wafferly/infrastructure/database/drift_time_zone_resolver.dart';
import 'package:wafferly/infrastructure/database/wafferly_database.dart'
    show WafferlyDatabase;
import 'package:wafferly/infrastructure/database/wafferly_database_holder.dart';

const _created = '2026-12-01T00:00:00.000Z';

const _tables = [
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

final class _Gate {
  _Gate(this.directory, this.holder);

  final Directory directory;
  final WafferlyDatabaseHolder holder;

  WafferlyDatabase get db => holder.database!;

  DriftFinancialEngine engine() => DriftFinancialEngineFactory.create(
    holder: holder,
    timeZoneResolver: const FixedOffsetTimeZoneResolver(),
    utcClock: () => DateTime.utc(2026, 12, 18, 8),
  );

  /// The same database instance the factory gives the Engine's store.
  DriftIdempotencyStore store() => DriftIdempotencyStore(db);

  Future<void> sql(String statement, [List<Object?> args = const []]) =>
      db.customStatement(statement, args);

  Future<Map<String, int>> counts() async => {
    for (final table in _tables)
      table: (await db.customSelect('SELECT COUNT(*) AS c FROM $table')
              .getSingle())
          .read<int>('c'),
  };

  Future<int> count(String table, String where) async =>
      (await db
              .customSelect('SELECT COUNT(*) AS c FROM $table WHERE $where')
              .getSingle())
          .read<int>('c');

  /// What the account-opening service writes first, in FK-safe order.
  Future<void> writeAccountBundle(
    String accountId, {
    String state = 'zero_confirmed',
    String? opNamespace,
    String? opId,
    int? ordinal,
  }) async {
    await sql(
      'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
      'chart_account_id, currency_code, linked_account_id, '
      "linked_account_nature) VALUES ('b1', ?, 'account_asset', 'EGP', ?, "
      "'asset')",
      ['la_$accountId', accountId],
    );
    await sql(
      'INSERT INTO accounts(book_id, account_id, name, group_code, type_code, '
      'nature_code, currency_code, ledger_account_id, created_at_utc) '
      "VALUES ('b1', ?, 'New', 'liquidity', 'cash', 'asset', 'EGP', ?, "
      "'$_created')",
      [accountId, 'la_$accountId'],
    );
    await sql(
      'INSERT INTO tracking_starts(book_id, account_id, '
      'tracking_started_at_utc, local_date, time_zone_id, opening_state_code, '
      'provenance_type, opening_balance_operation_namespace, '
      'opening_balance_operation_id, opening_balance_result_ordinal, '
      "created_at_utc) VALUES ('b1', ?, '$_created', '2026-12-01', "
      "'Etc/GMT-2', ?, 'gate', ?, ?, ?, '$_created')",
      [accountId, state, opNamespace, opId, ordinal],
    );
  }
}

Future<_Gate> _open() async {
  final directory = await Directory.systemTemp.createTemp('wafferly_gate80_');
  final path = '${directory.path}${Platform.pathSeparator}wafferly.sqlite';
  final holder = WafferlyDatabaseHolder(
    resolveDatabaseFilePath: () async => path,
    log: (_) {},
  );
  expect(await holder.open(), WafferlyDatabaseState.opened);
  final gate = _Gate(directory, holder);
  await gate.sql(
    'INSERT INTO principals(principal_id, created_at_utc) '
    "VALUES ('p1', '$_created')",
  );
  await gate.sql(
    'INSERT INTO books(book_id, owner_principal_id, name, base_currency_code, '
    "time_zone_id, created_at_utc) VALUES ('b1', 'p1', 'Book', 'EGP', "
    "'Etc/GMT-2', '$_created')",
  );
  await gate.sql(
    "INSERT INTO members(book_id, member_id, display_name) VALUES ('b1', "
    "'owner', 'Owner')",
  );
  await gate.sql(
    'INSERT INTO categories(book_id, category_id, name, created_at_utc) '
    "VALUES ('b1', 'dailyTransport', 'Daily transport', '$_created')",
  );
  await gate.sql(
    'INSERT INTO ledger_accounts(book_id, ledger_account_id, chart_account_id, '
    "currency_code) VALUES ('b1', 'la_expense', 'expense', 'EGP')",
  );
  await gate.db.transaction(() => gate.writeAccountBundle('wallet'));
  return gate;
}

Future<void> _close(_Gate gate) async {
  await gate.holder.database?.close();
  if (await gate.directory.exists()) {
    await gate.directory.delete(recursive: true);
  }
}

final _scope = OperationScope(bookId: 'b1', initiatedByPrincipalId: 'p1');

ExpenseOperation _expense(String key) => ExpenseOperation(
  intent: ExpenseIntent(
    sourceAccountId: 'wallet',
    amount: Money.parse('25.75'),
    categoryId: 'dailyTransport',
    isExceptional: false,
    actorMemberId: 'owner',
  ),
  metadata: TransactionMetadata(
    occurredAt: DateTime.utc(2026, 12, 17, 23, 30),
    note: 'bus',
    paymentMethod: 'cash',
    currencyCode: 'EGP',
  ),
  context: ExecutionContext(
    idempotencyKey: key,
    actorMemberId: 'owner',
    source: 'manual',
    commandType: 'Gate80',
  ),
);

String _d2(String key) => OperationIdentityKey(
  bookId: 'b1',
  namespace: OperationNamespace.expense,
  operationId: key,
).encode();

Future<OperationResult> _run(DriftFinancialEngine engine, String key) {
  final op = _expense(key);
  return engine.execute(op, op.context, scope: _scope);
}

final class _ServiceAbort implements Exception {
  const _ServiceAbort();
}

void main() {
  late _Gate gate;

  setUp(() async => gate = await _open());
  tearDown(() async => _close(gate));

  test('8.0-1 real findRecord and Guard inside the outer transaction see '
      'uncommitted rows written earlier in that transaction', () async {
    final engine = gate.engine();
    final store = gate.store();

    await gate.db.transaction(() async {
      await gate.writeAccountBundle('acct_g1');

      final first = await _run(engine, 'g1');
      expect(first, isA<OperationSucceeded>());
      final ids = (first as OperationSucceeded).summary.createdTransactionIds;

      // Uncommitted: the Receipt and result are visible to the real store.
      final record = await store.findRecord(_d2('g1'));
      expect(record, isNotNull);
      expect(
        (record!.result as OperationSucceeded).summary.createdTransactionIds,
        ids,
      );
      expect(await gate.count('accounts', "account_id = 'acct_g1'"), 1);

      // The real Guard replays from the uncommitted rows: zero new rows.
      final before = await gate.counts();
      final replay = await _run(engine, 'g1');
      expect(replay, isA<OperationSucceeded>());
      expect(
        (replay as OperationSucceeded).summary.createdTransactionIds,
        ids,
      );
      expect(await gate.counts(), before);

      // An uncommitted Receipt without a result is never "nothing happened".
      // Receipts are durable (no DELETE), so the probe runs in a nested
      // transaction that is rolled back on its own.
      await expectLater(
        gate.db.transaction(() async {
          await gate.sql(
            'INSERT INTO financial_idempotency_receipts(book_id, '
            'operation_namespace, operation_id, fingerprint_version, '
            'request_fingerprint, initiated_by_principal_id, result_version, '
            "created_at_utc) VALUES ('b1', 'expense', 'g1-orphan', 1, 'fp', "
            "'p1', 1, '$_created')",
          );
          await expectLater(
            store.findRecord(_d2('g1-orphan')),
            throwsA(
              isA<DriftIdempotencyIntegrityException>().having(
                (e) => e.reason,
                'reason',
                'receipt_without_result',
              ),
            ),
          );
          throw const _ServiceAbort();
        }),
        throwsA(isA<_ServiceAbort>()),
      );
      expect(
        await gate.count(
          'financial_idempotency_receipts',
          "operation_id = 'g1-orphan'",
        ),
        0,
      );
      // The outer transaction's own rows survive the inner rollback.
      expect(await gate.count('accounts', "account_id = 'acct_g1'"), 1);
    });

    // Committed as one unit.
    expect(await gate.count('accounts', "account_id = 'acct_g1'"), 1);
    expect(await gate.store().findRecord(_d2('g1')), isNotNull);
  });

  test('8.0-2 Engine nested transaction succeeds, then the outer transaction '
      'fails: zero rows remain', () async {
    final engine = gate.engine();
    final before = await gate.counts();

    await expectLater(
      gate.db.transaction(() async {
        await gate.writeAccountBundle('acct_g2');
        final result = await _run(engine, 'g2');
        expect(result, isA<OperationSucceeded>());
        expect(await gate.count('transactions', "operation_id = 'g2'"), 1);
        throw const _ServiceAbort();
      }),
      throwsA(isA<_ServiceAbort>()),
    );

    expect(await gate.counts(), before);
    expect(await gate.store().findRecord(_d2('g2')), isNull);
    // The connection is not left inside a transaction: the same key runs
    // afresh and commits.
    expect(await _run(engine, 'g2'), isA<OperationSucceeded>());
    expect(await gate.count('transactions', "operation_id = 'g2'"), 1);
  });

  test('8.0-3 Engine fails after writing the Receipt: the failure surfaces '
      'to the service, which throws, and everything rolls back', () async {
    final engine = gate.engine();
    final before = await gate.counts();
    await gate.sql(
      'CREATE TEMP TRIGGER gate_fail_post BEFORE UPDATE OF posting_state ON '
      "transactions BEGIN SELECT RAISE(ABORT, 'gate forced failure'); END",
    );

    OperationResult? seen;
    await expectLater(
      gate.db.transaction(() async {
        await gate.writeAccountBundle('acct_g3');
        // The Receipt, Transaction, Journal and Entries are written before
        // the forced failure at posting.
        seen = await _run(engine, 'g3');
        if (seen is! OperationSucceeded) throw const _ServiceAbort();
      }),
      throwsA(isA<_ServiceAbort>()),
    );

    expect(seen, isA<OperationFailed>());
    expect(
      (seen! as OperationFailed).error.toString(),
      contains('gate forced failure'),
    );
    expect(await gate.counts(), before);
    expect(await gate.store().findRecord(_d2('g3')), isNull);

    await gate.sql('DROP TRIGGER gate_fail_post');
    expect(await _run(engine, 'g3'), isA<OperationSucceeded>());
  });

  test('8.0-4 a deferred-FK violation fails at the outer COMMIT and rolls '
      'back the whole unit', () async {
    final engine = gate.engine();
    final before = await gate.counts();

    Object? commitError;
    try {
      await gate.db.transaction(() async {
        // Positive Tracking Start whose Opening Balance result never exists.
        await gate.writeAccountBundle(
          'acct_g4',
          state: 'positive_confirmed',
          opNamespace: 'opening_balance',
          opId: 'missing-op',
          ordinal: 1,
        );
        expect(await _run(engine, 'g4'), isA<OperationSucceeded>());
      });
    } catch (error) {
      commitError = error;
    }

    expect(commitError, isNotNull);
    expect(commitError.toString(), contains('FOREIGN KEY'));
    expect(await gate.counts(), before);
    expect(await gate.store().findRecord(_d2('g4')), isNull);

    // The connection is usable and no transaction is left open.
    await gate.db.transaction(() => gate.writeAccountBundle('acct_g4b'));
    expect(await gate.count('accounts', "account_id = 'acct_g4b'"), 1);
    expect(await _run(engine, 'g4'), isA<OperationSucceeded>());
    expect(
      (await gate.db.customSelect('PRAGMA foreign_key_check').get()),
      isEmpty,
    );
  });
}
