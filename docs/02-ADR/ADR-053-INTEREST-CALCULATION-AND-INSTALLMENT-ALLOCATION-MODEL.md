# ADR-053 — Interest Calculation and Installment Allocation Model

**Status:** Accepted — Canonical Interest Calculation Policy
**Decision date:** 2026-09-27; canonical consolidation recorded 2026-11-18
**Consolidates:** Accepted short policy plus compatible calculation details from the two implementation-stage long copies
**Related:** ADR-046, ADR-052, ADR-054, ADR-055, ADR-069, ADR-070, ADR-081

## 1. Decision

Financing interest and amortization are calculated by pure deterministic domain calculators. The calculators produce expected contractual installment components and do not mutate financial truth.

The MVP supports only a fixed annual rate and fixed-rate level-payment amortization. Variable/market-linked rates and other rate conventions require a separate accepted policy.

## 2. Rate model

The calculation input explicitly identifies:

- `ratePercent`: exact decimal percentage input (for example, `12` means 12%, not `0.12`);
- `rateType`: `fixed` in the MVP;
- `ratePeriod`: `annual` in the MVP;
- `periodsPerYear`: explicit contractual periodicity used to derive the periodic rate;
- `roundingScale`: monetary rounding precision;
- `roundingMode`: explicit deterministic rounding mode;
- optional effective dates reserved for future policy expansion; they do not activate variable rates.

The application must not infer periodicity, rate convention, or interest basis from the installment total, UI defaults, or an assumed bank convention.

## 3. Periodic interest

For the accepted fixed annual rate model:

```text
annualRate = ratePercent / 100
periodicRate = annualRate / periodsPerYear
periodInterest = openingPrincipal × periodicRate
```

Interest is calculated from the opening principal for the scheduled period and rounded only at the explicit monetary rounding boundary.

## 4. Level-payment amortization

The MVP uses fixed-rate level-payment amortization.

For principal `P`, periodic rate `r`, and installment count `n`:

```text
if r = 0:
    levelPayment = P / n
else:
    levelPayment = P × r / (1 - (1 + r)^(-n))
```

For each non-final period:

```text
interestComponent = round(openingPrincipal × r)
principalComponent = roundedLevelPayment - interestComponent
closingPrincipal = openingPrincipal - principalComponent
```

The final installment reconciles to the exact remaining opening principal:

```text
finalPrincipalComponent = remainingOpeningPrincipal
finalPayment = finalPrincipalComponent + finalPeriodInterest
finalClosingPrincipal = 0
```

The deterministic final reconciliation must not rewrite earlier installment rows.

## 5. Exact arithmetic and rounding

The calculation path uses exact decimal/rational arithmetic. Binary floating-point values are not a source of financial calculation.

The policy must apply one explicit rounding scale and mode consistently. The implementation must preserve the distinction between calculation precision and the monetary precision at which a scheduled component is represented.

The required reconciliation invariants are:

```text
sum(principal components) = contract principal
```

```text
installment amount = principal + interest + applicable scheduled fees
```

```text
final closing principal = 0
```

No unexplained residual principal may remain. A rounding residual must be resolved by the deterministic final-installment rule, not silently discarded.

## 6. Componentized vs total-only schedules

When a lender/provider supplies a confirmed principal/interest/fee breakdown, preserve that contractual breakdown; do not recalculate it merely because Wafferly has a calculator.

When all required contractual inputs are available and the plan is explicitly eligible for this ADR's fixed annual-rate method, Wafferly may calculate the expected principal and interest components.

When only installment totals are known and no reliable component breakdown or eligible calculation inputs exist, preserve the confirmed total-only installment amount. Do not fabricate principal, interest, or fee values. Such a schedule is not eligible for component-level allocation until a reliable breakdown exists; aggregate installment payment tracking is governed by ADR-055.

Fees are not calculated by this ADR. Applicable fee amounts are supplied by the financing agreement/provider schedule or a separately approved assessment policy.

## 7. Expected interest vs financial truth

The amortization schedule is expected contractual repayment composition, not a second financial ledger.

```text
Calculated Interest ≠ Paid Interest
Installment Schedule ≠ Financial Balance
Contract Projection ≠ Historical Financial Truth
```

Future calculated interest is not automatically an immediate liability posting. Actual recognition in a Credit Card statement follows ADR-069 and the statement lifecycle policy. Actual money movement remains within the Financial Operation Engine.

The calculators must not mutate Account, Transaction, Journal, Ledger, Balance, Statement, or Financial Operation state.

## 8. Payment, partial payment, and schedule immutability

A partial or full payment changes effective settlement progress through payment allocations; it does not silently rewrite the original contractual schedule, due dates, rate, or historical interest calculation.

Payment allocation order is owned by ADR-054 and ADR-055. Early principal prepayment, early-settlement economics, interest rebates, and future schedule recalculation are outside this ADR and require separate policy approval.

## 9. Statement relationship

For Credit Cards, ADR-069 determines when an installment's scheduled principal, interest, and applicable scheduled fees are eligible to contribute to a statement cycle.

Statement inclusion does not recalculate interest, does not mean the installment has been paid, and must not double-count the originating financed charge.

## 10. Determinism and identity

Given the same principal, installment count, rate model, rounding policy, and schedule inputs, the calculator must return the same component rows.

Calculation is pure. Schedule persistence/generation is a separate operation and must use stable identities and duplicate prevention. Recalculation must not create financial transactions.

## 11. Non-goals

This ADR does not define:

- variable/market-linked rates;
- APR or legal/regulatory disclosure;
- daily accrual or alternative interest bases;
- late-payment interest, penalty fees, grace periods, or minimum payment;
- fee assessment;
- statement closing rules;
- payment allocation order;
- early-settlement/prepayment economics;
- refinancing/restructuring;
- tax treatment or FX conversion.

## 12. Required verification

- zero-interest principal division and deterministic final remainder;
- fixed annual rate with explicit `periodsPerYear`;
- exact-decimal/rational arithmetic without binary floating-point calculation;
- explicit rounding scale/mode;
- deterministic level payment;
- total principal components equal contract principal;
- final installment closes principal exactly to zero;
- component sum reconciles to installment total when fees are applicable;
- provider-supplied breakdown is preserved;
- total-only schedule does not fabricate components;
- calculation does not mutate financial truth;
- identical inputs produce identical schedule rows;
- partial payment does not rewrite original schedule or calculated interest.

**Verification status:** The source archive contains calculator and test files, but no tests were executed as part of this documentation review.
