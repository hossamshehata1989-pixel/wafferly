import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart'
    show
        DriftWrappedException,
        OpeningDetails,
        QueryExecutor,
        QueryExecutorUser;
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:test/test.dart';
import 'package:wafferly_storage/wafferly_storage.dart';

import 'package:wafferly_storage/src/database/database_connection.dart'
    show openStorageConnectionForTesting;
import 'package:wafferly_storage/src/database/pragma_policy.dart'
    show StorageSetupFaultForTesting;
import 'support/temp_database.dart';

const _normalOptions = DatabaseOptions(busyTimeout: Duration(milliseconds: 40));

void main() {
  group('T1 - storage path validation', () {
    test('rejects empty, relative, memory and file URI paths', () async {
      final invalidPaths = <String>[
        '',
        '   ',
        'relative.sqlite',
        ':memory:',
        'file:database.sqlite',
        'FILE:///C:/temp/database.sqlite',
      ];

      for (final path in invalidPaths) {
        await expectLater(
          openStorageConnection(
            absoluteFilePath: path,
            options: _normalOptions,
            inBackgroundIsolate: false,
          ),
          throwsA(isA<InvalidStoragePathException>()),
          reason:
              'Expected path to be rejected: ${path.isEmpty ? '<empty>' : path}',
        );
      }
    });
  });

  group('T2 - busy_timeout validation', () {
    late TempDatabase temp;

    setUp(() async {
      temp = await createTempDatabase();
    });

    tearDown(() => temp.dispose());

    test(
      'rejects negative, fractional-millisecond and int32 overflow values',
      () async {
        final invalidValues = <Duration>[
          const Duration(microseconds: -1),
          const Duration(microseconds: 1500),
          const Duration(milliseconds: 0x80000000),
        ];

        for (final timeout in invalidValues) {
          await expectLater(
            openStorageConnection(
              absoluteFilePath: temp.path,
              options: DatabaseOptions(busyTimeout: timeout),
              inBackgroundIsolate: false,
            ),
            throwsA(isA<InvalidStorageOptionsException>()),
          );
        }
        expect(await File(temp.path).exists(), isFalse);
      },
    );

    test('accepts zero milliseconds', () async {
      final connection = await openStorageConnection(
        absoluteFilePath: temp.path,
        options: const DatabaseOptions(busyTimeout: Duration.zero),
        inBackgroundIsolate: false,
      );
      addTearDown(connection.close);

      expect(connection.openingReport.busyTimeoutMilliseconds, 0);
    });
  });

  group('T3 - required pragmas across open and reopen', () {
    for (final background in <bool>[false, true]) {
      test('verifies pragmas with inBackgroundIsolate=$background', () async {
        final temp = await createTempDatabase();
        addTearDown(temp.dispose);

        final first = await openStorageConnection(
          absoluteFilePath: temp.path,
          options: _normalOptions,
          inBackgroundIsolate: background,
        );
        addTearDown(first.close);
        _expectRequiredPragmas(first.openingReport, 40);

        final liveReport = await first.readRuntimeReport();
        _expectRequiredPragmas(liveReport, 40);
        await first.close();

        final reopened = await openStorageConnection(
          absoluteFilePath: temp.path,
          options: _normalOptions,
          inBackgroundIsolate: background,
        );
        addTearDown(reopened.close);
        _expectRequiredPragmas(reopened.openingReport, 40);
      });
    }
  });

  group('T4 - foreign key enforcement', () {
    test('rejects an orphan insert on a real file-backed connection', () async {
      final temp = await createTempDatabase();
      addTearDown(temp.dispose);

      final connection = await openStorageConnection(
        absoluteFilePath: temp.path,
        options: _normalOptions,
        inBackgroundIsolate: false,
      );
      addTearDown(connection.close);

      final executor = connection.executor;
      await executor.runCustom(
        'CREATE TABLE fk_parent (id INTEGER PRIMARY KEY)',
      );
      await executor.runCustom(
        'CREATE TABLE fk_child (parent_id INTEGER NOT NULL REFERENCES fk_parent(id))',
      );

      Object? failure;
      try {
        await executor.runInsert(
          'INSERT INTO fk_child (parent_id) VALUES (?)',
          const <Object?>[999],
        );
      } on Object catch (error) {
        failure = error;
      }

      final sqliteFailure = _findSqliteException(failure);
      expect(
        sqliteFailure,
        isNotNull,
        reason:
            'Expected a SQLite foreign-key constraint error, received: $failure',
      );
      expect(sqliteFailure!.resultCode, 19);
    });
  });

  group('T5 - lifecycle', () {
    test('persists data across close/reopen; close is idempotent', () async {
      final temp = await createTempDatabase();
      addTearDown(temp.dispose);

      final first = await openStorageConnection(
        absoluteFilePath: temp.path,
        options: _normalOptions,
        inBackgroundIsolate: true,
      );
      addTearDown(first.close);
      await first.executor.runCustom(
        'CREATE TABLE lifecycle_probe (id INTEGER PRIMARY KEY, value TEXT NOT NULL)',
      );
      await first.executor.runInsert(
        'INSERT INTO lifecycle_probe (id, value) VALUES (?, ?)',
        const <Object?>[1, 'persisted'],
      );

      await first.close();
      expect(first.isClosed, isTrue);
      await first.close();
      expect(() => first.executor, throwsA(isA<StorageClosedException>()));
      await expectLater(
        first.readRuntimeReport(),
        throwsA(isA<StorageClosedException>()),
      );

      final reopened = await openStorageConnection(
        absoluteFilePath: temp.path,
        options: _normalOptions,
        inBackgroundIsolate: true,
      );
      addTearDown(reopened.close);
      final rows = await reopened.executor.runSelect(
        'SELECT value FROM lifecycle_probe WHERE id = 1',
        const <Object?>[],
      );
      expect(rows.single['value'], 'persisted');
    });
  });

  group('T6 - fail-closed setup and resource cleanup', () {
    for (final background in <bool>[false, true]) {
      for (final fault in <StorageSetupFaultForTesting>[
        StorageSetupFaultForTesting.disableForeignKeys,
        StorageSetupFaultForTesting.reduceSynchronous,
      ]) {
        test(
          'closes failed ${fault.name} setup; background=$background',
          () async {
            final temp = await createTempDatabase();
            addTearDown(temp.dispose);

            await expectLater(
              openStorageConnectionForTesting(
                absoluteFilePath: temp.path,
                options: _normalOptions,
                inBackgroundIsolate: background,
                setupFault: fault,
              ),
              throwsA(isA<StorageConfigurationException>()),
            );

            final databaseFile = File(temp.path);
            expect(await databaseFile.exists(), isTrue);
            await databaseFile.delete();
            expect(await databaseFile.exists(), isFalse);

            final recovered = await openStorageConnection(
              absoluteFilePath: temp.path,
              options: _normalOptions,
              inBackgroundIsolate: background,
            );
            addTearDown(recovered.close);
            _expectRequiredPragmas(recovered.openingReport, 40);
          },
        );
      }
    }
  });

  group('T7 - independent connections', () {
    test(
      'two independent connections report their own connection pragmas',
      () async {
        final temp = await createTempDatabase();
        addTearDown(temp.dispose);

        final first = await openStorageConnection(
          absoluteFilePath: temp.path,
          options: _normalOptions,
          inBackgroundIsolate: false,
        );
        addTearDown(first.close);
        final second = await openStorageConnection(
          absoluteFilePath: temp.path,
          options: const DatabaseOptions(
            busyTimeout: Duration(milliseconds: 75),
          ),
          inBackgroundIsolate: false,
        );
        addTearDown(second.close);

        _expectRequiredPragmas(first.openingReport, 40);
        _expectRequiredPragmas(second.openingReport, 75);
        expect(
          first.openingReport.sqliteVersion,
          second.openingReport.sqliteVersion,
        );
        expect(
          first.openingReport.sqliteSourceId,
          second.openingReport.sqliteSourceId,
        );
      },
    );
  });

  group('T8 - journal mode is observed, never changed', () {
    test('reading the default journal mode leaves it unchanged', () async {
      final temp = await createTempDatabase();
      addTearDown(temp.dispose);

      final seed = sqlite.sqlite3.open(temp.path);
      final initialMode = seed
          .select('PRAGMA journal_mode')
          .single
          .values
          .first;
      seed.dispose();

      final connection = await openStorageConnection(
        absoluteFilePath: temp.path,
        options: _normalOptions,
        inBackgroundIsolate: true,
      );
      addTearDown(connection.close);
      expect(connection.openingReport.journalMode, initialMode);
      await connection.close();

      final verify = sqlite.sqlite3.open(temp.path);
      final finalMode = verify
          .select('PRAGMA journal_mode')
          .single
          .values
          .first;
      verify.dispose();
      expect(finalMode, initialMode);
    });

    test(
      'a pre-existing WAL database remains WAL after open and close',
      () async {
        final temp = await createTempDatabase();
        addTearDown(temp.dispose);
        final walPath =
            '${temp.directory.path}${Platform.pathSeparator}wal_database.sqlite';

        final seed = sqlite.sqlite3.open(walPath);
        final seededMode = seed
            .select('PRAGMA journal_mode = WAL')
            .single
            .values
            .first;
        seed.dispose();
        expect('$seededMode'.toLowerCase(), 'wal');

        final connection = await openStorageConnection(
          absoluteFilePath: walPath,
          options: _normalOptions,
          inBackgroundIsolate: false,
        );
        addTearDown(connection.close);
        expect(connection.openingReport.journalMode, 'wal');
        await connection.close();

        final verify = sqlite.sqlite3.open(walPath);
        final persistedMode = verify
            .select('PRAGMA journal_mode')
            .single
            .values
            .first;
        verify.dispose();
        expect('$persistedMode'.toLowerCase(), 'wal');
      },
    );
  });

  group('T9 - runtime report', () {
    for (final background in <bool>[false, true]) {
      test(
        'records SQLite identity and thread-safety; background=$background',
        () async {
          final temp = await createTempDatabase();
          addTearDown(temp.dispose);

          final connection = await openStorageConnection(
            absoluteFilePath: temp.path,
            options: _normalOptions,
            inBackgroundIsolate: background,
          );
          addTearDown(connection.close);

          final report = connection.openingReport;
          expect(
            RegExp(r'^\d+\.\d+\.\d+$').hasMatch(report.sqliteVersion),
            isTrue,
          );
          expect(report.sqliteSourceId, isNotEmpty);
          expect(
            report.threadsafe == null ||
                <int>{0, 1, 2}.contains(report.threadsafe),
            isTrue,
          );

          final json = jsonEncode(report.toJson());
          expect(json, contains('sqliteVersion'));
          expect(json, isNot(contains(temp.path)));
          expect(report.inBackgroundIsolate, background);

          // Optional evidence output for the first Windows D-10 runtime capture.
          // The database path is never included in the emitted report JSON.
          final reportDirectory =
              Platform.environment['WAFFERLY_STORAGE_REPORT_DIR'];
          if (reportDirectory != null && reportDirectory.isNotEmpty) {
            final mode = background ? 'background' : 'in_process';
            final reportFile = File(
              '$reportDirectory${Platform.pathSeparator}wafferly_storage_runtime_$mode.json',
            );
            await reportFile.writeAsString(
              const JsonEncoder.withIndent('  ').convert(report.toJson()),
              flush: true,
            );
          }
        },
      );
    }
  });

  group('T10 - SQLite runtime capability probes', () {
    test('supports UPSERT DO NOTHING and partial unique indexes', () async {
      final temp = await createTempDatabase();
      addTearDown(temp.dispose);

      final connection = await openStorageConnection(
        absoluteFilePath: temp.path,
        options: _normalOptions,
        inBackgroundIsolate: false,
      );
      addTearDown(connection.close);
      final executor = connection.executor;

      await executor.runCustom(
        'CREATE TABLE capability_upsert (id INTEGER PRIMARY KEY, value INTEGER NOT NULL)',
      );
      await executor.runInsert(
        'INSERT INTO capability_upsert (id, value) VALUES (?, ?)',
        const <Object?>[1, 10],
      );
      await executor.runCustom(
        'INSERT INTO capability_upsert (id, value) VALUES (1, 99) ON CONFLICT(id) DO NOTHING',
      );
      final upsertRows = await executor.runSelect(
        'SELECT value FROM capability_upsert WHERE id = 1',
        const <Object?>[],
      );
      expect(upsertRows.single['value'], 10);

      await executor.runCustom(
        'CREATE TABLE capability_partial (id INTEGER PRIMARY KEY, nullable_key TEXT)',
      );
      await executor.runCustom(
        'CREATE UNIQUE INDEX capability_partial_unique ON capability_partial(nullable_key) WHERE nullable_key IS NOT NULL',
      );
      await executor.runCustom(
        'INSERT INTO capability_partial (id, nullable_key) VALUES (1, NULL), (2, NULL), (3, \'same\')',
      );
      Object? duplicateFailure;
      try {
        await executor.runInsert(
          'INSERT INTO capability_partial (id, nullable_key) VALUES (?, ?)',
          const <Object?>[4, 'same'],
        );
      } on Object catch (error) {
        duplicateFailure = error;
      }
      final sqliteFailure = _findSqliteException(duplicateFailure);
      expect(
        sqliteFailure,
        isNotNull,
        reason:
            'Expected a SQLite partial-unique-index constraint error, received: $duplicateFailure',
      );
      expect(sqliteFailure!.resultCode, 19);
    });
  });

  group('T11 - schema version and sqlite_master remain untouched', () {
    test(
      'a new file remains at user_version 0 with no schema objects',
      () async {
        final temp = await createTempDatabase();
        addTearDown(temp.dispose);

        final connection = await openStorageConnection(
          absoluteFilePath: temp.path,
          options: _normalOptions,
          inBackgroundIsolate: false,
        );
        addTearDown(connection.close);

        final version = await connection.executor.runSelect(
          'PRAGMA user_version',
          const <Object?>[],
        );
        final objects = await _schemaObjects(connection.executor);
        expect(version.single.values.first, 0);
        expect(objects, isEmpty);
      },
    );

    test(
      'a seeded user_version 5 and schema object remain unchanged',
      () async {
        final temp = await createTempDatabase();
        addTearDown(temp.dispose);

        final seed = sqlite.sqlite3.open(temp.path);
        seed.execute('PRAGMA user_version = 5');
        seed.execute('CREATE TABLE sentinel_table (id INTEGER PRIMARY KEY)');
        seed.dispose();

        final connection = await openStorageConnection(
          absoluteFilePath: temp.path,
          options: _normalOptions,
          inBackgroundIsolate: true,
        );
        addTearDown(connection.close);

        final version = await connection.executor.runSelect(
          'PRAGMA user_version',
          const <Object?>[],
        );
        final objects = await _schemaObjects(connection.executor);
        expect(version.single.values.first, 5);
        expect(objects.map((row) => row['name']).toList(), ['sentinel_table']);
      },
    );
  });

  group('T12 - Drift transaction begin mode', () {
    test(
      'second BEGIN IMMEDIATE fails SQLITE_BUSY until first transaction ends',
      () async {
        final temp = await createTempDatabase();
        addTearDown(temp.dispose);

        final options = const DatabaseOptions(busyTimeout: Duration.zero);
        final connectionA = await openStorageConnection(
          absoluteFilePath: temp.path,
          options: options,
          inBackgroundIsolate: false,
        );
        addTearDown(connectionA.close);
        final connectionB = await openStorageConnection(
          absoluteFilePath: temp.path,
          options: options,
          inBackgroundIsolate: false,
        );
        addTearDown(connectionB.close);

        expect(connectionA.openingReport.journalMode, isNot('wal'));
        expect(connectionB.openingReport.journalMode, isNot('wal'));

        await connectionA.executor.runCustom(
          'CREATE TABLE transaction_lock_probe (id INTEGER PRIMARY KEY)',
        );

        final transactionA = connectionA.executor.beginTransaction();
        await transactionA.ensureOpen(_TestQueryExecutorUser());
        await transactionA.runSelect(
          'SELECT 1 AS lock_probe',
          const <Object?>[],
        );

        final transactionB = connectionB.executor.beginTransaction();
        Object? secondBeginFailure;
        try {
          await transactionB.ensureOpen(_TestQueryExecutorUser());
        } on Object catch (error) {
          secondBeginFailure = error;
        }

        try {
          final sqliteFailure = _findSqliteException(secondBeginFailure);
          expect(
            sqliteFailure,
            isNotNull,
            reason:
                'Expected SQLite SQLITE_BUSY, received: $secondBeginFailure',
          );
          expect(sqliteFailure!.resultCode, 5);
        } finally {
          await transactionA.rollback();
        }

        // A failed BEGIN IMMEDIATE has not established a transaction on B. If
        // Drift left a wrapper-side failure state, it is discarded with B's
        // connection during teardown; a fresh transaction demonstrates that the
        // SQLite writer lock was released after A rolled back.
        final transactionBAfter = connectionB.executor.beginTransaction();
        await transactionBAfter.ensureOpen(_TestQueryExecutorUser());
        await transactionBAfter.runSelect(
          'SELECT 1 AS lock_probe',
          const <Object?>[],
        );
        await transactionBAfter.runInsert(
          'INSERT INTO transaction_lock_probe (id) VALUES (?)',
          const <Object?>[1],
        );
        await transactionBAfter.send();

        final countRows = await connectionB.executor.runSelect(
          'SELECT COUNT(*) AS row_count FROM transaction_lock_probe',
          const <Object?>[],
        );
        expect(countRows.single['row_count'], 1);
      },
    );
  }, skip: 'drift 2.31.0 uses deferred BEGIN; BEGIN IMMEDIATE arrives in drift 2.34.0. Known OD-08 difference. Re-enable in the Toolchain Upgrade phase.');
}

final class _TestQueryExecutorUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 0;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

void _expectRequiredPragmas(
  StorageRuntimeReport report,
  int expectedBusyTimeout,
) {
  expect(report.foreignKeys, 1);
  expect(report.synchronous, 2);
  expect(report.busyTimeoutMilliseconds, expectedBusyTimeout);
}

Future<List<Map<String, Object?>>> _schemaObjects(QueryExecutor executor) {
  return executor.runSelect(
    "SELECT type, name FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name",
    const <Object?>[],
  );
}

sqlite.SqliteException? _findSqliteException(Object? error) {
  var current = error;
  for (var depth = 0; depth < 4; depth++) {
    if (current is sqlite.SqliteException) return current;
    if (current is DriftWrappedException) {
      final cause = current.cause;
      if (cause == null) return null;
      current = cause;
      continue;
    }
    return null;
  }
  return null;
}
