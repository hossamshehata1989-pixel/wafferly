# ADR-058 Addendum 01 — Refund-Caused, Provider-Entered Schedule Revision

**Status:** Accepted by the owner on 2026-12-18 12:35 Cairo, after ChatGPT's final review. Accepting this document does not authorize code or schema changes; the migration and implementation gates still apply. Previous status: Proposed (rev 2: settled-row wording and test 9 per ChatGPT final review of dc6ea1a)
**Date:** 2026-12-18
**Amends:** ADR-058 (Financing Contract Rescheduling / Restructuring Policy)
**Owner decision (Hossam, 2026-12-18):** excluding provider plan changes after a refund would block users. When a bank or BNPL provider changes the installments because of a merchant refund, the user enters the provider's new installments manually.
**Related:** ADR-052, ADR-053 + Addendum 01 (ComponentSource), ADR-061, ADR-063, FIN-MVP V1.4 + Amendment 02, `CREDIT_CARD_REFUND_POLICY_2026-12-18.md` (rev 4), Generic Debt D1/D2

## 1. Decision

ADR-058 gains one narrow event kind: **refund-caused, provider-entered schedule revision** ("revision"). It is a rescheduling (ADR-058 §3A), never a restructuring (§3B).

| ADR-058 rule | For this revision |
|---|---|
| §4 historical immutability, §5 explicit effective date, §17 versioning, §18 stable identity, §19 future schedule replacement, §20 financial truth boundary, §21 atomicity | **Apply unchanged.** |
| §8 principal recalculation, §9 interest recalculation, §10–12 recalculated schedules and principal reconciliation | **Do not apply.** Wafferly calculates nothing. The provider's schedule is entered as the provider shows it. |
| §6 eligible installments | Narrowed by §3 below. |

## 2. What the revision is and is not

- It is caused by exactly one refund operation (`card_refund` or `bnpl_refund`) and references it.
- It changes **future contractual expectations only**. It creates no journal, no transaction and no ledger posting. It does not change Accounts or the financing liability. The refund operation already changed financial truth.
- It never changes the original contract's principal or historical terms. The contract stores no mutable outstanding balance to make the revised schedule fit.
- It is **not** used for a new rate, fee capitalization, new principal, overdue roll-in or a new financing agreement. Those are restructuring and stay out of V1.
- It cannot reduce what the user owes. If the provider confirms that principal or another amount owed was waived, that is a separate authorized financial operation through the Financial Operation Engine (for example debt forgiveness, C4), not a revision.

## 3. Eligible rows

1. Only rows that are due on or after the effective date, **fully unpaid**, and **not overdue** at the time of the revision are superseded.
2. **Settled rows** are preserved unchanged as historical records and are **not** outstanding obligations. Rows with **any** effective payment allocation (partial included) and **overdue unpaid** rows are kept unchanged; any remaining unpaid amount on them continues to be an obligation. The revised schedule starts after the latest retained row, with no overlap.
3. The effective date is explicit and not inferred from the clock (ADR-058 §5). It must not be earlier than the latest kept row's due date.

## 4. Inputs and validation

Inputs: contract, causing refund, effective date, and the provider's future rows (the list may be **empty** when the refund cleared the whole remaining obligation) (each a due date and an installment amount; optionally a principal / interest / fee split if the provider shows one).

Hard validations (reject):
- each amount (if any rows) > 0, in the contract currency, with the currency's precision;
- dates valid, strictly increasing, no duplicates, none before the effective date;
- the new version does not overlap any active version or any kept row;
- no superseded row has an effective payment allocation;
- the causing refund exists, is committed, belongs to the same contract, Book and currency;
- `ComponentSource` per row is `providerConfirmed` (provider gave a reliable split) or `totalOnly`. **`wafferlyCalculated` is not allowed** for a revision.

Consistency check (warning only, never a block, never a write-off):
- `providerConfirmed` rows: compare the sum of future principal components with the current effective outstanding financed principal.
- `totalOnly` rows: compare the sum of future installments plus the unpaid remainder of retained rows with the current outstanding financed amount, labelled as **approximate** ("includes interest or fees, not an exact match").
- If the new figure is lower, show the difference and require explicit confirmation. The liability stays unchanged. The UI says that a real waiver needs to be recorded separately.

## 5. Identity, provenance, routing

- Stable revision id (ADR-058 §18), separate from the refund's operation id.
- Book, Principal Initiator, contract id, causing refund operation id, effective date, old version id and new version id.
- Durable idempotency: a retry with the same idempotency key returns the same revision and never creates a second version.
- Routed as a typed command through the Generic Debt Core to the product adapter (`CreditCardDebtAdapter` for converted card charges, `BnplDebtAdapter` for BNPL). There is no direct UI-to-repository write.
- Domain-only atomicity: the new version, the superseded marks and the idempotency record commit in one Drift transaction or not at all. Because there is no financial posting, the D-13 transaction result is empty; the command result is the revision id and the new version id.

## 6. Required tests

1. Revision with 778 × 9 after a refund: only fully unpaid, non-overdue future rows are superseded; old version kept; rows `totalOnly`; no journal created.
2. A partially paid row and an overdue row are kept; the revision starts after them; overlap is rejected.
3. Invalid inputs rejected: zero or negative amount, wrong currency, unordered or duplicate dates, date before effective date, `wafferlyCalculated` source.
4. Lower total: requires confirmation; liability unchanged.
5. Duplicate submit with the same key creates one version.
6. Original contract principal and terms unchanged after revision.
7. Routing: Core routes to the correct adapter; no direct write.
8. A closed card statement is unchanged by the revision.
9. A settled row is preserved unchanged and is excluded from the outstanding-obligation figure used in the consistency check; the unpaid remainder of a partially paid row is included.
