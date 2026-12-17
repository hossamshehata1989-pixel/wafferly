# Financing MVP Scope — Amendment 01: Flat Rate and Component Source

**Status:** Accepted by the owner on 2026-12-18, after the ChatGPT technical review. Accepting this document does not authorize code or schema changes; the migration and implementation gates still apply.
**Date:** 2026-12-17
**Amends:** `FINANCING_MVP_SCOPE_V1_4-APPROVED.md`, the current approved scope, which supersedes V1.3. That file is in the ChatGPT project library, not in the repository. Section numbers below follow V1.3 and must be mapped to the matching V1.4 sections when the amendment is applied.
**Change boundary:** this amendment changes only the calculation-method rule and adds the component-source rule. All other V1.4 boundaries and implementation gates stay as they are: componentized vs total-only, aggregate-only allocation for total-only, and early-settlement deferral.
**Depends on:** `docs/02-ADR/ADR-053-ADDENDUM-01-FLAT-RATE-CALCULATION-METHOD-2026-12-17.md`

This amendment changes product scope only. It does not authorize code or schema changes by itself.

## 1. §2.1 — replace the calculation bullet

**Current text (summary):** a Wafferly amortization calculation is allowed only for the accepted ADR-053 MVP method (fixed annual rate, explicit `periodsPerYear`, level-payment amortization).

**New text:**

> A Wafferly calculation is allowed only for an explicitly selected `InterestCalculationMethod`:
> - `reducingBalance`: ADR-053 level-payment amortization, unchanged;
> - `flat`: ADR-053 Addendum 01 straight-line flat calculation.
>
> Both require explicit principal, annual rate, installment count, `periodsPerYear` from the payment frequency, first due date and rounding policy. Do not infer the method, periodicity, interest basis or components from the installment total, the lender or UI assumptions. If the user does not know the method, the plan is entered as a manual installment and tracked as total only.

## 2. §2.1 — add a component-source rule

> Every schedule records whether its principal/interest split is `providerConfirmed`, `wafferlyCalculated` or `totalOnly`. A user's confirmation that the calculated installment matches the lender's installment confirms the total only. The split remains `wafferlyCalculated` and is labelled that way in the UI.

## 3. §3 — early settlement stays deferred

No change. Early principal prepayment and early-settlement economics stay out of the MVP for **both** methods. There is no V1 shortcut where the user types the lender's settlement figure.

## 4. Fees (cross-reference)

Fee and insurance timing is handled by a separate document (Debt Engine Owner Decision Package D2, the fee contract). §2.4 still applies: only fees with an explicit contractual or assessment basis are tracked, and none are counted twice.

## 5. Acceptance checklist additions

- [ ] A flat-rate plan produces the ADR-053 Addendum 01 worked example exactly.
- [ ] Reducing-balance results are unchanged for every existing test.
- [ ] "Don't know" produces a total-only plan with no stored components.
- [ ] A calculated split confirmed by the user is labelled "calculated by Wafferly".
- [ ] No early-settlement calculation or entry is offered.
