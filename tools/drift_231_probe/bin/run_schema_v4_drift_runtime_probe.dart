import 'package:drift/native.dart';
import 'package:wafferly_drift_231_probe/schema_v4_database.dart';

Future<void> main() async {
  final executor = NativeDatabase.memory(
    setup: (rawDb) {
      rawDb.execute('PRAGMA foreign_keys = ON');
    },
  );

  final db = SchemaV4Database(executor);

  try {
    // First query opens the database and runs onCreate.
    await db.customSelect('SELECT 1 AS value').getSingle();

    final fk = await db
        .customSelect('PRAGMA foreign_keys')
        .getSingle();

    final fkEnabled = fk.read<int>('foreign_keys');
    if (fkEnabled != 1) {
      throw StateError('Foreign keys are not enabled');
    }
    print('PASS: Foreign keys enabled on Drift connection');

    final version = await db
        .customSelect('PRAGMA user_version')
        .getSingle();

    print('Schema user_version: ${version.read<int>('user_version')}');

    final objects = await db.customSelect('''
      SELECT type, COUNT(*) AS object_count
      FROM sqlite_master
      WHERE name NOT LIKE 'sqlite_%'
      GROUP BY type
      ORDER BY type
    ''').get();

    for (final row in objects) {
      print(
        'SCHEMA ${row.read<String>('type')}: '
        '${row.read<int>('object_count')}',
      );
    }

    final currencies = await db
        .customSelect('SELECT COUNT(*) AS n FROM currencies')
        .getSingle();

    final chartAccounts = await db
        .customSelect('SELECT COUNT(*) AS n FROM chart_accounts')
        .getSingle();

    final currencyCount = currencies.read<int>('n');
    final chartCount = chartAccounts.read<int>('n');

    if (currencyCount == 0 || chartCount == 0) {
      throw StateError('Reference data was not seeded');
    }

    print('PASS: Currency seed count = $currencyCount');
    print('PASS: Chart account seed count = $chartCount');

    final fkViolations = await db
        .customSelect('PRAGMA foreign_key_check')
        .get();

    if (fkViolations.isNotEmpty) {
      throw StateError(
        'Foreign key violations: ${fkViolations.length}',
      );
    }

    print('PASS: PRAGMA foreign_key_check is clean');
    print('PASS: Drift Schema V4 runtime smoke test completed');
  } finally {
    await db.close();
  }
}
