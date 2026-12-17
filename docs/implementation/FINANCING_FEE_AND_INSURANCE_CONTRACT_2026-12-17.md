# Financing Fee and Insurance Contract — Loans V1

**Status:** Accepted by the owner on 2026-12-18, after the ChatGPT technical review. Accepting this document does not authorize code or schema changes; the migration and implementation gates still apply.
**Date:** 2026-12-17
**Related:** ADR-052, ADR-053 (+ Addendum 01), ADR-054 (allocation order), ADR-082 (posting authority), `FINANCING_MVP_SCOPE_V1_4-APPROVED.md` (fees section), ADR-054 Addendum 01, ADR-083 §2.7, `FINANCING_MVP_SCOPE_AMENDMENT_01_FLAT_RATE_2026-12-17.md`
**Code, schema or ADR status changes made by this document:** None.

## 1. Problem

`lib/financing/domain/financing_schedule_generator.dart` takes one `fees` value and adds it to **every** installment (`installmentFees = effectiveFees`, `amount = payment + installmentFees`). If the loan screen passed a one-time issuance fee of EGP 2,000 on a 36-installment loan, it would schedule EGP 72,000 of fees. The 2026-11-22 full audit (§8.1) also recorded this.

Checked on 2026-12-17: the generator has **no production caller**. Only `test/financing/financing_schedule_generator_test.dart` calls it. Credit card financing conversion builds its drafts separately with `fees: Money.zero`. So correcting the generator does not change any existing user data.

## 2. Charge model: two separate dimensions

Each charge on a loan contract has a **type** and a **timing**. Only the combinations the owner chose (A5) are allowed in V1.

| Charge type | Allowed timing | Default |
|---|---|---|
| `issuanceFee` | `oneTimeUpfront`, `deductedFromDisbursement` | `oneTimeUpfront` |
| `insurancePremium` | `oneTimeUpfront`, `perInstallment` | `oneTimeUpfront` |
| `otherContractualFee` | Not offered in the V1 loan screen. It may be added later only with an explicit contractual basis (FIN-MVP §2.4). | — |

Rules:

- Each charge is a separate contract line with its own type, timing, amount, currency and capture source. Its basis is "entered by the user from the loan contract", or later "imported".
- Insurance stays identifiable as insurance everywhere. It is never merged into a generic fee.
- Amount meaning is explicit in the UI. For `perInstallment` insurance, the field means **the amount per installment**, not a total to be divided.
- Each charge has the same currency as the contract.

## 3. Accounting and schedule treatment

All postings go through `FinancialOperationEngine`. Nothing here is written directly.

Every origination and payment operation must:
- use one explicit Book, with every Account in that same Book (ADR-082);
- use the contract currency, balanced per currency;
- carry the authorized Principal Initiator (`initiated_by_principal_id`), kept separate from `actor_member_id` (ADR-083 §2.7). For a scheduled operation, the initiator is the Principal who authorized the applicable schedule-rule version, never the background scheduler.

These are acceptance conditions. They depend on the shared foundation work (Decision Package B6/B7).

### 3.1 Issuance fee — `oneTimeUpfront`

- **Not** part of any installment.
- At origination, the user picks the account it was paid from. The posting debits expense (category: loan fees) and credits that liquidity account.
- The loan liability is the full principal.

### 3.2 Issuance fee — `deductedFromDisbursement`

- **Not** part of any installment.
- At origination, one balanced operation:

| Line | Debit | Credit |
|---|---|---|
| Amount actually received | Bank/cash: principal − fee | |
| Fee | Expense (loan fees): fee | |
| Loan | | Loan liability: full principal |

- The summary shows both "loan amount" (principal) and "amount you received" (principal − fee).
- Validation: the fee must be less than the principal.

### 3.3 Insurance — `oneTimeUpfront`

Same as 3.1, but the expense category is insurance (loan insurance). It is not part of any installment.

### 3.4 Insurance — `perInstallment`

- Each scheduled installment has an **insurance component**, separate from principal, interest and fees.
- Installment amount = principal + interest + insurance (+ any per-installment fee, which V1 does not have).
- Allocation order: insurance takes **first-tier priority together with fees** (`Fees + Insurance → Interest → Principal`). This is made explicit in `ADR-054-ADDENDUM-01-INSURANCE-IN-FIRST-ALLOCATION-TIER-2026-12-17.md`. The allocation result keeps insurance and fees as separate amounts. Insurance is never stored as a generic fee and never posted to the loan-fees category.
- Future insurance components are contractual expectations, not a liability today. This follows ADR-053's rule for future interest.
- When an installment is paid, the insurance part posts as insurance expense. The interest part posts as interest expense, and the principal part reduces the liability.

### 3.5 Total-only plans (manual installment)

When the plan is **total-only** (the user entered the lender's installment with no reliable breakdown):

- The entered installment is the **complete aggregate obligation**. It is assumed to already include any per-installment insurance.
- **No separate `perInstallment` insurance component is added or allocated.** The screen hides or disables "insurance with each installment" for total-only plans. The installment is never silently increased (for example, 7,000 + 300 = 7,300).
- Payments are allocated against the aggregate total only (FIN-MVP V1.4).
- One-time insurance and the issuance fee (either timing) are still allowed, because they are outside the installment.

## 4. No double counting

- A one-time charge is recognized once, at origination, and never appears in the schedule.
- A `perInstallment` insurance component is recognized only through installment payments. If SMS or a manual entry later describes the same charge, it is linked to the scheduled component and not recorded again (FIN-MVP §2.4).
- `deductedFromDisbursement` is never also recorded as a separate payment from an account.

## 5. Loan summary (owner decision A6)

| Line | Value |
|---|---|
| Loan amount (principal) | contract principal |
| Amount received | principal, or principal − issuance fee if deducted |
| Total interest | sum of interest components (or "not available" for total-only plans) |
| Issuance fee | one-time amount |
| Insurance | one-time amount, or per-installment amount × number of installments |
| **Total you will pay** | principal + total interest + issuance fee + total insurance |
| Monthly installment | first-row installment; the last row may differ by rounding |

"Total you will pay" always includes interest. The old "total commitment = principal + fees" figure is removed.

For a total-only (manual installment) plan: total you will pay = installment × count + one-time charges. The interest line shows "not available" instead of being invented.

## 6. Generator change (when implementation is authorized)

- Replace `Money? fees` with an explicit list of per-installment charge components. Only `perInstallment` insurance is allowed in V1.
- One-time and deducted charges are not passed to the generator at all.
- Existing generator tests that pass `fees` are updated to pass an explicit per-installment component. Their expected per-row results stay the same, which proves behaviour is preserved where it was intended.
- New tests:
  - a one-time fee never appears in rows;
  - per-installment insurance appears in every row;
  - deducted-from-disbursement posting is balanced (debits = credits);
  - summary totals for reducing, flat and total-only plans;
  - rejection of a deducted fee ≥ principal;
  - rejection of disallowed type/timing combinations, for example insurance deducted from disbursement;
  - a total-only plan rejects per-installment insurance and never changes the entered installment;
  - the allocation result keeps insurance and fee amounts separate;
  - operations carry Book and Principal Initiator, and cross-Book accounts are rejected.

## 7. Out of scope in V1

- Late fees and penalty assessment (FIN-MVP).
- Early settlement fees (FIN-MVP §3).
- Fees charged as a percentage that the app calculates. V1 takes amounts the user enters from the contract.
- `otherContractualFee` in the loan screen.
