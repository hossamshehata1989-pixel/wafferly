# GOLD-DRAFT-09 — Custody & Reconciliation Invariants

**Status:** Proposed — revised candidate after owner-approved Review 04 direction  
**Date:** 2026-11-28  
**Official ADR number:** TBD  
**Implementation status:** Not authorized

## 1. Context

Physical Gold has a custody location distinct from its financial Account. A home safe, bank safe deposit box, jeweller, or another custodian is not automatically a financial account. The Position Register preserves where physical quantities are believed to be held without creating a second balance system.

## 2. Custody decision

- `CustodyLocation` is descriptive reference data: home safe, bank safe, jeweller/custodian, or other location.
- `CustodyAssignment` records which Lot or quantity is assigned to a location over an effective period.
- Assignment history is append-only; moving physical Gold creates a new assignment/event rather than rewriting prior custody history.
- A third-party custodian is a location/custody relationship only unless a separately modeled counterparty claim, deposit receipt, or custody liability is established. Do not create a financial Account merely because a location is a bank or shop.
- At any effective point, custody assignments should reconcile to remaining physical quantity. Unknown/unrecorded location must be explicit, not silently omitted.

## 3. Reconciliation invariants

### R1 — Gold Control / Position Register Book Basis

For each supported Book/currency scope:

```text
Gold Control Book Basis Balance
    = Sum(Remaining Book Basis across Gold Lots)
```

This relationship is checked after every successful Genesis-with-lots, Investment Position Recognition, Purchase, Disposal, and correction operation that is supported by the approved shared correction boundary.

### R2 — Lot non-negativity

For every Lot:
- Remaining quantity ≥ 0.
- Every remaining Book Basis component ≥ 0.
- Remaining quantity = 0 implies remaining Book Basis = 0.

### R3 — Genesis Opening Balance reconciliation

For each Opening/Genesis Operation individually, the Gold Control posting must equal the total Book Basis of the Lots created by that same Genesis Operation, with the corresponding Opening Equity Ledger entry.

Do not reconcile the aggregate Opening Equity account to all Gold Lots because Opening Equity may include unrelated assets and corrections. This invariant applies only to the one Genesis Opening Balance event for the Gold Investment User Account; it is not the posting rule for later Recognition.

### R4 — Investment Position Recognition reconciliation

For each later Investment Position Recognition operation:

- Debit the mapped Gold Control Ledger Account by the accepted Book Basis of the Lots created by that Recognition.
- Credit `balance_reconciliation_equity` by the same amount, subject to the final operation contract.
- The sum of the recognized Lots' initial Book Basis equals the Gold Control debit for that Recognition.
- The Recognition-side Ledger and Position Register effects commit or roll back together in one approved Unit of Work.
- The operation is not a generic Balance Reconciliation; it does not use `ReconciliationReason` or `reconciliation_details`.

### R5 — Generic Balance Reconciliation exclusion

A Gold Investment User Account backed by a Gold Position Register, and its mapped Gold Control Ledger Account, are not eligible targets for generic Balance Reconciliation. No generic reconciliation or direct Ledger posting may alter Gold Control without corresponding domain Lot/Movement effects.

The exclusion is a proposed narrow amendment to ADR-039 §2 and must be merged through the canonical ADR process before implementation. It is an approved Gold V1 design requirement, not yet a merged shared contract.

### R6 — Transaction Costs

Investment Transaction Costs balance reflects only expense items posted to that account. Any Making Charge, Stamp/Tax, or purchase charge capitalized in Book Basis is excluded from this account. Storage and Insurance remain ordinary operating expenses.

### R7 — DisposalCostAssignment ownership

Every DisposalCostAssignment is immutable, belongs to one Disposal Leg/FinancialOperation, and determines the basis relieved from Gold Control for that disposal. It is not an editable Planning Allocation and must not share the Planning Engine's `Allocation` identity or semantics.

### R8 — Disposal reconciliation

For each Disposal FinancialOperation:
- Sum of DisposalCostAssignments equals total Gold Book Basis relieved in the Ledger.
- Sum of ProceedsAttribution versions selected for the operation equals operation-level Gross Proceeds.
- Sum of FeeAttribution equals operation-level selling fees.
- Estimated attribution is identified as estimated at both leg and report level.

### R9 — Atomicity and single writer

The applicable operation's Transaction/result record(s), Journal/Entries, Ledger effects, Register changes, LotMovements, DisposalCostAssignments where applicable, required attribution records, and durable idempotency result commit or roll back together in one approved Unit of Work. All financial writes pass through FinancialOperationEngine.

### R10 — Valuation isolation

PriceSnapshots, PriceObservations, ValuationSnapshots, Personal valuations, and revaluation pointers never create Ledger postings and never change Book Basis.

### R11 — Custody reconciliation

The assigned physical quantity across active CustodyAssignments equals each Lot's remaining physical quantity, or a clearly explicit Unknown/Unassigned quantity is surfaced under the onboarding/exception policy.

## 4. Reporting constraints

- Book Basis and Market Value must be separate figures.
- Realized Gain/Loss and selling costs are separate components; Net Realized Profit is a projection.
- Personal and Estimated values must carry their source/scope labels.
- Unvalued assets must be shown separately and must not disappear from Holdings or Portfolio quantity.
- Completeness must not be 100% where any relevant Lot is unvalued.
- Reporting may group Genesis-with-lots and later Recognition under **Previously Owned Assets Recognized**, but must preserve the underlying operation type and equity-account provenance.

## 5. Acceptance criteria

- [ ] Every invariant has a deterministic test and a reconciliation report.
- [ ] Genesis Book Basis reconciles to only the Lots created by that Genesis.
- [ ] Recognition Book Basis reconciles to only the Lots created by that Recognition and to the `balance_reconciliation_equity` counterpart.
- [ ] Generic Balance Reconciliation is prevented from altering a Position Register-controlled Gold balance.
- [ ] Recognition replay cannot duplicate Lot, Journal, Ledger, or receipt effects.
- [ ] No operational/planning allocation can be mistaken for DisposalCostAssignment.
- [ ] Custody is not represented as cash/account balance.
- [ ] Valuation cannot mutate financial truth.
- [ ] Ledger/Position Register reconciliation is part of the same atomic commit.
