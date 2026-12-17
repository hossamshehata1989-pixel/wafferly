# Wafferly — Debt Engine Owner Decision Package

**Date:** 2026-12-17
**Status:** PROPOSED. Each item waits for an owner decision. Nothing here is accepted until the owner marks it.
**Purpose:** Collect every open Debt Engine question into one place before implementation, so that decisions are not reopened while the Core and adapters are built.
**Scope:** Generic Debt Core, Credit Card adapter, Personal Debt, Loans, BNPL/Installments and Temporary Debt. Saving Circle is covered only for ordering.
**Code, schema or ADR status changes made by this document:** None.

## How to use this document

Each item has: the question, the sources, a recommendation, and an `Owner decision` line. The owner writes **Approve**, **Reject** or a different choice. Once all items in a section are decided, the affected ADR or design document is updated in a separate, reviewable change.

## Sources

| Short name | File | Location |
|---|---|---|
| D0 | `GENERIC_DEBT_ENGINE_AUDIT_D0_20261109.md` | `feature/drift-cutover`, `docs/implementation/` |
| D1 | `GENERIC_DEBT_DOMAIN_BOUNDARIES.md` v1.1 (§14.2 = 10 open questions) | same |
| D2 | `GENERIC_DEBT_CORE_CONTRACTS_V1.md` v1.1 (§16 = 9 owner approvals) | same |
| D2-R | `GENERIC_DEBT_D2_RESOLUTIONS_AND_D3_SCOPE.md` | `Wafferly_Debt_Delta_20261205-130525.zip` only |
| D4 | `GENERIC_DEBT_D4_PERSONAL_DEBT_MODULE.md` | Delta ZIP only |
| D5 | `GENERIC_DEBT_D5_FINANCIAL_OPERATION_INTEGRATION.md`, `GENERIC_DEBT_D5_BLOCKER_REGISTER.md`, `GENERIC_DEBT_D5_POSTING_MATRIX.md` | `feature/drift-cutover` (posting matrix: Delta ZIP only) |
| Delta | `WAFFERLY_DEBT_DELTA_RECONCILIATION_2026-12-05.md` | `feature/drift-cutover` |
| FIN-MVP | `FINANCING_MVP_SCOPE_V1_3-APPROVED.md` (owner-approved 2026-11-18) | project files |
| ADRs | ADR-050, ADR-053 (Accepted), ADR-082, ADR-083, `docs/domains/commitments.md` (Approved) | repository |

D1 §14.2 and D2 §16 overlap. They are merged below. Each item lists the original question numbers it closes.

---

## A. Decisions already made by the owner on 2026-12-17 (to be recorded)

These were decided in the project thread. They are listed here so the package is complete. No further decision is needed unless the owner wants to change one.

| ID | Decision |
|---|---|
| A1 | **Credit card amount due** = the amount due this month = the statement balance. It drives reminders and the Safe to Spend reserve. The minimum due is shown second. It is user-entered from the real statement, or shown with an "estimate" label. Current outstanding is used for net worth and liability size only. *Note:* ADR-050 §11 leaves the minimum-due calculation out of scope. The current 5% + installments estimate needs its own short policy note if it stays. |
| A2 | **Loan creation screen** (3 steps): lender, loan type, principal, term, annual rate. There are two ways to set the installment: calculate it automatically, or enter it manually. The screen also has issuance fee, insurance and notes. |
| A3 | **Calculation method selector** next to the rate: reducing balance, flat, or "don't know". "Don't know" sends the user to manual entry. |
| A4 | After auto-calculation, the screen asks "Is this your bank's installment?" **Yes:** keep the calculated schedule with its principal/interest split. **No:** the user enters the real installment, which is tracked as a **total only** with no invented split (FIN-MVP §2.1). |
| A5 | Issuance fee: "paid once" (default) or "deducted from the loan amount". Insurance: "once" (default) or "with each installment". |
| A6 | The loan summary shows principal, total interest and fees as separate lines (ADR-053). A "total commitment" figure must not leave out interest. |
| A7 | Owed-to-me and I-owe use one data model with a direction. The UI shows them as two clearly separated sections with separate totals, and they are never netted against each other. |
| A8 | Build order: see section H. |

---

## B. Generic Debt Core contract

### B1. No universal persisted Debt aggregate in Core V1
*Closes D1 Q1, D2 §16.1. Source: D2-R01.*

Product modules own their source records (card profile, financing contract, personal debt agreement). The Core routes commands and validates shared rules. It stores no debt table and no balances.

**Recommendation: Approve.** A shared table would turn into a second balance source and would conflict with ADR-082, where Accounts/Ledger own the position.

Owner decision: ______

### B2. Operations shared by all products in V1
*Closes D1 Q2. Source: D2 §5, D2-R06.*

The shared items are the command context (Book, Principal, idempotency, source), the recognize payable/receivable requests, the repay/collect settlement requests, and common cross-field validation. Everything else is delegated to the product adapter: interest, fees, schedules, allocation, statements and lifecycle states.

**Recommendation: Approve.**

Owner decision: ______

### B3. Counterparty identity
*Closes D1 Q3, D2 §16.3. Source: D2-R05, D3 `debt_counterparty_ref.dart`.*

The options are (a) Financial Member only, or (b) Financial Member **or** an external party owned by the product module. An external party has a stable id and a display-name snapshot.

**Recommendation: (b).** Most personal debts are with people who are not members of the Book (friends, relatives, a shop). Linking an external party to a member later must be an explicit relation, never an id swap. This is already implemented in D3.

Owner decision: ______

### B4. No universal lifecycle enum
*Closes D1 Q6. Source: D2 §11.1, D2-R08.*

Each product keeps its own state machine. Card statements, financing contracts and personal agreements do not share one state enum. Settled or open status for Personal Debt is derived from the ledger balance, not stored.

**Recommendation: Approve.**

Owner decision: ______

### B5. Durable source reference (`DebtSourceRef`) serialization
*Closes D1 Q7, D2 §16.2 and §16.9. Source: D2-R §5.*

Every posted debt event must point back to its product record (`moduleCode`, `sourceId`, optional `sourceVersion`).

| Option | Description |
|---|---|
| (a) Structured columns | `source_module_code` (FK to a module catalog), `source_id` and `source_version` on the transaction provenance. The existing `origin_reference` stays for legacy and non-debt use. |
| (b) Versioned string | Encode the reference into `origin_reference`, for example `v1:personal_debt:<id>`. |

**Recommendation: (a) structured columns.** They can be validated by foreign keys and catalogs, which matches the Phase 3 catalog direction. They can be queried for history, and they avoid parsing strings. The module code catalog must contain the six codes: `credit_card`, `loan`, `bnpl`, `temporary_debt`, `personal_debt`, `saving_circle`. The exact column placement is decided with the Phase 3 schema work in the migration thread.

Owner decision: ______

### B6. Book and Principal Initiator on every financial operation
*Closes D2 §16.7. Source: D5-P0-03, D5-P0-04, ADR-083.*

Add `bookId` and `initiatedByPrincipalId` to the execution context and to the persisted transaction record. They are required for new debt operations. There is no fallback to the Book Owner. `actorMemberId` stays separate.

**Recommendation: Approve.** This is a D5 P0 blocker and belongs to the shared financial foundation (migration thread).

Owner decision: ______

### B7. Atomic product mutations, idempotency receipt and settlement re-check
*Closes D2 §16.8. Source: D5-P0-01, D5-P0-02, D5-P1-06, D5 §§11–12.*

One SQLite transaction (the real Drift UnitOfWork) must contain all of the following:

- the product-owned mutation, for example creating a personal debt agreement;
- Transaction, Journal and Ledger entries;
- the idempotency lookup, conflict check and success receipt;
- the re-check of the outstanding amount for a settlement, so overpayment is impossible under concurrent writes.

**Recommendation: Approve.** No production debt write is enabled before this is proven with injected-failure tests on a real SQLite file.

Owner decision: ______

### B8. Corrections and reversals
*Closes D1 Q8. Source: D2 §11.3, D5 posting matrix §3 rule 10.*

Corrections follow the existing append-only correction/invalidation model and never hard-delete. Agreement metadata is immutable. A change creates a new version or a correction event. Status is re-derived from the ledger. Product-specific effects, such as whether a financing schedule is regenerated after a correction, are defined in each product module.

**Recommendation: Approve the principle.** Product rules follow in each module's own document.

Owner decision: ______

### B9. Credit Card adapter: mandatory routing
*Closes D1 Q9. Source: D1 §8, D2 §5.6, correction pack 2026-12-05.*

All debt-affecting card commands go through `GenericDebtCommandService` and then `CreditCardDebtAdapter`, which calls the existing card operations. Typed card commands for V1 are: charge, payment, refund, correction/invalidation, and financing conversion.

Gate: all existing card tests pass unchanged, and there is no direct UI or service path that bypasses the Core.

Note: the 2026-12-17 ledger-writer audit found that `CreditCardFinancingConversionOperation` writes outside the engine intentionally, as a non-financial record. The adapter should route the **command** through the Core without changing that write model.

**Recommendation: Approve** (the owner already directed this on 2026-12-05; this records the command list).

Owner decision: ______

### B10. What must be closed before Personal Debt starts
*Closes D1 Q10.*

**Recommendation:** B1–B9 decided. Section C decided. D5 P0 closed (B6, B7). The Credit Card adapter is in place with a green regression (B9). The D3/D4 code is restored into the working tree, and `dart format`, `flutter analyze` and its tests pass for the first time.

Owner decision: ______

---

## C. Personal Debt (borrowed / lent money) V1 policy

Source: D4 §3 (proposal, not accepted), D5 posting matrix.

### C1. Principal only
No interest or fees in Personal Debt V1.

**Recommendation: Approve.** Loans with interest belong to the Loans module.

Owner decision: ______

### C2. Partial and full settlement; reject overpayment
Each repayment or collection is the amount actually paid now. If the amount is more than the outstanding balance, it is rejected. It is never silently capped and never creates an unapplied credit.

**Recommendation: Approve.**

Owner decision: ______

### C3. Early repayment
With no schedule, there is no "early" repayment. The user may repay at any time.

**Recommendation: Approve** (it follows from C2 and C6).

Owner decision: ______

### C4. Forgiveness
Not covered in any document so far. Forgiveness is common in personal lending.

The recommendation is a separate, explicit financial operation, not a status change and not a manual edit of the outstanding amount:

| Case | Debit | Credit | Effect |
|---|---|---|---|
| Someone forgives what I owe | Liability | Income ("debt forgiven" category) | Net worth goes up |
| I forgive what someone owes me | Expense (category chosen by the user, for example gift or bad debt) | Receivable | Net worth goes down |

Partial forgiveness is allowed. It cannot exceed the outstanding amount, under the same rule as C2.

**Recommendation: Include in V1 as above.**

Owner decision: ______

### C5. One position account per agreement
*Closes D1 Q5, D2 §16.5.*

Each agreement gets its own Liability account (borrowed) or Receivable account (lent). The account is created automatically with the agreement, in the same transaction. The user sees people and agreements, not technical accounts.

**Recommendation: Approve.** A shared account would need a second sub-ledger to tell which payment belongs to which agreement (D5-P1-05).

Owner decision: ______

### C6. Expected repayment date
*Closes D2 §16.6.*

There is no repayment schedule in V1. The recommendation is to allow an **optional single expected date**. It creates a reminder through the Commitments domain only, and that reminder never posts money.

**Recommendation: Approve.**

Owner decision: ______

### C7. Existing "Borrowed Money" accounts from the Hive app
`LiabilityCategory.borrowedMoney` exists in the current app, and Drift accepts the legacy `moneyBorrowed` type. Nothing exists for money lent.

The recommendation is that during migration each existing borrowed-money account becomes one Personal Debt agreement (side `borrowed`). It gets an external-party counterparty taken from the account name and an opening balance equal to the migrated balance.

**Recommendation: Approve. Coordinate with the migration inventory.**

Owner decision: ______

---

## D. Loans and BNPL / Installments

### D1. ADR-053 addendum: interest calculation method
ADR-053 is Accepted with a fixed annual rate and level-payment amortization on the opening principal (reducing balance). `FinancingRateType.fixed` means the rate does not change. It is not a calculation method. There is no flat-rate calculator.

The recommendation is a new contract field, `InterestCalculationMethod { reducingBalance, flat }`:

- `reducingBalance`: the current ADR-053 behaviour, unchanged.
- `flat`: total interest = principal × annual rate × years. Installment = (principal + total interest) ÷ number of installments. Each installment's interest = total interest ÷ number of installments (straight-line). The last installment absorbs rounding.
- Early-settlement amounts for flat loans are **not** calculated by Wafferly in V1. The user enters the bank's settlement figure (ADR-056 boundary).

**Recommendation: Approve as an ADR-053 addendum.** The existing reducing-balance tests must stay unchanged.

Owner decision: ______

### D2. Fee and insurance representation
Bug risk found: `financing_schedule_generator.dart` adds the same `fees` value to **every** installment, so a one-time fee would be repeated in each one (also noted in `WAFFERLY_FULL_AUDIT_2026-11-22.md` §8.1).

The recommendation is that each fee or insurance line on the contract has a timing:

| Timing | Effect |
|---|---|
| `oneTimeUpfront` | One expense at origination, paid from a chosen account. It is not part of any installment. |
| `deductedFromDisbursement` | The bank account receives principal − fee. The posting credits the loan liability by the full principal, debits the bank by the amount actually received, and debits expense by the fee. |
| `perInstallment` | Added to each installment as a fee component. This is the current generator behaviour, now opt-in only. |

The generator only adds `perInstallment` items to installments.

**Recommendation: Approve.** Fix the generator before the loan screen is wired.

Owner decision: ______

### D3. Manual-installment loans are tracked as total only
Already approved in FIN-MVP §2.1 and confirmed by A4. Listed here for completeness.

### D4. Loans and BNPL are separate modules
They share the financing mechanics (contract, schedule, allocation) but stay separate modules with their own adapters, following D1 and D2 §13. BNPL is not merged into Loans just because both have installments.

**Recommendation: Approve.**

Owner decision: ______

---

## E. Temporary Debt

What is already decided:

- ADR-082 (accepted): one system liability account per Book, `system_key = 'temp_debt_account'`. It is created lazily with its first operation.
- `docs/domains/commitments.md` (approved): when a commitment lacks funds, no transaction is created, a reminder is shown, and Temporary Debt is **never created automatically**.

What is open: the origination trigger and the settlement policy (D1 §10, ADR-082). D0 found that `BalancePolicy` offers `Resolution.tempDebt`, but the expense path does not post to the temporary debt liability.

### E1. Trigger
**Recommendation:** Temporary Debt is created only from a **manual expense**, when available funds are insufficient **and** the user explicitly chooses "record as temporary debt" on the insufficient-funds prompt. It is never created from commitments, schedules, SMS, voice or import drafts without that same explicit confirmation.

Owner decision: ______

### E2. Posting
**Recommendation:** The expense is recognized now, in its real category. Debit the expense category and credit the Temporary Debt liability for the uncovered amount. If part of the amount was covered by a real account, that part is posted from that account in the same operation.

Owner decision: ______

### E3. Settlement
**Recommendation:** A dedicated settlement operation moves money from a liquidity account to the Temporary Debt liability (debit liability, credit cash/bank). Partial and full settlement are allowed, and overpayment is rejected, as in C2. While a balance is outstanding, the app shows a reminder. It never auto-settles when income arrives.

Owner decision: ______

### E4. One balance per Book
Because the account is shared (ADR-082), Wafferly tracks one Temporary Debt balance per Book, not one per expense. The list of expenses that created it is a read-only view.

**Recommendation: Approve.**

Owner decision: ______

### E5. Safe to Spend
Open. Should an outstanding Temporary Debt balance be reserved first in Safe to Spend?

**Recommendation:** Yes, treat it like a card amount due this month. The final decision goes with the Safe to Spend cycle definition (still open).

Owner decision: ______

---

## F. Saving Circle (ordering only)

The 2026-12-17 progress register makes Simple Saving Circle a V1 launch blocker, with no shared ledger and no collaboration with the other party. The liability is recognized only when the actual payout is received. Its detailed policy goes in its own document. Here it only affects the build order (section H).

---

## G. Housekeeping found during this review

1. `feature/drift-cutover` still contains the garbled `allocation_record.dart` copies and lacks the real file. Main was fixed in `31712e6`; the branch was not.
2. The D3/D4 code (20 files) exists only in `Wafferly_Debt_Delta_20261205-130525.zip`. All 20 SHA-256 values match `DEBT_SOURCE_SHA256.csv`. A copy is kept in project files at `debt-engine/d3d4-snapshot-20261205/`. The D4 tests have **never been run**. The D3 tests last passed on the November snapshot.
3. The ledger-writer audit (2026-12-17, at `72da3e0`) found no debt flow that bypasses `FinancialOperationEngine`. Clean-up items: `LedgerService` public CRUD has no guard test, `LedgerSandboxService` is unused, there is a `resetDb` dev flag, and `SINGLE_WRITER_AUDIT.md` is out of date.
4. D1 and D2 are still marked as proposals. After this package is decided, update both to reference it, and mark D2-R01…R10 as owner-approved where approved.

---

## H. Build order

| Phase | Content | Gate to leave the phase |
|---|---|---|
| 0 | This package decided. ADR-053 addendum (D1). Fee contract (D2). D1/D2 updated. | Every `Owner decision` line filled |
| 1 | Financial foundation, shared with the Hive→Drift migration: real Drift UnitOfWork, idempotency in the same transaction, Book/Principal provenance, source reference persistence (B5–B7). Migration gates A/B/C. | Injected-failure and concurrency tests on a real SQLite file |
| 2 | Generic Core ingress + Credit Card adapter (B9). Restore D3/D4 into the tree and run their tests. | All existing card tests unchanged and green; no bypass path |
| 3 | Personal Debt (section C) | Borrow/lend/repay/collect/forgive posting matrix tests; overpayment rejected under concurrency |
| 4 | Loans and BNPL as separate modules (section D) | Reducing and flat schedule tests; fee timing tests |
| 5 | Simple Saving Circle (launch blocker) | Its own policy document |
| 6 | Temporary Debt (section E) | Manual-expense trigger plus settlement end-to-end |
