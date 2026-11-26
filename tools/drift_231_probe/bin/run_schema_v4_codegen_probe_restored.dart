import 'package:drift/native.dart';

import '../lib/schema_v4_database.dart';

Future<int> scalarInt(SchemaV4Database db, String sql, String column) async {
  final row = await db.customSelect(sql).getSingle();
  return row.read<int>(column);
}

Future<Set<String>> tableColumns(SchemaV4Database db, String table) async {
  final rows = await db.customSelect("PRAGMA table_info('$table')").get();
  return rows.map((row) => row.read<String>('name')).toSet();
}

void expect(bool condition, String message) {
  if (!condition) throw StateError(message);
  print('PASS: $message');
}

Future<void> main() async {
  final db = SchemaV4Database(
    NativeDatabase.memory(
      setup: (rawDatabase) {
        // Must run before Drift creates schema entities or repositories use them.
        rawDatabase.execute('PRAGMA foreign_keys = ON');
      },
    ),
  );

  try {
    final foreignKeys = await scalarInt(db, 'PRAGMA foreign_keys', 'foreign_keys');
    expect(foreignKeys == 1, 'foreign-key enforcement enabled on Drift connection');

    final tableCount = await scalarInt(
      db,
      """SELECT count(*) AS count FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'""",
      'count',
    );
    expect(tableCount == 19, 'all 19 D2 tables created by Drift');

    final triggerCount = await scalarInt(
      db,
      """SELECT count(*) AS count FROM sqlite_master WHERE type='trigger'""",
      'count',
    );
    expect(triggerCount == 46, 'all 46 restored D2 triggers created by Drift');

    final indexCount = await scalarInt(
      db,
      """SELECT count(*) AS count FROM sqlite_master WHERE type='index' AND name NOT LIKE 'sqlite_autoindex_%'""",
      'count',
    );
    expect(indexCount == 14, 'all 14 explicit D2 indexes created by Drift');

    final viewCount = await scalarInt(
      db,
      """SELECT count(*) AS count FROM sqlite_master WHERE type='view' AND name='posted_ledger_entries'""",
      'count',
    );
    expect(viewCount == 1, 'posted_ledger_entries view created by Drift');

    final currencyCount = await scalarInt(
      db,
      'SELECT count(*) AS count FROM currencies',
      'count',
    );
    expect(currencyCount == 6, 'six currency reference rows seeded');

    final chartCount = await scalarInt(
      db,
      'SELECT count(*) AS count FROM chart_accounts',
      'count',
    );
    expect(chartCount == 7, 'seven shared Chart Account rows seeded');

    final accountColumns = await tableColumns(db, 'accounts');
    expect(
      !accountColumns.contains('owner_id') && !accountColumns.contains('member_id'),
      'ambiguous Account owner/member columns remain absent',
    );

    final transactionColumns = await tableColumns(db, 'transactions');
    expect(
      transactionColumns.contains('initiated_by_principal_id') &&
          transactionColumns.contains('actor_member_id'),
      'Transaction Principal initiator and Selected Member Actor stay separate',
    );

    final fkViolations = await db.customSelect('PRAGMA foreign_key_check').get();
    expect(fkViolations.isEmpty, 'PRAGMA foreign_key_check returns no violations');

    print('PASS: Drift-created D2 schema generation smoke probe completed');
  } finally {
    await db.close();
  }
}
