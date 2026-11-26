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
  final schema = File('$root/docs/implementation/schema_v4_core_d2_candidate.sql');
  final tempDir = Directory.systemTemp.createTempSync('wafferly_schema_v4_');
  final db = sqlite3.open('${tempDir.path}/schema.sqlite');
  var disposed = false;
  try {
    db.execute(schema.readAsStringSync());
    if (db.select('PRAGMA foreign_keys').single['foreign_keys'] != 1) {
      throw StateError('Foreign key enforcement is off');
    }
    stdout.writeln('PASS: schema DDL executes; foreign keys enabled');
    final accountColumns = db.select('PRAGMA table_info(accounts)')
        .map((row) => row['name'] as String).toSet();
    if (accountColumns.contains('owner_id') || accountColumns.contains('member_id')) {
      throw StateError('Ambiguous Account owner/member columns remain in successor schema');
    }
    final bookColumns = db.select('PRAGMA table_info(books)')
        .map((row) => row['name'] as String).toSet();
    if (!bookColumns.contains('owner_principal_id')) {
      throw StateError('Book owner is not represented by owner_principal_id');
    }
    expectFailure(
      () => db.execute("INSERT INTO books(book_id,owner_principal_id,name,base_currency_code,time_zone_id,created_at_utc) VALUES('bad-book','missing-principal','Bad','EGP','UTC','2026-11-06T18:30:00Z')"),
      'Book owner must reference an existing Principal',
    );
    final reconciliationColumns = db.select('PRAGMA table_info(reconciliation_details)')
        .map((row) => row['name'] as String).toSet();
    if (reconciliationColumns.contains('actor_member_id') || reconciliationColumns.contains('initiated_by_principal_id')) {
      throw StateError('Reconciliation detail duplicates parent Transaction provenance');
    }
    final correctionColumns = db.select('PRAGMA table_info(financial_corrections)')
        .map((row) => row['name'] as String).toSet();
    final invalidationColumns = db.select('PRAGMA table_info(financial_invalidations)')
        .map((row) => row['name'] as String).toSet();
    if (!correctionColumns.contains('initiated_by_principal_id') || correctionColumns.contains('actor_member_id')) {
      throw StateError('Correction initiator mapping is missing or duplicates Member Actor');
    }
    if (!invalidationColumns.contains('initiated_by_principal_id') || invalidationColumns.contains('actor_member_id')) {
      throw StateError('Invalidation initiator mapping is missing or duplicates Member Actor');
    }
    final transactionColumns = db.select('PRAGMA table_info(transactions)')
        .map((row) => row['name'] as String).toSet();
    if (!transactionColumns.contains('initiated_by_principal_id') || !transactionColumns.contains('actor_member_id')) {
      throw StateError('Transaction must store Principal initiator and selected Member Actor separately');
    }
    stdout.writeln('PASS: Principal FK, Account field separation, separate Transaction identities and normalized reconciliation provenance');
    db.execute('BEGIN');
    db.execute("""
      INSERT INTO principals VALUES
        ('principal-1','2026-11-06T18:30:00Z'),
        ('principal-2','2026-11-06T18:30:00Z');
      INSERT INTO books(book_id,owner_principal_id,name,base_currency_code,time_zone_id,created_at_utc) VALUES
        ('b1','principal-1','Personal','EGP','Africa/Cairo','2026-11-06T18:30:00Z'),
        ('b2','principal-2','Family','USD','UTC','2026-11-06T18:30:00Z'),
        ('b3','principal-1','Second Personal','EGP','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO members VALUES ('b1','m1','Owner','active');
      INSERT INTO ledger_accounts VALUES
        ('b1','cash-ledger','account_asset','EGP','cash','asset'),
        ('b1','loan-ledger','account_liability','EGP','loan','liability'),
        ('b1','expense-ledger','expense','EGP',NULL,NULL);
      INSERT INTO accounts(book_id,account_id,name,group_code,type_code,nature_code,currency_code,account_origin,ledger_account_id,created_at_utc) VALUES('b1','cash','Cash','liquidity','cash','asset','EGP','user','cash-ledger','2026-11-06T18:30:00Z');
      INSERT INTO accounts(book_id,account_id,name,group_code,type_code,nature_code,currency_code,account_origin,ledger_account_id,created_at_utc) VALUES('b1','loan','Loan','liabilities','loan','liability','EGP','user','loan-ledger','2026-11-06T18:30:00Z');
      INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,initiated_by_principal_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,actor_member_id,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','tx1','manual-expense','op1','principal-1','expense','manual','cash',200000,'EGP','m1','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO journals(book_id,journal_id,transaction_id,journal_role,status,occurred_at_utc,local_date,time_zone_id,created_at_utc)
        VALUES('b1','j1','tx1','primary','draft','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO ledger_entries(book_id,journal_id,entry_id,line_number,ledger_account_id,entry_side,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id)
        VALUES('b1','j1','e1',0,'expense-ledger','debit',200000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo'),
              ('b1','j1','e2',1,'cash-ledger','credit',200000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo');
      UPDATE journals SET status='posted' WHERE book_id='b1' AND journal_id='j1';
      UPDATE transactions SET posting_state='posted' WHERE book_id='b1' AND transaction_id='tx1';
    """);
    db.execute('COMMIT');
    if (db.select("SELECT count(*) AS n FROM books WHERE owner_principal_id='principal-1'").single['n'] != 2) {
      throw StateError('One Principal could not own multiple Books');
    }
    stdout.writeln('PASS: one Principal can own multiple Books');
    db.execute("UPDATE books SET time_zone_id='UTC' WHERE book_id='b1'");
    final eventSnapshot = db.select("SELECT local_date,time_zone_id FROM transactions WHERE transaction_id='tx1'").single;
    if (eventSnapshot['local_date'] != '2026-11-06' || eventSnapshot['time_zone_id'] != 'Africa/Cairo') {
      throw StateError('Transaction local-date/timezone snapshot changed with Book timezone');
    }
    db.execute("UPDATE books SET time_zone_id='Africa/Cairo' WHERE book_id='b1'");
    stdout.writeln('PASS: stored event local-date/timezone snapshot is stable after Book timezone change');
    db.execute("INSERT INTO schedule_occurrence_keys VALUES('b1','rule-1','date:2026-11-06','Africa/Cairo','occ-1')");
    expectFailure(
      () => db.execute("INSERT INTO schedule_occurrence_keys VALUES('b1','rule-1','date:2026-11-06','Africa/Cairo','occ-2')"),
      'duplicate schedule rule/canonical slot identity',
    );
    stdout.writeln(
      'PASS: balanced 2,000 EGP Expense posts with matching ledger entries',
    );
    expectFailure(
      () => db.execute("INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','missing-initiator','manual-expense','op-no-principal','expense','manual','cash',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')"),
      'Transaction requires an initiating Principal',
    );
    final transactionIdentity = db.select("SELECT actor_member_id, initiated_by_principal_id FROM transactions WHERE transaction_id='tx1'").single;
    if (transactionIdentity['actor_member_id'] != 'm1' || transactionIdentity['initiated_by_principal_id'] != 'principal-1') {
      throw StateError('Selected Member Actor and initiating Principal were conflated');
    }
    expectFailure(
      () => db.execute("INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,initiated_by_principal_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','bad-principal','manual-expense','op-bad-principal','missing-principal','expense','manual','cash',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')"),
      'Transaction initiator must reference an existing Principal',
    );
    db.execute("INSERT INTO members VALUES('b2','m2','Family member','active')");
    expectFailure(
      () => db.execute("INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,initiated_by_principal_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,actor_member_id,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','cross-book-member','manual-expense','op-cross-member','principal-1','expense','manual','cash',100,'EGP','m2','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')"),
      'Transaction Selected Member Actor must belong to the same Book',
    );
    stdout.writeln('PASS: Principal initiator FK and Book-scoped Selected Member Actor FK');
    db.execute(
      "INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,initiated_by_principal_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','draft-check','manual-expense','op-draft','principal-1','expense','manual','cash',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')",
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
        "INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,initiated_by_principal_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','out-of-range','manual-expense','op-range','principal-1','expense','manual','cash',9000000000000001,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')",
      ),
      'out-of-range integer on insert',
    );
    expectFailure(
      () => db.execute(
        "INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,initiated_by_principal_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','real-insert','manual-expense','op-real','principal-1','expense','manual','cash',1.25,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z')",
      ),
      'REAL amount on insert',
    );

    db.execute('BEGIN');
    db.execute("""
      INSERT INTO ledger_accounts VALUES
        ('b1','opening-equity-ledger','opening_balance_equity','EGP',NULL,NULL),
        ('b1','recon-equity-ledger','balance_reconciliation_equity','EGP',NULL,NULL);
      INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,initiated_by_principal_id,transaction_type,source_code,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','open-asset','opening','open-asset','principal-1','initial_balance','manual',5000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z'),
              ('b1','open-liability','opening','open-liability','principal-1','initial_balance','manual',3000,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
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
    if (assetBalance != -195000 || liabilityBalance != 3000) {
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
        "INSERT INTO accounts(book_id,account_id,name,group_code,type_code,nature_code,currency_code,ledger_account_id,created_at_utc) VALUES('b1','invalid-group','Invalid','savings','cash','asset','EGP','invalid-group-ledger','2026-11-06T18:30:00Z')",
      ),
      'inconsistent Account Group/Type/Nature combination',
    );
    expectFailure(
      () => db.execute(
        "INSERT INTO accounts(book_id,account_id,name,group_code,type_code,nature_code,currency_code,ledger_account_id,created_at_utc) VALUES('b1','wrong-currency','Wrong Currency','liquidity','cash','asset','USD','wrong-currency-ledger','2026-11-06T18:30:00Z')",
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
      INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,initiated_by_principal_id,transaction_type,source_code,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','recon','reconciliation','recon','principal-1','balance_reconciliation','manual',200,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
      INSERT INTO reconciliation_details VALUES('b1','recon','cash',5200,5000,200,'EGP','count');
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
      INSERT INTO accounts(book_id,account_id,name,group_code,type_code,nature_code,currency_code,account_origin,system_key,ledger_account_id,created_at_utc) VALUES('b1','temp','Temporary Debt','liabilities','debt','liability','EGP','system','temp_debt_account','temp-ledger','2026-11-06T18:30:00Z'),
              ('b2','temp','Temporary Debt','liabilities','debt','liability','USD','system','temp_debt_account','temp-ledger','2026-11-06T18:30:00Z');
    """);
    db.execute(
      "INSERT INTO ledger_accounts VALUES('b1','temp-duplicate-ledger','account_liability','EGP','temp-duplicate','liability')",
    );
    expectFailure(
      () => db.execute(
        "INSERT INTO accounts(book_id,account_id,name,group_code,type_code,nature_code,currency_code,account_origin,system_key,ledger_account_id,created_at_utc) VALUES('b1','temp-duplicate','Duplicate Temporary Debt','liabilities','debt','liability','EGP','system','temp_debt_account','temp-duplicate-ledger','2026-11-06T18:30:00Z')",
      ),
      'duplicate Temporary Debt system key within one Book',
    );
    db.execute(
      "DELETE FROM ledger_accounts WHERE book_id='b1' AND ledger_account_id='temp-duplicate-ledger'",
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
      INSERT INTO financial_idempotency_receipts VALUES('b1','manual-expense','rollback-key','principal-1','rollback-fingerprint','operationSucceeded','2026-11-06T18:30:00Z');
      INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,initiated_by_principal_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b1','unbalanced','manual-expense','op2','principal-1','expense','manual','cash',100,'EGP','2026-11-06T18:30:00Z','2026-11-06','Africa/Cairo','2026-11-06T18:30:00Z');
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
    expectFailure(
      () => db.execute("UPDATE transactions SET initiated_by_principal_id='principal-2' WHERE transaction_id='tx1'"),
      'posted Transaction initiator mutation',
    );
    db.execute("INSERT INTO financial_invalidations VALUES('b1','inv1','tx1','duplicate entry','principal-1','2026-11-06T18:31:00Z','2026-11-06','Africa/Cairo','manual-invalidation','inv1')");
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
      () => db.execute("UPDATE accounts SET nature_code='liability' WHERE account_id='cash'"),
      'Account financial classification mutation after posting',
    );
    // DDL proves scoped receipt uniqueness only. Fingerprint comparison and
    // same-key replay/conflict decisions belong to the repository/Engine tests.
    expectFailure(
      () => db.execute(
        "INSERT INTO financial_idempotency_receipts VALUES('b1','manual-expense','k','principal-1','fp','operationSucceeded','2026-11-06T18:30:00Z'); INSERT INTO financial_idempotency_receipts VALUES('b1','manual-expense','k','principal-1','other','operationSucceeded','2026-11-06T18:30:00Z')",
      ),
      'duplicate scoped idempotency receipt key is rejected',
    );
    if (db.select("SELECT count(*) AS n FROM financial_idempotency_receipts WHERE book_id='b1' AND operation_namespace='manual-expense' AND idempotency_key='k' AND request_fingerprint='fp'").single['n'] != 1) {
      throw StateError('Initial idempotency receipt was not retained');
    }
    db.execute("INSERT INTO idempotency_transactions VALUES('b1','manual-expense','k',0,'tx1')");
    db.execute("INSERT INTO financial_idempotency_receipts VALUES('b1','manual-expense','wrong-initiator','principal-2','fp-other','operationSucceeded','2026-11-06T18:30:00Z')");
    expectFailure(
      () => db.execute("INSERT INTO idempotency_transactions VALUES('b1','manual-expense','wrong-initiator',0,'tx1')"),
      'receipt initiator must match referenced Transaction initiator',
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
        "INSERT INTO transactions(book_id,transaction_id,operation_namespace,operation_id,initiated_by_principal_id,transaction_type,source_code,from_account_id,amount_minor,currency_code,occurred_at_utc,local_date,time_zone_id,created_at_utc) VALUES('b2','cross-book','manual-expense','op3','principal-2','expense','manual','cash',100,'USD','2026-11-06T18:30:00Z','2026-11-06','UTC','2026-11-06T18:30:00Z')",
      ),
      'cross-Book account reference',
    );
    stdout.writeln(
      'PASS: currency scale seed, cross-Book FK, immutability and receipt uniqueness checks',
    );
    db.dispose();
    disposed = true;
    final reopened = sqlite3.open('${tempDir.path}/schema.sqlite');
    try {
      final replay = reopened.select("""
        SELECT r.request_fingerprint, r.initiated_by_principal_id, i.transaction_id
        FROM financial_idempotency_receipts r
        JOIN idempotency_transactions i USING(book_id,operation_namespace,idempotency_key)
        WHERE r.book_id='b1' AND r.operation_namespace='manual-expense' AND r.idempotency_key='k'
      """).single;
      if (replay['request_fingerprint'] != 'fp' || replay['initiated_by_principal_id'] != 'principal-1' || replay['transaction_id'] != 'tx1') {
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
