// Phase 3 gate tests, chunk G3 (B10): owner-only Book access (D-4).
//
// Every case runs the real Drift path from the real factory. `p1` owns Book
// `b1`, `p2` owns Book `b2`, and `p3` owns nothing.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/financial_engine/execution/operation_execution_envelope.dart';
import 'package:wafferly/financial_engine/memory/memory_traceability_port.dart';
import 'package:wafferly/financial_engine/operations/expense_operation.dart';
import 'package:wafferly/financial_engine/results/operation_result.dart';
import 'package:wafferly/infrastructure/database/drift_account_opening_service.dart';
import 'package:wafferly/infrastructure/database/drift_book_access_policy.dart';
import 'package:wafferly/infrastructure/database/drift_financial_engine_factory.dart';
import 'package:wafferly/infrastructure/database/drift_time_zone_resolver.dart';

import 'support/drift_engine_fixture.dart';

const _created = '2026-12-01T00:00:00.000Z';

OperationScope _scope(String bookId, String principalId) =>
    OperationScope(bookId: bookId, initiatedByPrincipalId: principalId);

Matcher _operationRejected(String reason) =>
    isA<OperationRejected>().having((r) => r.reason, 'reason', reason);

/// The denial carries the fixed reason and nothing about the Book.
final _openingDenied = isA<DriftAccountOpeningRejected>()
    .having((r) => r.reason, 'reason', 'book_access_denied')
    .having((r) => r.detail, 'detail', isEmpty);

final _openings = <String, DriftOpeningState>{
  'positive': gatePositive(),
  'zero_confirmed': DriftZeroConfirmedOpening(occurredAt: gateInstant),
  'not_entered': DriftNotEnteredOpening(occurredAt: gateInstant),
};

void main() {
  late DriftEngineFixture env;

  setUp(() async {
    env = await DriftEngineFixture.open();
    await env.sql(
      'INSERT INTO principals(principal_id, created_at_utc) '
      "VALUES ('p2', '$_created'), ('p3', '$_created')",
    );
    await env.sql(
      'INSERT INTO books(book_id, owner_principal_id, name, '
      'base_currency_code, time_zone_id, created_at_utc) '
      "VALUES ('b2', 'p2', 'Second', 'EGP', 'Etc/GMT-2', '$_created')",
    );
    await env.sql(
      'INSERT INTO members(book_id, member_id, display_name) '
      "VALUES ('b2', 'owner', 'Owner'), ('b1', 'p2', 'A member of b1')",
    );
    await env.sql(
      'INSERT INTO categories(book_id, category_id, name, created_at_utc) '
      "VALUES ('b2', 'dailyTransport', 'Daily transport', '$_created')",
    );
    await env.sql(
      'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
      "chart_account_id, currency_code) VALUES ('b2', 'la_expense', "
      "'expense', 'EGP'), ('b2', 'la_obe', 'opening_balance_equity', 'EGP')",
    );
  });

  tearDown(() => env.dispose());

  Future<OperationResult> expense(
    DriftFinancialEngine engine,
    ExpenseOperation operation,
    OperationScope scope,
  ) => engine.execute(operation, operation.context, scope: scope);

  Future<DriftAccountOpeningResult> opening(
    DriftFinancialEngine engine,
    String accountId,
    DriftOpeningState state,
    OperationScope scope,
  ) => engine.openAccount(
    gateAccountRequest(accountId, opening: state),
    gateContext('ob-$accountId'),
    scope: scope,
  );

  group('policy', () {
    test('only the Book owner is allowed, with no Member fallback', () async {
      final policy = DriftBookAccessPolicy(env.db);
      expect(await policy.check(_scope('b1', 'p1')), DriftBookAccess.allowed);
      expect(await policy.check(_scope('b2', 'p2')), DriftBookAccess.allowed);
      // `p2` is also the id of a Member of b1.
      expect(await policy.check(_scope('b1', 'p2')), DriftBookAccess.denied);
      expect(await policy.check(_scope('b2', 'p1')), DriftBookAccess.denied);
      expect(await policy.check(_scope('b1', 'p3')), DriftBookAccess.denied);
      // Not trimmed or case-folded, and an unknown Principal is not special.
      expect(await policy.check(_scope('b1', 'P1')), DriftBookAccess.denied);
      expect(await policy.check(_scope('b1', 'p1 ')), DriftBookAccess.denied);
      expect(await policy.check(_scope('b1', 'nobody')), DriftBookAccess.denied);
      expect(
        await policy.check(_scope('missing', 'p1')),
        DriftBookAccess.bookNotFound,
      );
    });
  });

  group('execute', () {
    for (final principal in ['p2', 'p3', 'nobody']) {
      test('a new Expense by non-owner $principal is denied, writes nothing '
          'and does not use up the key', () async {
        final engine = env.engine();
        final operation = gateExpense('op-new');
        final before = await env.snapshot();

        expect(
          await expense(engine, operation, _scope('b1', principal)),
          _operationRejected('book_access_denied'),
        );
        expect(await env.snapshot(), before);

        expect(
          await expense(engine, operation, _scope('b1', 'p1')),
          isA<OperationSucceeded>(),
        );
      });
    }

    test('a stored result is not replayed to a non-owner; the owner still '
        'gets it', () async {
      final operation = gateExpense('op-stored');
      final first = await runGateExpense(env.engine(), operation);
      final before = await env.snapshot();

      // The same Engine, and a new one that has only the stored Receipt.
      final engine = env.engine();
      for (final target in [engine, env.engine()]) {
        expect(
          await expense(target, operation, _scope('b1', 'p2')),
          _operationRejected('book_access_denied'),
        );
      }
      // A different request under the same key looks exactly the same: the
      // denial does not reveal that the key exists.
      expect(
        await expense(
          engine,
          gateExpense('op-stored', amount: '1.00'),
          _scope('b1', 'p2'),
        ),
        _operationRejected('book_access_denied'),
      );
      expect(await env.snapshot(), before);

      final replay = await runGateExpense(engine, operation);
      expect(createdIds(replay), createdIds(first));
      expect(await env.snapshot(), before);
    });

    test('a non-owner does not share an in-flight result', () async {
      final operation = gateExpense('op-in-flight');
      final traces = MemoryTraceabilityPort();
      late final DriftFinancialEngine engine;
      Future<OperationResult>? intruder;
      // The coordinator reads the clock while the owner's operation holds its
      // Guard reservation, so the second call really starts in flight. It
      // starts in the root zone: inside this one it would join the owner's
      // transaction.
      engine = DriftFinancialEngineFactory.create(
        holder: env.holder,
        timeZoneResolver: const FixedOffsetTimeZoneResolver(),
        traceabilityPort: traces,
        utcClock: () {
          intruder ??= Zone.root.run(
            () => expense(engine, operation, _scope('b1', 'p2')),
          );
          return gateClock;
        },
      );

      final owner = await expense(engine, operation, _scope('b1', 'p1'));
      expect(intruder, isNotNull, reason: 'the second call never started');
      expect(owner, isA<OperationSucceeded>());
      expect(await intruder, _operationRejected('book_access_denied'));
      // Only the owner's call reached the Engine.
      expect(traces.records, hasLength(1));
      expect(
        await env.rows(
          'SELECT book_id, initiated_by_principal_id FROM transactions',
        ),
        [
          {'book_id': 'b1', 'initiated_by_principal_id': 'p1'},
        ],
      );
    });

    test('two in-flight calls by the owner still share one result', () async {
      final engine = env.engine();
      final operation = gateExpense('op-owner-twice');
      final results = await Future.wait([
        runGateExpense(engine, operation),
        runGateExpense(engine, operation),
      ]);
      expect(createdIds(results[0]), createdIds(results[1]));
      expect(await env.rows('SELECT 1 FROM transactions'), hasLength(1));
    });

    test('the owner of one Book is denied on another, both ways', () async {
      final engine = env.engine();
      final operation = gateExpense('op-cross');
      final before = await env.snapshot();
      expect(
        await expense(engine, operation, _scope('b1', 'p2')),
        _operationRejected('book_access_denied'),
      );
      expect(
        await expense(engine, operation, _scope('b2', 'p1')),
        _operationRejected('book_access_denied'),
      );
      expect(await env.snapshot(), before);
    });

    test('a Book that does not exist is rejected with zero rows', () async {
      final before = await env.snapshot();
      expect(
        await expense(
          env.engine(),
          gateExpense('op-no-book'),
          _scope('missing', 'p1'),
        ),
        _operationRejected('book_not_found'),
      );
      expect(await env.snapshot(), before);
    });

    test('a failing access check fails closed, without throwing', () async {
      final engine = env.engine();
      await env.sql('PRAGMA foreign_keys = OFF');
      await env.sql('ALTER TABLE books RENAME TO books_hidden');
      final result = await runGateExpense(engine, gateExpense('op-broken'));
      expect(result, failedWith('no such table'));
      expect(await env.rows('SELECT 1 FROM transactions'), isEmpty);
    });

    test('after the Book changes owner, the new owner passes the policy but '
        "the Guard still refuses the previous owner's key", () async {
      final operation = gateExpense('op-owner-change');
      await runGateExpense(env.engine(), operation);
      await env.sql(
        "UPDATE books SET owner_principal_id = 'p2' WHERE book_id = 'b1'",
      );
      final before = await env.snapshot();
      final engine = env.engine();

      expect(
        await expense(engine, operation, _scope('b1', 'p2')),
        failedWith('IdempotencyConflictException'),
      );
      expect(
        await expense(engine, operation, _scope('b1', 'p1')),
        _operationRejected('book_access_denied'),
      );
      expect(await env.snapshot(), before);
    });
  });

  group('openAccount', () {
    for (final MapEntry(key: name, value: state) in _openings.entries) {
      test('$name: creation by a non-owner is denied with zero rows; the owner '
          'then creates it', () async {
        final engine = env.engine();
        final before = await env.snapshot();
        for (final principal in ['p2', 'p3', 'nobody']) {
          expect(
            await opening(engine, 'acc', state, _scope('b1', principal)),
            _openingDenied,
            reason: principal,
          );
        }
        expect(await env.snapshot(), before);

        expect(
          await opening(engine, 'acc', state, _scope('b1', 'p1')),
          openedAccount(replayed: false),
        );
      });

      test('$name: an existing Account is neither replayed nor described to a '
          'non-owner; the owner still replays it', () async {
        await opening(env.engine(), 'acc', state, _scope('b1', 'p1'));
        final engine = env.engine();
        final before = await env.snapshot();

        expect(
          await opening(engine, 'acc', state, _scope('b1', 'p2')),
          _openingDenied,
        );
        // A differing request would be a conflict for the owner; a non-owner
        // gets the same denial.
        final other = DriftZeroConfirmedOpening(
          occurredAt: gateInstant.add(const Duration(minutes: 1)),
        );
        expect(
          await opening(engine, 'acc', other, _scope('b1', 'p2')),
          _openingDenied,
        );
        expect(
          await opening(engine, 'acc', state, _scope('b1', 'p1')),
          openedAccount(replayed: true),
        );
        expect(await env.snapshot(), before);
      });
    }

    test('the owner of one Book is denied on another, and opens an Account '
        'in their own', () async {
      final engine = env.engine();
      final state = _openings['positive']!;
      final before = await env.snapshot();
      expect(
        await opening(engine, 'acc', state, _scope('b2', 'p1')),
        _openingDenied,
      );
      expect(await env.snapshot(), before);
      expect(
        await opening(engine, 'acc', state, _scope('b2', 'p2')),
        openedAccount(replayed: false),
      );
    });

    test('a Book that does not exist is rejected with zero rows', () async {
      final before = await env.snapshot();
      expect(
        await opening(
          env.engine(),
          'acc',
          _openings['not_entered']!,
          _scope('missing', 'p1'),
        ),
        isA<DriftAccountOpeningRejected>().having(
          (r) => r.reason,
          'reason',
          'book_not_found',
        ),
      );
      expect(await env.snapshot(), before);
    });
  });
}
