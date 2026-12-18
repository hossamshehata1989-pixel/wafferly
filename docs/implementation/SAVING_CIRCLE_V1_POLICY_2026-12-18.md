# Wafferly — Simple Saving Circle (Money Circle / جمعية) V1 Policy

**Status:** Accepted by the owner on 2026-12-18 (revision 2). Accepting this policy does not authorize code or schema changes; the Phase 3 schema gate and the financial foundation gates (Decision Package B6/B7) still apply.
**Date:** 2026-12-18
**Scope:** V1 launch blocker (owner decision, 2026-12-17). There is no shared ledger and no in-app collaboration. Multiple shares and turn swaps **are in V1** (owner decision, 2026-12-18).
**Related:** ADR-032 §9, `Wafferly_Project_Rules.md` (Saving Circle rules, APPROVED), ADR-082, ADR-083, `docs/domains/commitments.md`, `DEBT_ENGINE_OWNER_DECISION_PACKAGE_2026-12-17.md` (B1–B9, C4, build order phase 5).
**Revision 2 changes:** corrected payout posting (G, P, F, A); payout reconciliation with explicit reasons for any difference; payout in installments; a separate lifecycle per share; contribution allocation across shares and dues; turn swap; terms changes; a circle that stops; corrections after later operations; account checks.
**Code, schema or ADR status changes made by this document:** None.

## 1. Idea and example

The user holds one or more **shares** in a circle of N turns, with contribution C per share per period. Each share receives one payout, called its entitlement G = N × C.

- **Before a share's payout**, what was paid for it is money the circle owes the user (a receivable asset, "money you will get").
- **When the payout is actually received**, any value received beyond what was paid for that share becomes a debt the user owes the circle (a liability).
- **After the payout**, each contribution for that share reduces the debt.

Example: one share, N = 10, C = 1,000, turn 4.

| Moment | Cash | Receivable | Liability |
|---|---:|---:|---:|
| Months 1–4 contributions | −4,000 | 4,000 | 0 |
| Payout 10,000 received | +10,000 | 0 | 6,000 |
| Months 5–10 contributions | −6,000 | 0 | 0 |

The circle never changes net worth by itself. Only a final agreed fee or a final loss does (sections 5 and 8).

## 2. Already decided (do not reopen)

1. An expected payout never creates a liability or any financial record just because its date arrives. Actual receipt must be confirmed by the user (ADR-032 §9, Project Rules).
2. No shared ledger, no invitations, no in-app collaboration, and no managing other members' money.
3. All financial effects go through `FinancialOperationEngine`. Accounts/Ledger own the balances, and circle records store no balances (B1, B7).
4. Future contributions and expected payouts are Commitments, never automatic transactions (`commitments.md`). The user confirms every movement.
5. `saving_circle` is a Debt Domain module. Its debt-affecting commands enter through the Generic Debt Core (B9 pattern).

## 3. Records (product metadata, no balances)

**Circle:** id, Book, name, organizer (external-party counterparty, B3), currency, frequency and first period date, number of turns N, contribution per share C, and notes.

**Share** (one or more per circle, owned by the user): share id, its current turn (payout period), its receivable account, and its liability account (created at its first payout receipt).

**Terms version:** N, C, schedule and turn assignments, effective from a date. A change creates a new version; earlier versions and posted operations are never rewritten (section 9).

**Turn swap record:** share, old turn, new turn, counterparty label (the other member, text only), agreed date, effective date, and the user's statement that the swap was agreed.

Not stored: amount paid, outstanding amount, or a "paid out" flag that could diverge from the ledger. A share's stage (before or after payout) is derived from its confirmed payout operations.

## 4. Contributions — O2 (before payout) and O4 (after payout)

- Each period creates one **due** per share (amount C) as a Commitment occurrence with a reminder. Nothing is posted automatically. An unpaid due stays visible as late; there is no penalty in V1.
- One payment can cover several dues: several shares, late dues, or future dues. The user **explicitly selects** which dues it covers. The app may suggest oldest-first, but a suggestion is not a selection. Future dues need explicit selection (same rule as FIN-MVP).
- A **partial** payment of a due is allowed; the rest of that due stays open.
- An amount larger than the selected dues is **rejected**. There is no unapplied credit.
- Posting: one balanced operation. For each covered due, the amount is debited to that share's **receivable** if the share has not been paid out yet, or to that share's **liability** if it has. The total is credited to the paying cash/bank account.

  Example: two shares, share 1 already paid out, share 2 not yet. Paying 2,000 posts Dr liability(share 1) 1,000, Dr receivable(share 2) 1,000, Cr cash 2,000.
- A payment against a liability can never exceed that share's outstanding liability (re-read inside the transaction).

## 5. Payout — O3, with payout reconciliation

The payout is confirmed per share. The user can record it **in one or more receipts**: the organizer may pay 6,000 now and 4,000 later.

At each receipt the user fills a **payout reconciliation**:

| Field | Meaning |
|---|---|
| G | the share's gross entitlement (from current terms; the user confirms it) |
| P | cash actually received in this receipt |
| F | **final, agreed** deduction (organizer's cut, early-turn discount), only with the user's confirmation that it is final |
| D | the user's own due contribution(s) settled out of the payout instead of being paid separately; the user selects which dues |
| Remaining | G − (all P + all F + all D so far). Money **not yet received**. It is never turned into an expense automatically. |

Received value of this receipt: V = P + F + D.

**Posting rule:** the share's receivable is consumed first, and only value received beyond it becomes a liability. This keeps ADR-032's rule that no liability exists for money not yet received.

1. D is first treated as contributions for the selected dues (debit receivable, or liability if already in the post-payout stage), funded by the payout instead of cash.
2. Let A = the share's receivable balance, re-read inside the transaction after step 1.
3. Credit receivable by min(V, A). Credit liability by V − min(V, A).
4. Debit cash/bank by P and debit the expense "circle fee" by F.

Examples (G = 10,000):

| Case | Posting |
|---|---|
| Owner's example: A = 4,000, P = 9,700, F = 300 | Dr bank 9,700, Dr fee 300 / Cr receivable 4,000, Cr liability 6,000 |
| Paid in two receipts: A = 4,000; first P = 6,000 | Dr bank 6,000 / Cr receivable 4,000, Cr liability 2,000 (4,000 still to receive) |
| … second receipt, P = 4,000 | Dr bank 4,000 / Cr liability 4,000 (liability now 6,000) |
| Small first receipt: A = 4,000, P = 3,000 | Dr bank 3,000 / Cr receivable 3,000 (no liability yet) |
| Payout net of this month's contribution: A before = 3,000, D = 1,000, P = 9,000 | V = 10,000. Step 1: Dr receivable 1,000 (funded by the payout), so A = 4,000. Then Dr bank 9,000 / Cr receivable 4,000, Cr liability 6,000. Net: Dr bank 9,000 / Cr receivable 3,000, Cr liability 6,000. The liability covers months 5–10. |

Rules:
- Total received value across receipts cannot exceed G. Anything above is rejected in V1.
- A liability is created only from received value. The liability account is created atomically with the first receipt that needs it.
- Unpaid dues at payout time are **not** assumed paid. They remain open dues and are already part of the liability, because they are not in A.
- Every receipt is idempotent and re-reads balances inside the same SQLite transaction (B7, I.3). A contribution and a payout recorded at the same time cannot double count.
- A difference between G and the cash received must have an explicit reason (F, D or Remaining). The app never posts it as an expense by default.

## 6. Multiple shares

- A user may hold **two or more shares** in the same circle. All shares appear under one circle card.
- Each share has its own turn, receivable account, liability account and stage. Shares can be at different stages at the same time.
- Two shares may have the same turn. Their payouts are then confirmed together, but each share keeps its own reconciliation and posting lines.

## 7. Turn swap

- A swap applies to **one share**. A user with several shares can swap any of them independently.
- Only a share that has **not received any payout** can be swapped.
- A swap is a new terms version for that share's turn, with the swap record from section 3. It produces **no financial posting**. It changes only future expectations (the payout Commitment date). No past contribution or payout is rewritten.
- The other member is recorded only as a text label. No account or identity is created for them.

## 8. Leaving, stopping and losses

**Before a share's payout (O5):**
- The user records refunds actually received: Dr cash / Cr receivable.
- A refund can be **partial and temporary**. The rest stays receivable and nothing is written off.
- Only when the user confirms a **final settlement** is the shortfall posted: Dr expense "circle loss" / Cr receivable. Then the share is closed.
- A refund above the receivable is rejected in V1.

**After a share's payout:** leaving does not cancel the debt. The liability stays until it is paid (O4) or until the organizer explicitly forgives it, posted as a forgiveness operation (Decision Package C4: Dr liability / Cr income "debt forgiven").

**Circle stops or the organizer disappears:** the same rules apply. Before the payout, nothing becomes a liability and losses are recognized only at a confirmed final settlement. After the payout, the liability remains.

## 9. Changes to terms

- If the organizer changes the contribution, the number of turns or the schedule, the user records a new terms version effective from a date. Future dues and expected payouts follow the new version.
- Past dues, contributions and payouts are never recalculated or rewritten.
- G for a share is taken from the terms version in force at payout, and the user confirms it in the payout reconciliation.
- There are no silent schedule changes: every change is an explicit, dated terms version.

## 10. Corrections

- All corrections are append-only. The original operation is invalidated and a corrected one is posted, atomically, through the engine (B8).
- **Correcting a payout after later operations:** allowed only if, after the correction, no share position becomes invalid (for example, later contributions would exceed the corrected liability). If that would happen, the user must first reverse the affected later operations, latest first, and then correct the payout. The app explains which operations block it.
- Correcting a contribution allocation (wrong share or due) follows the same rule.

## 11. Owner decisions (2026-12-18)

| # | Question | Decision |
|---|---|---|
| Q1 | Payout less than G | **Approved, with corrected posting:** shortfall split into F (final fee → expense), D (own contribution settled) or Remaining (still to receive). Never an automatic expense. Payout above G rejected. |
| Q2 | Two or more shares | **In V1** (changed from the earlier proposal): multiple shares under one circle, each with its own lifecycle. |
| Q2b | Swapping turns with another member | **In V1**, per share, non-financial, before that share's payout only. |
| Q3 | Leaving | **Approved:** before payout, partial refund vs final settlement are explicit and loss only on final settlement. After payout, the debt stays until paid or explicitly forgiven. |
| Q4 | Automatic contributions | **No.** Reminder only; the user confirms. |
| Q5 | Accounts | The user chooses each time, with the last one used as the suggestion. The account must be in the **same Book**, in the **same currency** (no FX in V1), and payments are checked against **available funds after active reservations** (ADR-082). |

## 12. Accounts and schema notes (for the Phase 3 schema gate)

- Per share: one **receivable** account (asset) and, after the first payout receipt, one **liability** account. These follow the one-position-per-agreement rule (C5). The user sees one circle card, not technical accounts.
- A new liability account type is needed, for example `savingCircleLiability` in group `liabilities`. The legacy types `savingCircle` and `rosca` stay asset/receivable and are never reinterpreted as liabilities.
- Product tables (names to be decided at the schema gate): circle, share, terms version, turn swap, due (or Commitment occurrence linkage), payout reconciliation, and allocation lines linking each operation line to a share and due.
- Expense categories needed: "circle fee" and "circle loss". Income category needed: "debt forgiven" (shared with C4).

## 13. Legacy data

Existing `savingCircle`/`rosca` accounts are not converted automatically. They use the per-account classification from Decision Package C7.

## 14. Out of scope in V1

Shared ledger, inviting members or in-app collaboration, managing other members' money or acting as organizer, penalties and late fees, interest, FX between contribution and payout, a payout above G, and automatic posting of anything.

## 15. Acceptance tests (when implementation is authorized)

1. Section 1 example end-to-end with zero net-worth change.
2. Every row of the section 5 examples table, including the payout in two receipts and the small first receipt (no liability).
3. Unpaid due at payout remains open and is included in the liability.
4. Two shares at different stages: one payment splits correctly between liability and receivable.
5. Two shares with the same turn: separate reconciliations.
6. Partial contribution, advance contribution (explicit selection), and rejection of an unallocated excess.
7. Turn swap: no posting, the Commitment date moves, and it is blocked after payout.
8. Terms change: future dues change and past dues are untouched.
9. Leave before payout: partial refund, then final settlement with a loss. Refund above the receivable is rejected.
10. After payout: a leave attempt keeps the liability; forgiveness posts per C4.
11. Payout correction: allowed when valid, blocked with an explanation when later operations conflict.
12. The expected payout date passing posts nothing.
13. Concurrency: contribution plus payout at the same time; idempotent retry of a payout receipt.
14. Book, currency and available-funds checks; Principal Initiator on every operation.
15. Legacy accounts are not auto-converted.
