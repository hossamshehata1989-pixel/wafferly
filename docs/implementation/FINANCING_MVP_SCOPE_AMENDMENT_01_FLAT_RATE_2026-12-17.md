# Financing MVP Scope — Amendment 01: Flat Rate and Component Source

**Status:** Proposed. The owner approved the direction on 2026-12-17 (Debt Engine Owner Decision Package, A3, A4 and D1). This text still needs review.
**Date:** 2026-12-17
**Amends:** `FINANCING_MVP_SCOPE_V1_3-APPROVED.md` (approved product scope, 2026-11-18). That file is in project files, not in the repository.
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
