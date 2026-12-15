import 'package:drift/drift.dart';

part 'prime86_successor_database.g.dart';

/// Isolated Prime-86-derived successor candidate for Drift 2.31.0 validation.
/// This is not wired into the Wafferly application and is not a schema approval.
@DriftDatabase(include: {'schema_v4_prime86_successor.drift'})
class Prime86SuccessorDatabase extends _$Prime86SuccessorDatabase {
  Prime86SuccessorDatabase(QueryExecutor executor) : super(executor);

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

  /// Seeds shared reference definitions only. Principal, Book, Member and
  /// user/system Accounts are created by the application bootstrap workflow.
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
