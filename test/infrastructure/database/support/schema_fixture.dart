import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/infrastructure/database/wafferly_database.dart';
import 'package:wafferly_storage/wafferly_storage.dart';

const schemaTestOptions = DatabaseOptions(
  busyTimeout: Duration(milliseconds: 40),
);

const fxOccurredAt = '2026-01-01T10:00:00Z';
const fxLocalDate = '2026-01-01';
const fxTimeZone = 'Africa/Cairo';
const fxCreatedAt = '2026-01-01T10:00:00Z';

/// A file-backed temp database on the real generated Phase 3 schema.
final class TempWafferlyDatabase {
  TempWafferlyDatabase._(this.directory, this.path, this.database);

  final Directory directory;
  final String path;
  final WafferlyDatabase database;

  static Future<TempWafferlyDatabase> open({
    bool inBackgroundIsolate = false,
  }) async {
    final directory = await Directory.systemTemp.createTemp(
      'wafferly_schema_test_',
    );
    final path = '${directory.path}${Platform.pathSeparator}wafferly.sqlite';
    final database = WafferlyDatabase(
      createStorageExecutor(
        absoluteFilePath: path,
        options: schemaTestOptions,
        inBackgroundIsolate: inBackgroundIsolate,
      ),
      storageOptions: schemaTestOptions,
      inBackgroundIsolate: inBackgroundIsolate,
    );
    await database.customSelect('SELECT 1').get();
    return TempWafferlyDatabase._(directory, path, database);
  }

  Future<void> dispose() async {
    await database.close();
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }
}

/// Matches a database rejection whose text contains [fragment].
Matcher rejectedWith(String fragment) => throwsA(
  predicate(
    (Object? error) => error.toString().contains(fragment),
    'database error containing "$fragment"',
  ),
);

/// SQL fixture builder. Every write goes through the real schema, triggers
/// and FKs; nothing is bypassed.
final class SchemaFixture {
  SchemaFixture(this.db);

  final WafferlyDatabase db;

  Future<void> sql(String statement, [List<Object?> args = const []]) =>
      db.customStatement(statement, args);

  Future<int> count(String table, [String where = '1 = 1']) async {
    final row = await db
        .customSelect('SELECT COUNT(*) AS c FROM $table WHERE $where')
        .getSingle();
    return row.read<int>('c');
  }

  Future<Object?> value(String query) async {
    final row = await db.customSelect(query).getSingle();
    return row.data.values.first;
  }

  /// Principals p1/p2, Book b1 (EGP), user Category `food`, and the
  /// Book's system Ledger Accounts in EGP.
  Future<void> base() async {
    await sql(
      'INSERT INTO principals(principal_id, created_at_utc) VALUES '
      "('p1', '$fxCreatedAt'), ('p2', '$fxCreatedAt')",
    );
    await sql(
      'INSERT INTO books(book_id, owner_principal_id, name, '
      "base_currency_code, created_at_utc) VALUES ('b1', 'p1', 'Book', "
      "'EGP', '$fxCreatedAt')",
    );
    await sql(
      'INSERT INTO categories(book_id, category_id, name, created_at_utc) '
      "VALUES ('b1', 'food', 'Food', '$fxCreatedAt')",
    );
    for (final (id, chart) in const [
      ('la_expense', 'expense'),
      ('la_income', 'income'),
      ('la_obe', 'opening_balance_equity'),
      ('la_bre', 'balance_reconciliation_equity'),
    ]) {
      await systemLedgerAccount(id, chart, 'EGP');
    }
  }

  Future<void> systemLedgerAccount(
    String id,
    String chartAccountId,
    String currency,
  ) => sql(
    'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
    "chart_account_id, currency_code) VALUES ('b1', ?, ?, ?)",
    [id, chartAccountId, currency],
  );

  /// Account + mapped Ledger Account (`la_<id>`) + non-positive Tracking
  /// Start, committed together (deferred FKs).
  Future<void> account(
    String id, {
    required String type,
    required String group,
    required String nature,
    String currency = 'EGP',
    String origin = 'user',
    String? systemKey,
  }) {
    return db.transaction(() async {
      await insertAccountRows(
        id,
        type: type,
        group: group,
        nature: nature,
        currency: currency,
        origin: origin,
        systemKey: systemKey,
      );
      await trackingStart(id);
    });
  }

  /// Ledger Account + Account rows only (no Tracking Start, no transaction).
  Future<void> insertAccountRows(
    String id, {
    required String type,
    required String group,
    required String nature,
    String currency = 'EGP',
    String origin = 'user',
    String? systemKey,
    String? ledgerNature,
  }) async {
    final linkedNature = ledgerNature ?? nature;
    final chart = linkedNature == 'liability'
        ? 'account_liability'
        : 'account_asset';
    await sql(
      'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
      'chart_account_id, currency_code, linked_account_id, '
      "linked_account_nature) VALUES ('b1', ?, ?, ?, ?, ?)",
      ['la_$id', chart, currency, id, linkedNature],
    );
    await sql(
      'INSERT INTO accounts(book_id, account_id, name, group_code, '
      'type_code, nature_code, currency_code, account_origin, system_key, '
      "ledger_account_id, created_at_utc) VALUES ('b1', ?, ?, ?, ?, ?, ?, ?, "
      '?, ?, ?)',
      [
        id,
        'Account $id',
        group,
        type,
        nature,
        currency,
        origin,
        systemKey,
        'la_$id',
        fxCreatedAt,
      ],
    );
  }

  Future<void> trackingStart(
    String accountId, {
    String state = 'not_entered',
    String? namespace,
    String? operationId,
    int? ordinal,
  }) => sql(
    'INSERT INTO tracking_starts(book_id, account_id, '
    'tracking_started_at_utc, local_date, time_zone_id, opening_state_code, '
    'provenance_type, opening_balance_operation_namespace, '
    'opening_balance_operation_id, opening_balance_result_ordinal, '
    "created_at_utc) VALUES ('b1', ?, ?, ?, ?, ?, 'test', ?, ?, ?, ?)",
    [
      accountId,
      fxOccurredAt,
      fxLocalDate,
      fxTimeZone,
      state,
      namespace,
      operationId,
      ordinal,
      fxCreatedAt,
    ],
  );

  /// Standard asset/liability Accounts used by the trigger tests.
  Future<void> standardAccounts() async {
    await account('cash1', type: 'cash', group: 'liquidity', nature: 'asset');
    await account('cash2', type: 'bank', group: 'liquidity', nature: 'asset');
    await account(
      'inv1',
      type: 'investment',
      group: 'investments',
      nature: 'asset',
    );
    await account(
      'loan1',
      type: 'loan',
      group: 'liabilities',
      nature: 'liability',
    );
    await account(
      'card1',
      type: 'creditCard',
      group: 'liabilities',
      nature: 'liability',
    );
    await account(
      'usd1',
      type: 'cash',
      group: 'liquidity',
      nature: 'asset',
      currency: 'USD',
    );
  }

  Future<void> receipt(
    String namespace,
    String operationId, {
    String principal = 'p1',
  }) => sql(
    'INSERT INTO financial_idempotency_receipts(book_id, '
    'operation_namespace, operation_id, fingerprint_version, '
    'request_fingerprint, initiated_by_principal_id, result_version, '
    "created_at_utc) VALUES ('b1', ?, ?, 1, 'fp', ?, 1, ?)",
    [namespace, operationId, principal, fxCreatedAt],
  );

  Future<void> draftTransaction(
    String id, {
    required String type,
    required String operationId,
    String namespace = 'expense',
    String? from,
    String? to,
    int amount = 1000,
    String currency = 'EGP',
    String? category,
    String principal = 'p1',
  }) => sql(
    'INSERT INTO transactions(book_id, transaction_id, operation_namespace, '
    'operation_id, transaction_type, source_code, from_account_id, '
    'to_account_id, amount_minor, currency_code, category_id, '
    'initiated_by_principal_id, occurred_at_utc, local_date, time_zone_id, '
    "created_at_utc) VALUES ('b1', ?, ?, ?, ?, 'test', ?, ?, ?, ?, ?, ?, ?, "
    '?, ?, ?)',
    [
      id,
      namespace,
      operationId,
      type,
      from,
      to,
      amount,
      currency,
      category,
      principal,
      fxOccurredAt,
      fxLocalDate,
      fxTimeZone,
      fxCreatedAt,
    ],
  );

  Future<void> journal(
    String id,
    String transactionId, {
    String role = 'primary',
    String? correctionId,
    String? invalidationId,
  }) => sql(
    'INSERT INTO journals(book_id, journal_id, transaction_id, '
    'correction_id, invalidation_id, journal_role, occurred_at_utc, '
    "local_date, time_zone_id, created_at_utc) VALUES ('b1', ?, ?, ?, ?, ?, "
    '?, ?, ?, ?)',
    [
      id,
      transactionId,
      correctionId,
      invalidationId,
      role,
      fxOccurredAt,
      fxLocalDate,
      fxTimeZone,
      fxCreatedAt,
    ],
  );

  Future<void> entry(
    String journalId,
    int line,
    String ledgerAccountId,
    String side,
    int amount, {
    String currency = 'EGP',
  }) => sql(
    'INSERT INTO ledger_entries(book_id, journal_id, entry_id, line_number, '
    'ledger_account_id, entry_side, amount_minor, currency_code, '
    "occurred_at_utc, local_date, time_zone_id) VALUES ('b1', ?, ?, ?, ?, ?, "
    '?, ?, ?, ?, ?)',
    [
      journalId,
      '$journalId-$line',
      line,
      ledgerAccountId,
      side,
      amount,
      currency,
      fxOccurredAt,
      fxLocalDate,
      fxTimeZone,
    ],
  );

  Future<void> postJournal(String id) => sql(
    "UPDATE journals SET status = 'posted' WHERE book_id = 'b1' "
    'AND journal_id = ?',
    [id],
  );

  Future<void> postTransaction(String id) => sql(
    "UPDATE transactions SET posting_state = 'posted' WHERE book_id = 'b1' "
    'AND transaction_id = ?',
    [id],
  );

  Future<void> result(
    String namespace,
    String operationId,
    int ordinal,
    String transactionId,
  ) => sql(
    'INSERT INTO idempotency_transactions(book_id, operation_namespace, '
    "operation_id, ordinal, transaction_id) VALUES ('b1', ?, ?, ?, ?)",
    [namespace, operationId, ordinal, transactionId],
  );

  /// Receipt + draft Expense + primary Journal + 2 entries, posted, with its
  /// D-13 result row. Returns the journal id (`j_<tx>`).
  Future<String> postedExpense(
    String transactionId, {
    required String operationId,
    String from = 'cash1',
    int amount = 1000,
    bool withResult = true,
  }) async {
    await receipt('expense', operationId);
    await draftTransaction(
      transactionId,
      type: 'expense',
      operationId: operationId,
      from: from,
      amount: amount,
      category: 'food',
    );
    final journalId = 'j_$transactionId';
    await journal(journalId, transactionId);
    await entry(journalId, 0, 'la_expense', 'debit', amount);
    await entry(journalId, 1, 'la_$from', 'credit', amount);
    await postJournal(journalId);
    await postTransaction(transactionId);
    if (withResult) await result('expense', operationId, 1, transactionId);
    return journalId;
  }

  /// Account with a positive Tracking Start and its posted Opening Balance
  /// D-13 result (operation `ob_<account>`), committed in one transaction.
  Future<void> accountWithOpeningBalance(
    String id, {
    required int amount,
    String type = 'cash',
    String group = 'liquidity',
    String nature = 'asset',
  }) {
    final operationId = 'ob_$id';
    final transactionId = 't_ob_$id';
    final journalId = 'j_ob_$id';
    return db.transaction(() async {
      await insertAccountRows(id, type: type, group: group, nature: nature);
      await trackingStart(
        id,
        state: 'positive_confirmed',
        namespace: 'opening_balance',
        operationId: operationId,
        ordinal: 1,
      );
      await receipt('opening_balance', operationId);
      await draftTransaction(
        transactionId,
        type: 'initial_balance',
        namespace: 'opening_balance',
        operationId: operationId,
        amount: amount,
      );
      await sql(
        'INSERT INTO opening_balance_details(book_id, transaction_id, '
        'account_id, amount_minor, currency_code, effective_at_utc, '
        "local_date, time_zone_id) VALUES ('b1', ?, ?, ?, 'EGP', ?, ?, ?)",
        [transactionId, id, amount, fxOccurredAt, fxLocalDate, fxTimeZone],
      );
      await journal(journalId, transactionId);
      final assetSide = nature == 'asset' ? 'debit' : 'credit';
      final equitySide = nature == 'asset' ? 'credit' : 'debit';
      await entry(journalId, 0, 'la_$id', assetSide, amount);
      await entry(journalId, 1, 'la_obe', equitySide, amount);
      await postJournal(journalId);
      await postTransaction(transactionId);
      await result('opening_balance', operationId, 1, transactionId);
    });
  }

  Future<List<Map<String, Object?>>> rows(String query) async => [
    for (final row in await db.customSelect(query).get()) row.data,
  ];
}

/// Runs [body] against a fresh file-backed database with [SchemaFixture.base]
/// applied, then closes and deletes it.
Future<void> withFixture(
  Future<void> Function(SchemaFixture fx) body, {
  bool standardAccounts = true,
}) async {
  final temp = await TempWafferlyDatabase.open();
  try {
    final fx = SchemaFixture(temp.database);
    await fx.base();
    if (standardAccounts) await fx.standardAccounts();
    await body(fx);
  } finally {
    await temp.dispose();
  }
}
