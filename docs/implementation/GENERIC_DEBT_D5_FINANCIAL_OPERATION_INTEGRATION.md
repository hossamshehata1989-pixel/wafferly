# Wafferly — Generic Debt D5 Financial Operation Integration

**Stage:** D5-A — Integration design and readiness gate  
**Version:** 1.1  
**Original date:** 10 November 2026  
**Revision:** 5 December 2026  
**Status:** Design proposal for owner review; production financial integration is **blocked** pending the P0 prerequisites in the companion blocker register.  
**Architecture:** C — Universal Debt Core + Specialized Modules  
**Scope:** Personal Debt is the first new Generic Debt command family specified for D5. Credit Card remains specialized but is a mandatory Generic Debt Core consumer through a required adapter; this document does not authorize production routing or financial writes before the migration gates close.

---

## 1. Purpose

D5 defines how Personal Debt commands are intended to enter Waffer's single Financial Operation Engine and become posted Transaction + Journal + Ledger effects.

This is not permission to add direct Ledger writes, bypass the Financial Operation Engine, add Drift tables, or ship a memory-backed financial operation. The current source snapshot has not yet satisfied the accepted Drift/SQLite atomicity boundary.

D5 is divided into:

- **D5-A — Design:** command-to-operation mapping, posting semantics, provenance and transaction requirements. This document completes that design pass.
- **D5-B — Executable integration:** operation classes, planner, guards, persistence mutations and tests. D5-B remains blocked until the P0 gate is met.

## 2. Source snapshot reviewed

Reviewed against the project ZIP supplied in this conversation (`ZIP(20261109-212723).zip`) and the D3/D4 domain packages already added and tested by the project owner.

Relevant source evidence:

- `FinancialOperationEngine` is the existing command boundary.
- `DefaultFinancialInterpreter` and `DefaultFinancialPlanner` currently have Credit Card and general Transfer paths, but no Personal Debt operation/action branch.
- `FinancialOperationFingerprint` uses exhaustive operation-type/context/data switches and currently has no Personal Debt cases.
- `ExecutionContext` has no `bookId` or `initiatedByPrincipalId`.
- `FinancialTransactionRecord` has no `bookId`, `initiatedByPrincipalId`, or typed debt source reference.
- The only `FinancialUnitOfWork` implementation found in the application source is `MemoryFinancialUnitOfWork`; bootstrap wires it into `DefaultFinancialExecutor`.
- `IdempotencyGuard` persists successful results through `IdempotencyStore` after its action returns. The supplied production bootstrap uses `HiveIdempotencyStore`; this save is outside `DefaultFinancialExecutor`'s UnitOfWork callback.
- The supplied Drift SQL files are candidate/probe artifacts, not evidence of a live application Drift repository or Drift-backed UnitOfWork.

The detailed P0 register is in `GENERIC_DEBT_D5_BLOCKER_REGISTER.md`.

## 3. Ownership boundaries

| Responsibility | Owner |
|---|---|
| Borrow/lend agreement terms and counterparty | Personal Debt Module |
| Shared Book-relative payable/receivable validation | Generic Debt Core |
| Account existence, Book, Nature, lifecycle and currency checks | Financial Operation application guards / Account validation ports |
| Financial command validation and execution | FinancialOperationEngine |
| Posting plan and Journal/Transaction mutations | Financial Planner |
| Durable all-or-nothing commit | Drift-backed FinancialUnitOfWork |
| Authoritative position/balance | Book Account + Posted Ledger Entries under ADR-082 |
| Display projections | DebtQueryService / read models; never an independent balance |

The Generic Debt Core must not own a `DebtBalance`, Member balance, or a parallel settlement ledger.

## 4. Proposed operation family

Personal Debt should enter the existing Financial Operation Engine through four stable, explicitly discriminated operation intents:

1. `personal_debt_borrowing_recognition`
2. `personal_debt_lending_recognition`
3. `personal_debt_repayment`
4. `personal_debt_collection`

They may be implemented as four concrete `FinancialOperation` classes or one sealed operation family with four stable variants. The selected Dart shape must not affect the stable persisted operation discriminator.

Every variant must carry, directly or via an immutable nested context:

- Book ID;
- Principal Initiator ID;
- optional Selected Member Actor ID;
- stable idempotency key and operation namespace;
- typed Personal Debt `DebtSourceRef` / agreement ID;
- position Account ID;
- movement/settlement Asset Account ID;
- exact `Money` amount and currency;
- transaction metadata and event time;
- counterparty reference needed by the product-owned agreement record.

The operation must not treat `DebtCounterpartyRef`, `actorMemberId`, `principalInitiatorId`, and financial attribution as interchangeable.

## 5. Posting matrix

All four operations are balance-sheet movements. None is an Expense or Income merely because cash moves.

| Operation | Debit | Credit | Account meaning |
|---|---|---|---|
| Borrowing recognition | Cash/Bank Asset | Personal Debt Liability | Cash received; Book obligation increases |
| Lending recognition | Personal Debt Receivable Asset | Cash/Bank Asset | Cash paid; Book claim increases |
| Repayment | Personal Debt Liability | Cash/Bank Asset | Obligation decreases; cash decreases |
| Collection | Cash/Bank Asset | Personal Debt Receivable Asset | Cash received; claim decreases |

The amounts on each side must be exactly equal, positive and in the same currency. No category Expense/Income line is created by these principal-only operations.

### 5.1 Normal-side handling

Do not copy the current Hive Credit Card convention (signed-negative liability balances) into Generic Debt.

ADR-082 establishes Book Account balances from Posted Ledger Entries using the mapped Ledger Account's `normal_side`. Generic Debt must query an outstanding position using that canonical normal-side logic. It must not blindly apply `abs(balance)` or infer meaning from sign alone.

### 5.2 Transaction event representation

The D2 candidate schema permits `transaction_type = 'debt'` and has `source_code` and `origin_reference` columns. That is a useful candidate boundary, but it does not prove that the current Hive `Transaction` model or `FinancialTransactionRecord` has the same semantics.

Before implementation, approve one canonical mapping for:

- stable transaction type (`debt` or an explicitly versioned event type);
- stable `source_code` per operation variant;
- `from_account_id` / `to_account_id` semantics for each operation;
- typed source/agreement reference serialization;
- Principal Initiator and Selected Member Actor persistence.

Do not use a free-form note or display name as the durable agreement reference. Do not rely on `origin_reference` until its versioned encoding and round-trip tests are approved.

## 6. Agreement persistence and atomic participants

`PersonalDebtAgreement` is product-owned contractual metadata. It carries no outstanding balance or independent settlement state.

For first recognition, its durable representation must be created/linked atomically with the financial recognition operation. Otherwise a crash could leave an orphan agreement or a posted liability with no durable agreement source.

For each recognition operation, the required atomic participant set is expected to include:

1. validated same-Book Book/Principal/Member/Account references;
2. durable Personal Debt agreement/source record (if this is the first recognition);
3. Transaction event/provenance record;
4. Journal and balanced Ledger Entries;
5. durable idempotency receipt and replay result.

For repayment/collection, the required atomic participant set is expected to include:

1. current position/outstanding revalidation inside the write transaction;
2. Transaction event/provenance record;
3. Journal and balanced Ledger Entries;
4. durable idempotency receipt and replay result.

Traceability follows ADR-041/ADR-075's separate failure semantics. A trace adapter failure after a committed financial success must not turn that success into a reported financial failure.

## 7. Overpayment and concurrent settlement

D4's `PersonalDebtPositionSnapshot` is a preview/validation input only. It can become stale between user preview and execution.

A D5 operation must re-read the relevant posted position after the SQLite write transaction has been acquired and before posting the settlement. The re-read and the settlement posting must use the same transaction-scoped database context.

A pre-transaction Domain Guard check is useful for early feedback but is not sufficient to prevent two concurrent payments from both passing against the same prior balance.

The write path must reject:

- an already-zero position;
- a payment/collection greater than the current outstanding amount;
- Book or currency mismatch;
- a non-asset movement/settlement Account;
- a position Account with the wrong Nature/direction;
- archived, missing or cross-Book Accounts.

## 8. Account granularity gate

D4 recommends one dedicated financial-position Account per Personal Debt agreement so that each agreement can be independently settled and reconciled without a second sub-ledger.

This recommendation is not yet an accepted product/schema decision. D5-B must not assume that several agreements can share one Account while using the whole Account balance as each agreement's outstanding balance.

Before executable integration, approve one of these models:

- **Model A — one position Account per agreement:** simple per-agreement outstanding read from that Account's Book Ledger balance; account creation and first recognition must be atomic where created on demand.
- **Model B — shared position Account:** requires a durable, typed agreement-to-posted-effect allocation/attribution model so an agreement-specific outstanding amount can be derived without inventing a second writable balance.

Model A is the current D4 recommendation, not an accepted final decision.

## 9. Idempotency contract

The current in-memory in-flight coalescing is not a durable atomicity guarantee.

The target durable idempotency scope should align with the candidate SQL key:

`(book_id, operation_namespace, idempotency_key)`

The canonical fingerprint must include, at minimum:

- stable operation discriminator;
- Book ID and Principal Initiator ID;
- source module + agreement/source ID + optional source version;
- operation variant/direction;
- position and movement/settlement Account IDs;
- exact decimal amount and currency;
- counterparty identity reference (where part of the command);
- Selected Member Actor ID (nullable);
- immutable event time and relevant transaction metadata.

The idempotency receipt and ordered result references must commit in the same SQLite transaction as Transaction + Journal + Ledger effects. Same scoped key/same fingerprint replays the original successful result. Same scoped key/different fingerprint conflicts with no financial writes.

## 10. Credit Card mandatory Core integration and compatibility

Credit Card remains a specialized product module, but it is **not an independent Debt Engine or an optional compatibility-only participant**. Every debt-affecting Credit Card command must enter through the Generic Debt Core and its registered `CreditCardDebtAdapter`.

Required command route:

```text
Credit Card command / UI intent
  → GenericDebtCommandService
  → CreditCardDebtAdapter
  → shared Book / Principal / Actor / source / idempotency validation
  → existing Credit Card-specific guards and policies
  → existing CreditCardChargeOperation / CreditCardPaymentOperation
     (or another approved card-specific FinancialOperation)
  → FinancialOperationEngine
```

The adapter must preserve the native card semantics:

- A card purchase/charge is not coerced into generic cash borrowing or a generic `RecognizePayableDebt` posting shape.
- A card payment is not represented as a negative charge and is not coerced into a generic repayment operation; it remains the existing `CreditCardPaymentOperation` or its approved successor.
- Credit-limit/exposure, statements, billing cycle, due-date, card-linked financing, payment allocation, and closure rules remain owned by the Credit Card/Financing specialist modules.
- The Generic Debt Core owns the mandatory ingress, common context validation, module routing, and common operation identity envelope. It does not own card balance, available credit, statement balance, or credit exposure.
- UI/screens/application services must not invoke debt-affecting Credit Card FinancialOperations directly around the Core. The adapter is the authorized bridge to those existing operations.
- Read-only statement presentation and non-financial profile configuration may remain in the Credit Card module; this does not create an exception for financial commands.

The migration to this routed entry point must be additive at the specialist-policy level and protected by the complete existing Credit Card regression suite. A compatibility adapter that merely validates context but leaves charge/payment entry points outside the Core is not sufficient.

## 11. Required implementation order after blockers clear

1. Complete and accept target-stack compatibility, the Drift/SQLite UnitOfWork, and durable idempotency gates (Gates C, A, and B).
2. Align Financial Engine execution context, transaction records, and fingerprints with Book + Principal Initiator provenance under ADR-082/083.
3. Implement the Generic Debt Core command ingress and registered module-adapter dispatch contract; prohibit public debt-command bypasses.
4. Integrate the Credit Card adapter through that ingress while preserving its existing specialized operations and guards; prove the Credit Card Core-integration and regression gates.
5. Approve Personal Debt agreement persistence and canonical source-reference encoding.
6. Approve Personal Debt position Account granularity (Model A or Model B).
7. Add the four Personal Debt operation variants and their stable fingerprint discriminators.
8. Add product-specific Domain Guards and transaction planner branches.
9. Add in-transaction settlement revalidation/preconditions.
10. Include agreement, transaction, journal, ledger, and durable receipt mutations in the same SQLite UnitOfWork.
11. Run D3/D4 tests, new D5 tests, the Generic Debt Core routing tests, and the complete Credit Card regression suite.
12. Run restart/retry/concurrency/fault-injection tests against real SQLite before declaring production integration complete.

## 12. Exit criteria

D5 is **not complete** merely when operation classes compile. It can be closed only when:

- all four posting directions are proven against Account normal sides;
- transaction source and event semantics round-trip through the persisted schema;
- all references are Book-scoped and Principal Initiator provenance is durable;
- agreement creation and financial posting are atomic;
- settlement revalidation prevents concurrent overpayment;
- Ledger, Transaction and idempotency receipt commit or roll back together;
- same-key replay/conflict works after process restart and under concurrent calls;
- no direct Hive write or memory-only UOW is used for production financial writes;
- every debt-affecting Credit Card command is dispatched through the Generic Debt Core adapter, with no direct UI/service bypass;
- Credit Card charge/payment semantics and specialist policies remain unchanged, and the complete Credit Card regression suite remains green.

**Current result:** D5-A design is documented. The mandatory Credit Card adapter/routing requirement is now explicit, but it has not been demonstrated as implemented by this document. D5-B production integration remains blocked by the P0 items in `GENERIC_DEBT_D5_BLOCKER_REGISTER.md`. This revision changes the design contract only; it does not close Gates A/B/C or authorize production writes.