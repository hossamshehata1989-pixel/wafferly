# Financing MVP Scope — Amendment 02: Refund-Caused Provider-Entered Schedule Revision

**Status:** Accepted by the owner on 2026-12-18 12:35 Cairo, after ChatGPT's final review. Accepting this document does not authorize code or schema changes; the migration and implementation gates still apply. Previous status: Proposed
**Date:** 2026-12-18
**Amends:** `FINANCING_MVP_SCOPE_V1_4-APPROVED.md` (in the ChatGPT project library, not in the repository), §3 deferred items.
**Owner decision (Hossam, 2026-12-18):** support provider plan changes after a merchant refund in V1, by manual entry.
**Depends on:** `docs/02-ADR/ADR-058-ADDENDUM-01-REFUND-CAUSED-PROVIDER-ENTERED-REVISION-2026-12-18.md`, `CREDIT_CARD_REFUND_POLICY_2026-12-18.md` (rev 4)

This amendment changes product scope only. It does not authorize code or schema changes by itself.

## 1. §3 — add a narrow V1 exception

> **Included in V1:** refund-caused, provider-entered schedule revisions (ADR-058 Addendum 01). After a merchant refund of a financed card or BNPL purchase, the user may enter the provider's revised future installments manually. Wafferly does not calculate or infer principal, interest, fees or installment amounts. Rows are `providerConfirmed` or `totalOnly`, never `wafferlyCalculated`. The revision changes future contractual expectations only and never reduces the liability.

## 2. §3 — what stays deferred

Unchanged: general rescheduling and restructuring not caused by a refund (term extensions, due-date moves, rate changes, fee capitalization, overdue roll-in), contract replacement, early settlement, and automatic migration of provider plan rescheduling.
