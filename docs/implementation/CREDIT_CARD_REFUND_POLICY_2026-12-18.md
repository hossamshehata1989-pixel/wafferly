# Credit Card and BNPL Refund Policy — V1

**Status:** Proposed (rev 3)
**Date:** 2026-12-18
**Revision history:** rev 1 at b467bf6. Rev 2 applies the ChatGPT review of b467bf6 ("accept with changes", 9 required changes): partial item refunds of converted charges in V1, ADR-058 reference, cancellation vs termination, card credit balance, item-level cap, posting-period reporting, FX rule, cash refunds, and refund links.
Rev 3 (owner decision, 2026-12-18): when the provider changes the plan because of a refund, the user enters the new installments **manually** (§8), so the case is supported in V1 instead of excluded. BNPL merchant refunds are brought into V1 with the same mechanism (§7.2). The file name is kept for traceability.
**Related:** ADR-052, ADR-035 (Credit Card domain), ADR-050 (statements), ADR-058 (rescheduling), ADR-061 (cancellation/termination), ADR-063 (financing **payment** refund; this policy is the purchase-refund counterpart that ADR-063 explicitly leaves out), ADR-069, ADR-070, ADR-080 + Addendum 01, Decision Package B9, `CREDIT_CARD_DEBT_COMMAND_INVENTORY_2026-12-18.md` (gap 4)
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

## 7. Financed purchases

### 7.1 Card charges converted to installments (ADR-070)

| Case | V1 behaviour |
|---|---|
| **A. Partial refund, plan unchanged.** The merchant returns one item (or part of the order), the bank posts a card credit, and the installment plan stays as it was. | Record a `card_refund` (Dr card liability / Cr the item's original category). Contract and schedule **unchanged**. For itemized purchases, the item-level cap applies. |
| **B. Partial refund, the bank changes the plan.** The bank reduces the remaining principal or changes the installments. | Record the `card_refund` as in A. Then the user records the bank's new installments through a **manual schedule revision** (§8). |
| **C. Full refund of the whole converted purchase.** | Record the full refund, then change the contract under ADR-061: **cancellation** if not yet activated; **termination** with an explicit effective date if active. Future schedule rows after the effective date are superseded or cancelled. Settled installments stay unchanged. Money the bank returns for installments already paid is a **separate** event under ADR-063. |

### 7.2 BNPL purchases (for example valU)

Namespace `bnpl_refund`, through the Generic Debt Core → `BnplDebtAdapter`. Same rules as §2–§6, with the BNPL liability in place of the card liability:

| Refunded to | Debit | Credit |
|---|---|---|
| The BNPL contract (provider reduces what the user owes) | BNPL liability: R | Expense (original category of the item line): R |
| A cash/bank account (merchant or provider returns money, for example the down payment) | That receiving asset account: R | Expense (same original category): R |

- The part credited to the BNPL liability cannot exceed that contract's outstanding liability. Any excess the provider pays back is recorded to the account where it actually arrived. There is no BNPL credit balance in V1.
- The item-level cap (§4 rule 2) applies across all destinations.
- **Plan unchanged:** contract and schedule unchanged.
- **Provider changes the plan:** manual schedule revision (§8).
- **Full refund of the whole group:** ADR-061 cancellation or termination, as in §7.1 case C. A down payment returned in cash is a cash refund line in the same refund operation.

## 8. Manual schedule revision (ADR-058 rescheduling, provider-entered)

When the bank or BNPL provider changes the installments because of a refund, Wafferly does **not** recalculate the plan. The user enters what the provider shows.

**Example.** A 12,000 order on 12 installments of 1,000. Three are paid. One item worth 2,000 is returned. The refund reduces the liability and the item's category by 2,000. The bank now shows 9 installments of 778. The user enters "778 × 9, starting next due date".

Rules:
1. It is an explicit **schedule revision event** on the financing contract (ADR-058 §2): rescheduling, not restructuring. It changes contractual tracking only and posts **no journal**. Money truth stays in the ledger (FIN-MVP V1.4).
2. Inputs: effective date (the next unpaid due date or later), and either "amount × count" or an explicit list of future amounts and dates. Optional principal/interest split only if the provider shows it (`ComponentSource = providerConfirmed`). Otherwise the rows are `totalOnly`. Wafferly never invents a split (FIN-MVP).
3. Only **future unpaid** rows on or after the effective date are superseded. Paid or settled rows are never changed. The previous schedule is kept as a superseded version for audit.
4. The revision links to the refund that caused it. It may be recorded with the refund or later, when the new plan appears.
5. **Consistency check (warning, not a block):** the app shows the outstanding financed amount after the refund next to the new remaining schedule total. If the new total is **lower** than the outstanding amount, the user must confirm ("the provider's plan is less than what you still owe"). A higher total is normal, because it may include interest.
6. Book, Principal Initiator, idempotency and atomicity apply. A retry gives one revision.
7. Out of V1: revisions not caused by a refund (term extensions, restructuring agreements, ADR-058 §3B). The same event can be reused for them later.

## 9. Out of scope in V1

Chargebacks and disputes; cashback or rewards; merchant store credit; foreign-currency refunds (§4 rule 6); automatic plan recalculation by Wafferly; schedule revisions not caused by a refund.

## 10. Tests

1. Full refund to the card: liability decreases, category spend decreases, refund appears in the current cycle.
2. Partial then second partial refund; a third that exceeds the original is rejected.
3. Refund to cash for a card purchase: card unchanged, the receiving account increases, category credited.
4. Itemized group: refund of one item reduces only that item's category; refunds to card and to cash together cannot exceed the item amount.
5. Converted charge, case A: one item refunded, contract and schedule unchanged, card liability reduced.
6. Converted charge, case B: refund posted, then manual revision 778 × 9 supersedes only future unpaid rows; paid rows and the old version are kept; rows are `totalOnly`; no journal from the revision.
7. Converted charge, case C: full refund before activation → cancellation; after activation → termination with effective date, paid installments unchanged.
8. Card credit balance: card owes 500, refund 1,000 → credit balance 500, accepted.
9. Refund after statement close: closed statement unchanged; refund in the later cycle.
10. FX: refund of a USD purchase on an EGP card is rejected as unsupported.
11. Concurrent refunds cannot exceed the cap. Idempotent retry gives one effect.
12. Routing: Core routes `CardRefund` to the card adapter and writes no entries itself.
13. A financing-payment refund (ADR-063) is not accepted as a `card_refund`.
14. BNPL partial refund: BNPL liability and item category reduced; credit to the liability above its outstanding amount is rejected; excess goes to the receiving account.
15. BNPL full refund with cash down payment returned: liability cleared, cash increased by D, all item categories reversed, contract cancelled or terminated under ADR-061.
16. Manual revision with a new total lower than the outstanding amount requires explicit confirmation.
