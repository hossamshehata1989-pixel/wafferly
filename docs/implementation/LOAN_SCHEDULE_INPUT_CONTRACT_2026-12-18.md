# Loan Schedule Input Contract — V1

**Status:** Accepted by the owner on 2026-12-18 14:38 Cairo (rev 4), after ChatGPT's review. All nine [New] rules in §13 are approved. Design decision only: no Hive/Drift change or code before migration gates A, B and C close. Each rule is labelled **[Existing]** (already accepted elsewhere, cited) or **[New]** (needs owner approval in this document).
**Date:** 2026-12-18
**Revision history:** rev 1 at 9575b63. Rev 2 applies ChatGPT's library status report (2026-12-18): rules labelled existing vs new; weekly reconciled with ADR-053 Addendum 01; term defined as an input convenience; EOM extended explicitly to multi-month frequencies; day-count exclusion stated; n ≤ 600 cap removed.
Rev 3 applies ChatGPT's review of rev 2: Disbursement Date naming and meaning; calculated due dates editable without losing the calculated split; DUE/OVERDUE tied to the confirmed contractual date; rounding boundaries; technical bound on n; §13 lists every [New] rule in one approval scope.
Rev 4 applies ChatGPT's review of rev 3 (1f4afb2): when a due date becomes confirmed (§5.7); Disbursement Date wording in §10; §11 and §12 completed. Cross-checked against the library copies of ADR-052 (accepted 2026-11-18), ADR-084 (updated 2026-11-17) and FIN-MVP V1.4 received 2026-12-18 (project files `debt-engine/chatgpt-library-2026-12-18/`).
**Closes (once accepted):** Decision Package gap I.6.
**Related:** ADR-046 (monthly due-date rollover), ADR-052 (financing contract model; canonical version in the ChatGPT library), ADR-053 + Addendum 01, ADR-054 + Addendum 01, FIN-MVP V1.4 + Amendment 01, `FINANCING_FEE_AND_INSURANCE_CONTRACT_2026-12-17.md`, Decision Package A2–A4
**Code checked:** `origin/feature/drift-cutover` `lib/financing/domain/` (rate model, amortization, schedule generator); Hive models `lib/models/financing/` (contract, schedule, installment).
**Scope:** inputs and validation for a **Wafferly-calculated** schedule (auto-calculate tab) and the manual tab. No code or schema change.

## 1. Findings in the current code

| # | Finding | Risk |
|---|---|---|
| F1 | `paymentFrequency` (free string) and `periodsPerYear` (int on the rate model) are passed separately; nothing checks they agree. | Dates monthly, interest quarterly, or the reverse. Wrong interest, no error. |
| F2 | Generator frequencies: oneTime, daily, weekly, monthly, yearly. No quarterly or semi-annual. | Common Egyptian loan frequencies cannot be generated. |
| F3 | Due dates are `DateTime`, time of day copied from the first due date. | Time zone / DST drift; a due date is a calendar date. |
| F4 | Month stepping keeps end-of-month; year stepping clamps 29 Feb → 28 Feb. | Correct; keep and test. |
| F5 | Generator copies `fees` onto every row; no production caller. | Covered by the fee contract. |
| F6 | Only `installmentCount`; no term-in-years input. Hive `FinancingContract` has `effectiveDate`, no disbursement date. | Conversion and date rules are not written down. |

## 2. Inputs (calculated tab)

| Input | Rule | Label |
|---|---|---|
| Principal | > 0, Book currency, currency precision; excess precision rejected | [Existing] FIN-MVP V1.4 |
| Annual rate | ≥ 0; `annualRate = ratePercent / 100` | [Existing] ADR-053 Add. 01 |
| Calculation method | `reducingBalance` / `flat`; "don't know" → manual tab | [Existing] A3, ADR-053 Add. 01 |
| Payment frequency | enum, §3; no free string | Enum [New]; principle [Existing] ADR-053 Add. 01 |
| Number of installments or term | §4 | [New] conversion; `installmentCount` [Existing] ADR-052 |
| First due date | Required, explicit, §5 | [Existing] ADR-052, ADR-053 |
| Disbursement Date | §5 | [New] |
| Rounding | §6 | Principle [Existing]; default [New] |
| Charges | Fee contract, unchanged | [Existing] |

## 3. Frequency and `periodsPerYear`

`periodsPerYear` is **never a separate input**; it is derived from the frequency ([Existing] principle, ADR-053 Add. 01: "taken from the explicit payment frequency"). A supplied value that differs is rejected (closes F1).

| Frequency | periodsPerYear | Date step | Label |
|---|---|---|---|
| monthly | 12 | 1 month | [Existing] ADR-053 Add. 01 |
| quarterly | 4 | 3 months | [Existing] ADR-053 Add. 01 |
| semiAnnual | 2 | 6 months | [New] mapping |
| annual | 1 | 12 months | [New] mapping |
| weekly | 52 | 7 days | [Existing] ADR-053 Add. 01 |

- **Weekly** is kept for calculated schedules as ADR-053 Addendum 01 states (rev 1 had excluded it; that conflicted with the accepted addendum). It means exactly 52 equal periods per year. Interest is per period (annualRate / 52), not daily accrual.
- **Day-count conventions (30/360, ACT/360, ACT/365, ACT/ACT) are unsupported in V1 and never inferred.** [Existing] ADR-053 excludes daily accrual and alternative interest bases. If a lender uses one, the calculated installment will differ; the bank check (§7) routes the plan to the manual tab.
- **Daily and one-time** are not offered for loans (calculated or manual). [New] Reason: daily needs a day-count basis (excluded above), and a single-payment "loan" is a Personal Debt or temporary debt, not an installment plan. The generator's legacy values stay in code only for existing data.

## 4. Term and number of installments [New]

- `installmentCount` is the **persisted** contract field (ADR-052). The term in years/months is an **input convenience only** and is not stored as an authority.
- User enters n: term shown for confirmation = n periods.
- User enters years and/or months (monthly, quarterly, semi-annual, annual only): termMonths = years × 12 + months; n = termMonths / months per period. **n must be whole**; otherwise rejected: "this term doesn't split into equal installments; enter the number of installments". No rounding of n.
- Weekly: the user enters n directly (no year/month conversion, because 52 weeks ≠ 12 months exactly).
- n ≥ 1. No product/contract cap (rev 1's 600 had no approved basis). Implementation **must** add a technical safety bound on n (to protect generation and storage), with its reason documented in code; it is not a contractual rule.

## 5. Dates

1. First due date is always explicit. [Existing]
2. **Disbursement Date** [New] (UI: "تاريخ صرف القرض"): optional. Its only roles are to pre-fill first due date = disbursement date + one period (the user confirms or changes it) and to check that the first due date is after it. It does **not** by itself set the date of financial recognition, and it is **not** assumed equal to the Hive `effectiveDate` (contract effective date); any mapping needs an explicit migration decision. An old loan with an unknown disbursement date needs only the contractual first due date.
3. **Monthly stepping** follows ADR-046 [Existing]: keep the original day-of-month anchor; an end-of-month anchor stays end-of-month; otherwise clamp to the month's last day.
4. **Quarterly, semi-annual, annual** [New extension]: step by 3, 6 or 12 months from the **original first due date** (not from the previous clamped date), applying the same ADR-046 anchor rule. Example: first due 31 Jan quarterly → 30 Apr, 31 Jul, 31 Oct. First due 29 Feb 2028 annual → 28 Feb 2029, 28 Feb 2030, 29 Feb 2032.
5. Weekly: +7 days from the first due date.
6. Dates are calendar dates in the Book time zone, no time of day (closes F3).
7. **Weekends and holidays: no automatic shifting in V1** [New]. Wafferly never invents a replacement date.
   - The user can **edit the due date of any calculated row** (for example the bank moved it because of a holiday). Editing a date keeps the row's principal/interest split and its `ComponentSource` (`wafferlyCalculated`); the schedule is **not** converted to `totalOnly`. The edited date is marked as user/provider-entered.
   - Before the schedule is saved, a date edit only changes that row. Interest is not recalculated for the changed day count (regular periods, §3).
   - **When a date becomes confirmed:** a calculated or edited due date becomes the confirmed contractual due date only when the user reviews the schedule and confirms saving it. Before that, no DUE / OVERDUE state and no reminder is produced from it.
   - DUE / OVERDUE status follows the confirmed contractual due date (as calculated, or as edited by the user) and the remaining unpaid amount, never a date the app guessed (FIN-MVP V1.4 separates due date from payment status). A calculated date falling on a holiday does not by itself make an installment overdue in reminders or Safe to Spend until that confirmed date has passed.
8. **Irregular first period / grace** [Existing exclusion: FIN-MVP V1.4, ADR-053 Add. 01]: Wafferly calculates regular periods only. If the start-to-first-due gap is not one period, the result screen says **"estimate based on regular periods"**. The bank check (§7) applies.

## 6. Rounding

- [Existing] exact decimal arithmetic, explicit rounding scale and mode, last row reconciles (ADR-053, FIN-MVP V1.4).
- [New] V1 default: scale = **the currency's own minor units** (EGP 2; not assumed 2 for every currency), mode = `halfUp`, fixed per currency, not user-editable. The code also supports `down` and `up`; they stay unused in V1 product flows.
- Intermediate arithmetic stays exact decimal / rational, never `double`. Rounding happens only at the defined money boundaries (each row's interest and payment), not at every intermediate step.
- The last installment absorbs rounding differences: Σ principal = loan principal exactly, closing balance = 0.

## 7. Bank check and component source [Existing]

After calculation the app asks "is this your bank's installment?" (A4).
- **Yes:** keep the calculated schedule. The split stays `wafferlyCalculated` and is labelled as calculated by Wafferly (FIN-MVP Amendment 01). "Yes" confirms the total only.
- **No:** manual tab; the user enters the real installment; rows are `totalOnly`.

## 8. Zero-rate loans [Existing]

ADR-053 and ADR-053 Addendum 01 already define it: equal principal per installment, zero interest, last row reconciles. No new rule.

## 9. Manual tab (total-only)

Inputs: installment amount (or list), frequency (any in §3), n, first due date. No rate, method or split. Rows `totalOnly` [Existing FIN-MVP]. The user may edit individual dates and amounts before saving [New: editable rows].

## 10. Validation summary (reject)

Frequency missing or outside §3; `periodsPerYear` supplied and different from the frequency; both or neither of n and term; non-whole n from a term; term in years for weekly; n < 1; missing first due date; first due date not after the optional Disbursement Date (when provided); n above the technical safety bound (rejected before generation, never truncated); principal ≤ 0; rate < 0; excess precision; method missing on the calculated tab.

## 11. Required code changes (when implementation is allowed)

1. Frequency enum incl. quarterly, semiAnnual; derive or assert `periodsPerYear` (F1, F2).
2. Calendar-date type for due dates (F3).
3. Month stepping from the original anchor for 1/3/6/12-month steps; tests (F4).
4. Term → n conversion (F6).
5. Fee handling per fee contract (F5).
6. Persist per-row due-date edits with their entry source (user/provider-entered), keeping the row's principal/interest split and `ComponentSource` unchanged (§5.7).
7. Persist manual-tab row edits (dates and amounts) as entered (§9).
8. Enforce the technical safety bound on n before schedule generation, with a documented reason (§4).
9. Schedule rows reuse the Commitment / ScheduleRule / ScheduleOccurrence infrastructure where it fits; no parallel scheduling engine (ADR-052 §5).

## 12. Tests

1. Monthly "5 years" → n = 60, periodsPerYear 12.
2. Quarterly "5 years" → n = 20; dates every 3 months.
3. Quarterly "10 months" → rejected.
4. periodsPerYear 4 with monthly → rejected.
5. Monthly from 31 Jan → 28/29 Feb, 31 Mar, 30 Apr.
6. Monthly from 30 Jan → 28/29 Feb, 30 Mar.
7. Quarterly from 31 Jan → 30 Apr, 31 Jul, 31 Oct.
8. Annual from 29 Feb 2028 → 28 Feb 2029, 2030, 2031, 29 Feb 2032.
9. Weekly n = 26 → periodsPerYear 52; dates +7 days; term in years rejected.
10. Irregular first period → "estimate" label; "no" → total-only.
11. 0% → equal principal, last row reconciles.
12. First due date on or before the Disbursement Date → rejected; no Disbursement Date → accepted.
13. Daily or one-time on the loan screen → not offered.
14. Semi-annual from 31 Jan → 31 Jul, 31 Jan, 31 Jul (anchor kept).
15. Editing a calculated row's date (holiday) keeps its split and `wafferlyCalculated`; schedule not converted to total-only; status follows the edited date.
16. Rounding in a non-2-decimal currency uses that currency's minor units; Σ principal = principal; closing balance 0.
17. A calculated date that is not yet confirmed (schedule not saved) produces no DUE / OVERDUE state and no reminder.
18. A date edit survives save and reload, and the row's split and `ComponentSource` are unchanged.
19. n above the technical bound is rejected before generation; nothing is truncated or adjusted silently.
20. Manual-tab date and amount edits are saved and reloaded exactly as entered.

## 13. Approval scope

Accepting this document approves **all** of these [New] rules together:
1. Term → installment count conversion; whole-number rule; weekly entered as n; `installmentCount` is the only persisted field (§4).
2. Optional Disbursement Date with the limited role in §5.2.
3. EOM / original-anchor stepping for monthly, quarterly, semi-annual and annual (§5.3–5.4).
4. No automatic weekend/holiday shifting; calculated dates editable without losing the split; status by confirmed date (§5.7).
5. Rounding default: currency minor units, `halfUp`, exact intermediates, last-row reconciliation (§6).
6. Frequency mappings semiAnnual = 2 and annual = 1; the frequency enum (§3).
7. Daily and one-time not offered for loans (§3).
8. Editable rows on the manual tab (§9).
9. Technical safety bound on n in implementation (§4).

Acceptance is a design decision only. It does not authorize Hive or Drift changes or code before the migration gates (A, B, C) are met (FIN-MVP V1.4).
