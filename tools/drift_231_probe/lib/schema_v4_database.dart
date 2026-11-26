import 'package:drift/drift.dart';

part 'schema_v4_database.g.dart';

/// Isolated Gate D2 schema-generation database.
///
/// This class is deliberately not wired into the Wafferly application.
/// It verifies that Drift can parse and create the full D2 candidate schema.
@DriftDatabase(include: {'schema_v4_core.drift'})
class SchemaV4Database extends _$SchemaV4Database {
  SchemaV4Database(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await seedReferenceData();
        },
        beforeOpen: (details) async {
          final result = await customSelect('PRAGMA foreign_keys').getSingle();
          if (result.read<int>('foreign_keys') != 1) {
            throw StateError(
              'SQLite foreign-key enforcement must be enabled for every connection.',
            );
          }
        },
      );

  /// Seeds immutable reference definitions once for a newly-created database.
  /// INSERT OR IGNORE avoids overwriting user-adjustable currency flags.
  Future<void> seedReferenceData() async {
    await customStatement('''
      INSERT OR IGNORE INTO currencies(code, minor_unit_scale, input_enabled) VALUES
        ('EGP', 2, 1),
        ('USD', 2, 1),
        ('EUR', 2, 1),
        ('SAR', 2, 1),
        ('AED', 2, 1),
        ('KWD', 3, 0)
    ''');

    await customStatement('''
      INSERT OR IGNORE INTO chart_accounts(
        chart_account_id, account_class, normal_side, is_system
      ) VALUES
        ('account_asset', 'asset', 'debit', 0),
        ('account_liability', 'liability', 'credit', 0),
        ('expense', 'expense', 'debit', 1),
        ('income', 'income', 'credit', 1),
        ('opening_balance_equity', 'equity', 'credit', 1),
        ('balance_reconciliation_equity', 'equity', 'credit', 1),
        ('system', 'system', 'debit', 1)
    ''');
  }
}
