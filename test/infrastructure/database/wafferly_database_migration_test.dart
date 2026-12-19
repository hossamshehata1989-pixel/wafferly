// Phase 3 gate tests, chunk G4 (C5): versioned migration, mechanism only.
//
// A test-only subclass plays "version 2 of the app": the production schema,
// seeds and startup checks, plus one table. No production migration exists, so
// this proves that the mechanism works with our schema, not that any real
// migration is correct. Everything runs on local temp files.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show MigrationStrategy, OpeningDetails;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:wafferly/financial_engine/results/operation_result.dart';
import 'package:wafferly/infrastructure/database/drift_account_opening_service.dart';
import 'package:wafferly/infrastructure/database/drift_financial_engine_factory.dart';
import 'package:wafferly/infrastructure/database/drift_time_zone_resolver.dart';
import 'package:wafferly/infrastructure/database/wafferly_database.dart';
import 'package:wafferly/infrastructure/database/wafferly_database_holder.dart';
import 'package:wafferly_storage/wafferly_storage.dart';

import 'support/drift_engine_fixture.dart';

const _newTable = 'gate_c5_notes';

/// One encoded row per schema object: type, name, table and exact SQL.
typedef _Schema = List<String>;

/// Every row of every table, encoded by [_encodeRow] and sorted.
typedef _Rows = Map<String, List<String>>;

/// A lossless text form of one row: each value carries its SQLite type, and
/// JSON escapes it, so NULL, '', 'null', 1, 1.0, '1' and text that contains a
/// separator never look alike.
String _encodeRow(List<Object?> values) => jsonEncode([
  for (final value in values)
    switch (value) {
      null => ['null'],
      int() => ['integer', '$value'],
      double() => ['real', '$value'],
      String() => ['text', value],
      Uint8List() => ['blob', base64Encode(value)],
      _ => throw StateError('unexpected SQLite value ${value.runtimeType}'),
    },
]);

/// The state of a closed file, read with the raw `sqlite3` package, so that it
/// depends on neither Drift nor the application.
typedef _FileState = ({int userVersion, _Schema schema, _Rows rows});

_FileState _readFile(String path) {
  final db = sqlite.sqlite3.open(path, mode: sqlite.OpenMode.readOnly);
  try {
    final objects = db.select(
      'SELECT type, name, tbl_name, sql FROM sqlite_master ORDER BY type, name',
    );
    return (
      userVersion: db.select('PRAGMA user_version').single.values.single! as int,
      schema: [for (final row in objects) _encodeRow(row.values)],
      rows: {
        for (final row in objects)
          if (row['type'] == 'table')
            row['name'] as String: [
              for (final stored in db.select('SELECT * FROM "${row['name']}"'))
                _encodeRow(stored.values),
            ]..sort(),
      },
    );
  } finally {
    db.dispose();
  }
}

/// Version 2. It writes no `user_version` itself: production `onCreate` still
/// writes 1, so a 2 in the file can only come from Drift's own version step.
final class _VersionTwoDatabase extends WafferlyDatabase {
  _VersionTwoDatabase(String path, {this.failInUpgrade = false})
    : super(
        createStorageExecutor(
          absoluteFilePath: path,
          options: WafferlyDatabaseHolder.storageOptions,
          inBackgroundIsolate: WafferlyDatabaseHolder.inBackgroundIsolate,
        ),
        storageOptions: WafferlyDatabaseHolder.storageOptions,
        inBackgroundIsolate: WafferlyDatabaseHolder.inBackgroundIsolate,
      );

  final bool failInUpgrade;

  /// The migration callbacks that ran, in order.
  final List<String> ran = [];
  OpeningDetails? details;
  bool tableExistedBeforeFailure = false;

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    final production = super.migration;
    return MigrationStrategy(
      onCreate: (m) async {
        ran.add('create');
        await production.onCreate(m);
        await _addTable();
      },
      onUpgrade: (m, from, to) async {
        ran.add('upgrade $from->$to');
        // Drift does not wrap migrations in a transaction.
        await transaction(() async {
          await _addTable();
          if (failInUpgrade) {
            tableExistedBeforeFailure = (await customSelect(
              "SELECT 1 FROM sqlite_master WHERE name = '$_newTable'",
            ).get()).isNotEmpty;
            throw StateError('injected upgrade failure');
          }
        });
      },
      beforeOpen: (opening) async {
        details = opening;
        await production.beforeOpen!(opening);
      },
    );
  }

  Future<void> _addTable() => customStatement(
    'CREATE TABLE $_newTable (book_id TEXT NOT NULL REFERENCES books(book_id), '
    'note_id TEXT NOT NULL, body TEXT NOT NULL, PRIMARY KEY (book_id, note_id))',
  );
}

void main() {
  late DriftEngineFixture v1;
  late Directory directory;

  setUp(() async {
    v1 = await DriftEngineFixture.open();
    directory = await Directory.systemTemp.createTemp('wafferly_gate_g4_');
  });

  tearDown(() async {
    await v1.dispose();
    await directory.delete(recursive: true);
  });

  /// Opens [path] as version 2 through the real holder, runs [body], closes.
  Future<_VersionTwoDatabase> withVersionTwo(
    String path, [
    Future<void> Function(WafferlyDatabaseHolder holder)? body,
  ]) async {
    late _VersionTwoDatabase database;
    final holder = WafferlyDatabaseHolder(
      resolveDatabaseFilePath: () async => path,
      databaseFactory: (path) async => database = _VersionTwoDatabase(path),
      log: (_) {},
    );
    expect(await holder.open(), WafferlyDatabaseState.opened);
    try {
      // The hard assertion of C5, on the open connection.
      expect(
        (await database.customSelect('PRAGMA user_version').getSingle())
            .data
            .values
            .single,
        2,
      );
      await body?.call(holder);
      expect(
        await database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
      expect(
        (await database.customSelect('PRAGMA integrity_check').getSingle())
            .data
            .values
            .single,
        'ok',
      );
    } finally {
      await database.close();
    }
    return database;
  }

  DriftFinancialEngine engineOn(WafferlyDatabaseHolder holder) =>
      DriftFinancialEngineFactory.create(
        holder: holder,
        timeZoneResolver: const FixedOffsetTimeZoneResolver(),
        utcClock: () => gateClock,
      );

  /// Writes an Expense and a positive Opening Balance through the real Engine
  /// on the production (version 1) database, closes it and reads the file.
  Future<({_FileState file, List<String> expense})> fillVersionOne() async {
    final engine = v1.engine();
    final expense = await runGateExpense(engine, gateExpense('exp-v1'));
    expect(expense, isA<OperationSucceeded>());
    expect(
      await openGateAccount(engine, 'cash1'),
      openedAccount(replayed: false),
    );
    await v1.close();

    final file = _readFile(v1.path);
    expect(file.userVersion, 1);
    expect(file.rows['transactions'], hasLength(2));
    expect(file.rows['opening_balance_details'], hasLength(1));
    expect(file.rows, isNot(contains(_newTable)));
    return (file: file, expense: createdIds(expense));
  }

  String freshPath() =>
      '${directory.path}${Platform.pathSeparator}wafferly.sqlite';

  test('self-test: the row comparison keeps every different value apart', () {
    final path = freshPath();
    final db = sqlite.sqlite3.open(path);
    db.execute('CREATE TABLE t(a, b)');
    db.execute(
      "INSERT INTO t VALUES (NULL, 'x'), ('', 'x'), ('null', 'x'), "
      "('a|b', 'c'), ('a', 'b|c'), (1, 'x'), (1.0, 'x'), ('1', 'x'), "
      "(x'31', 'x'), ('\"', 'x'), ('\\', 'x')",
    );
    db.dispose();

    final rows = _readFile(path).rows['t']!;
    expect(rows, hasLength(11));
    expect(rows.toSet(), hasLength(11));
  });

  test('fresh V2: user_version is 2 after the first open and after reopen; '
      'reopening does not migrate again', () async {
    final path = freshPath();

    final first = await withVersionTwo(path);
    expect(first.ran, ['create']);
    expect(first.details!.wasCreated, isTrue);
    final created = _readFile(path);
    expect(created.userVersion, 2);
    expect(created.rows, contains(_newTable));

    final second = await withVersionTwo(path);
    expect(second.ran, isEmpty);
    expect(second.details!.versionBefore, 2);
    expect(second.details!.wasCreated, isFalse);
    expect(second.details!.hadUpgrade, isFalse);
    final reopened = _readFile(path);
    expect(reopened.userVersion, 2);
    expect(reopened.schema, created.schema);
    expect(reopened.rows, created.rows);
  });

  test('V1 with an Expense and an Opening Balance upgrades to version 2 and '
      'keeps every row and schema object; reopening does not migrate again',
      () async {
    final before = await fillVersionOne();

    final upgrade = await withVersionTwo(v1.path);
    expect(upgrade.ran, ['upgrade 1->2']);
    expect(upgrade.details!.versionBefore, 1);
    final after = _readFile(v1.path);
    expect(after.userVersion, 2);
    expect(after.rows, {...before.file.rows, _newTable: <String>[]});
    expect(after.schema, containsAllInOrder(before.file.schema));

    final reopened = await withVersionTwo(v1.path);
    expect(reopened.ran, isEmpty);
    expect(reopened.details!.hadUpgrade, isFalse);
    final again = _readFile(v1.path);
    expect(again.userVersion, 2);
    expect(again.schema, after.schema);
    expect(again.rows, after.rows);
  });

  test('on the upgraded file the real Engine replays both V1 operations, '
      'accepts a new one, and the new table is usable', () async {
    final before = await fillVersionOne();

    await withVersionTwo(v1.path, (holder) async {
      final engine = engineOn(holder);
      expect(
        createdIds(await runGateExpense(engine, gateExpense('exp-v1'))),
        before.expense,
      );
      final opening = await openGateAccount(engine, 'cash1');
      expect(opening, openedAccount(replayed: true));
      expect(
        (opening as DriftAccountOpened).openingBalance!.replayResult,
        isNotNull,
      );
      expect(
        await runGateExpense(engine, gateExpense('exp-v2')),
        isA<OperationSucceeded>(),
      );
      await holder.database!.customStatement(
        "INSERT INTO $_newTable VALUES ('b1', 'n1', 'kept')",
      );
    });

    final after = _readFile(v1.path);
    expect(after.rows['transactions'], hasLength(3));
    expect(after.rows[_newTable], [
      _encodeRow(['b1', 'n1', 'kept']),
    ]);
  });

  test('fresh V2 and upgraded V2 have the same schema objects and the same '
      'reference data', () async {
    await fillVersionOne();
    await withVersionTwo(v1.path);
    await withVersionTwo(freshPath());

    final upgraded = _readFile(v1.path);
    final fresh = _readFile(freshPath());
    expect(upgraded.schema, fresh.schema);
    for (final catalog in [
      'currencies',
      'chart_accounts',
      'account_types',
      'operation_namespaces',
    ]) {
      expect(fresh.rows[catalog], isNotEmpty, reason: catalog);
      expect(upgraded.rows[catalog], fresh.rows[catalog], reason: catalog);
    }
  });

  test('a failure in the middle of the upgrade leaves version 1 with no new '
      'table and every row; V1 still opens, and a retry upgrades', () async {
    final before = await fillVersionOne();

    final failing = _VersionTwoDatabase(v1.path, failInUpgrade: true);
    await expectLater(
      failing.customSelect('SELECT 1').get(),
      throwsA(
        predicate((error) => '$error'.contains('injected upgrade failure')),
      ),
    );
    await failing.close();
    expect(failing.ran, ['upgrade 1->2']);
    expect(failing.tableExistedBeforeFailure, isTrue);

    void expectUntouched() {
      final file = _readFile(v1.path);
      expect(file.userVersion, 1);
      expect(file.schema, before.file.schema);
      expect(file.rows, before.file.rows);
    }

    expectUntouched();
    // The production database still opens the file and replays from it.
    await v1.openAgain();
    expect(
      createdIds(await runGateExpense(v1.engine(), gateExpense('exp-v1'))),
      before.expense,
    );
    await v1.close();
    expectUntouched();

    final retry = await withVersionTwo(v1.path);
    expect(retry.ran, ['upgrade 1->2']);
    final after = _readFile(v1.path);
    expect(after.userVersion, 2);
    expect(after.rows, {...before.file.rows, _newTable: <String>[]});
  });
}
