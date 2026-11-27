# GOLD-DRAFT-09 — Custody & Reconciliation Invariants

**Status:** Proposed — owner-directed ADR draft  
**Date:** 2026-11-27  
**Official ADR number:** TBD  
**Implementation status:** Not authorized

## 1. Context

Physical gold has a custody location distinct from its financial Account. A home safe, bank safe deposit box, jeweller, or another custodian is not automatically a financial account. The Position Register must preserve where physical quantities are believed to be held without creating a second balance system.

## 2. Custody decision

- `CustodyLocation` is descriptive reference data: home safe, bank safe, jeweller/custodian, or other location.
- `CustodyAssignment` records which Lot or quantity is assigned to a location over an effective period.
- Assignment history is append-only; moving physical gold creates a new assignment/event rather than rewriting prior custody history.
- A third-party custodian is a location/custody relationship only unless a separately modeled counterparty claim, deposit receipt, or custody liability is established. Do not create a financial Account merely because a location is a bank or shop.
- At any effective point, custody assignments should reconcile to remaining physical quantity. Unknown/unrecorded location must be explicit, not silently omitted.

## 3. Reconciliation invariants

### R1 — Gold Control / Position Register

For each supported Book/currency scope:

`Gold Control Book Basis Balance = Sum(Remaining Book Basis across Gold Lots)`

The relationship is checked after every successful financial operation and correction supported by the general correction boundary.

### R2 — Lot non-negativity

For every Lot:
- Remaining quantity ≥ 0.
- Every remaining Book Basis component ≥ 0.
- Remaining quantity = 0 implies remaining Book Basis = 0.

### R3 — Opening Balance Reconciliation

For each Opening Operation individually, the Gold Control posting must equal the total Book Basis of the Lots created by that Opening Operation, with the corresponding Opening Equity Ledger entry. Do not reconcile the aggregate Opening Equity account to all Gold Lots because Opening Equity may include unrelated assets and corrections.

### R4 — Transaction Costs

Investment Transaction Costs balance reflects only expense items posted to that account. Any Making Charge, Stamp/Tax, or purchase charge capitalized in Book Basis is excluded from this account. Storage and Insurance remain ordinary operating expenses.

### R5 — DisposalCostAssignment ownership

Every DisposalCostAssignment is immutable, belongs to one Disposal Leg/FinancialOperation, and determines the basis relieved from Gold Control for that disposal. It is not an editable Planning Allocation and must not share the Planning Engine's `Allocation` identity or semantics.

### R6 — Disposal reconciliation

For each FinancialOperation:
- Sum of DisposalCostAssignments equals total Gold Book Basis relieved in the Ledger.
- Sum of ProceedsAttribution versions selected for the operation equals operation-level Gross Proceeds.
- Sum of FeeAttribution equals operation-level selling fees.
- Estimated attribution is identified as estimated at both leg and report level.

### R7 — Atomicity and single writer

The operation's Transaction/effect record, Journal/Entries, Register changes, LotMovements, DisposalCostAssignments, required attribution records, and durable idempotency result commit or roll back together in one approved Unit of Work. All writes pass through FinancialOperationEngine.

### R8 — Valuation isolation

PriceSnapshots, PriceObservations, ValuationSnapshots, Personal valuations, and revaluation pointers never create Ledger postings and never change Book Basis.

### R9 — Custody reconciliation

The assigned physical quantity across active CustodyAssignments equals each Lot's remaining physical quantity, or a clearly explicit Unknown/Unassigned quantity is surfaced under the onboarding/exception policy.

## 4. Reporting constraints

- Book Basis and Market Value must be separate figures.
- Realized Gain/Loss and selling costs are separate components; Net Realized Profit is a projection.
- Personal and Estimated values must carry their source/scope labels.
- Unvalued assets must be shown separately and must not disappear from Holdings or Portfolio quantity.
- Completeness must not be 100% where any relevant Lot is unvalued.

## 5. Acceptance criteria

- [ ] Every invariant has a deterministic test and a reconciliation report.
- [ ] No operational/planning allocation can be mistaken for DisposalCostAssignment.
- [ ] Custody is not represented as cash/account balance.
- [ ] Valuation cannot mutate financial truth.
- [ ] Ledger/Position Register reconciliation is part of the same atomic commit.
