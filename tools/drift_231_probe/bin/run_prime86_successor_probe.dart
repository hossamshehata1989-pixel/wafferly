import 'package:drift/native.dart';
import 'package:wafferly_drift_231_probe/prime86_successor_database.dart';

Future<void> main() async {
  final executor = NativeDatabase.memory(
    setup: (rawDb) {
      rawDb.execute('PRAGMA foreign_keys = ON');
    },
  );
  final db = Prime86SuccessorDatabase(executor);

  try {
    // First query opens the database and executes Fresh Create + reference seeds.
    await db.customSelect('SELECT 1 AS value').getSingle();

    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    if (fk.read<int>('foreign_keys') != 1) {
      throw StateError('Foreign key enforcement is disabled');
    }
    print('PASS: foreign_keys=ON');

    final objectRows = await db.customSelect('''
      SELECT type, COUNT(*) AS object_count
      FROM sqlite_master
      WHERE name NOT LIKE 'sqlite_%' AND sql IS NOT NULL
      GROUP BY type ORDER BY type
    ''').get();
    final counts = <String, int>{};
    for (final row in objectRows) {
      counts[row.read<String>('type')] = row.read<int>('object_count');
    }
    const expected = <String, int>{
      'table': 20,
      'index': 18,
      'trigger': 54,
      'view': 1,
    };
    for (final entry in expected.entries) {
      if (counts[entry.key] != entry.value) {
        throw StateError(
          'Unexpected ${entry.key} count: ${counts[entry.key]} (expected ${entry.value}); all=$counts',
        );
      }
    }
    print('PASS: successor object counts = $counts');

    final currencyCount = (await db
            .customSelect('SELECT COUNT(*) AS n FROM currencies')
            .getSingle())
        .read<int>('n');
    final chartCount = (await db
            .customSelect('SELECT COUNT(*) AS n FROM chart_accounts')
            .getSingle())
        .read<int>('n');
    if (currencyCount != 6 || chartCount != 7) {
      throw StateError(
        'Reference seed mismatch: currencies=$currencyCount chart_accounts=$chartCount',
      );
    }
    print('PASS: reference seeds currencies=6 chart_accounts=7');

    final trackingColumns =
        await db.customSelect('PRAGMA table_info(tracking_starts)').get();
    final columnNames =
        trackingColumns.map((row) => row.read<String>('name')).toSet();
    if (columnNames.contains('amount_minor') ||
        columnNames.contains('opening_amount') ||
        columnNames.contains('balance_minor')) {
      throw StateError(
        'Tracking Start must not contain a numeric amount/balance column',
      );
    }
    for (final required in <String>{
      'book_id',
      'account_id',
      'tracking_started_at_utc',
      'local_date',
      'time_zone_id',
      'opening_state_code',
      'provenance_type',
      'opening_balance_operation_namespace',
      'opening_balance_operation_id',
      'opening_balance_result_ordinal',
    }) {
      if (!columnNames.contains(required)) {
        throw StateError('Tracking Start missing column: $required');
      }
    }
    print(
      'PASS: Tracking Start is categorical; no duplicated amount/balance column',
    );

    final fkViolations =
        await db.customSelect('PRAGMA foreign_key_check').get();
    if (fkViolations.isNotEmpty) {
      throw StateError(
        'Foreign-key violations: ${fkViolations.length}',
      );
    }
    print('PASS: PRAGMA foreign_key_check clean after Fresh Create and seeds');
    print('PASS: Prime 86 successor Drift runtime smoke probe completed');
  } finally {
    await db.close();
  }
}
