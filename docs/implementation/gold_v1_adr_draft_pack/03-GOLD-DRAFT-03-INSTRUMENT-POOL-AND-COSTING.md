# GOLD-DRAFT-03 — Instrument, Pool Identity & Costing

**Status:** Proposed — owner-directed ADR draft  
**Date:** 2026-11-27  
**Official ADR number:** TBD  
**Implementation status:** Not authorized

## 1. Context

Gold is not pooled by karat alone. Two objects can share purity but differ in form, sale unit, fungibility, fractional-sale capability, or pricing. A dynamic Pool identity would allow later Instrument edits to silently regroup old Lots and change WAC.

## 2. Decision — explicit stable Pool identity

Every Lot receives an explicit PoolId at creation. Pool membership is not dynamically derived later from mutable attributes.

Poolability is determined using the economic identity of the instrument and the following tests:
1. Instrument identity.
2. Purity/fineness.
3. Form and product type.
4. Unit of sale.
5. Fungibility / practical interchangeability.
6. Fractional-sale capability.
7. Pricing equivalence under the chosen qualified price key.

Some tests are Instrument-definition attributes; others are validation conditions. They must not all be redundantly stored as independent mutable Pool properties.

## 3. Pool examples

| Gold type | V1 pooling decision |
|---|---|
| Homogeneous, non-identified 24K bars with same instrument and sale unit | May share a WAC Pool if genuinely interchangeable and pricing-equivalent |
| Serial-numbered or individually described bar | Singleton Pool; Specific ID naturally applies |
| Coins | Pool by exact coin type and sale unit; generally whole-unit quantity |
| Jewelry | Each physical piece is a singleton Pool in V1 |
| Same karat but different coin/jewelry/bar form | Separate Instruments/Pools |
| Same form/purity but different pricing or sale terms | Separate Pool unless an explicit equivalence rule proves interchangeability |

Instrument identity/pooling-relevant attributes freeze after its first Lot. A changed instrument definition must not silently regroup historical Lots. Any identity correction after disposals is rejected/deferred under the general correction dependency.

## 4. Costing method

- A homogeneous Pool uses Weighted Average Cost (WAC) in V1.
- An individually identified singleton Pool uses Specific ID automatically.
- No manual Lot selection inside a homogeneous WAC Pool in V1.
- FIFO is deferred.
- A single disposal leg uses one costing method; WAC and Specific ID are not mixed within one Pool disposal.

WAC is derived from remaining Pool Book Basis divided by remaining Pool quantity. It is not persisted as authoritative state.

## 5. Proportional lot consumption

For a WAC disposal, the consumed quantity and each Book Basis component are allocated proportionally across all remaining Lots in the Pool. This means Deemed and Actual Lots may coexist in the same Pool if the Instrument and pooling tests are identical.

Example:
- Deemed Lot: 30g, basis 60,000.
- Actual purchase Lot: 10g, basis 30,000.
- Pool: 40g, basis 90,000, WAC 2,250/g.
- A 10g disposal consumes 25% of each Lot: 7.5g/15,000 from the Deemed Lot and 2.5g/7,500 from the Actual Lot. Total assigned basis is 22,500.

`basisMethod` remains attached to each Lot. Any report splitting results by basis method must disclose that the split follows the selected Pool costing policy; it is not evidence that the user physically selected those source Lots.

## 6. Rounding and depletion

- Quantity precision is asset-specific and independent of currency minor-unit scale.
- Use explicit deterministic Decimal arithmetic.
- Use Largest Remainder for component allocation when integer minor units or indivisible precision boundaries apply.
- The final movement that depletes a Lot consumes the exact remaining quantity and remaining basis components.
- No silent double arithmetic or implicit rounding is allowed.

## 7. Disposal records

The immutable financial record is named `DisposalCostAssignment`, not `DisposalAllocation`, to avoid collision with Wafferly Planning Engine Allocation concepts.

It records the disposed quantity and the frozen Book Basis components consumed from a Lot for a specific Disposal Leg. It is linked to one FinancialOperation and cannot be edited or reallocated after posting.

## 8. Rejected / deferred

- Karat-only pooling.
- Dynamic PoolId derivation after Lot creation.
- Manual Lot selection inside homogeneous WAC pools in V1.
- FIFO in V1.
- Pool reclassification across past disposal history.
- A generic cross-asset costing engine implemented before other investment domains are reviewed.

## 9. Acceptance criteria

- [ ] Pool identity is fixed at Lot creation.
- [ ] All Poolability tests are explicit and testable.
- [ ] WAC allocation across mixed basis methods reconciles per Lot and per Pool.
- [ ] DisposalCostAssignments remain immutable and reconcile to the Ledger basis movement.
- [ ] Rounding and final depletion produce no residual quantity or basis.
