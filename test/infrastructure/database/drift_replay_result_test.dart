// Phase 3 gate tests, chunk G2: the D-13 replay result on the Drift path.
// B7 (shape, deltas, overflow), B8 (completeness before commit and on
// replay), B9 (a later operation does not change it), B13 (legacy fields).
import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_record.dart';
import 'package:wafferly/financial_engine/idempotency/operation_identity_key.dart';
import 'package:wafferly/financial_engine/operations/operation_namespace.dart';
import 'package:wafferly/financial_engine/results/financial_operation_replay_result.dart';
import 'package:wafferly/financial_engine/results/operation_result.dart';
import 'package:wafferly/infrastructure/database/drift_account_opening_service.dart';
import 'package:wafferly/infrastructure/database/drift_financial_engine_factory.dart';
import 'package:wafferly/infrastructure/database/drift_idempotency_store.dart';
import 'package:wafferly/infrastructure/database/drift_time_zone_resolver.dart';

import 'support/drift_engine_fixture.dart';

const _instant = '2026-12-17T23:30:00.000Z';
const _localDate = '2026-12-18';
const _zone = 'Etc/GMT-2';

/// The `amount_minor` limit of one row and, per ADR-081, of every total.
const _limit = 9000000000000000;

typedef _Delta = (String account, String currency, int minor);
typedef _Line = (String ledgerAccount, String side, int minor);

/// A stored state that must never count as a complete result: the schema
/// guards that stop it (dropped in the temp file only) and the statements
/// that create it for Transaction `{tx}`.
typedef _Fault = ({String reason, List<String> guards, List<String> sql});

const _faults = <String, _Fault>{
  'a created but unlinked Transaction': (
    reason: 'transaction_without_result',
    guards: [],
    sql: [
      'INSERT INTO transactions(book_id, transaction_id, '
          'operation_namespace, operation_id, transaction_type, source_code, '
          'from_account_id, amount_minor, currency_code, category_id, '
          'initiated_by_principal_id, occurred_at_utc, local_date, '
          "time_zone_id, created_at_utc) SELECT book_id, 'ghost', "
          'operation_namespace, operation_id, transaction_type, source_code, '
          'from_account_id, amount_minor, currency_code, category_id, '
          'initiated_by_principal_id, occurred_at_utc, local_date, '
          'time_zone_id, created_at_utc FROM transactions '
          'WHERE transaction_id = {tx}',
    ],
  ),
  'a Receipt without a result': (
    reason: 'receipt_without_result',
    guards: ['idempotency_transaction_no_delete'],
    sql: ['DELETE FROM idempotency_transactions WHERE transaction_id = {tx}'],
  ),
  'an ordinal gap': (
    reason: 'non_contiguous_result_ordinals',
    guards: ['idempotency_transaction_no_update'],
    sql: [
      'UPDATE idempotency_transactions SET ordinal = 2 '
          'WHERE transaction_id = {tx}',
    ],
  ),
  'a missing primary Journal': (
    reason: 'primary_journal_missing',
    guards: [
      'ledger_entry_immutable_after_post_delete',
      'posted_journal_no_delete',
    ],
    sql: [
      'DELETE FROM ledger_entries WHERE journal_id IN '
          '(SELECT journal_id FROM journals WHERE transaction_id = {tx})',
      'DELETE FROM journals WHERE transaction_id = {tx}',
    ],
  ),
  'an unposted primary Journal': (
    reason: 'primary_journal_not_posted',
    guards: ['posted_journal_immutable'],
    sql: ["UPDATE journals SET status = 'draft' WHERE transaction_id = {tx}"],
  ),
  'a second posted primary Journal': (
    reason: 'multiple_primary_journals',
    guards: ['journal_insert_must_be_draft', 'uq_journal_primary_per_transaction'],
    sql: [
      'INSERT INTO journals(book_id, journal_id, transaction_id, '
          'journal_role, status, occurred_at_utc, local_date, time_zone_id, '
          "created_at_utc) SELECT book_id, 'second', transaction_id, "
          'journal_role, status, occurred_at_utc, local_date, time_zone_id, '
          'created_at_utc FROM journals WHERE transaction_id = {tx}',
    ],
  ),
  'an unposted Transaction': (
    reason: 'result_transaction_not_posted',
    guards: ['transaction_immutable_when_posted'],
    sql: [
      "UPDATE transactions SET posting_state = 'draft' "
          'WHERE transaction_id = {tx}',
    ],
  ),
};

FinancialOperationReplayResult _replayOf(OperationResult? result) {
  final replay = (result! as OperationSucceeded).replayResult;
  expect(replay, isNotNull);
  return replay!;
}

List<_Delta> _deltas(FinancialOperationReplayResult result) => [
  for (final delta in result.balanceDeltas)
    (delta.accountId, delta.currencyCode, delta.amountMinor),
];

Matcher _integrity(String reason) =>
    isA<DriftIdempotencyIntegrityException>().having(
      (error) => error.reason,
      'reason',
      reason,
    );

OperationIdentityKey _identity(
  String operationId, [
  OperationNamespace namespace = OperationNamespace.expense,
]) => OperationIdentityKey(
  bookId: 'b1',
  namespace: namespace,
  operationId: operationId,
);

void main() {
  late DriftEngineFixture fx;

  setUp(() async => fx = await DriftEngineFixture.open());
  tearDown(() => fx.dispose());

  Future<FinancialOperationReplayResult> read(OperationIdentityKey identity) =>
      DriftIdempotencyStore(fx.db).readReplayResult(identity);

  /// Compares [result] with the stored rows field by field, without `==`.
  Future<void> expectMatchesRows(
    FinancialOperationReplayResult result, {
    required String namespace,
    required String operationId,
    required List<_Delta> deltas,
  }) async {
    final stored = (await fx.rows(
      'SELECT t.transaction_id, j.journal_id FROM transactions t '
      'JOIN journals j ON j.transaction_id = t.transaction_id '
      "WHERE t.operation_namespace = '$namespace' "
      "AND t.operation_id = '$operationId'",
    )).single;
    expect(result.bookId, 'b1');
    expect(result.operationNamespace, namespace);
    expect(result.operationId, operationId);
    final created = result.createdTransactions.single;
    expect(created.ordinal, 1);
    expect(created.transactionId, stored['transaction_id']);
    expect(created.primaryJournalId, stored['journal_id']);
    expect(_deltas(result), deltas);
  }

  Future<DriftAccountOpened> openLoan(DriftFinancialEngine engine) async {
    final result = await engine.openAccount(
      DriftAccountOpeningRequest(
        accountId: 'loan1',
        name: 'Loan',
        typeCode: 'loan',
        groupCode: 'liabilities',
        natureCode: 'liability',
        currencyCode: 'EGP',
        opening: gatePositive(amount: '700.10'),
      ),
      gateContext('ob-loan'),
      scope: gateScope(),
    );
    return result as DriftAccountOpened;
  }

  group('B7 the first response and every replay carry the same result', () {
    /// Replays on the same Engine, a new Engine and after reopening the file.
    Future<void> expectSameEverywhere(
      DriftFinancialEngine engine,
      FinancialOperationReplayResult first,
      Future<OperationResult?> Function(DriftFinancialEngine) run,
      Future<void> Function(FinancialOperationReplayResult) check,
    ) async {
      await check(first);
      final before = await fx.snapshot();
      for (final replayOn in [
        () async => engine,
        () async => fx.engine(),
        () async {
          await fx.reopen();
          return fx.engine();
        },
      ]) {
        final replay = _replayOf(await run(await replayOn()));
        await check(replay);
        expect(replay, first);
        expect(identical(replay, first), isFalse);
      }
      expect(await fx.snapshot(), before);
    }

    test('Expense: a negative delta on the asset', () async {
      final engine = fx.engine();
      Future<OperationResult> run(DriftFinancialEngine on) =>
          runGateExpense(on, gateExpense('exp-1'));
      await expectSameEverywhere(
        engine,
        _replayOf(await run(engine)),
        run,
        (result) => expectMatchesRows(
          result,
          namespace: 'expense',
          operationId: 'exp-1',
          deltas: [('wallet', 'EGP', -2575)],
        ),
      );
    });

    test('positive Opening Balance of an asset: a positive delta', () async {
      final engine = fx.engine();
      Future<OperationResult?> run(DriftFinancialEngine on) async =>
          (await openGateAccount(on, 'cash1') as DriftAccountOpened)
              .openingBalance;
      await expectSameEverywhere(
        engine,
        _replayOf(await run(engine)),
        run,
        (result) => expectMatchesRows(
          result,
          namespace: 'opening_balance',
          operationId: 'ob-1',
          deltas: [('cash1', 'EGP', 150025)],
        ),
      );
    });

    test('positive Opening Balance of a loan: a positive delta', () async {
      final engine = fx.engine();
      Future<OperationResult?> run(DriftFinancialEngine on) async =>
          (await openLoan(on)).openingBalance;
      await expectSameEverywhere(
        engine,
        _replayOf(await run(engine)),
        run,
        (result) => expectMatchesRows(
          result,
          namespace: 'opening_balance',
          operationId: 'ob-loan',
          deltas: [('loan1', 'EGP', 70010)],
        ),
      );
    });

    test("the coordinator's own race re-read returns the same result",
        () async {
      // Each Engine has its own Guard. The clock is read only by the
      // coordinator, so two reads prove that both requests reached it.
      var coordinatorRuns = 0;
      DriftFinancialEngine racing() => DriftFinancialEngineFactory.create(
        holder: fx.holder,
        timeZoneResolver: const FixedOffsetTimeZoneResolver(),
        utcClock: () {
          coordinatorRuns++;
          return gateClock;
        },
      );
      final results = await Future.wait([
        runGateExpense(racing(), gateExpense('exp-race')),
        runGateExpense(racing(), gateExpense('exp-race')),
      ]);

      expect(coordinatorRuns, 2);
      expect(await fx.rows('SELECT 1 FROM transactions'), hasLength(1));
      for (final result in results) {
        await expectMatchesRows(
          _replayOf(result),
          namespace: 'expense',
          operationId: 'exp-race',
          deltas: [('wallet', 'EGP', -2575)],
        );
      }
    });

    test('saveRecord rejects a result whose delta differs from the stored '
        'rows, although the Transaction ids match', () async {
      final engine = fx.engine();
      final first = await runGateExpense(engine, gateExpense('exp-1'));
      final replay = _replayOf(first);
      final store = DriftIdempotencyStore(fx.db);
      final record = (await fx.storedRecord(
        OperationNamespace.expense,
        'exp-1',
      ))!;
      await store.saveRecord(record);

      for (final wrong in [
        null,
        FinancialOperationReplayResult(
          bookId: replay.bookId,
          operationNamespace: replay.operationNamespace,
          operationId: replay.operationId,
          createdTransactions: replay.createdTransactions,
          balanceDeltas: const [
            AccountBalanceDelta(
              accountId: 'wallet',
              currencyCode: 'EGP',
              amountMinor: -2574,
            ),
          ],
        ),
      ]) {
        await expectLater(
          store.saveRecord(
            IdempotencyRecord(
              key: record.key,
              requestFingerprint: record.requestFingerprint,
              result: OperationSucceeded(
                summary: (first as OperationSucceeded).summary,
                replayResult: wrong,
              ),
            ),
          ),
          throwsA(_integrity('result_mismatch_after_commit')),
        );
      }
    });
  });

  group('B7 the reader on hand-written rows', () {
    test('two Transactions and two currencies: ordinals keep creation order, '
        'deltas are per Account and currency in a fixed order', () async {
      await _openUsdWallet(fx);
      await _receipt(fx, 'multi');
      // The ids sort opposite to the ordinals, and the Accounts opposite to
      // the insertion order.
      await _transaction(fx, 'multi', 'tx-z', ordinal: 1);
      await _transaction(
        fx,
        'multi',
        'tx-a',
        ordinal: 2,
        account: 'a-usd',
        currency: 'USD',
        amount: 42,
      );

      final result = await read(_identity('multi'));
      expect(
        [
          for (final created in result.createdTransactions)
            (created.ordinal, created.transactionId, created.primaryJournalId),
        ],
        [(1, 'tx-z', 'j-tx-z'), (2, 'tx-a', 'j-tx-a')],
      );
      expect(_deltas(result), [('a-usd', 'USD', -42), ('wallet', 'EGP', -100)]);

      await fx.reopen();
      expect(await read(_identity('multi')), result);
    });

    test('one Account in two Transactions is one exact sum', () async {
      await _receipt(fx, 'multi');
      await _transaction(fx, 'multi', 'tx-1', ordinal: 1, amount: 100);
      await _transaction(fx, 'multi', 'tx-2', ordinal: 2, amount: 23);
      expect(_deltas(await read(_identity('multi'))), [
        ('wallet', 'EGP', -123),
      ]);
    });

    test('a system-origin Account and the Expense total are not returned',
        () async {
      await fx.db.transaction(() async {
        await fx.sql(
          'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
          'chart_account_id, currency_code, linked_account_id, '
          "linked_account_nature) VALUES ('b1', 'la_system', "
          "'account_liability', 'EGP', 'system', 'liability')",
        );
        await fx.sql(
          'INSERT INTO accounts(book_id, account_id, name, group_code, '
          'type_code, nature_code, currency_code, account_origin, system_key, '
          "ledger_account_id, created_at_utc) VALUES ('b1', 'system', "
          "'Temporary debt', 'liabilities', 'debt', 'liability', 'EGP', "
          "'system', 'temp_debt_account', 'la_system', '$_instant')",
        );
        await fx.sql(
          'INSERT INTO tracking_starts(book_id, account_id, '
          'tracking_started_at_utc, local_date, time_zone_id, '
          'opening_state_code, provenance_type, created_at_utc) VALUES '
          "('b1', 'system', '$_instant', '$_localDate', '$_zone', "
          "'not_entered', 'test', '$_instant')",
        );
      });
      await _receipt(fx, 'op');
      await _transaction(
        fx,
        'op',
        'tx',
        ordinal: 1,
        extra: [('la_system', 'debit', 5), ('la_expense', 'credit', 5)],
      );
      expect(_deltas(await read(_identity('op'))), [('wallet', 'EGP', -100)]);
    });

    test('a later reversal Journal of the Transaction does not change the '
        'original result', () async {
      final first = _replayOf(
        await runGateExpense(fx.engine(), gateExpense('exp-1')),
      );
      final tx = first.createdTransactions.single.transactionId;
      await _receipt(fx, 'invalidation');
      await fx.sql(
        'INSERT INTO financial_invalidations(book_id, invalidation_id, '
        'original_transaction_id, reason_code, initiated_by_principal_id, '
        'occurred_at_utc, local_date, time_zone_id, operation_namespace, '
        "operation_id) VALUES ('b1', 'inv', '$tx', 'test', 'p1', "
        "'$_instant', '$_localDate', '$_zone', 'expense', 'invalidation')",
      );
      await _journal(
        fx,
        'j-reversal',
        tx,
        [('wallet', 'debit', 2575), ('la_expense', 'credit', 2575)],
        role: 'reversal',
        invalidationId: 'inv',
      );

      expect(
        _replayOf(await runGateExpense(fx.engine(), gateExpense('exp-1'))),
        first,
      );
    });
  });

  group('B7 balance-delta overflow (D-13 §3.2)', () {
    // Every entry below is valid on its own; only the exact sum differs.
    Future<void> expense(String op, int amount, List<_Line> extra) async {
      await _receipt(fx, op);
      await _transaction(fx, op, 'tx', ordinal: 1, amount: amount, extra: extra);
    }

    Future<void> expectOutOfRange(String op) async {
      await expectLater(
        read(_identity(op)),
        throwsA(_integrity('balance_delta_out_of_range')),
      );
      await expectLater(
        fx.storedRecord(OperationNamespace.expense, op),
        throwsA(_integrity('balance_delta_out_of_range')),
      );
    }

    test('negative: exactly at the limit succeeds', () async {
      await expense('op', _limit, const []);
      expect(_deltas(await read(_identity('op'))), [
        ('wallet', 'EGP', -_limit),
      ]);
    });

    test('negative: one minor unit past the limit fails', () async {
      await expense('op', _limit, const [
        ('la_expense', 'debit', 1),
        ('wallet', 'credit', 1),
      ]);
      await expectOutOfRange('op');
    });

    test('positive: exactly at the limit succeeds', () async {
      await expense('op', 1, const [
        ('wallet', 'debit', _limit),
        ('la_expense', 'credit', _limit),
        ('wallet', 'debit', 1),
        ('la_expense', 'credit', 1),
      ]);
      expect(_deltas(await read(_identity('op'))), [('wallet', 'EGP', _limit)]);
    });

    test('positive: one minor unit past the limit fails', () async {
      await expense('op', 1, const [
        ('wallet', 'debit', _limit),
        ('la_expense', 'credit', _limit),
        ('wallet', 'debit', 2),
        ('la_expense', 'credit', 2),
      ]);
      await expectOutOfRange('op');
    });

    test('a running total past the limit is fine when the exact sum is in '
        'range', () async {
      await expense('op', _limit, const [
        ('la_expense', 'debit', _limit),
        ('wallet', 'credit', _limit),
        ('wallet', 'debit', _limit),
        ('la_expense', 'credit', _limit),
      ]);
      expect(_deltas(await read(_identity('op'))), [
        ('wallet', 'EGP', -_limit),
      ]);
    });

    test('a sum of exactly 2^64, which 64-bit arithmetic wraps to 0, fails',
        () async {
      // 2049 entries at the limit and one for the rest, over 5 Transactions
      // (a Journal holds at most 1000 lines).
      final rest = (BigInt.two.pow(64) - BigInt.from(2049) * BigInt.from(_limit))
          .toInt();
      expect(rest, inInclusiveRange(1, _limit));
      await _receipt(fx, 'op');
      for (var part = 1; part <= 5; part++) {
        await _transaction(
          fx,
          'op',
          'tx-$part',
          ordinal: part,
          amount: _limit,
          extra: [
            for (var pair = 1; pair < 410; pair++) ...[
              ('la_expense', 'debit', part == 5 && pair == 409 ? rest : _limit),
              ('wallet', 'credit', part == 5 && pair == 409 ? rest : _limit),
            ],
          ],
        );
      }
      expect(
        await fx.rows(
          "SELECT COUNT(*) AS n FROM ledger_entries WHERE entry_side = 'credit'",
        ),
        [
          {'n': 2050},
        ],
      );
      await expectOutOfRange('op');
    });
  });

  group('B9 a later operation does not change the original result', () {
    /// The current balance of `wallet`, from every posted entry.
    Future<int> walletBalance() async {
      final entries = await fx.rows(
        'SELECT e.entry_side, e.amount_minor FROM ledger_entries e '
        'JOIN journals j ON j.journal_id = e.journal_id '
        'JOIN ledger_accounts la '
        'ON la.ledger_account_id = e.ledger_account_id '
        "WHERE j.status = 'posted' AND la.linked_account_id = 'wallet'",
      );
      return entries.fold<int>(0, (total, entry) {
        final amount = entry['amount_minor']! as int;
        return entry['entry_side'] == 'debit' ? total + amount : total - amount;
      });
    }

    test('replay returns the original delta while the balance has moved, also '
        'after reopen', () async {
      final first = _replayOf(
        await runGateExpense(fx.engine(), gateExpense('exp-1')),
      );
      expect(_deltas(first), [('wallet', 'EGP', -2575)]);
      expect(await walletBalance(), -2575);

      final second = _replayOf(
        await runGateExpense(
          fx.engine(),
          gateExpense('exp-2', amount: '10.00'),
        ),
      );
      expect(_deltas(second), [('wallet', 'EGP', -1000)]);

      for (final reopen in [false, true]) {
        if (reopen) await fx.reopen();
        expect(await walletBalance(), -3575);
        final replay = _replayOf(
          await runGateExpense(fx.engine(), gateExpense('exp-1')),
        );
        expect(_deltas(replay), [('wallet', 'EGP', -2575)]);
        expect(replay, first);
      }
    });
  });

  group('B8 an incomplete result', () {
    Future<void> dropGuards(_Fault fault) async {
      for (final guard in fault.guards) {
        await fx.sql(
          guard.startsWith('uq_') ? 'DROP INDEX $guard' : 'DROP TRIGGER $guard',
        );
      }
    }

    /// Creates the fault right after the last write, inside the operation's
    /// own transaction. The TEMP trigger lives on this connection only.
    Future<void> injectBeforeCommit(_Fault fault) async {
      await dropGuards(fault);
      await fx.sql(
        'CREATE TEMP TRIGGER gate_inject AFTER INSERT ON '
        'idempotency_transactions BEGIN '
        '${fault.sql.map((s) => '${s.replaceAll('{tx}', 'NEW.transaction_id')};').join(' ')} '
        'END',
      );
    }

    for (final MapEntry(key: name, value: fault) in _faults.entries) {
      test('$name fails before commit and leaves zero rows', () async {
        final engine = fx.engine();
        final before = await fx.snapshot();
        await injectBeforeCommit(fault);

        expect(
          await runGateExpense(engine, gateExpense('exp-b8')),
          failedWith('DriftIdempotencyIntegrityException(${fault.reason})'),
        );
        expect(await fx.snapshot(), before);

        await fx.sql('DROP TRIGGER temp.gate_inject');
        expect(
          await runGateExpense(engine, gateExpense('exp-b8')),
          isA<OperationSucceeded>(),
        );
        await fx.expectIntegrity();
      });

      test('$name fails closed on replay and is not repaired', () async {
        final ids = createdIds(
          await runGateExpense(fx.engine(), gateExpense('exp-b8')),
        );
        await dropGuards(fault);
        for (final statement in fault.sql) {
          await fx.sql(statement.replaceAll('{tx}', "'${ids.single}'"));
        }
        final before = await fx.snapshot();

        expect(
          await runGateExpense(fx.engine(), gateExpense('exp-b8')),
          failedWith('DriftIdempotencyIntegrityException(${fault.reason})'),
        );
        expect(await fx.snapshot(), before);
      });
    }

    test('in openAccount it rolls back the whole unit', () async {
      final engine = fx.engine();
      final before = await fx.snapshot();
      await injectBeforeCommit(_faults['a created but unlinked Transaction']!);

      expect(
        await openGateAccount(engine, 'cash1'),
        openingFailedWith('transaction_without_result'),
      );
      expect(await fx.snapshot(), before);

      await fx.sql('DROP TRIGGER temp.gate_inject');
      expect(
        await openGateAccount(engine, 'cash1'),
        openedAccount(replayed: false),
      );
    });

    test('a result linked to a Transaction of another operation fails closed',
        () async {
      await runGateExpense(fx.engine(), gateExpense('exp-1'));
      final other = createdIds(
        await runGateExpense(fx.engine(), gateExpense('exp-2')),
      ).single;
      // The composite FK and the result guard both forbid this state.
      await fx.sql('PRAGMA foreign_keys = OFF');
      await fx.sql('DROP TRIGGER idempotency_transaction_result_guard');
      await fx.sql('DROP TRIGGER idempotency_transaction_no_delete');
      await fx.sql(
        "DELETE FROM idempotency_transactions WHERE operation_id = 'exp-2'",
      );
      await fx.sql(
        'INSERT INTO idempotency_transactions(book_id, operation_namespace, '
        "operation_id, ordinal, transaction_id) VALUES ('b1', 'expense', "
        "'exp-1', 2, '$other')",
      );

      expect(
        await runGateExpense(fx.engine(), gateExpense('exp-1')),
        failedWith('result_transaction_identity_mismatch'),
      );
    });

    test('one Transaction linked twice fails closed in the reader', () async {
      final tx = createdIds(
        await runGateExpense(fx.engine(), gateExpense('exp-1')),
      ).single;
      expect(await read(_identity('exp-1')), isNotNull);
      // The table's own UNIQUE (book_id, transaction_id) forbids this state,
      // and a table constraint cannot be dropped. So the link table is rebuilt
      // without constraints, in this temp file only. With foreign_keys OFF,
      // DROP TABLE leaves the tables that reference it alone; it also removes
      // the table's triggers, which would block the second link.
      await fx.sql('PRAGMA foreign_keys = OFF');
      await fx.sql('DROP TABLE idempotency_transactions');
      await fx.sql(
        'CREATE TABLE idempotency_transactions(book_id TEXT, '
        'operation_namespace TEXT, operation_id TEXT, ordinal INTEGER, '
        'transaction_id TEXT)',
      );
      await fx.sql(
        'INSERT INTO idempotency_transactions VALUES '
        "('b1', 'expense', 'exp-1', 1, '$tx'), "
        "('b1', 'expense', 'exp-1', 2, '$tx')",
      );

      await expectLater(
        read(_identity('exp-1')),
        throwsA(_integrity('duplicate_result_transaction')),
      );
    });
  });

  group('B13 the legacy summary', () {
    test('balanceChanges and createdMutationIds stay empty on Drift, first '
        'response and replay', () async {
      final engine = fx.engine();
      for (var call = 0; call < 2; call++) {
        for (final result in [
          await runGateExpense(engine, gateExpense('exp-1')),
          (await openGateAccount(engine, 'cash1') as DriftAccountOpened)
              .openingBalance!,
        ]) {
          final succeeded = result as OperationSucceeded;
          expect(succeeded.summary.balanceChanges, isEmpty);
          expect(succeeded.summary.createdMutationIds, isEmpty);
          expect(succeeded.summary.createdTransactionIds, [
            succeeded.replayResult!.createdTransactions.single.transactionId,
          ]);
        }
      }
    });
  });
}

/// Opens `a-usd`, a USD liquidity Account, and the USD Expense Ledger Account.
Future<void> _openUsdWallet(DriftEngineFixture fx) async {
  await fx.sql(
    'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
    "chart_account_id, currency_code) VALUES ('b1', 'la_expense_usd', "
    "'expense', 'USD')",
  );
  final opened = await fx.engine().openAccount(
    DriftAccountOpeningRequest(
      accountId: 'a-usd',
      name: 'Dollars',
      typeCode: 'cash',
      groupCode: 'liquidity',
      natureCode: 'asset',
      currencyCode: 'USD',
      opening: DriftNotEnteredOpening(occurredAt: gateInstant),
    ),
    gateContext('unused'),
    scope: gateScope(),
  );
  expect(opened, openedAccount(replayed: false));
}

Future<void> _receipt(DriftEngineFixture fx, String operationId) => fx.sql(
  'INSERT INTO financial_idempotency_receipts(book_id, operation_namespace, '
  'operation_id, fingerprint_version, request_fingerprint, '
  'initiated_by_principal_id, result_version, created_at_utc) '
  "VALUES ('b1', 'expense', ?, 1, 'fp', 'p1', 1, '$_instant')",
  [operationId],
);

/// Writes one posted Expense under [operationId] through every schema guard:
/// Expense debit and Account credit of [amount], then [extra] lines.
Future<void> _transaction(
  DriftEngineFixture fx,
  String operationId,
  String transactionId, {
  required int ordinal,
  String account = 'wallet',
  String currency = 'EGP',
  int amount = 100,
  List<_Line> extra = const [],
}) => fx.db.transaction(() async {
  await fx.sql(
    'INSERT INTO transactions(book_id, transaction_id, operation_namespace, '
    'operation_id, transaction_type, source_code, from_account_id, '
    'amount_minor, currency_code, category_id, initiated_by_principal_id, '
    'occurred_at_utc, local_date, time_zone_id, created_at_utc) VALUES '
    "('b1', ?, 'expense', ?, 'expense', 'manual', ?, ?, ?, 'bills', 'p1', "
    "'$_instant', '$_localDate', '$_zone', '$_instant')",
    [transactionId, operationId, account, amount, currency],
  );
  await _journal(fx, 'j-$transactionId', transactionId, [
    (currency == 'EGP' ? 'la_expense' : 'la_expense_usd', 'debit', amount),
    (account, 'credit', amount),
    ...extra,
  ], currency: currency);
  await fx.sql(
    "UPDATE transactions SET posting_state = 'posted' WHERE transaction_id = ?",
    [transactionId],
  );
  await fx.sql(
    'INSERT INTO idempotency_transactions(book_id, operation_namespace, '
    "operation_id, ordinal, transaction_id) VALUES ('b1', 'expense', ?, ?, ?)",
    [operationId, ordinal, transactionId],
  );
});

/// Writes and posts a Journal. A line names a Ledger Account, or a user
/// Account by its id.
Future<void> _journal(
  DriftEngineFixture fx,
  String journalId,
  String transactionId,
  List<_Line> lines, {
  String currency = 'EGP',
  String role = 'primary',
  String? invalidationId,
}) => fx.db.transaction(() async {
  await fx.sql(
    'INSERT INTO journals(book_id, journal_id, transaction_id, '
    'invalidation_id, journal_role, occurred_at_utc, local_date, '
    "time_zone_id, created_at_utc) VALUES ('b1', ?, ?, ?, ?, '$_instant', "
    "'$_localDate', '$_zone', '$_instant')",
    [journalId, transactionId, invalidationId, role],
  );
  for (final (index, (account, side, minor)) in lines.indexed) {
    await fx.sql(
      'INSERT INTO ledger_entries(book_id, journal_id, entry_id, '
      'line_number, ledger_account_id, entry_side, amount_minor, '
      'currency_code, occurred_at_utc, local_date, time_zone_id) VALUES '
      "('b1', ?, ?, ?, ?, ?, ?, ?, '$_instant', '$_localDate', '$_zone')",
      [
        journalId,
        '$journalId:$index',
        index,
        account.startsWith('la_')
            ? account
            : DriftAccountOpeningService.ledgerAccountIdFor(account),
        side,
        minor,
        currency,
      ],
    );
  }
  await fx.sql("UPDATE journals SET status = 'posted' WHERE journal_id = ?", [
    journalId,
  ]);
});
