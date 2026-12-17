// Behavioural tests for the eight OD-02 `NEEDS TEST` triggers (Phase 3.0
// impact assessment §4; PHASE3_1_PLAN Owner amendment B), run against the
// real generated Phase 3 baseline schema on a file-backed temp database.
// Also covers the Phase 3 trigger tracking_start_positive_no_downgrade_after_post
// (Owner amendment F), which closes the #48 downgrade gap.
//
// Each trigger has a positive path, a negative path, a boundary case where
// the trigger is conditional, and a check that a rejected write left no
// change behind.
import 'package:flutter_test/flutter_test.dart';

import 'support/schema_fixture.dart';

void main() {
  group('#19 transaction_account_currency_and_semantics_update', () {
    Future<void> draftExpense(SchemaFixture fx) async {
      await fx.receipt('expense', 'op_e');
      await fx.draftTransaction(
        't_e',
        type: 'expense',
        operationId: 'op_e',
        from: 'cash1',
        category: 'food',
      );
    }

    test('positive: draft Expense amount and eligible source may change', () {
      return withFixture((fx) async {
        await draftExpense(fx);
        await fx.sql(
          "UPDATE transactions SET amount_minor = 2500, from_account_id = "
          "'cash2' WHERE transaction_id = 't_e'",
        );
        expect(
          await fx.rows(
            'SELECT amount_minor, from_account_id FROM transactions '
            "WHERE transaction_id = 't_e'",
          ),
          [
            {'amount_minor': 2500, 'from_account_id': 'cash2'},
          ],
        );
      });
    });

    test('negative: currency change mismatching the source Account', () {
      return withFixture((fx) async {
        await draftExpense(fx);
        await expectLater(
          fx.sql(
            "UPDATE transactions SET currency_code = 'USD' "
            "WHERE transaction_id = 't_e'",
          ),
          rejectedWith('source Account currency mismatch'),
        );
        expect(
          await fx.value(
            "SELECT currency_code FROM transactions WHERE transaction_id = 't_e'",
          ),
          'EGP',
        );
      });
    });

    test('negative: Expense source moved to an investments Account', () {
      return withFixture((fx) async {
        await draftExpense(fx);
        await expectLater(
          fx.sql(
            "UPDATE transactions SET from_account_id = 'inv1' "
            "WHERE transaction_id = 't_e'",
          ),
          rejectedWith(
            'ordinary Expense source must be liquidity or real savings asset',
          ),
        );
        expect(
          await fx.value(
            "SELECT from_account_id FROM transactions WHERE transaction_id = 't_e'",
          ),
          'cash1',
        );
      });
    });

    test('negative: Income destination moved to a liability', () {
      return withFixture((fx) async {
        await fx.receipt('expense', 'op_i');
        await fx.draftTransaction(
          't_i',
          type: 'income',
          operationId: 'op_i',
          to: 'cash1',
        );
        await expectLater(
          fx.sql(
            "UPDATE transactions SET to_account_id = 'loan1' "
            "WHERE transaction_id = 't_i'",
          ),
          rejectedWith('Income destination must be an asset'),
        );
      });
    });

    test('negative: Card Charge destination moved to a non-card liability', () {
      return withFixture((fx) async {
        await fx.receipt('expense', 'op_c');
        await fx.draftTransaction(
          't_c',
          type: 'credit_card_charge',
          operationId: 'op_c',
          to: 'card1',
        );
        await expectLater(
          fx.sql(
            "UPDATE transactions SET to_account_id = 'loan1' "
            "WHERE transaction_id = 't_c'",
          ),
          rejectedWith(
            'Card Charge destination must be a credit-card liability',
          ),
        );
      });
    });

    test('negative: Transfer destination moved to another currency', () {
      return withFixture((fx) async {
        await fx.receipt('expense', 'op_t');
        await fx.draftTransaction(
          't_t',
          type: 'transfer',
          operationId: 'op_t',
          from: 'cash1',
          to: 'cash2',
        );
        await expectLater(
          fx.sql(
            "UPDATE transactions SET to_account_id = 'usd1' "
            "WHERE transaction_id = 't_t'",
          ),
          rejectedWith('destination Account currency mismatch'),
        );
      });
    });

    test('boundary: WHEN draft only - a posted Transaction is stopped by the '
        'posted-immutability guard, not by #19', () {
      return withFixture((fx) async {
        await fx.postedExpense('t_p', operationId: 'op_p');
        Object? failure;
        try {
          await fx.sql(
            "UPDATE transactions SET from_account_id = 'inv1' "
            "WHERE transaction_id = 't_p'",
          );
        } catch (error) {
          failure = error;
        }
        expect(failure, isNotNull);
        expect(
          failure.toString(),
          isNot(contains('ordinary Expense source must be')),
        );
        expect(
          await fx.value(
            "SELECT from_account_id FROM transactions WHERE transaction_id = 't_p'",
          ),
          'cash1',
        );
      });
    });
  });

  group('#24 reconciliation_currency_guard', () {
    Future<void> draftReconciliation(
      SchemaFixture fx, {
      String id = 't_r',
      String type = 'balance_reconciliation',
      String currency = 'EGP',
    }) async {
      await fx.receipt('expense', 'op_$id');
      await fx.draftTransaction(
        id,
        type: type,
        operationId: 'op_$id',
        amount: 500,
        currency: currency,
        from: type == 'expense' ? 'cash1' : null,
        category: type == 'expense' ? 'food' : null,
      );
    }

    Future<void> insertDetail(
      SchemaFixture fx, {
      String transactionId = 't_r',
      String target = 'cash1',
      String currency = 'EGP',
      int observed = 1500,
      int reference = 1000,
    }) => fx.sql(
      'INSERT INTO reconciliation_details(book_id, transaction_id, '
      'target_account_id, observed_minor, reference_minor, difference_minor, '
      "currency_code, reason_code) VALUES ('b1', ?, ?, ?, ?, ?, ?, 'count')",
      [
        transactionId,
        target,
        observed,
        reference,
        observed - reference,
        currency,
      ],
    );

    test('positive: detail matching Transaction and Account currency', () {
      return withFixture((fx) async {
        await draftReconciliation(fx);
        await insertDetail(fx);
        expect(await fx.count('reconciliation_details'), 1);
      });
    });

    test('negative: detail currency differs from the Transaction', () {
      return withFixture((fx) async {
        await draftReconciliation(fx);
        await expectLater(
          insertDetail(fx, target: 'usd1', currency: 'USD'),
          rejectedWith(
            'Reconciliation detail does not match transaction/account currency',
          ),
        );
        expect(await fx.count('reconciliation_details'), 0);
      });
    });

    test('negative: target Account currency differs from the detail', () {
      return withFixture((fx) async {
        await draftReconciliation(fx);
        await expectLater(
          insertDetail(fx, target: 'usd1'),
          rejectedWith(
            'Reconciliation detail does not match transaction/account currency',
          ),
        );
        expect(await fx.count('reconciliation_details'), 0);
      });
    });

    test('boundary: detail on a non-reconciliation Transaction is rejected', () {
      return withFixture((fx) async {
        await draftReconciliation(fx, id: 't_x', type: 'expense');
        await expectLater(
          insertDetail(fx, transactionId: 't_x'),
          rejectedWith(
            'Reconciliation detail does not match transaction/account currency',
          ),
        );
        expect(await fx.count('reconciliation_details'), 0);
      });
    });

    test('TC-01 still open: amount_minor <> abs(difference_minor) is '
        'accepted (documents current behaviour, not a requirement)', () {
      return withFixture((fx) async {
        await draftReconciliation(fx); // amount 500
        await insertDetail(fx, observed: 1700, reference: 1000); // diff 700
        expect(await fx.count('reconciliation_details'), 1);
      });
    });
  });

  group('#35 financial_correction_receipt_initiator_guard', () {
    Future<void> correctionSetup(SchemaFixture fx) async {
      await fx.postedExpense('t_orig', operationId: 'op_orig');
      await fx.receipt('expense', 'op_corr', principal: 'p1');
      await fx.draftTransaction(
        't_repl',
        type: 'expense',
        operationId: 'op_corr',
        from: 'cash1',
        category: 'food',
      );
    }

    Future<void> insertCorrection(
      SchemaFixture fx, {
      String principal = 'p1',
      String operationId = 'op_corr',
    }) => fx.sql(
      'INSERT INTO financial_corrections(book_id, correction_id, '
      'original_transaction_id, replacement_transaction_id, reason_code, '
      'initiated_by_principal_id, occurred_at_utc, local_date, time_zone_id, '
      "operation_namespace, operation_id) VALUES ('b1', 'c1', 't_orig', "
      "'t_repl', 'typo', ?, ?, ?, ?, 'expense', ?)",
      [principal, fxOccurredAt, fxLocalDate, fxTimeZone, operationId],
    );

    test('positive: Correction matching its Receipt and Principal', () {
      return withFixture((fx) async {
        await correctionSetup(fx);
        await insertCorrection(fx);
        expect(await fx.count('financial_corrections'), 1);
      });
    });

    test('negative: initiating Principal differs from the Receipt', () {
      return withFixture((fx) async {
        await correctionSetup(fx);
        await expectLater(
          insertCorrection(fx, principal: 'p2'),
          rejectedWith(
            'Correction must match its operation Receipt and Principal initiator',
          ),
        );
        expect(await fx.count('financial_corrections'), 0);
      });
    });

    test('negative: no Receipt exists for the operation', () {
      return withFixture((fx) async {
        await correctionSetup(fx);
        await expectLater(
          insertCorrection(fx, operationId: 'op_missing'),
          rejectedWith(
            'Correction must match its operation Receipt and Principal initiator',
          ),
        );
        expect(await fx.count('financial_corrections'), 0);
      });
    });
  });

  group('#36 financial_invalidation_receipt_initiator_guard', () {
    Future<void> insertInvalidation(
      SchemaFixture fx, {
      String principal = 'p1',
      String operationId = 'op_inv',
    }) => fx.sql(
      'INSERT INTO financial_invalidations(book_id, invalidation_id, '
      'original_transaction_id, reason_code, initiated_by_principal_id, '
      'occurred_at_utc, local_date, time_zone_id, operation_namespace, '
      "operation_id) VALUES ('b1', 'i1', 't_orig', 'duplicate', ?, ?, ?, ?, "
      "'expense', ?)",
      [principal, fxOccurredAt, fxLocalDate, fxTimeZone, operationId],
    );

    Future<void> invalidationSetup(SchemaFixture fx) async {
      await fx.postedExpense('t_orig', operationId: 'op_orig');
      await fx.receipt('expense', 'op_inv', principal: 'p1');
    }

    test('positive: Invalidation matching its Receipt and Principal', () {
      return withFixture((fx) async {
        await invalidationSetup(fx);
        await insertInvalidation(fx);
        expect(await fx.count('financial_invalidations'), 1);
      });
    });

    test('negative: initiating Principal differs from the Receipt', () {
      return withFixture((fx) async {
        await invalidationSetup(fx);
        await expectLater(
          insertInvalidation(fx, principal: 'p2'),
          rejectedWith(
            'Invalidation must match its operation Receipt and Principal '
            'initiator',
          ),
        );
        expect(await fx.count('financial_invalidations'), 0);
      });
    });

    test('negative: no Receipt exists for the operation', () {
      return withFixture((fx) async {
        await invalidationSetup(fx);
        await expectLater(
          insertInvalidation(fx, operationId: 'op_missing'),
          rejectedWith(
            'Invalidation must match its operation Receipt and Principal '
            'initiator',
          ),
        );
        expect(await fx.count('financial_invalidations'), 0);
      });
    });
  });

  group('#39 ledger_entry_immutable_after_post_insert (BEFORE UPDATE)', () {
    test('positive: an entry of a draft Journal may be updated', () {
      return withFixture((fx) async {
        await fx.receipt('expense', 'op_d');
        await fx.draftTransaction(
          't_d',
          type: 'expense',
          operationId: 'op_d',
          from: 'cash1',
          category: 'food',
        );
        await fx.journal('j_d', 't_d');
        await fx.entry('j_d', 0, 'la_expense', 'debit', 900);
        await fx.sql(
          "UPDATE ledger_entries SET amount_minor = 1000 WHERE entry_id = 'j_d-0'",
        );
        expect(
          await fx.value(
            "SELECT amount_minor FROM ledger_entries WHERE entry_id = 'j_d-0'",
          ),
          1000,
        );
      });
    });

    test('negative: an entry of a posted Journal cannot be updated', () {
      return withFixture((fx) async {
        await fx.postedExpense('t_p', operationId: 'op_p');
        Object? failure;
        try {
          await fx.sql(
            "UPDATE ledger_entries SET amount_minor = 1 "
            "WHERE entry_id = 'j_t_p-0'",
          );
        } catch (error) {
          failure = error;
        }
        expect(failure, isNotNull);
        expect(
          failure.toString(),
          anyOf(
            contains('posted Ledger Entry is immutable'),
            contains(
              'Ledger Entries may only be updated inside a draft Journal',
            ),
          ),
        );
        expect(
          await fx.value(
            "SELECT amount_minor FROM ledger_entries WHERE entry_id = 'j_t_p-0'",
          ),
          1000,
        );
      });
    });

    test('isolation: with the overlapping draft-only UPDATE guard removed '
        'from this temp file, #39 alone rejects the update', () {
      return withFixture((fx) async {
        await fx.postedExpense('t_p', operationId: 'op_p');
        await fx.sql('DROP TRIGGER ledger_entry_draft_only_update_validation');
        await expectLater(
          fx.sql(
            "UPDATE ledger_entries SET amount_minor = 1 "
            "WHERE entry_id = 'j_t_p-0'",
          ),
          rejectedWith('posted Ledger Entry is immutable'),
        );
        expect(
          await fx.value(
            "SELECT amount_minor FROM ledger_entries WHERE entry_id = 'j_t_p-0'",
          ),
          1000,
        );
      });
    });

    test('boundary: the name says insert, but #39 does not fire on INSERT; '
        'appending to a posted Journal is stopped by '
        'ledger_entry_draft_only_insert', () {
      return withFixture((fx) async {
        await fx.postedExpense('t_p', operationId: 'op_p');
        await expectLater(
          fx.entry('j_t_p', 2, 'la_expense', 'debit', 5),
          rejectedWith('Ledger Entries may only be added to a draft Journal'),
        );
        expect(await fx.count('ledger_entries', "journal_id = 'j_t_p'"), 2);
      });
    });
  });

  group('#42 journal_posting_validation', () {
    Future<void> draftExpense(SchemaFixture fx, String id) async {
      await fx.receipt('expense', 'op_$id');
      await fx.draftTransaction(
        id,
        type: 'expense',
        operationId: 'op_$id',
        from: 'cash1',
        category: 'food',
      );
      await fx.journal('j_$id', id);
    }

    Future<Object?> journalStatus(SchemaFixture fx, String journalId) =>
        fx.value("SELECT status FROM journals WHERE journal_id = '$journalId'");

    test('positive control: balanced Expense Journal posts', () {
      return withFixture((fx) async {
        await fx.postedExpense('t_ok', operationId: 'op_ok');
        expect(await journalStatus(fx, 'j_t_ok'), 'posted');
      });
    });

    test('negative: fewer than two entries (0 and 1)', () {
      return withFixture((fx) async {
        await draftExpense(fx, 't0');
        await expectLater(
          fx.postJournal('j_t0'),
          rejectedWith('Journal requires at least two Ledger Entries'),
        );
        await fx.entry('j_t0', 0, 'la_expense', 'debit', 1000);
        await expectLater(
          fx.postJournal('j_t0'),
          rejectedWith('Journal requires at least two Ledger Entries'),
        );
        expect(await journalStatus(fx, 'j_t0'), 'draft');
      });
    });

    test('negative: debit and credit totals differ', () {
      return withFixture((fx) async {
        await draftExpense(fx, 't1');
        await fx.entry('j_t1', 0, 'la_expense', 'debit', 1000);
        await fx.entry('j_t1', 1, 'la_cash1', 'credit', 900);
        await expectLater(
          fx.postJournal('j_t1'),
          rejectedWith('Journal must balance by currency'),
        );
        expect(await journalStatus(fx, 'j_t1'), 'draft');
      });
    });

    test('negative: balanced in total but not per currency', () {
      return withFixture((fx) async {
        await fx.systemLedgerAccount('la_expense_usd', 'expense', 'USD');
        await draftExpense(fx, 't2');
        await fx.entry('j_t2', 0, 'la_expense', 'debit', 1000);
        await fx.entry('j_t2', 1, 'la_usd1', 'credit', 1000, currency: 'USD');
        await expectLater(
          fx.postJournal('j_t2'),
          rejectedWith('Journal must balance by currency'),
        );
        expect(await journalStatus(fx, 'j_t2'), 'draft');
      });
    });

    test('negative: Expense Journal with reversed direction', () {
      return withFixture((fx) async {
        await draftExpense(fx, 't3');
        await fx.entry('j_t3', 0, 'la_expense', 'credit', 1000);
        await fx.entry('j_t3', 1, 'la_cash1', 'debit', 1000);
        await expectLater(
          fx.postJournal('j_t3'),
          rejectedWith(
            'Expense Journal must debit Expense and credit its '
            'source Account',
          ),
        );
      });
    });

    group('reversal branch', () {
      Future<void> invalidate(
        SchemaFixture fx,
        String original, {
        bool posted = true,
      }) async {
        if (posted) {
          await fx.postedExpense(original, operationId: 'op_$original');
        } else {
          await draftExpense(fx, original);
        }
        await fx.receipt('expense', 'op_inv_$original');
        await fx.sql(
          'INSERT INTO financial_invalidations(book_id, invalidation_id, '
          'original_transaction_id, reason_code, initiated_by_principal_id, '
          'occurred_at_utc, local_date, time_zone_id, operation_namespace, '
          "operation_id) VALUES ('b1', ?, ?, 'dup', 'p1', ?, ?, ?, 'expense', "
          '?)',
          [
            'inv_$original',
            original,
            fxOccurredAt,
            fxLocalDate,
            fxTimeZone,
            'op_inv_$original',
          ],
        );
      }

      Future<void> reversalJournal(
        SchemaFixture fx,
        String journalId,
        String transactionId,
        String invalidationId,
      ) async {
        await fx.journal(
          journalId,
          transactionId,
          role: 'reversal',
          invalidationId: invalidationId,
        );
        await fx.entry(journalId, 0, 'la_cash1', 'debit', 1000);
        await fx.entry(journalId, 1, 'la_expense', 'credit', 1000);
      }

      test('positive: reversal of the posted invalidated original posts', () {
        return withFixture((fx) async {
          await invalidate(fx, 't_o');
          await reversalJournal(fx, 'j_rev', 't_o', 'inv_t_o');
          await fx.postJournal('j_rev');
          expect(await journalStatus(fx, 'j_rev'), 'posted');
        });
      });

      test('negative: reversal on a Transaction that is not the invalidated '
          'original', () {
        return withFixture((fx) async {
          await invalidate(fx, 't_o');
          await fx.postedExpense('t_other', operationId: 'op_other');
          await reversalJournal(fx, 'j_rev', 't_other', 'inv_t_o');
          await expectLater(
            fx.postJournal('j_rev'),
            rejectedWith(
              'Reversal Journal must reference posted original Transaction',
            ),
          );
          expect(await journalStatus(fx, 'j_rev'), 'draft');
        });
      });

      test('negative: reversal of a still-draft original', () {
        return withFixture((fx) async {
          await invalidate(fx, 't_d', posted: false);
          await reversalJournal(fx, 'j_rev', 't_d', 'inv_t_d');
          await expectLater(
            fx.postJournal('j_rev'),
            rejectedWith(
              'Reversal Journal must reference posted original Transaction',
            ),
          );
          expect(await journalStatus(fx, 'j_rev'), 'draft');
        });
      });
    });

    group('replacement branch', () {
      Future<void> correct(SchemaFixture fx) async {
        await fx.postedExpense('t_o', operationId: 'op_o');
        await fx.receipt('expense', 'op_corr');
        await fx.draftTransaction(
          't_new',
          type: 'expense',
          operationId: 'op_corr',
          from: 'cash1',
          amount: 1200,
          category: 'food',
        );
        await fx.sql(
          'INSERT INTO financial_corrections(book_id, correction_id, '
          'original_transaction_id, replacement_transaction_id, reason_code, '
          'initiated_by_principal_id, occurred_at_utc, local_date, '
          'time_zone_id, operation_namespace, operation_id) VALUES '
          "('b1', 'c1', 't_o', 't_new', 'amount', 'p1', ?, ?, ?, 'expense', "
          "'op_corr')",
          [fxOccurredAt, fxLocalDate, fxTimeZone],
        );
      }

      Future<void> replacementJournal(
        SchemaFixture fx,
        String journalId,
        String transactionId,
      ) async {
        await fx.journal(
          journalId,
          transactionId,
          role: 'replacement',
          correctionId: 'c1',
        );
        await fx.entry(journalId, 0, 'la_expense', 'debit', 1200);
        await fx.entry(journalId, 1, 'la_cash1', 'credit', 1200);
      }

      test('positive: replacement Journal on the replacement Transaction '
          'posts, and the replacement Transaction can then post', () {
        return withFixture((fx) async {
          await correct(fx);
          await replacementJournal(fx, 'j_repl', 't_new');
          await fx.postJournal('j_repl');
          await fx.postTransaction('t_new');
          expect(await journalStatus(fx, 'j_repl'), 'posted');
          expect(
            await fx.value(
              "SELECT posting_state FROM transactions "
              "WHERE transaction_id = 't_new'",
            ),
            'posted',
          );
        });
      });

      test('negative: replacement Journal on the original Transaction', () {
        return withFixture((fx) async {
          await correct(fx);
          await replacementJournal(fx, 'j_bad', 't_o');
          await expectLater(
            fx.postJournal('j_bad'),
            rejectedWith(
              'Replacement Journal must reference replacement Transaction',
            ),
          );
          expect(await journalStatus(fx, 'j_bad'), 'draft');
        });
      });
    });

    group('reconciliation branch', () {
      Future<void> reconciliation(
        SchemaFixture fx, {
        required int observed,
        required int reference,
      }) async {
        final difference = observed - reference;
        await fx.receipt('expense', 'op_rec');
        await fx.draftTransaction(
          't_rec',
          type: 'balance_reconciliation',
          operationId: 'op_rec',
          amount: difference.abs(),
        );
        await fx.sql(
          'INSERT INTO reconciliation_details(book_id, transaction_id, '
          'target_account_id, observed_minor, reference_minor, '
          'difference_minor, currency_code, reason_code) VALUES '
          "('b1', 't_rec', 'cash1', ?, ?, ?, 'EGP', 'count')",
          [observed, reference, difference],
        );
        await fx.journal('j_rec', 't_rec');
      }

      test('positive: asset surplus debits the Account, credits equity', () {
        return withFixture((fx) async {
          await reconciliation(fx, observed: 1500, reference: 1000);
          await fx.entry('j_rec', 0, 'la_cash1', 'debit', 500);
          await fx.entry('j_rec', 1, 'la_bre', 'credit', 500);
          await fx.postJournal('j_rec');
          expect(await journalStatus(fx, 'j_rec'), 'posted');
        });
      });

      test('positive: asset shortfall credits the Account, debits equity', () {
        return withFixture((fx) async {
          await reconciliation(fx, observed: 800, reference: 1000);
          await fx.entry('j_rec', 0, 'la_cash1', 'credit', 200);
          await fx.entry('j_rec', 1, 'la_bre', 'debit', 200);
          await fx.postJournal('j_rec');
          expect(await journalStatus(fx, 'j_rec'), 'posted');
        });
      });

      test('negative: surplus posted in the wrong direction', () {
        return withFixture((fx) async {
          await reconciliation(fx, observed: 1500, reference: 1000);
          await fx.entry('j_rec', 0, 'la_cash1', 'credit', 500);
          await fx.entry('j_rec', 1, 'la_bre', 'debit', 500);
          await expectLater(
            fx.postJournal('j_rec'),
            rejectedWith('Reconciliation Journal direction/details mismatch'),
          );
          expect(await journalStatus(fx, 'j_rec'), 'draft');
        });
      });

      test('negative: entry amount differs from abs(difference)', () {
        return withFixture((fx) async {
          await reconciliation(fx, observed: 1500, reference: 1000);
          await fx.entry('j_rec', 0, 'la_cash1', 'debit', 400);
          await fx.entry('j_rec', 1, 'la_bre', 'credit', 400);
          await expectLater(
            fx.postJournal('j_rec'),
            rejectedWith('Reconciliation Journal direction/details mismatch'),
          );
        });
      });
    });
  });

  group('#48 tracking_start_positive_result_guard_update', () {
    test('positive: re-asserting the same valid positive result succeeds', () {
      return withFixture((fx) async {
        await fx.accountWithOpeningBalance('ob1', amount: 5000);
        await fx.sql(
          "UPDATE tracking_starts SET opening_state_code = "
          "'positive_confirmed', opening_balance_result_ordinal = 1 "
          "WHERE account_id = 'ob1'",
        );
        expect(
          await fx.value(
            'SELECT opening_balance_operation_id FROM tracking_starts '
            "WHERE account_id = 'ob1'",
          ),
          'ob_ob1',
        );
      });
    });

    test("negative: repointing to another Account's Opening Balance", () {
      return withFixture((fx) async {
        await fx.accountWithOpeningBalance('ob1', amount: 5000);
        await fx.accountWithOpeningBalance('ob2', amount: 7000);
        await expectLater(
          fx.sql(
            "UPDATE tracking_starts SET opening_balance_operation_id = "
            "'ob_ob2' WHERE account_id = 'ob1'",
          ),
          rejectedWith(
            'positive Tracking Start must reference its Account posted Opening '
            'Balance D-13 result',
          ),
        );
        expect(
          await fx.value(
            'SELECT opening_balance_operation_id FROM tracking_starts '
            "WHERE account_id = 'ob1'",
          ),
          'ob_ob1',
        );
      });
    });

    test('negative: not_entered -> positive pointing at a foreign result', () {
      return withFixture((fx) async {
        await fx.accountWithOpeningBalance('ob2', amount: 7000);
        await expectLater(
          fx.sql(
            "UPDATE tracking_starts SET opening_state_code = "
            "'positive_confirmed', opening_balance_operation_namespace = "
            "'opening_balance', opening_balance_operation_id = 'ob_ob2', "
            "opening_balance_result_ordinal = 1 WHERE account_id = 'cash1'",
          ),
          rejectedWith(
            'positive Tracking Start must reference its Account posted Opening '
            'Balance D-13 result',
          ),
        );
        expect(
          await fx.value(
            'SELECT opening_state_code FROM tracking_starts '
            "WHERE account_id = 'cash1'",
          ),
          'not_entered',
        );
      });
    });

    test('negative: not_entered -> positive with no result at all', () {
      return withFixture((fx) async {
        await expectLater(
          fx.sql(
            "UPDATE tracking_starts SET opening_state_code = "
            "'positive_confirmed', opening_balance_operation_namespace = "
            "'opening_balance', opening_balance_operation_id = 'ob_none', "
            "opening_balance_result_ordinal = 1 WHERE account_id = 'cash1'",
          ),
          rejectedWith(
            'positive Tracking Start must reference its Account posted Opening '
            'Balance D-13 result',
          ),
        );
      });
    });

    test('boundary: #48 is WHEN positive only; the downgrade it does not '
        'cover (Phase 3.1a finding) is now rejected by amendment F', () {
      return withFixture((fx) async {
        await fx.accountWithOpeningBalance('ob1', amount: 5000);
        await expectLater(
          fx.sql(_downgradeSql('ob1', 'not_entered')),
          rejectedWith(_noDowngrade),
        );
        expect(await fx.value(_stateOf('ob1')), 'positive_confirmed');
        expect(
          await fx.count('idempotency_transactions', "operation_id = 'ob_ob1'"),
          1,
        );
      });
    });
  });

  group('F tracking_start_positive_no_downgrade_after_post', () {
    for (final target in ['not_entered', 'zero_confirmed']) {
      test('negative: posted positive -> $target is rejected, row and D-13 '
          'result unchanged', () {
        return withFixture((fx) async {
          await fx.accountWithOpeningBalance('ob1', amount: 5000);
          await expectLater(
            fx.sql(_downgradeSql('ob1', target)),
            rejectedWith(_noDowngrade),
          );
          expect(
            await fx.rows(
              'SELECT opening_state_code, opening_balance_operation_namespace, '
              'opening_balance_operation_id, opening_balance_result_ordinal '
              "FROM tracking_starts WHERE account_id = 'ob1'",
            ),
            [
              {
                'opening_state_code': 'positive_confirmed',
                'opening_balance_operation_namespace': 'opening_balance',
                'opening_balance_operation_id': 'ob_ob1',
                'opening_balance_result_ordinal': 1,
              },
            ],
          );
          expect(
            await fx.count(
              'idempotency_transactions',
              "operation_id = 'ob_ob1'",
            ),
            1,
          );
        });
      });
    }

    test('negative: a rejected downgrade inside a larger transaction leaves '
        'no partial rows', () {
      return withFixture((fx) async {
        await fx.accountWithOpeningBalance('ob1', amount: 5000);
        await expectLater(
          fx.db.transaction(() async {
            await fx.sql(
              "UPDATE tracking_starts SET provenance_reference = 'edited' "
              "WHERE account_id = 'ob1'",
            );
            await fx.receipt('expense', 'op_side');
            await fx.sql(_downgradeSql('ob1', 'not_entered'));
          }),
          rejectedWith(_noDowngrade),
        );
        expect(
          await fx.value(
            'SELECT provenance_reference FROM tracking_starts '
            "WHERE account_id = 'ob1'",
          ),
          isNull,
        );
        expect(
          await fx.count(
            'financial_idempotency_receipts',
            "operation_id = 'op_side'",
          ),
          0,
        );
        expect(await fx.value(_stateOf('ob1')), 'positive_confirmed');
      });
    });

    test('positive: before posting (no D-13 result yet, inside the creating '
        'transaction) positive -> not_entered is allowed and commits', () {
      return withFixture(standardAccounts: false, (fx) async {
        await fx.db.transaction(() async {
          await fx.insertAccountRows(
            'acc',
            type: 'cash',
            group: 'liquidity',
            nature: 'asset',
          );
          await fx.trackingStart(
            'acc',
            state: 'positive_confirmed',
            namespace: 'opening_balance',
            operationId: 'ob_acc',
            ordinal: 1,
          );
          await fx.sql(_downgradeSql('acc', 'not_entered'));
        });
        expect(await fx.value(_stateOf('acc')), 'not_entered');
        expect(await fx.count('financial_idempotency_receipts'), 0);
      });
    });

    test('positive: non-positive transitions remain allowed', () {
      return withFixture((fx) async {
        await fx.sql(
          "UPDATE tracking_starts SET opening_state_code = 'zero_confirmed' "
          "WHERE account_id = 'cash1'",
        );
        expect(await fx.value(_stateOf('cash1')), 'zero_confirmed');
        await fx.sql(
          "UPDATE tracking_starts SET opening_state_code = 'not_entered' "
          "WHERE account_id = 'cash1'",
        );
        expect(await fx.value(_stateOf('cash1')), 'not_entered');
      });
    });

    test('positive: a posted positive Tracking Start may still change '
        'non-state columns and re-assert positive_confirmed', () {
      return withFixture((fx) async {
        await fx.accountWithOpeningBalance('ob1', amount: 5000);
        await fx.sql(
          "UPDATE tracking_starts SET provenance_reference = 'note', "
          "opening_state_code = 'positive_confirmed' WHERE account_id = 'ob1'",
        );
        expect(
          await fx.value(
            'SELECT provenance_reference FROM tracking_starts '
            "WHERE account_id = 'ob1'",
          ),
          'note',
        );
        expect(await fx.value(_stateOf('ob1')), 'positive_confirmed');
      });
    });
  });

  group('#49 tracking_start_account_identity_immutable', () {
    test('positive: non-identity columns may change; same identity value '
        'is allowed', () {
      return withFixture((fx) async {
        await fx.sql(
          "UPDATE tracking_starts SET provenance_reference = 'note', "
          "account_id = 'cash1' WHERE account_id = 'cash1'",
        );
        expect(
          await fx.value(
            'SELECT provenance_reference FROM tracking_starts '
            "WHERE account_id = 'cash1'",
          ),
          'note',
        );
      });
    });

    test('negative: account_id cannot change', () {
      return withFixture((fx) async {
        await expectLater(
          fx.sql(
            "UPDATE tracking_starts SET account_id = 'cash2' "
            "WHERE account_id = 'cash1'",
          ),
          rejectedWith('Tracking Start Account identity is immutable'),
        );
        expect(await fx.count('tracking_starts', "account_id = 'cash1'"), 1);
      });
    });

    test('negative: book_id cannot change', () {
      return withFixture((fx) async {
        await fx.sql(
          'INSERT INTO books(book_id, owner_principal_id, name, '
          "base_currency_code, created_at_utc) VALUES ('b2', 'p1', 'Other', "
          "'EGP', '$fxCreatedAt')",
        );
        await expectLater(
          fx.sql(
            "UPDATE tracking_starts SET book_id = 'b2' "
            "WHERE account_id = 'cash1'",
          ),
          rejectedWith('Tracking Start Account identity is immutable'),
        );
        expect(
          await fx.value(
            "SELECT book_id FROM tracking_starts WHERE account_id = 'cash1'",
          ),
          'b1',
        );
      });
    });
  });
}

const _noDowngrade =
    'posted positive Tracking Start cannot leave positive_confirmed; '
    'use a correction operation';

String _stateOf(String accountId) =>
    'SELECT opening_state_code FROM tracking_starts '
    "WHERE account_id = '$accountId'";

/// Moves a Tracking Start to a non-positive [state], clearing its Opening
/// Balance link as the tracking_starts CHECK requires.
String _downgradeSql(String accountId, String state) =>
    "UPDATE tracking_starts SET opening_state_code = '$state', "
    'opening_balance_operation_namespace = NULL, '
    'opening_balance_operation_id = NULL, '
    "opening_balance_result_ordinal = NULL WHERE account_id = '$accountId'";
