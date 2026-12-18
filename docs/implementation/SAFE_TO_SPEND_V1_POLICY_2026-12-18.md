# Safe to Spend — V1 Policy

**Status:** ACCEPTED (rev 3) — owner approval by Hossam ("موافق"), 2026-12-18 16:15 Cairo, covering D1–D9 and all [New] rules. Rules are labelled **[Existing]** (accepted earlier, cited) or **[New]** (accepted with this policy). Approval is design-only: no Hive, Drift or code change is authorised.
**Date:** 2026-12-18
**V1 classification:** V1-if-ready; full design required now (Owner V1 scope freeze, 2026-12-17). Not a launch blocker.
**Sources:** ChatGPT library search and opinion (2026-12-18; pack saved in project files `debt-engine/safe-to-spend-pack-2026-12-18/`, 16/16 SHA-256 verified); ChatGPT review of rev 2 (commit 029a1b8, "accept with changes") and owner product discussion on regular / exceptional spending (2026-12-18); repository at `claude/project-thread-tnvruw` and `feature/drift-cutover`.
**Related:** ADR-031 Money Reservation Architecture, ADR-023 / ADR-025 / ADR-026 Planning, ADR-0010 Financial Transaction Record (`isExceptional`), ADR-033 Account Classification, ADR-050 revised, ADR-073, ADR-081, ADR-082, `docs/domains/budgets.md`, `goals.md`, `commitments.md`, `docs/projections/reserved_money.md`, Debt Decision Package A1 + E5, Saving Circle V1 Policy (dues are Commitments), MVP_SCOPE v0.2 §5.3 (Draft), Schema Coverage Review Addendum Rev 1 §5.6.

**Rev history:** rev 1 (780cdf5) base policy. rev 2 (029a1b8) Must / Need / Want tiers and "Want to do". rev 3: ChatGPT review of rev 2 applied (ADR-025 §8 reservation defaults, overdue card statements, Allocation-to-due linkage, Book-scoped preferences, Goal contribution priority, Want to do as one occurrence, expired cycle, Option C reference removed, tests 19–34); new §6a "Wafferly estimate" from regular spending (owner idea).

## 1. What Safe to Spend is

Per Book: how much the user can still spend **until the next income** without touching money already needed for dues and plans in the current cycle, shown at **three priority tiers** (Must / Need / Want, §4a), plus an average per day for the headline tier, plus an optional **Wafferly estimate** based on the user's past regular spending (§6a).

- It is a **projection** only, recalculated on read. Never an Account, Transaction, Allocation or stored balance. [Existing: V1 scope register; ADR-031 "derived values are never persisted"]
- It never posts, reserves, releases or changes Allocations, and never creates Temporary Debt. [Existing: commitments.md; ADR-025 "Financial Truth is never modified by Planning"]
- It reads Accounts, Allocations, Commitments, card statement data, financing schedules and recorded transactions directly; it does not use another projection as its source of truth. [Existing: reserved_money.md]
- User **settings** for it (cycle, eligible accounts) are persisted (§2, §3). The **result** is never persisted.

## 2. Cycle [New]

| Case | Cycle |
|---|---|
| User has a regular income date (salary) | From the income date to the day **before** the next income date. Default. |
| No regular income | Calendar month (1st to last day). |
| User preference | Custom cycle (start day and length), chosen explicitly. |

- **Several regular incomes:** a Book may have several regular income schedules (e.g. salary on the 25th, rent income on the 10th). The user selects **one primary income schedule** as the cycle anchor. The app never picks one silently; if there are several and none is chosen, it asks.
- The cycle end comes from the **expected** next income date. Expected income is **never** counted as available money before it is actually received. [Existing: Schema Coverage Review §5.6; MVP_SCOPE §5.3]
- Dates are calendar dates in the Book time zone.
- **Expired cycle:** if the expected income date passes and no income is recorded, the cycle does not roll over silently. The app keeps the old cycle, shows "your income date has passed", asks the user to record the income or move the date, and shows **no** average per day until then (never divides by zero or a negative number of days). The tier figures stay visible.
- **Storage:** cycle configuration (type, primary income schedule, custom start/length) is persisted as **Book-scoped Safe to Spend preferences**. Changing it recalculates from the new definition and does not rewrite transactions, Commitments or Allocations.

## 3. Spendable money

**Spendable money** = Σ over eligible accounts of **Available Balance**, where Available Balance = account balance − its active Allocations. [Existing: ADR-031; available_balance_projection]

Using Available Balance (not the gross balance) means anything already reserved (goal allocations, protected budgets, commitment reservations) is subtracted **once**, here, and never again below.

**Eligible accounts** [New]:
- Included by default: cash, bank current accounts, e-wallets in the Book.
- Excluded by default: savings accounts (user can opt one in).
- Never included: credit card available credit, loans and other liabilities, receivables (money others owe the user), gold, investments, certificates/deposits, saving-circle receivables.
- Each account has an explicit "counts in Safe to Spend" switch; account group alone does not decide (ADR-033 classifies but does not define spendability).
- **Storage:** the switch is persisted as **Book-scoped account preference keyed by Account ID**, not as a new field on the Account. It is a user preference, not a financial balance or Allocation, and must not introduce a new balance source.

**Currency** [Existing rule + New detail]: the result is in the Book base currency (same rule as budgets). A foreign-currency account is converted with an explicit FX snapshot (rate, source, time). If no usable rate exists, the account is **not** silently dropped or counted as zero: the result is shown as **incomplete** with a warning naming the account, and no figure is presented as final.

## 4. What is subtracted (dues up to the cycle end)

Only items **due on or before the cycle end** (including overdue items from earlier cycles) and **not yet paid**, and only the part **not already covered by an Allocation linked to that item** (§4b).

| Item | Amount subtracted | Label |
|---|---|---|
| Credit card | The **unpaid remaining statement balance** of every statement whose payment due date is **on or before the cycle end**, including overdue statements carried from earlier cycles. Payments applied to a statement reduce its remainder; a fully paid statement contributes zero. Minimum due, current outstanding and available credit are not used. User-entered statement amount if available, otherwise the calculated estimate (ADR-073), labelled as estimate. | Basis [Existing A1]; cycle rule [New, D2] |
| Card installment plans | **Not subtracted separately.** Their installments are already inside the card statement amount (ADR-050 revised, ADR-069). | [Existing no-double-count rule] |
| Loan and BNPL installments | Unpaid installments (or unpaid remainder of a partly paid one) due on or before the cycle end, including overdue. Never the whole loan balance. | [New] |
| Bills, subscriptions, rent, saving-circle dues and other Commitments (outflows) | Unpaid occurrences due on or before the cycle end, minus any linked Allocation. | [New] |
| Temporary Debt | Only the planned repayment for this cycle, or the amount the user set for it. Never the whole balance. | [Existing E5, OWNER-APPROVED 2026-12-17] |
| Goal savings | Only a planned contribution for this cycle that has **no** linked Allocation and was **not** already transferred to a savings account. Never the goal target or total. | [New] |
| Expected income, refunds not yet received | Not added. | [Existing] |

## 4a. Priority tiers: Must / Need / Want

**Source:** ADR-025 §8 Commitment Policy (Accepted, 2026-08-04): Commitments support importance levels Must / Need / Want, with reservation defaults Must = Reserve, Need = User Choice, Want = Reminder Only; users may override defaults. The Manage screen Recurring card already shows these labels (`lib/screens/manage/manage_screen.dart`, `feature/drift-cutover`; today every commitment is counted as Must and Need / Want are hard-coded 0; no model has a priority field yet). Owner intent 2026-12-18: Safe to Spend shows what the user can spend after each level. [Existing levels + New Safe to Spend use]

**Priority and reservation are separate but related** [Existing ADR-025 + New]:
- Reservation defaults stay as ADR-025 §8 says: Must = Reserve by default, Need = User Choice, Want = Reminder Only by default. Users may override them as ADR-025 allows. Any real Allocation change goes through PlanningOperation (ADR-026).
- For Safe to Spend, priority only decides **in which tier an unreserved due is deducted**.
- An active linked Allocation is already out of Available Balance and is not deducted again.
- Safe to Spend itself never creates, releases or modifies Allocations. Being Must does not make Safe to Spend reserve anything.
- Debt-linked dues stay **locked at Must** even if their reservation behaviour is overridden; their unreserved amount is still deducted in the Must tier.

| Priority | Meaning | Which items |
|---|---|---|
| **Must** | Real obligation; not paying it breaks a contract or creates a penalty. | **Always Must, user cannot lower it:** card statement balance, loan and BNPL installments (incl. overdue), saving-circle dues, planned Temporary Debt repayment. Plus Commitments the user marks Must (rent, school fees, utilities). |
| **Need** | Important and planned, but the user could cut or delay it. | **Default for every new outflow Commitment** and for a Goal contribution plan. |
| **Want** | Nice to have; planned but optional. Includes **"Want to do"** items (§4c). | Commitments and "Want to do" items the user marks Want. |

**Three figures** (all from the same Spendable money of §3):

```
AfterMust = Spendable − Σ unreserved Must dues
AfterNeed = AfterMust − Σ unreserved Need dues
AfterWant = AfterNeed − Σ unreserved Want dues
```

So AfterMust ≥ AfterNeed ≥ AfterWant always. Each unreserved amount is deducted in exactly one tier.

**Headline** [New, D7]: **AfterNeed**, labelled **"Available after Must + Need"**. AfterMust and AfterWant are shown beside it. The headline must not imply that Wants are already funded: "You can spend 4,000 after your musts and needs. If you keep all your wants, 2,500 remains."

**Goal contribution priority** [New]: the priority belongs to the Goal's **contribution plan** (the existing contribution settings on the Goal: `contributionAmount`, `nextDueDate`, `recurringRule` in `lib/models/goal.dart`), not to the Allocation and not to Goal progress. There is one contribution plan per Goal; no new entity is invented. Default Need.

**Changing priority** affects only future and unpaid occurrences in the calculation. It never reclassifies or changes past payments.

## 4b. Which Allocation covers which due [New]

- An Allocation offsets a due **only when its source reference identifies that specific Commitment, due occurrence, Goal contribution or financing installment**.
- Unrelated Allocations still reduce Available Balance, but they never cover an unrelated due. Example: money reserved for a summer trip does not cover the electricity bill; the bill is still deducted in its tier.
- Partly reserved due: the reserved part is reflected through Available Balance; only the unreserved remainder is deducted in its tier. No amount is counted twice.

## 4c. "Want to do" [New, D8]

A planned one-off thing the user wants to do (e.g. "buy headphones next month, 1,500"). Modelled as a **one-time outflow Commitment with priority Want**; not a new domain, account or transaction kind.
- It represents **exactly one dated occurrence**. It must not generate recurring occurrences (its schedule rule is a single-occurrence rule).
- Its due date decides the cycle it is counted in. The cycle is derived; no cycle identity is stored on the item.
- The user may reschedule or cancel it, reserve money for it (normal Commitment reservation, ADR-025), or turn it into a Goal if it needs saving over several cycles.
- Completing it = recording the real expense through the FinancialOperationEngine and completing the occurrence. It never creates a Transaction by itself.

## 5. Formula

```
Spendable  = Σ AvailableBalance(eligible accounts, converted to base currency)
Dues       = unpaid card statement remainders due ≤ cycle end (incl. overdue)
           + unpaid loan/BNPL installments due ≤ cycle end (incl. overdue)
           + unpaid outflow Commitment occurrences due ≤ cycle end
           + planned Temporary Debt repayment for the cycle
           + planned goal contribution for the cycle
           each minus its linked Allocation (§4b), each placed in one tier (§4a)
AfterWant  = Spendable − all unreserved Dues
```

Every deducted item is traceable to its source and deducted at most once. An item paid during the cycle disappears from the deduction and the account balance drops instead, so every tier stays unchanged.

## 6. Average per day and negative result [New]

- **Days left** = from today to cycle end, **including today**.
- **Average per day** = AfterNeed ÷ days left, rounded **down** to the currency's minor unit (never show more than is safe). Shown as a **guide** ("about 900 a day"), not a daily limit; spending more one day and less the next is fine as long as the cycle total holds.
- AfterNeed ≤ 0 → average per day = 0. Expired cycle → no average per day, with a warning (§2).
- Any tier < 0: that tier shows **"Overcommitted by X"** with the real amount and the dues causing it. The other tiers still show their real values (AfterNeed positive with AfterWant negative must show both). Nothing is posted and no Temporary Debt is created.
- Incomplete result (missing FX rate, estimated card statement): figures carry an "estimate/incomplete" marker and the reason.

## 6a. Wafferly estimate from regular spending [New, D9]

Owner idea (2026-12-18): besides the hard figures, tell the user "based on your past months, you will probably spend about X on your usual things until your next income", with an explanation on tap. This is **behaviour**, not financial truth, so it is a separate, clearly labelled line and never changes AfterMust / AfterNeed / AfterWant.

**Data it uses:** the existing **regular / exceptional** flag on expense transactions (`isExceptional`, ADR-0010; already on `transactions.is_exceptional` in the Phase 3 Drift baseline). No schema change. Regular / exceptional is a separate axis from Must / Need / Want: rent can be regular and Must; coffee can be regular and Want; a planned TV can be exceptional.

**Calculation:**
1. Take the last **3 complete cycles** (same cycle definition as §2). Need **at least 2**; otherwise show "not enough history yet" and no number.
2. In each cycle, sum **regular** expense transactions in base currency (at each transaction's locked rate), **excluding**: exceptional expenses; anything linked to a Commitment or Goal (`commitment_id`, schedule rule) because those are already future dues in §4; debt and financing payments, card payments, transfers, refunds.
3. Regular daily rate per cycle = that sum ÷ days in that cycle. Estimated daily rate = average of the per-cycle rates.
4. **Expected regular spending** = estimated daily rate × days left (incl. today), rounded **up**.
5. **Estimated margin** = AfterNeed − expected regular spending, rounded down. Negative → "Your usual spending is about X more than what is left after Must + Need."

**Only day-to-day spending** [New, owner 2026-12-18]: the estimate describes ordinary living spending only. Obligations (loans, BNPL, card payments, saving circle, rent and other Commitments) are never estimated from history; they always come from the **current** list of dues in §4, so a loan that ended disappears and a new commitment appears immediately. Consequences:
- The regular / exceptional choice is asked only on ordinary expenses, not on debt/financing payments or Commitment payments (those are excluded from the estimate anyway).
- If the user records a payment that looks like an open Commitment occurrence (same Commitment category, amount and date window) without linking it, the app asks "is this your [rent] payment?" so it is linked and excluded from the estimate. Unlinked, it would be counted twice (as history and as a due).

**Display:** "Wafferly estimate: based on your past cycles you usually spend about 4,000 on regular things until your next income. About 5,000 would be left." Always labelled as an estimate based on past behaviour, not a limit or a guarantee. On tap ("how was this calculated?"): the cycles used, regular total per cycle, daily rate, days left, the exceptional expenses excluded, the commitment-linked expenses excluded.

**Rules:** never posts, reserves, blocks or warns at entry time; updates as real spending is recorded; hidden when §2 cycle is expired or the result is incomplete.

**Later (not V1):** insight that exceptional expenses recur over the year (e.g. 18,000 in 6 months) with a suggestion to create a Goal for them.

## 7. Owner decisions (ACCEPTED 2026-12-18)

- **D1 Cycle:** income-date to day-before-next-income by default; calendar month without regular income; custom allowed; one primary income schedule chosen by the user when there are several; settings persisted per Book (§2).
- **D2 Card dues:** every unpaid statement remainder with payment due date on or before the cycle end, including overdue; amount = statement balance per A1 (§4).
- **D3 Eligible accounts:** cash, current bank, wallets on by default; savings off by default; per-account switch stored as Book preference (§3).
- **D4 Negative result:** per-tier "Overcommitted by X", average per day 0, no automatic debt (§6).
- **D5 Average per day:** counts today; rounded down; shown as a guide, not a limit; none when the cycle has expired (§6).
- **D6 Priority:** ADR-025 §8 reservation defaults kept; debt dues locked Must; new Commitments and Goal contribution plans default Need; Allocations offset only their linked due (§4a, §4b).
- **D7 Headline:** AfterNeed, labelled "Available after Must + Need"; AfterMust and AfterWant beside it (§4a).
- **D8 "Want to do":** one dated occurrence of a Commitment with priority Want (§4c).
- **D9 Wafferly estimate:** regular-spending estimate from the last 3 complete cycles (min 2), separate from the hard figures (§6a).

## 8. Data impact (input for the schema gate; nothing is built now)

| Data | Where | Default |
|---|---|---|
| Commitment priority | Commitment record | `need` (debt-linked kinds locked `must`) |
| Goal contribution priority | Goal contribution plan (existing Goal contribution settings) | `need` |
| Cycle configuration | Book-scoped Safe to Spend preferences | payday / calendar month / custom; primary income schedule |
| Eligible accounts | Book-scoped account preferences keyed by Account ID | cash / current bank / wallet on; savings off |
| Regular / exceptional | Already exists: `transactions.is_exceptional` | regular |
| Safe to Spend result and Wafferly estimate | Projection only | not stored |

No priority on Allocation, Account, Transaction or Operation Namespace. How the fixed values are constrained is decided at the schema gate, not in this policy. No existing data to convert: the owner's Pre-Launch Reset decision (Tech decisions 2026-12-10 §1.1, project files `decisions-originals/`) means current Hive data is test data and is not migrated.

This policy's approval does not authorise any Hive, Drift or code change.

## 9. Out of scope in V1

Forecasting beyond the current cycle; counting expected income; per-account timing ("can I pay tomorrow's due from this specific account"): in the cash-on-hand model every due up to the cycle end is already deducted from money in hand, so there is no in-cycle timing gap except when a due must be paid from an account that is not eligible, which V1 does not model; automatic budget interaction beyond Allocations (monitoring budgets do not reduce Safe to Spend; protected budgets already do through Allocations); multi-Book totals; stored snapshots; exceptional-spending insights (§6a "Later").

## 10. Tests

1. Cash 10,000 with a 3,000 goal allocation → spendable 7,000 (allocation not deducted again).
2. Rent 4,000 reserved by a linked commitment allocation and due in cycle → deducted 0 extra.
3. Card statement 2,500 due inside cycle → deducted; a statement due after cycle end → not deducted.
4. Card installment inside the statement → not deducted again as a separate item.
5. Loan installment 1,500 due in cycle, plus one overdue unpaid → both deducted; loan balance not.
6. Temporary Debt 6,000 with planned repayment 1,000 → 1,000 deducted.
7. Expected salary not added before it is recorded.
8. USD wallet with no FX rate → result marked incomplete; wallet not counted as zero silently.
9. Negative result → "Overcommitted", average per day 0, no posting.
10. Paying a due during the cycle leaves every tier unchanged (balance down, due removed).
11. Savings account excluded by default; included when the user opts in.
12. Income date passed with no income recorded → cycle not rolled; prompt shown.
13. Spendable 10,000; Must 4,000 (card 2,500 + loan 1,500); Need 2,000; Want 1,500 ("Want to do": headphones) → AfterMust 6,000, AfterNeed 4,000, AfterWant 2,500; headline 4,000.
14. New Commitment with no priority chosen → Need.
15. "Want to do" item reserved with a linked Allocation of 1,500 → all three figures drop by 1,500 through Available Balance; not deducted again in the Want tier.
16. "Want to do" item dated next cycle → not deducted this cycle.
17. AfterWant negative but AfterNeed positive → headline positive; Want tier shows "Overcommitted by X"; nothing posted.
18. Headline label reads "Available after Must + Need".
19. Old card statement due before the cycle start, still unpaid → deducted in Must until paid.
20. Part of a card statement paid → only the unpaid remainder deducted.
21. Commitment 6,000 with a linked Allocation of 2,000 → 4,000 deducted in its tier; nothing counted twice.
22. Allocation for a summer trip and an unreserved electricity bill → the trip allocation does not cover the bill; bill deducted in its tier.
23. Reservation defaults follow ADR-025 §8 (Must reserve, Need user choice, Want reminder only), with allowed user overrides; Safe to Spend itself creates no Allocation.
24. Trying to lower card, loan, BNPL, saving-circle or Temporary Debt dues from Must → rejected for each.
25. Goal contribution plan with no priority → Need; its contribution not deducted again when allocated or already transferred.
26. "Want to do" creates exactly one occurrence and no recurring ones.
27. Changing a recurring Commitment's priority → past payments not reclassified or changed.
28. Two regular incomes → cycle uses the primary income schedule the user chose; none chosen → user asked.
29. Cycle expired without income → no division by zero; no average per day; warning shown.
30. AfterNeed positive and AfterWant negative → both shown correctly; Want shortfall not hidden.
31. Multi-currency accounts with one missing FX rate → no figure presented as final.
32. AfterNeed 10,000 and 3 days left → average per day 3,333.33 EGP (not 3,333.34).
33. Paying a Commitment during the cycle → every tier unchanged.
34. For any data, AfterMust ≥ AfterNeed ≥ AfterWant.
35. Wafferly estimate: 3 complete cycles of 30 days with regular spending 11,000 / 12,000 / 13,000 → daily rate 400; 10 days left → expected 4,000; AfterNeed 9,000 → margin 5,000.
36. Only 1 complete cycle → "not enough history yet", no estimate.
37. Exceptional expense (car repair 8,000) in a past cycle → excluded from the estimate.
38. Rent paid through its Commitment → excluded from the estimate (already a due).
39. Wafferly estimate never changes AfterMust / AfterNeed / AfterWant.
40. Loan finished last month (its installments were in past cycles) → not in the estimate (never counted there) and no longer a due; nothing carried over.
41. New Commitment added this cycle → deducted immediately in its tier; estimate unchanged.
42. Rent recorded without a Commitment link → app asks to link it; once linked it is excluded from the estimate.
