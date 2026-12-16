import 'package:drift/drift.dart';
import 'package:wafferly_storage/wafferly_storage.dart';

part 'wafferly_database.g.dart';

/// Wafferly Drift database on the OD-02 accepted Phase 2 baseline schema
/// (schema_v4_prime86_successor.drift, Git blob f80e67a7).
///
/// Not wired into the application: no bootstrap, no file location and no Hive
/// replacement. Open it with an executor from `createStorageExecutor`.
@DriftDatabase(include: {'schema/schema_v4_prime86_successor.drift'})
class WafferlyDatabase extends _$WafferlyDatabase {
  WafferlyDatabase(
    super.e, {
    required this.storageOptions,
    required this.inBackgroundIsolate,
  });

  /// Options the executor was created with; used to verify the connection.
  final DatabaseOptions storageOptions;

  /// Whether the executor runs in a background isolate (reported only).
  final bool inBackgroundIsolate;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      // Fail closed before any DDL runs.
      await verifyStoragePragmas(
        this,
        options: storageOptions,
        inBackgroundIsolate: inBackgroundIsolate,
      );
      // Atomic creation: triggers and indexes are not IF NOT EXISTS, so a
      // partial schema must never be left behind.
      await transaction(() async {
        await m.createAll();
        await seedReferenceData();
        await customStatement('PRAGMA user_version = 1');
      });
    },
    beforeOpen: (details) async {
      await verifyStoragePragmas(
        this,
        options: storageOptions,
        inBackgroundIsolate: inBackgroundIsolate,
      );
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
