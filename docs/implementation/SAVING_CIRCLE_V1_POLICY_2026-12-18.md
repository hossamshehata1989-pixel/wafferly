# Wafferly — Simple Saving Circle (Money Circle / جمعية) V1 Policy

**Status:** PROPOSED. It waits for the owner's answers to section 9, then review.
**Date:** 2026-12-18
**Scope:** V1 launch blocker (owner decision, 2026-12-17). This is the simple version only: no shared ledger and no collaboration with other members.
**Related:** ADR-032 §9 (Rotating Savings lifecycle), `Wafferly_Project_Rules.md` (Saving Circle rules, APPROVED), ADR-082 (posting authority), ADR-083 (identity), `docs/domains/commitments.md`, `DEBT_ENGINE_OWNER_DECISION_PACKAGE_2026-12-17.md` (B1–B9, build order phase 5), `GENERIC_DEBT_DOMAIN_BOUNDARIES.md` §11.
**Code, schema or ADR status changes made by this document:** None.

## 1. Product idea in one paragraph

The user joins a circle of N turns. Every period they pay a fixed contribution C. In one turn they receive the payout (normally N × C). **Before** their payout, everything they have paid is money the circle owes them: savings, or "money you will get". **When** they receive the payout, the part they had not yet paid in becomes a debt they owe the circle. **After** the payout, each contribution reduces that debt until it reaches zero.

Example: N = 10 months, C = EGP 1,000, payout in month 4.

| Moment | Cash | Circle owes me (asset) | I owe circle (liability) | Net worth effect |
|---|---:|---:|---:|---:|
| Paid months 1–3 | −3,000 | +3,000 | 0 | 0 |
| Month 4: pay 1,000, then receive 10,000 | −1,000 then +10,000 | 4,000 → 0 | +6,000 | 0 |
| Months 5–10: pay 6 × 1,000 | −6,000 | 0 | 6,000 → 0 | 0 |

The circle never changes net worth by itself. It only moves money between cash, a receivable and a liability. The one exception is a fee or discount (section 9, Q1).

## 2. Already decided (do not reopen)

1. The expected payout **never** creates a liability or any financial record just because its date arrives. The user must confirm actual receipt (ADR-032 §9, Project Rules [APPROVED]).
2. There is no shared ledger and no collaboration with other members in V1 (2026-12-17).
3. All financial effects go through `FinancialOperationEngine`. Accounts/Ledger own the balances, and the circle record stores no balance (Decision Package B1, B7).
4. Future contributions and the expected payout are Commitments (expectations), not transactions (`commitments.md`).
5. Saving Circle is one of the six Debt Domain modules (`saving_circle`). Its debt-affecting commands (payout recognition, contributions after payout) enter through the Generic Debt Core (B9 pattern).

## 3. Circle record (product-owned metadata, no balances)

- `id`, `bookId`, display name;
- organizer: an external-party counterparty (Decision Package B3). Other members are **not** stored;
- contribution amount C and currency;
- frequency (monthly by default) and the first contribution date;
- number of turns N;
- the user's turn number (expected payout period) and expected payout amount;
- the receivable position account and, after payout, the liability position account (section 5);
- notes.

The record does not store: amount paid so far, outstanding amount, or status flags that duplicate the ledger. "Before payout" and "after payout" are derived from whether a confirmed payout operation exists.

## 4. Operations

All are user-confirmed. None is automatic.

| # | Operation | When | Posting (one balanced operation) |
|---|---|---|---|
| O1 | Create circle | Joining | No financial posting. It creates the circle record and its Commitments (contribution schedule plus expected payout). |
| O2 | Pay contribution (before payout) | Each period before the payout | Dr Circle receivable C / Cr chosen cash or bank account C |
| O3 | Confirm payout received | User confirms actual receipt | Dr receiving cash/bank P / Cr Circle receivable (all paid so far) / Cr Circle liability (P − paid so far). If P ≠ N × C, see Q1. |
| O4 | Pay contribution (after payout) | Each period after the payout | Dr Circle liability C / Cr chosen cash/bank C. Overpayment beyond the outstanding liability is rejected (same rule as C2). |
| O5 | Close or leave the circle | See Q3 | Depends on the answer to Q3 |
| O6 | Correct or reverse | Mistakes | Append-only correction/invalidation through the engine (B8) |

Rules:

- If the user receives the payout in the **last** turn, O3 credits only the receivable and no liability is created.
- If the payout comes in the **first** turn, the whole payout except the first contribution becomes a liability.
- The contribution in the payout month must be recorded **before** O3 in the same period (the app orders them). This keeps the split correct.
- The payout is posted only from O3, never from the Commitment date.
- O3's split (paid so far versus liability) is calculated from the **authoritative receivable balance read inside the same transaction**, not from a UI preview (Decision Package I.3).

## 5. Accounts

- **Receivable account (asset):** "Circle: <name>, money you will get". It holds contributions before the payout. The existing legacy types `savingCircle` and `rosca` already have nature asset and group receivable.
- **Liability account:** "Circle: <name>, remaining to pay". It is created atomically inside O3. The current account-type catalog has **no** saving-circle liability type, so one is needed. This is decided at the governed Phase 3 schema/catalog gate and is not decided here.
- Both accounts are created and owned by the circle workflow. The user sees one "circle" card with its current state, not two technical accounts.

## 6. Commitments and reminders

- The contribution schedule is a Commitment with a schedule rule, producing one occurrence per period and a reminder. It never posts money.
- A missed contribution stays an open occurrence, shown as late. There is no penalty and no automatic posting in V1.
- The expected payout is an informational Commitment (expected inflow). On its date the app asks "Did you receive the circle payout?", which leads to O3. Nothing is posted automatically.
- Safe to Spend treats upcoming contributions like any other Commitment. The detailed reserve rule belongs to the Safe to Spend policy.

## 7. Legacy data

Existing `savingCircle` and `rosca` accounts (asset/receivable) are **not** converted automatically. They follow the same per-account classification as Decision Package C7:

- clear single circle: offer to link it to a new circle record;
- otherwise: keep it as a plain receivable account and send it to migration review.

## 8. Out of scope in V1

Shared ledger, inviting members, being the organizer who manages other members' money, swapping turns between members, penalties or late fees, interest, FX between contribution and payout currency, and automatic posting of anything.

## 9. Questions for the owner

| # | Question | Recommendation |
|---|---|---|
| Q1 | The payout is sometimes less than N × C (organizer's cut, "حق الكاتب", or a discount for an early turn). Should V1 support a payout amount different from N × C? | **Yes, payout less than or equal to N × C only.** The user enters the actual amount received. The difference is posted as an expense ("circle fee") inside O3. A payout above N × C is rejected in V1. |
| Q2 | Can the user hold **two shares** (سهمين) in one circle, paying 2C and receiving two payouts? | **Not in V1.** Each share is entered as a separate circle. Simpler and safe; revisit after launch. |
| Q3 | Leaving or cancelling the circle | **Before payout:** the user records how much was refunded. Dr cash for the refund, Cr receivable for the paid amount, and any shortfall is an expense the user confirms. **After payout:** there is no "leave". The remaining liability is paid with O4, or forgiven through a forgiveness operation like C4. |
| Q4 | Should a contribution be recorded automatically on its date? | **No.** Only a reminder; the user confirms each contribution (`commitments.md`). |
| Q5 | Which account receives the payout and pays contributions? | The user picks it each time, with the last one used as the default. |

## 10. Acceptance tests (when implementation is authorized)

- The example table in §1 end-to-end: balances after each step and zero net-worth change.
- Payout in the first turn and in the last turn.
- The expected payout date passing with no confirmation produces no financial record.
- O3 split re-read inside the transaction. Concurrent contribution plus payout cannot double count.
- O4 overpayment rejected.
- A payout below N × C creates a fee expense; a payout above is rejected (if Q1 is approved).
- Q3 cancel before payout with a full refund and with a partial refund.
- Corrections are append-only. Book and Principal Initiator are present on every operation. Idempotent retry.
- Legacy accounts are not auto-converted.
