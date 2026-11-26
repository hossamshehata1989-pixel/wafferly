# ADR-052 — Installment / Financing Contract Model

**Status:** Accepted — Domain Model Boundary; implementation deferred
**Decision date:** 2026-11-18
**Consolidates:** `ADR-052-INSTALLMENT-FINANCING-CONTRACT-MODEL-REVISED.md` as the canonical design base
**Related:** ADR-032, ADR-035, ADR-046, ADR-047, ADR-050, ADR-051, ADR-053, ADR-054, ADR-055, ADR-069, ADR-070, ADR-079, ADR-084, ADR-075, ADR-081, ADR-082

## 1. Context

An installment plan describes how an obligation is expected to be repaid over time. It must remain distinct from the liability and actual money movements.

The existing architecture establishes:

```text
Account
    = current financial position / balance authority

Transaction + effective financial records
    = actual financial effects

Financing Contract
    = financing agreement terms and traceability

Schedule / Installment
    = expected obligations and due dates

Financial Operation Engine
    = sole owner of actual financial mutations
```

The financing model must not introduce a second balance system or a parallel financial writer.

## 2. Decision

Wafferly uses an explicit `InstallmentFinancingContract` to represent one concrete financing agreement that has an installment schedule.

The contract is domain/planning metadata, not a financial balance.

Conceptually:

```text
InstallmentFinancingContract
    ├── contractId
    ├── liabilityAccountId
    ├── originReference
    ├── currencyCode
    ├── principal
    ├── installmentCount
    ├── paymentFrequency / recurrenceRule
    ├── firstDueDate
    ├── interestPolicy reference (when applicable)
    ├── contract lifecycle metadata
    └── traceability metadata
```

### 2.1 Canonical contract fields and monetary semantics

- `contractId` is the stable identity of one financing agreement.
- `liabilityAccountId` identifies the Account whose current liability remains authoritative.
- `originReference` identifies the originating financial event or external financing agreement when one exists. It is traceability/linkage, not a replacement for a Transaction or Financial Operation.
- `currencyCode` identifies the plan currency explicitly. The first MVP does not support FX conversion. Installment-level records must retain an unambiguous currency context consistent with the contract; the schema review must decide whether the currency is stored on each installment as a snapshot as well as on the contract.
- `principal` is the canonical amortizing contractual principal for a componentized amortizing plan. The sum of scheduled principal components must reconcile to it.
- `financedAmount` is not a second authoritative monetary field in the MVP. A future distinction between amount disbursed/funded and contractual principal requires a separate explicit domain decision.
- `installmentCount`, `paymentFrequency` / recurrence, and `firstDueDate` are structured repayment terms.
- `installmentAmount` is not an authoritative contract-level amount or balance. It belongs to each concrete scheduled installment.
- `repaymentTerms` is a conceptual grouping, not an opaque serialized field. Required terms remain individually represented and validated.
- Interest rate, method, periodicity, precision, and rounding are owned by ADR-053.
- Fees are included only as explicit applicable scheduled components or separately assessed obligations. An unverified mention is not a contractual fee.

The contract stores inputs needed to identify and reproduce the agreement. The schedule stores the resulting expected installment obligations. Do not persist duplicate values merely because they can be derived.

### 2.2 Componentized and total-only schedules

The model must distinguish two supported schedule representations:

1. **Componentized:** the lender/provider supplied a confirmed Principal / Interest / applicable Fee breakdown, or the plan qualifies for the exact accepted ADR-053 calculation method. Each installment preserves its component amounts and total.
2. **Total-only:** the lender/provider supplied a confirmed installment total but no reliable component breakdown. Preserve the confirmed total without inventing Principal, Interest, or Fee values. The UI must state that component breakdown is unavailable.

For total-only schedules, payment progress may be tracked against the installment total as an aggregate amount. ADR-054's Fees → Interest → Principal component order applies only when component amounts are known. Total-only allocation must not fabricate a component attribution. The financing schema must distinguish these modes explicitly.

### 2.3 Reusable facility vs one financing plan

A reusable financing facility is conceptually distinct from a single financing plan. A facility may support multiple plans over time, while each plan has its own stable identity.

This distinction is retained as a domain concept only. The MVP does not create a separate reusable-facility persistence model, account-level facility management workflow, or facility balance.

## 3. Financial source-of-truth boundary

The contract must not own an independent:

```text
balance
outstandingBalance
availableCredit
paidAmount
```

as a competing source of financial truth.

The authoritative current liability remains the linked Account and its effective financial records. Contract and schedule projections may expose read-model values such as remaining scheduled obligation or installment progress, but those values must be derived from authoritative financial/allocation history and must not become a shadow ledger.

```text
Financing Contract
        ↓
Expected Schedule / Installments
        ↓
Payment Allocation references
        ↓
Financial Operation Engine
        ↓
Account + effective financial records
```

## 4. Origin and duplicate prevention

A financing plan must preserve enough source identity to prevent the same originating charge or financing instruction from creating duplicate plans.

For an already-posted Credit Card charge, ADR-070 governs conversion:

- the originating posted charge remains the principal financial source;
- conversion creates the contract/schedule relationship, not a second principal liability;
- the original Transaction and closed statements are not rewritten;
- conversion identity and recovery must be stable and idempotent.

For an externally existing financing plan registered through ADR-084 onboarding, the origin reference identifies the external agreement/onboarding source where available. Do not fabricate a financial Transaction to make an origin link appear complete.

## 5. Schedule and due-date semantics

Each installment has a stable identity, sequence, original contractual due date, currency context, and either componentized amounts or a total-only obligation amount.

The existing Commitment / ScheduleRule / ScheduleOccurrence infrastructure should be reused where it fits. Do not create a parallel scheduling engine solely for financing.

Monthly recurrence follows ADR-046:

- preserve the original day-of-month anchor;
- preserve end-of-month anchors as end-of-month;
- clamp only when the target month cannot contain the anchor day;
- never rely on implicit `DateTime` overflow behavior.

Due/overdue presentation is derived from the original due date, remaining obligation, and an explicit evaluation date. The machine clock must not be read implicitly for domain decisions.

## 6. Contract, installment, and payment state boundaries

Keep these dimensions separate:

- **Contract lifecycle:** the state of the financing agreement.
- **Installment settlement progress:** OPEN / PARTIALLY_SETTLED / SETTLED, derived consistently from effective allocations and applicable historical settlement records.
- **Installment schedule eligibility/lifecycle:** whether an installment remains payable or has been cancelled/superseded under an explicitly supported contract event.
- **Due presentation:** DUE / OVERDUE, derived from due date, remaining obligation, and explicit `asOfDate`.

For the MVP, contract creation/activation is supported by the current financing conversion boundary. Full settlement/closure, cancellation/termination, replacement, delinquency, and default transitions remain governed by their separate ADRs and are not activated merely by this ADR. Until those policies are formally accepted and implemented, do not invent terminal lifecycle behavior. A fully paid read-model may show completion without mutating the contract lifecycle.

## 7. Payment relationship

An installment becoming due is not a payment. An expected installment is not a Transaction.

```text
Expected Installment
        ≠
Actual Payment
```

Actual payment must pass through the Financial Operation Engine. Financing allocation records reference the originating Financial Operation / Transaction; they do not create a duplicate `Payment` financial entity or duplicate transaction.

Partial payment changes effective settlement progress only. It does not rewrite the original schedule, due date, contractual interest calculation, or principal terms. Early principal prepayment and early-settlement economics remain outside the MVP under ADR-056.

Payment allocation is governed by ADR-054 and the owner-approved ADR-055 design. Historical onboarding settlements are governed by ADR-084 and remain distinguishable from in-app allocations.

## 8. Fees and interest

A scheduled fee component must be supported by the financing agreement/provider schedule or an explicit applicable assessment. A fee mention from manual entry or SMS alone is not proof of an obligation.

A fee already represented in a scheduled installment must not be counted again as a separate FeeRecord for the same charge. Overdue status alone does not assess a late fee; ADR-057 remains separate and deferred.

Interest calculation is governed by ADR-053. Calculated future interest is expected schedule state, not automatically paid interest or an immediate posting of the full future interest amount.

## 9. Money and currency

All domain/planning monetary values use `Money` semantics and exact decimal persistence. Do not convert monetary values to binary floating point for domain arithmetic.

Currency is explicit and invariant across each allocation and its target installment. The MVP does not perform implicit FX conversion. Reconciliation compares only same-currency, same-date, comparable liability scope and component recognition, following ADR-084.

## 10. Idempotency, immutability, and traceability

Creating or activating a contract/schedule must be retry-safe. Repeating the same logical financing instruction must not create a duplicate contract, schedule, installment set, conversion, or financial effect.

Historical financial transactions, closed statements, and settled allocation records are not edited or deleted to make current state appear convenient. Corrections and reversals use the supported Financial Operation Engine correction architecture.

Traceability should link, where applicable:

```text
Contract
  → origin reference
  → schedule
  → installment
  → allocation / historical settlement
  → Financial Operation
  → Transaction / effective financial record
```

Audit/traceability data is explanatory history, not financial truth.

## 11. Explicit non-goals

This ADR does not define or authorize:

- a universal debt or credit-risk engine;
- revolving credit-card balances without a contractual installment schedule;
- FX conversion;
- variable/market-linked interest or APR disclosure;
- late-fee/grace-period automation;
- early-settlement/prepayment economics;
- rescheduling, restructuring, or contract replacement;
- financing-payment refunds/reversals;
- waiver/forgiveness;
- collections or default management;
- direct financial writes outside the Financial Operation Engine.

These require separate approved policies and implementation gates.

## 12. Implementation boundary and preconditions

This ADR accepts the domain model boundary only. It does not authorize immediate schema/code implementation.

Financing onboarding, payment allocation persistence, and Financial Operation integration remain blocked until:

1. Migration Gate C is formally accepted on the pinned target dependency graph.
2. Gate A — Drift Atomicity — is formally CLOSED with reproducible target-runtime evidence.
3. Gate B — Durable Idempotency — is formally CLOSED with restart/replay/conflict/rollback/concurrency evidence.
4. The financing schema/application review covers currency, componentized vs total-only schedules, historical settlements, allocations, effective operation linkage, derived progress, and atomic payment/allocation/receipt persistence.
5. D5 Financial Operations integration is explicitly resumed under the approved sequencing decision.

Hive remains the current application source of truth until a separately authorized Drift cutover. No Hive model/adapter/type ID change, Drift DDL, generated code, repository, service, controller, or financial-operation integration is authorized by this ADR alone.

## 13. Required verification

- stable contract identity and duplicate-origin rejection;
- principal/component reconciliation for componentized amortization;
- total-only schedule preservation without invented components;
- currency consistency and no implicit FX;
- ADR-046 monthly anchor/EOM/leap-year behavior;
- deterministic schedule identity and generation;
- contract/schedule state does not become a second liability balance;
- payment/allocation identity references existing Financial Operation / Transaction;
- partial payment does not rewrite schedule terms or due dates;
- no direct Account / Transaction / Ledger / Balance mutation by financing calculators;
- historical and closed-statement immutability;
- restart-safe idempotency and atomicity after migration gates close.

**Verification status:** This ADR records design requirements. It does not claim that these tests were run in this review.
