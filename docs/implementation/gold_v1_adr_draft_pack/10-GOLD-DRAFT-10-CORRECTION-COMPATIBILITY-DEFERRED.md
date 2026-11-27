# GOLD-DRAFT-10 — Correction Compatibility Requirements (Deferred)

**Status:** Deferred — requirements and dependencies only; no Gold correction mechanism approved  
**Date:** 2026-11-27  
**Official ADR number:** TBD  
**Implementation status:** Blocked by the general Correction Architecture and Foundation gates

## 1. Purpose

This document does not design or introduce a Gold-specific Correction Engine, schema, or adjustment table. It states the requirements that the shared Wafferly Correction Architecture must satisfy before Gold corrections can be supported safely.

## 2. Existing boundary to preserve

Wafferly's shared financial architecture requires the original financial record to remain auditable, and corrections/invalidation to create linked replacement/reversal/invalidation effects rather than hard-delete or rewrite posted history. ADR-021 establishes Opening Balance as a Financial Operation. ADR-082 states correction/invalidation is append-only and affected links/journal entries commit atomically. ADR-075 requires a real shared SQLite Unit of Work and atomic financial effects after cutover.

Gold correction must conform to that boundary. It must not invent a parallel correction model.

## 3. Gold-specific difficulty — WAC cascade

A historical Lot correction can affect every later WAC disposal in the same Pool because WAC consumption is proportional across all Lots. A full historical restatement can therefore require chronological replay of the Pool, not merely editing one prior sale. Past DisposalCostAssignments must never be edited in place.

## 4. V1 boundary proposed for the shared Correction review

A constrained forward-only correction may be considered only where:
- affected quantity/basis remains in the current unconsumed position;
- the correction can be represented as append-only effects from its correction effective date;
- quantity and Book Basis remain non-negative;
- no already executed sale ordering is crossed;
- the corresponding Gold Control and Position Register deltas reconcile in the same Unit of Work;
- the shared Foundation provides an approved counter-account / financial settlement policy.

If a historical correction changes the cost/quantity consumed by prior disposals, the earlier disposals remain as-known-then and must be explicitly marked as impacted in a derived view; do not claim their realized result has been restated. Any catch-up or prior-period settlement remains a shared Correction policy decision.

## 5. Case disposition pending shared Correction Architecture

| Case | Gold V1 disposition in this draft |
|---|---|
| Correct Lot quantity after partial disposal, with remaining quantity | Forward-only may be considered with catch-up on remaining position, only if shared Correction policy, atomicity, and non-negativity guards permit it; not yet approved for implementation |
| Correct Lot quantity after full depletion | Deferred; no remaining position is available to absorb the correction. Increasing quantity, reducing quantity, and the associated basis need separate shared policy |
| Correct quantity is less than quantity already sold | Reject/defer; requires compound correction of acquisition and downstream disposals; no automatic pass-through |
| Correct Book Basis only, with no consumption | Shared compensating correction may be possible; pending Foundation policy |
| Correct Book Basis after partial consumption | Forward-only effect on remaining position may be considered only under shared policy; past DisposalCostAssignments remain unchanged |
| Correct Book Basis after full consumption | Deferred; impacts realized history and requires shared prior-period correction/restatement policy |
| Correct OriginalAcquisitionDate annotation | May append a non-financial Annotation revision; does not change V1 WAC ordering, Ledger, or past assignments |
| Correct financial operation effective date across a later sale | Reject/defer unless the shared Correction engine supports the required compound chronological treatment |
| Correct Instrument/Pool identity after sales | Reject/defer; would change Pool membership/costing lineage across historical disposals |
| Correct Instrument/Pool identity before any disposal | May be possible only through shared correction and Register reconciliation; not approved here |
| Correct Opening after later Pool disposals | Evaluate by the specific corrected facts using the same rules above; no blanket bypass |

## 6. Required capabilities from shared Correction Architecture

Before Gold correction implementation, the shared architecture must provide:
1. Original fact remains immutable and correction references the original operation/fact.
2. Append-only corrected facts/effects; no editing of posted Lots, LotMovements, or DisposalCostAssignments.
3. Atomic Ledger + Position Register + correction/invalidation + idempotency commit.
4. Readable, machine-checkable rejection reasons for invalid correction attempts.
5. Query capability to determine whether a Lot/operation has downstream disposals in its Pool.
6. Derived impacted-operation flags without mutating historical disposal records.
7. Compound multi-operation correction when a source event and downstream effects must be reconciled.
8. Approved counter-account and prior-period settlement policy owned by Financial Foundation.
9. Explicit distinction between As Known Then and any approved Restated/Corrected analytical view.

No `DisposalAllocationAdjustment`, Gold-specific correction table, or parallel adjustment journal is approved by this draft.

## 7. Dependency and release status

This draft is Deferred. It is not an ADR decision authorizing implementation. It must be reconciled with the canonical Correction ADR(s), current Correction Architecture, and the FinancialOperationEngine UoW before any Gold correction behavior is enabled.

## 8. Acceptance criteria before reopening

- [ ] General Correction Architecture explicitly accepts a correction contract capable of non-cash Register and Ledger effects.
- [ ] WAC cascade scenarios have a deterministic policy.
- [ ] Prior-period realized results and catch-up behavior are explicitly defined.
- [ ] Compound correction is atomic and idempotent.
- [ ] All Gold-specific non-negativity and reconciliation invariants are tested.
