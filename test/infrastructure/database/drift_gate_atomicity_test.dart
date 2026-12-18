// Phase 3 gate evidence, chunk G1a: A3 (failure after every write stage) and
// A8 (the post-commit check fails). Test-only; plan:
// docs/implementation/PHASE3_GATE_CLOSING_PLAN_2026-12-18.md §2.
import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/config/category_config.dart';
import 'package:wafferly/financial_engine/domain_guard/domain_guard_pipeline.dart';
import 'package:wafferly/financial_engine/engine/financial_operation_engine.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_guard.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_record.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_store.dart';
import 'package:wafferly/financial_engine/idempotency/operation_identity_key.dart';
import 'package:wafferly/financial_engine/integrity/default_financial_integrity_checker.dart';
import 'package:wafferly/financial_engine/interpretation/default_financial_interpreter.dart';
import 'package:wafferly/financial_engine/memory/memory_traceability_port.dart';
import 'package:wafferly/financial_engine/operations/operation_namespace.dart';
import 'package:wafferly/financial_engine/planning/account_mapping.dart';
import 'package:wafferly/financial_engine/planning/chart_of_accounts.dart';
import 'package:wafferly/financial_engine/planning/default_financial_planner.dart';
import 'package:wafferly/financial_engine/policies/operation_namespace_policy.dart';
import 'package:wafferly/financial_engine/results/operation_result.dart';
import 'package:wafferly/infrastructure/database/drift_account_opening_service.dart';
import 'package:wafferly/infrastructure/database/drift_idempotency_store.dart';
import 'package:wafferly/infrastructure/database/drift_operation_persistence_coordinator.dart';
import 'package:wafferly/infrastructure/database/drift_persistence_mappers.dart';
import 'package:wafferly/infrastructure/database/drift_time_zone_resolver.dart';
import 'package:wafferly/infrastructure/database/wafferly_database.dart'
    show WafferlyDatabase;

import 'support/drift_engine_fixture.dart';

/// A write stage: its name and the event after which the failure is raised.
typedef _Stage = ({String name, String event, String? when});

const _entryCount =
    '(SELECT COUNT(*) FROM ledger_entries WHERE book_id = NEW.book_id '
    'AND journal_id = NEW.journal_id)';

const _Stage _receipt = (
  name: 'Receipt',
  event: 'INSERT ON financial_idempotency_receipts',
  when: null,
);
const _Stage _draftTransaction = (
  name: 'draft Transaction',
  event: 'INSERT ON transactions',
  when: null,
);
const _journalToResult = <_Stage>[
  (name: 'draft Journal', event: 'INSERT ON journals', when: null),
  (
    name: 'Ledger Entry 1',
    event: 'INSERT ON ledger_entries',
    when: '$_entryCount = 1',
  ),
  (
    name: 'Ledger Entry 2',
    event: 'INSERT ON ledger_entries',
    when: '$_entryCount = 2',
  ),
  (
    name: 'Journal posting',
    event: 'UPDATE OF status ON journals',
    when: "NEW.status = 'posted'",
  ),
  (
    name: 'Transaction posting',
    event: 'UPDATE OF posting_state ON transactions',
    when: "NEW.posting_state = 'posted'",
  ),
  (
    name: 'result row',
    event: 'INSERT ON idempotency_transactions',
    when: null,
  ),
];

const _expenseStages = <_Stage>[
  _receipt,
  _draftTransaction,
  ..._journalToResult,
];

const _openAccountStages = <_Stage>[
  (name: 'Ledger Account', event: 'INSERT ON ledger_accounts', when: null),
  (name: 'Account', event: 'INSERT ON accounts', when: null),
  (name: 'Tracking Start', event: 'INSERT ON tracking_starts', when: null),
  _receipt,
  _draftTransaction,
  (
    name: 'Opening Balance details',
    event: 'INSERT ON opening_balance_details',
    when: null,
  ),
  ..._journalToResult,
];

/// Fails right after [stage]. A TEMP trigger lives only on this test
/// connection; the schema in the file is not changed.
Future<void> _injectAfter(DriftEngineFixture fx, _Stage stage) => fx.sql(
  'CREATE TEMP TRIGGER gate_inject AFTER ${stage.event} '
  '${stage.when == null ? '' : 'WHEN ${stage.when} '}'
  "BEGIN SELECT RAISE(ABORT, 'injected after ${stage.name}'); END",
);

void main() {
  late DriftEngineFixture fx;

  setUp(() async => fx = await DriftEngineFixture.open());
  tearDown(() => fx.dispose());

  group('A3 failure after each write stage leaves no partial state', () {
    for (final stage in _expenseStages) {
      test('Expense: after ${stage.name}', () async {
        final engine = fx.engine();
        final before = await fx.snapshot();
        await _injectAfter(fx, stage);

        expect(
          await runGateExpense(engine, gateExpense('exp-a3')),
          failedWith('injected after ${stage.name}'),
        );
        expect(await fx.snapshot(), before);
        expect(
          await fx.storedRecord(OperationNamespace.expense, 'exp-a3'),
          isNull,
        );

        await fx.sql('DROP TRIGGER temp.gate_inject');
        expect(
          await runGateExpense(engine, gateExpense('exp-a3')),
          isA<OperationSucceeded>(),
        );
        await fx.expectIntegrity();
      });
    }

    for (final stage in _openAccountStages) {
      test('openAccount: after ${stage.name}', () async {
        final engine = fx.engine();
        final before = await fx.snapshot();
        await _injectAfter(fx, stage);

        expect(
          await openGateAccount(engine, 'cash1'),
          openingFailedWith('injected after ${stage.name}'),
        );
        expect(await fx.snapshot(), before);
        expect(
          await fx.storedRecord(OperationNamespace.openingBalance, 'ob-1'),
          isNull,
        );

        await fx.sql('DROP TRIGGER temp.gate_inject');
        expect(
          await openGateAccount(engine, 'cash1'),
          openedAccount(replayed: false),
        );
        await fx.expectIntegrity();
      });
    }

    test('openAccount: a deferred-FK failure at its own COMMIT rolls back the '
        'whole unit', () async {
      final engine = fx.engine();
      final before = await fx.snapshot();
      // After the last write, add a Ledger Account linked to an Account that
      // does not exist. Only the deferred FK at COMMIT can reject it.
      await fx.sql(
        'CREATE TEMP TRIGGER gate_inject AFTER INSERT ON '
        'idempotency_transactions BEGIN INSERT INTO ledger_accounts(book_id, '
        'ledger_account_id, chart_account_id, currency_code, '
        "linked_account_id, linked_account_nature) VALUES ('b1', 'la_ghost', "
        "'account_asset', 'EGP', 'ghost', 'asset'); END",
      );

      expect(
        await openGateAccount(engine, 'cash1'),
        openingFailedWith('FOREIGN KEY'),
      );
      expect(await fx.snapshot(), before);

      await fx.sql('DROP TRIGGER temp.gate_inject');
      expect(
        await openGateAccount(engine, 'cash1'),
        openedAccount(replayed: false),
      );
      await fx.expectIntegrity();
    });
  });

  group('A8 the real saveRecord check fails', () {
    const reason =
        'DriftIdempotencyIntegrityException(receipt_missing_after_commit)';

    Matcher realCheckFailure() =>
        isA<DriftIdempotencyIntegrityException>().having(
          (error) => error.reason,
          'reason',
          'receipt_missing_after_commit',
        );

    test('Expense: the data is committed, the first response is the failure, '
        'a retry replays it without duplicates', () async {
      final path = _TamperedPath(fx.db);
      final triggerSql = await path.store.triggerSql();
      path.store.tamperNext = true;

      final first = await path.expense('exp-a8');

      expect(first, failedWith(reason));
      expect(path.store.realFailures, [realCheckFailure()]);
      expect(await path.store.triggerSql(), triggerSql);
      // Committed, despite the reported failure.
      final committed = await fx.snapshot();
      expect(committed['financial_idempotency_receipts'], hasLength(1));
      expect(committed['journals'], hasLength(1));
      expect(committed['ledger_entries'], hasLength(2));
      expect(committed['idempotency_transactions'], hasLength(1));
      final stored = committed['transactions']!.single;
      expect(stored['posting_state'], 'posted');

      // The retry replays the stored result, here and on a factory Engine.
      expect(createdIds(await path.expense('exp-a8')), [
        stored['transaction_id'],
      ]);
      expect(
        createdIds(await runGateExpense(fx.engine(), gateExpense('exp-a8'))),
        [stored['transaction_id']],
      );
      expect(await fx.snapshot(), committed);
      await fx.expectIntegrity();
    });

    test('openAccount: the check runs inside the outer transaction, so the '
        'whole unit rolls back and a retry creates it', () async {
      final path = _TamperedPath(fx.db);
      final triggerSql = await path.store.triggerSql();
      final before = await fx.snapshot();
      path.store.tamperNext = true;

      expect(await path.openAccount('cash1'), openingFailedWith(reason));
      expect(path.store.realFailures, [realCheckFailure()]);
      expect(await fx.snapshot(), before);
      expect(await path.store.triggerSql(), triggerSql);
      expect(
        await fx.storedRecord(OperationNamespace.openingBalance, 'ob-1'),
        isNull,
      );

      // Nothing was stored, so the retry is a new creation, not a replay.
      expect(await path.openAccount('cash1'), openedAccount(replayed: false));
      await fx.expectIntegrity();
    });

    test('control: the same composition without tampering succeeds for both',
        () async {
      final path = _TamperedPath(fx.db);

      expect(await path.expense('exp-ok'), isA<OperationSucceeded>());
      expect(await path.openAccount('cash1'), openedAccount(replayed: false));
      expect(path.store.realSaves, 2);
      expect(path.store.realFailures, isEmpty);
    });
  });
}

/// Delegates to the real [DriftIdempotencyStore]. When [tamperNext] is set it
/// changes the stored Receipt just before the real `saveRecord` check and
/// restores it afterwards. It never throws an exception of its own: it records
/// what the real store threw and lets it pass.
final class _TamperingStore implements IdempotencyStore {
  _TamperingStore(this._db) : _real = DriftIdempotencyStore(_db);

  static const _trigger = 'idempotency_receipt_no_update';

  final WafferlyDatabase _db;
  final DriftIdempotencyStore _real;

  bool tamperNext = false;
  int realSaves = 0;
  final List<Object> realFailures = [];

  Future<String> triggerSql() async {
    final row = await _db
        .customSelect(
          "SELECT sql FROM sqlite_master WHERE type = 'trigger' "
          "AND name = '$_trigger'",
        )
        .getSingle();
    return row.read<String>('sql');
  }

  @override
  Future<IdempotencyRecord?> findRecord(String key) => _real.findRecord(key);

  @override
  Future<void> saveRecord(IdempotencyRecord record) async {
    if (!tamperNext) return _realSave(record);
    tamperNext = false;

    final fingerprint = ScopedRequestIdentity.decode(
      record.requestFingerprint!,
    ).requestFingerprint;
    final recreateTrigger = await triggerSql();
    // Isolated temp database only: the Receipt is immutable otherwise.
    await _db.customStatement('DROP TRIGGER $_trigger');
    try {
      await _setFingerprint(record.key, 'tampered');
      await _realSave(record);
    } finally {
      await _setFingerprint(record.key, fingerprint);
      await _db.customStatement(recreateTrigger);
    }
  }

  Future<void> _realSave(IdempotencyRecord record) async {
    realSaves++;
    try {
      await _real.saveRecord(record);
    } catch (error) {
      realFailures.add(error);
      rethrow;
    }
  }

  Future<void> _setFingerprint(String key, String value) {
    final identity = OperationIdentityKey.decode(key);
    return _db.customStatement(
      'UPDATE financial_idempotency_receipts SET request_fingerprint = ? '
      'WHERE book_id = ? AND operation_namespace = ? AND operation_id = ?',
      [
        value,
        identity.bookId,
        identity.namespace.wireName,
        identity.operationId,
      ],
    );
  }
}

/// The composition of `DriftFinancialEngineFactory.create`, with the tampering
/// store in the Guard. The factory offers no injection point, on purpose.
final class _TamperedPath {
  _TamperedPath(WafferlyDatabase db) : store = _TamperingStore(db) {
    final expectations = DriftOpeningBalanceExpectations();
    _engine = FinancialOperationEngine(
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
      executor: DriftFinancialExecutor(
        DriftOperationPersistenceCoordinator(
          database: db,
          timeZoneResolver: const FixedOffsetTimeZoneResolver(),
          utcClock: () => gateClock,
          committedResults: DriftIdempotencyStore(db),
          openingBalanceExpectations: expectations,
        ),
      ),
      idempotencyGuard: IdempotencyGuard(store: store),
      traceabilityPort: MemoryTraceabilityPort(),
      namespacePolicy: const OperationNamespacePolicy.d13FirstSlice(),
    );
    _opening = DriftAccountOpeningService(
      database: db,
      engine: _engine,
      openingBalanceExpectations: expectations,
      timeZoneResolver: const FixedOffsetTimeZoneResolver(),
      utcClock: () => gateClock,
    );
  }

  final _TamperingStore store;
  late final FinancialOperationEngine _engine;
  late final DriftAccountOpeningService _opening;

  Future<OperationResult> expense(String key) {
    final operation = gateExpense(key);
    return _engine.execute(operation, operation.context, scope: gateScope());
  }

  Future<DriftAccountOpeningResult> openAccount(String accountId) =>
      _opening.openAccount(
        gateAccountRequest(accountId),
        gateContext('ob-1'),
        scope: gateScope(),
      );
}
