import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:wafferly_drift_231_probe/prime86_successor_database.dart';

// ---------------------------------------------------------------------------
// Prime 86 successor probe: Fresh Create smoke checks + Tracking Start
// behavioural scenarios, all executed through the real Drift 2.31.0 runtime
// (NativeDatabase + generated Prime86SuccessorDatabase). Every scenario runs on
// its own fresh in-memory database (Fresh Create + reference seeds), then
// creates Principal and Book before any Account.
// ---------------------------------------------------------------------------

const bookId = 'book-1';
const principalId = 'principal-1';
const nowUtc = '2026-12-14T10:00:00Z';
const localDate = '2026-12-14';
const timeZoneId = 'Africa/Cairo';
const currency = 'EGP';
const equityLedgerId = 'la-opening-equity-egp';

// SQLite extended result codes.
const sqliteConstraintCheck = 275; // SQLITE_CONSTRAINT_CHECK
const sqliteConstraintForeignKey = 787; // SQLITE_CONSTRAINT_FOREIGNKEY
const sqliteConstraintPrimaryKey = 1555; // SQLITE_CONSTRAINT_PRIMARYKEY
const sqliteConstraintTrigger = 1811; // SQLITE_CONSTRAINT_TRIGGER (RAISE ABORT)

const financialTables = <String>[
  'financial_idempotency_receipts',
  'transactions',
  'opening_balance_details',
  'journals',
  'ledger_entries',
  'idempotency_transactions',
];

class ProbeFailure implements Exception {
  ProbeFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

void check(bool condition, String message) {
  if (!condition) throw ProbeFailure(message);
}

/// A fresh database plus the raw sqlite3 handle (used only to observe
/// autocommit state after a failed transaction; all SQL goes through Drift).
class ProbeDb {
  ProbeDb(this.db, this.raw);
  final Prime86SuccessorDatabase db;
  final sqlite.Database raw;
}

Future<ProbeDb> openFreshDb() async {
  sqlite.Database? raw;
  final executor = NativeDatabase.memory(
    setup: (rawDb) {
      raw = rawDb;
      rawDb.execute('PRAGMA foreign_keys = ON');
    },
  );
  final db = Prime86SuccessorDatabase(executor);
  // First query opens the database and executes Fresh Create + reference seeds.
  await db.customSelect('SELECT 1 AS value').getSingle();
  return ProbeDb(db, raw!);
}

// ---------------------------------------------------------------------------
// Insert helpers (each must be called inside a db.transaction body unless
// stated otherwise). Order follows the schema's FKs and triggers:
//   ledger_accounts -> accounts (trigger account_ledger_currency_insert)
//   accounts -> tracking_starts (immediate FK tracking_starts -> accounts)
//   accounts -> tracking_starts reverse FK is DEFERRED (checked at COMMIT)
//   tracking_starts -> idempotency_transactions FK is DEFERRED
// ---------------------------------------------------------------------------

Future<void> createPrincipalAndBook(Prime86SuccessorDatabase db) async {
  await db.transaction(() async {
    await db.customStatement(
      'INSERT INTO principals(principal_id, created_at_utc) VALUES (?, ?)',
      [principalId, nowUtc],
    );
    await db.customStatement(
      'INSERT INTO books(book_id, owner_principal_id, name, base_currency_code, '
      'time_zone_id, created_at_utc) VALUES (?, ?, ?, ?, ?, ?)',
      [bookId, principalId, 'Probe Book', currency, timeZoneId, nowUtc],
    );
  });
}

Future<void> insertLedgerAccountAndAccount(
  Prime86SuccessorDatabase db, {
  required String accountId,
  required String ledgerAccountId,
  String groupCode = 'liquidity',
  String typeCode = 'cash',
  String natureCode = 'asset',
}) async {
  // User Ledger Accounts use the shared chart account matching the nature
  // (trigger ledger_account_mapping_nature_insert).
  final chartAccountId =
      natureCode == 'liability' ? 'account_liability' : 'account_asset';
  await db.customStatement(
    'INSERT INTO ledger_accounts(book_id, ledger_account_id, chart_account_id, '
    'currency_code, linked_account_id, linked_account_nature) '
    'VALUES (?, ?, ?, ?, ?, ?)',
    [bookId, ledgerAccountId, chartAccountId, currency, accountId, natureCode],
  );
  await db.customStatement(
    'INSERT INTO accounts(book_id, account_id, name, group_code, type_code, '
    'nature_code, currency_code, account_origin, system_key, ledger_account_id, '
    'lifecycle_state, archived_at_utc, created_at_utc) '
    "VALUES (?, ?, ?, ?, ?, ?, ?, 'user', NULL, ?, 'active', NULL, ?)",
    [
      bookId,
      accountId,
      '$typeCode $accountId',
      groupCode,
      typeCode,
      natureCode,
      currency,
      ledgerAccountId,
      nowUtc,
    ],
  );
}

Future<void> insertEquityLedgerAccount(Prime86SuccessorDatabase db) async {
  await db.customStatement(
    'INSERT INTO ledger_accounts(book_id, ledger_account_id, chart_account_id, '
    'currency_code, linked_account_id, linked_account_nature) '
    "VALUES (?, ?, 'opening_balance_equity', ?, NULL, NULL)",
    [bookId, equityLedgerId, currency],
  );
}

Future<void> insertTrackingStart(
  Prime86SuccessorDatabase db, {
  required String accountId,
  required String state,
  String? namespace,
  String? operationId,
  int? ordinal,
  String startedAt = nowUtc,
}) async {
  await db.customStatement(
    'INSERT INTO tracking_starts(book_id, account_id, tracking_started_at_utc, '
    'local_date, time_zone_id, opening_state_code, provenance_type, '
    'provenance_reference, opening_balance_operation_namespace, '
    'opening_balance_operation_id, opening_balance_result_ordinal, '
    'created_at_utc) VALUES (?, ?, ?, ?, ?, ?, ?, NULL, ?, ?, ?, ?)',
    [
      bookId,
      accountId,
      startedAt,
      localDate,
      timeZoneId,
      state,
      'user_entry',
      namespace,
      operationId,
      ordinal,
      startedAt,
    ],
  );
}

/// Receipt -> initial_balance Transaction (draft) -> Opening Balance Details
/// -> primary Journal (draft) + 2 Ledger Entries -> post Journal -> post
/// Transaction. Does NOT insert the D-13 result link.
/// Asset Account: Debit the Account / Credit Opening Balance Equity.
/// Liability Account ([liability] = true): Debit Opening Balance Equity /
/// Credit the Account.
Future<void> insertPostedOpeningBalance(
  Prime86SuccessorDatabase db, {
  required String accountId,
  required String userLedgerAccountId,
  required String operationId,
  required String transactionId,
  required String journalId,
  required int amountMinor,
  bool liability = false,
}) async {
  final debitLedgerId = liability ? equityLedgerId : userLedgerAccountId;
  final creditLedgerId = liability ? userLedgerAccountId : equityLedgerId;
  await db.customStatement(
    'INSERT INTO financial_idempotency_receipts(book_id, operation_namespace, '
    'operation_id, fingerprint_version, request_fingerprint, '
    'initiated_by_principal_id, result_version, created_at_utc) '
    "VALUES (?, 'opening_balance', ?, 1, ?, ?, 1, ?)",
    [bookId, operationId, 'fp-$operationId', principalId, nowUtc],
  );
  await db.customStatement(
    'INSERT INTO transactions(book_id, transaction_id, operation_namespace, '
    'operation_id, transaction_type, source_code, from_account_id, '
    'to_account_id, amount_minor, currency_code, initiated_by_principal_id, '
    'occurred_at_utc, local_date, time_zone_id, created_at_utc, posting_state) '
    "VALUES (?, ?, 'opening_balance', ?, 'initial_balance', 'tracking_start', "
    "NULL, NULL, ?, ?, ?, ?, ?, ?, ?, 'draft')",
    [
      bookId,
      transactionId,
      operationId,
      amountMinor,
      currency,
      principalId,
      nowUtc,
      localDate,
      timeZoneId,
      nowUtc,
    ],
  );
  await db.customStatement(
    'INSERT INTO opening_balance_details(book_id, transaction_id, account_id, '
    'amount_minor, currency_code, effective_at_utc, local_date, time_zone_id) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [
      bookId,
      transactionId,
      accountId,
      amountMinor,
      currency,
      nowUtc,
      localDate,
      timeZoneId,
    ],
  );
  await db.customStatement(
    'INSERT INTO journals(book_id, journal_id, transaction_id, correction_id, '
    'invalidation_id, journal_role, status, occurred_at_utc, local_date, '
    "time_zone_id, created_at_utc) VALUES (?, ?, ?, NULL, NULL, 'primary', "
    "'draft', ?, ?, ?, ?)",
    [bookId, journalId, transactionId, nowUtc, localDate, timeZoneId, nowUtc],
  );
  await db.customStatement(
    'INSERT INTO ledger_entries(book_id, journal_id, entry_id, line_number, '
    'ledger_account_id, entry_side, amount_minor, currency_code, '
    "occurred_at_utc, local_date, time_zone_id) VALUES (?, ?, ?, 0, ?, 'debit', "
    '?, ?, ?, ?, ?)',
    [
      bookId,
      journalId,
      '$journalId-e0',
      debitLedgerId,
      amountMinor,
      currency,
      nowUtc,
      localDate,
      timeZoneId,
    ],
  );
  await db.customStatement(
    'INSERT INTO ledger_entries(book_id, journal_id, entry_id, line_number, '
    'ledger_account_id, entry_side, amount_minor, currency_code, '
    "occurred_at_utc, local_date, time_zone_id) VALUES (?, ?, ?, 1, ?, "
    "'credit', ?, ?, ?, ?, ?)",
    [
      bookId,
      journalId,
      '$journalId-e1',
      creditLedgerId,
      amountMinor,
      currency,
      nowUtc,
      localDate,
      timeZoneId,
    ],
  );
  await db.customStatement(
    "UPDATE journals SET status='posted' WHERE book_id=? AND journal_id=?",
    [bookId, journalId],
  );
  await db.customStatement(
    "UPDATE transactions SET posting_state='posted' "
    'WHERE book_id=? AND transaction_id=?',
    [bookId, transactionId],
  );
}

Future<void> insertResultLink(
  Prime86SuccessorDatabase db, {
  required String operationId,
  required String transactionId,
}) async {
  await db.customStatement(
    'INSERT INTO idempotency_transactions(book_id, operation_namespace, '
    "operation_id, ordinal, transaction_id) VALUES (?, 'opening_balance', ?, 1, ?)",
    [bookId, operationId, transactionId],
  );
}

// ---------------------------------------------------------------------------
// Manual Expense helpers (First Slice).
// ---------------------------------------------------------------------------

// Closed D-13 operation_namespace for First Slice Expense.
const expenseNamespace = 'expense';
const expenseLedgerId = 'la-expense-egp';

/// The Book's single Expense Ledger Account for the currency
/// (uq_expense_ledger_account_per_book_currency).
Future<void> insertExpenseLedgerAccount(Prime86SuccessorDatabase db) async {
  await db.customStatement(
    'INSERT INTO ledger_accounts(book_id, ledger_account_id, chart_account_id, '
    'currency_code, linked_account_id, linked_account_nature) '
    "VALUES (?, ?, 'expense', ?, NULL, NULL)",
    [bookId, expenseLedgerId, currency],
  );
}

Future<void> insertUserCategory(
    Prime86SuccessorDatabase db, String categoryId) async {
  await db.customStatement(
    'INSERT INTO categories(book_id, category_id, name, category_origin, '
    'system_key, lifecycle_state, archived_at_utc, created_at_utc) '
    "VALUES (?, ?, 'Groceries', 'user', NULL, 'active', NULL, ?)",
    [bookId, categoryId, nowUtc],
  );
}

Future<void> insertUncategorizedCategory(
    Prime86SuccessorDatabase db, String categoryId) async {
  await db.customStatement(
    'INSERT INTO categories(book_id, category_id, name, category_origin, '
    'system_key, lifecycle_state, archived_at_utc, created_at_utc) '
    "VALUES (?, ?, 'Uncategorized', 'system', 'uncategorized', 'active', NULL, ?)",
    [bookId, categoryId, nowUtc],
  );
}

Future<void> insertReceipt(
  Prime86SuccessorDatabase db, {
  required String namespace,
  required String operationId,
}) async {
  await db.customStatement(
    'INSERT INTO financial_idempotency_receipts(book_id, operation_namespace, '
    'operation_id, fingerprint_version, request_fingerprint, '
    'initiated_by_principal_id, result_version, created_at_utc) '
    'VALUES (?, ?, ?, 1, ?, ?, 1, ?)',
    [bookId, namespace, operationId, 'fp-$operationId', principalId, nowUtc],
  );
}

Future<void> insertDraftExpenseTransaction(
  Prime86SuccessorDatabase db, {
  required String transactionId,
  required String operationId,
  required String fromAccountId,
  required String categoryId,
  required int amountMinor,
}) async {
  await db.customStatement(
    'INSERT INTO transactions(book_id, transaction_id, operation_namespace, '
    'operation_id, transaction_type, source_code, from_account_id, '
    'to_account_id, amount_minor, currency_code, category_id, subcategory_id, '
    'initiated_by_principal_id, occurred_at_utc, local_date, time_zone_id, '
    "created_at_utc, posting_state) VALUES (?, ?, ?, ?, 'expense', 'manual', "
    "?, NULL, ?, ?, ?, NULL, ?, ?, ?, ?, ?, 'draft')",
    [
      bookId,
      transactionId,
      expenseNamespace,
      operationId,
      fromAccountId,
      amountMinor,
      currency,
      categoryId,
      principalId,
      nowUtc,
      localDate,
      timeZoneId,
      nowUtc,
    ],
  );
}

Future<void> insertDraftPrimaryJournal(
  Prime86SuccessorDatabase db, {
  required String journalId,
  required String transactionId,
}) async {
  await db.customStatement(
    'INSERT INTO journals(book_id, journal_id, transaction_id, correction_id, '
    'invalidation_id, journal_role, status, occurred_at_utc, local_date, '
    "time_zone_id, created_at_utc) VALUES (?, ?, ?, NULL, NULL, 'primary', "
    "'draft', ?, ?, ?, ?)",
    [bookId, journalId, transactionId, nowUtc, localDate, timeZoneId, nowUtc],
  );
}

Future<void> insertLedgerEntry(
  Prime86SuccessorDatabase db, {
  required String journalId,
  required int lineNumber,
  required String ledgerAccountId,
  required String side,
  required int amountMinor,
}) async {
  await db.customStatement(
    'INSERT INTO ledger_entries(book_id, journal_id, entry_id, line_number, '
    'ledger_account_id, entry_side, amount_minor, currency_code, '
    'occurred_at_utc, local_date, time_zone_id) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    [
      bookId,
      journalId,
      '$journalId-e$lineNumber',
      lineNumber,
      ledgerAccountId,
      side,
      amountMinor,
      currency,
      nowUtc,
      localDate,
      timeZoneId,
    ],
  );
}

Future<void> postJournalThenTransaction(
  Prime86SuccessorDatabase db, {
  required String journalId,
  required String transactionId,
}) async {
  await db.customStatement(
    "UPDATE journals SET status='posted' WHERE book_id=? AND journal_id=?",
    [bookId, journalId],
  );
  await db.customStatement(
    "UPDATE transactions SET posting_state='posted' "
    'WHERE book_id=? AND transaction_id=?',
    [bookId, transactionId],
  );
}

Future<void> insertExpenseResultLink(
  Prime86SuccessorDatabase db, {
  required String operationId,
  required String transactionId,
  int ordinal = 1,
}) async {
  await db.customStatement(
    'INSERT INTO idempotency_transactions(book_id, operation_namespace, '
    'operation_id, ordinal, transaction_id) VALUES (?, ?, ?, ?, ?)',
    [bookId, expenseNamespace, operationId, ordinal, transactionId],
  );
}

/// Cash Account (+ its Ledger Account) + non-financial Tracking Start
/// (not_entered: no opening amount) + Expense Ledger Account + Category.
Future<void> insertExpenseSetup(
  Prime86SuccessorDatabase db, {
  required String accountId,
  required String ledgerAccountId,
  required String categoryId,
  bool uncategorized = false,
  String groupCode = 'liquidity',
  String typeCode = 'cash',
}) async {
  await insertLedgerAccountAndAccount(db,
      accountId: accountId,
      ledgerAccountId: ledgerAccountId,
      groupCode: groupCode,
      typeCode: typeCode);
  await insertTrackingStart(db, accountId: accountId, state: 'not_entered');
  await insertExpenseLedgerAccount(db);
  if (uncategorized) {
    await insertUncategorizedCategory(db, categoryId);
  } else {
    await insertUserCategory(db, categoryId);
  }
}

/// Receipt -> draft Expense Transaction -> draft Journal -> Debit Expense /
/// Credit source Account -> post Journal -> post Transaction.
Future<void> insertPostedExpense(
  Prime86SuccessorDatabase db, {
  required String accountId,
  required String accountLedgerId,
  required String categoryId,
  required String operationId,
  required String transactionId,
  required String journalId,
  required int amountMinor,
}) async {
  await insertReceipt(db, namespace: expenseNamespace, operationId: operationId);
  await insertDraftExpenseTransaction(db,
      transactionId: transactionId,
      operationId: operationId,
      fromAccountId: accountId,
      categoryId: categoryId,
      amountMinor: amountMinor);
  await insertDraftPrimaryJournal(db,
      journalId: journalId, transactionId: transactionId);
  await insertLedgerEntry(db,
      journalId: journalId,
      lineNumber: 0,
      ledgerAccountId: expenseLedgerId,
      side: 'debit',
      amountMinor: amountMinor);
  await insertLedgerEntry(db,
      journalId: journalId,
      lineNumber: 1,
      ledgerAccountId: accountLedgerId,
      side: 'credit',
      amountMinor: amountMinor);
  await postJournalThenTransaction(db,
      journalId: journalId, transactionId: transactionId);
}

// ---------------------------------------------------------------------------
// Inspection helpers.
// ---------------------------------------------------------------------------

Future<int> countRows(Prime86SuccessorDatabase db, String table) async {
  final row =
      await db.customSelect('SELECT COUNT(*) AS n FROM "$table"').getSingle();
  return row.read<int>('n');
}

Future<Map<String, int>> allTableCounts(Prime86SuccessorDatabase db) async {
  final tables = await db.customSelect(
    "SELECT name FROM sqlite_master WHERE type='table' "
    "AND name NOT LIKE 'sqlite_%' ORDER BY name",
  ).get();
  final result = <String, int>{};
  for (final t in tables) {
    final name = t.read<String>('name');
    result[name] = await countRows(db, name);
  }
  return result;
}

Future<List<String>> foreignKeyViolations(Prime86SuccessorDatabase db) async {
  final rows = await db.customSelect('PRAGMA foreign_key_check').get();
  return rows
      .map((r) => '${r.data['table']}->${r.data['parent']}')
      .toList();
}

Future<void> expectFinancialTablesEmpty(Prime86SuccessorDatabase db) async {
  for (final table in financialTables) {
    final n = await countRows(db, table);
    check(n == 0, '$table should have 0 rows, found $n');
  }
}

Future<void> expectNoPartialRows(
  ProbeDb p,
  Map<String, int> before,
) async {
  check(p.raw.autocommit, 'connection left inside an open transaction');
  final after = await allTableCounts(p.db);
  for (final entry in before.entries) {
    check(after[entry.key] == entry.value,
        'partial rows remain in ${entry.key}: before=${entry.value} after=${after[entry.key]}');
  }
  final fk = await foreignKeyViolations(p.db);
  check(fk.isEmpty, 'foreign_key_check not clean after rollback: $fk');
}

/// Runs [body] inside db.transaction and requires that it fails with a
/// specific SQLite error. If [atCommit] is true the body must complete and the
/// failure must come from COMMIT (deferred constraint); otherwise the failure
/// must be raised by a statement inside the body.
Future<String> expectTransactionFailure(
  Prime86SuccessorDatabase db, {
  required Future<void> Function() body,
  required bool atCommit,
  required int extendedCode,
  required String messageContains,
  String? failingStatementContains,
}) async {
  var bodyCompleted = false;
  try {
    await db.transaction(() async {
      await body();
      bodyCompleted = true;
    });
  } on sqlite.SqliteException catch (e) {
    check(e.extendedResultCode == extendedCode,
        'wrong error code ${e.extendedResultCode} (expected $extendedCode): ${e.message}');
    check(e.message.contains(messageContains),
        'wrong error message "${e.message}" (expected to contain "$messageContains")');
    if (atCommit) {
      check(bodyCompleted,
          'expected deferred failure at COMMIT but a body statement failed: ${e.message}');
      check((e.causingStatement ?? '').toUpperCase().contains('COMMIT'),
          'deferred failure not raised by COMMIT (statement: ${e.causingStatement})');
    } else {
      check(!bodyCompleted,
          'expected immediate statement failure but body completed: ${e.message}');
    }
    if (failingStatementContains != null) {
      final stmt = (e.causingStatement ?? '').replaceAll(RegExp(r'\s+'), ' ');
      check(stmt.contains(failingStatementContains),
          'failure raised by unexpected statement: "$stmt" '
          '(expected "$failingStatementContains")');
    }
    return 'code=${e.extendedResultCode} message="${e.message}"'
        '${atCommit ? ' at ${e.causingStatement}' : ''}';
  } catch (e) {
    throw ProbeFailure('failed with unexpected error type ${e.runtimeType}: $e');
  }
  throw ProbeFailure('transaction unexpectedly committed');
}

// ---------------------------------------------------------------------------
// Scenario 0: original Fresh Create smoke checks (kept unchanged in substance).
// ---------------------------------------------------------------------------

Future<void> scenarioFreshCreate(ProbeDb p) async {
  final db = p.db;
  final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
  check(fk.read<int>('foreign_keys') == 1, 'Foreign key enforcement is disabled');
  print('  PASS: foreign_keys=ON');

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
    check(counts[entry.key] == entry.value,
        'Unexpected ${entry.key} count: ${counts[entry.key]} (expected ${entry.value}); all=$counts');
  }
  print('  PASS: successor object counts = $counts');

  final currencyCount = await countRows(db, 'currencies');
  final chartCount = await countRows(db, 'chart_accounts');
  check(currencyCount == 6 && chartCount == 7,
      'Reference seed mismatch: currencies=$currencyCount chart_accounts=$chartCount');
  print('  PASS: reference seeds currencies=6 chart_accounts=7');

  final trackingColumns =
      await db.customSelect('PRAGMA table_info(tracking_starts)').get();
  final columnNames =
      trackingColumns.map((row) => row.read<String>('name')).toSet();
  check(
      !columnNames.contains('amount_minor') &&
          !columnNames.contains('opening_amount') &&
          !columnNames.contains('balance_minor'),
      'Tracking Start must not contain a numeric amount/balance column');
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
    check(columnNames.contains(required), 'Tracking Start missing column: $required');
  }
  print('  PASS: Tracking Start is categorical; no duplicated amount/balance column');

  final fkViolations = await foreignKeyViolations(db);
  check(fkViolations.isEmpty, 'Foreign-key violations: $fkViolations');
  print('  PASS: PRAGMA foreign_key_check clean after Fresh Create and seeds');
}

// ---------------------------------------------------------------------------
// Scenarios 1-2: non-positive Tracking Start creates no financial rows.
// ---------------------------------------------------------------------------

Future<void> scenarioNonPositive(ProbeDb p, String state) async {
  final db = p.db;
  await db.transaction(() async {
    await insertLedgerAccountAndAccount(db,
        accountId: 'acc-1', ledgerAccountId: 'la-acc-1');
    await insertTrackingStart(db, accountId: 'acc-1', state: state);
  });
  check(await countRows(db, 'accounts') == 1, 'Account not committed');
  final ts = await db
      .customSelect('SELECT * FROM tracking_starts WHERE book_id=? AND account_id=?',
          variables: [Variable(bookId), Variable('acc-1')])
      .getSingle();
  check(ts.data['opening_state_code'] == state,
      'Tracking Start state is ${ts.data['opening_state_code']}');
  check(
      ts.data['opening_balance_operation_namespace'] == null &&
          ts.data['opening_balance_operation_id'] == null &&
          ts.data['opening_balance_result_ordinal'] == null,
      'non-positive Tracking Start must not reference an operation');
  await expectFinancialTablesEmpty(db);
  final fk = await foreignKeyViolations(db);
  check(fk.isEmpty, 'foreign_key_check not clean: $fk');
  print('  committed: 1 Account + 1 Tracking Start ($state); '
      '0 rows in ${financialTables.join(', ')}');
}

// ---------------------------------------------------------------------------
// Scenario 3: Account without Tracking Start fails at COMMIT (deferred FK).
// ---------------------------------------------------------------------------

Future<void> scenarioAccountWithoutTrackingStart(ProbeDb p) async {
  final db = p.db;
  final before = await allTableCounts(db);
  List<String> pendingViolations = const [];
  final detail = await expectTransactionFailure(
    db,
    atCommit: true,
    extendedCode: sqliteConstraintForeignKey,
    messageContains: 'FOREIGN KEY constraint failed',
    body: () async {
      await insertLedgerAccountAndAccount(db,
          accountId: 'acc-1', ledgerAccountId: 'la-acc-1');
      pendingViolations = await foreignKeyViolations(db);
    },
  );
  check(
      pendingViolations.length == 1 &&
          pendingViolations.single == 'accounts->tracking_starts',
      'pending deferred violation should be exactly accounts->tracking_starts, got $pendingViolations');
  print('  pending deferred FK before COMMIT: $pendingViolations');
  print('  rejected: $detail');
  await expectNoPartialRows(p, before);
  print('  no partial rows remain; connection back in autocommit');
}

// ---------------------------------------------------------------------------
// Scenario 4: duplicate Tracking Start is rejected by the Primary Key.
// ---------------------------------------------------------------------------

Future<void> scenarioDuplicateTrackingStart(ProbeDb p) async {
  final db = p.db;
  await db.transaction(() async {
    await insertLedgerAccountAndAccount(db,
        accountId: 'acc-1', ledgerAccountId: 'la-acc-1');
    await insertTrackingStart(db, accountId: 'acc-1', state: 'not_entered');
  });
  Future<Map<String, Object?>> snapshot() async => (await db
          .customSelect(
              'SELECT * FROM tracking_starts WHERE book_id=? AND account_id=?',
              variables: [Variable(bookId), Variable('acc-1')])
          .getSingle())
      .data;
  final original = await snapshot();
  final before = await allTableCounts(db);
  print('  first Tracking Start committed in its own transaction');

  final detail = await expectTransactionFailure(
    db,
    atCommit: false,
    extendedCode: sqliteConstraintPrimaryKey,
    messageContains:
        'UNIQUE constraint failed: tracking_starts.book_id, tracking_starts.account_id',
    body: () async {
      await insertTrackingStart(db,
          accountId: 'acc-1',
          state: 'zero_confirmed',
          startedAt: '2026-12-14T11:00:00Z');
    },
  );
  print('  second attempt rejected: $detail');
  await expectNoPartialRows(p, before);
  final after = await snapshot();
  check(after.toString() == original.toString(),
      'original Tracking Start changed: before=$original after=$after');
  print('  original Tracking Start unchanged: $after');
}

// ---------------------------------------------------------------------------
// Scenario 5: full positive path in one transaction.
// ---------------------------------------------------------------------------

Future<void> scenarioPositiveFullPath(ProbeDb p) async {
  final db = p.db;
  const amount = 150000; // 1,500.00 EGP
  const opId = 'op-ob-1';
  const txId = 'tx-ob-1';
  const journalId = 'j-ob-1';

  await db.transaction(() async {
    await insertLedgerAccountAndAccount(db,
        accountId: 'acc-1', ledgerAccountId: 'la-acc-1');
    await insertEquityLedgerAccount(db);
    await insertPostedOpeningBalance(db,
        accountId: 'acc-1',
        userLedgerAccountId: 'la-acc-1',
        operationId: opId,
        transactionId: txId,
        journalId: journalId,
        amountMinor: amount);
    await insertTrackingStart(db,
        accountId: 'acc-1',
        state: 'positive_confirmed',
        namespace: 'opening_balance',
        operationId: opId,
        ordinal: 1);
    await insertResultLink(db, operationId: opId, transactionId: txId);
  });
  print('  committed: Ledger Account, Account, Receipt, initial_balance '
      'Transaction, Opening Balance Details, Journal + 2 Ledger Entries, '
      'positive Tracking Start, D-13 result');

  // Balance and direction.
  final entries = await db.customSelect('''
    SELECT e.entry_side, e.amount_minor, e.currency_code, la.chart_account_id,
           la.linked_account_id
    FROM ledger_entries e
    JOIN ledger_accounts la
      ON la.book_id=e.book_id AND la.ledger_account_id=e.ledger_account_id
    WHERE e.book_id=? AND e.journal_id=? ORDER BY e.line_number
  ''', variables: [Variable(bookId), Variable(journalId)]).get();
  check(entries.length == 2, 'expected 2 Ledger Entries, got ${entries.length}');
  var debit = 0, credit = 0;
  for (final e in entries) {
    final amt = e.read<int>('amount_minor');
    if (e.read<String>('entry_side') == 'debit') {
      debit += amt;
    } else {
      credit += amt;
    }
  }
  check(debit == credit && debit == amount,
      'Journal not balanced: debit=$debit credit=$credit amount=$amount');
  final debitRow =
      entries.firstWhere((e) => e.read<String>('entry_side') == 'debit');
  final creditRow =
      entries.firstWhere((e) => e.read<String>('entry_side') == 'credit');
  check(
      debitRow.read<String>('chart_account_id') == 'account_asset' &&
          debitRow.data['linked_account_id'] == 'acc-1',
      'Debit must hit the Account asset Ledger Account');
  check(creditRow.read<String>('chart_account_id') == 'opening_balance_equity',
      'Credit must hit Opening Balance Equity');
  print('  Journal balanced: debit=$debit credit=$credit; '
      'Debit account_asset(acc-1) / Credit opening_balance_equity');

  final postedState = await db.customSelect(
    'SELECT j.status, t.posting_state FROM journals j JOIN transactions t '
    'ON t.book_id=j.book_id AND t.transaction_id=j.transaction_id '
    'WHERE j.book_id=? AND j.journal_id=?',
    variables: [Variable(bookId), Variable(journalId)],
  ).getSingle();
  check(
      postedState.data['status'] == 'posted' &&
          postedState.data['posting_state'] == 'posted',
      'Journal/Transaction not posted: ${postedState.data}');
  final postedView = await countRows(db, 'posted_ledger_entries');
  check(postedView == 2, 'posted_ledger_entries should show 2 rows, got $postedView');
  print('  Journal and Transaction posted; posted_ledger_entries=2');

  // Amount lives in opening_balance_details only.
  final details = await db.customSelect(
    'SELECT account_id, amount_minor, currency_code FROM opening_balance_details '
    'WHERE book_id=? AND transaction_id=?',
    variables: [Variable(bookId), Variable(txId)],
  ).getSingle();
  check(
      details.data['account_id'] == 'acc-1' &&
          details.data['amount_minor'] == amount &&
          details.data['currency_code'] == currency,
      'Opening Balance Details mismatch: ${details.data}');
  final ts = await db.customSelect(
    'SELECT * FROM tracking_starts WHERE book_id=? AND account_id=?',
    variables: [Variable(bookId), Variable('acc-1')],
  ).getSingle();
  final tsAmountLike = ts.data.entries
      .where((e) => e.value == amount || e.value == '$amount')
      .map((e) => e.key)
      .toList();
  check(tsAmountLike.isEmpty,
      'Tracking Start carries the amount in columns $tsAmountLike');
  print('  amount $amount stored in opening_balance_details; '
      'Tracking Start has no amount value');

  // References.
  check(
      ts.data['opening_state_code'] == 'positive_confirmed' &&
          ts.data['opening_balance_operation_namespace'] == 'opening_balance' &&
          ts.data['opening_balance_operation_id'] == opId &&
          ts.data['opening_balance_result_ordinal'] == 1,
      'Tracking Start reference mismatch: ${ts.data}');
  final link = await db.customSelect('''
    SELECT r.transaction_id, t.operation_namespace, t.operation_id,
           t.transaction_type, rc.initiated_by_principal_id
    FROM idempotency_transactions r
    JOIN transactions t ON t.book_id=r.book_id AND t.transaction_id=r.transaction_id
    JOIN financial_idempotency_receipts rc
      ON rc.book_id=r.book_id AND rc.operation_namespace=r.operation_namespace
     AND rc.operation_id=r.operation_id
    WHERE r.book_id=? AND r.operation_namespace=? AND r.operation_id=? AND r.ordinal=?
  ''', variables: [
    Variable(bookId),
    Variable(ts.data['opening_balance_operation_namespace']),
    Variable(ts.data['opening_balance_operation_id']),
    Variable(ts.data['opening_balance_result_ordinal']),
  ]).getSingle();
  check(
      link.data['transaction_id'] == txId &&
          link.data['operation_namespace'] == 'opening_balance' &&
          link.data['operation_id'] == opId &&
          link.data['transaction_type'] == 'initial_balance' &&
          link.data['initiated_by_principal_id'] == principalId,
      'D-13 reference chain mismatch: ${link.data}');
  print('  Tracking Start -> D-13 result -> $txId (initial_balance) -> '
      'Receipt (opening_balance/$opId, $principalId) verified');

  final fk = await foreignKeyViolations(db);
  check(fk.isEmpty, 'foreign_key_check not clean: $fk');
  print('  PRAGMA foreign_key_check clean');
}

// ---------------------------------------------------------------------------
// Scenario 6: positive Tracking Start pointing at a missing operation.
// ---------------------------------------------------------------------------

Future<void> scenarioPositiveMissingOperation(ProbeDb p) async {
  final db = p.db;
  final before = await allTableCounts(db);
  List<String> pendingViolations = const [];
  final detail = await expectTransactionFailure(
    db,
    atCommit: true,
    extendedCode: sqliteConstraintForeignKey,
    messageContains: 'FOREIGN KEY constraint failed',
    body: () async {
      await insertLedgerAccountAndAccount(db,
          accountId: 'acc-1', ledgerAccountId: 'la-acc-1');
      await insertTrackingStart(db,
          accountId: 'acc-1',
          state: 'positive_confirmed',
          namespace: 'opening_balance',
          operationId: 'op-does-not-exist',
          ordinal: 1);
      pendingViolations = await foreignKeyViolations(db);
    },
  );
  check(
      pendingViolations.length == 1 &&
          pendingViolations.single == 'tracking_starts->idempotency_transactions',
      'pending deferred violation should be exactly '
      'tracking_starts->idempotency_transactions, got $pendingViolations');
  print('  pending deferred FK before COMMIT: $pendingViolations');
  print('  rejected: $detail');
  await expectNoPartialRows(p, before);
  print('  no partial rows remain; connection back in autocommit');
}

// ---------------------------------------------------------------------------
// Scenario 7a: Opening Balance result without a matching positive Tracking Start.
// ---------------------------------------------------------------------------

const resultGuardMessage =
    'Opening Balance D-13 result must match its positive Tracking Start and Account';
const positiveGuardMessage =
    'positive Tracking Start must reference its Account posted Opening Balance D-13 result';

Future<void> scenarioResultWithoutPositiveTrackingStart(ProbeDb p) async {
  final db = p.db;
  final before = await allTableCounts(db);
  final detail = await expectTransactionFailure(
    db,
    atCommit: false,
    extendedCode: sqliteConstraintTrigger,
    messageContains: resultGuardMessage,
    body: () async {
      await insertLedgerAccountAndAccount(db,
          accountId: 'acc-1', ledgerAccountId: 'la-acc-1');
      await insertEquityLedgerAccount(db);
      // Account has a Tracking Start, but it is not positive_confirmed.
      await insertTrackingStart(db, accountId: 'acc-1', state: 'not_entered');
      await insertPostedOpeningBalance(db,
          accountId: 'acc-1',
          userLedgerAccountId: 'la-acc-1',
          operationId: 'op-ob-1',
          transactionId: 'tx-ob-1',
          journalId: 'j-ob-1',
          amountMinor: 50000);
      await insertResultLink(db, operationId: 'op-ob-1', transactionId: 'tx-ob-1');
    },
  );
  print('  rejected (idempotency_opening_balance_tracking_start_guard): $detail');
  await expectNoPartialRows(p, before);
  print('  no partial rows remain; connection back in autocommit');
}

// ---------------------------------------------------------------------------
// Scenario 7b: financial result belongs to a different Account than the
// Tracking Start that references it.
// ---------------------------------------------------------------------------

Future<void> scenarioResultForDifferentAccount(ProbeDb p) async {
  final db = p.db;
  final before = await allTableCounts(db);
  final detail = await expectTransactionFailure(
    db,
    atCommit: false,
    extendedCode: sqliteConstraintTrigger,
    messageContains: resultGuardMessage,
    body: () async {
      await insertLedgerAccountAndAccount(db,
          accountId: 'acc-a', ledgerAccountId: 'la-acc-a');
      await insertLedgerAccountAndAccount(db,
          accountId: 'acc-b', ledgerAccountId: 'la-acc-b');
      await insertEquityLedgerAccount(db);
      await insertTrackingStart(db, accountId: 'acc-a', state: 'not_entered');
      // Account B claims the operation whose Opening Balance belongs to A.
      await insertTrackingStart(db,
          accountId: 'acc-b',
          state: 'positive_confirmed',
          namespace: 'opening_balance',
          operationId: 'op-ob-a',
          ordinal: 1);
      await insertPostedOpeningBalance(db,
          accountId: 'acc-a',
          userLedgerAccountId: 'la-acc-a',
          operationId: 'op-ob-a',
          transactionId: 'tx-ob-a',
          journalId: 'j-ob-a',
          amountMinor: 70000);
      await insertResultLink(db, operationId: 'op-ob-a', transactionId: 'tx-ob-a');
    },
  );
  print('  result-first direction rejected '
      '(idempotency_opening_balance_tracking_start_guard): $detail');
  await expectNoPartialRows(p, before);
  print('  no partial rows remain; connection back in autocommit');
}

/// Reverse direction of 7b: a valid positive path for Account A is committed
/// first, then Account B's positive Tracking Start tries to reuse A's result.
Future<void> scenarioTrackingStartForDifferentAccount(ProbeDb p) async {
  final db = p.db;
  await db.transaction(() async {
    await insertLedgerAccountAndAccount(db,
        accountId: 'acc-a', ledgerAccountId: 'la-acc-a');
    await insertEquityLedgerAccount(db);
    await insertPostedOpeningBalance(db,
        accountId: 'acc-a',
        userLedgerAccountId: 'la-acc-a',
        operationId: 'op-ob-a',
        transactionId: 'tx-ob-a',
        journalId: 'j-ob-a',
        amountMinor: 70000);
    await insertTrackingStart(db,
        accountId: 'acc-a',
        state: 'positive_confirmed',
        namespace: 'opening_balance',
        operationId: 'op-ob-a',
        ordinal: 1);
    await insertResultLink(db, operationId: 'op-ob-a', transactionId: 'tx-ob-a');
  });
  print('  valid positive path for acc-a committed first');
  final before = await allTableCounts(db);
  final detail = await expectTransactionFailure(
    db,
    atCommit: false,
    extendedCode: sqliteConstraintTrigger,
    messageContains: positiveGuardMessage,
    body: () async {
      await insertLedgerAccountAndAccount(db,
          accountId: 'acc-b', ledgerAccountId: 'la-acc-b');
      await insertTrackingStart(db,
          accountId: 'acc-b',
          state: 'positive_confirmed',
          namespace: 'opening_balance',
          operationId: 'op-ob-a',
          ordinal: 1);
    },
  );
  print('  Tracking-Start-first direction rejected '
      '(tracking_start_positive_result_guard_insert): $detail');
  await expectNoPartialRows(p, before);
  print('  acc-a data unchanged; no acc-b rows remain');
}

// ---------------------------------------------------------------------------
// Scenarios 8-9: CHECK constraint on tracking_starts.
// ---------------------------------------------------------------------------

Future<void> scenarioCheckRejection(
  ProbeDb p, {
  required String state,
  String? namespace,
  String? operationId,
  int? ordinal,
}) async {
  final db = p.db;
  final before = await allTableCounts(db);
  final detail = await expectTransactionFailure(
    db,
    atCommit: false,
    extendedCode: sqliteConstraintCheck,
    // The failing CHECK is the table-level opening-state/reference CHECK
    // (Drift normalizes the SQL text, e.g. spaces around '=').
    messageContains: "CHECK constraint failed: (opening_state_code = "
        "'positive_confirmed' AND opening_balance_operation_namespace = "
        "'opening_balance'",
    body: () async {
      await insertLedgerAccountAndAccount(db,
          accountId: 'acc-1', ledgerAccountId: 'la-acc-1');
      await insertTrackingStart(db,
          accountId: 'acc-1',
          state: state,
          namespace: namespace,
          operationId: operationId,
          ordinal: ordinal);
    },
  );
  print('  rejected: ${detail.length > 160 ? '${detail.substring(0, 160)}...' : detail}');
  await expectNoPartialRows(p, before);
  print('  no partial rows remain; connection back in autocommit');
}

// ---------------------------------------------------------------------------
// First Slice: Manual Expense scenarios (13-17) and Liability Opening Balance (18).
// ---------------------------------------------------------------------------

const replayOrdinalMessage =
    'Replay result ordinals must be contiguous and start at 1';
const receiptGuardMessage =
    'Transaction must match its operation Receipt and Principal initiator';
const expenseSourceMessage =
    'ordinary Expense source must be liquidity or real savings asset';

/// Verifies a committed, posted Manual Expense end to end.
Future<void> verifyPostedExpense(
  Prime86SuccessorDatabase db, {
  required String accountId,
  required String accountLedgerId,
  required String categoryId,
  required String expectedCategoryOrigin,
  required String operationId,
  required String transactionId,
  required String journalId,
  required int amountMinor,
}) async {
  final tx = await db.customSelect('''
    SELECT t.transaction_type, t.from_account_id, t.to_account_id,
           t.category_id, t.subcategory_id, t.amount_minor, t.currency_code,
           t.posting_state, t.operation_namespace, t.operation_id,
           t.initiated_by_principal_id,
           c.book_id AS category_book_id, c.category_origin, c.system_key,
           c.lifecycle_state AS category_state, c.archived_at_utc AS category_archived,
           a.group_code, a.nature_code
    FROM transactions t
    JOIN categories c ON c.book_id=t.book_id AND c.category_id=t.category_id
    JOIN accounts a ON a.book_id=t.book_id AND a.account_id=t.from_account_id
    WHERE t.book_id=? AND t.transaction_id=?
  ''', variables: [Variable(bookId), Variable(transactionId)]).getSingle();
  final d = tx.data;
  check(d['transaction_type'] == 'expense', 'type is ${d['transaction_type']}');
  check(d['from_account_id'] == accountId && d['to_account_id'] == null,
      'from/to mismatch: ${d['from_account_id']} / ${d['to_account_id']}');
  check(d['category_id'] == categoryId && d['subcategory_id'] == null,
      'category mismatch: ${d['category_id']}');
  check(d['category_book_id'] == bookId,
      'Category belongs to Book ${d['category_book_id']}');
  check(d['category_origin'] == expectedCategoryOrigin,
      'category_origin is ${d['category_origin']}');
  if (expectedCategoryOrigin == 'system') {
    check(
        d['system_key'] == 'uncategorized' &&
            d['category_state'] == 'active' &&
            d['category_archived'] == null,
        'Uncategorized category row mismatch: $d');
  }
  check(d['amount_minor'] == amountMinor && d['currency_code'] == currency,
      'amount/currency mismatch: $d');
  check(d['posting_state'] == 'posted', 'Transaction not posted');
  print('  Transaction $transactionId: expense, from=$accountId '
      '(${d['group_code']}/${d['nature_code']}), category=$categoryId '
      '(${d['category_origin']}${d['system_key'] != null ? '/${d['system_key']}' : ''}, '
      'book=${d['category_book_id']}), amount=$amountMinor $currency, posted');

  final journal = await db.customSelect(
    'SELECT status, journal_role, transaction_id FROM journals '
    'WHERE book_id=? AND journal_id=?',
    variables: [Variable(bookId), Variable(journalId)],
  ).getSingle();
  check(
      journal.data['status'] == 'posted' &&
          journal.data['journal_role'] == 'primary' &&
          journal.data['transaction_id'] == transactionId,
      'Journal mismatch: ${journal.data}');

  final entries = await db.customSelect('''
    SELECT e.entry_side, e.amount_minor, e.currency_code, e.ledger_account_id,
           la.chart_account_id, la.linked_account_id
    FROM ledger_entries e
    JOIN ledger_accounts la
      ON la.book_id=e.book_id AND la.ledger_account_id=e.ledger_account_id
    WHERE e.book_id=? AND e.journal_id=? ORDER BY e.line_number
  ''', variables: [Variable(bookId), Variable(journalId)]).get();
  check(entries.length == 2, 'expected 2 Ledger Entries, got ${entries.length}');
  var debit = 0, credit = 0;
  for (final e in entries) {
    check(e.data['currency_code'] == currency, 'entry currency mismatch');
    if (e.data['entry_side'] == 'debit') {
      debit += e.read<int>('amount_minor');
    } else {
      credit += e.read<int>('amount_minor');
    }
  }
  check(debit == credit && debit == amountMinor,
      'Journal not balanced: debit=$debit credit=$credit');
  final debitRow = entries.firstWhere((e) => e.data['entry_side'] == 'debit');
  final creditRow = entries.firstWhere((e) => e.data['entry_side'] == 'credit');
  check(debitRow.data['chart_account_id'] == 'expense',
      'Debit must hit the Expense Ledger Account');
  check(
      creditRow.data['ledger_account_id'] == accountLedgerId &&
          creditRow.data['linked_account_id'] == accountId,
      'Credit must hit the source Account Ledger Account');
  print('  Journal $journalId posted & balanced: debit=$debit credit=$credit; '
      'Debit expense / Credit $accountLedgerId ($accountId)');

  final link = await db.customSelect('''
    SELECT r.ordinal, r.transaction_id, rc.initiated_by_principal_id
    FROM idempotency_transactions r
    JOIN financial_idempotency_receipts rc
      ON rc.book_id=r.book_id AND rc.operation_namespace=r.operation_namespace
     AND rc.operation_id=r.operation_id
    WHERE r.book_id=? AND r.operation_namespace=? AND r.operation_id=?
  ''', variables: [
    Variable(bookId),
    Variable(expenseNamespace),
    Variable(operationId),
  ]).get();
  check(link.length == 1, 'expected exactly 1 D-13 result, got ${link.length}');
  check(
      link.single.data['ordinal'] == 1 &&
          link.single.data['transaction_id'] == transactionId &&
          link.single.data['initiated_by_principal_id'] == principalId &&
          d['operation_namespace'] == expenseNamespace &&
          d['operation_id'] == operationId &&
          d['initiated_by_principal_id'] == principalId,
      'D-13 chain mismatch: ${link.single.data}');
  print('  Receipt ($expenseNamespace/$operationId, $principalId) -> '
      'D-13 result ordinal=1 -> $transactionId verified');

  final posted = await countRows(db, 'posted_ledger_entries');
  check(posted == 2, 'posted_ledger_entries should show 2 rows, got $posted');
  final fk = await foreignKeyViolations(db);
  check(fk.isEmpty, 'foreign_key_check not clean: $fk');
  print('  posted_ledger_entries=2; PRAGMA foreign_key_check clean');
}

Future<void> scenarioManualExpense(ProbeDb p, {required bool uncategorized}) async {
  final db = p.db;
  const amount = 25000; // 250.00 EGP
  final categoryId = uncategorized ? 'cat-uncategorized' : 'cat-groceries';
  await db.transaction(() async {
    await insertExpenseSetup(db,
        accountId: 'acc-cash',
        ledgerAccountId: 'la-acc-cash',
        categoryId: categoryId,
        uncategorized: uncategorized);
    await insertPostedExpense(db,
        accountId: 'acc-cash',
        accountLedgerId: 'la-acc-cash',
        categoryId: categoryId,
        operationId: 'op-exp-1',
        transactionId: 'tx-exp-1',
        journalId: 'j-exp-1',
        amountMinor: amount);
    await insertExpenseResultLink(db,
        operationId: 'op-exp-1', transactionId: 'tx-exp-1');
  });
  print('  committed in one transaction: Ledger Account, Cash Account, '
      'Tracking Start (not_entered), Expense Ledger Account, '
      '${uncategorized ? 'system Uncategorized' : 'user'} Category, Receipt, '
      'Transaction, Journal + 2 entries, D-13 result');
  await verifyPostedExpense(db,
      accountId: 'acc-cash',
      accountLedgerId: 'la-acc-cash',
      categoryId: categoryId,
      expectedCategoryOrigin: uncategorized ? 'system' : 'user',
      operationId: 'op-exp-1',
      transactionId: 'tx-exp-1',
      journalId: 'j-exp-1',
      amountMinor: amount);
}

/// 15a: Receipt is inserted and observed before the Transaction insert.
Future<void> scenarioReceiptFirstSuccess(ProbeDb p) async {
  final db = p.db;
  const amount = 12000;
  var receiptsBeforeTx = -1, txBeforeTx = -1;
  await db.transaction(() async {
    await insertExpenseSetup(db,
        accountId: 'acc-cash',
        ledgerAccountId: 'la-acc-cash',
        categoryId: 'cat-groceries');
    await insertReceipt(db, namespace: expenseNamespace, operationId: 'op-exp-1');
    receiptsBeforeTx = (await db.customSelect(
      'SELECT COUNT(*) AS n FROM financial_idempotency_receipts '
      'WHERE book_id=? AND operation_namespace=? AND operation_id=? '
      'AND initiated_by_principal_id=?',
      variables: [
        Variable(bookId),
        Variable(expenseNamespace),
        Variable('op-exp-1'),
        Variable(principalId),
      ],
    ).getSingle())
        .read<int>('n');
    txBeforeTx = await countRows(db, 'transactions');
    await insertDraftExpenseTransaction(db,
        transactionId: 'tx-exp-1',
        operationId: 'op-exp-1',
        fromAccountId: 'acc-cash',
        categoryId: 'cat-groceries',
        amountMinor: amount);
    await insertDraftPrimaryJournal(db,
        journalId: 'j-exp-1', transactionId: 'tx-exp-1');
    await insertLedgerEntry(db,
        journalId: 'j-exp-1',
        lineNumber: 0,
        ledgerAccountId: expenseLedgerId,
        side: 'debit',
        amountMinor: amount);
    await insertLedgerEntry(db,
        journalId: 'j-exp-1',
        lineNumber: 1,
        ledgerAccountId: 'la-acc-cash',
        side: 'credit',
        amountMinor: amount);
    await postJournalThenTransaction(db,
        journalId: 'j-exp-1', transactionId: 'tx-exp-1');
    await insertExpenseResultLink(db,
        operationId: 'op-exp-1', transactionId: 'tx-exp-1');
  });
  check(receiptsBeforeTx == 1 && txBeforeTx == 0,
      'Receipt-first not observed: receipts=$receiptsBeforeTx transactions=$txBeforeTx');
  print('  before Transaction INSERT: matching Receipt rows=1, Transaction rows=0');
  final match = await db.customSelect('''
    SELECT COUNT(*) AS n FROM transactions t
    JOIN financial_idempotency_receipts r
      ON r.book_id=t.book_id AND r.operation_namespace=t.operation_namespace
     AND r.operation_id=t.operation_id
     AND r.initiated_by_principal_id=t.initiated_by_principal_id
    WHERE t.book_id=? AND t.transaction_id=?
  ''', variables: [Variable(bookId), Variable('tx-exp-1')]).getSingle();
  check(match.read<int>('n') == 1,
      'Transaction does not match Receipt on book/namespace/operation/principal');
  print('  Transaction matches Receipt on book_id, operation_namespace, '
      'operation_id, initiated_by_principal_id');
  await verifyPostedExpense(db,
      accountId: 'acc-cash',
      accountLedgerId: 'la-acc-cash',
      categoryId: 'cat-groceries',
      expectedCategoryOrigin: 'user',
      operationId: 'op-exp-1',
      transactionId: 'tx-exp-1',
      journalId: 'j-exp-1',
      amountMinor: amount);
}

/// Commits the valid non-financial setup first so the failing transaction
/// contains only the financial operation under test.
Future<Map<String, int>> commitExpenseSetup(
  Prime86SuccessorDatabase db, {
  String groupCode = 'liquidity',
  String typeCode = 'cash',
}) async {
  await db.transaction(() async {
    await insertExpenseSetup(db,
        accountId: 'acc-src',
        ledgerAccountId: 'la-acc-src',
        categoryId: 'cat-groceries',
        groupCode: groupCode,
        typeCode: typeCode);
  });
  print('  setup committed: $groupCode/$typeCode Account + Tracking Start + '
      'Expense Ledger Account + Category');
  return allTableCounts(db);
}

Future<void> expectFinancialRollback(ProbeDb p, Map<String, int> before) async {
  await expectNoPartialRows(p, before);
  await expectFinancialTablesEmpty(p.db);
  print('  rolled back: 0 Receipt/Transaction/Journal/Ledger Entry/D-13 rows; '
      'setup rows unchanged; foreign_key_check clean');
}

/// 15b: Expense Transaction without a prior matching Receipt.
Future<void> scenarioTransactionWithoutReceipt(ProbeDb p) async {
  final db = p.db;
  final before = await commitExpenseSetup(db);
  final detail = await expectTransactionFailure(
    db,
    atCommit: false,
    extendedCode: sqliteConstraintTrigger,
    messageContains: receiptGuardMessage,
    failingStatementContains: 'INSERT INTO transactions',
    body: () async {
      await insertDraftExpenseTransaction(db,
          transactionId: 'tx-exp-1',
          operationId: 'op-exp-1',
          fromAccountId: 'acc-src',
          categoryId: 'cat-groceries',
          amountMinor: 12000);
    },
  );
  print('  rejected at INSERT INTO transactions '
      '(transaction_receipt_initiator_guard): $detail');
  await expectFinancialRollback(p, before);
}

/// 16: Expense from an investments/investment asset Account.
Future<void> scenarioExpenseFromIneligibleAccount(ProbeDb p) async {
  final db = p.db;
  final before = await commitExpenseSetup(db,
      groupCode: 'investments', typeCode: 'investment');
  final detail = await expectTransactionFailure(
    db,
    atCommit: false,
    extendedCode: sqliteConstraintTrigger,
    messageContains: expenseSourceMessage,
    failingStatementContains: 'INSERT INTO transactions',
    body: () async {
      // Matching Receipt first, so only the source-eligibility rule can fail.
      await insertReceipt(db,
          namespace: expenseNamespace, operationId: 'op-exp-1');
      await insertDraftExpenseTransaction(db,
          transactionId: 'tx-exp-1',
          operationId: 'op-exp-1',
          fromAccountId: 'acc-src',
          categoryId: 'cat-groceries',
          amountMinor: 12000);
    },
  );
  print('  rejected at INSERT INTO transactions '
      '(transaction_account_currency_insert): $detail');
  await expectFinancialRollback(p, before);
}

/// 17a: the valid first D-13 result of a Manual Expense is ordinal 1.
Future<void> scenarioResultOrdinalOne(ProbeDb p) async {
  final db = p.db;
  await commitExpenseSetup(db);
  await db.transaction(() async {
    await insertPostedExpense(db,
        accountId: 'acc-src',
        accountLedgerId: 'la-acc-src',
        categoryId: 'cat-groceries',
        operationId: 'op-exp-1',
        transactionId: 'tx-exp-1',
        journalId: 'j-exp-1',
        amountMinor: 12000);
    await insertExpenseResultLink(db,
        operationId: 'op-exp-1', transactionId: 'tx-exp-1', ordinal: 1);
  });
  final r = await db.customSelect(
    'SELECT COUNT(*) AS n, MIN(ordinal) AS lo, MAX(ordinal) AS hi '
    'FROM idempotency_transactions WHERE book_id=? AND operation_namespace=? '
    'AND operation_id=?',
    variables: [
      Variable(bookId),
      Variable(expenseNamespace),
      Variable('op-exp-1'),
    ],
  ).getSingle();
  check(r.data['n'] == 1 && r.data['lo'] == 1 && r.data['hi'] == 1,
      'D-13 ordinals for op-exp-1: ${r.data}');
  print('  committed: D-13 results for $expenseNamespace/op-exp-1 = 1 row, '
      'ordinal 1');
  await verifyPostedExpense(db,
      accountId: 'acc-src',
      accountLedgerId: 'la-acc-src',
      categoryId: 'cat-groceries',
      expectedCategoryOrigin: 'user',
      operationId: 'op-exp-1',
      transactionId: 'tx-exp-1',
      journalId: 'j-exp-1',
      amountMinor: 12000);
}

/// 17b: first D-13 result of an otherwise valid Expense uses ordinal 2.
Future<void> scenarioResultOrdinalTwo(ProbeDb p) async {
  final db = p.db;
  final before = await commitExpenseSetup(db);
  final detail = await expectTransactionFailure(
    db,
    atCommit: false,
    extendedCode: sqliteConstraintTrigger,
    messageContains: replayOrdinalMessage,
    failingStatementContains: 'INSERT INTO idempotency_transactions',
    body: () async {
      await insertPostedExpense(db,
          accountId: 'acc-src',
          accountLedgerId: 'la-acc-src',
          categoryId: 'cat-groceries',
          operationId: 'op-exp-1',
          transactionId: 'tx-exp-1',
          journalId: 'j-exp-1',
          amountMinor: 12000);
      await insertExpenseResultLink(db,
          operationId: 'op-exp-1', transactionId: 'tx-exp-1', ordinal: 2);
    },
  );
  print('  rejected at INSERT INTO idempotency_transactions '
      '(idempotency_transaction_result_guard): $detail');
  await expectFinancialRollback(p, before);
}

/// 18: positive Opening Balance for a Liability Account.
Future<void> scenarioLiabilityOpeningBalance(ProbeDb p) async {
  final db = p.db;
  const amount = 300000; // 3,000.00 EGP owed
  const opId = 'op-ob-liab';
  const txId = 'tx-ob-liab';
  const journalId = 'j-ob-liab';
  await db.transaction(() async {
    await insertLedgerAccountAndAccount(db,
        accountId: 'acc-debt',
        ledgerAccountId: 'la-acc-debt',
        groupCode: 'liabilities',
        typeCode: 'debt',
        natureCode: 'liability');
    await insertEquityLedgerAccount(db);
    await insertPostedOpeningBalance(db,
        accountId: 'acc-debt',
        userLedgerAccountId: 'la-acc-debt',
        operationId: opId,
        transactionId: txId,
        journalId: journalId,
        amountMinor: amount,
        liability: true);
    await insertTrackingStart(db,
        accountId: 'acc-debt',
        state: 'positive_confirmed',
        namespace: 'opening_balance',
        operationId: opId,
        ordinal: 1);
    await insertResultLink(db, operationId: opId, transactionId: txId);
  });
  print('  committed in one transaction: liabilities/debt Account '
      '(account_liability), Equity Ledger Account, Receipt, initial_balance '
      'Transaction, Opening Balance Details, Journal + 2 entries, positive '
      'Tracking Start, D-13 result');

  final entries = await db.customSelect('''
    SELECT e.entry_side, e.amount_minor, e.currency_code, e.ledger_account_id,
           la.chart_account_id, la.linked_account_id, la.linked_account_nature
    FROM ledger_entries e
    JOIN ledger_accounts la
      ON la.book_id=e.book_id AND la.ledger_account_id=e.ledger_account_id
    WHERE e.book_id=? AND e.journal_id=? ORDER BY e.line_number
  ''', variables: [Variable(bookId), Variable(journalId)]).get();
  check(entries.length == 2, 'expected 2 Ledger Entries, got ${entries.length}');
  var debit = 0, credit = 0;
  for (final e in entries) {
    check(e.data['currency_code'] == currency, 'entry currency mismatch');
    if (e.data['entry_side'] == 'debit') {
      debit += e.read<int>('amount_minor');
    } else {
      credit += e.read<int>('amount_minor');
    }
  }
  check(debit == credit && debit == amount,
      'Journal not balanced: debit=$debit credit=$credit');
  final debitRow = entries.firstWhere((e) => e.data['entry_side'] == 'debit');
  final creditRow = entries.firstWhere((e) => e.data['entry_side'] == 'credit');
  check(debitRow.data['chart_account_id'] == 'opening_balance_equity',
      'Debit must hit Opening Balance Equity, got ${debitRow.data}');
  check(
      creditRow.data['chart_account_id'] == 'account_liability' &&
          creditRow.data['ledger_account_id'] == 'la-acc-debt' &&
          creditRow.data['linked_account_id'] == 'acc-debt' &&
          creditRow.data['linked_account_nature'] == 'liability',
      'Credit must hit the Liability Account, got ${creditRow.data}');
  print('  Journal balanced: debit=$debit credit=$credit; '
      'Debit opening_balance_equity / Credit account_liability(acc-debt)');

  final state = await db.customSelect(
    'SELECT j.status, t.posting_state, t.amount_minor, t.currency_code '
    'FROM journals j JOIN transactions t '
    'ON t.book_id=j.book_id AND t.transaction_id=j.transaction_id '
    'WHERE j.book_id=? AND j.journal_id=?',
    variables: [Variable(bookId), Variable(journalId)],
  ).getSingle();
  check(
      state.data['status'] == 'posted' &&
          state.data['posting_state'] == 'posted' &&
          state.data['amount_minor'] == amount &&
          state.data['currency_code'] == currency,
      'Journal/Transaction state mismatch: ${state.data}');
  final details = await db.customSelect(
    'SELECT account_id, amount_minor, currency_code FROM opening_balance_details '
    'WHERE book_id=? AND transaction_id=?',
    variables: [Variable(bookId), Variable(txId)],
  ).getSingle();
  check(
      details.data['account_id'] == 'acc-debt' &&
          details.data['amount_minor'] == amount &&
          details.data['currency_code'] == currency,
      'Opening Balance Details mismatch: ${details.data}');
  print('  Journal and Transaction posted; amount $amount $currency equal in '
      'Transaction, Opening Balance Details and both entries');

  final ts = await db.customSelect(
    'SELECT * FROM tracking_starts WHERE book_id=? AND account_id=?',
    variables: [Variable(bookId), Variable('acc-debt')],
  ).getSingle();
  final tsAmountLike = ts.data.entries
      .where((e) => e.value == amount || e.value == '$amount')
      .map((e) => e.key)
      .toList();
  check(tsAmountLike.isEmpty,
      'Tracking Start carries the amount in columns $tsAmountLike');
  check(
      ts.data['opening_state_code'] == 'positive_confirmed' &&
          ts.data['opening_balance_operation_namespace'] == 'opening_balance' &&
          ts.data['opening_balance_operation_id'] == opId &&
          ts.data['opening_balance_result_ordinal'] == 1,
      'Tracking Start reference mismatch: ${ts.data}');
  final link = await db.customSelect('''
    SELECT r.transaction_id, r.ordinal, d.account_id, rc.initiated_by_principal_id,
           t.transaction_type
    FROM idempotency_transactions r
    JOIN transactions t ON t.book_id=r.book_id AND t.transaction_id=r.transaction_id
    JOIN opening_balance_details d
      ON d.book_id=t.book_id AND d.transaction_id=t.transaction_id
    JOIN financial_idempotency_receipts rc
      ON rc.book_id=r.book_id AND rc.operation_namespace=r.operation_namespace
     AND rc.operation_id=r.operation_id
    WHERE r.book_id=? AND r.operation_namespace='opening_balance' AND r.operation_id=?
  ''', variables: [Variable(bookId), Variable(opId)]).getSingle();
  check(
      link.data['transaction_id'] == txId &&
          link.data['ordinal'] == 1 &&
          link.data['account_id'] == 'acc-debt' &&
          link.data['initiated_by_principal_id'] == principalId &&
          link.data['transaction_type'] == 'initial_balance',
      'D-13 reference chain mismatch: ${link.data}');
  print('  Tracking Start (no amount) -> D-13 result ordinal=1 -> $txId -> '
      'details account acc-debt; Receipt opening_balance/$opId verified');
  final fk = await foreignKeyViolations(db);
  check(fk.isEmpty, 'foreign_key_check not clean: $fk');
  print('  PRAGMA foreign_key_check clean');
}

// ---------------------------------------------------------------------------

Future<bool> runScenario(
  String name,
  Future<void> Function(ProbeDb p) run, {
  bool withPrincipalAndBook = true,
}) async {
  print('--- $name');
  ProbeDb? p;
  try {
    p = await openFreshDb();
    if (withPrincipalAndBook) {
      await createPrincipalAndBook(p.db);
    }
    await run(p);
    print('PASS: $name');
    return true;
  } catch (e) {
    print('FAIL: $name -> $e');
    return false;
  } finally {
    await p?.db.close();
  }
}

Future<void> main() async {
  final versionDb = await openFreshDb();
  final version = (await versionDb.db
          .customSelect('SELECT sqlite_version() AS v')
          .getSingle())
      .read<String>('v');
  await versionDb.db.close();
  print('sqlite_version() = $version');

  final results = <String, bool>{};
  Future<void> add(String name, Future<void> Function(ProbeDb p) run,
      {bool withPrincipalAndBook = true}) async {
    results[name] = await runScenario(name, run,
        withPrincipalAndBook: withPrincipalAndBook);
  }

  await add('0 Fresh Create smoke checks', scenarioFreshCreate,
      withPrincipalAndBook: false);
  await add('1 not_entered Tracking Start (no financial rows)',
      (p) => scenarioNonPositive(p, 'not_entered'));
  await add('2 zero_confirmed Tracking Start (no financial rows)',
      (p) => scenarioNonPositive(p, 'zero_confirmed'));
  await add('3 Account without Tracking Start fails at COMMIT',
      scenarioAccountWithoutTrackingStart);
  await add('4 duplicate Tracking Start rejected by Primary Key',
      scenarioDuplicateTrackingStart);
  await add('5 full positive Opening Balance path in one transaction',
      scenarioPositiveFullPath);
  await add('6 positive Tracking Start with missing operation fails at COMMIT',
      scenarioPositiveMissingOperation);
  await add('7a Opening Balance result without matching positive Tracking Start',
      scenarioResultWithoutPositiveTrackingStart);
  await add('7b Opening Balance result for a different Account (result-first)',
      scenarioResultForDifferentAccount);
  await add(
      '7b-reverse positive Tracking Start reusing another Account result',
      scenarioTrackingStartForDifferentAccount);
  await add(
      '8 zero_confirmed with opening_balance_operation_id rejected',
      (p) => scenarioCheckRejection(p,
          state: 'zero_confirmed', operationId: 'op-ob-1'));
  await add(
      '9 positive_confirmed with opening_balance_result_ordinal=2 rejected',
      (p) => scenarioCheckRejection(p,
          state: 'positive_confirmed',
          namespace: 'opening_balance',
          operationId: 'op-ob-1',
          ordinal: 2));

  // First Slice: Manual Expense + Liability Opening Balance.
  await add('13 Manual Expense with user Category',
      (p) => scenarioManualExpense(p, uncategorized: false));
  await add('14 Manual Expense with explicit system Uncategorized Category',
      (p) => scenarioManualExpense(p, uncategorized: true));
  await add('15a Receipt-first: Receipt observed before Transaction INSERT',
      scenarioReceiptFirstSuccess);
  await add('15b Expense Transaction without Receipt rejected at INSERT',
      scenarioTransactionWithoutReceipt);
  await add('16 Expense from investments/investment Account rejected',
      scenarioExpenseFromIneligibleAccount);
  await add('17a D-13 result of Manual Expense starts at ordinal 1',
      scenarioResultOrdinalOne);
  await add('17b first D-13 result with ordinal 2 rejected',
      scenarioResultOrdinalTwo);
  await add('18 Liability Opening Balance (Debit Equity / Credit Liability)',
      scenarioLiabilityOpeningBalance);

  print('=== Summary');
  for (final entry in results.entries) {
    print('${entry.value ? 'PASS' : 'FAIL'}: ${entry.key}');
  }
  final failed = results.values.where((ok) => !ok).length;
  if (failed == 0) {
    print('PASS: Prime 86 successor Drift runtime probe completed '
        '(${results.length}/${results.length} scenarios)');
  } else {
    print('FAIL: $failed of ${results.length} scenarios failed');
    exitCode = 1;
  }
}
