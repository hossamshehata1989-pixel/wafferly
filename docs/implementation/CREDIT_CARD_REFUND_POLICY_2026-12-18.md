# Credit Card Refund Policy — V1

**Status:** Proposed (rev 2)
**Date:** 2026-12-18
**Revision history:** rev 1 at b467bf6. Rev 2 applies the ChatGPT review of b467bf6 ("accept with changes", 9 required changes): partial item refunds of converted charges in V1, ADR-058 reference, cancellation vs termination, card credit balance, item-level cap, posting-period reporting, FX rule, cash refunds, and refund links.
**Related:** ADR-035 (Credit Card domain), ADR-050 (statements), ADR-058 (rescheduling), ADR-061 (cancellation/termination), ADR-063 (financing **payment** refund; this policy is the purchase-refund counterpart that ADR-063 explicitly leaves out), ADR-069, ADR-070, ADR-080 + Addendum 01, Decision Package B9, `CREDIT_CARD_DEBT_COMMAND_INVENTORY_2026-12-18.md` (gap 4)
**Migration alignment:** a refund is operation namespace `card_refund` plus links, not a new `transaction_type` (enum Option C). The namespace, its D-13 allow-list entry and its posting-validation branch are added by an approved baseline change; the row shape is set at the Phase 3 gate.

## 1. What a refund is

A **merchant refund** is real money given back by a merchant for a card purchase: a return or a cancelled order. It is **not** a correction. A correction fixes a data-entry mistake in the original charge (B8). A refund is a new financial event on its own date and never rewrites the original charge.

It is also **not** a financing-payment refund. Money returned for an installment payment already made is governed by ADR-063 and is a separate event, even when it happens because of a merchant refund.

## 2. Posting

| Refunded to | Debit | Credit |
|---|---|---|
| The original card (default) | Card liability: R | Expense (original category of the charge or item line): R |
| A cash/bank account (merchant actually returned cash or a transfer) | That receiving asset account: R | Expense (same original category): R |

- The refund reduces spending in the **original category**. It is never recorded as income.
- A cash refund leaves the card liability unchanged.
- The user records **where the merchant actually returned the money**. The app does not assume the card, even when the purchase had a cash down payment and a card-financed part.

## 3. Links

Each refund links to, as applicable:
- the original card charge (single-line purchase), or
- the original item line, and through it the `PurchaseGroup` (ADR-080 Addendum 01 §2.7), and
- the financing contract when the charge was converted (ADR-070).

The refunded amount, destination and category are read from the refund's own transactions. No refunded totals or balances are stored on the original charge, item or group.

## 4. Rules

1. R > 0.
2. **Cap:** cumulative refunds linked to a charge, or to an item line, across **all destinations** (card and cash together), cannot exceed that charge's or line's original amount. Over-refunds are rejected.
3. Partial and multiple refunds are allowed within the cap.
4. The cap is checked **inside the same database transaction** as the write, so concurrent refund attempts cannot exceed it.
5. The cap is **not** compared with the card's current balance. See §5.
6. **Currency:** V1 supports a refund only when the original charge, the refund and the receiving account are all in the **same currency** as the card liability account. If the original purchase was in a foreign currency (for example USD on an EGP card), the refund is **rejected as unsupported in V1**. There is no silent conversion and no reuse of the original EGP equivalent.
7. Book, Principal Initiator and idempotency apply as for every operation (B6/B7).
8. The command enters through the Generic Debt Core → `CreditCardDebtAdapter` as `CardRefund` (B9). The Core routes; the adapter prepares the operation.

## 5. Card credit balance

A valid refund can be larger than the card's current balance. Example: the card owes EGP 500 and a valid EGP 1,000 refund posts. The card now has a **EGP 500 credit balance**: the bank owes the user.

- This is allowed. It is not an error.
- The card shows it as a credit balance ("you have EGP 500 credit"), not as a negative amount due.
- How the account model stores it (negative liability, or an explicit credit presentation) is fixed at the Phase 3 schema gate. It must not need a second account or a shadow balance.

## 6. Statement period and reporting

- The refund date is the date **the bank posted it**. On the card it appears as a credit in **the cycle where it is posted**.
- Closed statements are never rewritten (ADR-050). A closed prior reporting period is not silently restated.
- Period reports show the refund in its posting period. Lifetime and category net spend include it.

## 7. Charges converted to installments (ADR-070)

| Case | V1 behaviour |
|---|---|
| **A. Partial refund, plan unchanged.** The merchant returns one item (or part of the order), the bank posts a card credit, and the installment plan stays as it was. | **Supported.** Record a `card_refund` (Dr card liability / Cr the item's original category). The financing contract and its schedule are **unchanged**. For itemized purchases, the item-level cap applies. |
| **B. The bank changes the plan.** The bank reduces the remaining principal or changes installments because of the refund. | **Out of V1.** This needs an explicit rescheduling workflow (ADR-058). The contract is never changed silently. The app tells the user to record the bank's credit as in case A if it posts one, and that plan changes are not supported yet. |
| **C. Full refund of the whole converted purchase.** | **Supported.** Record the full refund, then change the contract under ADR-061: **cancellation** if the contract is not yet activated; **termination** with an explicit effective date if it is active. Future schedule rows after the effective date are superseded or cancelled. Settled installments stay unchanged as history. Any money the bank returns for installments already paid is a **separate** event under ADR-063. |

## 8. Out of scope in V1

Chargebacks and disputes; cashback or rewards; merchant store credit; foreign-currency refunds (§4 rule 6); bank plan changes caused by refunds (§7 case B); BNPL merchant refunds (ADR-080 Addendum 01 §2.9).

## 9. Tests

1. Full refund to the card: liability decreases, category spend decreases, refund appears in the current cycle.
2. Partial then second partial refund; a third that exceeds the original is rejected.
3. Refund to cash for a card purchase: card unchanged, the receiving account increases, category credited.
4. Itemized group: refund of one item reduces only that item's category; refunds to card and to cash together cannot exceed the item amount.
5. Converted charge, case A: one item refunded, contract and schedule unchanged, card liability reduced.
6. Converted charge, case C: full refund before activation → cancellation; after activation → termination with effective date, paid installments unchanged.
7. Card credit balance: card owes 500, refund 1,000 → credit balance 500, accepted.
8. Refund after statement close: closed statement unchanged; refund in the later cycle.
9. FX: refund of a USD purchase on an EGP card is rejected as unsupported.
10. Concurrent refunds cannot exceed the cap. Idempotent retry gives one effect.
11. Routing: Core routes `CardRefund` to the card adapter and writes no entries itself.
12. A financing-payment refund (ADR-063) is not accepted as a `card_refund`.
