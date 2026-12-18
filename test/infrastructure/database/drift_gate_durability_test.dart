// Phase 3 gate evidence, chunk G1a: A6 (reopen and re-query), B3 (conflict per
// field), B4 (replay after reopen and after a process kill) and B12 (settings
// and BEGIN mode of the app connection). Test-only; plan:
// docs/implementation/PHASE3_GATE_CLOSING_PLAN_2026-12-18.md §2.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:wafferly/financial_engine/operations/operation_namespace.dart';
import 'package:wafferly/financial_engine/results/operation_result.dart';
import 'package:wafferly/infrastructure/database/drift_account_opening_service.dart';

import 'support/drift_engine_fixture.dart';

const _failPosting =
    'CREATE TEMP TRIGGER gate_inject BEFORE UPDATE OF posting_state ON '
    "transactions BEGIN SELECT RAISE(ABORT, 'injected failure'); END";

void main() {
  late DriftEngineFixture fx;

  setUp(() async => fx = await DriftEngineFixture.open());
  tearDown(() => fx.dispose());

  group('A6 close, reopen and re-query', () {
    test('after a successful Expense and Opening Balance every row is still '
        'there', () async {
      final engine = fx.engine();
      expect(
        await runGateExpense(engine, gateExpense('exp-1')),
        isA<OperationSucceeded>(),
      );
      expect(
        await openGateAccount(engine, 'cash1'),
        openedAccount(replayed: false),
      );
      final committed = await fx.snapshot();

      await fx.reopen();

      expect(await fx.snapshot(), committed);
      expect(committed['financial_idempotency_receipts'], hasLength(2));
      expect(committed['transactions'], hasLength(2));
      expect(committed['idempotency_transactions'], hasLength(2));
      expect(committed['ledger_entries'], hasLength(4));
      expect(committed['opening_balance_details'], hasLength(1));
      await fx.expectIntegrity();
    });

    test('after a failed Expense and Opening Balance nothing is there, and '
        'both keys then run', () async {
      final before = await fx.snapshot();
      await fx.sql(_failPosting);
      final engine = fx.engine();
      expect(
        await runGateExpense(engine, gateExpense('exp-1')),
        failedWith('injected failure'),
      );
      expect(
        await openGateAccount(engine, 'cash1'),
        openingFailedWith('injected failure'),
      );

      await fx.reopen();

      expect(await fx.snapshot(), before);
      await fx.expectIntegrity();
      final reopened = fx.engine();
      expect(
        await runGateExpense(reopened, gateExpense('exp-1')),
        isA<OperationSucceeded>(),
      );
      expect(
        await openGateAccount(reopened, 'cash1'),
        openedAccount(replayed: false),
      );
    });
  });

  group('B3 same key, one changed field: conflict and zero new rows', () {
    final later = gateInstant.add(const Duration(seconds: 1));
    final changed = {
      'source Account': gateExpense('exp-1', account: 'wallet2'),
      'category': gateExpense('exp-1', category: 'bills'),
      'currency': gateExpense('exp-1', currency: 'USD'),
      'time': gateExpense('exp-1', occurredAt: later),
    };

    for (final MapEntry(key: field, value: operation) in changed.entries) {
      test('Expense: $field', () async {
        final engine = fx.engine();
        final first = await runGateExpense(engine, gateExpense('exp-1'));
        final committed = await fx.snapshot();

        // On the same Engine and on a new one.
        for (final target in [engine, fx.engine()]) {
          expect(
            await runGateExpense(target, operation),
            failedWith('IdempotencyConflictException'),
          );
        }
        expect(await fx.snapshot(), committed);
        // The original request still replays.
        expect(
          createdIds(await runGateExpense(engine, gateExpense('exp-1'))),
          createdIds(first),
        );
      });
    }

    test('control: the changed source Account, category and time are valid '
        'requests under their own keys', () async {
      final engine = fx.engine();
      for (final operation in [
        gateExpense('exp-a', account: 'wallet2'),
        gateExpense('exp-b', category: 'bills'),
        gateExpense('exp-c', occurredAt: later),
      ]) {
        expect(
          await runGateExpense(engine, operation),
          isA<OperationSucceeded>(),
        );
      }
    });

    test('positive Opening Balance: time', () async {
      final engine = fx.engine();
      await openGateAccount(engine, 'cash1');
      final committed = await fx.snapshot();

      expect(
        await openGateAccount(
          engine,
          'cash1',
          opening: gatePositive(occurredAt: later),
        ),
        isA<DriftAccountOpeningConflict>(),
      );
      expect(await fx.snapshot(), committed);
    });
  });

  group('B4 replay after close and reopen', () {
    test('Expense: the original result, and zero new rows', () async {
      final first = await runGateExpense(fx.engine(), gateExpense('exp-1'));
      final committed = await fx.snapshot();

      await fx.reopen();

      expect(
        createdIds(await runGateExpense(fx.engine(), gateExpense('exp-1'))),
        createdIds(first),
      );
      expect(await fx.snapshot(), committed);
    });

    final openings = <String, DriftOpeningState>{
      'positive': gatePositive(),
      'zero_confirmed': DriftZeroConfirmedOpening(occurredAt: gateInstant),
      'not_entered': DriftNotEnteredOpening(occurredAt: gateInstant),
    };
    for (final MapEntry(key: state, value: opening) in openings.entries) {
      test('openAccount $state: the original result, and zero new rows',
          () async {
        final first =
            await openGateAccount(fx.engine(), 'cash1', opening: opening)
                as DriftAccountOpened;
        expect(first.replayed, isFalse);
        final committed = await fx.snapshot();

        await fx.reopen();

        final replay = await openGateAccount(
          fx.engine(),
          'cash1',
          opening: opening,
        );
        expect(replay, openedAccount(replayed: true));
        final replayed = (replay as DriftAccountOpened).openingBalance;
        if (state == 'positive') {
          expect(createdIds(replayed), createdIds(first.openingBalance));
        } else {
          expect(first.openingBalance, isNull);
          expect(replayed, isNull);
        }
        expect(await fx.snapshot(), committed);
      });
    }

    test('a different request under a used key is still a conflict after '
        'reopen', () async {
      await runGateExpense(fx.engine(), gateExpense('exp-1'));
      await openGateAccount(fx.engine(), 'cash1');
      final committed = await fx.snapshot();

      await fx.reopen();

      final engine = fx.engine();
      expect(
        await runGateExpense(engine, gateExpense('exp-1', amount: '99')),
        failedWith('IdempotencyConflictException'),
      );
      expect(
        await openGateAccount(
          engine,
          'cash1',
          opening: gatePositive(amount: '99'),
        ),
        openingConflict('opening_balance_request_differs'),
      );
      expect(await fx.snapshot(), committed);
    });
  });

  // Proves SQLite process-crash recovery and replay through the real Engine.
  // It does not kill the process while the Wafferly coordinator is executing;
  // A3 covers failures inside the coordinator.
  group('B4 process kill', () {
    test('(a) killed before COMMIT: no partial rows and no Receipt, and the '
        'same key then runs as new', () async {
      final before = await fx.snapshot();
      final rowsFile = await _realExpenseRows(fx, 'exp-kill');
      await fx.close();
      final bytesBefore = File(fx.path).readAsBytesSync();
      final journal = File('${fx.path}-journal');

      final child = await _CrashChild.start(fx.path, rowsFile, 'hold');
      expect(child.line, startsWith('READY '));
      // Otherwise there would be nothing on disk to recover from.
      expect(journal.existsSync() && journal.lengthSync() > 0, isTrue);
      expect(
        listEquals(File(fx.path).readAsBytesSync(), bytesBefore),
        isFalse,
        reason: 'the open transaction must have reached the database file',
      );
      await child.killAndConfirm();
      expect(journal.existsSync(), isTrue, reason: 'left by the killed process');

      await fx.openAgain();
      expect(await fx.snapshot(), before);
      expect(
        await fx.storedRecord(OperationNamespace.expense, 'exp-kill'),
        isNull,
      );
      await fx.expectIntegrity();
      expect(
        await runGateExpense(fx.engine(), gateExpense('exp-kill')),
        isA<OperationSucceeded>(),
      );
      await fx.expectIntegrity();
    });

    test('(b) killed after COMMIT, before any response: the retry is a Replay '
        'with no duplicate effect', () async {
      final rowsFile = await _realExpenseRows(fx, 'exp-kill');
      final written =
          jsonDecode(File(rowsFile).readAsStringSync()) as Map<String, Object?>;
      final transaction =
          (written['transactions']! as List<Object?>).single!
              as Map<String, Object?>;
      await fx.close();

      final child = await _CrashChild.start(fx.path, rowsFile, 'commit');
      expect(child.line, startsWith('COMMITTED '));
      await child.killAndConfirm();

      await fx.openAgain();
      final committed = await fx.snapshot();
      for (final MapEntry(key: table, value: rows) in written.entries) {
        expect(committed[table], rows, reason: table);
      }
      expect(
        createdIds(await runGateExpense(fx.engine(), gateExpense('exp-kill'))),
        [transaction['transaction_id']],
      );
      expect(await fx.snapshot(), committed);
      await fx.expectIntegrity();
    });
  });

  group('B12 the app connection', () {
    test('synchronous FULL, busy_timeout 5000, foreign_keys ON, journal_mode '
        'delete, and the recorded SQLite version', () async {
      expect(await fx.pragma('synchronous'), 2);
      expect(await fx.pragma('busy_timeout'), 5000);
      expect(await fx.pragma('foreign_keys'), 1);
      expect(await fx.pragma('journal_mode'), 'delete');
      final version =
          (await fx.rows('SELECT sqlite_version() AS v')).single['v'];
      expect(version, matches(RegExp(r'^3\.\d+\.\d+')));
      expect(fx.holder.diagnostic!.sqliteVersion, version);
      // Recorded in the test output as evidence.
      stdout.writeln('B12 host sqlite_version=$version');
    });

    // Documents Drift 2.31.0. Drift >= 2.34 is expected to change this; the
    // test must then be updated on purpose.
    test('BEGIN is deferred: after a read only, a lock observer can take the '
        'RESERVED lock; after a write it cannot', () async {
      // A test-only lock observer. It never writes a row and never commits.
      final observer = raw.sqlite3.open(fx.path);
      addTearDown(observer.dispose);
      observer.execute('PRAGMA busy_timeout = 0');
      final before = await fx.snapshot();

      await fx.db.transaction(() async {
        await fx.rows('SELECT COUNT(*) FROM transactions');
        observer.execute('BEGIN IMMEDIATE');
        observer.execute('ROLLBACK');

        // Control: the same observer does detect a held write lock.
        await fx.sql("UPDATE members SET display_name = 'Owner 2'");
        expect(
          () => observer.execute('BEGIN IMMEDIATE'),
          throwsA(
            isA<raw.SqliteException>().having(
              (error) => error.resultCode,
              'resultCode',
              5, // SQLITE_BUSY
            ),
          ),
        );
      });

      expect(await fx.snapshot(), before);
      await fx.expectIntegrity();
    });
  });
}

/// Runs [key] through the real Engine on a twin database and writes the exact
/// rows it stored to a JSON file in [fx]'s temp directory.
Future<String> _realExpenseRows(DriftEngineFixture fx, String key) async {
  final twin = await DriftEngineFixture.open();
  try {
    expect(
      await runGateExpense(twin.engine(), gateExpense(key)),
      isA<OperationSucceeded>(),
    );
    final snapshot = await twin.snapshot();
    final file = File('${fx.directory.path}${Platform.pathSeparator}rows.json');
    await file.writeAsString(
      jsonEncode({
        for (final table in [
          'financial_idempotency_receipts',
          'transactions',
          'journals',
          'ledger_entries',
          'idempotency_transactions',
        ])
          table: snapshot[table],
      }),
    );
    return file.path;
  } finally {
    await twin.dispose();
  }
}

/// The helper process `support/crash_child.dart`.
///
/// On Windows `dart.exe` starts a second process that holds the database file,
/// so the helper reports its own process id and that process is killed.
final class _CrashChild {
  _CrashChild._(this._launcher, this.line, this._childPid);

  static const _limit = Duration(seconds: 60);

  final Process _launcher;
  final String line;
  final int _childPid;
  bool _confirmedGone = false;

  static Future<_CrashChild> start(
    String databasePath,
    String rowsPath,
    String mode,
  ) async {
    final packageConfig = File('.dart_tool/package_config.json').absolute;
    final launcher = await Process.start(_dartExecutable(packageConfig), [
      '--packages=${packageConfig.path}',
      'test/infrastructure/database/support/crash_child.dart',
      databasePath,
      rowsPath,
      mode,
    ]);
    final errors = StringBuffer();
    launcher.stderr.transform(utf8.decoder).listen(errors.write);
    final String line;
    try {
      line = await launcher.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .first
          .timeout(_limit);
    } catch (error) {
      launcher.kill(ProcessSignal.sigkill);
      fail('The crash helper did not report ($error): $errors');
    }
    final child = _CrashChild._(
      launcher,
      line,
      int.parse(RegExp(r' pid=(\d+)$').firstMatch(line)!.group(1)!),
    );
    addTearDown(child._cleanUp);
    expect(await child._isRunning(), isTrue, reason: 'helper is running');
    return child;
  }

  /// Kills the helper and returns only once it is really gone. There is no
  /// fallback: a helper that cannot be killed fails the test.
  Future<void> killAndConfirm() async {
    expect(
      Process.killPid(_childPid, ProcessSignal.sigkill),
      isTrue,
      reason: 'the kill request was accepted',
    );
    final exitCode = await _launcher.exitCode.timeout(_limit);
    expect(exitCode, isNot(anyOf(0, 3)), reason: 'killed, not finished');
    final waiting = Stopwatch()..start();
    while (await _isRunning()) {
      if (waiting.elapsed > _limit) fail('The crash helper is still running.');
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    _confirmedGone = true;
  }

  Future<void> _cleanUp() async {
    if (_confirmedGone) return;
    if (await _isRunning()) Process.killPid(_childPid, ProcessSignal.sigkill);
    _launcher.kill(ProcessSignal.sigkill);
  }

  Future<bool> _isRunning() async {
    if (!Platform.isWindows) {
      return (await Process.run('kill', ['-0', '$_childPid'])).exitCode == 0;
    }
    final result = await Process.run('tasklist', [
      '/FI',
      'PID eq $_childPid',
      '/FO',
      'CSV',
      '/NH',
    ]);
    expect(result.exitCode, 0, reason: 'tasklist');
    return '${result.stdout}'.contains('"$_childPid"');
  }

  /// The Dart SDK of the Flutter checkout this project resolves to.
  static String _dartExecutable(File packageConfig) {
    final config =
        jsonDecode(packageConfig.readAsStringSync()) as Map<String, Object?>;
    final flutter = (config['packages']! as List<Object?>)
        .cast<Map<String, Object?>>()
        .firstWhere((package) => package['name'] == 'flutter');
    final root = Uri.parse('${flutter['rootUri']}/').resolve('../../');
    final name = Platform.isWindows ? 'dart.exe' : 'dart';
    return root.resolve('bin/cache/dart-sdk/bin/$name').toFilePath();
  }
}
