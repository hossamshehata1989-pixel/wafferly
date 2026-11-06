import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

void expectFailure(void Function() action, String label) {
  try {
    action();
  } on SqliteException {
    stdout.writeln('PASS reject: $label');
    return;
  }
  throw StateError('Expected SQLite rejection: $label');
}

void main() {
  final root = Directory.current.path;
  final schema = File('$root/docs/implementation/schema_v4_core.sql');
  final tempDir = Directory.systemTemp.createTempSync('wafferly_schema_v4_');
  final db = sqlite3.open('${tempDir.path}/schema.sqlite');
  var disposed = false;
  try {
    db.execute(schema.readAsStringSync());
    if (db.select('PRAGMA foreign_keys').single['foreign_keys'] != 1) {
      throw StateError('Foreign key enforcement is off');
    }
    stdout.writeln('PASS: schema DDL executes; foreign keys enabled');
    expectFailure(
      () => db.execute("UPDATE currencies SET minor_unit_scale=0 WHERE code='EGP'"),
      'currency minor-unit scale mutation',
    );
    expectFailure(
      () => db.execute("INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc,posting_state) VALUES('b1','direct-post','test','direct-post','expense','test','cash',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z','posted')"),
      'direct posted Transaction insert',
    );
    db.execute('BEGIN');
    db.execute("""
      INSERT INTO books VALUES
        ('b1','owner-1','Personal','EGP','Africa/Cairo','2026-11-06T18:30:00Z'),
        ('b2','owner-2','Family','USD','UTC','2026-11-06T18:30:00Z');
      INSERT INTO members VALUES ('b1','m1','Owner','active');
      INSERT INTO ledger_accounts VALUES
        ('b1','cash-ledger','account_asset','EGP','cash','asset'),
        ('b1','loan-ledger','account_liability','EGP','loan','liability'),
        ('b1','expense-ledger','expense','EGP',NULL,NULL);
      INSERT INTO accounts(book_id,account_id,owner_id,member_id,name,group_code,type_code,nature_code,currency_code,account_origin,ledger_account_id,created_at_utc)
        VALUES('b1','cash','owner-1','m1','Cash','liquidity','cash','asset','EGP','user','cash-ledger','2026-11-06T18:30:00Z');
      INSERT INTO accounts(book_id,account_id,owner_id,member_id,name,group_code,type_code,nature_code,currency_code,account_origin,ledger_account_id,created_at_utc)
        VALUES('b1','loan','owner-1','m1','Loan','liabilities','loan','liability','EGP','user','loan-ledger','2026-11-06T18:30:00Z');
      INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc)
        VALUES('b1','tx1','manual-expense','op1','expense','manual','cash',200000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO journals(book_id,journal_id,transaction_id,journal_role,status,occurred_at_utc,local_date,time_zone_id,created_at_utc)
        VALUES('b1','j1','tx1','primary','draft','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO ledger_entries(book_id,journal_id,entry_id,line_number,ledger_account_id,entry_side,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id)
        VALUES('b1','j1','e1',0,'expense-ledger','debit',200000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo'),
              ('b1','j1','e2',1,'cash-ledger','credit',200000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo');
      UPDATE journals SET status='posted' WHERE book_id='b1' AND journal_id='j1';
      UPDATE transactions SET posting_state='posted' WHERE book_id='b1' AND transaction_id='tx1';
    """);
    db.execute('COMMIT');
    db.execute("UPDATE books SET time_zone_id='UTC' WHERE book_id='b1'");
    final eventSnapshot = db.select("SELECT local_date,time_zone_id FROM transactions WHERE transaction_id='tx1'").single;
    if (eventSnapshot['local_date'] != '2026-11-06' || eventSnapshot['time_zone_id'] != 'Africa/Cairo') {
      throw StateError('Transaction local-date/timezone snapshot changed with Book timezone');
    }
    db.execute("UPDATE books SET time_zone_id='Africa/Cairo' WHERE book_id='b1'");
    stdout.writeln('PASS: stored event local-date/timezone snapshot is stable after Book timezone change');
    expectFailure(
      () => db.execute("UPDATE ledger_accounts SET chart_account_id='account_asset' WHERE book_id='b1' AND ledger_account_id='loan-ledger'"),
      'Ledger Account normal-side mapping mutation before posting',
    );
    expectFailure(
      () => db.execute("INSERT INTO journals(book_id,journal_id,transaction_id,journal_role,status,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','direct-post-journal','tx1','primary','posted','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')"),
      'direct posted Journal insert',
    );
    db.execute("INSERT INTO schedule_occurrence_keys VALUES('b1','rule-1','date:2026-11-06','Africa/Cairo','occ-1')");
    expectFailure(
      () => db.execute("INSERT INTO schedule_occurrence_keys VALUES('b1','rule-1','date:2026-11-06','Africa/Cairo','occ-2')"),
      'duplicate schedule rule/canonical slot identity',
    );
    stdout.writeln(
      'PASS: balanced 2,000 EGP Expense posts with matching ledger entries',
    );
    db.execute(
      "INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','draft-check','manual-expense','op-draft','expense','manual','cash',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')",
    );
    expectFailure(
      () => db.execute(
        "UPDATE transactions SET amount_minor=1.5 WHERE transaction_id='draft-check'",
      ),
      'REAL amount on draft update',
    );
    expectFailure(
      () => db.execute(
        "UPDATE transactions SET amount_minor=9000000000000001 WHERE transaction_id='draft-check'",
      ),
      'out-of-range integer on draft update',
    );
    expectFailure(
      () => db.execute(
        "INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','out-of-range','manual-expense','op-range','expense','manual','cash',9000000000000001,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')",
      ),
      'out-of-range integer on insert',
    );
    expectFailure(
      () => db.execute(
        "INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','real-insert','manual-expense','op-real','expense','manual','cash',1.25,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')",
      ),
      'REAL amount on insert',
    );
    expectFailure(
      () => db.execute("UPDATE transactions SET from_account_id='loan' WHERE transaction_id='draft-check'"),
      'draft Expense source changed to liability',
    );
    expectFailure(
      () => db.execute("UPDATE transactions SET currency_code='USD' WHERE transaction_id='draft-check'"),
      'draft Transaction currency changed away from account currency',
    );
    db.execute("INSERT INTO journals(book_id,journal_id,transaction_id,journal_role,status,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','j-draft-check','draft-check','primary','draft','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')");
    db.execute("INSERT INTO ledger_entries VALUES('b1','j-draft-check','e-draft-check',0,'cash-ledger','debit',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo')");
    expectFailure(
      () => db.execute("UPDATE ledger_entries SET currency_code='USD' WHERE entry_id='e-draft-check'"),
      'draft Ledger Entry update to mismatched account currency',
    );
    expectFailure(
      () => db.execute("INSERT INTO ledger_entries VALUES('b1','j-draft-check','e-too-many',1000,'cash-ledger','debit',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo')"),
      'journal line-number bound protects integer SUM headroom',
    );
    db.execute("DELETE FROM ledger_entries WHERE entry_id='e-draft-check'");
    db.execute("DELETE FROM journals WHERE journal_id='j-draft-check'");

    db.execute('BEGIN');
    db.execute("INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','tx-journal-first','manual-expense','op-journal-first','expense','manual','cash',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')");
    db.execute("INSERT INTO journals(book_id,journal_id,transaction_id,journal_role,status,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','j-journal-first','tx-journal-first','primary','draft','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')");
    db.execute("INSERT INTO ledger_entries VALUES('b1','j-journal-first','jf1',0,'expense-ledger','debit',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo'),('b1','j-journal-first','jf2',1,'cash-ledger','credit',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo')");
    db.execute("UPDATE journals SET status='posted' WHERE journal_id='j-journal-first'");
    if (db.select("SELECT count(*) AS n FROM posted_ledger_entries WHERE journal_id='j-journal-first'").single['n'] != 0) {
      throw StateError('A posted Journal with a draft Transaction leaked into posted balance entries');
    }
    expectFailure(
      () => db.execute("UPDATE transactions SET amount_minor=101 WHERE transaction_id='tx-journal-first'"),
      'Transaction event frozen after Journal post but before Transaction post',
    );
    db.execute("UPDATE transactions SET posting_state='posted' WHERE transaction_id='tx-journal-first'");
    if (db.select("SELECT count(*) AS n FROM posted_ledger_entries WHERE journal_id='j-journal-first'").single['n'] != 2) {
      throw StateError('Posted Transaction did not expose its balanced Ledger Entries');
    }
    db.execute('COMMIT');

    db.execute('BEGIN');
    db.execute("""
      INSERT INTO ledger_accounts VALUES
        ('b1','opening-equity-ledger','opening_balance_equity','EGP',NULL,NULL),
        ('b1','recon-equity-ledger','balance_reconciliation_equity','EGP',NULL,NULL);
      INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,transaction_type,source_code,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc)
        VALUES('b1','open-asset','opening','open-asset','initial_balance','manual',5000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z'),
              ('b1','open-liability','opening','open-liability','initial_balance','manual',3000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO opening_balance_details VALUES
        ('b1','open-asset','cash',5000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo'),
        ('b1','open-liability','loan',3000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo');
      INSERT INTO journals(book_id,journal_id,transaction_id,journal_role,status,occurred_at_utc,local_date,time_zone_id,created_at_utc)
        VALUES('b1','j-open-asset','open-asset','primary','draft','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z'),
              ('b1','j-open-liability','open-liability','primary','draft','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO ledger_entries(book_id,journal_id,entry_id,line_number,ledger_account_id,entry_side,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id)
        VALUES('b1','j-open-asset','oe1',0,'cash-ledger','debit',5000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo'),
              ('b1','j-open-asset','oe2',1,'opening-equity-ledger','credit',5000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo'),
              ('b1','j-open-liability','oe3',0,'loan-ledger','credit',3000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo'),
              ('b1','j-open-liability','oe4',1,'opening-equity-ledger','debit',3000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo');
      UPDATE journals SET status='posted' WHERE journal_id IN ('j-open-asset','j-open-liability');
      UPDATE transactions SET posting_state='posted' WHERE transaction_id IN ('open-asset','open-liability');
    """);
    db.execute('COMMIT');
    final assetBalance = db.select("""
      SELECT sum(CASE WHEN e.entry_side='debit' THEN e.amount_minor ELSE -e.amount_minor END) AS balance
      FROM ledger_entries e JOIN journals j USING(book_id,journal_id)
      JOIN transactions t USING(book_id,transaction_id)
      WHERE e.book_id='b1' AND e.ledger_account_id='cash-ledger' AND j.status='posted' AND t.posting_state='posted'
    """).single['balance'];
    final liabilityBalance = db.select("""
      SELECT sum(CASE WHEN e.entry_side='credit' THEN e.amount_minor ELSE -e.amount_minor END) AS balance
      FROM ledger_entries e JOIN journals j USING(book_id,journal_id)
      JOIN transactions t USING(book_id,transaction_id)
      WHERE e.book_id='b1' AND e.ledger_account_id='loan-ledger' AND j.status='posted' AND t.posting_state='posted'
    """).single['balance'];
    if (assetBalance != -195100 || liabilityBalance != 3000) {
      stdout.writeln(
        'DEBUG: assetBalance=$assetBalance '
        '(${assetBalance.runtimeType}), '
        'liabilityBalance=$liabilityBalance '
        '(${liabilityBalance.runtimeType})',
      );
      final openingRows = db.select("""
        SELECT e.ledger_account_id, e.entry_side, e.amount_minor,
               e.currency_code, j.journal_id, j.status,
               t.transaction_id, t.transaction_type, t.posting_state
        FROM ledger_entries e
        JOIN journals j USING(book_id, journal_id)
        JOIN transactions t USING(book_id, transaction_id)
        WHERE e.book_id='b1'
          AND e.ledger_account_id IN ('cash-ledger', 'loan-ledger')
        ORDER BY e.ledger_account_id, j.journal_id, e.line_number
      """);
      for (final row in openingRows) {
        stdout.writeln('DEBUG ENTRY: $row');
      }
      throw StateError(
        'Asset/liability normal-side opening balances are incorrect',
      );
    }
    stdout.writeln(
      'PASS: Opening Balance uses debit-normal Asset and credit-normal Liability directions',
    );
    db.execute('BEGIN');
    db.execute("""
      INSERT INTO ledger_accounts VALUES
        ('b1','invalid-group-ledger','account_asset','EGP','invalid-group','asset'),
        ('b1','wrong-currency-ledger','account_asset','EGP','wrong-currency','asset');
    """);
    expectFailure(
      () => db.execute(
        "INSERT INTO accounts(book_id,account_id,owner_id,member_id,name,group_code,type_code,nature_code,currency_code,ledger_account_id,created_at_utc) VALUES('b1','invalid-group','owner-1','m1','Invalid','savings','cash','asset','EGP','invalid-group-ledger','2026-11-06T18:30:00Z')",
      ),
      'inconsistent Account Group/Type/Nature combination',
    );
    expectFailure(
      () => db.execute(
        "INSERT INTO accounts(book_id,account_id,owner_id,member_id,name,group_code,type_code,nature_code,currency_code,ledger_account_id,created_at_utc) VALUES('b1','wrong-currency','owner-1','m1','Wrong Currency','liquidity','cash','asset','USD','wrong-currency-ledger','2026-11-06T18:30:00Z')",
      ),
      'Account and Ledger Account currency mismatch',
    );
    db.execute(
      "DELETE FROM ledger_accounts WHERE book_id='b1' AND ledger_account_id IN ('invalid-group-ledger','wrong-currency-ledger')",
    );
    db.execute('COMMIT');
    stdout.writeln('PASS: Account classification and mapping currency guards');
    db.execute('BEGIN');
    db.execute("""
      INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,transaction_type,source_code,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc)
        VALUES('b1','recon','reconciliation','recon','balance_reconciliation','manual',200,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO reconciliation_details VALUES('b1','recon','cash',5200,5000,200,'EGP','count','m1');
      INSERT INTO journals(book_id,journal_id,transaction_id,journal_role,status,occurred_at_utc,local_date,time_zone_id,created_at_utc)
        VALUES('b1','j-recon','recon','primary','draft','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO ledger_entries(book_id,journal_id,entry_id,line_number,ledger_account_id,entry_side,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id)
        VALUES('b1','j-recon','re1',0,'cash-ledger','debit',200,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo'),
              ('b1','j-recon','re2',1,'recon-equity-ledger','credit',200,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo');
      UPDATE journals SET status='posted' WHERE journal_id='j-recon';
      UPDATE transactions SET posting_state='posted' WHERE transaction_id='recon';
    """);
    db.execute('COMMIT');
    stdout.writeln(
      'PASS: positive Balance Reconciliation posts through Reconciliation Equity',
    );

    db.execute('BEGIN');
    db.execute("""
      INSERT INTO ledger_accounts VALUES
        ('b1','temp-ledger','account_liability','EGP','temp','liability'),
        ('b2','temp-ledger','account_liability','USD','temp','liability');
      INSERT INTO accounts(book_id,account_id,owner_id,name,group_code,type_code,nature_code,currency_code,account_origin,system_key,ledger_account_id,created_at_utc)
        VALUES('b1','temp','owner-1','Temporary Debt','liabilities','debt','liability','EGP','system','temp_debt_account','temp-ledger','2026-11-06T18:30:00Z'),
              ('b2','temp','owner-2','Temporary Debt','liabilities','debt','liability','USD','system','temp_debt_account','temp-ledger','2026-11-06T18:30:00Z');
    """);
    db.execute(
      "INSERT INTO ledger_accounts VALUES('b1','temp-duplicate-ledger','account_liability','EGP','temp-duplicate','liability')",
    );
    expectFailure(
      () => db.execute(
        "INSERT INTO accounts(book_id,account_id,owner_id,name,group_code,type_code,nature_code,currency_code,account_origin,system_key,ledger_account_id,created_at_utc) VALUES('b1','temp-duplicate','owner-1','Duplicate Temporary Debt','liabilities','debt','liability','EGP','system','temp_debt_account','temp-duplicate-ledger','2026-11-06T18:30:00Z')",
      ),
      'duplicate Temporary Debt system key within one Book',
    );
    db.execute(
      "DELETE FROM ledger_accounts WHERE book_id='b1' AND ledger_account_id='temp-duplicate-ledger'",
    );
    expectFailure(
      () => db.execute("UPDATE accounts SET system_key='temp_debt_old' WHERE book_id='b1' AND account_id='temp'"),
      'Temporary Debt system key mutation',
    );
    expectFailure(
      () => db.execute("UPDATE accounts SET type_code='loan' WHERE book_id='b1' AND account_id='temp'"),
      'Temporary Debt system classification mutation',
    );
    db.execute('COMMIT');
    if (db
            .select(
              "SELECT count(*) AS n FROM accounts WHERE system_key='temp_debt_account'",
            )
            .single['n'] !=
        2) {
      throw StateError('Temporary Debt system account was not unique per Book');
    }
    stdout.writeln(
      'PASS: one Temporary Debt Account per Book; same system key supported across Books',
    );

    db.execute('BEGIN');
    db.execute("""
      INSERT INTO financial_idempotency_receipts VALUES('b1','manual-expense','rollback-key','rollback-fingerprint','operationSucceeded','2026-11-06T18:30:00Z');
      INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc)
        VALUES('b1','unbalanced','manual-expense','op2','expense','manual','cash',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO journals(book_id,journal_id,transaction_id,journal_role,status,occurred_at_utc,local_date,time_zone_id,created_at_utc)
        VALUES('b1','j2','unbalanced','primary','draft','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO ledger_entries(book_id,journal_id,entry_id,line_number,ledger_account_id,entry_side,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id)
        VALUES('b1','j2','e3',0,'expense-ledger','debit',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo'),
              ('b1','j2','e4',1,'cash-ledger','credit',99,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo');
    """);
    expectFailure(
      () => db.execute(
        "UPDATE journals SET status='posted' WHERE journal_id='j2'",
      ),
      'unbalanced journal finalization',
    );
    db.execute('ROLLBACK');
    if (db
            .select(
              "SELECT count(*) AS n FROM transactions WHERE transaction_id='unbalanced'",
            )
            .single['n'] !=
        0) {
      throw StateError('Failed journal finalization left a partial operation');
    }
    if (db.select("SELECT count(*) AS n FROM financial_idempotency_receipts WHERE idempotency_key='rollback-key'").single['n'] != 0) {
      throw StateError('Failed operation left its idempotency receipt committed');
    }
    stdout.writeln(
      'PASS: failed operation transaction rolls back its event and journal',
    );

    expectFailure(
      () => db.execute(
        "UPDATE transactions SET amount_minor=1.5 WHERE transaction_id='tx1'",
      ),
      'posted Transaction amount mutation',
    );
    expectFailure(
      () => db.execute("DELETE FROM transactions WHERE transaction_id='tx1'"),
      'posted Transaction hard delete',
    );
    db.execute("INSERT INTO financial_invalidations VALUES('b1','inv1','tx1','duplicate entry','m1','2026-11-06T18:31:00Z','2026-11-06','Africa/Cairo','manual-invalidation','inv1')");
    expectFailure(
      () => db.execute("UPDATE financial_invalidations SET reason_code='changed' WHERE invalidation_id='inv1'"),
      'Financial Invalidation update',
    );
    expectFailure(
      () => db.execute("DELETE FROM financial_invalidations WHERE invalidation_id='inv1'"),
      'Financial Invalidation deletion',
    );
    expectFailure(
      () => db.execute(
        "UPDATE ledger_entries SET amount_minor=199999 WHERE entry_id='e1'",
      ),
      'posted Ledger Entry mutation',
    );
    expectFailure(
      () => db.execute("UPDATE chart_accounts SET normal_side='credit' WHERE chart_account_id='account_asset'"),
      'shared Chart Account mutation',
    );
    expectFailure(
      () => db.execute("UPDATE ledger_accounts SET chart_account_id='account_liability' WHERE ledger_account_id='cash-ledger'"),
      'Ledger Account mapping mutation after posting',
    );
    expectFailure(
      () => db.execute("UPDATE accounts SET owner_id='owner-2' WHERE account_id='cash'"),
      'Account ownership mutation after posting',
    );
    expectFailure(
      () => db.execute(
        "INSERT INTO financial_idempotency_receipts VALUES('b1','manual-expense','k','fp','operationSucceeded','2026-11-06T18:30:00Z'); INSERT INTO financial_idempotency_receipts VALUES('b1','manual-expense','k','other','operationSucceeded','2026-11-06T18:30:00Z')",
      ),
      'idempotency key fingerprint conflict',
    );
    if (db.select("SELECT count(*) AS n FROM financial_idempotency_receipts WHERE book_id='b1' AND operation_namespace='manual-expense' AND idempotency_key='k' AND request_fingerprint='fp'").single['n'] != 1) {
      throw StateError('Initial idempotency receipt was not retained');
    }
    db.execute("INSERT INTO idempotency_transactions VALUES('b1','manual-expense','k',0,'tx1')");
    db.execute("INSERT INTO idempotency_balance_changes VALUES('b1','manual-expense','k',0,'cash','EGP',-200000)");
    expectFailure(
      () => db.execute("INSERT INTO idempotency_balance_changes VALUES('b1','manual-expense','k',1,'cash','USD',-200000)"),
      'idempotency balance change currency must match Account currency',
    );
    if (db
            .select(
              "SELECT count(*) AS n FROM currencies WHERE code='KWD' AND minor_unit_scale=3",
            )
            .single['n'] !=
        1) {
      throw StateError('KWD scale seed missing');
    }
    final launchScales = db
        .select(
          "SELECT count(*) AS n FROM currencies WHERE code IN ('EGP','USD','EUR','SAR','AED') AND minor_unit_scale=2 AND input_enabled=1",
        )
        .single['n'];
    if (launchScales != 5)
      throw StateError('Launch currency scale definitions are incomplete');
    expectFailure(
      () => db.execute(
        "INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b2','cross-book','manual-expense','op3','expense','manual','cash',100,'USD','2026-11-06T18:30:00Z','2026-11-06','UTC','2026-11-06T18:30:00Z')",
      ),
      'cross-Book account reference',
    );
    stdout.writeln(
      'PASS: currency scale seed, cross-Book FK, immutability and idempotency checks',
    );
    db.dispose();
    disposed = true;
    final reopened = sqlite3.open('${tempDir.path}/schema.sqlite');
    try {
      final replay = reopened.select("""
        SELECT r.request_fingerprint, i.transaction_id
        FROM financial_idempotency_receipts r
        JOIN idempotency_transactions i USING(book_id,operation_namespace,idempotency_key)
        WHERE r.book_id='b1' AND r.operation_namespace='manual-expense' AND r.idempotency_key='k'
      """).single;
      if (replay['request_fingerprint'] != 'fp' || replay['transaction_id'] != 'tx1') {
        throw StateError('Idempotency replay result did not survive database reopen');
      }
    } finally {
      reopened.dispose();
    }
    stdout.writeln('PASS: durable idempotency receipt and Transaction result survive database reopen');
  } finally {
    if (!disposed) db.dispose();
    tempDir.deleteSync(recursive: true);
  }
}
