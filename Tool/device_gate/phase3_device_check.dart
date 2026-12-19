// Phase 3 gate G5 (C6): a standalone diagnostic app for a dedicated, empty
// Android emulator. It is not an integration_test and never runs main.dart.
//
// On the app's own database path it only opens the Drift database and reads
// it. The one Expense and one Opening Balance go into a separate temporary
// database file. Hive is never opened.
//
// Build with --dart-define=GATE_RUN_ID=... and --dart-define=GATE_COMMIT=...
// The evidence is the `[wafferly.gate]` lines in logcat. A run passes only if
// every name in [_expectedChecks] is printed exactly once with PASS.
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wafferly/core/money/money.dart';
import 'package:wafferly/financial_engine/commands/expense/expense_intent.dart';
import 'package:wafferly/financial_engine/commands/shared/transaction_metadata.dart';
import 'package:wafferly/financial_engine/execution/operation_execution_envelope.dart';
import 'package:wafferly/financial_engine/execution_context/execution_context.dart';
import 'package:wafferly/financial_engine/operations/expense_operation.dart';
import 'package:wafferly/financial_engine/results/financial_operation_replay_result.dart';
import 'package:wafferly/financial_engine/results/operation_result.dart';
import 'package:wafferly/infrastructure/database/drift_account_opening_service.dart';
import 'package:wafferly/infrastructure/database/drift_financial_engine_factory.dart';
import 'package:wafferly/infrastructure/database/drift_time_zone_resolver.dart';
import 'package:wafferly/infrastructure/database/wafferly_database.dart';
import 'package:wafferly/infrastructure/database/wafferly_database_holder.dart';

const _runId = String.fromEnvironment('GATE_RUN_ID');
const _commit = String.fromEnvironment('GATE_COMMIT');

const _expectedChecks = <String>{
  // The app's own database.
  'db_opened',
  'user_version',
  'foreign_keys',
  'synchronous',
  'busy_timeout',
  'background_isolate',
  'tables',
  'indexes',
  'triggers',
  'views',
  'currencies',
  'chart_accounts',
  'account_types',
  'operation_namespaces',
  'integrity_check',
  'foreign_key_check',
  // The separate temporary database.
  'fin_db_opened',
  'fin_opening_balance',
  'fin_expense',
  'fin_reopened',
  'fin_opening_balance_replay',
  'fin_expense_replay',
  'fin_no_duplicate_rows',
  'fin_integrity_check',
  'fin_foreign_key_check',
};

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final gate = _Gate();
  var passed = false;
  try {
    passed = await gate.run();
  } catch (error) {
    gate.info('error=${error.runtimeType} $error');
  }
  gate.result(passed: passed);
  runApp(
    MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Gate G5: ${passed ? 'PASS' : 'FAIL'}')),
      ),
    ),
  );
}

final class _Gate {
  final Map<String, bool> _checks = {};

  void _line(String text) =>
      debugPrintSynchronously('[wafferly.gate] $text run=$_runId pid=$pid');

  void info(String text) => _line('INFO ${text.replaceAll('\n', ' ')}');

  void _check(String name, bool passed, [Object? actual]) {
    if (!_expectedChecks.contains(name) || _checks.containsKey(name)) {
      throw StateError('unexpected or repeated check $name');
    }
    _checks[name] = passed;
    if (!passed) info('$name actual=$actual');
    _line('CHECK $name ${passed ? 'PASS' : 'FAIL'}');
  }

  void result({required bool passed}) {
    final count = _checks.values.where((ok) => ok).length;
    debugPrintSynchronously(
      '[wafferly.gate] RESULT ${passed ? 'PASS' : 'FAIL'} run=$_runId '
      'pid=$pid checks=$count/${_expectedChecks.length}',
    );
  }

  Future<bool> run() async {
    final support = await getApplicationSupportDirectory();
    final existedBefore = File(
      '${support.path}/database/wafferly.sqlite',
    ).existsSync();
    debugPrintSynchronously(
      '[wafferly.gate] BEGIN run=$_runId commit=$_commit pid=$pid '
      'existed_before=$existedBefore',
    );
    if (_runId.isEmpty || _commit.isEmpty) {
      throw StateError('GATE_RUN_ID and GATE_COMMIT are required');
    }
    info('os=${Platform.operatingSystem} ${Platform.operatingSystemVersion}');

    await _appDatabase(existedBefore);
    await _temporaryDatabase();
    return _checks.length == _expectedChecks.length &&
        _checks.values.every((ok) => ok);
  }

  /// Opens the app's own database exactly as `main.dart` does. Reads only.
  Future<void> _appDatabase(bool existedBefore) async {
    final holder = WafferlyDatabaseHolder(log: info);
    await holder.open();
    final diagnostic = holder.diagnostic!;
    info('sqlite=${diagnostic.sqliteVersion}');
    _check(
      'db_opened',
      holder.state == WafferlyDatabaseState.opened &&
          diagnostic.fileExistedBefore == existedBefore,
      diagnostic.toLogLine(),
    );
    final database = holder.database!;
    try {
      void equal(String name, Object? actual, Object expected) =>
          _check(name, actual == expected, actual);

      equal('user_version', diagnostic.userVersion, 1);
      equal('foreign_keys', diagnostic.foreignKeys, 1);
      equal('synchronous', diagnostic.synchronous, 2);
      equal('busy_timeout', diagnostic.busyTimeoutMilliseconds, 5000);
      equal('background_isolate', diagnostic.inBackgroundIsolate, true);
      for (final (name, type, expected) in [
        ('tables', 'table', 22),
        ('indexes', 'index', 18),
        ('triggers', 'trigger', 59),
        ('views', 'view', 1),
      ]) {
        equal(
          name,
          await _single(
            database,
            "SELECT COUNT(*) FROM sqlite_master WHERE type = '$type' "
            "AND name NOT LIKE 'sqlite_%' AND sql IS NOT NULL",
          ),
          expected,
        );
      }
      for (final (table, expected) in [
        ('currencies', 6),
        ('chart_accounts', 7),
        ('account_types', 16),
        ('operation_namespaces', 2),
      ]) {
        equal(
          table,
          await _single(database, 'SELECT COUNT(*) FROM $table'),
          expected,
        );
      }
      await _integrity(database, prefix: '');
    } finally {
      await database.close();
    }
  }

  Future<void> _integrity(
    WafferlyDatabase database, {
    required String prefix,
  }) async {
    final integrity = await _single(database, 'PRAGMA integrity_check');
    _check('${prefix}integrity_check', integrity == 'ok', integrity);
    final violations = await database
        .customSelect('PRAGMA foreign_key_check')
        .get();
    _check(
      '${prefix}foreign_key_check',
      violations.isEmpty,
      violations.length,
    );
  }

  /// One Opening Balance and one Expense through the real Drift Engine, then
  /// close, reopen and replay, in a file this run creates and removes.
  Future<void> _temporaryDatabase() async {
    final directory = await (await getTemporaryDirectory()).createTemp(
      'wafferly_gate_g5_',
    );
    WafferlyDatabase? open;
    Future<WafferlyDatabaseHolder> openHolder() async {
      final holder = WafferlyDatabaseHolder(
        resolveDatabaseFilePath: () async => '${directory.path}/gate.sqlite',
        log: info,
      );
      await holder.open();
      open = holder.database;
      return holder;
    }

    try {
      final first = await openHolder();
      _check(
        'fin_db_opened',
        first.state == WafferlyDatabaseState.opened &&
            first.diagnostic!.fileExistedBefore == false,
        first.diagnostic!.toLogLine(),
      );
      await _seed(first.database!);
      final engine = _engine(first);
      final opening = await _openAccount(engine);
      _check(
        'fin_opening_balance',
        opening != null &&
            !opening.replayed &&
            _hasDelta(opening.result, 150025),
        opening,
      );
      final expense = await _expense(engine);
      _check('fin_expense', _hasDelta(expense, -2575), expense);
      final rowsBefore = await _rowCounts(first.database!);
      await open!.close();
      open = null;

      final second = await openHolder();
      _check(
        'fin_reopened',
        second.state == WafferlyDatabaseState.opened &&
            second.diagnostic!.fileExistedBefore == true,
        second.diagnostic!.toLogLine(),
      );
      final replayEngine = _engine(second);
      final openingReplay = await _openAccount(replayEngine);
      _check(
        'fin_opening_balance_replay',
        openingReplay != null &&
            openingReplay.replayed &&
            openingReplay.result != null &&
            openingReplay.result == opening?.result,
        openingReplay,
      );
      final expenseReplay = await _expense(replayEngine);
      _check(
        'fin_expense_replay',
        expenseReplay != null && expenseReplay == expense,
        expenseReplay,
      );
      final rowsAfter = await _rowCounts(second.database!);
      // Accounts, Receipts, Transactions, Journals, Entries, result links.
      _check(
        'fin_no_duplicate_rows',
        rowsBefore == '1,2,2,2,4,2' && rowsAfter == rowsBefore,
        '$rowsBefore -> $rowsAfter',
      );
      await _integrity(second.database!, prefix: 'fin_');
    } finally {
      await open?.close();
      await directory.delete(recursive: true);
    }
  }
}

Future<Object?> _single(WafferlyDatabase database, String sql) async =>
    (await database.customSelect(sql).getSingle()).data.values.first;

Future<String> _rowCounts(WafferlyDatabase database) async => [
  for (final table in [
    'accounts',
    'financial_idempotency_receipts',
    'transactions',
    'journals',
    'ledger_entries',
    'idempotency_transactions',
  ])
    await _single(database, 'SELECT COUNT(*) FROM $table'),
].join(',');

const _created = '2026-12-01T00:00:00.000Z';
final _instant = DateTime.utc(2026, 12, 17, 23, 30);

Future<void> _seed(WafferlyDatabase database) async {
  for (final statement in [
    "INSERT INTO principals(principal_id, created_at_utc) VALUES ('p1', "
        "'$_created')",
    'INSERT INTO books(book_id, owner_principal_id, name, '
        'base_currency_code, time_zone_id, created_at_utc) VALUES '
        "('b1', 'p1', 'Gate', 'EGP', 'Etc/GMT-2', '$_created')",
    'INSERT INTO members(book_id, member_id, display_name) VALUES '
        "('b1', 'owner', 'Owner')",
    'INSERT INTO categories(book_id, category_id, name, created_at_utc) '
        "VALUES ('b1', 'dailyTransport', 'Daily transport', '$_created')",
    'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
        "chart_account_id, currency_code) VALUES ('b1', 'la_expense', "
        "'expense', 'EGP'), ('b1', 'la_obe', 'opening_balance_equity', 'EGP')",
  ]) {
    await database.customStatement(statement);
  }
}

DriftFinancialEngine _engine(WafferlyDatabaseHolder holder) =>
    DriftFinancialEngineFactory.create(
      holder: holder,
      timeZoneResolver: const FixedOffsetTimeZoneResolver(),
      utcClock: () => DateTime.now().toUtc(),
    );

OperationScope _scope() =>
    OperationScope(bookId: 'b1', initiatedByPrincipalId: 'p1');

ExecutionContext _context(String key) => ExecutionContext(
  idempotencyKey: key,
  actorMemberId: 'owner',
  source: 'manual',
  commandType: 'Phase3GateG5',
);

typedef _Opening = ({bool replayed, FinancialOperationReplayResult? result});

Future<_Opening?> _openAccount(DriftFinancialEngine engine) async {
  final result = await engine.openAccount(
    DriftAccountOpeningRequest(
      accountId: 'cash1',
      name: 'Cash',
      typeCode: 'cash',
      groupCode: 'liquidity',
      natureCode: 'asset',
      currencyCode: 'EGP',
      opening: DriftPositiveOpening(
        amount: Money.parse('1500.25'),
        occurredAt: _instant,
        paymentMethod: 'cash',
      ),
    ),
    _context('gate-opening'),
    scope: _scope(),
  );
  return result is DriftAccountOpened
      ? (
          replayed: result.replayed,
          result: result.openingBalance?.replayResult,
        )
      : null;
}

Future<FinancialOperationReplayResult?> _expense(
  DriftFinancialEngine engine,
) async {
  final context = _context('gate-expense');
  final result = await engine.execute(
    ExpenseOperation(
      intent: ExpenseIntent(
        sourceAccountId: 'cash1',
        amount: Money.parse('25.75'),
        categoryId: 'dailyTransport',
        isExceptional: false,
        actorMemberId: 'owner',
      ),
      metadata: TransactionMetadata(
        occurredAt: _instant,
        paymentMethod: 'cash',
        currencyCode: 'EGP',
      ),
      context: context,
    ),
    context,
    scope: _scope(),
  );
  return result is OperationSucceeded ? result.replayResult : null;
}

bool _hasDelta(FinancialOperationReplayResult? result, int amountMinor) =>
    result != null &&
    result.createdTransactions.length == 1 &&
    result.balanceDeltas.length == 1 &&
    result.balanceDeltas.single ==
        AccountBalanceDelta(
          accountId: 'cash1',
          currencyCode: 'EGP',
          amountMinor: amountMinor,
        );
