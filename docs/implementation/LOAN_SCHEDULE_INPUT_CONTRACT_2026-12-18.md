# Loan Schedule Input Contract — V1

**Status:** Proposed
**Date:** 2026-12-18
**Closes:** Decision Package gap I.6 (loan schedule inputs: frequency, number of installments, first due date, and how the term maps to `periodsPerYear`).
**Related:** ADR-053 + Addendum 01 (reducing / flat), ADR-054 + Addendum 01, FIN-MVP V1.4 + Amendment 01, `FINANCING_FEE_AND_INSURANCE_CONTRACT_2026-12-17.md`, owner loan-screen decisions (2026-12-17)
**Code checked:** `origin/feature/drift-cutover`, `lib/financing/domain/financing_rate_model.dart`, `financing_amortization.dart`, `financing_schedule_generator.dart`.
**Scope:** inputs and validation for a **Wafferly-calculated** schedule (the loan screen's auto-calculate tab). The manual tab (total-only) is covered at the end. This document changes no code and no schema.

## 1. Findings in the current code

| # | Finding | Risk |
|---|---|---|
| F1 | `paymentFrequency` (a free string) and `periodsPerYear` (an int on the rate model) are passed separately. Nothing checks they agree. | Monthly due dates with interest calculated as quarterly, or the reverse. Wrong interest with no error. |
| F2 | Supported frequencies: oneTime, daily, weekly, monthly, yearly. **No quarterly or semi-annual.** | Common Egyptian loan frequencies cannot be generated. |
| F3 | Due dates are `DateTime` with time of day copied from the first due date. | Time zone and DST drift; a due "date" is a calendar date. |
| F4 | Month stepping keeps end-of-month (31 Jan → 28/29 Feb → 31 Mar). Year stepping clamps 29 Feb → 28 Feb. | Correct; keep and test. |
| F5 | The generator copies `fees` onto every row (already recorded in the fee contract). It has no production caller. | Already covered by the fee contract. |
| F6 | No input for a term in years or months; only `installmentCount`. | The screen must convert; the rule is not written down. |

## 2. Inputs (calculated tab)

| Input | Type | Rule |
|---|---|---|
| Principal | Money, Book currency | > 0; currency precision; excess precision rejected (D-precision rule). |
| Annual rate | Decimal string, percent | ≥ 0; `annualRate = ratePercent / 100` (ADR-053 Add. 01). 0% allowed (interest-free plan). |
| Calculation method | `reducingBalance` / `flat` | Explicit. "Don't know" → manual tab. |
| Payment frequency | enum `monthly`, `quarterly`, `semiAnnual`, `annual` | Required. No free string. |
| Number of installments **or** term | int, or years + months | See §3. Exactly one is entered; the other is derived. |
| First due date | Calendar date (no time) | Required, explicit (§4). |
| Disbursement date | Calendar date | Required. First due date must be after it. |
| Rounding | scale = currency minor units, `halfUp` | Fixed per currency in V1; not user-editable. |
| Charges | per fee contract | Charge type × timing, unchanged. |

`periodsPerYear` is **never an input**. It is derived from the frequency:

| Frequency | periodsPerYear | Months per period |
|---|---|---|
| monthly | 12 | 1 |
| quarterly | 4 | 3 |
| semiAnnual | 2 | 6 |
| annual | 1 | 12 |

Daily, weekly and one-time are **not** available for calculated loans in V1 (their period-per-year basis is bank-specific: 365 vs 360, 52 vs 52.14). They remain available for manual (total-only) plans.

## 3. Term ↔ number of installments

- If the user enters the **number of installments** n: term in months = n × months per period. Shown for confirmation.
- If the user enters a **term** in years and/or months: termMonths = years × 12 + months; n = termMonths / months per period. **n must be a whole number.** Otherwise the input is rejected with "this term doesn't divide into equal [quarterly] installments; enter the number of installments" (no rounding of n).
- n ≥ 1 and n ≤ 600 (50 years monthly). Above that is rejected as an input error.
- Flat method: termYears = n / periodsPerYear, exact rational (ADR-053 Add. 01). Unchanged.

## 4. First due date and dates

1. The first due date is **always explicit**. The screen pre-fills "disbursement date + one period" and the user confirms or changes it.
2. Later due dates step from the first due date by the period length: month-based stepping with the end-of-month rule (F4): if the first due date is the last day of its month, every due date is the last day of its month; otherwise the same day number, clamped to the month's last day.
3. Dates are calendar dates in the Book's time zone. No time of day is stored or copied (F3).
4. **Irregular first period.** If the gap between disbursement and first due date is not exactly one period (for example a grace month), V1 still calculates every period as a regular period. The result is labelled `wafferlyCalculated`. The owner's check "is this your bank installment?" (2026-12-17) catches a mismatch; on "no", the plan moves to the manual tab (total-only). Wafferly does not calculate odd-period or grace interest in V1.
5. Due dates on weekends or holidays are not shifted in V1. The bank's statement is the source of truth for actual dates; the user can edit a date on the manual tab.

## 5. Validation summary (reject)

- frequency missing or not one of the four;
- `periodsPerYear` supplied separately, or not equal to the frequency's value (closes F1);
- both or neither of n and term given; non-whole n from a term; n < 1 or > 600;
- first due date missing, or not after the disbursement date;
- principal ≤ 0, rate < 0, or excess precision;
- method missing (must be reducingBalance or flat; "don't know" goes to manual).

## 6. Manual tab (total-only)

Inputs: installment amount (or list of amounts), frequency (any of the four, plus weekly), n, first due date. No rate, no method, no split. Rows are `totalOnly` (FIN-MVP). The user may edit individual dates and amounts before saving. Total = Σ amounts is shown; Wafferly shows no interest figure.

## 7. Required code changes (when implementation is allowed)

1. Replace the `paymentFrequency` string with an enum including `quarterly` and `semiAnnual`; derive `periodsPerYear` from it, or assert equality (F1, F2).
2. Use a calendar-date type for due dates (F3).
3. Keep end-of-month stepping; add tests (F4).
4. Add term → n conversion with the whole-number rule (F6).
5. Fee handling per the fee contract (F5).

## 8. Tests

1. Monthly, 60 installments from "5 years": n = 60, periodsPerYear 12.
2. Quarterly, "5 years": n = 20, periodsPerYear 4, due dates every 3 months.
3. Quarterly, "10 months": rejected (not whole).
4. periodsPerYear 4 with monthly frequency: rejected.
5. First due date 31 Jan monthly: 28/29 Feb, 31 Mar, 30 Apr.
6. First due date 30 Jan monthly: 28/29 Feb, 30 Mar.
7. Annual from 29 Feb 2028: 28 Feb 2029.
8. Irregular first period: schedule labelled `wafferlyCalculated`; answering "no" moves the plan to total-only.
9. 0% rate: equal principal installments, last row reconciles.
10. First due date on or before disbursement date: rejected.
