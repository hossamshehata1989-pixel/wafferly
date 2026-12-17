import 'dart:io';

import 'package:drift/drift.dart'
    show
        DatabaseSchemaEntity,
        GeneratedDatabase,
        MigrationStrategy,
        OpeningDetails,
        QueryExecutor,
        Table,
        TableInfo;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:test/test.dart';
import 'package:wafferly_storage/wafferly_storage.dart';

import 'support/temp_database.dart';

const _normalOptions = DatabaseOptions(busyTimeout: Duration(milliseconds: 40));

void main() {
  group('E1 - createStorageExecutor path and option validation', () {
    late TempDatabase temp;

    setUp(() async {
      temp = await createTempDatabase();
    });

    tearDown(() => temp.dispose());

    test('rejects empty, relative, memory and file URI paths', () {
      final invalidPaths = <String>[
        '',
        '   ',
        'relative.sqlite',
        ':memory:',
        'file:database.sqlite',
        'FILE:///C:/temp/database.sqlite',
      ];

      for (final path in invalidPaths) {
        expect(
          () => createStorageExecutor(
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

    test('rejects invalid busyTimeout values without creating a file', () {
      final invalidValues = <Duration>[
        const Duration(microseconds: -1),
        const Duration(microseconds: 1500),
        const Duration(milliseconds: 0x80000000),
      ];

      for (final timeout in invalidValues) {
        expect(
          () => createStorageExecutor(
            absoluteFilePath: temp.path,
            options: DatabaseOptions(busyTimeout: timeout),
            inBackgroundIsolate: false,
          ),
          throwsA(isA<InvalidStorageOptionsException>()),
        );
      }
      expect(File(temp.path).existsSync(), isFalse);
    });

    test('missing parent directory: synchronous, same type and message as '
        'openStorageConnection, no directory created', () async {
      final missingParent = Directory(
        '${temp.directory.path}${Platform.pathSeparator}missing',
      );
      final path =
          '${missingParent.path}${Platform.pathSeparator}database.sqlite';

      InvalidStoragePathException? syncError;
      try {
        createStorageExecutor(
          absoluteFilePath: path,
          options: _normalOptions,
          inBackgroundIsolate: false,
        );
      } on InvalidStoragePathException catch (error) {
        syncError = error;
      }
      expect(syncError, isNotNull, reason: 'Must throw synchronously.');

      InvalidStoragePathException? asyncError;
      try {
        await openStorageConnection(
          absoluteFilePath: path,
          options: _normalOptions,
          inBackgroundIsolate: false,
        );
      } on InvalidStoragePathException catch (error) {
        asyncError = error;
      }
      expect(asyncError, isNotNull);

      expect(syncError!.runtimeType, asyncError!.runtimeType);
      expect(syncError.message, asyncError.message);
      expect(missingParent.existsSync(), isFalse);
    });

    test('verifyStoragePragmas rejects an invalid busyTimeout', () async {
      final database = _TestDatabase(
        createStorageExecutor(
          absoluteFilePath: temp.path,
          options: _normalOptions,
          inBackgroundIsolate: false,
        ),
        storageOptions: _normalOptions,
        inBackgroundIsolate: false,
      );
      try {
        await database.open();
        await expectLater(
          verifyStoragePragmas(
            database,
            options: const DatabaseOptions(
              busyTimeout: Duration(microseconds: -1),
            ),
            inBackgroundIsolate: false,
          ),
          throwsA(isA<InvalidStorageOptionsException>()),
        );
      } finally {
        await database.close();
      }
    });
  });

  for (final background in <bool>[false, true]) {
    group('inBackgroundIsolate=$background', () {
      late TempDatabase temp;

      setUp(() async {
        temp = await createTempDatabase();
      });

      tearDown(() => temp.dispose());

      _TestDatabase openTestDatabase({
        DatabaseOptions options = _normalOptions,
        _OnCreate? onCreate,
      }) {
        return _TestDatabase(
          createStorageExecutor(
            absoluteFilePath: temp.path,
            options: options,
            inBackgroundIsolate: background,
          ),
          storageOptions: options,
          inBackgroundIsolate: background,
          onCreateOverride: onCreate,
        );
      }

      test(
        'E2 - fresh create sets user_version and verified pragmas',
        () async {
          final database = openTestDatabase();
          try {
            await database.open();

            expect(database.onCreateCalls, 1);
            expect(database.lastDetails!.wasCreated, isTrue);
            final report = database.lastReport!;
            expect(report.foreignKeys, 1);
            expect(report.synchronous, 2);
            expect(report.busyTimeoutMilliseconds, 40);
            expect(report.inBackgroundIsolate, background);
            expect(report.sqliteVersion, isNotEmpty);
            expect(await database.readInt('PRAGMA user_version'), 3);
            expect(
              await database.readInt(
                "SELECT COUNT(*) FROM sqlite_master WHERE name = 'e_items'",
              ),
              1,
            );
          } finally {
            await database.close();
          }
        },
      );

      test(
        'E3 - reopen keeps data, skips onCreate, re-verifies pragmas',
        () async {
          final first = openTestDatabase();
          try {
            await first.open();
            await first.customStatement(
              "INSERT INTO e_items(id, label) VALUES (1, 'kept')",
            );
          } finally {
            await first.close();
          }

          final second = openTestDatabase();
          try {
            await second.open();
            expect(second.onCreateCalls, 0);
            expect(second.lastDetails!.wasCreated, isFalse);
            expect(second.lastReport!.foreignKeys, 1);
            expect(second.lastReport!.synchronous, 2);
            expect(second.lastReport!.busyTimeoutMilliseconds, 40);
            expect(await second.readInt('SELECT COUNT(*) FROM e_items'), 1);
            expect(await second.readInt('PRAGMA user_version'), 3);

            // Also usable after opening, outside Drift callbacks.
            final report = await verifyStoragePragmas(
              second,
              options: _normalOptions,
              inBackgroundIsolate: background,
            );
            expect(report.foreignKeys, 1);
          } finally {
            await second.close();
          }
        },
      );

      test('E4a - fail-closed when foreign_keys is off', () async {
        final database = _TestDatabase(
          _plainExecutor(temp.path, background, setupPragmas: const []),
          storageOptions: _normalOptions,
          inBackgroundIsolate: background,
        );
        try {
          await expectLater(
            database.open(),
            _throwsConfigurationError(background, 'foreign_keys'),
          );
          expect(database.onCreateCalls, 0);
        } finally {
          await database.close();
        }
      });

      test('E4b - fail-closed when synchronous is not FULL', () async {
        final database = _TestDatabase(
          _plainExecutor(
            temp.path,
            background,
            setupPragmas: const [
              'PRAGMA foreign_keys = ON',
              'PRAGMA synchronous = NORMAL',
              'PRAGMA busy_timeout = 40',
            ],
          ),
          storageOptions: _normalOptions,
          inBackgroundIsolate: background,
        );
        try {
          await expectLater(
            database.open(),
            _throwsConfigurationError(background, 'synchronous'),
          );
        } finally {
          await database.close();
        }
      });

      test('E4c - fail-closed when busy_timeout differs', () async {
        final database = _TestDatabase(
          createStorageExecutor(
            absoluteFilePath: temp.path,
            options: const DatabaseOptions(
              busyTimeout: Duration(milliseconds: 50),
            ),
            inBackgroundIsolate: background,
          ),
          storageOptions: _normalOptions,
          inBackgroundIsolate: background,
        );
        try {
          await expectLater(
            database.open(),
            _throwsConfigurationError(background, 'busy_timeout'),
          );
        } finally {
          await database.close();
        }
      });

      test(
        'E5 - failed creation inside a transaction leaves user_version 0 '
        'and no objects; the file is released and a later open succeeds',
        () async {
          final failing = openTestDatabase(
            onCreate: (database) async {
              await database.transaction(() async {
                await database.customStatement(
                  'CREATE TABLE e_partial(id INTEGER PRIMARY KEY)',
                );
                await database.customStatement('PRAGMA user_version = 9');
                throw StateError('injected creation failure');
              });
            },
          );
          try {
            await expectLater(
              failing.open(),
              _throwsInjectedFailure(background),
            );
          } finally {
            await failing.close();
          }

          final raw = sqlite.sqlite3.open(temp.path);
          try {
            expect(raw.select('PRAGMA user_version').first.values.first, 0);
            expect(
              raw.select('SELECT COUNT(*) AS c FROM sqlite_master').first['c'],
              0,
            );
          } finally {
            raw.dispose();
          }

          final recovered = openTestDatabase();
          try {
            await recovered.open();
            expect(recovered.lastDetails!.wasCreated, isTrue);
            expect(await recovered.readInt('PRAGMA user_version'), 3);
          } finally {
            await recovered.close();
          }

          await File(temp.path).delete();
          expect(File(temp.path).existsSync(), isFalse);
        },
      );

      test('E5b - file is deletable right after a failed creation', () async {
        final failing = openTestDatabase(
          onCreate: (_) async => throw StateError('injected creation failure'),
        );
        try {
          await expectLater(failing.open(), _throwsInjectedFailure(background));
        } finally {
          await failing.close();
        }
        await File(temp.path).delete();
        expect(File(temp.path).existsSync(), isFalse);
      });

      test('E6 - close is idempotent and releases the file', () async {
        final database = openTestDatabase();
        await database.open();
        await database.close();
        await database.close();
        await File(temp.path).delete();
        expect(File(temp.path).existsSync(), isFalse);
      });
    });
  }
}

typedef _OnCreate = Future<void> Function(_TestDatabase database);

/// Executor without the storage PRAGMA policy. Test code only.
QueryExecutor _plainExecutor(
  String path,
  bool background, {
  required List<String> setupPragmas,
}) {
  void setup(sqlite.Database database) {
    for (final statement in setupPragmas) {
      database.execute(statement);
    }
  }

  final file = File(path);
  return background
      ? NativeDatabase.createInBackground(file, setup: setup, readPool: 0)
      : NativeDatabase(file, setup: setup);
}

/// Hand-written, table-less Drift database used to exercise the opening path.
final class _TestDatabase extends GeneratedDatabase {
  _TestDatabase(
    super.executor, {
    required this.storageOptions,
    required this.inBackgroundIsolate,
    this.onCreateOverride,
  });

  final DatabaseOptions storageOptions;
  final bool inBackgroundIsolate;
  final _OnCreate? onCreateOverride;

  int onCreateCalls = 0;
  OpeningDetails? lastDetails;
  StorageRuntimeReport? lastReport;

  @override
  int get schemaVersion => 3;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await verifyStoragePragmas(
        this,
        options: storageOptions,
        inBackgroundIsolate: inBackgroundIsolate,
      );
      onCreateCalls++;
      final override = onCreateOverride;
      if (override != null) {
        await override(this);
        return;
      }
      await customStatement(
        'CREATE TABLE e_items(id INTEGER PRIMARY KEY, label TEXT NOT NULL)',
      );
    },
    beforeOpen: (details) async {
      lastDetails = details;
      lastReport = await verifyStoragePragmas(
        this,
        options: storageOptions,
        inBackgroundIsolate: inBackgroundIsolate,
      );
    },
  );

  Future<void> open() => customSelect('SELECT 1').get();

  Future<int> readInt(String sql) async {
    final row = await customSelect(sql).getSingle();
    return row.data.values.first as int;
  }
}

/// Opening errors surface directly on a foreground executor. With a background
/// isolate, Drift 2.31.0 relays the beforeOpen error client -> server -> client,
/// so the caller receives the original error nested in DriftRemoteException
/// wrappers. [remoteDepth] records how many wrappers were observed.
Matcher _throwsOpeningError(bool background, Matcher direct) {
  if (!background) return throwsA(direct);
  return throwsA(
    isA<DriftRemoteException>()
        .having(_innermostCause, 'innermost remoteCause', direct)
        .having(_remoteDepth, 'DriftRemoteException nesting depth', 2),
  );
}

Object _innermostCause(DriftRemoteException error) {
  Object cause = error;
  while (cause is DriftRemoteException) {
    cause = cause.remoteCause;
  }
  return cause;
}

int _remoteDepth(DriftRemoteException error) {
  var depth = 0;
  Object cause = error;
  while (cause is DriftRemoteException) {
    depth++;
    cause = cause.remoteCause;
  }
  return depth;
}

Matcher _throwsConfigurationError(bool background, String setting) =>
    _throwsOpeningError(
      background,
      isA<StorageConfigurationException>().having(
        (e) => e.setting,
        'setting',
        setting,
      ),
    );

Matcher _throwsInjectedFailure(bool background) =>
    _throwsOpeningError(background, isA<StateError>());
