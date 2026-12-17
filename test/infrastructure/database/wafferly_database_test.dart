import 'dart:io';

import 'package:drift/drift.dart' show MigrationStrategy, OpeningDetails;
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:wafferly/infrastructure/database/wafferly_database.dart';
import 'package:wafferly_storage/wafferly_storage.dart';

const _options = DatabaseOptions(busyTimeout: Duration(milliseconds: 40));
const _schemaPath =
    'lib/infrastructure/database/schema/schema_v4_phase3_initial_baseline.drift';
const _od02SchemaPath =
    'lib/infrastructure/database/schema/schema_v4_prime86_successor.drift';

// Independent literal copy of PHASE3_1_PLAN §3.2 (sorted by type_code).
const _expectedAccountTypes = <String>[
  'bank|liquidity|asset',
  'cash|liquidity|asset',
  'certificates|investments|asset',
  'creditCard|liabilities|liability',
  'debitCard|liquidity|asset',
  'debt|liabilities|liability',
  'gold|investments|asset',
  'installment|liabilities|liability',
  'investment|investments|asset',
  'lent|receivable|asset',
  'loan|liabilities|liability',
  'realSaving|savings|asset',
  'rosca|receivable|asset',
  'savingCircle|receivable|asset',
  'stocks|investments|asset',
  'wallet|liquidity|asset',
];

const _expectedNamespaces = <String>['expense', 'opening_balance'];

const _expectedCurrencies = <String>[
  'AED|2|1',
  'EGP|2|1',
  'EUR|2|1',
  'KWD|3|0',
  'SAR|2|1',
  'USD|2|1',
];

const _expectedChartAccounts = <String>[
  'account_asset|asset|debit|0',
  'account_liability|liability|credit|0',
  'balance_reconciliation_equity|equity|credit|1',
  'expense|expense|debit|1',
  'income|income|credit|1',
  'opening_balance_equity|equity|credit|1',
  'system|system|debit|1',
];

void main() {
  final declared = _declaredSchemaObjects(_schemaPath);

  test('schema file declares 22 tables, 18 indexes, 59 triggers, 1 view', () {
    expect(declared['table']!.length, 22);
    expect(declared['index']!.length, 18);
    expect(declared['trigger']!.length, 59);
    expect(declared['view']!.length, 1);
  });

  test('Phase 3 baseline = OD-02 + exactly 2 catalog tables and '
      '5 triggers (4 catalog immutability + amendment F); OD-02 unchanged', () {
    final od02 = _declaredSchemaObjects(_od02SchemaPath);
    expect(od02['table']!.length, 20);
    expect(od02['trigger']!.length, 54);
    expect(declared['table']!.difference(od02['table']!), {
      'account_types',
      'operation_namespaces',
    });
    expect(declared['trigger']!.difference(od02['trigger']!), {
      'account_types_no_update',
      'account_types_no_delete',
      'operation_namespaces_no_update',
      'operation_namespaces_no_delete',
      'tracking_start_positive_no_downgrade_after_post',
    });
    for (final type in ['table', 'index', 'trigger', 'view']) {
      expect(od02[type]!.difference(declared[type]!), isEmpty, reason: type);
    }
  });

  for (final background in <bool>[false, true]) {
    group('inBackgroundIsolate=$background', () {
      late Directory directory;
      late String path;

      setUp(() async {
        directory = await Directory.systemTemp.createTemp('wafferly_db_test_');
        path = '${directory.path}${Platform.pathSeparator}wafferly.sqlite';
      });

      tearDown(() async {
        if (await directory.exists()) {
          await directory.delete(recursive: true);
        }
      });

      _RecordingDatabase openDatabase() => _RecordingDatabase(
        createStorageExecutor(
          absoluteFilePath: path,
          options: _options,
          inBackgroundIsolate: background,
        ),
        storageOptions: _options,
        inBackgroundIsolate: background,
      );

      Future<void> expectCreatedDatabase(_RecordingDatabase database) async {
        // A1
        expect(await database.readInt('PRAGMA user_version'), 1);
        // A2
        expect(await database.schemaObjects(), declared);
        // A3
        expect(await database.currencyRows(), _expectedCurrencies);
        expect(await database.chartAccountRows(), _expectedChartAccounts);
        expect(await database.accountTypeRows(), _expectedAccountTypes);
        expect(await database.namespaceRows(), _expectedNamespaces);
        // A4
        expect(
          await database.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
        expect(await database.readText('PRAGMA integrity_check'), 'ok');
        final report = database.lastReport!;
        expect(report.foreignKeys, 1);
        expect(report.synchronous, 2);
        expect(report.busyTimeoutMilliseconds, 40);
        expect(report.inBackgroundIsolate, background);
      }

      test(
        'A1-A4 - fresh create: version, inventory, seeds, FK, integrity',
        () async {
          final database = openDatabase();
          try {
            await database.open();
            expect(database.lastDetails!.wasCreated, isTrue);
            await expectCreatedDatabase(database);
          } finally {
            await database.close();
          }
        },
      );

      test('A4 - foreign keys are enforced on the created schema', () async {
        final database = openDatabase();
        try {
          await database.open();

          // Positive control: a valid parent makes the same insert succeed.
          await database.customStatement(
            "INSERT INTO principals(principal_id, created_at_utc) "
            "VALUES ('p1', '2026-01-01T00:00:00Z')",
          );
          await database.customStatement(
            'INSERT INTO books(book_id, owner_principal_id, name, '
            'base_currency_code, created_at_utc) '
            "VALUES ('b1', 'p1', 'Book', 'EGP', '2026-01-01T00:00:00Z')",
          );

          await expectLater(
            database.customStatement(
              'INSERT INTO books(book_id, owner_principal_id, name, '
              'base_currency_code, created_at_utc) '
              "VALUES ('b2', 'missing', 'Book', 'EGP', "
              "'2026-01-01T00:00:00Z')",
            ),
            throwsA(
              predicate(
                (Object? e) =>
                    e.toString().contains('FOREIGN KEY constraint failed'),
                'FOREIGN KEY constraint failure',
              ),
            ),
          );
          expect(await database.readInt('SELECT COUNT(*) FROM books'), 1);
        } finally {
          await database.close();
        }
      });

      test(
        'A5 - reopen: no onCreate, no duplicate seeds, pragmas verified',
        () async {
          final first = openDatabase();
          try {
            await first.open();
          } finally {
            await first.close();
          }

          final second = openDatabase();
          try {
            await second.open();
            expect(second.lastDetails!.wasCreated, isFalse);
            expect(second.lastDetails!.versionBefore, 1);
            await expectCreatedDatabase(second);
          } finally {
            await second.close();
          }
        },
      );

      test('A6 - failed seed rolls back everything: user_version 0, '
          '0 schema objects; the same file then opens normally', () async {
        final failing = _FailingSeedDatabase(
          createStorageExecutor(
            absoluteFilePath: path,
            options: _options,
            inBackgroundIsolate: background,
          ),
          storageOptions: _options,
          inBackgroundIsolate: background,
        );
        try {
          await expectLater(
            failing.customSelect('SELECT 1').get(),
            _throwsInjectedFailure(background),
          );
          expect(failing.seedCalls, 1);
        } finally {
          await failing.close();
        }

        final raw = sqlite.sqlite3.open(path);
        try {
          expect(raw.select('PRAGMA user_version').first.values.first, 0);
          expect(
            raw.select('SELECT COUNT(*) AS c FROM sqlite_master').first['c'],
            0,
          );
        } finally {
          raw.dispose();
        }

        final recovered = openDatabase();
        try {
          await recovered.open();
          expect(recovered.lastDetails!.wasCreated, isTrue);
          await expectCreatedDatabase(recovered);
        } finally {
          await recovered.close();
        }

        await File(path).delete();
        expect(File(path).existsSync(), isFalse);
      });

      test(
        'A6b - file is closable and deletable right after the failure',
        () async {
          final failing = _FailingSeedDatabase(
            createStorageExecutor(
              absoluteFilePath: path,
              options: _options,
              inBackgroundIsolate: background,
            ),
            storageOptions: _options,
            inBackgroundIsolate: background,
          );
          try {
            await expectLater(
              failing.customSelect('SELECT 1').get(),
              _throwsInjectedFailure(background),
            );
          } finally {
            await failing.close();
          }
          await File(path).delete();
          expect(File(path).existsSync(), isFalse);
        },
      );
    });
  }
}

/// Object names per type, parsed from the schema file on disk.
Map<String, Set<String>> _declaredSchemaObjects(String schemaPath) {
  final source = File(schemaPath).readAsStringSync();
  final expression = RegExp(
    r'^CREATE\s+(TABLE|UNIQUE\s+INDEX|INDEX|TRIGGER|VIEW)\s+'
    r'(?:IF\s+NOT\s+EXISTS\s+)?([A-Za-z_][A-Za-z0-9_]*)',
    multiLine: true,
    caseSensitive: false,
  );
  final result = <String, Set<String>>{
    'index': <String>{},
    'table': <String>{},
    'trigger': <String>{},
    'view': <String>{},
  };
  for (final match in expression.allMatches(source)) {
    final kind = match.group(1)!.toLowerCase();
    final type = kind.endsWith('index') ? 'index' : kind;
    result[type]!.add(match.group(2)!);
  }
  return result;
}

Matcher _throwsInjectedFailure(bool background) {
  final cause = isA<StateError>().having(
    (e) => e.message,
    'message',
    'injected seed failure',
  );
  if (!background) return throwsA(cause);
  // Drift 2.31.0 relays beforeOpen errors client -> server -> client when the
  // executor runs in a background isolate.
  return throwsA(
    isA<DriftRemoteException>().having(_innermostCause, 'innermost', cause),
  );
}

Object _innermostCause(DriftRemoteException error) {
  Object cause = error;
  while (cause is DriftRemoteException) {
    cause = cause.remoteCause;
  }
  return cause;
}

/// Test-only view of the production database that records opening details.
class _RecordingDatabase extends WafferlyDatabase {
  _RecordingDatabase(
    super.e, {
    required super.storageOptions,
    required super.inBackgroundIsolate,
  });

  OpeningDetails? lastDetails;
  StorageRuntimeReport? lastReport;

  @override
  MigrationStrategy get migration {
    final production = super.migration;
    return MigrationStrategy(
      onCreate: production.onCreate,
      onUpgrade: production.onUpgrade,
      beforeOpen: (details) async {
        lastDetails = details;
        await production.beforeOpen!(details);
        lastReport = await verifyStoragePragmas(
          this,
          options: storageOptions,
          inBackgroundIsolate: inBackgroundIsolate,
        );
      },
    );
  }

  Future<void> open() => customSelect('SELECT 1').get();

  Future<int> readInt(String sql) async =>
      (await customSelect(sql).getSingle()).data.values.first as int;

  Future<String> readText(String sql) async =>
      (await customSelect(sql).getSingle()).data.values.first as String;

  Future<Map<String, Set<String>>> schemaObjects() async {
    final rows = await customSelect(
      "SELECT type, name FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' "
      'AND sql IS NOT NULL',
    ).get();
    final result = <String, Set<String>>{
      'index': <String>{},
      'table': <String>{},
      'trigger': <String>{},
      'view': <String>{},
    };
    for (final row in rows) {
      result[row.read<String>('type')]!.add(row.read<String>('name'));
    }
    return result;
  }

  Future<List<String>> currencyRows() async {
    final rows = await customSelect(
      'SELECT code, minor_unit_scale, input_enabled FROM currencies '
      'ORDER BY code',
    ).get();
    return [
      for (final row in rows)
        '${row.read<String>('code')}|${row.read<int>('minor_unit_scale')}|'
            '${row.read<int>('input_enabled')}',
    ];
  }

  Future<List<String>> chartAccountRows() async {
    final rows = await customSelect(
      'SELECT chart_account_id, account_class, normal_side, is_system '
      'FROM chart_accounts ORDER BY chart_account_id',
    ).get();
    return [
      for (final row in rows)
        '${row.read<String>('chart_account_id')}|'
            '${row.read<String>('account_class')}|'
            '${row.read<String>('normal_side')}|'
            '${row.read<int>('is_system')}',
    ];
  }

  Future<List<String>> accountTypeRows() async {
    final rows = await customSelect(
      'SELECT type_code, group_code, nature_code FROM account_types '
      'ORDER BY type_code',
    ).get();
    return [
      for (final row in rows)
        '${row.read<String>('type_code')}|${row.read<String>('group_code')}|'
            '${row.read<String>('nature_code')}',
    ];
  }

  Future<List<String>> namespaceRows() async {
    final rows = await customSelect(
      'SELECT operation_namespace FROM operation_namespaces '
      'ORDER BY operation_namespace',
    ).get();
    return [for (final row in rows) row.read<String>('operation_namespace')];
  }
}

/// Test-only: the real seed runs, then a failure is injected inside the
/// onCreate transaction.
class _FailingSeedDatabase extends WafferlyDatabase {
  _FailingSeedDatabase(
    super.e, {
    required super.storageOptions,
    required super.inBackgroundIsolate,
  });

  int seedCalls = 0;

  @override
  Future<void> seedReferenceData() async {
    seedCalls++;
    await super.seedReferenceData();
    throw StateError('injected seed failure');
  }
}
