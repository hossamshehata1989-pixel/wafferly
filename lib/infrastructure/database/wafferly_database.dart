import 'package:drift/drift.dart';
import 'package:wafferly_storage/wafferly_storage.dart';

part 'wafferly_database.g.dart';

/// Thrown when an opened file is not the Phase 3 initial baseline.
///
/// `user_version` stays 1 across the OD-02 and Phase 3 baselines, so the
/// governed catalogs and their exact seed rows identify the baseline. The
/// message is a fixed code; it never contains paths, SQL or row data.
final class WafferlyBaselineException implements Exception {
  const WafferlyBaselineException(this.reason);

  /// One of: `catalog_missing`, `account_types_rows`,
  /// `operation_namespaces_rows`.
  final String reason;

  @override
  String toString() => 'WafferlyBaselineException($reason)';
}

/// Wafferly Drift database on the Phase 3 initial baseline schema
/// (schema_v4_phase3_initial_baseline.drift), a pre-release amendment of the
/// OD-02 baseline (Option C governed catalogs). `user_version` stays 1.
///
/// Not a source of truth: Hive remains authoritative. Open it with an executor
/// from `createStorageExecutor`.
@DriftDatabase(include: {'schema/schema_v4_phase3_initial_baseline.drift'})
class WafferlyDatabase extends _$WafferlyDatabase {
  WafferlyDatabase(
    super.e, {
    required this.storageOptions,
    required this.inBackgroundIsolate,
  });

  /// Exact `account_types` catalog rows: (type_code, group_code, nature_code).
  /// `moneyBorrowed` is intentionally excluded (legacy alias of `debt`).
  static const List<(String, String, String)> accountTypeCatalog = [
    ('cash', 'liquidity', 'asset'),
    ('bank', 'liquidity', 'asset'),
    ('wallet', 'liquidity', 'asset'),
    ('debitCard', 'liquidity', 'asset'),
    ('investment', 'investments', 'asset'),
    ('gold', 'investments', 'asset'),
    ('stocks', 'investments', 'asset'),
    ('certificates', 'investments', 'asset'),
    ('debt', 'liabilities', 'liability'),
    ('loan', 'liabilities', 'liability'),
    ('creditCard', 'liabilities', 'liability'),
    ('installment', 'liabilities', 'liability'),
    ('lent', 'receivable', 'asset'),
    ('rosca', 'receivable', 'asset'),
    ('realSaving', 'savings', 'asset'),
    ('savingCircle', 'receivable', 'asset'),
  ];

  /// Exact `operation_namespaces` catalog rows: the D-13 First Slice.
  static const List<String> operationNamespaceCatalog = [
    'expense',
    'opening_balance',
  ];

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
      // user_version cannot tell an OD-02 file from this baseline.
      await verifyBaselineCatalogs();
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

    // Governed catalogs: plain INSERT, so an unexpected duplicate fails the
    // atomic creation instead of being ignored.
    for (final (typeCode, groupCode, natureCode) in accountTypeCatalog) {
      await customStatement(
        'INSERT INTO account_types(type_code, group_code, nature_code) '
        'VALUES (?, ?, ?)',
        [typeCode, groupCode, natureCode],
      );
    }
    for (final namespace in operationNamespaceCatalog) {
      await customStatement(
        'INSERT INTO operation_namespaces(operation_namespace) VALUES (?)',
        [namespace],
      );
    }
  }

  /// Fail-closed Phase 3 baseline check: both governed catalogs exist and
  /// hold exactly the expected rows. Throws [WafferlyBaselineException].
  Future<void> verifyBaselineCatalogs() async {
    final tables = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name IN ('account_types', 'operation_namespaces')",
    ).get();
    if (tables.length != 2) {
      throw const WafferlyBaselineException('catalog_missing');
    }

    final accountTypeRows = await customSelect(
      'SELECT type_code, group_code, nature_code FROM account_types '
      'ORDER BY type_code',
    ).get();
    final actualAccountTypes = [
      for (final row in accountTypeRows)
        '${row.data['type_code']}|${row.data['group_code']}|'
            '${row.data['nature_code']}',
    ];
    final expectedAccountTypes = [
      for (final (typeCode, groupCode, natureCode) in accountTypeCatalog)
        '$typeCode|$groupCode|$natureCode',
    ]..sort();
    if (!_sameList(actualAccountTypes, expectedAccountTypes)) {
      throw const WafferlyBaselineException('account_types_rows');
    }

    final namespaceRows = await customSelect(
      'SELECT operation_namespace FROM operation_namespaces '
      'ORDER BY operation_namespace',
    ).get();
    final actualNamespaces = [
      for (final row in namespaceRows) '${row.data['operation_namespace']}',
    ];
    final expectedNamespaces = [...operationNamespaceCatalog]..sort();
    if (!_sameList(actualNamespaces, expectedNamespaces)) {
      throw const WafferlyBaselineException('operation_namespaces_rows');
    }
  }

  static bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
