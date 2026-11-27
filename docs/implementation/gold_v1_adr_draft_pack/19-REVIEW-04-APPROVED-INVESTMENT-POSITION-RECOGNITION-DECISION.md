# Wafferly Gold V1 — Review 04 Approved Investment Position Recognition Decision

**Date:** 2026-11-28  
**Approval source:** Owner's explicit “موافق” in response to the proposed B design: independent Investment Position Recognition using `balance_reconciliation_equity`, subject to the constraints stated in the approval request.  
**Document class:** Owner-approved Gold-specific design decision record. Not a canonical ADR, not a shared ADR amendment, not a schema specification, and not implementation authorization.

## 1. Decision summary

**Selected alternative: B — independent Investment Position Recognition operation + existing `balance_reconciliation_equity` Ledger Account.**

The operation is a Gold-domain financial operation with its own identity and payload. It is **not** a Balance Reconciliation operation. It reuses the existing system Ledger Account `balance_reconciliation_equity` as its balancing counterpart; it does not reuse the generic Balance Reconciliation transaction type, source, reason model, or details record.

Alternative A (execute the generic Balance Reconciliation operation for the Gold position) is rejected. Alternative C (create a new dedicated recognized-position equity Ledger Account) is not selected for Gold V1. Alternative E (use Opening Equity after Genesis has already been committed) is rejected.

## 2. Approved accounting direction

For a positive accepted Book Basis recognized after the Account's Genesis has already been committed, the target posting direction is:

```text
Dr  Gold Control Ledger Account          recognized Book Basis
Cr  balance_reconciliation_equity        recognized Book Basis
```

The credit is to the existing system **Ledger Account**, not to a User Account. The Gold Control Ledger Account remains the dedicated mapped Ledger Account for the Gold Investment User Account, in the same Book and currency.

This posting is the accounting counterpart of a new recognized position. It does not represent a cash receipt, a present-day purchase, income, or a second Opening Balance. Exact zero/positive amount eligibility and basis validation remain part of the detailed operation contract and are not silently decided here.

## 3. Operation boundary — distinct from Balance Reconciliation

The Gold-specific operation shall:

1. Have its own FinancialOperation semantics and operation identity.
2. Target a Gold Investment User Account and its already-approved mapped Gold Control Ledger Account.
3. Create the relevant historical Lot record(s) and append-only Lot Movement record(s) in that Account's Position Register.
4. Post the Book Basis aggregate to the Gold Control Ledger Account, with the counterpart `balance_reconciliation_equity`.
5. Link its Transaction/result record(s), Journal, Ledger Entries, Position Register effects, and durable idempotency/replay result within the same approved Unit of Work.
6. Execute through FinancialOperationEngine as the sole financial command boundary.
7. Create no cash/payment funding leg and no fabricated Purchase operation.
8. Create no second Genesis / Opening Balance operation.

The operation must **not** be represented as:

- `type = balance_reconciliation`;
- `source = balance_reconciliation`;
- a generic `ReconciliationReason` value such as `previouslyUnrecorded`;
- a generic `reconciliation_details` record;
- a direct Account balance mutation or direct Ledger write.

The name `Investment Position Recognition` is approved as the conceptual/domain name. Exact persisted type, source, intent/plan, namespace, and enum identifiers are not assigned by this Review 04.

## 4. Protection of position-controlled balances

Generic Balance Reconciliation must not be allowed to target a User Account whose balance is controlled by a specialized Investment Position Register. For Gold V1, this includes the Gold Investment User Account and its mapped Gold Control Ledger Account.

A generic reconciliation against the Gold account/control balance could change the aggregate Ledger amount without creating the corresponding quantity/Lot effects. That would break the approved invariant:

```text
Gold Control Book Basis Balance
    = Sum(Remaining Book Basis across Gold Lots)
```

The guard is to be expressed as a proposed narrow amendment to ADR-039 §2. The Gold-specific Recognition operation remains allowed to post to `balance_reconciliation_equity`; that reuse does not make it a generic Balance Reconciliation.

## 5. Event-date and provenance rules

The financial event is recorded when the user actually recognizes the position in Wafferly. Do not backdate the FinancialOperation event to imitate the original purchase date.

Keep these facts distinct:

- `OriginalAcquisitionDate`: claimed/known historical acquisition date, with honest precision and source/provenance;
- `TrackingStartDate`: when Wafferly tracking begins for the position/account;
- `RecordedAt` / recognition event instant: when the recognition is actually recorded;
- ADR-082 financial event metadata: `occurred_at_utc`, immutable canonical `local_date`, and `time_zone_id` for the actual financial event.

`OriginalAcquisitionDate` is lot provenance. It is not the financial event date and does not authorize backdating Ledger effects or historical Net Worth.

## 6. Reporting rule

Reports may present Genesis-with-existing-lots and later Investment Position Recognition under a shared analytical grouping such as **Previously Owned Assets Recognized**. The underlying operation types and equity accounts must remain separately traceable; aggregation must not reclassify a Recognition as Genesis or a generic Balance Reconciliation.

## 7. Corrections and invalidation

Recognition correction/invalidation must be domain-aware because it affects both Ledger basis and Lot lineage. No generic edit/delete or generic Balance Reconciliation correction may be used to alter Recognition.

The exact correction/reversal/replacement lifecycle, especially after any recognized Lot has been partially or fully consumed by Disposal, remains deferred to the shared Correction Architecture. This Review 04 does not define an executable correction path.

## 8. Idempotency and atomicity direction

The future operation must follow the approved durable operation-receipt/replay architecture applicable to the target store, using the D13 replay-result contract as the current design reference. At minimum:

- a stable logical operation identity is required;
- same identity + same canonical financial-intent fingerprint returns the original result without another financial or Lot effect;
- same identity + different/incomparable fingerprint is a deterministic conflict, with no second effect;
- receipt, created Transaction/result links, Journal/Entries, Ledger posting, and Lot/Movement effects commit or roll back together;
- no success is returned before commit.

The exact namespace, key construction, fingerprint version and operation-specific canonical fields are not assigned here. They must be specified in the new operation ADR and remain subject to the real SQLite/Drift gate evidence.

## 9. Explicitly unresolved details

This approval does **not** settle:

1. Persisted FinancialOperation type/source/intent/plan names.
2. `operation_namespace`, operation-ID construction, fingerprint version and fingerprint field set.
3. `LedgerPurpose` for the Recognition posting. ADR-039's use of `adjustment` for generic Balance Reconciliation must not be copied automatically to this distinct operation.
4. Required identity/actor fields. ADR-083 is marked Proposed in the supplied archive; its current canonical status and required field mapping must be verified before making `initiated_by_principal_id` a Gold-specific hard requirement.
5. Basis methods/evidence classification, exact Book Basis amount acceptance, zero-basis recognition, and per-Lot aggregation/rounding.
6. Detailed transaction/Journals cardinality and operation result DTO, beyond compliance with the applicable durable replay contract.
7. Correction, invalidation, and post-disposal correction behavior.
8. Zero-value Genesis representation under the ADR-021 / ADR-082 discrepancy.
9. Schema constraints, SQL/Drift DDL, migration, and runtime implementation.

## 10. Authority and change control

This is an owner-approved Gold V1 design decision for the selected B direction. It does not change the status or text of ADR-021, ADR-037, ADR-038, ADR-039, ADR-082, ADR-083, or `ADR-INDEX.md`.

The following documentation outputs are authorized for preparation:

- a new unnumbered ADR draft for Investment Position Recognition;
- an unnumbered ADR-039 §2 amendment proposal;
- revised Gold draft candidates for GOLD-DRAFT-04, GOLD-DRAFT-05, and GOLD-DRAFT-09.

No canonical ADR number is allocated. No implementation is authorized. Foundation Gate A and Gate B remain OPEN, Gate C remains PARTIALLY VALIDATED, and D5 remains BLOCKED according to the latest evidence in the supplied Review 03 source set.
