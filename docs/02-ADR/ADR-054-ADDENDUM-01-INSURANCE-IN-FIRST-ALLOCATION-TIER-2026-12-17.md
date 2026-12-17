# ADR-054 Addendum 01 — Insurance Components in the First Allocation Tier

**Status:** Accepted by the owner on 2026-12-18, after the ChatGPT technical review. Accepting this document does not authorize code or schema changes; the migration and implementation gates still apply.
**Date:** 2026-12-17
**Amends:** ADR-054 Financing Payment Allocation Order (Accepted)
**Related:** `docs/implementation/FINANCING_FEE_AND_INSURANCE_CONTRACT_2026-12-17.md`, ADR-053 Addendum 01, `FINANCING_MVP_SCOPE_V1_4-APPROVED.md`

## Context

ADR-054 allocates a payment within an installment as Fees → Interest → Principal, consuming `outstandingFees`, then `outstandingInterest`, then `outstandingPrincipal`. The loan fee contract adds a per-installment **insurance premium** component, which must stay identifiable as insurance for reporting and accounting.

## Decision

1. The **first priority tier** contains both contractual fee components and insurance-premium components. The order of tiers is unchanged: first tier → Interest → Principal.
2. Within the first tier, fees are allocated before insurance. This is a deterministic rule so that results are reproducible.
3. The allocation result reports `fees` and `insurance` as **separate** amounts. Insurance is never renamed, stored or posted as a generic fee. Its payment recognizes insurance expense.
4. This applies only to **componentized** schedules. Total-only schedules keep aggregate-only allocation (FIN-MVP V1.4), with no insurance component.
5. Everything else in ADR-054 is unchanged: partial payments, purity, and no mutation.

## Tests (when implementation is authorized)

- A payment smaller than fee + insurance settles fees first, then insurance, and leaves interest and principal untouched.
- The result exposes separate fee and insurance amounts.
- Schedules without insurance produce results identical to the current ADR-054 tests.
