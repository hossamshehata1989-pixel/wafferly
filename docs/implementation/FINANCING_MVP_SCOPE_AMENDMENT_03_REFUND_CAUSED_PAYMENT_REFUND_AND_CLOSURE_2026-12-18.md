# Financing MVP Scope — Amendment 03: Refund-Caused Payment Refund and Contract Closure

**Status:** Accepted by the owner on 2026-12-18 12:35 Cairo, after ChatGPT's final review. Accepting this document does not authorize code or schema changes; the migration and implementation gates still apply. Previous status: Proposed. Scope direction chosen by the owner 2026-12-18 (financial truth: a real money movement must always be recordable); awaiting formal acceptance of the text.
**Date:** 2026-12-18
**Amends:** `FINANCING_MVP_SCOPE_V1_4-APPROVED.md` (ChatGPT project library), §3 (financing-payment reversal/refund deferred) and §4 (settlement/closure transitions deferred).
**Depends on:** ADR-061, ADR-063, ADR-058 Addendum 01, FIN-MVP Amendment 02, `CREDIT_CARD_REFUND_POLICY_2026-12-18.md` (rev 5)

This amendment changes product scope only. It does not authorize code or schema changes by itself.

## 1. Why

When a user returns a financed purchase (for example to valU), the provider often returns installments already paid and closes the plan. Without this amendment the user cannot record the returned installments, and the plan cannot be closed, even though the debt is gone.

## 2. Narrow V1 inclusions

> **(a) Refund-caused financing-payment refund (ADR-063).** When a merchant refund of a financed card or BNPL purchase causes the provider to return installments already paid, the user may record that return as an ADR-063 compensating operation: Dr receiving account (only once the money is received) / Cr the financing liability, with compensating allocation events. Original payments are never edited. No purchase-category effect. It must reference the causing merchant refund.
>
> **(b) Refund-caused closure (ADR-061).** When the recorded refund events reduce the contract's liability to zero and the provider confirms the plan is ended, the contract transitions under ADR-061: cancellation if not yet activated, termination with an explicit effective date if active. Settled rows stay. A refund received only in cash while the liability remains never closes the plan.

## 3. Still deferred

General payment reversal/refund not caused by a merchant refund (bounced payments, overpayment returns, disputes), closure for any other reason (early settlement, write-off), and all items already deferred by V1.4 and Amendment 02.

## 4. If the owner does not approve

Both paths stay future scope. In V1, a full refund that clears the liability is followed by a refund-caused revision with an empty future schedule (ADR-058 Addendum 01), and formal closure waits for a later release. Returned installments cannot be recorded in V1.
