# Debt Engine — Requirements for the Phase 3 Schema Baseline

**Status:** Requirements input for the Hive→Drift Phase 3 schema work. This is **not** a schema design and **not** a schema change.
**Date:** 2026-12-18
**Why this exists:** The owner asked (2026-12-18) that debt design work must not conflict with the migration or cause rework. Two remaining debt items, the ADR-080 itemized addendum and the card refund policy, need **new transaction shapes**. The Phase 3 baseline currently fixes `transaction_type` with shape CHECKs (`schema_v4_core.sql` ~L230–268: expense, income, transfer, credit_card_charge, initial_balance, balance_reconciliation, debt, balance_adjustment). Writing those two policies now would either be constrained by, or force changes to, a catalog that the migration thread is deciding (enum/CHECK policy A/B/C). **So both are deferred.** This file lists what the debt engine will need, so the baseline can leave room for it once instead of being reworked later.

Sources: `DEBT_ENGINE_OWNER_DECISION_PACKAGE_2026-12-17.md` (owner-approved), `SAVING_CIRCLE_V1_POLICY_2026-12-18.md` (Accepted), `FINANCING_FEE_AND_INSURANCE_CONTRACT_2026-12-17.md` (Accepted), `CREDIT_CARD_DEBT_COMMAND_INVENTORY_2026-12-18.md`.

## 1. Account types and system accounts

| Need | Source | Note |
|---|---|---|
| Personal Debt position per agreement: liability (borrowed) and receivable asset (lent) | C5 | One account per agreement, created with the agreement |
| `savingCircleLiability` (group liabilities) | Saving Circle §12 | Legacy `savingCircle`/`rosca` stay asset/receivable |
| Saving Circle receivable per share | Saving Circle §12 | Could reuse an existing receivable type; to be decided |
| Temporary Debt system account `system_key = 'temp_debt_account'`, one per Book, lazy | ADR-082, E4 | Already decided |
| Loan / BNPL liability per contract | D4 | Existing `loan` / `installment` types may suffice; verify |

## 2. Transaction kinds the debt engine will post

Each needs either a catalog value or an approved mapping to an existing shape. The decision belongs to the migration thread's enum policy.

| Kind | Effect | Source |
|---|---|---|
| Debt recognition (borrow / lend) | Cash ↔ liability/receivable | D5 posting matrix |
| Debt settlement (repay / collect) | Cash ↔ liability/receivable | D5 posting matrix |
| Debt forgiveness (both directions) | Liability → income, or expense → receivable | C4 |
| Temporary Debt origination | Expense funded (partly) by the temp-debt liability | E2 |
| Temporary Debt settlement | Cash → temp-debt liability | E3 |
| Circle contribution (one payment split across shares, receivable and/or liability) | Multi-line | Saving Circle §4 |
| Circle payout receipt | Cash + fee expense → receivable + liability (multi-line) | Saving Circle §5 |
| Loan origination with fee deducted from disbursement | Bank + fee expense → liability (multi-line) | Fee contract §3.2 |
| **Card refund** (merchant refund of a card purchase) | Card liability decreases, category spend decreases | Card inventory gap 4. **Policy deferred until the catalog is set.** |
| **Itemized financed purchase** (N item expenses funded by down payment + financed liability) | Multi-line, see §3 | Decision Package L. **ADR-080 addendum deferred until the catalog is set.** |

Several of these are **multi-line** (one journal with three or more lines). The baseline should confirm that one operation can post a balanced multi-line journal, or that they map to N two-sided transactions under one operation (D-2 cardinality).

## 3. Issue found in approved item L2 (itemized financed purchases)

L2 (owner-approved 2026-12-18) records the down payment as an immediate repayment of the new liability. This works for BNPL, but **for credit cards it does not match the bank statement**. The card would show charges for the full price followed by a "payment". In reality the bank only charges the financed part (P − D), and the down payment goes to the merchant. This would also affect statement-due calculations.

Options for the ADR-080 addendum (to decide together with the catalog):

| Option | Idea | Schema impact |
|---|---|---|
| (a) Purchase clearing | Each item: Dr expense / Cr purchase clearing. Funding: Dr clearing / Cr cash D, Cr card or BNPL liability P − D. Clearing nets to zero inside the same atomic operation. The card charge equals P − D, matching the bank. | One system clearing ledger account per Book/currency; a "financed purchase funding" transaction kind |
| (b) Pro-rata split | Each item split into a cash part and a financed part (≤ 2N transactions). | No new account, but the card shows N charges instead of one, and proration is against P0-11 guidance |
| (c) L2 as approved | Down payment as liability repayment | Wrong for cards (above) |

**Recommendation:** (a). The final decision and the ADR-080 addendum wait for the Phase 3 transaction-type catalog. L2 stays approved for BNPL. For credit cards it is **reopened** pending this decision.

## 4. Product (non-financial) tables

Names and keys are decided at the schema gate.

- Personal Debt agreement (immutable metadata, counterparty ref, position ref).
- External party (product-owned counterparty: id plus display-name snapshot).
- Debt source reference (`DebtSourceRef` physical storage, B5).
- Saving Circle: circle, share, terms version, turn swap, dues link, payout reconciliation, allocation lines.
- PurchaseGroup header (ADR-080) plus line link (group id, ordinal, transaction id) for itemized purchases.
- Loan contract charges (type × timing) and `InterestCalculationMethod` plus `ComponentSource` on the financing contract/schedule.

## 5. Provenance on every financial record

Book id and Principal Initiator (B6, D5-P0-03/04) on transactions, corrections, invalidations and idempotency receipts.
