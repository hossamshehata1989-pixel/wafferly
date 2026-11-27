# GOLD-DRAFT-01 — Gold Domain Model & Position Register

**Status:** Proposed — owner-directed ADR draft  
**Date:** 2026-11-27  
**Official ADR number:** TBD after live canonical-index verification  
**Decision scope:** Gold V1 domain ownership, position register, and boundary with Financial Foundation  
**Implementation status:** Not authorized; dependent on Foundation gates

## 1. Context

Gold cannot be represented faithfully as a normal cash Account with one mutable amount. The domain must retain physical quantity, acquisition basis, pool membership, per-lot provenance, consumption history, and valuation evidence. At the same time, Gold must not create an independent financial balance authority or bypass Wafferly's Financial Operation Execution Engine.

The approved V4 Investment Domain concept already places investments within Wafferly's product scope and distinguishes investment execution/accounting from external price retrieval. This draft specializes that boundary for Gold V1; it does not redefine the entire Investment Domain.

## 2. Decision

Gold V1 uses a **Position Register** as a quantity-and-cost subledger, connected to the authoritative Ledger through one Gold Control Account per supported Book/currency scope, subject to the Multi-Currency dependency in GOLD-DRAFT-07.

The Position Register owns:
- Instruments and explicit Pool identities.
- Acquisition Lots and their original quantity and Book Basis components.
- Append-only Lot Movements.
- Immutable Disposal Cost Assignments.
- Proceeds and Fee Attribution histories for disposal legs.
- Custody Locations and Custody Assignments.
- Analytical Lot Annotations, including historical acquisition information.

The Ledger owns currency-denominated accounting balances. The Register owns physical quantity and the detailed remaining Book Basis composition. The Valuation model owns market-price evidence and valuation snapshots. Portfolio and Net Worth are derived projections.

## 3. Domain records and ownership

| Concept | Responsibility | Mutability boundary |
|---|---|---|
| Instrument | Reference definition for a gold instrument and the properties affecting fungibility/pricing | Identity and pooling-relevant properties freeze after first Lot; changes require a governed new identity or approved correction path |
| Pool | Explicit fungible or single-piece costing group | Identity is explicit and stable; membership is fixed per Lot at creation |
| Lot | One acquisition/opening fact with quantity and basis provenance | Immutable original record |
| LotMovement | Append-only change in a Lot's remaining quantity and/or basis | Append-only |
| DisposalCostAssignment | Historical quantity and Book Basis assigned from Lot(s) to a disposal leg | Immutable |
| ProceedsAttribution | Analytical split of operation proceeds across disposal legs | Append-only versions; original attribution preserved |
| FeeAttribution | Analytical split of shared disposal fees across legs | Append-only versions; original attribution preserved |
| LotAnnotation | Non-financial or analytical later evidence, e.g. original acquisition date or estimated historical metal value | Append-only with explicit supersession/revision linkage |
| CustodyLocation | Named/type-classified physical location | Descriptive fields may be edited under normal reference-data governance |
| CustodyAssignment | Effective placement of a Lot or quantity at a custody location | Append-only assignment history |
| PriceSnapshot | Qualified shared or user-specific price fact | Immutable; corrections supersede |
| PriceObservation | Outcome/evidence of an external fetch/verification attempt | Append-only |
| ValuationSnapshot | Frozen result of valuing positions using evidence and rules | Immutable, versioned |
| ApprovalPointer | Current approved valuation version for a Book/date/view | Changes only through explicit approval/revaluation policy |

Derived, not separately authoritative: Holding, Pool remaining status, WAC average, realized/unrealized projections, portfolio totals, Net Worth contribution, valuation completeness, and charts.

## 4. Financial and data-flow boundaries

1. Any operation that creates or changes financial truth—purchase, opening, sale, write-off, or an accepted correction—must pass through `FinancialOperationEngine`.
2. The Engine coordinates the Ledger posting and Position Register mutations in one approved Unit of Work. No Register repository independently posts a journal; no Ledger service independently changes Lots.
3. Price retrieval and valuation do not mutate the Ledger or Position Register. Market Data supplies evidence; Valuation computes projections.
4. A ValuationSnapshot or PriceSnapshot never creates a journal entry.
5. The Register is not a second GL and cannot be used as an independent cash or net-worth balance source.
6. No UI, AI assistant, external market-data service, or price provider may bypass the Financial Operation Execution Engine to mutate financial truth.

## 5. Reconciliation responsibilities

At every committed financial operation:
- Gold Control Account carrying amount must reconcile to total remaining Lot Book Basis within the same Book/currency scope.
- Each Lot's remaining quantity and Book Basis must be non-negative.
- A Lot with zero remaining quantity must have zero remaining Book Basis.
- Every LotMovement must belong to exactly one originating FinancialOperation or explicitly approved non-financial annotation context.
- DisposalCostAssignments for a disposal must reconcile to the Book Basis reduction posted to Gold Control.
- Every physical quantity remaining must be accounted for by valid Custody Assignments, or explicitly classified as custody unknown/unrecorded when policy allows initial onboarding.

## 6. Account relationship

Gold positions are investment assets and belong to the Accounts/Book model through the investment account classification already established by Wafferly. A Gold Control Account is a Ledger Account, not a fake user cash Account. Do not introduce a cash-like account per Lot. The number and currency scope of Gold Control Accounts remains conditional on the accepted Multi-Currency architecture.

## 7. Explicitly rejected designs

- A single mutable `goldBalance` field as the source of quantity or cost truth.
- One Ledger account per Lot.
- A second independent Gold ledger.
- Dynamic Pool identity derived from mutable Instrument fields after Lots exist.
- Market prices or valuations posted as mark-to-market financial movements.
- An early Generic Investment Engine inferred from Gold alone.

## 8. Consequences

Positive:
- Quantity and Book Basis can be reconciled to accounting balances.
- Per-lot evidence and immutable disposal history remain auditable.
- Other asset classes can later reuse only proven shared capabilities, while retaining separate domains.

Trade-offs:
- Financial writes require atomic coordination across Ledger and Register.
- Gold V1 cannot be integrated until the shared writer, UoW, and idempotency gates are accepted.
- The exact account currency cardinality remains open until the Multi-Currency ADR is reconciled.

## 9. Dependencies

- ADR-010 / approved Investment Domain scope.
- Financial Operation Execution Engine and single-writer boundary.
- ADR-021 Opening Balance modeling.
- ADR-034 exact Money domain representation.
- ADR-075 atomic local persistence/cutover.
- ADR-081 money persistence and precision.
- ADR-082 Book, Account, Ledger, and balance authority.
- General correction/invalidation architecture for any correction workflow.

## 10. Acceptance criteria for this ADR

- [ ] Live ADR index confirms final number and related ADR names.
- [ ] Gold Control currency scope reconciled with Multi-Currency ADR.
- [ ] Position Register and Ledger write boundary is consistent with FinancialOperationEngine.
- [ ] Unit-of-Work participants include all Ledger and Register records for each operation.
- [ ] Reconciliation invariants are testable without treating Register as a second balance authority.
- [ ] Foundation Gates are closed before financial integration.
