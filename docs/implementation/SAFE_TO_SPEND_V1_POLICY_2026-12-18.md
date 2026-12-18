# Safe to Spend — V1 Policy

**Status:** Proposed (rev 2: Must / Need / Want tiers and "Want to do" added). Rules are labelled **[Existing]** (already accepted, cited) or **[New]** (needs owner approval).
**Date:** 2026-12-18
**V1 classification:** V1-if-ready; full design required now (Owner V1 scope freeze, 2026-12-17). Not a launch blocker.
**Sources:** ChatGPT library search and opinion (2026-12-18; pack saved in project files `debt-engine/safe-to-spend-pack-2026-12-18/`, 16/16 SHA-256 verified), repository at `claude/project-thread-tnvruw`.
**Related:** ADR-031 Money Reservation Architecture (library file named ADR-30), ADR-023/025/026 Planning, ADR-033 Account Classification, ADR-050 revised, ADR-073, ADR-081, ADR-082, `docs/domains/budgets.md`, `goals.md`, `commitments.md`, `docs/projections/reserved_money.md`, Debt Decision Package A1 + E5, Saving Circle V1 Policy (dues are Commitments), MVP_SCOPE v0.2 §5.3 (Draft), Schema Coverage Review Addendum Rev 1 §5.6.

## 1. What Safe to Spend is

Per Book: how much the user can still spend **in the current cycle** without touching money already needed for dues and plans in that cycle, shown at **three priority tiers** (Must / Need / Want, §4a), plus a daily amount for the headline tier.

- It is a **projection** only, recalculated on read. Never an Account, Transaction, Allocation or stored balance. [Existing: V1 scope register; ADR-031 "derived values are never persisted"]
- It never posts, reserves, or creates Temporary Debt. [Existing: commitments.md "Temporary Debt must never be created automatically"]
- It reads Accounts, Allocations, Commitments, card statement data and financing schedules directly; it does not use another projection as its source of truth. [Existing: reserved_money.md]

## 2. Cycle [New]

| Case | Cycle |
|---|---|
| User has a regular income date (salary) | From the income date to the day **before** the next income date. Default. |
| No regular income | Calendar month (1st to last day). |
| User preference | Custom cycle (start day and length), chosen explicitly. |

- The cycle end comes from the **expected** next income date. Expected income is **never** counted as available money before it is actually received. [Existing: Schema Coverage Review §5.6; MVP_SCOPE §5.3]
- Dates are calendar dates in the Book time zone.
- If the expected income date passes and no income is recorded, the cycle does not roll over silently: the app keeps the old cycle and asks the user to record the income or move the date.
- Changing the cycle setting recalculates from the new definition; nothing is stored or rewritten.

## 3. Spendable money

**Spendable money** = Σ over eligible accounts of **Available Balance**, where Available Balance = account balance − its active Allocations. [Existing: ADR-031; available_balance_projection]

Using Available Balance (not the gross balance) means anything already reserved (goal allocations, protected budgets, commitment reservations) is subtracted **once**, here, and never again below.

**Eligible accounts** [New]:
- Included by default: cash, bank current accounts, e-wallets in the Book.
- Excluded by default: savings accounts (user can opt one in).
- Never included: credit card available credit, loans and other liabilities, receivables (money others owe the user), gold, investments, certificates/deposits, saving-circle receivables.
- Each account has an explicit "counts in Safe to Spend" flag; account group alone does not decide (ADR-033 classifies but does not define spendability).

**Currency** [Existing rule + New detail]: the result is in the Book base currency (same rule as budgets). A foreign-currency account is converted with an explicit FX snapshot (rate, source, time). If no usable rate exists, the account is **not** silently dropped or counted as zero: the result is shown as **incomplete** with a warning naming the account.

## 4. What is subtracted (dues inside the cycle)

Only items **due on or before the cycle end** and **not yet paid**, and only the part **not already covered by an active Allocation** (because Available Balance already excluded that part).

| Item | Amount subtracted | Label |
|---|---|---|
| Credit card | **Statement balance** still unpaid, for every statement whose **payment due date falls inside the cycle**. Minimum due is not used; current outstanding and available credit are not used. User-entered statement amount if available, otherwise the calculated estimate (ADR-073), labelled as estimate. | Basis [Existing A1]; "due inside the cycle" [New, see §7 D2] |
| Card installment plans | **Not subtracted separately.** Their installments are already inside the card statement amount (ADR-050 revised, ADR-069). | [Existing no-double-count rule] |
| Loan and BNPL installments | Unpaid installments (or unpaid remainder of a partly paid one) with due date inside the cycle. Never the whole loan balance. Overdue unpaid installments are included. | [New] |
| Bills, subscriptions, rent, saving-circle dues and other Commitments (outflows) | Unpaid occurrences due inside the cycle, minus any active Allocation already covering them. | [New] |
| Temporary Debt | Only the planned repayment for this cycle, or the amount the user set for it. Never the whole balance. | [Existing E5, OWNER-APPROVED 2026-12-17] |
| Goal savings | Only a planned contribution for this cycle that has **no** Allocation yet and was **not** already transferred to a savings account. Never the goal target or total. | [New] |
| Expected income, refunds not yet received | Not added. | [Existing] |

## 4a. Priority tiers: Must / Need / Want [New]

**Source:** owner intent (Hossam, 2026-12-18) and the existing Manage screen Recurring card, which already shows Must / Need / Want labels (`lib/screens/manage/manage_screen.dart`, branch `feature/drift-cutover`; today every commitment is counted as Must and Need / Want are hard-coded to 0; no model has a priority field yet). This replaces the rev 1 note that the rule was not found.

Every subtracted item from §4 carries one priority:

| Priority | Meaning | Which items |
|---|---|---|
| **Must** | Real obligation; not paying it breaks a contract or creates a penalty. | **Always Must, user cannot lower it:** card statement balance, loan and BNPL installments (incl. overdue), saving-circle dues, planned Temporary Debt repayment. Commitments the user marks Must (rent, school fees, utilities). |
| **Need** | Important and planned, but the user could cut or delay it. | **Default for every new outflow Commitment.** Goal contributions default here. |
| **Want** | Nice to have; the user plans it but it is optional. Includes **"Want to do"** items (below). | Commitments and "Want to do" items the user marks Want. |

**Three figures** (all from the same Spendable money of §3):

```
AfterMust = Spendable − Σ Must dues in cycle
AfterNeed = AfterMust − Σ Need dues in cycle
AfterWant = AfterNeed − Σ Want dues in cycle
```

Shown as: "If you pay only your musts you can spend X; after your needs Y; after everything you want Z."

- **Headline number and daily amount** use **AfterNeed** [New, D7]. AfterMust and AfterWant are shown beside it.
- An item that already has an active Allocation is already out of Available Balance, so it lowers **all three** figures equally, whatever its priority. Reserving money is the user's way of saying "this is protected".
- Priority changes nothing in the ledger: no posting, no reservation, no debt. It only changes which figure an unreserved due is subtracted in.
- An item is subtracted in exactly one tier.

**"Want to do"** [New]: a planned one-off thing the user wants to do in a coming cycle (e.g. "buy headphones next month, 1,500"). Modelled as a **one-time outflow Commitment with priority Want** and a target date or cycle; not a new domain, account or transaction kind. When it falls inside the current cycle it is subtracted in the Want tier. The user may reserve money for it (normal Commitment reservation), or convert it to a Goal if it needs saving over several cycles. Doing it = recording the real expense and marking the occurrence done, like any Commitment. It never posts anything by itself.

**Data impact (for the migration thread):** one small fixed `priority` field (`must` / `need` / `want`, NOT NULL, default `need`) on the Commitment record in the future Drift commitments table, with the rule that debt-linked commitment kinds are forced to `must` (enforced by the Engine / product validation, not by guessing in UI). A Goal plan carries the same field. No transaction, account or namespace change. No existing data to convert (Pre-Launch Reset). Governed like the other small fixed value sets under Option C.

## 5. Formula

```
SafeToSpend = Σ AvailableBalance(eligible accounts, converted to base currency)
            − unpaid card statement balances due in cycle
            − unpaid loan/BNPL installments due in cycle (incl. overdue)
            − unpaid, unreserved outflow Commitments due in cycle (by tier)
            − planned Temporary Debt repayment for the cycle
            − unreserved planned goal contribution for the cycle
```

This is **AfterWant** (everything subtracted). AfterMust and AfterNeed subtract only the items of those tiers (§4a).

Every subtracted item is traceable to its source (statement, installment, commitment occurrence, plan) and is subtracted at most once. An item paid during the cycle disappears from the subtraction and the account balance drops instead.

## 6. Daily amount and negative result [New]

- **Days left** = from today to cycle end, **including today**.
- **Daily amount** = headline figure (AfterNeed) ÷ days left, rounded down to the currency's minor unit (never show more than is safe).
- If a figure < 0: show **"Overcommitted by X"** for that tier with the real amount, daily amount = 0, and the list of dues causing it. The internal value stays negative. Nothing is posted and no Temporary Debt is created.
- If the result is incomplete (missing FX rate, estimated card statement), show the number with an "estimate/incomplete" marker and the reason.

## 7. Owner decisions needed [New]

- **D1 Cycle:** income-date-to-day-before-next-income by default; calendar month without regular income; custom allowed (§2).
- **D2 Card due inside the cycle:** A1 says "due this month". With a salary cycle that spans two months, the card statement counts when its **payment due date falls inside the cycle**; the amount stays the statement balance. This refines A1's "this month" to "this cycle".
- **D3 Eligible accounts:** cash, current bank and wallets on by default; savings off by default; per-account switch (§3).
- **D4 Negative result:** "Overcommitted by X", daily 0, no automatic debt (§6).
- **D5 Daily amount:** counts today; rounded down (§6).
- **D6 Commitments and priority:** every unpaid, unreserved outflow Commitment in the cycle counts in exactly one tier; new Commitments default to **Need**; debt dues (card, loan, BNPL, saving circle, Temporary Debt plan) are always **Must** (§4a).
- **D7 Headline:** the big number and the daily amount use **AfterNeed**; AfterMust and AfterWant shown beside it (§4a).
- **D8 "Want to do":** a one-time Commitment with priority Want, not a new feature domain (§4a).

## 8. Out of scope in V1

Forecasting beyond the current cycle; counting expected income; automatic budget-to-Safe-to-Spend interaction beyond Allocations (monitoring budgets do not reduce Safe to Spend; protected budgets already do through Allocations); multi-Book totals; stored snapshots (add only if reproducible history becomes a requirement).

## 9. Tests

1. Cash 10,000 with a 3,000 goal allocation → spendable 7,000 (allocation not subtracted again).
2. Rent 4,000 reserved by a commitment allocation and due in cycle → subtracted 0 extra.
3. Card statement 2,500 due inside cycle → subtracted; a statement due after cycle end → not subtracted.
4. Card installment inside the statement → not subtracted again as a separate item.
5. Loan installment 1,500 due in cycle, plus one overdue unpaid → both subtracted; loan balance not.
6. Temporary Debt 6,000 with planned repayment 1,000 → 1,000 subtracted.
7. Expected salary not added before it is recorded.
8. USD wallet with no FX rate → result marked incomplete; wallet not counted as zero silently.
9. Negative result → "Overcommitted", daily 0, no posting.
10. Paying a due during the cycle leaves Safe to Spend unchanged (balance down, due removed).
11. Savings account excluded by default; included when the user opts in.
12. Income date passed with no income recorded → cycle not rolled; prompt shown.
13. Spendable 10,000; Must 4,000 (card 2,500 + loan 1,500); Need 2,000 (electricity, internet); Want 1,500 ("Want to do": headphones) → AfterMust 6,000, AfterNeed 4,000, AfterWant 2,500; headline 4,000.
14. User tries to set a loan installment to Need → rejected; stays Must.
15. New Commitment with no priority chosen → Need.
16. "Want to do" item reserved with an Allocation of 1,500 → all three figures drop by 1,500 through Available Balance; not subtracted again in the Want tier.
17. "Want to do" item dated next cycle → not subtracted this cycle.
18. AfterWant negative but AfterNeed positive → headline positive; Want tier shows "Overcommitted by X"; nothing posted.
