# Wafferly — Generic Debt Domain Boundaries (D1)

**Document:** `GENERIC_DEBT_DOMAIN_BOUNDARIES.md`  
**Version:** D1 / v1.1  
**Original date:** 10 November 2026  
**Revision:** 5 December 2026  
**Status:** Working design for project-owner review — not an Accepted ADR  
**Decision direction:** C — Universal Core + Specialized Modules  
**Owner direction incorporated:** Every debt type, including Credit Cards, is a first-class consumer of the shared Generic Debt Core. Credit Card policies remain specialized; its debt-affecting commands may not use an independent command-entry path.  
**Baseline reviewed:** `ZIP(20261109-212723).zip`, ADR-032, ADR-082, ADR-083 and the Gate D2-A approved policy package in the supplied project snapshot.  
**Code changes:** None  
**DDL / migration changes:** None

---

## 1. Purpose

This document defines the domain boundaries for Wafferly's Generic Debt Engine before defining concrete contracts, persisted models, or implementation code.

The objective is to introduce reusable debt capabilities without:

- replacing or rewriting the existing Credit Card specialist module; Credit Card must nevertheless be integrated as a first-class Generic Debt Core consumer, not operate through a parallel debt-command path;
- absorbing Financing-specific rules into a generic abstraction;
- duplicating Accounts, Transactions, Ledger, Commitments, or Schedule state;
- creating a second debt-balance source;
- violating the new Principal / Book / Financial Member boundaries;
- adding speculative Drift tables while Hive-to-Drift cut-over is still in progress.

This is a boundary document. It does **not** approve a final class model, table schema, API signatures, or financial posting implementation.

## 2. Executive decision

Retain architecture **C — Universal Core + Specialized Modules**.

The Generic Debt Core is a shared domain/application capability for common debt concepts and workflows. It is not a replacement for the product-specific engines, and it is not a financial ledger or balance calculator.

```text
                         Wafferly Debt Domain
                                  |
                         Generic Debt Core
              mandatory shared command ingress + routing
                                  |
       +------------+-------------+-------------+------------+
       |            |             |             |            |
  Credit Card    Loans          BNPL       Temporary Debt  Borrowed Money
   Adapter      Module         Module        Module          Module
       |            |             |             |            |
       +------------+-------------+-------------+------------+
                                  |
                        Rotating Savings Module
                                  |
               Product-specific policies / operations
                                  |
                      FinancialOperationEngine
                         sole financial writer
                                  |
                      Transaction + Journal
                                  |
                           Posted Ledger
                                  |
                    Book-scoped Account balances
```

Every debt-affecting command from any of the six product types enters through the Generic Debt Core. The selected module adapter retains product-specific validation and prepares the appropriate operation. The Core does not force every product into one generic posting shape.

Supporting domains retain their separate responsibilities:

- **Accounts / Ledger:** authoritative financial position.
- **FinancialOperationEngine:** validates and executes financial operations and writes financial truth.
- **Commitments / Scheduling:** future expected events and execution timing.
- **DebtQueryService:** existing read-only debt summary/dashboard projection.
- **Books / Identity:** financial workspace, application identity, access and person representation.

## 3. Core domain boundaries

### 3.1 Generic Debt Core owns

The Generic Debt Core may own or coordinate genuinely shared debt-domain behavior:

1. Common debt vocabulary and direction (what the current Book owes versus what is owed to the Book).
2. Common debt-origin/source identity and a typed link to the specialized product/workflow that originated the debt.
3. Common counterparty role concepts, without assuming every counterparty is a Wafferly user or Financial Member.
4. Common debt workflow command boundaries, such as recognizing a borrowing/receivable and requesting a repayment or settlement.
5. Generic validations that are truly invariant across products: Book scope, positive amount, currency compatibility, valid source/target financial Accounts, and operation identity.
6. Delegation to product-specific policy for allocation, interest, fees, contractual state transitions, excess payments, and closure conditions.
7. Shared integration contracts with the FinancialOperationEngine and future persistence adapters.
8. A single mandatory command ingress and module router for all six Debt Domain product types, including Credit Card. Product-specific command payloads are dispatched to their registered module adapters.
9. Enforcement that UI, screens, and application services do not invoke debt-affecting product FinancialOperations through a parallel route that bypasses the Generic Debt Core.

The Core may coordinate an operation, but it must not directly write Transaction, Journal, Ledger, or Account balances. It is the shared debt-command orchestrator, not a second financial writer.

### 3.2 Generic Debt Core does not own

The Generic Debt Core must not own or duplicate:

- authoritative outstanding balances;
- available cash or credit exposure;
- Account or Ledger Account creation as a general CRUD path;
- Journal or Ledger posting implementation;
- Credit Card statements, billing-cycle calculation, credit-limit rules, or card-specific charge/payment semantics;
- Financing amortization, interest calculation, payment-allocation order, late fees, restructuring, refinancing, waiver, delinquency, or financing closure policies;
- Commitment recurrence, ScheduleRule progression, ScheduleOccurrence identity, reminders, or scheduler recovery;
- independent screen-level debt totals;
- Member balances, Member wallets, or Member-owned money.

### 3.3 Specialized modules retain product rules

A specialized module owns behavior whose rules differ materially by product. The Generic Debt Core may call a module policy/adapter through an agreed contract; it must not take over the policy implementation.

| Debt type / module | Owns | Generic Core relationship |
|---|---|---|
| Credit Card | Card profile, charge rules, credit limit/exposure, statement lifecycle, card payment rules, and card-linked financing behavior | Mandatory registered module adapter. Every debt-affecting Credit Card command is routed through the Core; existing card-specific policies and FinancialOperation types remain specialized. |
| Loans | Formal loan contracts (personal, car, and other approved loan types), contractual terms, repayment schedules, and loan lifecycle | First-class Core consumer. May reuse shared Financing / Installment calculation capabilities without becoming BNPL. |
| BNPL | Buy Now, Pay Later purchase/merchant context, financed purchase terms, payment plan, and BNPL-specific lifecycle | First-class Core consumer. Remains a distinct product type while reusing applicable shared Financing / Installment mechanics. |
| Temporary Debt | System-generated insufficient-funds liability, its exact origination trigger, system-account identity, and settlement policy | First-class Core consumer through a specialized system adapter; not assumed complete merely because the Core exists. |
| Borrowed Money / Personal Debt | Person-to-person borrowing/lending agreement, counterparty, repayments/collections, and agreed closure policy | First new pure-domain consumer used to prove common payable/receivable contracts; keeps its own agreement and settlement rules. |
| Rotating Savings / Saving Circle | Group/participation lifecycle, contributions, payout order/confirmation, replacement and default handling | First-class Debt Domain module. Before payout, distinguish contributions/receivables and expectations; recognize the post-payout liability only after actual receipt is confirmed. Phase and feature scope remain governed by the approved Product Scope Baseline. |

**Supporting shared capability — Financing / Installment mechanics:** amortization, installment composition, interest/fee calculation and payment allocation may be reused by Loans and BNPL where the applicable product decisions allow. This supporting capability is not a seventh user-facing Debt type and must not collapse Loans and BNPL into one product module.

## 4. Financial truth and account boundaries

The existing accepted rules remain authoritative:

- ADR-007: the Financial Engine is the only writer of financial truth.
- ADR-032: Accounts owns financial position; Manage owns workflow/UX; neither owns an independent debt balance.
- ADR-082: posted Ledger Entries become balance authority after Drift cut-over; Accounts, Transactions and Ledger retain distinct roles.

### 4.1 Position versus debt workflow

A debt workflow/contract describes why an obligation exists and what rules govern it. It does not become a second balance source.

| Concept | Owner / authority | Meaning |
|---|---|---|
| Liability Account | Accounts + Ledger | Current amount the Book owes |
| Receivable Account | Accounts + Ledger | Current amount owed to the Book |
| Debt contract / product profile | Specialized debt module | Terms, origin, product-specific lifecycle and policy |
| Commitment | Commitments domain | Expected future financial event; not a debt balance |
| ScheduleRule / Occurrence | Scheduling domain | Recurrence rule and concrete due event |
| Transaction | Financial operation record | Executed event and provenance |
| Journal / Ledger Entries | Financial accounting | Authoritative posted accounting effects |
| DebtQueryService summary | Read model | Derived outstanding and future-payment presentation |

### 4.2 Debt direction

The Core must distinguish at least these two financial directions:

- **Payable / Liability:** the current Book owes an external or internal counterparty.
- **Receivable / Claim:** an external or internal counterparty owes the current Book.

This direction is not a Member balance. The resulting financial position is represented by the appropriate Book-scoped Liability or Receivable Account and its Ledger postings.

### 4.3 No duplicate balances

The Core must not introduce authoritative fields or stores such as:

- `DebtBalance`;
- `OutstandingDebt` maintained separately from the Account/Ledger;
- screen-owned `totalOutstanding`;
- Member-level debt balances;
- a second writable repayment balance.

Contractual principal, original amount, agreed terms, and workflow status may exist as product metadata where justified. Current outstanding financial position must be derived from authoritative financial records.

### 4.4 Commitments are not debt

Commitments are expected future financial events. They do not own balances, do not directly affect Net Worth, and do not replace the existing liability position.

A future installment/payment expectation may be represented by a Commitment and Schedule. An actual payment is a Financial Operation. The existence of a future Commitment does not by itself mean a new liability has been posted.

The existing `CommitmentPaymentOperation` is a scheduled Commitment-payment operation. It must not be described as a complete generic manual debt-repayment engine.

## 5. Book and identity boundaries

The Core must be designed against the Principal / Book / Financial Member direction in ADR-082, ADR-083 and the Gate D2-A approved policy. The broad ADR-083 remains Proposed for unresolved relationship/schema details; only the explicitly approved policy is treated as approved below.

### 5.1 Book is the financial scope

Every debt workflow and every financial effect must execute within one explicit Book context.

- Each debt/product reference belongs to exactly one Book.
- All Account references used by a debt operation must belong to the same Book.
- Related Transactions, Journals, Ledger Accounts, Ledger Entries, Commitments and other Book-scoped rows must be validated against that same Book.
- Cross-Book references are invalid even when the referenced IDs are otherwise valid.
- A Principal may own multiple Books; the operation must use the selected Book, not infer the Book from the Principal.
- Book ownership is not inferred from a Member row or access Membership.

The Core contract must carry or resolve an explicit Book context. A nullable or implicit global Book is not acceptable for debt operations.

### 5.2 Principal Initiator

`initiated_by_principal_id` identifies the stable Wafferly Principal who submitted or explicitly authorized the financial instruction.

- For manual human-initiated operations, the submitting Principal is the initiator.
- The background executor, scheduler, device process, or repository is not the initiator.
- A scheduled operation may use the Principal who authorized the applicable immutable/versioned ScheduleRule only after that authorization provenance is persisted and propagated to the FinancialOperationEngine.
- Autonomous system-originated writes remain blocked until a typed System Actor contract is separately approved.
- Do not fabricate a Principal or silently use `books.owner_principal_id` as an initiator fallback.

### 5.3 Selected Member Actor

The existing `Transaction.actorMemberId` semantics must be preserved as the Book-scoped Selected Member Actor (`actor_member_id`). It identifies the person selected in the UI as the person who made the transaction.

It is not:

- the Principal Initiator;
- the Book Owner;
- a Book Membership;
- a debt counterparty by default;
- Financial Attribution;
- an account owner or access grant.

### 5.4 Financial Member

A Financial Member is a person represented within a Book. A Financial Member may exist without a Wafferly login or Principal.

- Members are actors/persons, not money containers.
- Members do not own balances or Accounts merely because they are Members.
- A Book Membership grants access to a Book; it does not make the Principal a Financial Member or prove legal/financial ownership.
- A Financial Member link to a Principal is optional and must not be assumed one-to-one.
- Membership is not a debt role and must not determine who is creditor/debtor.

### 5.5 Debt counterparty

The domain must represent the other party to a debt relationship (for example, lender or borrower) without forcing that party to be:

- a Principal;
- a Book Owner;
- a Book Membership;
- a Financial Member in the current Book.

A counterparty may be represented by a Financial Member when an approved relationship exists, or by an external party/contact reference when applicable. The exact persistence/cardinality model is intentionally deferred to D1 Contracts and the unresolved ADR-083 identity decisions. The Core must not use an untyped `memberId` field as a substitute.

### 5.6 Financial Attribution

Financial Attribution is separate from Principal Initiator and Selected Member Actor. Multi-person attribution, split amounts/percentages and shared-expense allocation are not currently approved by ADR-083. Do not store attribution in `actor_member_id` or infer it from the counterparty.

### 5.7 Account Member/Owner fields

The reviewed source and identity audit show unresolved legacy semantics around `Account.memberId` and the Gate D `accounts.owner_id` candidate. The Generic Debt Core must not use either field as a proxy for:

- Principal identity;
- Book ownership;
- Book access;
- Financial Member attribution;
- debt counterparty.

Follow the current Gate D2 identity disposition when shaping the Drift target. Do not add an Account-to-Member relationship unless its typed meaning is separately approved.

## 6. Debt lifecycle boundary

The Core should expose shared lifecycle concepts without imposing one universal state machine on every product.

At a conceptual level, common workflow events may include:

1. **Proposed / Draft:** terms are being entered; no financial effect is implied.
2. **Recognized / Active:** the debt/claim has been validly originated and any required financial operation has been executed.
3. **Partially Settled:** some amount has been repaid/collected; current position remains derived from Accounts/Ledger.
4. **Settled:** the financial obligation is fully satisfied under its applicable product policy.
5. **Closed:** the workflow/contract is administratively closed after required financial and contractual conditions are met.
6. **Cancelled / Terminated / Defaulted / Waived:** product-specific states whose eligibility and effects must be delegated to specialized policy.

This is a vocabulary boundary, not an approved enum. Product modules may have additional states or different transition rules. For example, Financing already distinguishes installment state from contract lifecycle/delinquency. The Core must preserve that distinction rather than collapsing it into one shared status.

A workflow may not mark a debt `Settled` solely because a UI action completed. Settlement requires the relevant financial position and product-specific obligations to be satisfied.

## 7. Shared operation boundaries

The following are conceptual command families for later contract design. They do not pre-approve concrete operation class names or payload fields.

| Command family | Generic responsibility | Specialized responsibility | Financial Engine |
|---|---|---|---|
| Recognize borrowing / create payable | Validate common debt context, Book, amount, currency, counterparty role and source identity | Validate product terms and origination conditions | Execute actual cash/liability posting |
| Recognize lending / create receivable | Validate common context and receivable direction | Validate lending/claim terms and product policy | Execute actual cash/receivable posting |
| Request repayment / collection | Validate target, Book, currency, amount, operation identity | Allocate payment, fees/interest/principal treatment, excess/early-payment policy | Execute actual asset/liability or asset/receivable posting |
| Partial settlement | Common request and idempotency boundary | Define eligible outstanding components and allocation | Post actual effect |
| Full settlement / closure | Coordinate common completion checks | Define product-specific closure conditions and residual obligations | Post any required final financial effect |
| Correction / reversal / refund | Preserve source links and request safe correction | Reconcile product-specific contract/schedule state | Execute append-only correction/invalidation/reversal per approved Financial Engine rules |

### 7.1 Generic versus specialized validation

**Generic validation candidates:**

- Book context is explicit and active.
- Every referenced Book-scoped object belongs to the same Book.
- Amount is positive and represented using the authoritative `Money` type.
- Currency compatibility is satisfied; cross-currency debt settlement requires an explicit FX operation.
- Source and target Accounts have compatible nature/type for the requested direction.
- Operation identity is stable and reused across retries of the same logical intent.
- Required Principal Initiator provenance is present for the operation class.

**Specialized validation examples:**

- Credit Card: credit limit, card status, statement timing, due date and payment-specific rules.
- Financing: installment eligibility, allocation order, interest/fee treatment, prepayment, late fee, restructuring, replacement and delinquency policy.
- Personal Debt: agreed repayment terms, counterparty role and its approved overpayment/early repayment policy.
- Temporary Debt: exact system trigger, system-account identity and settlement semantics.
- ROSCA: contribution and payout eligibility, payout confirmation, partial payout semantics and participant/group lifecycle.

A generic validation must not supersede or contradict a specialized policy.

## 8. Credit Card mandatory integration and compatibility boundary

Credit Card is a first-class, mandatory consumer of the Generic Debt Core. The existing Credit Card specialist module remains in place, and its business rules and passing test baseline are protected. **Preserving the specialist module does not mean preserving an independent command path outside the Core.**

### 8.1 Preserve unchanged

Do not rename, absorb, or rewrite these existing behaviors as part of D1:

- Credit Card charge and its guard;
- Credit Card payment and its guard;
- credit-limit / exposure policy;
- statement lifecycle and cycle/date policies;
- card-linked financing conversion;
- Financing / installment calculations and allocation policies;
- existing operation idempotency and single-writer boundaries.

`CreditCardProfile` is configuration linked to a real liability Account. It deliberately does not store balance or available credit. This separation remains.

### 8.2 Mandatory Generic Debt Core routing

All debt-affecting Credit Card commands — including charge/purchase and payment/settlement, plus any supported correction, refund, or card-linked financing command that changes financial state — must enter through the Generic Debt Core command ingress.

The required route is:

```text
Credit Card UI / application intent
  → GenericDebtCommandService
  → registered CreditCardDebtAdapter
  → shared Book / identity / source / idempotency validation
  → existing Credit Card-specific guards and policies
  → existing CreditCardChargeOperation or CreditCardPaymentOperation
     (or another approved card-specific FinancialOperation)
  → FinancialOperationEngine
  → Transaction / Journal / Ledger
```

Rules:

- The Core routes the command; it does not rewrite a card purchase as generic borrowing or a card payment as a generic repayment operation.
- The Credit Card adapter owns the translation from its strongly typed command payload to the existing card-specific FinancialOperation.
- CreditCardChargeDomainGuard, credit-limit/exposure policy, statement rules, card payment policy, and card-linked financing rules remain owned by the Credit Card specialist module.
- The Core does not calculate or persist card balance, available credit, credit exposure, statement balance, or installment allocation.
- UI/screens/application services must not retain a parallel public path that executes debt-affecting Credit Card operations directly. The adapter is the authorized bridge to the existing operations.
- Non-financial profile configuration and read-only statement/query presentation may remain within the Credit Card module; this exception does not permit financial commands to bypass the Core.

### 8.3 Credit Card Core-integration and compatibility gate

Before production routing is enabled, tests must prove:

1. All existing Credit Card tests still pass unchanged unless an explicitly approved test update is required by an unrelated platform migration.
2. Every debt-affecting Credit Card command is dispatched through the registered Generic Debt Core adapter; direct UI/service invocation that bypasses the Core is rejected or absent.
3. A Credit Card profile resolves to a liability Account in the selected Book.
4. The Credit Card Account and every payment source Account belong to the same Book.
5. A Selected Member Actor reference, when present, resolves to a Financial Member in the same Book.
6. Principal Initiator is carried separately and is never substituted by `actor_member_id`.
7. Card-specific limit, statement, payment, cycle, and financing behavior remains unchanged.
8. The adapter invokes the correct existing card-specific FinancialOperation and does not apply generic liability posting semantics to a card charge/payment.
9. Each command produces at most one financial effect; existing idempotency, single-writer, and no-double-counting tests remain green.
10. All card operations continue to write financial truth only through FinancialOperationEngine.

Relevant baseline test areas in the supplied snapshot include Credit Card charge/payment pipeline tests, Credit Card date/statement policy tests, card single-writer and idempotency boundary tests, Financing lifecycle/allocation tests, and financing conversion no-double-counting tests.

## 9. First new consumer: Personal Debt / Borrowing

Personal Debt is the recommended first new pure-domain consumer because it can prove shared payable/receivable workflows without rewriting Credit Card or Financing specialist policies. The separate Credit Card Core-routing integration remains mandatory and must be proven through its registered adapter.

Minimum conceptual scenarios for the first consumer:

### 9.1 Borrow money (Book owes a counterparty)

- The user records the counterparty as lender.
- An approved operation receives cash/bank funds and recognizes a liability.
- The liability Account and posted Ledger Entries establish the current Book position.
- Any repayment schedule is represented through Commitments/Scheduling; it is not a second debt balance.

### 9.2 Lend money (a counterparty owes the Book)

- The user records the counterparty as borrower.
- An approved operation transfers funds out of a liquidity Account and recognizes a receivable.
- Collections reduce the receivable through approved Financial Operations.
- The receivable is an Account/Ledger position, not a Member-owned balance.

### 9.3 Repay / collect

- Support partial and full amounts at the command boundary.
- Product policy decides whether excess, early payment, fee allocation, interest allocation, or partial component settlement is allowed.
- Financial position changes only after FinancialOperationEngine successfully posts the operation.
- Failed or retried operations must not create duplicate effects.

No Personal Debt persistence schema is approved by this document.

## 10. Temporary Debt boundary

Temporary Debt is a system-specific liability workflow, not merely another label for an ordinary personal loan.

ADR-082 defines one fixed Temporary Debt liability Account per Book, created lazily at the first genuine need, with its Account and mapped Ledger identity created atomically with the first operation. ADR-082 leaves its transaction and settlement semantics unresolved.

Therefore:

- The Generic Debt Core must not be treated as proof that Temporary Debt is complete.
- Temporary Debt needs its own origination trigger and settlement policy.
- The Core may later provide common contracts used by Temporary Debt, but the system workflow remains specialized.
- No automatic Temporary Debt behavior is enabled merely by this boundary document.

## 11. Rotating Savings / ROSCA integration boundary

Rotating Savings / Saving Circle is a distinct Debt Domain product type. Its release phase and feature depth remain governed by the approved V1/V2 Product Scope Baseline; this technical boundary document must not move it into or out of a release scope.

The Generic Debt Core must support typed source references and Book-scoped receivable/payable recognition after the ROSCA specialist confirms the applicable event. Before payout, distinguish contributions actually paid (which may support a receivable position under the approved product rules) from unpaid future expectations. Expected payout alone is not an active liability. Only after the user confirms actual receipt may the approved financial operation recognize the resulting liability and actual financial movement.

The ROSCA specialist owns groups, participants, contribution collection, payout ordering/confirmation, partial payout, replacement, default, and group lifecycle. The Generic Debt Core routes the ROSCA command and applies shared invariants; it does not implement those specialist policies.

The user's proposed MVP accounting interpretation is a compatibility scenario, not a ROSCA engine implementation:

- Each **actually paid** pre-payout contribution may increase the Book's receivable position and decrease liquidity by the same amount.
- Expected but unpaid future contributions do not become an already-funded receivable merely because they are scheduled.
- After the user confirms actual payout, the payout operation may receive the full amount, clear the accumulated receivable that is actually recovered, and recognize the remaining contractual amount as a liability, subject to the final ROSCA-specific contract and partial-payout rules.
- Subsequent contributions after payout reduce the liability through the applicable repayment operation; they are not a second expense if they are repayments of the recognized liability.

Illustrative only: ten participants contribute EGP 2,000 monthly; after two paid contributions the current user's receivable is EGP 4,000. If the user then actually receives EGP 20,000 and the agreed remaining obligation is EGP 16,000, the financial result is Cash +20,000, Receivable -4,000, Liability +16,000. The operation must be atomic and must use the FinancialOperationEngine.

The exact treatment of partial payout, unpaid contributions from other participants, payout timing, default and contractual enforceability remains for the future ROSCA module. No ROSCA tables or special policies are authorized here.

## 12. Read-model boundary

The current `DebtQueryService` is a read-only projection service. It aggregates liability Account positions and joins Commitment / ScheduleRule / ScheduleOccurrence information for debt summaries and dashboard views.

It remains a query/read-model responsibility. It is not the Generic Debt Engine and must not become a write service as a side effect of D1.

The existing architecture test `test/architecture/debt_balance_single_source_test.dart` protects the rule that debt outstanding/overdue/due-soon totals are not independently aggregated by presentation/services outside the approved debt query boundary. Preserve and, when needed, strengthen this guard.

## 13. Drift cut-over constraint

The supplied 9 November project snapshot is still Hive-backed in application code. It contains a Drift spike / candidate package, but the restoration instructions mark the candidate as not yet accepted for application wiring until the required user-side code-generation and SQL/Drift parity checks pass.

D1 is design-only. Until the relevant Drift candidate is accepted and the real SQLite UnitOfWork is ready:

- do not add production financial write paths for Generic Debt;
- do not add speculative Generic Debt tables to the candidate schema;
- do not dual-write Hive and Drift;
- do not use in-memory/compensating behavior as proof of durable atomicity;
- do not move the Credit Card engine to a new persistence model as part of Generic Debt design.

When implementation is authorized, each logical financial operation must use the transaction-scoped SQLite UnitOfWork and commit all required financial records plus durable idempotency outcome atomically. Scheduled execution recovery must retain the distinct protocol already defined by the approved scheduling decision.

## 14. Decisions already fixed versus questions still open

### 14.1 Fixed for D1

1. Architecture C: Universal Core + Specialized Modules.
2. FinancialOperationEngine remains the only financial writer.
3. Accounts/Ledger remain authoritative for current financial position.
4. DebtQueryService remains a read-only query projection.
5. Commitments remain expectations, not debt balances.
6. Credit Card and Financing retain their specialized policies and current regression baseline.
7. Every debt operation is explicitly Book-scoped.
8. Principal Initiator is separate from Selected Member Actor.
9. `actor_member_id` is not Principal, counterparty, account owner, access membership, or Financial Attribution.
10. Members do not own balances or money.
11. Counterparty identity must not be forced to a Principal or Book Member.
12. Rotating Savings / Saving Circle is one of the six Debt Domain product types and remains a specialized module. It is not excluded from the Debt Domain as a Post-MVP concept. Its delivery phase and V1/V2 feature depth follow the approved Product Scope Baseline; the liability is recognized only after actual payout receipt is confirmed.
13. No code, schema, or ADR status change is authorized by this document.

### 14.2 Open for D1 Contracts / owner review

1. Does the Generic Core require one universal persisted debt-case/reference entity, or should each specialized module expose a typed `DebtHandle`/adapter without a shared persisted aggregate?
2. Which operations are truly generic in v1: origination, manual repayment, collection, settlement, or only common command context + delegation?
3. What exact contract represents an external counterparty, and how can it optionally link to a Book Financial Member without making that relation mandatory?
4. For Personal Debt, what are the approved policies for interest, fees, overpayment, early repayment, partial payments, and forgiveness?
5. Does every Personal Debt agreement map to its own Liability/Receivable Account, or can a Book use a system/category liability/receivable Account plus non-financial contract references? This must be reconciled with ADR-032 and the Account model before DDL.
6. What common lifecycle vocabulary is useful without creating a universal state enum that conflicts with product-specific state machines?
7. What is the minimal source identity contract for module-originated debt (typed source kind + stable source ID, or a stronger versioned reference)?
8. How should correction/reversal events reconcile specialized workflow status and schedules without rewriting posted financial history?
9. Which typed Credit Card command payloads and adapter registrations are required to route all debt-affecting card commands through Generic Debt Core, while leaving only non-financial profile configuration and read-only presentation outside the command ingress?
10. Which exact D1 contracts are required before implementing Personal Debt as the first consumer?

These are intentionally not answered by guessing. Resolve them in `GENERIC_DEBT_CORE_CONTRACTS_V1.md` and the accompanying invariants/test matrix, then seek explicit owner review.

## 15. D1 exit criteria

D1 Domain Boundaries is ready for owner acceptance when:

- the responsibility of Generic Core versus each specialized module is unambiguous;
- no duplicate balance, schedule, payment-allocation, or financial writer is introduced;
- Book and identity rules are represented without overloading Member/Principal/Owner fields;
- Credit Card is a mandatory Generic Debt Core consumer, and all its debt-affecting commands are routed through the Core without changing card-specific business rules;
- Personal Debt is a sufficient first consumer to validate the design;
- Temporary Debt and Rotating Savings have explicit specialized-module boundaries; implementation readiness and delivery phase follow their approved product rules and the applicable migration/financial-operation gates;
- the open questions are either decided or explicitly deferred with no hidden schema assumptions.

Only after D1 boundaries are accepted should concrete operation contracts and invariants be finalized. Only after the Drift persistence gates are accepted should persistent schema and production financial-write integration begin. The owner-directed Credit Card routing requirement is a design constraint, not evidence that the adapter has already been implemented.

---

## Appendix A — Source baseline reviewed

- `docs/02-ADR/ADR-032-Debt-Domain-Architecture.md`
- `docs/02-ADR/ADR-047-CREDIT-CARD-CHARGE-OPERATION.md`
- `docs/02-ADR/ADR-049-CREDIT-LIMIT-DOMAIN-GUARD.md`
- `docs/02-ADR/ADR-050-CREDIT-CARD-STATEMENT-LIFECYCLE-AND-DUE-DATE-GENERATION-REVISED.md`
- `docs/02-ADR/ADR-051-CREDIT-CARD-PAYMENT-SETTLEMENT-OPERATION.md`
- `docs/02-ADR/ADR-052-INSTALLMENT-FINANCING-CONTRACT-MODEL-REVISED.md`
- `docs/02-ADR/ADR-053` through `ADR-070` Financing / Credit Card policies
- `docs/02-ADR/ADR-082-BOOKS-ACCOUNTS-LEDGER-AND-BALANCE-AUTHORITY.md`
- `docs/02-ADR/ADR-083-IDENTITY-BOOK-OWNERSHIP-MEMBERSHIP-AND-FINANCIAL-ATTRIBUTION.md`
- `docs/domains/commitments.md`
- `docs/financial-rules/members_are_actors.md`
- `docs/implementation/GATE_D2A_Approved_Policy_20261107/...`
- `lib/services/debt_query_service.dart`
- `lib/financial_engine/operations/commitment_payment_operation.dart`
- `lib/financial_engine/operations/credit_card_charge_operation.dart`
- `lib/financial_engine/operations/credit_card_payment_operation.dart`
- `lib/credit_card/domain/credit_card_profile.dart`
- `lib/financing/domain/financing_lifecycle.dart`
- `lib/financing/domain/financing_payment_allocation.dart`
- `test/architecture/debt_balance_single_source_test.dart`
- `test/architecture/credit_card_single_writer_boundary_test.dart`