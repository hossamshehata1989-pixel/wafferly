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
}) async {
  await db.customStatement(
    'INSERT INTO ledger_accounts(book_id, ledger_account_id, chart_account_id, '
    'currency_code, linked_account_id, linked_account_nature) '
    "VALUES (?, ?, 'account_asset', ?, ?, 'asset')",
    [bookId, ledgerAccountId, currency, accountId],
  );
  await db.customStatement(
    'INSERT INTO accounts(book_id, account_id, name, group_code, type_code, '
    'nature_code, currency_code, account_origin, system_key, ledger_account_id, '
    'lifecycle_state, archived_at_utc, created_at_utc) '
    "VALUES (?, ?, ?, 'liquidity', 'cash', 'asset', ?, 'user', NULL, ?, "
    "'active', NULL, ?)",
    [bookId, accountId, 'Cash $accountId', currency, ledgerAccountId, nowUtc],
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
Future<void> insertPostedOpeningBalance(
  Prime86SuccessorDatabase db, {
  required String accountId,
  required String userLedgerAccountId,
  required String operationId,
  required String transactionId,
  required String journalId,
  required int amountMinor,
}) async {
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
  // Asset Account: Debit the Account's Ledger Account, Credit Opening Equity.
  await db.customStatement(
    'INSERT INTO ledger_entries(book_id, journal_id, entry_id, line_number, '
    'ledger_account_id, entry_side, amount_minor, currency_code, '
    "occurred_at_utc, local_date, time_zone_id) VALUES (?, ?, ?, 0, ?, 'debit', "
    '?, ?, ?, ?, ?)',
    [
      bookId,
      journalId,
      '$journalId-e0',
      userLedgerAccountId,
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
      equityLedgerId,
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
