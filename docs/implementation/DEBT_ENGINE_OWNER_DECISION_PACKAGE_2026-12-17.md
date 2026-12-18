# Wafferly — Debt Engine Owner Decision Package

**Date:** 2026-12-17
**Status:** OWNER-APPROVED (revision 2, 2026-12-17). C1–C4 were approved directly. All other items were approved on the agreed Claude + ChatGPT recommendation, as revised. B5 approves only the logical contract; the physical schema stays with the Phase 3 schema gate. Section I gaps must still be closed before implementation. This package does not itself change any ADR status; the ADR-053 addendum and FIN-MVP amendment are separate changes.
**Revision 2 (2026-12-17):** ChatGPT technical review incorporated. The advisor accepted all six of its objections (B5, C7, D1, D2, E1, E5), and the recommendations below are revised. Section I lists the extra gaps the review found. The owner approved C1–C4.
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
| FIN-MVP | `FINANCING_MVP_SCOPE_V1_4-APPROVED.md` (current; supersedes V1.3, owner-approved 2026-11-18) | ChatGPT library; V1.3 in project files |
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

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### B2. Operations shared by all products in V1
*Closes D1 Q2. Source: D2 §5, D2-R06.*

The shared items are the command context (Book, Principal, idempotency, source), the recognize payable/receivable requests, the repay/collect settlement requests, and common cross-field validation. Everything else is delegated to the product adapter: interest, fees, schedules, allocation, statements and lifecycle states.

**Recommendation: Approve.**

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### B3. Counterparty identity
*Closes D1 Q3, D2 §16.3. Source: D2-R05, D3 `debt_counterparty_ref.dart`.*

The options are (a) Financial Member only, or (b) Financial Member **or** an external party owned by the product module. An external party has a stable id and a display-name snapshot.

**Recommendation: (b).** Most personal debts are with people who are not members of the Book (friends, relatives, a shop). Linking an external party to a member later must be an explicit relation, never an id swap. This is already implemented in D3.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### B4. No universal lifecycle enum
*Closes D1 Q6. Source: D2 §11.1, D2-R08.*

Each product keeps its own state machine. Card statements, financing contracts and personal agreements do not share one state enum. Settled or open status for Personal Debt is derived from the ledger balance, not stored.

**Recommendation: Approve.**

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### B5. Durable source reference (`DebtSourceRef`) serialization
*Closes D1 Q7, D2 §16.2 and §16.9. Source: D2-R §5.*

Every posted debt event must point back to its product record (`moduleCode`, `sourceId`, optional `sourceVersion`).

| Option | Description |
|---|---|
| (a) Structured columns | `source_module_code` (FK to a module catalog), `source_id` and `source_version` on the transaction provenance. The existing `origin_reference` stays for legacy and non-debt use. |
| (b) Versioned string | Encode the reference into `origin_reference`, for example `v1:personal_debt:<id>`. |

**Recommendation (revised):** Approve only the **logical** typed contract `DebtSourceRef(moduleCode, sourceId, optional sourceVersion)`. An untyped string is not allowed. The **physical** storage is deferred to the governed Phase 3 schema decision. A module-code catalog FK alone does not prove that `sourceId` exists in the product table, because the reference is polymorphic. That decision must also define canonical serialization and versioning, same-Book validation, correction traceability and fingerprint compatibility before production writes. Options (a) and (b) above, or a dedicated source-link table, stay as candidates for that schema gate.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### B6. Book and Principal Initiator on every financial operation
*Closes D2 §16.7. Source: D5-P0-03, D5-P0-04, ADR-083.*

Add `bookId` and `initiatedByPrincipalId` to the execution context and to the persisted transaction record. They are required for new debt operations. There is no fallback to the Book Owner. `actorMemberId` stays separate.

**Recommendation: Approve.** This is a D5 P0 blocker and belongs to the shared financial foundation (migration thread).

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### B7. Atomic product mutations, idempotency receipt and settlement re-check
*Closes D2 §16.8. Source: D5-P0-01, D5-P0-02, D5-P1-06, D5 §§11–12.*

One SQLite transaction (the real Drift UnitOfWork) must contain all of the following:

- the product-owned mutation, for example creating a personal debt agreement;
- Transaction, Journal and Ledger entries;
- the idempotency lookup, conflict check and success receipt;
- the re-check of the outstanding amount for a settlement, so overpayment is impossible under concurrent writes.

**Recommendation: Approve.** No production debt write is enabled before this is proven with injected-failure tests on a real SQLite file.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### B8. Corrections and reversals
*Closes D1 Q8. Source: D2 §11.3, D5 posting matrix §3 rule 10.*

Corrections follow the existing append-only correction/invalidation model and never hard-delete. Agreement metadata is immutable. A change creates a new version or a correction event. Status is re-derived from the ledger. Product-specific effects, such as whether a financing schedule is regenerated after a correction, are defined in each product module.

**Recommendation: Approve the principle.** Product rules follow in each module's own document.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### B9. Credit Card adapter: mandatory routing
*Closes D1 Q9. Source: D1 §8, D2 §5.6, correction pack 2026-12-05.*

All debt-affecting card commands go through `GenericDebtCommandService` and then `CreditCardDebtAdapter`, which calls the existing card operations. Typed card commands for V1 are: charge, payment, refund, correction/invalidation, and financing conversion.

Gate: all existing card tests pass unchanged, and there is no direct UI or service path that bypasses the Core.

Note: the 2026-12-17 ledger-writer audit found that `CreditCardFinancingConversionOperation` writes outside the engine intentionally, as a non-financial record. The adapter should route the **command** through the Core without changing that write model.

**Recommendation: Approve** (the owner already directed this on 2026-12-05; this records the command list).

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### B10. What must be closed before Personal Debt starts
*Closes D1 Q10.*

**Recommendation:** B1–B9 decided. Section C decided. D5 P0 closed (B6, B7). The Credit Card adapter is in place with a green regression (B9). The D3/D4 code is restored into the working tree, and `dart format`, `flutter analyze` and its tests pass for the first time.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

---

## C. Personal Debt (borrowed / lent money) V1 policy

Source: D4 §3 (proposal, not accepted), D5 posting matrix.

### C1. Principal only
No interest or fees in Personal Debt V1.

**Recommendation: Approve.** Loans with interest belong to the Loans module.

Owner decision: **Approved** (Hossam, 2026-12-17)

### C2. Partial and full settlement; reject overpayment
Each repayment or collection is the amount actually paid now. If the amount is more than the outstanding balance, it is rejected. It is never silently capped and never creates an unapplied credit.

**Recommendation: Approve.**

Owner decision: **Approved** (Hossam, 2026-12-17)

### C3. Early repayment
With no schedule, there is no "early" repayment. The user may repay at any time.

**Recommendation: Approve** (it follows from C2 and C6).

Owner decision: **Approved** (Hossam, 2026-12-17)

### C4. Forgiveness
Not covered in any document so far. Forgiveness is common in personal lending.

The recommendation is a separate, explicit financial operation, not a status change and not a manual edit of the outstanding amount:

| Case | Debit | Credit | Effect |
|---|---|---|---|
| Someone forgives what I owe | Liability | Income ("debt forgiven" category) | Net worth goes up |
| I forgive what someone owes me | Expense (category chosen by the user, for example gift or bad debt) | Receivable | Net worth goes down |

Partial forgiveness is allowed. It cannot exceed the outstanding amount, under the same rule as C2.

Required tests: full and partial forgiveness in both directions, category treatment, rejection of over-forgiveness, idempotency, and correction/reversal. Forgiveness changes the position only through a FinancialOperation, never by editing the agreement.

**Recommendation: Include in V1 as above.**

Owner decision: **Approved** (Hossam, 2026-12-17)

### C5. One position account per agreement
*Closes D1 Q5, D2 §16.5.*

Each agreement gets its own Liability account (borrowed) or Receivable account (lent). The account is created automatically with the agreement, in the same transaction. The user sees people and agreements, not technical accounts.

**Recommendation: Approve.** A shared account would need a second sub-ledger to tell which payment belongs to which agreement (D5-P1-05). Still to define: account lifecycle, visibility, naming, archive behaviour and atomic provisioning. The account must never become an independently writable balance.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### C6. Expected repayment date
*Closes D2 §16.6.*

There is no repayment schedule in V1. The recommendation is to allow an **optional single expected date**. It creates a reminder through the Commitments domain only, and that reminder never posts money.

**Recommendation: Approve.** Still to define: the date becomes a one-off Commitment occurrence, what reminder it produces, and how a change of date or a missed date is shown. It never posts money and never creates an "overdue" balance.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### C7. Existing "Borrowed Money" accounts from the Hive app
`LiabilityCategory.borrowedMoney` exists in the current app, and Drift accepts the legacy `moneyBorrowed` type. Nothing exists for money lent.

**Recommendation (revised):** Do **not** convert automatically. Classify each legacy account first:

| Case | Action |
|---|---|
| Clearly one agreement with one person | Create the Personal Debt agreement and link or migrate its position exactly once |
| Mixes several debts or people, or ownership is unclear | Keep the legacy position as is and send it to migration review. Do not invent a counterparty and do not split the balance |

The migration inventory records the old account id, Book, currency, nature, balance, counterparty evidence, and the target agreement and account. A reconciliation test must prove that no liability is lost or posted twice. ADR-083 forbids inferring ownership from legacy fields.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

---

## D. Loans and BNPL / Installments

### D1. ADR-053 addendum: interest calculation method
ADR-053 is Accepted with a fixed annual rate and level-payment amortization on the opening principal (reducing balance). `FinancingRateType.fixed` means the rate does not change. It is not a calculation method. There is no flat-rate calculator.

The recommendation is a new contract field, `InterestCalculationMethod { reducingBalance, flat }`:

- `reducingBalance`: the current ADR-053 behaviour, unchanged.
- `flat`: total interest = principal × annual rate × years. Installment = (principal + total interest) ÷ number of installments. Each installment's interest = total interest ÷ number of installments (straight-line). The last installment absorbs rounding.
- The addendum must define exactly how "years" comes from the term and payment frequency (`periodsPerYear`), the rounding rule, final-installment reconciliation, zero rate, and a short or irregular first period. The UI must not infer periodicity.
- **Early settlement stays out of V1** for all loans (FIN-MVP §3; ADR-056 is not Accepted). There is no "enter the bank's figure" shortcut.
- When the user confirms that the calculated installment matches the bank's, that confirms the **total** only. The principal/interest split is labelled "calculated by Wafferly", never "provided by the bank".

**Recommendation (revised): Approve as an ADR-053 addendum plus an explicit amendment to FIN-MVP §2.1**, which today allows only the reducing-balance method. The existing reducing-balance tests must stay unchanged.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### D2. Fee and insurance representation
Bug risk found: `financing_schedule_generator.dart` adds the same `fees` value to **every** installment, so a one-time fee would be repeated in each one (also noted in `WAFFERLY_FULL_AUDIT_2026-11-22.md` §8.1).

**Revised recommendation:** two separate dimensions, limited to the owner's A5 choices.

| Charge type | Allowed timings |
|---|---|
| `issuanceFee` | `oneTimeUpfront` (default), `deductedFromDisbursement` |
| `insurancePremium` | `oneTimeUpfront` (default), `perInstallment` |
| `otherContractualFee` | Only with an explicit contractual basis (FIN-MVP §2.4); timing defined when needed |

Effects:
- `oneTimeUpfront`: one expense at origination from a chosen account. It is never part of an installment.
- `deductedFromDisbursement`: the bank receives principal − fee. Credit the loan liability by the full principal, debit the bank by the amount received, debit expense by the fee.
- `perInstallment` insurance: it stays identifiable as insurance inside the installment and is not merged into a generic fee.

The generator only adds `perInstallment` items to installments. No charge is recognized twice (once as a schedule component and again as a separately captured expense).

**Recommendation: Approve.** Fix the generator before the loan screen is wired.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### D3. Manual-installment loans are tracked as total only
Already approved in FIN-MVP §2.1 and confirmed by A4. Listed here for completeness.

### D4. Loans and BNPL are separate modules
They share the financing mechanics (contract, schedule, allocation) but stay separate modules with their own adapters, following D1 and D2 §13. BNPL is not merged into Loans just because both have installments.

**Recommendation: Approve.**

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

---

## E. Temporary Debt

What is already decided:

- ADR-082 (accepted): one system liability account per Book, `system_key = 'temp_debt_account'`. It is created lazily with its first operation.
- `docs/domains/commitments.md` (approved): when a commitment lacks funds, no transaction is created, a reminder is shown, and Temporary Debt is **never created automatically**.

What is open: the origination trigger and the settlement policy (D1 §10, ADR-082). D0 found that `BalancePolicy` offers `Resolution.tempDebt`, but the expense path does not post to the temporary debt liability.

### E1. Trigger
**Recommendation (revised):** Temporary Debt can be created from **any user-confirmed expense**, whatever channel the draft came from (manual, voice, SMS, import), only when all of these hold:
1. The user reviewed and confirmed the draft.
2. Available liquidity **after active reservations** (ADR-082) is insufficient.
3. The user separately chooses "record as temporary debt".
4. That choice is recorded in the operation's intent and provenance.

It is never an automatic result of a Commitment, schedule occurrence, recurring execution or background process (commitments.md).

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### E2. Posting
**Recommendation:** The expense is recognized now, in its real category. Debit the expense category and credit the Temporary Debt liability for the uncovered amount. If part of the amount was covered by a real account, that part is posted from that account in the same operation. Each originating expense and each settlement keeps a durable source link, so that E4's read-only list can be built.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### E3. Settlement
**Recommendation:** A dedicated settlement operation moves money from a liquidity account to the Temporary Debt liability (debit liability, credit cash/bank). Partial and full settlement are allowed, and overpayment is rejected, as in C2. While a balance is outstanding, the app shows a reminder. It never auto-settles when income arrives.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### E4. One balance per Book
Because the account is shared (ADR-082), Wafferly tracks one Temporary Debt balance per Book, not one per expense. The list of expenses that created it is a read-only view.

**Recommendation: Approve.**

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

### E5. Safe to Spend
Open. Should an outstanding Temporary Debt balance be reserved first in Safe to Spend?

**Recommendation (revised):** Temporary Debt always counts as a liability in net worth. Safe to Spend does **not** automatically reserve the whole balance, because it has no statement or monthly due amount like a card. It reserves an amount only when a planned repayment exists or the user sets an amount for the cycle. Any further rule is decided with the Safe to Spend cycle policy.

Owner decision: **Approved as revised** (Hossam, 2026-12-17, on Claude + ChatGPT consensus)

---

## F. Saving Circle (ordering only)

The 2026-12-17 progress register makes Simple Saving Circle a V1 launch blocker, with no shared ledger and no collaboration with the other party. The liability is recognized only when the actual payout is received. Its detailed policy goes in its own document, with approved scenarios and tests: contribution, payout confirmation, liability only after actual payout, missed contribution, cancellation and correction. Here it only affects the build order (section H).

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
| 5 | Simple Saving Circle (launch blocker) | Approved policy, scenarios and passing tests |
| 6 | Temporary Debt (section E) | Manual-expense trigger plus settlement end-to-end |

---

## I. Additional gaps from the ChatGPT review (to close before implementation)

1. **B6 provenance detail:** where Book and Principal are stored for transactions, corrections, invalidations and idempotency receipts, and whether Principal enters the fingerprint without changing replay semantics. ADR-083 is Accepted only for its human-authorized-origin policy; the rest is still Proposed.
2. **B7 atomicity matrix:** injected failure after each participant, retry/replay, idempotency conflict, concurrent settlement, on a real SQLite file.
3. **Settlement read consistency:** the outstanding amount is re-read inside the same transaction that checks overpayment and posts. A UI preview is not enough.
4. **B9 card command inventory:** a complete list of existing debt-affecting card entry points, before routing.
5. **BNPL acceptance cases:** the owner confirmed on 2026-12-18 that BNPL cases were already settled with ChatGPT. They are covered by the Financing MVP scope (V1.4), the existing-financing onboarding in `MIGRATION_GATE_STATUS(6)_existing_debt_onboarding.md`, and ADR-086 (paying BNPL with a credit card creates a separate card liability; the purchase expense is not recorded again). No new work is needed here beyond mapping these to the BNPL adapter.
6. **Loan schedule inputs:** explicit frequency, number of installments, first due date and how the term maps to `periodsPerYear`.
7. **Ledger-writer guards:** assign owners for the `LedgerService` guard test, unused `LedgerSandboxService`, the `resetDb` flag and the stale `SINGLE_WRITER_AUDIT.md`, before production financial writes.
8. **Branch reconciliation:** fix `allocation_record.dart` on `feature/drift-cutover` in a controlled change before restoring D3/D4 there.
9. **D3/D4 evidence:** the hash manifest proves the archive's identity only. The gate is green only after the restored code passes analyze and tests in the current tree.

---

## J. Status mapping for D1 and D2 (apply when the docs branches are reconciled)

D1 and D2 live on `feature/drift-cutover`, not on `main`. When that branch is reconciled (see G1), add this note to the top of each file: "Open questions decided by `DEBT_ENGINE_OWNER_DECISION_PACKAGE_2026-12-17.md` (owner-approved rev 2)". Keep the documents' own text unchanged.

| D1 §14.2 | Decided by | D2 §16 | Decided by |
|---|---|---|---|
| Q1 universal aggregate | B1 | 1 no universal aggregate | B1 |
| Q2 generic operations | B2 | 2 source ref serialization | B5 (logical only; physical at schema gate) |
| Q3 counterparty | B3 | 3 counterparty in V1 | B3 |
| Q4 personal debt policies | C1–C4 | 4 personal debt interest/fees/early/overpay | C1–C3 |
| Q5 account per agreement | C5 | 5 account granularity | C5 |
| Q6 lifecycle vocabulary | B4 | 6 personal debt schedules | C6 |
| Q7 source identity | B5 | 7 Book/Principal provenance | B6 (+ section I.1) |
| Q8 corrections | B8 | 8 atomic domain mutations | B7 (+ section I.2) |
| Q9 card adapter | B9 | 9 origin_reference vs typed ref | B5 |
| Q10 Personal Debt prerequisites | B10 | | |

The D2-R01…R10 working decisions in `GENERIC_DEBT_D2_RESOLUTIONS_AND_D3_SCOPE.md` are now owner-approved where the matching item above was approved.

## K. Phase 0 follow-up documents (2026-12-17)

- `docs/02-ADR/ADR-053-ADDENDUM-01-FLAT-RATE-CALCULATION-METHOD-2026-12-17.md`, which closes the D1 drafting work.
- `docs/implementation/FINANCING_MVP_SCOPE_AMENDMENT_01_FLAT_RATE_2026-12-17.md`, which closes the FIN-MVP §2.1 amendment.
- `docs/implementation/FINANCING_FEE_AND_INSURANCE_CONTRACT_2026-12-17.md`, which closes the D2 drafting work and A6.
- `docs/02-ADR/ADR-054-ADDENDUM-01-INSURANCE-IN-FIRST-ALLOCATION-TIER-2026-12-17.md`, the insurance allocation mapping (from the ChatGPT review).

---

## L. Itemized financed purchases (BNPL / credit card), added 2026-12-18 — OWNER-APPROVED

**Owner requirement (2026-12-18):** one order (for example Amazon) with several products, paid through BNPL (for example valU) or a credit card, must record **each product as its own line** with its own category, for analytics.

**Already approved:** `P0-11A_D1_PURCHASE_BUNDLE_OWNER_APPROVED_AMENDMENT_2026-11-23.md` (owner-approved 2026-11-23). One `expense` Operation may create N Expense Transactions, one per product line, each with exactly one category. This uses D-2's one-operation → many-transactions cardinality. Reporting derives from posted ledger entries joined to each Transaction's category.

**Gap:** `P0-12_PURCHASE_BUNDLE_FINAL_IMPLEMENTATION_PLAN_2026-11-23.md` §2 explicitly excludes financing/BNPL. ADR-080 `PurchaseGroup` covers a single financed purchase (down payment + one financed charge) and allows only one active component per role. The current Phase 3 baseline (22 tables) has no BNPL/installment or bundle tables yet.

**Recommendation L1 — mapping:** use **N transactions under one operation**, not one transaction with item lines:

- Each product line is one Transaction with its own category: an expense funded by the card or BNPL liability, at the item's final price.
- A `PurchaseGroup` (ADR-080) is the header: merchant, external order ref, purchase total, date. Every line links to it with its ordinal.
- The financing contract (BNPL plan or card installment conversion) is **one per group**. Its principal is the financed total, linked to the group, not one contract per item.
- Reason: category analytics then come from the ledger like every other expense (P0-11A). Item lines kept only as metadata would break that rule.

**Recommendation L2 — down payment:** record it as an immediate partial repayment of the new liability (debit liability, credit cash/bank), **not** as a separate expense. Every item then keeps its full price in its own category, and no down payment has to be split across items. This changes ADR-080's down-payment representation for itemized groups only, so it needs an ADR-080 addendum.

**Recommendation L3 — ADR-080 addendum:** for itemized groups, allow many `item_charge` components per group. The invariant becomes: purchase total = sum(item lines). Financed principal = total − down payment.

**Schema impact (migration thread, approved baseline change only):** a `PurchaseGroup` header plus a line link (group id, ordinal, transaction id), keyed with the operation identity per P0-12's `expense_operation_metadata` proposal.

Owner decision: **Approved L1–L3** (Hossam, 2026-12-18). The ADR-080 addendum and schema change still need their own drafting and approval.

**2026-12-18 follow-up:** L2 is correct for BNPL but does not fit credit cards: the bank charges only the financed part, while L2 would show the full price as card charges followed by a payment. L2 is reopened for credit cards. The options and the recommendation (a purchase-clearing account) are in `DEBT_ENGINE_SCHEMA_REQUIREMENTS_FOR_PHASE3_2026-12-18.md` §3. That decision and the ADR-080 addendum are deferred until the Phase 3 transaction-type catalog is set, at the owner's instruction not to create migration rework.

**2026-12-18 update:** The migration thread confirmed that enum policy Option C (owner decision 2026-12-17) already settles the catalog question, and that a purchase-clearing ledger account per Book/currency is acceptable. The deferral above is lifted. `docs/02-ADR/ADR-080-ADDENDUM-01-ITEMIZED-FINANCED-PURCHASE-2026-12-18.md` (Proposed) replaces L2 with a purchase-clearing posting for both credit cards and BNPL. `docs/implementation/CREDIT_CARD_REFUND_POLICY_2026-12-18.md` (Proposed) covers card refunds. Both await owner approval.

**2026-12-18 rev 2 of both documents:** ChatGPT reviewed b467bf6 ("accept with changes"); all required changes were applied. Itemized financed purchases (section L as refined by ADR-080 Addendum 01) are a **separately approved financed-purchase extension**. They are not part of the P0-12 Expense First Slice approval, which excludes financing, BNPL, returns and refunds; P0-12's traceability record (kept outside this repo, copy in project files `debt-engine/purchase-bundle-refs/`) should note this when next revised. V1 scope after rev 2: partial item refunds of card-converted purchases are supported when the bank leaves the plan unchanged; bank plan changes (ADR-058) and BNPL merchant refunds are out of V1.

**2026-12-18 owner decision (rev 3 of both documents):** Hossam rejected excluding plan changes after a refund because it would block the user. When a bank or BNPL provider changes the installments because of a refund, the refund is posted normally and the user enters the new installments manually (ADR-058 schedule revision, provider-entered, no recalculation and no invented split). BNPL merchant refunds are in V1 with the same mechanism.

**2026-12-18 rev 4:** ChatGPT reviewed rev 3 ("accept with changes"). Applied: new `ADR-058-ADDENDUM-01-REFUND-CAUSED-PROVIDER-ENTERED-REVISION-2026-12-18.md` and `FINANCING_MVP_SCOPE_AMENDMENT_02_REFUND_CAUSED_REVISION_2026-12-18.md` (narrow V1 exception: refund-caused, provider-entered revisions only; general rescheduling/restructuring stay deferred); refund policy rev 4 (card + BNPL split posting, ADR-061 transition only when the obligation is extinguished, ADR-063 payment refunds separate); ADR-080 Addendum 01 rev 4; schema requirements rev 3. All Proposed, awaiting owner acceptance.

**2026-12-18 12:27 Cairo, owner decision:** Wafferly's policy is financial truth: the ledger must always match reality, so an option that leaves a real money movement unrecordable is not acceptable. Refund-caused ADR-063 payment refunds and ADR-061 closure are in V1 (FIN-MVP Amendment 03). The documents stay Proposed until the owner formally accepts them.

**2026-12-18 12:35 Cairo:** Hossam said "موافق". Marked **Accepted**: ADR-080 Addendum 01, Financed Purchase Refund Policy, ADR-058 Addendum 01, FIN-MVP Amendments 02 and 03. L2 is formally replaced by purchase clearing.


**2026-12-18 14:38 Cairo:** Gap **I.6 closed**. Hossam accepted `LOAN_SCHEDULE_INPUT_CONTRACT_2026-12-18.md` (rev 4) including all nine [New] rules in its §13.
