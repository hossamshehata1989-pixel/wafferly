# Financing Fee and Insurance Contract — Loans V1

**Status:** Proposed. The owner approved the direction on 2026-12-17 (Debt Engine Owner Decision Package, A5, A6 and D2 as revised). This text still needs review.
**Date:** 2026-12-17
**Related:** ADR-052, ADR-053 (+ Addendum 01), ADR-054 (allocation order), ADR-082 (posting authority), `FINANCING_MVP_SCOPE_V1_3-APPROVED.md` §2.4, `FINANCING_MVP_SCOPE_AMENDMENT_01_FLAT_RATE_2026-12-17.md`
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
- Allocation order: insurance sits in the **fees tier** of ADR-054 (`Fees/Insurance → Interest → Principal`), so ADR-054 itself does not change.
- Future insurance components are contractual expectations, not a liability today. This follows ADR-053's rule for future interest.
- When an installment is paid, the insurance part posts as insurance expense. The interest part posts as interest expense, and the principal part reduces the liability.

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
  - rejection of disallowed type/timing combinations, for example insurance deducted from disbursement.

## 7. Out of scope in V1

- Late fees and penalty assessment (FIN-MVP).
- Early settlement fees (FIN-MVP §3).
- Fees charged as a percentage that the app calculates. V1 takes amounts the user enters from the contract.
- `otherContractualFee` in the loan screen.
