import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

void expect(bool condition, String message) {
  if (!condition) throw StateError(message);
  stdout.writeln('PASS: $message');
}

void expectFailure(void Function() action, String message) {
  try {
    action();
  } on SqliteException {
    stdout.writeln('PASS: rejected — $message');
    return;
  }
  throw StateError('Expected SQLite to reject: $message');
}

String txInsert({
  required String id,
  required String operation,
  String source = 'cash',
  String type = 'expense',
  String state = 'draft',
}) => '''
INSERT INTO transactions(
  book_id, transaction_id, operation_namespace, operation_id,
  initiated_by_principal_id, transaction_type, source_code, from_account_id,
  amount_minor, currency_code, occurred_at_utc, local_date, time_zone_id,
  created_at_utc, posting_state
) VALUES(
  'b1', '$id', 'restoration-probe', '$operation', 'p1', '$type', 'manual',
  ${type == 'expense' ? "'$source'" : 'NULL'}, 250, 'EGP',
  '2026-11-06T18:30:00Z', '2026-11-06', 'Africa/Cairo',
  '2026-11-06T18:30:00Z', '$state'
);
''';

void main() {
  final root = Directory.current;
  final schema = File(
    '${root.parent.path}${Platform.pathSeparator}docs'
    '${Platform.pathSeparator}implementation'
    '${Platform.pathSeparator}schema_v4_core_d2_restored_candidate.sql',
  );
  if (!schema.existsSync()) {
    throw StateError('Missing restored SQL candidate: ${schema.path}');
  }

  final tempDir = Directory.systemTemp.createTempSync('wafferly_d2_restore_');
  final db = sqlite3.open('${tempDir.path}${Platform.pathSeparator}restore.sqlite');
  try {
    db.execute('PRAGMA foreign_keys = ON');
    db.execute(schema.readAsStringSync());

    expect(
      db.select('PRAGMA foreign_keys').single['foreign_keys'] == 1,
      'foreign-key enforcement is enabled',
    );
    final objects = db.select("""
      SELECT type, count(*) AS n FROM sqlite_master
      WHERE name NOT LIKE 'sqlite_%' GROUP BY type ORDER BY type
    """);
    final counts = {for (final row in objects) row['type'] as String: row['n'] as int};
    expect(counts['table'] == 19, 'all 19 D2 tables are present');
    expect(counts['trigger'] == 46, 'all 46 restored D2 triggers are present');
    expect(counts['index'] == 14, 'all 14 explicit indexes are present');
    expect(counts['view'] == 1, 'posted_ledger_entries view is present');
    expect(
      db.select('PRAGMA foreign_key_check').isEmpty,
      'foreign_key_check is clean after schema creation and seeds',
    );

    // The Currency's code/scale define stored minor-unit interpretation.
    expectFailure(
      () => db.execute("UPDATE currencies SET minor_unit_scale=3 WHERE code='EGP'"),
      'Currency minor-unit scale cannot be changed',
    );
    expectFailure(
      () => db.execute("UPDATE currencies SET code='GBP' WHERE code='EGP'"),
      'Currency code cannot be changed',
    );
    db.execute("UPDATE currencies SET input_enabled=0 WHERE code='EGP'");
    db.execute("UPDATE currencies SET input_enabled=1 WHERE code='EGP'");
    expect(true, 'Currency input_enabled remains adjustable');

    // Minimal Book and Account fixture. Ledger/account mutual FKs are deferred.
    db.execute('''
      BEGIN;
      INSERT INTO principals(principal_id, created_at_utc) VALUES
        ('p1','2026-11-06T18:30:00Z'), ('p2','2026-11-06T18:30:00Z');
      INSERT INTO books(book_id, owner_principal_id, name, base_currency_code, time_zone_id, created_at_utc)
        VALUES('b1','p1','Probe Book','EGP','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO members(book_id, member_id, display_name, lifecycle_state)
        VALUES('b1','m1','Selected Actor','active');
      INSERT INTO ledger_accounts VALUES
        ('b1','cash-ledger','account_asset','EGP','cash','asset'),
        ('b1','loan-ledger','account_liability','EGP','loan','liability'),
        ('b1','system-card-ledger','account_liability','EGP','sys-card','liability'),
        ('b1','expense-ledger','expense','EGP',NULL,NULL);
      INSERT INTO accounts(
        book_id,account_id,name,group_code,type_code,nature_code,currency_code,
        account_origin,system_key,ledger_account_id,created_at_utc
      ) VALUES
        ('b1','cash','Cash','liquidity','cash','asset','EGP','user',NULL,'cash-ledger','2026-11-06T18:30:00Z'),
        ('b1','loan','Loan','liabilities','loan','liability','EGP','user',NULL,'loan-ledger','2026-11-06T18:30:00Z'),
        ('b1','sys-card','System Card','liabilities','creditCard','liability','EGP','system','system_credit_card','system-card-ledger','2026-11-06T18:30:00Z');
      COMMIT;
    ''');
    expect(true, 'Principal, Book, Member, Ledger Account and Account fixture created');

    expectFailure(
      () => db.execute("UPDATE accounts SET system_key='changed_key' WHERE account_id='sys-card'"),
      'System Account origin/key identity is immutable from creation',
    );
    expectFailure(
      () => db.execute("UPDATE accounts SET type_code='loan' WHERE account_id='sys-card'"),
      'System Account classification is immutable before first posting',
    );
    expectFailure(
      () => db.execute("UPDATE ledger_accounts SET chart_account_id='account_liability' WHERE ledger_account_id='cash-ledger'"),
      'Ledger Account update cannot change to a Chart Account with a mismatched nature',
    );

    // Account's currency is EGP. The restored composite target must reject USD.
    db.execute("""
      INSERT INTO financial_idempotency_receipts(
        book_id,operation_namespace,idempotency_key,initiated_by_principal_id,
        request_fingerprint,result_type,completed_at_utc
      ) VALUES('b1','restoration-probe','balance-key','p1','fp','operationSucceeded','2026-11-06T18:30:00Z')
    """);
    expectFailure(
      () => db.execute("""
        INSERT INTO idempotency_balance_changes(
          book_id,operation_namespace,idempotency_key,ordinal,account_id,currency_code,balance_change_minor
        ) VALUES('b1','restoration-probe','balance-key',0,'cash','USD',100)
      """),
      'Idempotency Balance Change currency must match its Account currency',
    );

    // Directly inserting a posted Transaction must be rejected.
    expectFailure(
      () => db.execute(txInsert(id: 'tx-direct-post', operation: 'op-direct', state: 'posted')),
      'Transaction must be inserted as draft',
    );

    // Valid draft transactions used by update and posting-guard cases.
    db.execute(txInsert(id: 'tx-freeze', operation: 'op-freeze'));
    db.execute(txInsert(id: 'tx-semantics', operation: 'op-semantics'));
    db.execute(txInsert(id: 'tx-journal-direct', operation: 'op-journal-direct'));
    db.execute(txInsert(id: 'tx-line-limit', operation: 'op-line-limit', type: 'balance_adjustment'));

    expectFailure(
      () => db.execute("UPDATE transactions SET from_account_id='loan' WHERE transaction_id='tx-semantics'"),
      'Draft Expense cannot be changed to use a liability Account as its source',
    );
    expectFailure(
      () => db.execute("UPDATE transactions SET currency_code='USD' WHERE transaction_id='tx-semantics'"),
      'Draft Transaction currency must match its source Account currency',
    );

    // A Journal cannot be inserted directly as posted.
    expectFailure(
      () => db.execute("""
        INSERT INTO journals(
          book_id,journal_id,transaction_id,journal_role,status,occurred_at_utc,
          local_date,time_zone_id,created_at_utc
        ) VALUES('b1','j-direct-post','tx-journal-direct','primary','posted',
          '2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')
      """),
      'Journal must be inserted as draft',
    );

    // One valid draft Journal and two entries. This supports the Journal-posted / Transaction-draft gap.
    db.execute("""
      INSERT INTO journals(
        book_id,journal_id,transaction_id,journal_role,status,occurred_at_utc,
        local_date,time_zone_id,created_at_utc
      ) VALUES('b1','j-freeze','tx-freeze','primary','draft',
        '2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO ledger_entries(
        book_id,journal_id,entry_id,line_number,ledger_account_id,entry_side,
        amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id
      ) VALUES
        ('b1','j-freeze','e-expense',0,'expense-ledger','debit',250,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo'),
        ('b1','j-freeze','e-cash',1,'cash-ledger','credit',250,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo');
    """);

    expectFailure(
      () => db.execute("UPDATE ledger_entries SET currency_code='USD' WHERE entry_id='e-cash'"),
      'Ledger Entry update must preserve Ledger Account currency',
    );
    expectFailure(
      () => db.execute("UPDATE ledger_entries SET local_date='2026-11-05' WHERE entry_id='e-cash'"),
      'Ledger Entry update must preserve Transaction/Journal date snapshot',
    );

    expectFailure(
      () => db.execute("""
        INSERT INTO ledger_entries(
          book_id,journal_id,entry_id,line_number,ledger_account_id,entry_side,
          amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id
        ) VALUES('b1','j-freeze','e-line-1000',1000,'cash-ledger','credit',1,'EGP',
          '2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo')
      """),
      'Ledger Entry line_number must not exceed 999',
    );

    // Journal can be posted while its Transaction is still draft, but balance reads must exclude it.
    db.execute("UPDATE journals SET status='posted' WHERE journal_id='j-freeze'");
    expect(
      db.select("SELECT count(*) AS n FROM posted_ledger_entries WHERE journal_id='j-freeze'").single['n'] == 0,
      'posted_ledger_entries excludes posted Journal while Transaction is still draft',
    );
    expectFailure(
      () => db.execute("UPDATE transactions SET initiated_by_principal_id='p2' WHERE transaction_id='tx-freeze'"),
      'Transaction initiator cannot change after Journal posting',
    );
    expectFailure(
      () => db.execute("UPDATE transactions SET note='tampered' WHERE transaction_id='tx-freeze'"),
      'Transaction event fields are frozen after Journal posting',
    );
    db.execute("UPDATE transactions SET posting_state='posted' WHERE transaction_id='tx-freeze'");
    expect(
      db.select("SELECT count(*) AS n FROM posted_ledger_entries WHERE journal_id='j-freeze'").single['n'] == 2,
      'posted_ledger_entries includes lines only after both Journal and Transaction are posted',
    );

    // line_number 999 remains allowed; line_number 1000 was rejected above.
    db.execute("""
      INSERT INTO journals(
        book_id,journal_id,transaction_id,journal_role,status,occurred_at_utc,
        local_date,time_zone_id,created_at_utc
      ) VALUES('b1','j-line','tx-line-limit','primary','draft',
        '2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO ledger_entries(
        book_id,journal_id,entry_id,line_number,ledger_account_id,entry_side,
        amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id
      ) VALUES('b1','j-line','e-line-999',999,'cash-ledger','debit',1,'EGP',
        '2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo');
    """);
    expect(
      db.select("SELECT count(*) AS n FROM ledger_entries WHERE entry_id='e-line-999'").single['n'] == 1,
      'Ledger Entry line_number 999 remains valid',
    );

    expect(
      db.select("SELECT count(*) AS n FROM currencies").single['n'] == 6 &&
          db.select("SELECT count(*) AS n FROM chart_accounts").single['n'] == 7,
      'six Currency seeds and seven Chart Account seeds are retained',
    );
    expect(
      db.select('PRAGMA foreign_key_check').isEmpty,
      'foreign_key_check remains clean after restoration scenarios',
    );

    stdout.writeln('PASS: Part 10 restored-invariant probe completed');
  } finally {
    db.dispose();
    tempDir.deleteSync(recursive: true);
  }
}
