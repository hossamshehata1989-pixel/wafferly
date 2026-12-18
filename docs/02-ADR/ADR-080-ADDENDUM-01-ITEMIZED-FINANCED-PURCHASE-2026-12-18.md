# ADR-080 Addendum 01 — Itemized Financed Purchases (Credit Card Installments and BNPL)

**Status:** Proposed. It replaces Decision Package item L2 once the owner approves it.
**Date:** 2026-12-18
**Amends:** ADR-080 (Accepted; implementation deferred until the Drift cutover gates pass)
**Related:** P0-11A (owner-approved itemized bundle, 2026-11-23), P0-12, ADR-069, ADR-070, ADR-077, ADR-082, Decision Package section L, `DEBT_ENGINE_SCHEMA_REQUIREMENTS_FOR_PHASE3_2026-12-18.md`
**Migration alignment (confirmed by the migration thread, 2026-12-18):** Under enum Option C, debt kinds are operation namespaces plus product tables, not new `transaction_type` values. Balanced multi-line journals and one operation → N transactions are supported structurally. Each new posting shape needs its own validation branch and tests. A system purchase-clearing ledger account per Book/currency is acceptable and is added with the baseline change.

## 1. Problem

Owner requirement (2026-12-18): one order with several products, financed by a credit-card installment plan or BNPL (for example valU), records **each product as its own line with its own category**.

ADR-080 allows one down payment and **one** financed charge per group. Approved item L2 recorded the down payment as an immediate repayment of the new liability. That fits BNPL but **not credit cards**. The bank charges the card only the financed part (P − D), so L2 would show the full price as card charges followed by a "payment", which does not match the statement and distorts the statement amount due.

## 2. Decision

### 2.1 Scope

This applies to a `PurchaseGroup` in **itemized mode** (P0-11A) whose funding includes a financed part, either a credit-card installment conversion or a BNPL contract. Single-line financed purchases keep ADR-080 as it is.

### 2.2 Lines

Each line has an ordinal, description, final amount (net of its own discount), exactly one category and an optional subcategory. Shipping is its own positive line (P0-11 Decision C). Quantity × unit price is deferred.

Invariant: **P (purchase total) = sum of line amounts.** Down payment D: 0 ≤ D < P (ADR-077). Financed principal = P − D.

### 2.3 Posting: purchase clearing

One logical operation (its own namespace, for example `financed_purchase`, added to the operation-namespace catalog and the engine D-13 allow-list by approved migration). It posts one balanced journal set:

| Step | Debit | Credit |
|---|---|---|
| Each line i | Expense (category of line i): amount i | Purchase clearing: amount i |
| Down payment (if any) | Purchase clearing: D | Chosen down-payment account: D |
| Financed part | Purchase clearing: P − D | Card liability **or** BNPL liability: P − D |

- The purchase clearing account is one system ledger account per Book/currency. It is **zero after every operation**. A non-zero clearing balance is an integrity violation.
- **Credit card:** the financed part is **one card charge of P − D**, which matches the bank statement. It is then converted under ADR-070, inside the same atomic operation (ADR-080 §2.6), and statement treatment follows ADR-069. If the down payment uses the same card (ADR-077 allows this), it is a second, non-converted card amount D, shown separately on the statement.
- **BNPL:** the financed part credits the BNPL liability for P − D. One financing contract per group, principal P − D.
- **Category analytics** come from the item lines' expense postings. The funding lines carry no category.
- The exact mapping to transaction rows (which shapes, and the `from`/`to` account semantics) is fixed at the Phase 3 schema gate. Each new shape needs its posting-validation branch and tests (migration thread note).

### 2.4 Relationship records

- `PurchaseGroup`: merchant, external order reference, purchase date, total P, currency, notes (ADR-080 §2.1).
- Line links: (group id, ordinal) → item transaction.
- Funding links: down-payment component, financed component, and the financing contract. **Exactly one** financing contract per group.
- ADR-080's "one active component per role" is relaxed only for the `item` role. `down_payment` and `financed` stay single.

### 2.5 Atomicity and idempotency

Unchanged from ADR-080 §2.6–2.7. Group, lines, down payment, financed charge or BNPL recognition, contract, schedule and idempotency receipt all commit together or not at all. A retry produces at most one effect.

### 2.6 Edits, refunds and corrections

- Editing an item's description, category or subcategory is item-level metadata or a category correction. Amount changes require the unified purchase workflow (ADR-080 §3).
- A merchant refund of one item follows the Credit Card Refund policy (`CREDIT_CARD_REFUND_POLICY_2026-12-18.md`). For BNPL refunds, the provider's adjustment follows ADR-059/061 contract rules. V1 scope is set in that policy.
- No mixed currencies and no multiple financed sources in one group in V1.

## 3. What this replaces

Decision Package item **L2** ("down payment as an immediate liability repayment") is replaced by §2.3 for **both** credit card and BNPL, so one model is used. L1 (N lines under one operation) and L3 (many item components per group) are kept and refined here.

## 4. Required tests

1. Three lines in different categories, card, no down payment: one card charge equal to P, converted; category totals equal the line amounts; clearing is zero.
2. Same with a cash down payment: card charge equals P − D; cash decreases by D; categories carry full line amounts.
3. Down payment from the same card: two card amounts, D (not converted) and P − D (converted). The statement shows both correctly.
4. BNPL with a down payment: BNPL liability equals P − D; one contract per group.
5. Rejections: sum(lines) ≠ P, D ≥ P, mixed currency, a second financing contract.
6. Injected failure after each write leaves nothing. An idempotent retry gives one effect.
7. The integrity check flags any non-zero clearing balance.
