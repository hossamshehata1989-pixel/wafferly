# Wafferly Gold V1 — Review 03 Approved Architecture Resolution

**Date:** 2026-11-27  
**Approval source:** Owner's explicit “ok” in response to the proposed Gold V1 architecture resolution.  
**Document class:** Owner-approved Gold-specific design decision record; not a canonical ADR, shared ADR amendment, schema specification or implementation authorization.

## 1. Approval scope

The approval covers the Gold V1-specific architecture decisions below. It does not approve unresolved account counterpart selection, a new FinancialOperation command/schema, SQL/Drift DDL, runtime code, or changes to ADR-021/082/083.

## 2. Approved decision A — Account / Ledger / Position Register identity

```text
Gold Investment User Account
    │ exactly one dedicated mapping
    ▼
Gold Control Ledger Account
    │ same Book and account currency; separate identity
    ▼
Gold Position Register owned by that Gold Investment User Account
    ├── Pools
    ├── Lots
    ├── Append-only Lot Movements
    └── Immutable Disposal Cost Assignments
```

Normative Gold V1 rules:

1. A Gold Portfolio is a real Investment User Account in the Accounts Layer.
2. Each Gold Investment User Account maps to exactly one dedicated Gold Control Ledger Account.
3. User Account ID and Ledger Account ID remain distinct; mapping is explicit and scoped to the same Book and currency.
4. Each Gold Investment User Account owns exactly one Position Register. The Register is not shared at Book level.
5. The mapped Ledger Account carries aggregate currency-denominated Book Basis. The Position Register carries detailed weight/quantity, lot lineage and cost-basis details; it is not a second GL.
6. No fake cash Account, shadow balance, second Ledger, or per-Lot User Account is created.
7. Gold Account currency and mapped Ledger currency must match. This does not create an FX or multi-currency transaction capability.

## 3. Approved decision B — Existing Gold lifecycle relative to Genesis

### B1. Gold known at account creation

Existing Gold entered as part of creating the Gold Investment Account is included in that Account's sole Genesis Opening Balance operation. Opening Lots and accepted Book Basis detail attach to the same Genesis event. No current cash Purchase is fabricated.

If the account has no holdings at creation, the one Genesis operation is still required by ADR-021's zero-value rule. The conflict between ADR-021's zero-value wording and ADR-082's positive-amount detail wording remains open and must be resolved in the shared contract before implementation.

### B2. Pre-existing Gold added after a zero Genesis is already committed

A second Genesis is prohibited. The later pre-existing holdings are recognized through a distinct conceptual operation named **Investment Position Recognition**.

That operation:
- records pre-existing holdings as Lots in the correct Position Register;
- does not represent a current purchase;
- creates no cash funding movement;
- preserves OriginalAcquisitionDate, TrackingStartDate and RecordedAt/recognition date as distinct facts;
- is a financial event and must pass through FinancialOperationEngine when implemented;
- must have a matching accounting effect under ADR-082, but the counterpart Ledger Account and exact posting policy are not yet approved.

### B3. New Gold acquired after tracking starts

A genuine new acquisition uses the normal Gold Acquisition/Purchase operation and actual funding source. It is not an Investment Position Recognition event.

## 4. Approved decision C — Financial operation boundary

Any financial event that changes Gold holdings, quantities, Lots, or Book Basis must ultimately pass through FinancialOperationEngine. Gold application services may orchestrate but may not directly mutate Financial Truth. The future operation must commit its Transaction, Journal, Ledger Entries, position records and idempotency/replay records atomically under shared contracts.

This is a target architecture rule. The uploaded evidence still shows Gate A OPEN, Gate B OPEN, Gate C PARTIALLY VALIDATED and D5 BLOCKED; therefore it is not implementation authorization.

## 5. Matters deliberately not approved

The following remain open and require separate decisions:

1. Shared zero-value Genesis reconciliation: ADR-021 says exactly one Genesis including zero; ADR-082's detail says positive amount/currency.
2. Investment Position Recognition's exact operation kind, intent/plan, stable identity and idempotency contract.
3. The balancing Ledger Account for later recognition (Opening Equity, Reconciliation Equity or a dedicated recognized-position equity account); no selection is made here.
4. Exact debit/credit amount and the distinction between actual, declared or deemed Book Basis for recognized holdings.
5. Genesis opening-lot linkage, aggregation of differing lot-basis provenance into the one Account opening amount, rounding and audit breakdown.
6. Target schema representation, uniqueness constraints and runtime reconciliation tests.
7. Final supported currency/FX policy, provider terms, and return formula details.
8. Gold correction/WAC cascade and prior-period restatement, which remain deferred.

## 6. Authority and change control

This record documents an owner-approved Gold-specific architecture direction. It does not amend the text or status of ADR-021, ADR-082, ADR-083, ADR-075 or other shared ADRs. Any shared-contract amendment must be a separate explicit review and approval. No canonical ADR numbers are allocated. `ADR-INDEX.md` must not be updated from this Review 03 package.
