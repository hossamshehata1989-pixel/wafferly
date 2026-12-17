# ADR-053 Addendum 01 — Interest Calculation Method: Flat Rate

**Status:** Accepted by the owner on 2026-12-18, after the ChatGPT technical review. Accepting this document does not authorize code or schema changes; the migration and implementation gates still apply.
**Date:** 2026-12-17
**Amends:** ADR-053 (Accepted, 2026-09-27)
**Related:** ADR-046 (due dates), ADR-052, ADR-054 (allocation order), ADR-056 (early settlement, not Accepted), `FINANCING_MVP_SCOPE_V1_4-APPROVED.md`, `FINANCING_MVP_SCOPE_AMENDMENT_01_FLAT_RATE_2026-12-17.md`, `DEBT_ENGINE_OWNER_DECISION_PACKAGE_2026-12-17.md`

## Context

ADR-053 defines one calculation: a fixed annual rate, a periodic rate of `annualRate / periodsPerYear`, interest on the opening principal, and level-payment amortization. This is the **reducing-balance** method.

Many Egyptian lenders quote personal and car loans at a **flat** rate, where interest is charged on the original principal for the whole term. The same 12% gives a very different installment under each method. For example, EGP 200,000 over 36 monthly installments gives:

| Method | Installment |
|---|---|
| Reducing balance (current ADR-053) | about EGP 6,643 |
| Flat | about EGP 7,556 |

If a user enters a flat-quoted rate and Wafferly applies the reducing method, the schedule is wrong by about EGP 900 a month.

In the current model, `FinancingRateType.fixed` means the rate does not change over the contract. It does **not** say how interest is calculated. The two concepts must stay separate.

## Decision

### 1. New contract term: `InterestCalculationMethod`

```text
InterestCalculationMethod { reducingBalance, flat }
```

- The method is an explicit contract input, chosen by the user in the loan screen ("reducing", "flat" or "don't know").
- "Don't know" selects **no** method. The contract goes to manual-installment entry and is tracked as total only (FIN-MVP §2.1, owner decision A4).
- `reducingBalance` is exactly the existing ADR-053 calculation. Its behaviour and tests do not change.
- The method is independent of `FinancingRateType` (fixed or variable) and `FinancingRatePeriod` (annual). A contract has all three.
- The method is never inferred from the installment amount, the lender name, or UI assumptions.

### 2. Required inputs (both methods)

All of these must be explicit. None is inferred:

- principal (positive, exact decimal);
- annual rate percentage (zero or positive, exact decimal);
- `installmentCount` (positive integer);
- `periodsPerYear`, taken from the explicit payment frequency (monthly = 12, quarterly = 4, weekly = 52, and so on);
- rounding scale and rounding mode;
- first due date. Later due dates follow ADR-046.

### 3. Flat calculation

All intermediate values use the existing exact rational arithmetic. No binary floating point is used.

```text
annualRate       = ratePercent / 100                          (input 12 means 12% = 0.12)
termYears        = installmentCount / periodsPerYear          (exact rational)
totalInterest    = round( principal × annualRate × termYears )
interestPerRow   = round( totalInterest / installmentCount )
principalPerRow  = round( principal / installmentCount )
payment          = principalPerRow + interestPerRow
```

- `round` uses the contract's rounding scale and mode.
- **Final installment reconciliation:** the last row takes `principal − sum(previous principal components)` and `totalInterest − sum(previous interest components)`. The principal sum then equals the contract principal exactly, and the interest sum equals `totalInterest` exactly.
- **Zero rate:** `totalInterest = 0`. The result is the same equal-principal schedule as the zero-rate reducing case.
- **Interest per row is straight-line** (equal each period). Wafferly does not use the "rule of 78" or any other front-loaded split in V1.
- **Rounding per component:** `totalInterest`, `interestPerRow` and `principalPerRow` are each rounded separately with the contract policy. The final row absorbs **both** remainders, interest and principal, independently.
- **`termYears` is a regular-period-count convention**, not an actual-day-count. It does not model stub or irregular first periods.
- **Periods:** flat interest does not depend on period length, so a short or long first period does not change any installment. Both methods assume regular periods for the calculation. Irregular-period interest stays out of scope, as it was already in ADR-053.

Worked example: EGP 200,000, 12%, 36 monthly installments, scale 2, half-up rounding.

| Value | Result |
|---|---|
| termYears | 3 |
| totalInterest | 72,000.00 |
| interestPerRow | 2,000.00 |
| principalPerRow | 5,555.56 |
| Installments 1–35 | 7,555.56 (principal 5,555.56 + interest 2,000.00) |
| Installment 36 | 7,555.40 (principal 5,555.40 + interest 2,000.00) |
| Principal total | 200,000.00 |
| Interest total | 72,000.00 |

### 4. Schedule rows

Flat rows use the same `FinancingAmortizationRow` shape:

- `openingPrincipal`: the principal still unpaid before this row (principal minus earlier principal components);
- `interest`, `principal`, `payment`;
- `closingPrincipal`.

`openingPrincipal` is a tracking figure only. Under flat, interest is **not** derived from it.

### 5. Where the split comes from

Every schedule records where its principal/interest split came from:

```text
ComponentSource { providerConfirmed, wafferlyCalculated, totalOnly }
```

- `providerConfirmed`: the lender's own breakdown, entered or imported by the user.
- `wafferlyCalculated`: calculated by Wafferly using either method. When the user answers "yes, this is my bank's installment" (A4), that confirms the **installment total** only. The split stays `wafferlyCalculated` and is shown with that label. It is never presented as the bank's breakdown.
- `totalOnly`: manual installment with no reliable split. No principal/interest components are stored or invented.

### 6. Allocation and payments

Unchanged. ADR-054 `Fees → Interest → Principal` applies to both methods. A payment never recalculates contractual interest.

### 7. Early settlement

**Out of V1 for every method** (FIN-MVP V1.4; ADR-056 is not Accepted). Wafferly does not calculate early-settlement amounts, rebates of future interest, or flat-to-reducing conversions. It also does not offer a "type the bank's figure" shortcut in V1. Any later support needs its own approved policy covering the actual payment, schedule cancellation or supersession, and the contract transition.

### 8. Invariants (in addition to ADR-053)

- The calculation method is explicit and stored with the contract's interest terms. The physical column is decided at the governed schema gate.
- Same inputs, same method, same rounding: identical schedule.
- `sum(principal) = contract principal` and `sum(interest) = totalInterest` (flat) exactly.
- Calculators stay pure. They mutate no Account, Transaction, Ledger or Balance.
- The reducing-balance results for existing inputs are byte-for-byte unchanged.

## Implementation boundary (when implementation is authorized)

- Add `InterestCalculationMethod` beside `FinancingRateModel`. Do not reuse `FinancingRateType`.
- Add a pure flat calculator. `FinancingAmortizationCalculator` dispatches by method, and the existing reducing path is untouched.
- Add `ComponentSource` to the schedule or contract metadata.
- Required tests:
  - the worked example above;
  - zero rate;
  - a single installment;
  - non-monthly `periodsPerYear` (quarterly, weekly);
  - rounding with both half-up and down;
  - sum reconciliation for principal and interest;
  - determinism;
  - unchanged results for every existing reducing-balance test.

## Rejected alternatives

- **Reuse `FinancingRateType` for flat.** That type says whether the rate can change, not how interest is calculated. Mixing them would block a future variable flat rate and is ambiguous.
- **Convert a flat rate to an equivalent reducing rate and reuse the amortization calculator.** The interest split per row would differ from the flat contract, and the conversion adds an extra rounding source.
- **Front-loaded (rule of 78) interest split.** Lenders differ and it cannot be verified from user inputs. Straight-line is predictable and is labelled as Wafferly-calculated.
