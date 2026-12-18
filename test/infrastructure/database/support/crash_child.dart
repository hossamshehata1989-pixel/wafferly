// Test instrument for gate item B4. It is started with Process.start by
// drift_gate_durability_test.dart and killed by it. It is never an app
// database holder: it uses the raw sqlite3 package only.
//
// Arguments: <database file> <rows JSON file> <hold|commit>
//
// It writes the given operation rows in the coordinator's order in one
// transaction. `hold` leaves the transaction open; `commit` commits it. It
// then prints one line with its own process id and waits to be killed.
import 'dart:convert';
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

void main(List<String> arguments) {
  final [databasePath, rowsPath, mode] = arguments;
  final tables =
      jsonDecode(File(rowsPath).readAsStringSync()) as Map<String, Object?>;
  final database = sqlite3.open(databasePath);
  database.execute('PRAGMA foreign_keys = ON');
  database.execute('PRAGMA synchronous = FULL');
  // A very small page cache, so an open transaction reaches the disk early
  // and killing it leaves a journal that SQLite really has to roll back.
  database.execute('PRAGMA cache_size = 1');
  database.execute('BEGIN IMMEDIATE');

  // Draft first, then posted, as the schema requires.
  _insert(database, tables, 'financial_idempotency_receipts');
  _insert(database, tables, 'transactions', {'posting_state': 'draft'});
  _insert(database, tables, 'journals', {'status': 'draft'});
  _insert(database, tables, 'ledger_entries');
  database.execute(
    "UPDATE journals SET status = 'posted' WHERE status = 'draft'",
  );
  database.execute(
    "UPDATE transactions SET posting_state = 'posted' "
    "WHERE posting_state = 'draft'",
  );
  _insert(database, tables, 'idempotency_transactions');

  switch (mode) {
    case 'hold':
      stdout.writeln('READY pid=$pid');
    case 'commit':
      database.execute('COMMIT');
      stdout.writeln('COMMITTED pid=$pid');
    default:
      throw ArgumentError.value(mode, 'mode');
  }
  // Wait to be killed. Bounded, so a lost parent never leaves it running.
  sleep(const Duration(minutes: 2));
  exit(3);
}

void _insert(
  Database database,
  Map<String, Object?> tables,
  String table, [
  Map<String, Object?> overrides = const {},
]) {
  for (final row in tables[table]! as List<Object?>) {
    final values = {...row! as Map<String, Object?>, ...overrides};
    database.execute(
      'INSERT INTO $table(${values.keys.join(', ')}) '
      'VALUES (${List.filled(values.length, '?').join(', ')})',
      values.values.toList(),
    );
  }
}
