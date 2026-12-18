# Credit Card — Debt-Affecting Command Inventory (for the Generic Debt Core adapter)

**Status:** Read-only inventory. No code changed.
**Date:** 2026-12-18
**Source checked:** `origin/feature/drift-cutover` (the target branch). Where `main` (31712e6) differs, it is noted.
**Purpose:** Decision Package B9 and gap I.4. List every entry point that changes Credit Card financial state, so the Generic Debt Core ingress and `CreditCardDebtAdapter` can route all of them without leaving a bypass.

## 1. Financial operations that exist for the card

| Operation | File | Fingerprint namespace |
|---|---|---|
| `CreditCardChargeOperation` | `lib/financial_engine/operations/credit_card_charge_operation.dart` | `credit_card_charge` |
| `CreditCardPaymentOperation` | `lib/financial_engine/operations/credit_card_payment_operation.dart` | `credit_card_payment` |
| `CreditCardFinancingConversionOperation` | `lib/financing/domain/credit_card_financing_conversion.dart` | Not an engine `FinancialOperation`; it writes contract/schedule records (intentional non-financial write, per the 2026-12-17 ledger-writer audit) |
| Correction (generic `CorrectionCommand`) | `lib/services/transaction_application_service.dart` (`_updateViaEngine`) | `correction`; key `correction-v1-<transactionId>` |
| Deletion (generic `DeleteTransactionCommand`) | same file, `delete` | `deletion`; key `delete-v1-<transactionId>` |

Guards: `CreditCardChargeDomainGuard`, `CreditCardPaymentDomainGuard`, and `BalanceDomainGuard` (a card charge skips the liquidity check; a card payment fails on insufficient funds).

## 2. Application entry points (where the adapter must sit)

| # | Entry point | Calls | Routing target |
|---|---|---|---|
| E1 | `TransactionApplicationService.addCreditCardCharge` | `CreditCardChargeOperation` → engine | Adapter command `CardCharge` |
| E2 | `TransactionApplicationService.addCreditCardPayment` | `CreditCardPaymentOperation` → engine | Adapter command `CardPayment` |
| E3 | `TransactionApplicationService.updateCreditCardCharge` | Correction via engine (card-type check) | Adapter command `CardChargeCorrection` |
| E4 | `TransactionApplicationService.delete` (when the transaction is a card charge or payment) | Deletion via engine | Adapter command `CardInvalidation`; the generic delete must refuse card transactions once routing is on |
| E5 | `CreditCardPaymentApplicationService.pay` | E2 | Becomes a thin caller of the adapter |
| E6 | `CreditCardFinancingApplicationService.convertCharge` | `CreditCardFinancingConversionOperation` | Adapter command `CardInstallmentConversion` (command routed through Core; non-financial write model unchanged) |

## 3. UI and controller call sites (to point at the adapter)

| Call site | Uses |
|---|---|
| `lib/controllers/transaction_entry_controller.dart` ~L996 | E3 (edit card charge) |
| same, ~L1011 | E1 (new card charge) |
| same, ~L1336 | E1 (charge inside the installment-purchase flow) |
| same, ~L1379 | E6 (convert to installments in the same flow) |
| same, ~L1424 | E1 (another charge path, likely the down-payment flow) |
| `lib/screens/accounts/liabilities/credit_card_transaction_entry_screen.dart` ~L279, ~L311 | E1 and E6 |
| `lib/screens/accounts/liabilities/credit_card_installment_conversion_screen.dart` ~L181 | E6 |
| `lib/screens/accounts/liabilities/credit_card_payment_screen.dart` ~L70 | E5 |
| `lib/screens/accounts/liabilities/credit_card_transaction_details_screen.dart` ~L239 | E4 |

On `main`, the controller constructs `CreditCardFinancingApplicationService()` directly (~L1183) instead of using the provider, and the charge/expense idempotency keys fall back to time-based values. `feature/drift-cutover` already makes idempotency keys required and uses stable correction/delete keys.

## 4. Gaps and checks before routing is switched on

1. **Charge then convert is two operations:** in the installment-purchase flow (L1336 → L1379) the charge and the conversion are separate calls. That flow is not atomic today. ADR-080 / Decision Package L want one atomic PurchaseGroup creation. The adapter should expose one command for "card purchase with installments".
2. **Generic delete and correct:** E3 and E4 go through generic commands. After routing, the generic paths must refuse card transactions, or be reached only through the adapter. Otherwise they remain a bypass.
3. **Not found, to verify:** whether a generic `addTransfer` to a card liability account, or `addExpense` with a card as source, is blocked. `BalanceDomainGuard` does not show a card-specific block for these. This must be checked and, if open, closed by the adapter gate (B9 test 2).
4. **Refunds:** no card refund operation exists in either branch. B9 lists refund as a V1 card command, so the adapter needs a new `CardRefund` operation, under its own policy, before refunds are offered.
5. **Book and Principal:** none of E1–E6 carry `bookId` or `initiatedByPrincipalId` today (D5-P0-03). The adapter adds them once the foundation work lands.
6. **Regression baseline:** all existing card tests must stay green, unchanged (B9 gate).

## 5. Adapter command list (V1)

`CardCharge`, `CardPayment`, `CardChargeCorrection`, `CardInvalidation`, `CardInstallmentConversion`, `CardPurchaseWithInstallments` (atomic, with an itemized variant per Decision Package L), `CardRefund` (new, needs a policy).
