# Wafferly Gold V1 — Genesis and Investment Position Recognition Compatibility Note

**Review:** 03  
**Date:** 2026-11-27  
**Purpose:** Isolate the Gold V1 lifecycle rules approved by the owner and the remaining shared accounting contract questions. This is not a FinancialOperation schema or implementation specification.

## 1. Source rules

### ADR-021 — Accepted

The uploaded `ADR-021-Financial Truth Boundary & Opening Balance Modeling.md` states:

- Opening Balance is not Account state; it is a Financial Operation.
- Every Account has exactly one Opening Balance Financial Operation, including an opening value of zero.
- Opening Balance is the first accepted Financial Truth of the Account.
- Account creation is orchestrated by an Application Service; the financial Genesis is executed through FinancialOperationEngine.

### ADR-082 — Accepted

The uploaded `ADR-082-BOOKS-ACCOUNTS-LEDGER-AND-BALANCE-AUTHORITY.md` states:

- Opening Balance details identify one affected User Account, a positive amount/currency, effective instant/local date and stable operation identity.
- The equity side is Opening Equity Ledger Account, never a User Account FK.
- Positive asset opening: Debit asset, Credit Opening Equity.
- Book, currency, mapping and Journal/Entry effects must be consistent.

**Shared-source discrepancy:** ADR-021 explicitly requires zero Genesis; ADR-082's detail says positive amount/currency. Gold V1 cannot silently resolve this discrepancy. A shared clarification/amendment is required before implementation of the zero path in the target financial architecture.

## 2. Approved Gold lifecycle

| Case | Timing | Financial operation | Cash movement | Status |
|---|---|---|---|---|
| A | Existing Gold entered while Gold Investment Account is being created | That Account's one Genesis Opening Balance operation, with Gold opening-lot details attached | None fabricated | Owner-approved direction |
| B | Account already has a committed zero Genesis; old/pre-existing Gold is later added | Distinct conceptual `Investment Position Recognition` operation | None | Owner-approved operation category; accounting details open |
| C | New Gold genuinely bought after tracking starts | Normal Acquisition/Purchase operation with actual funding source | Actual funding leg | Owner-approved direction |

There is exactly one Genesis operation per Gold Investment User Account. Case B must never create another Opening Balance operation or disguise the recognition as a new purchase.

## 3. Date separation

For Case B and any historical lot, retain distinct facts:

- `OriginalAcquisitionDate`: when the user originally acquired the gold, with honest precision (year/month/day/unknown as supported).
- `TrackingStartDate`: when Wafferly begins tracking the position.
- `RecordedAt` / recognition event instant: when the user records/recognizes the holdings in Wafferly.
- Financial `occurred_at_utc`, canonical `local_date` and `time_zone_id` must follow ADR-082 for the actual financial event. Do not backdate event metadata merely to imitate the original purchase.

The original acquisition date is lot provenance; it is not automatically the FinancialOperation event date.

## 4. Investment Position Recognition — approved concept, open posting contract

The operation must eventually:

1. Identify the target Gold Investment User Account and its mapped Gold Control Ledger Account.
2. Create one or more immutable historical Acquisition Lots with their quantity, instrument/pool identity and basis provenance.
3. Preserve OriginalAcquisitionDate separately from the recognition event date.
4. Record accepted Book Basis in the Position Register and aggregate Book Basis in the mapped Ledger Account.
5. Link the FinancialOperation, Transaction, Journal, Ledger Entries, Lots and idempotency receipt atomically.
6. Avoid any cash funding/payment leg, because there was no current acquisition cash event.

The following are **not decided**:

- whether the counter-entry is Opening Equity, Reconciliation Equity, or a new dedicated equity ledger account;
- whether the operation uses a specific existing FinancialActionType or requires a newly approved operation type;
- exact debit/credit rules and allowed zero/positive amounts;
- required evidence and acceptance rules for actual, declared or deemed Book Basis;
- partial recognition and correction behavior;
- idempotency key and replay equivalence details beyond the shared financial operation requirements.

Until those are approved, do not create an executable plan, DDL, journal template or account mapping for this operation.

## 5. Genesis opening details — open questions

At account creation, existing Gold opening Lots must be associated with the sole Genesis operation. Before implementation, define:

- how per-Lot Book Basis components aggregate to the positive opening amount under ADR-082;
- whether each Lot retains a distinct basis provenance while the Ledger posts only the aggregate;
- exact opening-lot detail linkage and atomicity;
- how zero Genesis is represented while satisfying ADR-021 and the unresolved ADR-082 positive-amount wording;
- tests proving there is exactly one Genesis operation per Account and no fake cash leg.

## 6. Required paper tests

| ID | Scenario | Expected invariant |
|---|---|---|
| GNS-01 | Create empty Gold Account | Exactly one zero Genesis per ADR-021; no cash movement; shared zero-contract discrepancy must be resolved before implementation |
| GNS-02 | Create Gold Account with existing gold | Same one Genesis; opening Lots linked to it; aggregate Book Basis reconciles to Gold Control Ledger Account; no fake cash |
| GNS-03 | Add old gold after zero Genesis | One separate Investment Position Recognition; Genesis count remains one; no Purchase/cash leg |
| GNS-04 | Buy new gold after tracking | Normal Acquisition/Purchase; actual funding leg; not Recognition |
| GNS-05 | Add second historical lot after tracking | Another Recognition operation; no additional Genesis; original dates and recognition time distinct |
| GNS-06 | Replay the same Recognition submission | No duplicate Lot, operation or Journal; requires durable shared idempotency contract before runtime test |
| GNS-07 | Recognition posting fails partway | No partial financial or Register state; requires real SQLite UnitOfWork proof before runtime test |
| GNS-08 | Two Gold Accounts in one Book | Distinct mapped Ledger Accounts and separate Position Registers; no cross-account balances |
| GNS-09 | Gold account currency differs from Book display currency | No implicit FX or cross-currency posting; behavior awaits canonical currency policy |

These are design/paper tests only; they are not reported as runtime test results.
