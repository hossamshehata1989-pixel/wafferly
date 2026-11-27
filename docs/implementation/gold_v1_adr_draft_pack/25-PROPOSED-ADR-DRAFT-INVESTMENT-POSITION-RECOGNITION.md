# ADR DRAFT — Investment Position Recognition Financial Operation

**Official ADR number:** TBD — do not assign from this Review 04 package  
**Status:** Proposed; Gold direction approved by the owner, but detailed shared operation-contract fields remain unresolved  
**Date:** 2026-11-28  
**Related:** ADR-021, ADR-037, ADR-038, ADR-039, ADR-082, D13 Idempotent Replay Result Contract, Gold Reviews 03–04

## Context

A Gold Investment User Account may already have its single Genesis Opening Balance committed (including the zero-Genesis case required by ADR-021). The user may later add Gold that was acquired before Wafferly began tracking it.

That event is not a current purchase, has no current cash funding leg, and must not create a second Genesis. The recognized asset nevertheless needs a financial record, a Book Basis posting, and detailed Lot history in the Account's Position Register.

Generic Balance Reconciliation is not sufficient: its intent and details represent an observed-versus-derived balance difference, while a Gold position is represented by quantities, Pools, Lots, provenance and Book Basis components. Its generic correction path also does not by itself reverse the corresponding Lot history.

## Decision

Introduce a distinct Gold-domain FinancialOperation, conceptually named **Investment Position Recognition**, to record pre-existing Gold added after the Gold Investment User Account's Genesis has already been committed.

The operation uses the existing system Ledger Account `balance_reconciliation_equity` as its balancing counterpart. It does not use the generic Balance Reconciliation transaction type, source, reason model or details record.

For a positive aggregate Book Basis accepted by the final operation contract, the target posting is:

```text
Dr  Gold Control Ledger Account          recognized Book Basis
Cr  balance_reconciliation_equity        recognized Book Basis
```

The operation creates the corresponding historical Lot(s) and append-only Lot Movement(s) in the Position Register owned by the target Gold Investment User Account. The Ledger and Position Register effects are one financial event and must be committed together.

## Constraints

### 1. Operation semantics

- Recognition is a distinct FinancialOperation with its own stable operation identity and operation-specific canonical intent.
- It is not `type = balance_reconciliation` and not `source = balance_reconciliation`.
- It does not use `ReconciliationReason`, including `previouslyUnrecorded`, or `reconciliation_details`.
- It is not a Purchase, Expense, Income, cash receipt, or second Opening Balance.
- It creates no cash/payment source leg.
- Exact persisted Transaction type/source, intent/plan/action identifiers and `operation_namespace` remain to be named in this ADR's next revision; this draft does not invent them.

### 2. Ledger and Book Basis

- The affected User Account is the Gold Investment User Account; the debit is posted to its dedicated mapped Gold Control Ledger Account.
- The credit is posted to the existing system Ledger Account `balance_reconciliation_equity`, not to a User Account.
- Both Ledger Accounts must be in the same Book and compatible currency context; no FX conversion or cross-currency journal is implied.
- The posting amount equals the aggregate accepted Book Basis of the Lot(s) created by this Recognition operation.
- The `LedgerPurpose` for this distinct operation is unresolved. Do not automatically reuse ADR-039's `adjustment` purpose without an explicit compatibility decision.
- Zero-basis handling, amount eligibility, Book Basis method/evidence rules, and aggregation/rounding are unresolved and must be specified before acceptance.

### 3. Position Register and Lot history

- Recognition creates one or more Lots in the Position Register owned by the target Gold Investment User Account.
- Lot identity, Pool/instrument identity, recognized quantity and Book Basis provenance must be preserved.
- Lot Movements are append-only; no existing Lot or movement is overwritten to simulate historical ownership.
- The aggregate initial Book Basis of the Lots created by this operation must equal the Gold Control debit created by this operation.
- This operation must preserve the Review 03 approved mapping: one Gold Investment User Account maps to one dedicated Gold Control Ledger Account, and that User Account owns one Position Register.

### 4. Dates and provenance

- `OriginalAcquisitionDate` is historical Lot provenance, with honest precision/source; it is not the financial event date.
- `TrackingStartDate` is the tracking start fact.
- Recognition is recorded at the actual time it is entered into Wafferly; do not backdate the financial event to imitate the original acquisition.
- `occurred_at_utc`, immutable canonical `local_date`, and `time_zone_id` follow ADR-082 for the actual Recognition event.
- Historical valuation and lifetime-return estimates are separate projections and do not change the event date or Book Basis.

### 5. Atomicity and sole writer

The following effects must commit or roll back together in the approved Financial Unit of Work:

- operation/idempotency receipt;
- Transaction/result record(s);
- primary Journal and balanced Ledger Entries;
- Gold Control and Reconciliation Equity postings;
- Position Register, Lot and Lot Movement effects;
- required result links and durable replay data.

All financial writes pass through FinancialOperationEngine. No application service or repository may independently write Account balances, Journals, Ledger Entries, Lots or recognition results.

### 6. Idempotency and replay

Use the applicable durable receipt/replay contract, with D13 as the current design reference:

- operation identity is Book-scoped and includes a dedicated operation namespace;
- same logical identity and same canonical fingerprint replay the original result without another Ledger or Lot effect;
- same identity with a different or incomparable fingerprint returns a deterministic conflict and performs no second financial write;
- receipt claim and all effects are atomic; a failed operation leaves no committed partial receipt or financial state;
- success is returned only after commit.

The exact namespace, ID construction, fingerprint version/fields, transaction cardinality and result DTO must be specified in the next ADR revision. Actor/principal attribution must follow the current canonical identity authority; ADR-083 is Proposed in the supplied archive and needs status verification before its draft field requirements are treated as binding.

### 7. Generic Balance Reconciliation exclusion

A Gold Investment User Account backed by a Gold Position Register, and its mapped Gold Control Ledger Account, are excluded from generic Balance Reconciliation. Generic reconciliation must not alter the mapped control balance without the corresponding position/Lot effects.

A narrow amendment to ADR-039 §2 is proposed separately in `20-REVIEW-04-ADR-039-ELIGIBILITY-AMENDMENT-PROPOSAL.md`. Until that amendment is formally merged, this statement remains an approved Gold design requirement and proposed shared-contract text, not a modified canonical ADR.

### 8. Reporting

Reports may group Genesis-with-lots and later Recognition under a common analytical label such as **Previously Owned Assets Recognized**. The underlying operation types, event dates, and equity account attribution remain separately visible and auditable. Such grouping does not convert Recognition into Genesis or generic Balance Reconciliation.

### 9. Correction and invalidation

Recognition may not be edited or deleted directly. Its correction/invalidation must account for both the posted Ledger effect and the Lot lineage in a domain-aware manner.

No correction algorithm is defined in this draft. ADR-038 and ADR-039 correction semantics must first be reconciled, and the behavior when a recognized Lot has already been partially or fully disposed must be specified. Correction remains deferred.

## Consequences

### Positive

- Existing Gold added after Genesis is represented as a real financial event without inventing cash movement or a purchase.
- The existing Reconciliation Equity system account is reused without creating a third equity chart account for the same class of previously unrecorded asset.
- Gold quantity/Lot details remain linked to the aggregate Ledger Book Basis.
- Generic Balance Reconciliation cannot break Position Register invariants.

### Costs / constraints

- A new domain FinancialOperation and dedicated replay semantics must be designed.
- ADR-039 §2 needs a narrow eligibility amendment.
- Reporting must distinguish the operation type while allowing an aggregated previously-owned-assets view.
- Correction remains blocked until shared correction policy is resolved.

## Acceptance criteria for this ADR to become Accepted

- [ ] Persisted operation/Transaction type, source, intent/plan and namespace are defined.
- [ ] `LedgerPurpose` is selected with explicit compatibility reasoning.
- [ ] Book Basis methods, evidence, amount eligibility, zero-basis behavior and per-Lot aggregation/rounding are defined.
- [ ] Identity/actor attribution is aligned with the current canonical identity ADR.
- [ ] D13-compatible fingerprint, replay result cardinality and conflict behavior are specified.
- [ ] Gold Control = remaining Lot Book Basis is protected against generic reconciliation and direct posting.
- [ ] ADR-039 §2 amendment is reviewed and merged through the canonical process.
- [ ] Shared zero-Genesis discrepancy and correction dependencies are tracked without being silently resolved here.
- [ ] Paper tests are approved; runtime tests are only executed after Foundation gates and target schema are authorized.

## Status note

This is an unnumbered Proposed ADR draft. The owner approved the B architecture direction in Review 04, not every unresolved identifier or detailed contract field in this document. It must not be added to `docs/02-ADR/` or `ADR-INDEX.md` until canonical numbering and the remaining acceptance criteria are resolved.
