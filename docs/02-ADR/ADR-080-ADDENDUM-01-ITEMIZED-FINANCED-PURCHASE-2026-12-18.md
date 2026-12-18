# ADR-080 Addendum 01 — Itemized Financed Purchases (Credit Card Installments and BNPL)

**Status:** Accepted by the owner on 2026-12-18 12:35 Cairo, after ChatGPT's final review. Accepting this document does not authorize code or schema changes; the migration and implementation gates still apply. Previous status: Proposed (rev 5: FIN-MVP references and V1-scope marking of tests 12-13 per ChatGPT final review of dc6ea1a). It replaces Decision Package item L2 once the owner approves it.
**Date:** 2026-12-18
**Revision history:** rev 1 at b467bf6. Rev 2 applies the ChatGPT review of b467bf6 ("accept with changes", 8 required changes): explicit logical transaction roles and D-13 result, card and BNPL adapter paths, zero-clearing execution guard, refund links, BNPL refund scope, and the Phase 3 requirements update.
Rev 3 (owner decision, 2026-12-18): BNPL merchant refunds are in V1, and provider plan changes after a refund are recorded by manual schedule revision (refund policy rev 3 §7.2, §8).
Rev 4 applies the ChatGPT review of rev 3: product-neutral refund links, ADR-063 separation, Phase 3 reference, BNPL refund and lifecycle tests.
**Amends:** ADR-080 (Accepted; implementation deferred until the Drift cutover gates pass)
**Related:** P0-11A (owner-approved itemized bundle, 2026-11-23), P0-12, ADR-069, ADR-070, ADR-077, ADR-082, ADR-086, FIN-MVP V1.4 + Amendment 02 (refund-caused provider-entered revision) + Amendment 03 (Accepted, refund-caused payment refund and closure), ADR-058 Addendum 01, Generic Debt D1/D2, Decision Package section L, `CREDIT_CARD_REFUND_POLICY_2026-12-18.md`, `DEBT_ENGINE_SCHEMA_REQUIREMENTS_FOR_PHASE3_2026-12-18.md`
**Migration alignment (confirmed by the migration thread, 2026-12-18):** Under enum Option C (owner decision 2026-12-17), debt kinds are operation namespaces plus product tables, not new `transaction_type` values. One operation → N transactions is supported. Each new posting shape needs its own validation branch and tests. A system purchase-clearing ledger account per Book/currency is acceptable. New namespaces are added only by an approved baseline change, with D-13 allow-list parity.

## 1. Problem

Owner requirement (2026-12-18): one order with several products, financed by a credit-card installment plan or BNPL (for example valU), records **each product as its own line with its own category**.

ADR-080 allows one down payment and **one** financed charge per group. Approved item L2 recorded the down payment as an immediate repayment of the new liability. That fits BNPL but **not credit cards**. The bank charges the card only the financed part (P − D), so L2 would show the full price as card charges followed by a "payment". That does not match the statement and distorts the amount due.

## 2. Decision

### 2.1 Scope and relationship to P0-11A / P0-12

This applies to a `PurchaseGroup` in **itemized mode** whose funding includes a financed part: a credit-card installment conversion or a BNPL contract. Single-line financed purchases keep ADR-080 unchanged.

This is a **separate financed-purchase extension**. It reuses P0-11A's rules: one operation creates N expense transactions; each has exactly one category; there is one system Expense Ledger Account per Book/currency. It also reuses P0-12's foundations: ordered replay result, transaction-level category, and an atomic Drift write. It does **not** change the P0-12 Expense First Slice, which excludes financing, BNPL, settlement, returns and refunds, and it is not covered by that approval.

### 2.2 Lines

Each line has an ordinal, a description, a final amount (net of its own discount), exactly one category and an optional subcategory. Shipping is its own positive line (P0-11 Decision C). Quantity × unit price is deferred.

Invariants: **P = Σ aᵢ** (sum of line amounts); down payment 0 ≤ D < P (ADR-077); financed principal **F = P − D > 0**.

### 2.3 Posting: purchase clearing

| Component | Debit | Credit |
|---|---|---|
| Each line i | Expense (category of line i): aᵢ | Purchase clearing: aᵢ |
| Down payment (if D > 0) | Purchase clearing: D | Chosen down-payment account: D |
| Financed part | Purchase clearing: F | Card liability **or** BNPL liability: F |

Result: expenses increase by P exactly once; the down-payment account decreases by D; the liability increases by F; clearing ends at zero. There is no duplicate expense, no artificial card payment and no duplicate liability.

**Purchase clearing account.** A **ledger-only system account**, exactly one per (book_id, currency_code). It is not a user-facing Account: users cannot select it, and it is not shown in account lists. It is not a balance source and is excluded from net worth. It does not replace the Expense Ledger Account.

### 2.4 Logical transactions and D-13 result

One logical operation in namespace `financed_purchase` creates these transactions, in this order. The physical row shape and `from`/`to` columns are fixed at the Phase 3 schema gate. The roles and amounts below are the logical contract.

| Order | Role | Count | Amount | Logical effect | Category |
|---|---|---|---|---|---|
| 1…N | `item_expense` | N (one per line, by ordinal) | aᵢ | Expense ← purchase clearing | Line's category (exactly one) |
| N+1 | `down_payment_funding` | 0 or 1 (only if D > 0) | D | Clearing ← down-payment account. If the account is the same card, this is an ordinary card charge of D, **not converted**, and never a card payment or liability repayment. | None |
| last | `financed_funding` | exactly 1 | F | Clearing ← card liability (card charge of F) or BNPL liability | None |

- There is **no aggregate purchase expense transaction** for the group total. Expense appears only on the N item lines.
- The D-13 ordered result lists exactly these transactions, in this order: N, N+1 or N+2 ids. A retry returns the same list.
- Funding transactions carry no category. Category analytics come only from item lines.

### 2.5 Adapter paths

The Generic Debt Core routes a typed `FinancedPurchase` command. It never builds or writes accounting entries itself. The product adapter prepares the FinancialOperation, and the engine writes it through the same durable UnitOfWork (D1/D2).

- **Credit card (`CreditCardDebtAdapter`).** `financed_funding` is a card-specific charge that debits clearing and credits card liability F. It does **not** debit Expense, because the item lines already recognise it. This F charge is the **originating charge** referenced by the ADR-070 conversion, which happens inside the same operation (ADR-080 §2.6). The F charge is never posted twice or replaced by another liability. The statement treats it under ADR-069 installment eligibility, and the original financed principal is not added again. A same-card D charge stays an ordinary statement item.
- **BNPL (`BnplDebtAdapter`).** `financed_funding` credits the BNPL liability F. The adapter creates exactly **one financing contract per group**, with principal F, and its schedule, inside the same operation. FIN-MVP V1.4 applies: contracts and schedules are contractual tracking data, not a second balance ledger.
- ADR-086 is unaffected: paying a later BNPL installment by card is a separate card event, and purchase clearing applies only to the original purchase.

### 2.6 Zero-clearing execution guard

1. Before the database transaction commits, the operation checks that the clearing account's net movement for this operation is exactly zero, and that clearing's balance for the Book/currency is zero.
2. A non-zero result **aborts and rolls back the whole operation**. It is not a warning.
3. Concurrent operations and interrupted or retried operations cannot leave residual amounts. Every write is inside one UnitOfWork with the idempotency receipt (B6/B7, D5-P0-02).
4. Failure-injection tests (§5) prove rollback after each individual write.

### 2.7 Relationship records

- `PurchaseGroup`: merchant, external order reference, purchase date, total P, currency, notes (ADR-080 §2.1).
- Line link: (group id, ordinal) → `item_expense` transaction.
- Funding links: (group id, role) → `down_payment_funding` / `financed_funding` transaction; group → financing contract (**exactly one**).
- Refund link: refund operation (`card_refund` or `bnpl_refund`) → original item line (and through it the group), and → the group's financing contract (card conversion or BNPL). The refund's amount, destination and category are read from its own transactions. The group record stores **no** refunded totals or balances.
- ADR-080's "one active component per role" is relaxed only for the `item` role. `down_payment` and `financed` stay single.

### 2.8 Atomicity and idempotency

Group, line links, funding links, all journals, card conversion or BNPL contract and schedule, and the idempotency receipt commit together or not at all (ADR-080 §2.6–2.7). One durable operation identity; a retry produces at most one effect and the same ordered result.

### 2.9 Edits and refunds

- Editing an item's description, category or subcategory is item-level metadata or a category correction. Amount changes require the unified purchase workflow (ADR-080 §3).
- Merchant refunds of one item or the whole order, for **card and BNPL**, follow `CREDIT_CARD_REFUND_POLICY_2026-12-18.md` (rev 4, "Financed Purchase Refund Policy"): partial item refunds, split posting between liability and money actually received, and, when the provider changes the plan, a refund-caused provider-entered schedule revision (ADR-058 Addendum 01, FIN-MVP Amendment 02). Wafferly never recalculates the plan.
- A full refund changes the contract (ADR-061) only when the financing obligation is actually extinguished. In V1 this transition and the ADR-063 payment refund below are refund-caused only (FIN-MVP Amendment 03).
- Money returned for installments already paid is a **financing-payment refund under ADR-063**, separate from the merchant purchase refund. The purchase expense is reversed exactly once.
- No mixed currencies and no multiple financed sources in one group in V1.

## 3. What this replaces

Decision Package item **L2** ("down payment as an immediate liability repayment") is replaced by §2.3–2.4 for **both** credit card and BNPL, so there is one model. L1 (N lines under one operation) and L3 (many item components per group) are kept and refined here.

## 4. Phase 3 baseline impact

Listed in `DEBT_ENGINE_SCHEMA_REQUIREMENTS_FOR_PHASE3_2026-12-18.md` (rev 3): purchase clearing ledger account; namespaces `financed_purchase`, `card_refund`, `bnpl_refund` with D-13 allow-list entries and validation branches; group/line/funding/refund relationships; refund-caused schedule-revision event and schedule versions. `transaction_type` stays small.

## 5. Required tests

1. Three lines in different categories, card, no down payment: one card charge equal to P, converted; category totals equal line amounts; clearing is zero; D-13 result lists N+1 ids in order.
2. Same with a cash down payment: card charge equals F = P − D and only F is converted; cash decreases by D; categories carry full line amounts; result lists N+2 ids.
3. Down payment from the same card: two card charges, D (not converted, not a payment) and F (converted). The statement shows D as an ordinary item and only eligible installments of F.
4. BNPL with a down payment: BNPL liability equals F; exactly one contract per group, principal F.
5. Rejections: Σ lines ≠ P, D ≥ P, mixed currency, a second financing contract, a second financed component.
6. Failure injected after each individual write rolls back everything. An idempotent retry gives one effect and the same ordered result.
7. Zero-clearing guard: a forced imbalance aborts the operation; nothing is committed.
8. Routing: the Core routes the command to the card or BNPL adapter and writes no entries itself.
9. Clearing account is absent from account pickers, account lists and net worth.
10. BNPL group, one-item refund split between liability reduction and cash actually received: liability and that item's category only; unconfirmed cash leg not posted.
11. BNPL group, full refund with the cash down payment returned: liability 0, cash +D, all item categories reversed once.
12. BNPL group, full refund after installments were paid: ADR-063 payment refund separate; purchase expense reversed exactly once.
13. A refund paid entirely in cash while the BNPL liability remains does not cancel or terminate the contract.
