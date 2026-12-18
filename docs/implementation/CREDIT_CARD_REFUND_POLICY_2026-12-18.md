# Credit Card Refund Policy — V1

**Status:** Proposed
**Date:** 2026-12-18
**Related:** ADR-035 (Credit Card domain), ADR-050 (statements), ADR-063 (financing **payment** refund; this policy is the purchase-refund counterpart that ADR-063 explicitly leaves out), ADR-069, ADR-070, ADR-059/061, ADR-080 + Addendum 01, Decision Package B9, `CREDIT_CARD_DEBT_COMMAND_INVENTORY_2026-12-18.md` (gap 4)
**Migration alignment:** a refund is an operation namespace (for example `card_refund`) plus links, not a new `transaction_type` (enum Option C). The row shape and posting-validation branch are set at the Phase 3 gate.

## 1. What a refund is

A **refund** is a real merchant refund of a card purchase: a return or a cancelled order. It is **not** a correction. A correction fixes a data-entry mistake in the original charge (B8); a refund is a new financial event on its own date.

## 2. Posting

| Refunded to | Debit | Credit |
|---|---|---|
| The original card (default) | Card liability: R | Expense (category of the original charge or item line): R |
| A cash/bank account (merchant refunded in cash) | Cash/bank: R | Expense (same category): R |

- The refund reduces spending in the **original category**, so analytics show net spend. It is never recorded as income.
- The refund is linked to the original charge, or to the specific item line for itemized purchases (ADR-080 Addendum 01).
- The refund date is when the bank posted it. On the card it appears as a credit in **the statement cycle where it is posted**. Closed statements are never rewritten (ADR-050).

## 3. Rules

1. R > 0, and total refunds on a charge (or item line) cannot exceed its original amount. Over-refunds are rejected.
2. Partial and multiple refunds are allowed within that limit.
3. Same currency as the original charge. FX refunds are out of V1.
4. Book, Principal Initiator and idempotency apply as for every operation (B6/B7). The remaining refundable amount is re-checked inside the transaction.
5. The command enters through the Generic Debt Core → `CreditCardDebtAdapter` as `CardRefund` (B9).

## 4. Charges converted to installments

A refund of a charge that was converted to an installment plan (ADR-070) affects the financing contract.

- **V1 supports a full refund with plan cancellation.** The user records the full refund, and the financing contract is cancelled under ADR-061, with the refund credit posted to the card. Installments already paid stay as history. Any amount the bank returns or re-bills is recorded as the bank shows it.
- **A partial refund of a converted charge is out of V1.** The app explains that the user should record the bank's adjustment when it appears. Plan re-scheduling follows ADR-059 later.

## 5. Out of scope in V1

Chargebacks and disputes, cashback or rewards, merchant store credit, FX refunds, and partial refunds of converted charges.

## 6. Tests

1. Full refund to the card: the liability decreases, the category spend decreases, and the refund appears in the current cycle.
2. Partial then second partial refund; a third that exceeds the original is rejected.
3. Refund to cash for a card purchase: the card is unchanged and cash increases.
4. Refund of one item in an itemized group reduces only that item's category.
5. Refund of a converted charge: a full refund cancels the contract; a partial refund is rejected with an explanation.
6. A closed statement is unchanged. Idempotent retry. Concurrent refunds cannot exceed the original amount.
