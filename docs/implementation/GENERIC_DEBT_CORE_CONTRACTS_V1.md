# Wafferly — Generic Debt Core Contracts V1 (D2)

**Document:** `GENERIC_DEBT_CORE_CONTRACTS_V1.md`  
**Version:** D2 / v1.1  
**Original date:** 10 November 2026  
**Revision:** 5 December 2026  
**Status:** Working contract proposal for project-owner review — not an Accepted ADR  
**Architecture:** C — Universal Core + Specialized Modules  
**Owner direction incorporated:** Credit Card is a mandatory Generic Debt Core consumer. Every debt-affecting Credit Card command must be routed through the shared Core, while card-specific commands, guards, and FinancialOperation types remain specialized.  
**Prerequisites:** `GENERIC_DEBT_DOMAIN_BOUNDARIES.md` (D1)  
**Code / DDL changes:** None

---

## 1. Purpose and contract level

This document defines the first proposed contracts between the Generic Debt Core, debt product modules, Books/Identity, Accounts, Commitments/Scheduling, and the Financial Operation Engine.

It is intentionally a **logical/application contract**, not a final Dart API or database schema. Names and shapes below are normative design proposals for review; they are not permission to add tables, change existing Financial Engine classes, or rewrite the Credit Card implementation.

The D2 goal is to answer:

1. What is common enough to be shared?
2. What must remain product-owned?
3. How does a debt request reach the existing single financial writer?
4. How do we preserve Book and identity boundaries?
5. How do we handle retries, partial settlement, corrections, and atomic domain changes?

## 2. Contract decisions proposed by D2

| ID | Proposed decision | Reason |
|---|---|---|
| D2-C01 | Do **not** introduce a universal persisted `Debt` aggregate/table in V1. | The current products already own distinct contract/profile records; a second aggregate risks duplicate lifecycle and balance state. |
| D2-C02 | Use a typed, non-balance-bearing `DebtSourceRef` as the common handle to a product-owned debt source. | The Core needs stable origin identity without owning product records. |
| D2-C03 | Use one common `DebtCommandContext` with mandatory `bookId`, human `principalInitiatorId`, and stable `idempotencyKey`; `actorMemberId` is optional and separate. | Enforces Book isolation and ADR-083 provenance distinctions. |
| D2-C04 | Generic Core validates common invariants and orchestrates; a product adapter creates a product-appropriate `FinancialOperation`. | Prevents generic code from inventing journal logic or product-specific repayment policy. |
| D2-C05 | Current financial position remains exclusively Account/Ledger-derived. | Prevents an independent `DebtBalance` or Member balance. |
| D2-C06 | Generic Core does not own a universal debt lifecycle enum or payment allocation algorithm. | Credit Card and Financing have different accepted lifecycle/allocation rules. |
| D2-C07 | Any product-owned debt metadata mutation required by a financial operation must be part of that operation's execution plan and same durable UnitOfWork. | Prevents financial posting and contract state from diverging. |
| D2-C08 | Commitments/Schedules remain a separate expectation and timing capability. | A future due event is not an executed movement or independent balance. |
| D2-C09 | Every debt-affecting command from every Debt Domain module, including Credit Card charge/purchase and payment/settlement, must enter through Generic Debt Core and be dispatched to a registered product adapter. Credit Card-specific FinancialOperation types and policies remain specialized behind its adapter. | Makes Credit Card a first-class Core consumer without replacing its proven specialist module or creating a parallel command path. |
| D2-C10 | Product adapters must accept strongly typed module-specific command variants in addition to shared payable/receivable/settlement command families. The Core routes but does not reinterpret product semantics. | Credit Card charge is not generic cash borrowing, and a Credit Card payment must remain its own card-specific settlement operation. |

These are proposed D2 design decisions. Owner acceptance is required before implementation.

## 3. Minimal shared vocabulary

### 3.1 Debt direction

Use a Book-relative direction, never a person's identity or a UI category:

- `payable`: the current Book owes a counterparty; financial position is a Liability Account.
- `receivable`: a counterparty owes the current Book; financial position is a Receivable/Asset Account.

The direction describes whose Book is reporting the position. It does not declare legal ownership, guarantee, Member balance, or who initiated the command.

### 3.2 Debt source reference

Proposed logical shape:

```text
DebtSourceRef {
  moduleCode: StableModuleCode,
  sourceId: StableDomainId,
  sourceVersion?: StableVersion
}
```

Rules:

- `moduleCode` identifies the owning Debt Domain product module, not a screen or a shared calculation capability. The proposed distinct codes for the six product types are: `credit_card`, `loan`, `bnpl`, `temporary_debt`, `personal_debt` (Borrowed Money), and `rosca` (Rotating Savings / Saving Circle). These proposed codes must be reconciled with any existing persisted source discriminators before implementation; do not silently remap historical records.
- `financing` / installment mechanics are a shared supporting capability that Loans and BNPL may reuse where their product rules allow; it is not a seventh product type and must not replace `loan` or `bnpl` as the owning source module code.
- Do not use `runtimeType.toString()`, display labels, screen names, or an unqualified ID as the source discriminator.
- `sourceId` identifies a record owned by that specialized module. The Core does not own that record.
- `sourceVersion` is optional and only supplied when the originating module has a meaningful immutable/versioned contract revision.
- This reference is a **handle**, not an outstanding balance, persisted generic Debt entity, or universal lifecycle record.
- A transaction's database `origin_reference` is not yet a sufficient approved mapping by itself. A canonical typed serialization / schema mapping must be approved before a new operation relies on it for durable linkage.

### 3.3 Counterparty reference

Proposed logical sum type:

```text
DebtCounterpartyRef =
    FinancialMemberRef(bookId, memberId)
  | ExternalPartyRef(stablePartyId)
```

Rules:

- A Financial Member reference is Book-scoped and must resolve inside the command's Book.
- An external party is not required to be a Principal, Book Membership, or Financial Member.
- `ExternalPartyRef` is a contract extension point only. The exact external-party persistence model is open under ADR-083; D2 does not authorize an `external_parties` table.
- A display-name snapshot may be used by the product module for historical presentation, but it must not be treated as a stable identity key or as proof of legal identity.
- The counterparty is not the Principal Initiator and is not the Selected Member Actor by default.

### 3.4 Financial position reference

```text
DebtPositionRef {
  bookId: BookId,
  accountId: AccountId,
  direction: payable | receivable,
  currencyCode: CurrencyCode
}
```

The referenced Account is the existing financial-position owner. The Core may validate it through an Account lookup/validation port, but it must not create balances or independently maintain outstanding amounts.

**Open decision:** whether a Personal Debt contract receives its own Account or shares an approved grouped/system position Account. D2 does not decide this. Account provisioning must follow ADR-032/ADR-082 and must be atomic with the operation if the chosen workflow requires Account/Ledger Account creation in the same financial event.

## 4. Command context and identity contract

Proposed logical shape:

```text
DebtCommandContext {
  bookId: BookId,                         // required
  principalInitiatorId: PrincipalId,      // required for V1 human-originated writes
  actorMemberId?: FinancialMemberId,      // optional selected Member Actor
  idempotencyKey: StableOperationKey,     // required
  occurredAt: DateTime,                   // business event time
  sourceChannel: StableSourceCode         // e.g. manual
}
```

Required distinctions:

| Field / concept | Meaning | Must not be used as |
|---|---|---|
| `bookId` | Financial workspace in which the debt is recognized | Current user's identity |
| `principalInitiatorId` | Principal that submitted/authorized the command | Member Actor, counterparty, or Book owner by fallback |
| `actorMemberId` | Optional Book-scoped Member Actor selected in the UI | Principal, counterparty, or financial attribution |
| `DebtCounterpartyRef` | Person/entity on the other side of the debt | Command initiator or access Membership |
| Financial Attribution | Person(s) for reporting/allocation | Actor Member or Principal; remains a separate future contract |

Validation rules:

1. `bookId` must resolve to an active Book.
2. `principalInitiatorId` must be an eligible Principal for the human-originated command under the approved identity/access policy.
3. If `actorMemberId` is present, it must resolve as a Member Actor in the same Book. It is not mandatory for a counterparty to be a Member.
4. No automatic `Book.ownerPrincipalId` fallback is permitted when the actual initiator is unavailable.
5. A background worker/scheduler is not a Principal. Scheduled execution may use only the Principal authorizing the applicable immutable/versioned schedule-rule terms under the approved Gate D2-A policy; scheduled writes remain blocked until that provenance is durably available.
6. Autonomous system-originated writes remain blocked until a typed System Actor contract is separately approved.

### 4.1 Existing-code compatibility gap

In the supplied source snapshot:

- `ExecutionContext` has `idempotencyKey`, commitment/schedule/occurrence references, `actorMemberId`, `source`, and `commandType`; it does **not** yet expose `bookId` or `principalInitiatorId`.
- `FinancialTransactionRecord` carries `actorMemberId` and scheduling fields, but not explicit `bookId` or `initiatedByPrincipalId`.
- The current Hive `Transaction` model has no `bookId` or Principal Initiator field.
- The restored D2 candidate SQL has `transactions.book_id`, `actor_member_id`, and `initiated_by_principal_id`, with same-Book Member/Account references. That SQL is still a candidate and is not wired into the app.

Therefore, D2 requires a **future additive provenance/context alignment** between command, `ExecutionContext`, FinancialOperation fingerprint, `FinancialTransactionRecord`, and the accepted Drift persistence mapping. This is a real integration gate, not an instruction to silently add fields now.

## 5. Shared commands

The Core exposes command families and delegates operation construction to the owning product adapter.

### 5.1 Recognize a payable

```text
RecognizePayableDebt {
  context: DebtCommandContext,
  source: DebtSourceRef,
  counterparty: DebtCounterpartyRef,
  positionAccount: DebtPositionRef(payable),
  receivedIntoAccountId: AccountId,
  amount: Money,
  currencyCode: CurrencyCode
}
```

Meaning: the Book receives funds/value and recognizes that it owes the counterparty.

Illustrative accounting direction only: debit the appropriate Asset Account, credit the Liability Account. The specialized FinancialOperation and Financial Planner own the actual operation and posting details; the Generic Core must not directly create journal lines.

### 5.2 Recognize a receivable

```text
RecognizeReceivableDebt {
  context: DebtCommandContext,
  source: DebtSourceRef,
  counterparty: DebtCounterpartyRef,
  positionAccount: DebtPositionRef(receivable),
  paidFromAccountId: AccountId,
  amount: Money,
  currencyCode: CurrencyCode
}
```

Meaning: the Book transfers funds/value out and recognizes a claim against the counterparty.

Illustrative accounting direction only: debit the Receivable Account, credit the Asset Account. The product FinancialOperation owns posting.

### 5.3 Repay a payable

```text
RepayPayableDebt {
  context: DebtCommandContext,
  source: DebtSourceRef,
  positionAccount: DebtPositionRef(payable),
  paidFromAccountId: AccountId,
  requestedAmount: Money,
  currencyCode: CurrencyCode
}
```

Meaning: the Book pays cash/bank value to reduce an existing payable.

### 5.4 Collect a receivable

```text
CollectReceivableDebt {
  context: DebtCommandContext,
  source: DebtSourceRef,
  positionAccount: DebtPositionRef(receivable),
  receivedIntoAccountId: AccountId,
  requestedAmount: Money,
  currencyCode: CurrencyCode
}
```

Meaning: the Book receives cash/bank value to reduce an existing receivable.

### 5.5 Partial versus full settlement

The shared command accepts the **actual amount being paid/collected now**. It does not infer a full settlement just because a UI button says “Pay”.

The product policy decides:

- whether a partial settlement is allowed;
- how the amount is allocated (fees, interest, principal, installments, or principal-only);
- whether an amount above the applicable obligation is rejected, held, or treated under another approved policy;
- whether early settlement is allowed and how it changes remaining contractual obligations;
- when the product contract is considered settled/closed.

No generic default allocation order or overpayment policy is introduced by D2.

### 5.6 Strongly typed module-specific commands

The shared command families above do not cover every legitimate product action. Some products require domain-specific commands that must retain their native meaning. D2 therefore proposes a common routing envelope around a strongly typed product command:

```text
DebtModuleCommand {
  context: DebtCommandContext,
  source: DebtSourceRef,
  operationCode: StableModuleOperationCode,
  payload: StronglyTypedProductCommand
}
```

`StronglyTypedProductCommand` is a sealed/discriminated set of product-owned command variants, not an untyped `Map`, free-form JSON blob, screen name, or runtime type string.

Examples include:

- Credit Card charge/purchase command;
- Credit Card payment/settlement command;
- loan-specific origination or installment-payment command;
- BNPL purchase-financing or installment-payment command;
- Temporary Debt recognition/settlement command;
- ROSCA actual-payout recognition and post-payout contribution/repayment command.

The Core validates and routes the common envelope. The relevant adapter validates its typed payload and preserves its product-specific semantics. In particular, Credit Card charge must not be coerced into `RecognizePayableDebt`, and Credit Card payment must not be coerced into a generic repayment operation merely to fit the shared vocabulary.

## 6. Product adapter contract

Proposed application-level interface (pseudocode, not a committed Dart API):

```text
DebtProductAdapter {
  moduleCode: StableModuleCode

  validateSource(
    source: DebtSourceRef,
    bookId: BookId
  ) -> DebtSourceValidation

  prepareCommand(
    command: DebtModuleCommand
  ) -> PreparedDebtFinancialOperation

  evaluateSettlementState(
    source: DebtSourceRef
  ) -> ProductSettlementState
}
```

`PreparedDebtFinancialOperation` contains:

- one concrete existing/new `FinancialOperation` instance;
- the matching `ExecutionContext` to be passed to `FinancialOperationEngine.execute`;
- the stable operation identity/fingerprint inputs required by the Financial Engine;
- any product-owned domain mutation(s) required to keep the product contract synchronized with the posting, expressed through that operation's FinancialExecutionPlan.

The same idempotency key must exist in both the operation's embedded context and the engine execution context, consistent with the current `FinancialOperationFingerprint` guard.

The Core must not accept a callback that directly writes to Account, Transaction, Journal, Ledger, Hive, Drift, or a product repository.

## 7. Generic Debt Command Service contract

Proposed responsibilities for `GenericDebtCommandService`:

1. Be the single public command ingress for debt-affecting operations from all six Debt Domain product types.
2. Require an explicit `DebtCommandContext`, typed `DebtSourceRef`, and stable module operation code.
3. Resolve exactly one registered adapter using `DebtSourceRef.moduleCode`; reject unknown modules, mismatched source/module codes, and unsupported command variants.
4. Validate shared Book, identity, Account, currency, positive amount where applicable, and operation-key invariants through read/validation ports.
5. Ask the product adapter to validate the strongly typed product command and all product-specific policy, then prepare the correct concrete `FinancialOperation`.
6. Submit that operation to the existing `FinancialOperationEngine`.
7. Return a mapped result; never claim success before the Financial Engine returns success.
8. Perform no separate post-success write to update debt status or balance.
9. Expose no bypass that lets UI/screens/application services execute debt-affecting module operations directly. The adapter may invoke the module's existing specialized operation internally.

The service does **not**:

- calculate outstanding balance;
- produce journal entries or ledger mutations;
- choose interest, fee, allocation, overpayment, or early repayment policy;
- create a Commitment or advance a ScheduleRule;
- create/delete Accounts as an unbounded CRUD path;
- transition Credit Card or Financing state directly;
- calculate card credit exposure, statement balances, or Financing installment allocations;
- provide its own persistence repository for generic debt balances.

### 7.1 Result contract

The Core may normalize operation outcomes for workflow/UI use, but it must preserve the original Financial Engine result and IDs:

```text
DebtCommandResult {
  status: succeeded | rejected | confirmationRequired | failed,
  source: DebtSourceRef,
  operationId?: StableOperationId,
  transactionIds: List<TransactionId>,
  reason?: StableFailureCode
}
```

This is a presentation/application mapping, not another source of financial state. `outstanding` must not be copied into this result as an authoritative value.

## 8. FinancialOperation / planner / mutation integration contract

The Generic Core does not bypass the current execution pipeline.

```text
Debt workflow
  → GenericDebtCommandService
  → DebtProductAdapter
  → concrete FinancialOperation
  → FinancialOperationEngine
  → Interpreter / Domain Guard / Policy / Planner / Integrity
  → FinancialExecutionPlan
  → mutation handlers inside one FinancialUnitOfWork
```

### 8.1 Product-owned domain mutations

The current Financial Engine plan supports `FinancialMutation`, including `DomainMutation`, and the executor dispatches plan mutations through a handler registry inside a `FinancialUnitOfWork`.

For a future Personal Debt operation, the Personal Debt module may need a product-owned DomainMutation to create/update its agreement/contract state alongside the Transaction and Journal. If such state is required for correctness, it must:

- be planned as part of the same financial operation;
- be handled by a registered mutation handler using the same transaction-scoped unit-of-work context;
- commit or roll back with the financial posting and durable idempotency outcome;
- not be written in a separate `save()` after `FinancialOperationEngine.execute()` succeeds.

This is a **required target behavior**, not evidence that the current in-memory/Hive executor already provides Drift durability. A real SQLite UnitOfWork and persistent idempotency store remain cut-over gates.

### 8.2 Operation registration work for a new product

Every new concrete FinancialOperation must receive explicit support in all applicable registries/boundaries, including:

- operation interpretation/action mapping;
- domain guard / product policy registration;
- planner branch and balanced posting plan;
- stable operation discriminator and canonical fingerprint serialization;
- mutation handler registration for every new mutation type;
- traceability classification and result mapping;
- integration tests through the complete FinancialOperationEngine.

Do not rely on `runtimeType.toString()` as the stable idempotency operation type.

## 9. Book / Account / currency validation port

Proposed common validation port:

```text
DebtContextValidationPort {
  requireActiveBook(bookId)
  requireInitiatorAllowed(bookId, principalInitiatorId)
  requireMemberActorInBook(bookId, actorMemberId) // only when supplied
  requireCounterpartyValid(bookId, counterpartyRef)
  requireAccountInBook(bookId, accountId)
  requireAccountActive(accountId)
  requireAccountNature(accountId, expectedNature)
  requireAccountCurrency(accountId, currencyCode)
  requireSourceBelongsToBook(sourceRef, bookId)
}
```

Common rules:

- All Accounts in one financial operation belong to the same Book.
- The debt source record belongs to that same Book.
- A payable position Account must be a Liability Account.
- A receivable position Account must be an Asset/Receivable Account according to the approved Account classification.
- The cash/bank source/destination Account must be an Asset Account of the expected liquidity classification.
- All posting Accounts have the operation currency. Cross-currency settlement requires a separate explicit FX operation; no silent conversion.
- Archived Accounts are not valid for new origination/settlement unless the product policy explicitly authorizes a historical/correction path.
- The validator checks references; Account creation/provisioning remains with the Accounts application boundary.

The implementation must use same-Book composite keys/foreign keys at the persistence boundary, not rely only on UI filtering.

## 10. Idempotency and canonical request identity

The logical idempotency fingerprint for a Debt command must include at least:

- stable operation discriminator;
- Book ID;
- Principal Initiator ID;
- optional Actor Member ID;
- typed DebtSourceRef including module code, source ID, and version when used;
- direction;
- typed counterparty reference;
- all involved Account IDs;
- exact Money amount and currency code;
- business occurred-at value and relevant operation metadata;
- Commitment / ScheduleRule / Occurrence linkage when the operation is scheduled;
- product-policy inputs that materially affect the result.

Rules:

1. A retry of the same user intent reuses the same idempotency key and the same canonical request.
2. A new intent receives a new key.
3. Same key + same fingerprint returns the stored outcome without a second financial effect.
4. Same key + different fingerprint is an idempotency conflict.
5. The key, request fingerprint, result/receipt, Transaction IDs, and mutation IDs must commit durably with the financial effect under the Financial Engine's SQLite UnitOfWork.
6. A timestamp generated during retry must not silently turn the same logical intent into a different request. Operation IDs and fingerprints must be deterministic from the submitted command identity, not incidental runtime clocks.

**Current compatibility gap:** the existing `FinancialOperationFingerprint` has explicit per-operation serializers and includes `actorMemberId`, but its current contexts do not contain Book ID or Principal Initiator. New operation types need explicit canonical serializers and the accepted Book/Principal fields must flow into the fingerprint before they can be safely executed.

## 11. Lifecycle, settlement and correction boundaries

### 11.1 No universal lifecycle enum

The Core does not persist a single `DebtStatus` enum. It exposes command/result vocabulary only. Product modules remain authoritative for their contractual lifecycle and must map transitions according to their own accepted policies.

In particular:

- Financing retains its separate contract lifecycle and installment/delinquency states.
- Credit Card retains its statement, account, charge, payment and financing states.
- Personal Debt will define its own agreement lifecycle in its module after terms are approved.
- Temporary Debt and ROSCA remain specialized.

### 11.2 Settlement meaning

A settlement command is a request to execute a real financial movement. A product is considered financially settled only when the Account/Ledger position and all product-specific obligations satisfy its policy.

A zero financial balance alone may not be sufficient for contractual closure if fees, unresolved installments, refund/reversal claims, or other obligations remain.

### 11.3 Correction / invalidation / reversal

- Posted financial history is not physically deleted.
- Corrections and invalidations use the approved Financial Engine correction/invalidation path.
- The originating product adapter must determine how a correction affects its agreement, schedule, allocations, or lifecycle.
- Required product state changes must be included in the corrected operation's durable mutation boundary or an explicitly approved recovery protocol; they cannot be silently recomputed in UI.
- A generic debt repayment must not be reversed by simply increasing a cached `outstanding` field.

## 12. Commitments and schedules

- Commitment, ScheduleRule, and ScheduleOccurrence remain owned by the Commitments/Scheduling domain.
- Debt Core may reference an existing Commitment/Schedule when validating a scheduled payment, but it does not own recurrence generation or occurrence progression.
- A manual payment and a scheduled payment share financial principles, but the scheduled path must preserve the approved scheduler recovery protocol.
- A scheduled operation must carry the Principal who authorized the applicable immutable/versioned schedule-rule terms. Until the provenance is durably present and propagated, scheduled writes remain blocked under Gate D2-A.
- A Commitment is an expectation, not proof that a payment occurred and not an independent debt balance.

## 13. Module compatibility contract

| Debt type / module | Common Core use | Module-owned rules that remain outside Core | D2 status |
|---|---|---|---|
| Credit Card | Mandatory command ingress, source/context validation, module routing and idempotency envelope for every debt-affecting card command; adapter prepares the existing card-specific operation | Limit/exposure, charge eligibility, statement lifecycle, payment rules, cycle timing and card-linked financing | Existing specialist module; Core adapter/routing integration required |
| Loans | Common source/context, payable position and repayment command envelope | Formal loan contract, loan lifecycle, contractual interest/fees, schedule and approved loan-specific allocation | First-class module; may reuse Financing / Installment mechanics |
| BNPL | Common source/context and the command routing/settlement envelope | Purchase/merchant context, BNPL plan, provider-specific terms and BNPL lifecycle | First-class module distinct from Loans; may reuse applicable installment mechanics |
| Borrowed Money / Personal Debt | First planned new consumer for payable/receivable recognition and repay/collect command context | Agreement terms, counterparties, approved interest/fees, allocation, early/overpayment and closure | Design target; product policy decisions open |
| Temporary Debt | Common payable/source/settlement context through a dedicated system adapter | Origination trigger, system-account provisioning, insufficient-funds rules and settlement semantics | Not enabled; policy gap remains |
| Rotating Savings / Saving Circle | Common receivable/payable source and actual-payout recognition/settlement context | Group/participation/turns/contributions/payout/partial payout/default/replacement; liability recognition only after confirmed actual receipt | Specialized module; feature phase governed by Product Scope Baseline |

**Mandatory routing rule:** the Generic Debt Core is the only public command ingress for debt-affecting operations from these modules. A Credit Card compatibility adapter that only reads or validates shared context is insufficient. The Credit Card adapter must receive the card command, invoke the existing card-specific guards/policies, prepare the existing `CreditCardChargeOperation` / `CreditCardPaymentOperation` (or another approved card-specific FinancialOperation), and submit it to `FinancialOperationEngine`. No direct UI/service-to-card-operation bypass remains once the integration is enabled.

Financing / Installment calculation and allocation policies are a supporting capability that Loans and BNPL may reuse where approved; they are not a seventh product type and do not merge the two modules.

## 14. First consumer: Personal Debt V1 — scope proposal

The initial consumer should prove only the shared capabilities and avoid expanding into an all-purpose loan product before the Core is validated.

Proposed minimum scenarios:

1. Borrow money: Book receives funds into an Asset Account and recognizes a payable Liability Account.
2. Lend money: Book pays funds from an Asset Account and recognizes a receivable Account.
3. Partial repayment of a payable.
4. Partial collection of a receivable.
5. Full settlement of a payable.
6. Full collection/settlement of a receivable.
7. Retry after process restart and duplicate submission protection.
8. Correction/invalidation behavior through the Financial Engine.

Before Personal Debt implementation, the owner must explicitly decide:

- whether V1 is principal-only or includes interest/fees;
- whether early repayment is permitted;
- overpayment policy;
- account granularity (one position Account per agreement versus an approved shared/category structure);
- whether counterparty must be a Financial Member or may be an external party in the first slice;
- whether repayment schedules are in Personal Debt V1 or deferred.

No policy should be inferred from Credit Card or Financing defaults.

## 15. Explicit current-code gaps discovered in the supplied snapshot

| Area | Supplied implementation | Contract consequence |
|---|---|---|
| `ExecutionContext` | Has `idempotencyKey`, schedule links, `actorMemberId`, source and command type; lacks explicit `bookId` and Principal Initiator | Additive context/provenance alignment required before Debt V1 writes |
| `FinancialTransactionRecord` | Has `actorMemberId` and schedule linkage; lacks explicit Book/Principal fields | Mapper and record alignment required for target schema |
| Hive `Transaction` | Does not carry `bookId` or `initiatedByPrincipalId` | Current Hive model is not the target identity-aware financial record |
| Restored D2 SQL candidate | Includes Book scope, Actor Member, Principal Initiator, typed account FKs, `origin_reference` | Candidate only; not yet proof of accepted schema or app wiring |
| `FinancialOperationFingerprint` | Explicit operation-type switch; no Book/Principal fields in current context serialization | Every new operation requires an explicit stable serializer and updated context inputs |
| `DefaultFinancialPlanner` | Explicit action switch; current operations do not include Personal Debt origination/repayment | New Personal Debt operations need planned actions, guards, plans and tests |
| Mutation pipeline | Supports `FinancialMutation`/`DomainMutation` and registry dispatch | Product state can be included in a plan, but durable behavior depends on real transaction-scoped UnitOfWork and registered handlers |
| Persistence bootstrap | D0 audit found Hive-backed application paths and in-memory UnitOfWork | Do not enable production debt writes until accepted Drift cut-over / durable UnitOfWork |
| Debt query | `DebtQueryService` is a read-only projection based on liability Accounts and Commitments/Schedules | Keep it read-only; do not turn it into Debt Core or a second write repository |
| Credit Card | Existing specialized charge/payment operations, profile, guards, policies, and regression-test areas were present in the inspected snapshot | Existing specialist remains; mandatory Generic Debt Core adapter/routing is a design requirement and is not claimed implemented by this source snapshot |

## 16. D2 decisions still requiring explicit owner approval

These are blockers to implementation, not necessarily blockers to the design direction:

1. Approve or reject D2-C01: no universal persisted Debt aggregate in Core V1.
2. Approve the `DebtSourceRef` discriminator and its canonical persisted serialization strategy.
3. Approve counterparty support in V1: Financial Member only, or Financial Member + external party reference.
4. Decide Personal Debt V1 interest/fees/early repayment/overpayment behavior.
5. Decide per-agreement versus shared/category Accounts for Personal Debt positions.
6. Decide whether Personal Debt commitments/schedules are in V1.
7. Approve how Book ID and Principal Initiator enter the existing Financial Operation/transaction/fingerprint path, consistently with ADR-083 and the accepted Drift design.
8. Define how product-owned DomainMutations are included in FinancialExecutionPlan and persisted atomically under the real Drift UnitOfWork.
9. Reconcile `origin_reference` in the D2 candidate SQL with the typed `DebtSourceRef` contract; do not silently serialize an untyped string.

## 17. D2 exit criteria

D2 is ready for owner approval when:

- the no-universal-Debt-table decision is explicit;
- source and counterparty identity contracts are unambiguous;
- the context cleanly separates Book, Principal Initiator, Selected Member Actor and counterparty;
- payable/receivable recognition and repayment/collection command families are clear;
- generic versus specialized policy ownership is explicit;
- FinancialOperationEngine remains the only financial writer;
- atomic workflow metadata updates and idempotency are specified;
- all debt-affecting Credit Card commands enter through Generic Debt Core and its registered adapter;
- Credit Card-specific guards, semantics, FinancialOperation types, and regression behavior remain intact;
- all unresolved Personal Debt and persistence decisions are listed without hidden assumptions.

No code, DDL, Hive model, Drift schema, or canonical ADR is changed by this D2 document.