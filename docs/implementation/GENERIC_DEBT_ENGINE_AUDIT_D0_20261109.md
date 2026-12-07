# Wafferly — Generic Debt Engine Audit (D0)

**Audit date:** 9 November 2026  
**Document note:** Historical source-audit snapshot. See the 5 December 2026 owner-direction addendum at the end; it supersedes the forward-looking Credit Card integration recommendation, not the historical findings about the inspected source snapshot.  
**Input:** User-supplied Wafferly project ZIP, `ZIP(20261109-212723).zip`  
**Audit type:** Static source / architecture / test-inventory review  
**Code changes:** None  
**Decision direction:** C — Universal Core + Specialized Modules

---

## 1. Executive result

The project already has a meaningful Debt Domain foundation, but it does **not** currently contain a dedicated Generic Debt Engine that owns common debt lifecycle and workflow behavior.

The existing pieces are:

- an accepted Debt Domain architecture (ADR-032);
- Account classification for liabilities and receivables;
- a read-only `DebtQueryService`;
- generic Financial Operation Engine infrastructure;
- a scheduled `CommitmentPaymentOperation`;
- a specialized Credit Card domain and its charge/payment operations;
- a specialized Financing domain with contract, schedule, installment, lifecycle, amortization, and payment-allocation logic.

These are useful building blocks. They are not interchangeable, and we should not fold all of them into one large engine.

**Recommended architecture remains C:** build a small Generic Debt Core for genuinely shared debt concepts and orchestration, while Credit Card, Financing/Installments, Personal Debt, Temporary Debt, and future ROSCA keep their distinct rules in specialized modules.

The Generic Debt Core must not maintain a second debt balance. Accounts and the Financial Engine remain authoritative for financial position and financial effects.

## 2. Existing architecture — what is already present

### 2.1 Accepted Debt Domain boundary

`docs/02-ADR/ADR-032-Debt-Domain-Architecture.md` is Accepted. It establishes:

- Accounts owns the structural financial position and Liability Account representation.
- Manage owns the operational debt workflow and UX.
- Financial operations must pass through the Financial Operation Execution Engine.
- Transaction and Ledger effects, not a screen or debt-specific shadow balance, establish financial truth.
- Future payment expectations remain distinct from executed movements.

This is the baseline for the new design; the Generic Debt Engine must extend it rather than replace it.

### 2.2 Account classification is already useful

`lib/models/enums/account_type_definition.dart` classifies:

- `debt`, `loan`, `creditCard`, and `installment` as Liability Accounts;
- `lent` and `rosca` as receivable Assets;
- legacy `savingCircle` as a receivable Asset;
- `moneyBorrowed` as a legacy alias normalized to `debt`.

This is important for the intended ROSCA path: before payout, a paid contribution can be represented through a receivable position; after actual payout, the remaining contractual obligation can be represented by a liability. The ROSCA lifecycle itself is not implemented by this classification.

### 2.3 DebtQueryService is a read model, not an engine

`lib/services/debt_query_service.dart` explicitly describes itself as a read-only debt query layer.

It reads Liability Accounts, derives outstanding from `BalanceService`, and joins Commitments, ScheduleRules, and ScheduleOccurrences to show upcoming payment expectations and timing state.

It does not originate debt, activate contracts, accept repayments, allocate payments, settle a debt, or own a debt lifecycle.

The category list currently includes Credit Cards, Loans, Installment Companies, and Borrowed Money. Temporary Debt and Rotating Savings are represented as inactive empty placeholders. This is a presentation/query limitation, not proof that those domains are complete.

The existing `test/architecture/debt_balance_single_source_test.dart` protects the rule that debt totals must be derived through `DebtQueryService`, rather than independently aggregated by screens/services. The Generic Debt Core must preserve this invariant.

### 2.4 Commitment and schedule infrastructure exists

Current models include:

- `Commitment`: expected future event and links to source/destination/liability account and schedule rule;
- `ScheduleRule`: recurrence and next due date;
- `ScheduleOccurrence`: one concrete due slot with pending/completed state.

These objects represent expectations and schedule timing. They must not become an alternative balance store or be confused with an executed payment.

There is an existing `CommitmentPaymentOperation`. It is a real reusable Financial Operation pattern for a **scheduled commitment payment**: it carries a `commitmentId` and execution schedule context and produces a transfer-style financial transaction/journal effect. It is not yet a general manual repayment operation for every kind of debt, because its contract and metadata are commitment/schedule-specific.

### 2.5 Credit Card is already specialized and must remain stable

The supplied source contains dedicated operations and guards:

- `CreditCardChargeOperation` + `CreditCardChargeDomainGuard`;
- `CreditCardPaymentOperation` + `CreditCardPaymentDomainGuard`;
- card profile/configuration and account projection/application services.

The test tree includes dedicated charge and payment pipeline tests, card cycle/date-policy tests, statement tests, architecture boundary tests, and idempotency-related tests.

The user's stated status is that Credit Card Debt is complete and closed by tests. This audit does not propose reopening or renaming it. Its implementation and passing test baseline should be treated as a protected regression boundary. The historical recommendation in this sentence to introduce the Core alongside an independent Credit Card command path is superseded by the owner-direction addendum in Section 9.1.

### 2.6 Financing is already a specialized domain

The source contains:

- `FinancingContract`, with contractual principal, liability account link, `originReference`, term, and lifecycle fields;
- `FinancingSchedule` linked to the existing schedule-rule system;
- `FinancingInstallment` with principal, interest, fees, amount, due date, and status;
- pure financing lifecycle, amortization/schedule, and payment-allocation logic.

The model comments explicitly state that a FinancingContract is not financial truth; the authoritative liability remains Account plus effective financial transactions. The lifecycle and allocation calculators also state that they do not mutate financial truth; execution remains with the Financial Engine.

These specialized policies should not be copied wholesale into Generic Debt Core. The shared layer may eventually expose common contracts/hooks, but interest calculation, allocation order, refinancing, waiver, delinquency, and financing-specific lifecycle semantics remain in the Financing module.

## 3. Gaps confirmed by the static audit

The following were not found as a unified, generic capability in the supplied source:

1. A Generic Debt Engine/service that owns common debt lifecycle orchestration.
2. A generic debt-origination contract for ordinary borrowing/loans independent of Credit Card and Financing.
3. A generic manual liability-repayment operation with a clear policy boundary for partial payment, full settlement, excess payment, and target-liability validation.
4. A generic debt-origin relationship/contract shared across product modules. Financing has its own `originReference`, but the audit did not find a universal debt-source contract.
5. A common lifecycle abstraction that safely covers different products without flattening their distinct state machines.

The Financial Operation Engine's action set contains expense, income, transfer, credit-card charge/payment, commitment payment, goal operations, opening balance, reconciliation, correction, and deletion. The existence of `transfer` or `commitmentPayment` alone does not establish a generic debt workflow.

### Temporary Debt needs a separate, explicit follow-up

The source contains:

- a `BalancePolicy` option for `Resolution.tempDebt` when an expense has insufficient balance;
- a system Temporary Debt account identifier used in account-related code;
- debt-domain documentation that describes Temporary Debt as a system liability and a dedicated settlement operation.

However, in the inspected Financial Engine path, `BalancePolicy` only permits that resolution for expenses, while the normal expense planning path still plans the expense against its original source account. No dedicated `DebtSettlementOperation`/`debtSettlement` action was found in the operation/action set. ADR-082 also explicitly leaves Temporary Debt transaction and settlement representation unresolved.

Therefore, the current snapshot does not demonstrate a complete, end-to-end Temporary Debt liability posting and settlement flow. This must be treated as a separately tracked domain/integration gap, not silently assumed to be solved by the Generic Debt Core.

## 4. Drift cut-over findings — major implementation constraint

The supplied project is still Hive-backed at the application level:

- root `pubspec.yaml` includes `hive` and `hive_flutter`, but no Drift dependency;
- no `package:drift` import was found under the application's `lib/` tree;
- 98 application-library files contain Hive references;
- the Financial Engine bootstrap currently wires Hive-backed transaction/idempotency ports and a `MemoryFinancialUnitOfWork` / in-memory journal repository.

The repository contains a Drift spike and a D2 schema candidate. The Part 10 restoration package explicitly labels itself a candidate pending user-side Drift code generation and SQL/Drift parity checks. Its README says not to copy it into the live application or wire the generated database into the app until those checks pass and the candidate is accepted.

The current candidate schema contains financial core tables and a `schedule_occurrence_keys` table, but it is not yet the complete application persistence schema for Commitments, ScheduleRules, ScheduleOccurrences, Credit Card Profiles, Financing Contracts/Schedules/Installments, and related workflow state. ADR-075's accepted amendment also explicitly excludes financing policies, Temporary Debt transaction/settlement representation, Saving Circle/Money Cycle, and the full repository/application cut-over from what that amendment itself implements.

**Consequence:** We can and should design Generic Debt Domain boundaries and pure contracts now. We should not add new authoritative debt persistence or ship financial write paths that rely on the current in-memory/Hive combination as a substitute for the required Drift UnitOfWork. Debt persistence/schema integration must be sequenced with the approved Drift cut-over inventory and real SQLite atomicity work.

## 4A. Identity and Book architecture impact (ADR-082 / ADR-083)

The Books / Principals / Financial Members direction materially affects the Generic Debt Core contracts. It does **not** change the selected architecture C, but it must be included in D1 before any model or persistence design is frozen.

### Confirmed boundaries

- ADR-082 is Accepted: financial records, Accounts, journals, ledger postings and balances are Book-scoped. Account balance reads are filtered by Book and currency; Account-to-Ledger relationships must remain within the same Book.
- ADR-083's high-level identity direction is approved, while the broader ADR remains Proposed because several relationship semantics and schema mappings remain open. The separately approved human-authorized financial-origin policy must not be confused with acceptance of the entire ADR.
- A Book is a financial workspace owned by a Principal. A Principal may own multiple Books. The Book Owner is not inferred from a Member row.
- Book Membership is a Principal-to-Book access relationship. It is not a Financial Member and does not itself represent debt ownership, borrower/creditor status or financial responsibility.
- A Financial Member is a person represented within a Book and may exist without a Wafferly login or Principal. Financial Members are Book-scoped.
- The approved Members rule remains: Members are actors, not money containers; Accounts hold balances. The Generic Debt Core must not create Member balances or Member-owned money.

### Required consequences for Generic Debt Core D1

1. **Book context is mandatory.** Debt commands and debt workflow records must be scoped to one Book. Every linked Liability / Receivable Account, Commitment, Schedule and financial Transaction must belong to that same Book. Cross-Book references must be rejected.
2. **Initiator and Member Actor stay separate.** Preserve the Principal Initiator (`initiated_by_principal_id`) independently from the optional Book-scoped Selected Member Actor (`actor_member_id`). Do not substitute either field for the debt counterparty or for Financial Attribution.
3. **Membership is not a debt party.** A Principal's access to a Book does not make that Principal a borrower, lender, guarantor or owner of a liability. Those relationships need their own debt-domain meaning and authorization checks.
4. **Do not assume every counterparty is a Member.** A debt may involve a person represented by a Financial Member in the Book, or an external counterparty not represented as a Book Member. D1 must define a typed counterparty/reference contract without forcing every counterparty into the Members table. The exact external-person persistence model remains open.
5. **Do not force one Member per debt.** The Core must not assume one Financial Member is the sole real-world owner/responsible party for every liability. Joint responsibility / financial attribution may require a separate multi-party allocation contract later; it must not alter the authoritative Account balance.
6. **Do not revive ambiguous Account fields.** The legacy `Account.memberId` and proposed `accounts.owner_id` must not be used as debt ownership, creator, actor or access fields without an explicit semantic decision. The current D2 correction keeps `accounts.member_id` out of the target pending that decision.
7. **Do not implement sharing prematurely.** The First Slice may operate with one local Principal and one default Book. Additional Memberships, invitations, ACLs and shared-Book collaboration remain future capabilities; the schema must preserve Book isolation without requiring those workflows now.

### D1 deliverable additions

The D1 package must explicitly define:

- `BookContext` requirements and same-Book validation for all debt commands and linked references;
- the distinction between Principal Initiator, Selected Member Actor, Financial Member, Book Membership, counterparty and Financial Attribution;
- whether a counterparty is represented as a Book Financial Member, an external party, or either through a typed reference;
- the extension point for multi-party debt responsibility, without implementing joint ownership/split-allocation policies in Generic Debt Core V1.

No new Drift table or account-member foreign key is authorized by this audit addendum. This section is a design constraint for D1, not a new accepted ADR or DDL amendment.

---

## 5. Recommended Generic Debt Core boundary (design direction, not yet an approved schema)

The Generic Debt Core should own only capabilities that are genuinely shared across multiple debt products:

- common debt identity/reference and source provenance;
- common application-level lifecycle orchestration where state semantics truly match;
- common repayment command contract and validation orchestration;
- common partial/full settlement workflow coordination;
- links to the relevant Liability Account and optional repayment expectations;
- generic integration contracts for product-specific policy decisions.

It must **not** own:

- an independent outstanding balance;
- a duplicate Account, Transaction, or Ledger model;
- Credit Card limit, cycle, statement, or card-payment rules;
- Financing interest/amortization/allocation/restructuring policies;
- ROSCA group, member, turn-order, collection, replacement, or default management;
- Temporary Debt semantics until its dedicated posting/settlement policy is explicitly resolved.

### Specialized modules under decision C

| Module | Role |
|---|---|
| Credit Card | Existing specialized engine; preserve as-is and protect tests. |
| Financing / Installments | Existing specialized terms, lifecycle, amortization, schedule, and allocation policies. |
| Personal Debt / Borrowing | Recommended first new consumer to prove the Generic Debt Core. |
| Temporary Debt | Separate system-debt workflow; resolve its existing posting/settlement gap. |
| ROSCA | Historical D0 recommendation: Post-MVP specialized workflow; this phase recommendation is superseded by the owner-direction addendum in Section 9.2. The enduring financial rule is that before payout the position is not a post-payout liability, and after confirmed actual payout the remaining obligation is recognized through the Financial Engine and Debt Domain integration. |

## 6. Suggested build sequence

### D0 — Audit

**Completed in this document.**

### D1 — Domain Boundaries and Contracts

Design and review, without adding Drift tables or changing Credit Card:

1. Define the exact shared debt concepts and vocabulary.
2. Define mandatory BookContext and same-Book reference validation.
3. Separate Principal Initiator, Selected Member Actor, Financial Member, Book Membership, debt counterparty and future Financial Attribution.
4. Define debt origin/source identity and how a product module references its own contract/workflow.
5. Define the shared repayment command contract and which validations are generic versus delegated to a product policy.
6. Define the interaction between Liability Account, debt workflow metadata, Commitment, ScheduleRule, ScheduleOccurrence, Transaction, and Ledger.
7. Define partial repayment, full settlement, reversal/correction, idempotency, and audit invariants.
8. Produce a module contract matrix showing which operations are supported by each specialized module.

Expected D1 artifacts:

- `GENERIC_DEBT_DOMAIN_BOUNDARIES.md`
- `GENERIC_DEBT_CORE_CONTRACTS_V1.md`
- `GENERIC_DEBT_INVARIANTS_AND_TEST_MATRIX.md`

### D2 — Pure Domain and operation tests

Implement only after D1 review. Start with the Personal Debt/Borrowing consumer. Reuse the Financial Engine execution boundary; do not create a second writer. Keep all persistence decisions behind ports until the Drift persistence boundary is ready.

### D3 — Drift persistence integration

Map the approved domain contracts to Drift tables/repositories only after the relevant Drift candidate and the complete application cut-over scope are accepted. Use one real SQLite UnitOfWork for all authoritative effects required by an operation, including the durable idempotency result.

### D4 — Regression and integration closure

Prove that new Generic Debt operations do not change the existing Credit Card behavior. Preserve the card's locked tests and add cross-module invariants for accounts, ledger balances, schedules, retries, and source references.

## 7. Audit limitations

- The supplied ZIP does not contain `.git` metadata; branch name, commit hash, and uncommitted working-tree state could not be verified.
- This was a static source/document/test-inventory audit. Flutter/Dart executables were unavailable in the audit container, so `flutter test`, `flutter analyze`, Drift code generation, and the Windows-side Part 10 parity probes were not executed here.
- Presence of test files was inspected; test success is not claimed by this report. The Credit Card completion status is retained from the user's explicit project status.

## 8. D0 conclusion

**Proceed with decision C.** Do not rename, replace, or refactor the existing Credit Card Engine. Do not build a monolithic debt engine that absorbs Financing policies. First produce D1 domain boundaries and contracts from the real implementation. Design work can proceed now; authoritative persistence and financial writes must wait for the Drift cut-over boundary and real atomic UnitOfWork to be ready.


---

## 9. Owner architecture clarification — 5 December 2026

**Authority:** Explicit owner direction given during the Debt Domain review on 5 December 2026. This addendum corrects the future-looking architecture recommendation in this historical audit. It does not rewrite what was present in the 9 November source snapshot, does not turn D1/D2 into Accepted ADRs, and does not authorize code, schema, or financial-write changes.

### 9.1 Credit Card is a mandatory Generic Debt Core consumer

The earlier D0 wording that Generic Debt Core should be introduced **alongside** the existing Credit Card Engine is superseded as an integration boundary. Credit Card remains a specialized product module, but it must not operate as an independent debt-command engine.

All debt-affecting Credit Card commands — including charge/purchase and payment/settlement, and any supported correction/refund/card-linked financing command that changes financial state — must pass through the Generic Debt Core's single command ingress and registered Credit Card adapter. That adapter preserves and invokes the existing card-specific guards, policies, and FinancialOperation types before forwarding the prepared operation to the single `FinancialOperationEngine`.

The following remains unchanged:

- `CreditCardChargeOperation` and `CreditCardPaymentOperation` remain specialized operations unless a separately reviewed design proves a change necessary.
- Credit-limit/exposure validation, statement/cycle/due-date rules, card payment semantics, and card-linked financing rules stay with their specialist owners.
- Accounts/Ledger remain the only authority for current financial position; the Core must not create a card balance or a second debt balance.
- Existing Credit Card tests form a protected regression baseline.

A compatibility adapter that only reads or validates shared Book/Principal context while allowing UI/application services to execute card financial commands outside Generic Debt Core is **not sufficient**. Non-financial profile configuration and read-only card presentation may remain specialist-owned.

### 9.2 Debt type taxonomy for subsequent D1/D2 revisions

The Debt Domain review uses six product types:

1. Credit Cards.
2. Loans (personal, car, and other approved formal loan types).
3. BNPL as a distinct product type.
4. Temporary Debt.
5. Borrowed Money / person-to-person borrowing and lending.
6. Rotating Savings / Saving Circle, with the post-payout liability recognized only after actual receipt is confirmed.

Financing / installment calculation and allocation policies may be shared capabilities used by Loans and BNPL where their product rules allow; they do not make BNPL and Loans the same product type. Product phase/scope remains governed by the approved V1/V2 Product Scope Baseline. This supersedes the historical D0 recommendation in Section 5 that described ROSCA as “Post-MVP”: ROSCA is a first-class Debt Domain product type, while its delivery phase and feature depth are controlled by the current Product Scope Baseline. The post-payout liability must still be recognized only after actual receipt is confirmed.

### 9.3 Required document and implementation consequence

- D1 Domain Boundaries must state mandatory Core routing for Credit Card and preserve its specialized policies.
- D2 Core Contracts must define a registered adapter and typed module-specific command variants; shared generic payable/receivable commands must not erase card-native command meaning.
- D5 integration guidance must treat Credit Card routing as a required Core integration track, while Personal Debt remains the first new command family described by that D5 design.
- No production routing change or new financial write may be enabled until the required Drift/SQLite compatibility, atomicity, and durable-idempotency gates are formally closed.

This is an owner-directed design correction. It is not a claim that the Credit Card adapter or Generic Debt Core routing is already implemented or tested.