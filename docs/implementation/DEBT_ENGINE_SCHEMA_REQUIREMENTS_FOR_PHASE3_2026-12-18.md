# Debt Engine — Requirements for the Phase 3 Schema Baseline

**Status:** Requirements input for the Hive→Drift Phase 3 schema work. This is **not** a schema design and **not** a schema change.
**Date:** 2026-12-18
**Revision:** rev 6 (2026-12-18): G5 and G9 checked against the uploaded originals; G11–G13 added. Rev 5 (2026-12-18): adds the schema gap decisions G1–G9 (`DEBT_SCHEMA_GAP_DECISIONS_2026-12-18.md`, Proposed) in new §6, and updates source statuses (all refund/financed-purchase docs, Safe to Spend rev 3 and the loan schedule input contract are now owner-accepted). Rev 4 (2026-12-18): refund-contract links for card and BNPL, common underlying refund reference, confirmed-receipt rule, three separate atomicity boundaries, ADR-063 scope label (ChatGPT final review of dc6ea1a). Rev 3: Rev 3 adds `bnpl_refund`, BNPL split refunds, the refund-caused schedule-revision event and schedule versions (owner decision 2026-12-18, ChatGPT review of 9b8c2d2). Rev 2: Rev 1 said the catalog decision was pending and deferred two items. That is superseded: enum Option C was already decided by the owner (2026-12-17), and the migration thread confirmed it. The ADR-080 itemized addendum and the card refund policy are now written (Proposed), and this file includes what they need.

**Why this exists:** The owner asked (2026-12-18) that debt design work must not conflict with the migration or cause rework. This file lists what the debt engine will need, so the Phase 3 baseline can include it once instead of being reworked later.

**Enum policy (Option C):** `transaction_type` stays a small fixed set of money-movement shapes. Debt kinds are **operation namespaces** plus product tables and specialist validation/planner branches, never new generic transaction types. Each new namespace is added only by an approved baseline change, with D-13 allow-list parity.

Sources: `DEBT_ENGINE_OWNER_DECISION_PACKAGE_2026-12-17.md` (owner-approved), `ADR-080-ADDENDUM-01-ITEMIZED-FINANCED-PURCHASE-2026-12-18.md` (Accepted), `CREDIT_CARD_REFUND_POLICY_2026-12-18.md` (Accepted, Financed Purchase Refund Policy), `ADR-058-ADDENDUM-01-REFUND-CAUSED-PROVIDER-ENTERED-REVISION-2026-12-18.md` (Accepted), `FINANCING_MVP_SCOPE_AMENDMENT_02_REFUND_CAUSED_REVISION_2026-12-18.md` and `_03_` (Accepted), `LOAN_SCHEDULE_INPUT_CONTRACT_2026-12-18.md` (Accepted rev 4), `SAFE_TO_SPEND_V1_POLICY_2026-12-18.md` (Accepted rev 3), `DEBT_SCHEMA_GAP_DECISIONS_2026-12-18.md` (Accepted), `SAVING_CIRCLE_V1_POLICY_2026-12-18.md` (Accepted), `FINANCING_FEE_AND_INSURANCE_CONTRACT_2026-12-17.md` (Accepted), `CREDIT_CARD_DEBT_COMMAND_INVENTORY_2026-12-18.md`.

## 1. Account types and system accounts

| Need | Source | Note |
|---|---|---|
| Personal Debt position per agreement: liability (borrowed) and receivable asset (lent) | C5 | One account per agreement, created with the agreement |
| `savingCircleLiability` (group liabilities) | Saving Circle §12 | Legacy `savingCircle`/`rosca` stay asset/receivable |
| Saving Circle receivable per share | Saving Circle §12, G7 | Reuse existing `savingCircle` (asset, receivable); `rosca` not reused |
| Temporary Debt system account `system_key = 'temp_debt_account'`, one per **(Book, currency)**, lazy, exact-key lookup | ADR-082, E4, G1 | Per-currency cardinality accepted by owner (G1); shown to the user as one Temporary Debt with per-currency amounts |
| Loan / BNPL liability per contract | D4 | Existing `loan` / `installment` types may suffice; verify |
| **Purchase clearing** system ledger account, exactly one per (book_id, currency_code) | ADR-080 Add. 01 §2.3 | Ledger-only: not a user-facing Account, not selectable, not a balance source, excluded from net worth; does not replace the Expense Ledger Account |
| Card liability able to hold a **credit balance** (refund larger than amount owed) | Refund policy §5 | Negative liability or explicit credit presentation; no second account or shadow balance |

## 2. Operation kinds the debt engine will post

Each is an operation namespace (Option C) mapped to existing transaction shapes, with its own posting-validation branch and tests. Exact row mapping is fixed at the schema gate.

| Kind (namespace, indicative) | Effect | Source |
|---|---|---|
| Debt recognition (borrow / lend) | Cash ↔ liability/receivable | D5 posting matrix |
| Debt settlement (repay / collect) | Cash ↔ liability/receivable | D5 posting matrix |
| Debt forgiveness (both directions) | Liability → income, or expense → receivable | C4 |
| Temporary Debt origination | Expense funded (partly) by the temp-debt liability | E2 |
| Temporary Debt settlement | Cash → temp-debt liability | E3 |
| Circle contribution (one payment split across shares, receivable and/or liability) | Multi-line | Saving Circle §4 |
| Circle payout receipt | Cash + fee expense → receivable + liability (multi-line) | Saving Circle §5 |
| Loan origination with fee deducted from disbursement | Bank + fee expense → liability (multi-line) | Fee contract §3.2 |
| **`financed_purchase`** (itemized, card or BNPL) | Ordered transactions: N `item_expense` (expense ← clearing, one category each), optional `down_payment_funding` (clearing ← account, D), one `financed_funding` (clearing ← card or BNPL liability, P − D). No aggregate expense transaction. | ADR-080 Add. 01 §2.3–2.4 |
| **`card_refund`** | Dr card liability R_L + Dr receiving asset R_C / Cr original item categories R (one credit per item line) | Refund policy §2 |
| **`bnpl_refund`** | Same split shape with the BNPL liability | Refund policy §2, §7 |

Validation branches needed for the new namespaces:
- `financed_purchase`: Σ item amounts = P; 0 ≤ D < P; same Book and currency on every line; permitted source/destination accounts per role; exactly one financed component and one contract; **zero-clearing postcondition before commit** (abort on non-zero).
- `card_refund`: R = R_L + R_C > 0; one logical operation may carry both debit legs and several category credits; cumulative refunds per charge or item line ≤ original amount across all destinations, checked in-transaction; same currency as the card liability account (FX rejected in V1); card liability may go to a credit balance; the asset debit R_C is permitted **only after the user confirms the money was actually received**.
- `bnpl_refund`: same split, cap and currency rules (BNPL contract currency); R_L ≤ the contract's outstanding liability (no BNPL credit balance in V1); R_C only after confirmed receipt.
- ADR-063 financing-payment refund: a distinct compensating operation (Dr receiving account / Cr liability), never accepted under the two refund namespaces. **In V1 for refund-caused cases only** (FIN-MVP Amendment 03, owner direction 2026-12-18); must reference the causing merchant refund. Refund-caused ADR-061 closure is also in V1.

Atomicity and idempotency, three separate boundaries (one durable identity each; D-13 result identical on replay):
- `financed_purchase`: PurchaseGroup, line and funding links, journals, card conversion or BNPL contract and schedule, zero-clearing guard and idempotency receipt commit together.
- `card_refund` / `bnpl_refund`: refund transactions, refund links and idempotency receipt commit together. A refund never creates or edits the PurchaseGroup, contract or schedule in the same write.
- Schedule revision: new schedule version, superseded-row marks and revision idempotency record commit together in their own non-financial UnitOfWork, with an empty D-13 transaction list.

## 3. Itemized financed purchases: L2 replaced

Rev 1 of this file reported that approved item L2 (down payment as liability repayment) is wrong for credit cards, and recommended a purchase-clearing account. That is now settled: ADR-080 Addendum 01 (Accepted) uses **purchase clearing for both card and BNPL** and replaces L2 entirely. L2 no longer stands for BNPL either. Option (b) pro-rata split was rejected.

## 4. Product (non-financial) tables

Names and keys are decided at the schema gate.

- Personal Debt agreement (immutable metadata, counterparty ref, position ref).
- External party (product-owned counterparty: id plus display-name snapshot).
- Debt source reference (`DebtSourceRef` physical storage, B5).
- Saving Circle: circle, share, terms version, turn swap, dues link, payout reconciliation, allocation lines.
- PurchaseGroup header (ADR-080) plus line link (group id, ordinal, transaction id) for itemized purchases.
- Funding link (group id, role `down_payment` / `financed`, transaction id) and group → financing contract (exactly one).
- Refund link: refund operation → original card charge or item line (and its group), and → the financing contract **whenever one exists: card conversion (ADR-070) or BNPL contract**.
- Underlying refund reference: one provider/merchant refund may be posted as several `card_refund`/`bnpl_refund` operations (each with its own operation id and idempotency); they share a common underlying refund reference.
- **Refund-caused schedule revision event** (ADR-058 Addendum 01): its own stable identity, separate from the refund operation id; Book, Principal Initiator, contract id, causing refund id, effective date, old and new version ids; durable idempotency record. Non-financial: no journal, no `transaction_type`, empty D-13 transaction list; still a durable domain mutation committed in one Drift transaction.
- Financing schedule **versions**: link old → new, mark the effective version, keep superseded rows. Row eligibility: settled rows, rows with any payment allocation and overdue rows are kept; no overlap between versions or with kept rows. `ComponentSource` per revised row is `providerConfirmed` or `totalOnly`; `wafferlyCalculated` is not allowed for revisions.
- The financing contract keeps its original principal and terms; no mutable outstanding balance column.
- These tables hold **relationships only**: no refunded totals, remaining balances or amounts that duplicate the ledger.
- Loan contract charges (type × timing) and `InterestCalculationMethod` plus `ComponentSource` on the financing contract/schedule.

## 5. Provenance on every financial record

Book id and Principal Initiator (B6, D5-P0-03/04) on transactions, corrections, invalidations and idempotency receipts.

## 6. Gap decisions G1–G14 (ACCEPTED by owner 2026-12-18 17:07 Cairo, `DEBT_SCHEMA_GAP_DECISIONS_2026-12-18.md`)

- **G1 Temporary Debt per (Book, currency):** unique (book_id, system_key, currency_code); settlement in the same currency; cross-currency = explicit exchange then settlement.
- **G2 Temporary Debt planned repayment:** a Commitment of kind *Temporary Debt repayment*, DebtSourceRef to the account, priority locked Must; no other stored amount.
- **G4 Card statement record:** one per (card account, cycle key), unique; cycle start, closing date, due date; calculated statement amount and minimum due at close; **append-only bank-entered entries** (statement amount, minimum due, who/when; latest effective); closed fields immutable; **no paid amount or remaining balance stored** (oldest-first matching is derived, ADR-073).
- **G5 Multi-source / liability-funded settlement (ADR-086, owner directions 2026-11-20):** settlement identity; one beneficiary liability with settled amount and allocation scope/date; one or more funding legs (account, amount settled, amount charged, linked fee, external reference); deterministic leg/fee identities linked from the receipt; `transfer` shape with own classification; same Book and currency; beneficiary ≠ funding account; whole-operation correction; credit limit = warning only.
- **G6 Personal Debt:** agreement and position account never deleted; settled derived; agreement label editable, account name system-generated; expected date = single-occurrence Commitment linked by DebtSourceRef with optional expected amount; C7 legacy conversion void (Pre-Launch Reset).
- **G7 Saving Circle:** receivable = existing `savingCircle` type; liability = new `savingCircleLiability`.
- **G8 DebtSourceRef:** structured columns (module code from governed list, source id, optional version) plus book_id; no serialized strings (recommendation; the schema gate decides).
- **G9 Financing installments and allocations (ADR-084 §2.12; ADR-055 Accepted 2026-11-18):** installment rows (identity, original due date, currency, components); allocation entries per installment per component with provenance (`external_historical` vs in-app, in-app linked to the payment op); history has no ledger effect; persisted OPEN / PARTIALLY_SETTLED / SETTLED consistent with allocations in the same transaction; due/overdue derived; uniqueness, FK and over-allocation constraints; payment + allocations + receipt atomic. "ADR-085" file = superseded draft of ADR-084.
- **G11 Payment refunds (ADR-063) in V1 for any confirmed provider refund:** link to original payment required; link to a merchant refund optional.
- **G12 One-sided settlement:** "funding confirmed, beneficiary pending" state; funding leg posted against a receivable on the provider; applied to the debt on confirmation (amends ADR-086 D-08).
- **G13 Commitment currency:** explicit, validated against linked accounts.
- **G14 Shared financing contract, not card-only:** origin by product (card charge / PurchaseGroup or BNPL plan / loan disbursement / onboarding with no origin); explicit product identity; keep v3 card specialist tables (card profile with limit, cycle and due-date rule, reminder days; statement–installment contribution; conversion receipt) plus the G4 statement record. No generic debt table.
- **Commitments** (from Safe to Spend rev 3, Accepted): `priority` must/need/want, default need, debt-linked kinds locked must; single-occurrence schedule rule supported; Allocations carry a source reference to the due they cover.
- **Loans** (loan schedule input contract rev 4, Accepted): frequency enum, persisted installmentCount, explicit first due date, optional Disbursement Date, interest calculation method, ComponentSource per row; periodsPerYear derived, never stored as input.
