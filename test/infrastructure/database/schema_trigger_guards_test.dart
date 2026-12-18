// Phase 3 gate evidence, chunk G1b: C3 (the 39 triggers without a rejection
// test of their own, and the posted_ledger_entries view) and the schema half
// of B8. Test-only, against the real generated baseline schema on file-backed
// temp databases; plan:
// docs/implementation/PHASE3_GATE_CLOSING_PLAN_2026-12-18.md §3.
import 'package:flutter_test/flutter_test.dart';

import 'support/schema_fixture.dart';

/// One write that [trigger] must reject with its own [message].
final class _Case {
  const _Case(
    this.trigger,
    this.message, {
    required this.write,
    required this.table,
    this.setup,
    this.label,
  });

  final String trigger;
  final String message;
  final Future<void> Function(SchemaFixture fx)? setup;
  final Future<void> Function(SchemaFixture fx) write;

  /// The table whose rows must be unchanged after the rejection.
  final String table;

  /// Set when one trigger has several cases.
  final String? label;

  String get name => label == null ? trigger : '$trigger: $label';
}

/// Triggers whose rejection tests are in od02_trigger_behavior_test.dart and
/// schema_catalog_constraints_test.dart.
const _coveredElsewhere = {
  'transaction_account_currency_and_semantics_update',
  'reconciliation_currency_guard',
  'financial_correction_receipt_initiator_guard',
  'financial_invalidation_receipt_initiator_guard',
  'ledger_entry_immutable_after_post_insert',
  'ledger_entry_draft_only_insert',
  'journal_posting_validation',
  'tracking_start_positive_result_guard_update',
  'tracking_start_positive_no_downgrade_after_post',
  'tracking_start_account_identity_immutable',
  'transaction_account_currency_insert',
  'account_types_no_update',
  'account_types_no_delete',
  'operation_namespaces_no_update',
  'operation_namespaces_no_delete',
  'account_classification_immutable_after_post',
  'system_account_classification_immutable',
  'transaction_receipt_initiator_guard',
  'idempotency_transaction_result_guard',
  'idempotency_opening_balance_tracking_start_guard',
};

// ---------------------------------------------------------------------------
// Setups
// ---------------------------------------------------------------------------

Future<void> _postedExpense(SchemaFixture fx) =>
    fx.postedExpense('t1', operationId: 'op1');

/// Draft Expense `t1` of operation `op1`; no Journal.
Future<void> _draftExpense(
  SchemaFixture fx, {
  String id = 't1',
  String operationId = 'op1',
  bool withReceipt = true,
}) async {
  if (withReceipt) await fx.receipt('expense', operationId);
  await fx.draftTransaction(
    id,
    type: 'expense',
    operationId: operationId,
    from: 'cash1',
    category: 'food',
  );
}

/// Draft Expense `t1` with a balanced draft primary Journal `j_t1`.
Future<void> _draftExpenseWithJournal(
  SchemaFixture fx, {
  String id = 't1',
  String operationId = 'op1',
  bool withReceipt = true,
}) async {
  await _draftExpense(
    fx,
    id: id,
    operationId: operationId,
    withReceipt: withReceipt,
  );
  await fx.journal('j_$id', id);
  await fx.entry('j_$id', 0, 'la_expense', 'debit', 1000);
  await fx.entry('j_$id', 1, 'la_cash1', 'credit', 1000);
}

/// The Journal is posted, the Transaction is still draft.
Future<void> _journalPostedOnly(SchemaFixture fx) async {
  await _draftExpenseWithJournal(fx);
  await fx.postJournal('j_t1');
}

Future<void> _openingBalance(SchemaFixture fx) =>
    fx.accountWithOpeningBalance('ob1', amount: 5000);

/// Draft Opening Balance Transaction `t_ob` of 1000 EGP; no details.
Future<void> _draftOpeningBalance(SchemaFixture fx) async {
  await fx.receipt('opening_balance', 'op_ob');
  await fx.draftTransaction(
    't_ob',
    type: 'initial_balance',
    namespace: 'opening_balance',
    operationId: 'op_ob',
  );
}

Future<void> _openingDetails(SchemaFixture fx, {int amount = 1000}) => fx.sql(
  'INSERT INTO opening_balance_details(book_id, transaction_id, account_id, '
  'amount_minor, currency_code, effective_at_utc, local_date, time_zone_id) '
  "VALUES ('b1', 't_ob', 'cash1', ?, 'EGP', ?, ?, ?)",
  [amount, fxOccurredAt, fxLocalDate, fxTimeZone],
);

/// Posted reconciliation `t_rec`: a surplus of 500 on `cash1`.
Future<void> _postedReconciliation(SchemaFixture fx) async {
  await fx.receipt('expense', 'op_rec');
  await fx.draftTransaction(
    't_rec',
    type: 'balance_reconciliation',
    operationId: 'op_rec',
    amount: 500,
  );
  await fx.sql(
    'INSERT INTO reconciliation_details(book_id, transaction_id, '
    'target_account_id, observed_minor, reference_minor, difference_minor, '
    "currency_code, reason_code) VALUES ('b1', 't_rec', 'cash1', 1500, 1000, "
    "500, 'EGP', 'count')",
  );
  await fx.journal('j_rec', 't_rec');
  await fx.entry('j_rec', 0, 'la_cash1', 'debit', 500);
  await fx.entry('j_rec', 1, 'la_bre', 'credit', 500);
  await fx.postJournal('j_rec');
  await fx.postTransaction('t_rec');
}

/// Posted `t1`, plus what a Correction (`t_repl`, `op_corr`) and an
/// Invalidation (`op_inv`) of it need.
Future<void> _correctable(SchemaFixture fx) async {
  await _postedExpense(fx);
  await _draftExpense(fx, id: 't_repl', operationId: 'op_corr');
  await fx.receipt('expense', 'op_inv');
}

Future<void> _insertCorrection(SchemaFixture fx) => fx.sql(
  'INSERT INTO financial_corrections(book_id, correction_id, '
  'original_transaction_id, replacement_transaction_id, reason_code, '
  'initiated_by_principal_id, occurred_at_utc, local_date, time_zone_id, '
  "operation_namespace, operation_id) VALUES ('b1', 'c1', 't1', 't_repl', "
  "'typo', 'p1', ?, ?, ?, 'expense', 'op_corr')",
  [fxOccurredAt, fxLocalDate, fxTimeZone],
);

Future<void> _insertInvalidation(SchemaFixture fx) => fx.sql(
  'INSERT INTO financial_invalidations(book_id, invalidation_id, '
  'original_transaction_id, reason_code, initiated_by_principal_id, '
  'occurred_at_utc, local_date, time_zone_id, operation_namespace, '
  "operation_id) VALUES ('b1', 'i1', 't1', 'duplicate', 'p1', ?, ?, ?, "
  "'expense', 'op_inv')",
  [fxOccurredAt, fxLocalDate, fxTimeZone],
);

Future<void> _corrected(SchemaFixture fx) async {
  await _correctable(fx);
  await _insertCorrection(fx);
}

Future<void> _invalidated(SchemaFixture fx) async {
  await _correctable(fx);
  await _insertInvalidation(fx);
}

Future<void> _systemCategory(SchemaFixture fx) => fx.sql(
  'INSERT INTO categories(book_id, category_id, name, category_origin, '
  "system_key, created_at_utc) VALUES ('b1', 'uncat', 'Uncategorized', "
  "'system', 'uncategorized', '$fxCreatedAt')",
);

// ---------------------------------------------------------------------------
// C3 cases
// ---------------------------------------------------------------------------

Future<void> Function(SchemaFixture) _sql(String statement) =>
    (fx) => fx.sql(statement);

final _cases = <_Case>[
  // ---- Receipts and results.
  _Case(
    'idempotency_receipt_no_update',
    'Idempotency receipts are immutable',
    setup: (fx) => fx.receipt('expense', 'op1'),
    write: _sql(
      "UPDATE financial_idempotency_receipts SET request_fingerprint = 'x'",
    ),
    table: 'financial_idempotency_receipts',
  ),
  _Case(
    'idempotency_receipt_no_delete',
    'Idempotency receipts are durable',
    setup: (fx) => fx.receipt('expense', 'op1'),
    write: _sql('DELETE FROM financial_idempotency_receipts'),
    table: 'financial_idempotency_receipts',
  ),
  _Case(
    'idempotency_transaction_no_update',
    'Idempotency results are immutable',
    setup: _postedExpense,
    write: _sql('UPDATE idempotency_transactions SET ordinal = 2'),
    table: 'idempotency_transactions',
  ),
  _Case(
    'idempotency_transaction_no_delete',
    'Idempotency results are durable',
    setup: _postedExpense,
    write: _sql('DELETE FROM idempotency_transactions'),
    table: 'idempotency_transactions',
  ),

  // ---- Transactions.
  _Case(
    'transaction_insert_must_be_draft',
    'Transaction must be inserted as draft and posted through the validated '
        'transition',
    setup: (fx) => fx.receipt('expense', 'op1'),
    write: _sql(
      'INSERT INTO transactions(book_id, transaction_id, '
      'operation_namespace, operation_id, transaction_type, source_code, '
      'from_account_id, amount_minor, currency_code, category_id, '
      'initiated_by_principal_id, occurred_at_utc, local_date, time_zone_id, '
      "created_at_utc, posting_state) VALUES ('b1', 't1', 'expense', 'op1', "
      "'expense', 'test', 'cash1', 1000, 'EGP', 'food', 'p1', "
      "'$fxOccurredAt', '$fxLocalDate', '$fxTimeZone', '$fxCreatedAt', "
      "'posted')",
    ),
    table: 'transactions',
  ),
  _Case(
    'transaction_post_requires_journal',
    'Transaction cannot post without a posted primary/replacement Journal',
    label: 'no Journal',
    setup: _draftExpense,
    write: (fx) => fx.postTransaction('t1'),
    table: 'transactions',
  ),
  _Case(
    'transaction_post_requires_journal',
    'Transaction cannot post without a posted primary/replacement Journal',
    label: 'the primary Journal is still draft',
    setup: _draftExpenseWithJournal,
    write: (fx) => fx.postTransaction('t1'),
    table: 'transactions',
  ),
  _Case(
    'transaction_frozen_after_journal_post',
    'Transaction event data is immutable after its Journal is posted',
    setup: _journalPostedOnly,
    write: _sql("UPDATE transactions SET note = 'changed'"),
    table: 'transactions',
  ),
  _Case(
    'transaction_immutable_when_posted',
    'posted Transaction is immutable',
    setup: _postedExpense,
    // posting_state is not a column of the overlapping frozen-data trigger.
    write: _sql("UPDATE transactions SET posting_state = 'draft'"),
    table: 'transactions',
  ),
  _Case(
    'transaction_no_delete_when_posted',
    'posted Transaction cannot be hard-deleted',
    setup: _postedExpense,
    write: _sql('DELETE FROM transactions'),
    table: 'transactions',
  ),
  _Case(
    'transaction_operation_identity_immutable',
    'Transaction and logical operation identities are immutable',
    setup: _draftExpense,
    write: _sql("UPDATE transactions SET initiated_by_principal_id = 'p2'"),
    table: 'transactions',
  ),

  // ---- Journals and entries.
  _Case(
    'journal_insert_must_be_draft',
    'Journal must be inserted as draft and posted through the validated '
        'transition',
    setup: _draftExpense,
    write: _sql(
      'INSERT INTO journals(book_id, journal_id, transaction_id, '
      'journal_role, status, occurred_at_utc, local_date, time_zone_id, '
      "created_at_utc) VALUES ('b1', 'j1', 't1', 'primary', 'posted', "
      "'$fxOccurredAt', '$fxLocalDate', '$fxTimeZone', '$fxCreatedAt')",
    ),
    table: 'journals',
  ),
  _Case(
    'posted_journal_immutable',
    'posted Journal is immutable',
    setup: _postedExpense,
    write: _sql("UPDATE journals SET time_zone_id = 'UTC'"),
    table: 'journals',
  ),
  _Case(
    'posted_journal_no_delete',
    'posted Journal cannot be deleted',
    setup: _postedExpense,
    write: _sql('DELETE FROM journals'),
    table: 'journals',
  ),
  _Case(
    'ledger_entry_draft_only_update_validation',
    'Ledger Entries may only be updated inside a draft Journal',
    // Moving a draft entry keeps the overlapping posted-entry trigger silent:
    // it looks only at the old Journal.
    label: 'a draft entry moved into a posted Journal',
    setup: (fx) async {
      await _postedExpense(fx);
      await _draftExpenseWithJournal(fx, id: 't2', operationId: 'op2');
    },
    write: _sql(
      "UPDATE ledger_entries SET journal_id = 'j_t1', line_number = 9 "
      "WHERE entry_id = 'j_t2-0'",
    ),
    table: 'ledger_entries',
  ),
  _Case(
    'ledger_entry_draft_only_update_validation',
    'Ledger Account book/currency mismatch',
    label: 'a Ledger Account of another currency',
    setup: _draftExpenseWithJournal,
    write: _sql(
      "UPDATE ledger_entries SET ledger_account_id = 'la_usd1' "
      "WHERE entry_id = 'j_t1-1'",
    ),
    table: 'ledger_entries',
  ),
  _Case(
    'ledger_entry_draft_only_update_validation',
    'Transaction, Journal and Ledger date snapshot mismatch',
    label: 'another local date',
    setup: _draftExpenseWithJournal,
    write: _sql(
      "UPDATE ledger_entries SET local_date = '2026-01-02' "
      "WHERE entry_id = 'j_t1-1'",
    ),
    table: 'ledger_entries',
  ),
  _Case(
    'ledger_entry_immutable_after_post_delete',
    'posted Ledger Entry cannot be deleted',
    setup: _postedExpense,
    write: _sql('DELETE FROM ledger_entries'),
    table: 'ledger_entries',
  ),

  // ---- Opening Balance and Reconciliation.
  _Case(
    'opening_balance_currency_guard',
    'Opening Balance detail does not match transaction/account snapshot',
    setup: _draftOpeningBalance,
    write: (fx) => _openingDetails(fx, amount: 999),
    table: 'opening_balance_details',
  ),
  _Case(
    'opening_details_immutable_after_post',
    'posted Opening Balance details are immutable',
    setup: _openingBalance,
    write: _sql('UPDATE opening_balance_details SET amount_minor = 1'),
    table: 'opening_balance_details',
  ),
  _Case(
    'opening_details_no_delete_after_post',
    'posted Opening Balance details cannot be deleted',
    setup: _openingBalance,
    write: _sql('DELETE FROM opening_balance_details'),
    table: 'opening_balance_details',
  ),
  _Case(
    'tracking_start_positive_result_guard_insert',
    'positive Tracking Start must reference its Account posted Opening '
        'Balance D-13 result',
    setup: _openingBalance,
    // A new Account that claims the Opening Balance result of `ob1`.
    write: (fx) => fx.db.transaction(() async {
      await fx.insertAccountRows(
        'thief',
        type: 'cash',
        group: 'liquidity',
        nature: 'asset',
      );
      await fx.trackingStart(
        'thief',
        state: 'positive_confirmed',
        namespace: 'opening_balance',
        operationId: 'ob_ob1',
        ordinal: 1,
      );
    }),
    table: 'tracking_starts',
  ),
  _Case(
    'reconciliation_details_immutable_after_post',
    'posted Reconciliation details are immutable',
    setup: _postedReconciliation,
    write: _sql("UPDATE reconciliation_details SET reason_code = 'other'"),
    table: 'reconciliation_details',
  ),
  _Case(
    'reconciliation_details_no_delete_after_post',
    'posted Reconciliation details cannot be deleted',
    setup: _postedReconciliation,
    write: _sql('DELETE FROM reconciliation_details'),
    table: 'reconciliation_details',
  ),

  // ---- Corrections and Invalidations.
  _Case(
    'financial_corrections_no_update',
    'Financial Corrections are append-only',
    setup: _corrected,
    write: _sql("UPDATE financial_corrections SET reason_code = 'other'"),
    table: 'financial_corrections',
  ),
  _Case(
    'financial_corrections_no_delete',
    'Financial Corrections are append-only',
    setup: _corrected,
    write: _sql('DELETE FROM financial_corrections'),
    table: 'financial_corrections',
  ),
  _Case(
    'financial_invalidations_no_update',
    'Financial Invalidations are append-only',
    setup: _invalidated,
    write: _sql("UPDATE financial_invalidations SET reason_code = 'other'"),
    table: 'financial_invalidations',
  ),
  _Case(
    'financial_invalidations_no_delete',
    'Financial Invalidations are append-only',
    setup: _invalidated,
    write: _sql('DELETE FROM financial_invalidations'),
    table: 'financial_invalidations',
  ),
  const _Case(
    'correction_terminal_source_guard',
    'original Transaction already invalidated',
    setup: _invalidated,
    write: _insertCorrection,
    table: 'financial_corrections',
  ),
  const _Case(
    'invalidation_terminal_source_guard',
    'original Transaction already corrected',
    setup: _corrected,
    write: _insertInvalidation,
    table: 'financial_invalidations',
  ),

  // ---- Accounts and ledger mapping.
  _Case(
    'account_ledger_currency_insert',
    'Account and Ledger Account currencies must match',
    write: (fx) => fx.db.transaction(() async {
      await fx.sql(
        'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
        'chart_account_id, currency_code, linked_account_id, '
        "linked_account_nature) VALUES ('b1', 'la_new', 'account_asset', "
        "'USD', 'new', 'asset')",
      );
      await fx.sql(
        'INSERT INTO accounts(book_id, account_id, name, group_code, '
        'type_code, nature_code, currency_code, ledger_account_id, '
        "created_at_utc) VALUES ('b1', 'new', 'New', 'liquidity', 'cash', "
        "'asset', 'EGP', 'la_new', '$fxCreatedAt')",
      );
      await fx.trackingStart('new');
    }),
    table: 'accounts',
  ),
  _Case(
    'account_ledger_currency_update',
    'Account and Ledger Account currencies must match',
    write: _sql(
      "UPDATE accounts SET currency_code = 'USD' WHERE account_id = 'cash1'",
    ),
    table: 'accounts',
  ),
  _Case(
    'account_system_identity_immutable',
    'Account system identity is immutable',
    write: _sql(
      "UPDATE accounts SET account_origin = 'system', system_key = 'other' "
      "WHERE account_id = 'cash1'",
    ),
    table: 'accounts',
  ),
  _Case(
    'ledger_account_mapping_nature_insert',
    'user Ledger Account must use matching shared asset/liability Chart '
        'Account',
    // The linked Account is missing too, but that FK is deferred to COMMIT.
    write: _sql(
      'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
      'chart_account_id, currency_code, linked_account_id, '
      "linked_account_nature) VALUES ('b1', 'la_new', 'account_liability', "
      "'EGP', 'new', 'asset')",
    ),
    table: 'ledger_accounts',
  ),
  _Case(
    'ledger_account_mapping_update_guard',
    'user Ledger Account must use matching shared asset/liability Chart '
        'Account',
    label: 'a Chart Account of the other nature',
    write: _sql(
      "UPDATE ledger_accounts SET chart_account_id = 'account_liability' "
      "WHERE ledger_account_id = 'la_cash1'",
    ),
    table: 'ledger_accounts',
  ),
  _Case(
    'ledger_account_mapping_update_guard',
    'Ledger Account mapping cannot diverge from its Account',
    label: 'a currency other than its Account',
    write: _sql(
      "UPDATE ledger_accounts SET currency_code = 'USD' "
      "WHERE ledger_account_id = 'la_cash1'",
    ),
    table: 'ledger_accounts',
  ),
  _Case(
    'ledger_account_mapping_update_guard',
    'Ledger Account mapping is immutable after posted history',
    label: 'an unlinked Ledger Account with posted entries',
    setup: _postedExpense,
    write: _sql(
      "UPDATE ledger_accounts SET currency_code = 'USD' "
      "WHERE ledger_account_id = 'la_expense'",
    ),
    table: 'ledger_accounts',
  ),

  // ---- Reference and identity.
  _Case(
    'book_id_immutable',
    'Book identity is immutable',
    write: _sql("UPDATE books SET book_id = 'b2'"),
    table: 'books',
  ),
  _Case(
    'principal_id_immutable',
    'Principal identity is immutable',
    write: _sql(
      "UPDATE principals SET principal_id = 'p9' WHERE principal_id = 'p2'",
    ),
    table: 'principals',
  ),
  _Case(
    'currencies_identity_scale_immutable',
    'Currency code and minor-unit scale are immutable',
    write: _sql(
      "UPDATE currencies SET minor_unit_scale = 3 WHERE code = 'EGP'",
    ),
    table: 'currencies',
  ),
  _Case(
    'chart_account_no_update',
    'shared Chart Account definitions are immutable',
    write: _sql(
      'UPDATE chart_accounts SET is_system = 0 '
      "WHERE chart_account_id = 'system'",
    ),
    table: 'chart_accounts',
  ),
  _Case(
    'chart_account_no_delete',
    'shared Chart Account definitions are immutable',
    write: _sql("DELETE FROM chart_accounts WHERE chart_account_id = 'system'"),
    table: 'chart_accounts',
  ),
  _Case(
    'category_system_identity_protection',
    'System Uncategorized category identity and active state are protected',
    setup: _systemCategory,
    write: _sql(
      "UPDATE categories SET category_id = 'x' WHERE category_id = 'uncat'",
    ),
    table: 'categories',
  ),
  _Case(
    'category_system_no_delete',
    'System Uncategorized category cannot be deleted',
    setup: _systemCategory,
    write: _sql("DELETE FROM categories WHERE category_id = 'uncat'"),
    table: 'categories',
  ),
];

void main() {
  group('C3 trigger rejections', () {
    test('coverage: these cases plus the existing tests name every trigger of '
        'the baseline exactly once', () {
      return withFixture(standardAccounts: false, (fx) async {
        final here = {for (final c in _cases) c.trigger};
        expect(here, hasLength(39));
        expect(here.intersection(_coveredElsewhere), isEmpty);
        final rows = await fx.rows(
          "SELECT name FROM sqlite_master WHERE type = 'trigger'",
        );
        expect(rows, hasLength(59));
        expect(
          {for (final row in rows) row['name']},
          {...here, ..._coveredElsewhere},
        );
      });
    });

    for (final c in _cases) {
      test(c.name, () {
        return withFixture((fx) async {
          await c.setup?.call(fx);
          final query = 'SELECT * FROM ${c.table} ORDER BY 1, 2';
          final before = await fx.rows(query);

          // Nothing is dropped: the trigger rejects on the complete schema.
          await expectLater(c.write(fx), rejectedWith(c.message));
          expect(await fx.rows(query), before);

          // Control: without this trigger (temp database only) the same write
          // no longer gives that message, so the message came from it.
          await fx.sql('DROP TRIGGER ${c.trigger}');
          Object? failure;
          try {
            await c.write(fx);
          } catch (error) {
            failure = error;
          }
          expect('$failure', isNot(contains(c.message)));
        });
      });
    }
  });

  group('C3 view posted_ledger_entries', () {
    Future<List<Object?>> entryIds(SchemaFixture fx) async => [
      for (final row in await fx.rows(
        'SELECT entry_id FROM posted_ledger_entries ORDER BY entry_id',
      ))
        row['entry_id'],
    ];

    test('includes entries only when both the Journal and the Transaction are '
        'posted', () {
      return withFixture((fx) async {
        await _draftExpenseWithJournal(fx);
        expect(await fx.count('ledger_entries'), 2);
        expect(await entryIds(fx), isEmpty, reason: 'draft Journal');

        await fx.postJournal('j_t1');
        expect(await entryIds(fx), isEmpty, reason: 'draft Transaction');

        await fx.postTransaction('t1');
        expect(await entryIds(fx), ['j_t1-0', 'j_t1-1']);
      });
    });

    test('returns the entry rows unchanged, and a later draft does not appear',
        () {
      return withFixture((fx) async {
        await _postedExpense(fx);
        final posted = await fx.rows(
          'SELECT * FROM ledger_entries ORDER BY entry_id',
        );
        await _draftExpenseWithJournal(fx, id: 't2', operationId: 'op2');

        expect(await fx.count('ledger_entries'), 4);
        expect(
          await fx.rows('SELECT * FROM posted_ledger_entries ORDER BY entry_id'),
          posted,
        );
      });
    });
  });

  group('B8 schema half: results and primary Journals', () {
    /// Two posted Transactions of the same operation, without results.
    Future<void> twoPostedOfOneOperation(SchemaFixture fx) async {
      await fx.receipt('expense', 'op1');
      for (final id in ['t1', 't2']) {
        await _draftExpenseWithJournal(fx, id: id, withReceipt: false);
        await fx.postJournal('j_$id');
        await fx.postTransaction(id);
      }
    }

    const contiguous =
        'Replay result ordinals must be contiguous and start at 1';

    test('positive: two Transactions of one operation get ordinals 1 and 2',
        () {
      return withFixture((fx) async {
        await twoPostedOfOneOperation(fx);
        await fx.result('expense', 'op1', 1, 't1');
        await fx.result('expense', 'op1', 2, 't2');
        expect(await fx.count('idempotency_transactions'), 2);
      });
    });

    test('negative: a first ordinal other than 1', () {
      return withFixture((fx) async {
        await twoPostedOfOneOperation(fx);
        await expectLater(
          fx.result('expense', 'op1', 2, 't1'),
          rejectedWith(contiguous),
        );
        expect(await fx.count('idempotency_transactions'), 0);
      });
    });

    test('negative: an ordinal gap, and a repeated ordinal', () {
      return withFixture((fx) async {
        await twoPostedOfOneOperation(fx);
        await fx.result('expense', 'op1', 1, 't1');
        for (final ordinal in [3, 1]) {
          await expectLater(
            fx.result('expense', 'op1', ordinal, 't2'),
            rejectedWith(contiguous),
          );
        }
        expect(await fx.count('idempotency_transactions'), 1);
      });
    });

    test('negative: the same Transaction linked twice', () {
      return withFixture((fx) async {
        await _postedExpense(fx);
        await expectLater(
          fx.result('expense', 'op1', 2, 't1'),
          rejectedWith(
            'UNIQUE constraint failed: idempotency_transactions.book_id, '
            'idempotency_transactions.transaction_id',
          ),
        );
        expect(await fx.count('idempotency_transactions'), 1);
      });
    });

    test('negative: a result whose operation id differs from its Transaction '
        '(result guard), then by FK alone', () {
      return withFixture((fx) async {
        await fx.postedExpense('t1', operationId: 'op1', withResult: false);
        await fx.receipt('expense', 'op2');
        await expectLater(
          fx.result('expense', 'op2', 1, 't1'),
          rejectedWith(
            'Replay result may only reference a matching posted Transaction',
          ),
        );
        await fx.sql('DROP TRIGGER idempotency_transaction_result_guard');
        await expectLater(
          fx.result('expense', 'op2', 1, 't1'),
          rejectedWith('FOREIGN KEY constraint failed'),
        );
        expect(await fx.count('idempotency_transactions'), 0);
      });
    });

    test('negative: a result for a Transaction that is not posted', () {
      return withFixture((fx) async {
        await _journalPostedOnly(fx);
        await expectLater(
          fx.result('expense', 'op1', 1, 't1'),
          rejectedWith(
            'Replay result may only reference a matching posted Transaction',
          ),
        );
        expect(await fx.count('idempotency_transactions'), 0);
      });
    });

    test('negative: a second primary Journal for one Transaction', () {
      return withFixture((fx) async {
        await _draftExpenseWithJournal(fx);
        await expectLater(
          fx.journal('j_second', 't1'),
          rejectedWith(
            'UNIQUE constraint failed: journals.book_id, '
            'journals.transaction_id',
          ),
        );
        expect(await fx.count('journals'), 1);
      });
    });
  });

  group('B8 schema half: journal_posting_validation rules without a test', () {
    Future<void> expectStaysDraft(
      SchemaFixture fx,
      String journalId,
      String message,
    ) async {
      await expectLater(fx.postJournal(journalId), rejectedWith(message));
      expect(
        await fx.value(
          "SELECT status FROM journals WHERE journal_id = '$journalId'",
        ),
        'draft',
      );
    }

    const expenseRule =
        'Expense Journal must debit Expense and credit its source Account';

    test('negative: an Expense Journal in the wrong direction', () {
      return withFixture((fx) async {
        await _draftExpense(fx);
        await fx.journal('j1', 't1');
        await fx.entry('j1', 0, 'la_expense', 'credit', 1000);
        await fx.entry('j1', 1, 'la_cash1', 'debit', 1000);
        await expectStaysDraft(fx, 'j1', expenseRule);
      });
    });

    test('negative: an Expense Journal that credits another Account', () {
      return withFixture((fx) async {
        await _draftExpense(fx);
        await fx.journal('j1', 't1');
        await fx.entry('j1', 0, 'la_expense', 'debit', 1000);
        await fx.entry('j1', 1, 'la_cash2', 'credit', 1000);
        await expectStaysDraft(fx, 'j1', expenseRule);
      });
    });

    test('negative: a balanced Expense Journal with another amount', () {
      return withFixture((fx) async {
        await _draftExpense(fx);
        await fx.journal('j1', 't1');
        await fx.entry('j1', 0, 'la_expense', 'debit', 900);
        await fx.entry('j1', 1, 'la_cash1', 'credit', 900);
        await expectStaysDraft(fx, 'j1', expenseRule);
      });
    });

    const openingRule = 'Opening Balance Journal direction/details mismatch';

    test('negative: an asset Opening Balance Journal in the wrong direction',
        () {
      return withFixture((fx) async {
        await _draftOpeningBalance(fx);
        await _openingDetails(fx);
        await fx.journal('j1', 't_ob');
        await fx.entry('j1', 0, 'la_cash1', 'credit', 1000);
        await fx.entry('j1', 1, 'la_obe', 'debit', 1000);
        await expectStaysDraft(fx, 'j1', openingRule);
      });
    });

    test('negative: an Opening Balance Journal without details', () {
      return withFixture((fx) async {
        await _draftOpeningBalance(fx);
        await fx.journal('j1', 't_ob');
        await fx.entry('j1', 0, 'la_cash1', 'debit', 1000);
        await fx.entry('j1', 1, 'la_obe', 'credit', 1000);
        await expectStaysDraft(fx, 'j1', openingRule);
      });
    });

    test('negative: a primary Journal whose draft Transaction no longer '
        'matches its date', () {
      return withFixture((fx) async {
        await _draftExpenseWithJournal(fx);
        // Allowed while everything is draft; posting must then fail.
        await fx.sql("UPDATE transactions SET local_date = '2026-01-02'");
        await expectStaysDraft(
          fx,
          'j_t1',
          'Primary Journal requires matching draft Transaction',
        );
      });
    });
  });
}
