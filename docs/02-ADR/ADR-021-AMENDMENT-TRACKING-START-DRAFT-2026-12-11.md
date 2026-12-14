# Amendment to ADR-021 — Non-Financial Tracking Start and Conditional Opening Balance

**Target ADR:** ADR-021 — Financial Truth Boundary & Opening Balance Modeling  
**Prepared:** 11 December 2026  
**Status:** OWNER-ACCEPTED — 14 December 2026  
**Owner acceptance:** Explicitly approved by the Project Owner on 14 December 2026 (commit `92f79605a336ddfe5264390341c3a954bf6d278f` before recording this acceptance)  
**Authority:** Owner-approved OD-01 (11 December 2026), OD-05 (14 December 2026), and this amendment's explicit acceptance (14 December 2026)  
**Related authority:** ADR-082 — Books, Accounts, Ledger and Balance Authority  
**Remaining open decisions:** OD-06 (historical imported transactions before Tracking Start); OD-07 (later entry or correction of opening information)

> **Governance boundary:** This is an Owner-accepted amendment effective 14 December 2026. It prospectively supersedes only the ADR-021 requirements that mandate a zero-value Genesis Financial Operation for every Account and the dependent universal-Genesis workflow/consequences. The original ADR-021 remains the historical source document with an explicit supersession note; its historical implementation and verification record is preserved unchanged. This amendment does not select physical schema, field names, SQL, Drift representation or application implementation. The separate Phase 1 successor-schema work is tracked in the approved execution progress register.

---

## 1. Purpose

The current ADR-021 requires every Account to produce exactly one Genesis Financial Operation, including when the opening amount is zero. ADR-082 and the reviewed Prime 86 candidate require positive Opening Balance details, Transactions and Ledger Entries. The Owner has approved a replacement direction that separates an Account's initial tracking state from any financial opening-balance effect.

This amendment formalizes that direction without weakening the positive-amount, Journal, Ledger, currency, Book, or FinancialOperationEngine requirements in ADR-082 and the other accepted financial boundaries.

## 2. Owner-approved direction to formalize

The following direction was approved by the Project Owner on 11 December 2026 and supplemented by the OD-05 decision on 14 December 2026:

1. Every Wafferly user Account receives a non-financial **Tracking Start** record. This includes system-managed user Accounts such as Temporary Debt; system Chart/Ledger Accounts are excluded.
2. Tracking Start identifies the Account, the tracking start date/instant, the opening-information state category only, and the source/provenance. It does not store the numeric opening amount or a duplicate amount/balance snapshot.
3. Tracking Start must distinguish an explicitly confirmed zero opening amount from a case where no opening amount was entered. These states are not interchangeable.
4. When the state is confirmed positive and non-zero, Tracking Start carries a logical reference to the Financial Opening Balance operation; the numeric amount exists only in that operation and its required financial/accounting records.
5. A financial Opening Balance is created only when the confirmed opening amount is positive and non-zero.
6. When created, the financial Opening Balance remains a normal FinancialOperationEngine operation and creates its required Transaction, Journal and Ledger Entries. It must satisfy ADR-082 and the positive-amount constraints; no zero-value financial rows are introduced and no database constraint is weakened.
7. For Gold V1, the prior conceptual sequence “zero Genesis then add existing gold” is replaced by “Tracking Start then Position Recognition.” The detailed Position Recognition contract is not designed by this amendment.
8. OD-05 is closed by the Project Owner's decision of 14 December 2026: Tracking Start has no financial Receipt of its own, Account creation is not added to D-13, and retry protection follows the stable Account identity, one-Tracking-Start-per-Account uniqueness, and deterministic financial Opening Balance operation identity described in Section 5.1.

## 3. Proposed normative amendment text

The following normative wording is accepted by the Project Owner for incorporation into ADR-021.

### 3.1 Financial Engine scope and Opening Balance

Keep the existing boundary that Account creation is Reference Data lifecycle and that FinancialOperationEngine is the sole component allowed to create financial effects.

Replace the unconditional statement that every Opening Balance is always a Financial Operation with:

> **A positive, non-zero Opening Balance is a Financial Operation.** When the Account creation workflow includes a confirmed positive opening amount, the application service SHALL invoke FinancialOperationEngine to record the Opening Balance. The operation SHALL create the required financial event and accounting effect in accordance with ADR-082.
>
> **Tracking Start is not a Financial Operation.** It records the Account's initial tracking boundary and the state of the opening information supplied or confirmed at that boundary. It SHALL NOT itself create or modify a Transaction, Journal, Ledger Entry, account balance, or other financial effect.
>
> An explicitly confirmed zero opening amount and an opening amount that was not entered SHALL NOT be represented by a zero-value Financial Operation. Neither state creates an Opening Balance Transaction, Journal, or Ledger Entries.

This preserves the rule that a real financial opening-balance effect cannot be written directly by Account creation or by a repository outside FinancialOperationEngine.

### 3.2 Tracking Start record

Add the following definition:

> **Tracking Start** is the non-financial record that marks the initial tracking boundary for a Wafferly user Account. Every user Account SHALL have an initial Tracking Start record. The Account creation workflow SHALL create that record as part of Account creation.
>
> This requirement includes system-managed user Accounts. In particular, the Temporary Debt liability Account created lazily per Book under ADR-082 SHALL also receive a Tracking Start when that Account is created. It does not require Tracking Start records for Chart-of-Accounts / system Ledger Accounts (such as Opening Equity or Reconciliation Equity), because ADR-082 defines those as Ledger Accounts, not user Accounts.
>
> The record SHALL identify:
> - the affected user Account;
> - the tracking start date/instant;
> - the opening-information state category only; and
> - the source/provenance of that state.
>
> The state category SHALL preserve the distinction between:
> 1. a confirmed positive, non-zero opening amount;
> 2. an explicitly confirmed zero opening amount; and
> 3. no opening amount entered / no opening amount confirmed.
>
> “No opening amount entered” SHALL NOT be interpreted as a confirmed zero. A confirmed zero SHALL be an explicit user-confirmed state, not inferred from a missing amount.
>
> **Tracking Start SHALL NOT store the numeric opening amount**, a copy/snapshot of that amount, or a second balance value in any structured field, note, provenance payload or other part of the record. For a confirmed positive, non-zero opening amount, the amount SHALL exist only in the Financial Opening Balance operation and its required financial/accounting records. Tracking Start SHALL carry only a logical reference to that Financial Opening Balance operation; the reference representation is not selected here. Any amount needed for display or audit must be read from the linked financial operation, never from a duplicated Tracking Start value.
>
> For explicit zero and no amount entered/unconfirmed, there is no Financial Opening Balance operation and therefore no Opening Balance operation reference.
>
> Tracking Start is not an Account balance, a Transaction, a Journal, a Ledger Entry, a Genesis Financial Event, or a substitute accounting record. It does not create a balance, post to the Ledger, or act as a second source of financial truth.

The exact persistence representation, field names, enum/value codes, source taxonomy, nullability, update policy and relationship constraints are intentionally not specified in this accepted ADR amendment. They require a later technical contract.

### 3.3 Account creation workflow

Replace the unconditional Genesis workflow with this conditional workflow:

1. The application service orchestrates Account creation as Reference Data and the initial Tracking Start record.
2. If, and only if, the opening-information state is confirmed positive and non-zero, the application service invokes FinancialOperationEngine for the financial Opening Balance. The numeric amount is supplied to and persisted by the financial operation path, not copied into Tracking Start.
3. FinancialOperationEngine creates the required Opening Balance Transaction, Journal and Ledger Entries under the accepted financial UnitOfWork and ADR-082 rules. The Tracking Start record carries a logical reference to that financial operation.
4. If the opening-information state is explicitly confirmed zero, no financial Opening Balance operation or zero-value financial row is created.
5. If no opening amount was entered or confirmed, no financial Opening Balance operation is created.
6. The same scope rule applies to system-managed user Accounts, including the Temporary Debt Account when ADR-082's lazy-creation condition is met; it does not apply to system Ledger Accounts.

**Atomic committed-state invariant:** When the opening-information state is confirmed positive and non-zero, the Account, its Tracking Start positive-state marker and operation reference, and the corresponding FinancialOperationEngine-created Opening Balance with its required Transaction, Journal and posted Ledger Entries SHALL become visible as one all-or-nothing committed business result. A committed Tracking Start SHALL NOT be left in the confirmed-positive state without its linked, successfully posted financial Opening Balance and required accounting records. If any required part fails, the workflow SHALL NOT leave a committed positive-confirmed Tracking Start or a partially committed positive-opening workflow. A committed Account + Tracking Start without a financial Opening Balance remains valid only for the explicit-zero or no-amount-entered states.

The invariant above is a required financial outcome, not a selection of the persistence mechanism. The Account-creation retry and financial idempotency direction is decided under OD-05 in Section 5.1. Exact operation_id derivation, field names, constraints and the technical mechanism by which FinancialOperationEngine joins the Application Service's existing SQLite transaction remain subject to the successor technical design.

The workflow SHALL NOT manufacture a zero-value Transaction, Journal, Ledger Entry or Genesis Financial Event to make the Account appear to have a financial opening operation.

A positive Opening Balance remains subject to ADR-082's positive amount/currency detail, effective instant/local-date and stable operation identity requirements. Asset/liability posting direction continues to follow Account and Ledger normal-side semantics; amounts are not made negative to encode the posting direction.

### 3.4 Deterministic history and financial truth

Replace the universal Genesis invariants:

- “Every Account has exactly one Genesis Financial Event.”
- “No Account enters Financial Truth without an Opening Balance operation.”

with:

> Every Wafferly user Account SHALL have an initial Tracking Start record that identifies when its tracking begins and the opening-information state category that was confirmed or left unentered. This includes system-managed user Accounts such as the Temporary Debt Account; it excludes system Chart/Ledger Accounts, which are not user Accounts.
>
> The Tracking Start record SHALL NOT store or mirror a numeric opening amount. A Financial Opening Balance event exists only when a positive, non-zero opening amount is confirmed and posted through FinancialOperationEngine; the amount exists only in that financial operation and its associated accounting records, and Tracking Start refers to that operation.
>
> An Account may therefore have a Tracking Start without a financial Opening Balance event when its state is explicit zero or no amount entered. This is valid and does not create zero-value Financial Truth.
>
> A committed positive-confirmed Tracking Start SHALL have its linked, successfully posted Opening Balance and required accounting records. No committed partial positive-opening state is permitted.
>
> Transactions and posted Ledger Entries retain their accepted financial-truth and balance-authority roles. Tracking Start does not become a parallel financial ledger, balance snapshot or balance source.

### 3.5 Consequences and implementation notes

Replace the consequence that zero opening balances create a Financial Operation and the implementation assumption that every Account receives a Genesis Journal/Transaction with:

- Tracking Start is recorded for every Account independently of whether an opening amount is supplied.
- A confirmed zero and a missing/unentered amount are distinct states.
- Only a confirmed positive, non-zero opening amount invokes the financial Opening Balance operation.
- The positive Opening Balance continues through FinancialOperationEngine and must retain its required Transaction, Journal and Ledger Entries.
- No zero-value financial rows are created; ADR-082 and the target database's positive amount constraints are not relaxed.
- Account creation remains a workflow orchestrated by the application service; Tracking Start does not expand FinancialOperationEngine's responsibility to Reference Data.
- For Gold V1, the conceptual initial sequence is “Tracking Start then Position Recognition,” not “zero Genesis then add existing gold.” The investment operation, valuation and Position Register rules remain subject to the approved Investment Domain V4 contracts and are not specified here.
- Tracking Start stores the opening-information state category and provenance, not a numeric amount or duplicate balance snapshot. A positive amount remains solely in its linked Financial Opening Balance operation.
- The positive-confirmed state and the associated posted Opening Balance are one all-or-nothing committed business result. A committed positive state without its linked financial effect is invalid.
- Every user Account receives Tracking Start, including system-managed user Accounts such as Temporary Debt; system Chart/Ledger Accounts are excluded because they are not user Accounts.

## 4. Existing ADR-082 rules preserved without change

This amendment does not replace or relax ADR-082. In particular:

- Opening Balance details continue to identify one affected user Account, positive amount/currency, effective instant/local date and stable operation identity.
- Positive asset Opening Balance posting remains debit Asset Ledger Account / credit Opening Equity Ledger Account.
- Positive liability Opening Balance posting remains credit Liability Ledger Account / debit Opening Equity Ledger Account.
- Opening Equity remains a Ledger Account, never a user Account.
- Book scoping, Account-to-Ledger mapping, currency, balanced Journal/Entries, posted-Ledger balance authority after Drift cutover, immutable date/timezone metadata and the single FinancialOperationEngine writer remain in force.
- Financial effects and the required event/Journal/Ledger records must commit atomically under the real operation UnitOfWork.
- The Tracking Start positive-state marker and its logical reference must not become committed without the linked successfully posted positive Opening Balance and required accounting records. Exact cross-workflow transaction orchestration remains a technical design item; the financial outcome invariant is mandatory.
- The numeric opening amount is not duplicated in Tracking Start. The linked Financial Opening Balance operation and its financial/accounting records remain the only persisted amount/effect source.

### 4.1 Negative / overdraft opening amounts — outside this amendment

A negative observed balance at the tracking boundary (for example, an overdrawn bank account) is outside this amendment's scope. This amendment defines only positive, non-zero Opening Balance operations, explicitly confirmed zero, and no amount entered/unconfirmed. It does not authorize a negative Opening Balance transaction, reinterpret a negative amount as an overdraft liability, or infer a new Account nature. An overdraft / negative-start treatment requires a separate explicit financial/product decision and contract; it must not be inferred from this amendment.

The amendment changes the rule for whether a financial Opening Balance operation is created; it does not change how a valid positive Opening Balance is represented or posted.

## 5. Owner decisions and remaining open questions

### 5.1 OD-05 — CLOSED: Tracking Start and Receipt/Idempotency (Owner decision, 14 December 2026)

The Project Owner decided that Tracking Start does not receive a financial Receipt of its own, and the D-13 contract is not expanded to cover Account creation. The Account-creation workflow is protected by stable natural idempotency and one atomic SQLite transaction:

1. The Account identifier is generated once when the Account-creation attempt begins. The same identifier is retained and reused by every retry. A retry for an already-saved Account resolves and returns that same Account; it must not create another Account.
2. Exactly one Tracking Start is allowed per Account, enforced by a database uniqueness constraint. Tracking Start has no separate financial Receipt and no independent D-13 operation result.
3. When a positive Opening Balance exists, its `operation_id` is derived deterministically from the stable Account identifier within the Opening Balance operation namespace. A retry therefore resolves the same financial Receipt under the existing D-13 contract and returns the same financial result without creating a second financial effect. The Receipt belongs to the financial Opening Balance operation only.
4. Account + Tracking Start + (when present) the financial Opening Balance are committed in one SQLite transaction opened by the Application Service. FinancialOperationEngine executes within that transaction. The all-or-nothing committed-state invariant in Section 3.3 remains mandatory.

The decision is directional, not a physical schema or API design. The exact `operation_id` derivation, field names, database constraint names and the technical mechanism for running FinancialOperationEngine inside the Application Service's already-open transaction remain for the successor technical design. Do not create a financial Receipt for Tracking Start or add Account creation to D-13.

**Required Phase 3 acceptance tests:**
- Prove FinancialOperationEngine executes inside the Application Service's SQLite transaction, without opening an independent transaction/connection that breaks atomicity.
- Verify retry after successful creation returns the same Account and Tracking Start, and for a positive Opening Balance returns the same D-13 financial result without duplicate effects.
- Verify retry after an injected failure leaves no partial Account/Tracking Start/Opening Balance state and then safely succeeds with the same Account identifier.
- Verify behavior after app process closure/restart following success and following failure.
- Run two simultaneous Account-creation attempts using the same Account identifier; exactly one Account and one Tracking Start may result, with no duplicate financial Opening Balance effect.

OD-05 is closed at the Owner-decision level. Its implementation and acceptance evidence remain outstanding for Phase 3; this decision does not close Gate A or Gate B.


### OD-06 — Imported transactions dated before Tracking Start

The treatment of historical transactions imported from other personal-finance applications when their dates precede an Account's Tracking Start or financial Opening Balance date remains an open Owner question. This amendment does not choose backdating, exclusion, balance recalculation, a new opening boundary, or any ordering policy.

### Other technical details outside this amendment

This accepted amendment intentionally does not select:
- the physical table(s), columns, enum values, keys, indexes, triggers or foreign keys for Tracking Start;
- mutability, correction, deletion, retention or audit policy for Tracking Start;
- source/provenance type taxonomy;
- migration/backfill mechanics for data outside the approved current Pre-Launch Reset scope;
- whether Tracking Start date/instant is represented by one field or multiple fields; or
- any changes to D-13 replay or First Slice Receipt semantics.

These are not to be designed implicitly while reviewing the wording of this ADR amendment.

### OD-07 — Later entry or correction of opening information

The Owner has not yet decided how to treat opening information entered or changed after Tracking Start has already been recorded. This includes, at minimum, a user who initially selects “no amount entered” and supplies a positive amount later, a user who explicitly confirms zero and later discovers the account did have funds, and a user who discovers that a previously recorded positive Opening Balance amount was wrong.

The following are explicit Owner questions that remain open and are not decided by this accepted amendment:

- **Effective date / time:** If a positive amount is entered later, is the resulting financial operation effective at the original Tracking Start date/instant or at the later entry/confirmation time?
- **Late first entry:** Does a later positive amount create a backdated Opening Balance, a new current-dated financial operation, or follow another accepted treatment?
- **Previously confirmed zero:** If an explicit zero is later found to be wrong, what financial operation corrects the resulting difference while preserving history?
- **Previously recorded positive amount:** If the original positive Opening Balance amount is wrong, should the case use an accepted correction/invalidation path, Balance Reconciliation under ADR-039, or another dedicated Opening Balance correction contract?
- **Operation eligibility:** ADR-038's current generic correction contract lists Expense, Income and Transfer; it does not establish that generic correction currently supports Opening Balance. The Owner must not assume ADR-038 applies to Opening Balance without a separate accepted extension/contract.

OD-07 remains open. This amendment does not choose whether Tracking Start can be changed, whether an existing Opening Balance is corrected, reversed, reconciled or supplemented, what effective date applies, or how history is preserved. No post-creation update behavior is authorized by implication.

### Pre-Launch Reset and historical Account / Genesis data

The owner-approved Version 2 baseline records **Pre-Launch Reset** and states that importing experimental Hive data is not required. Therefore, within the current Hive-to-Drift cutover, no backfill of existing experimental Hive Accounts or their historical zero-Genesis records is required or included. The target store is established through its accepted fresh-create/bootstrap path, and each Account created in that target lifecycle receives its Tracking Start under this amendment if accepted.

This closes the Hive experimental-data backfill question for the current pre-launch cutover only. It does not decide or waive migration requirements for real user data in any future post-launch version upgrade.

## 6. Historical implementation and verification record

The current Accepted ADR-021 records historical implementation and verification of zero-value Genesis behavior, including a successful zero-opening scenario. Those statements describe the prior implementation and its historical verification; they are not evidence that the newly approved Tracking Start direction has been implemented or tested.

The zero-Genesis behavior is superseded prospectively by this accepted amendment. Preserve the historical implementation record and all historical test results exactly as records of the former behavior; do not rewrite them as evidence that the new behavior had already been implemented or verified.

The new behavior will require its own implementation and tests under the separately authorized Phase 1/Phase 3 work, including at minimum:
- every Account receives Tracking Start;
- explicit zero is distinguishable from no opening amount entered;
- neither explicit zero nor missing amount creates financial rows;
- a confirmed positive amount creates the valid positive Opening Balance operation through FinancialOperationEngine;
- asset and liability posting directions remain correct under ADR-082; and
- all created financial records are atomic.

These are required future acceptance conditions, not tests run or passed by this amendment.

## 7. Accepted amendment effect and boundaries

The Project Owner accepted this amendment on 14 December 2026. Effective from that acceptance, it supersedes prospectively only the ADR-021 passages that require a zero-value Genesis Financial Operation for every Account and the dependent universal-Genesis workflow/consequences. All unrelated ADR-021 decisions remain in force.

The original ADR-021 retains its historical implementation and verification text unchanged, with a note linking to this accepted amendment. No historical execution record or test result is deleted, rewritten or reclassified.

This accepted amendment establishes the financial and domain invariants but does not choose the physical successor schema or implementation. The next Phase 1 work is the separately Owner-directed Prime-86-derived successor `.drift` candidate and its pinned Drift 2.31.0 validation. OD-05 is closed as an Owner direction; its required implementation tests remain pending for Phase 3. OD-06 and OD-07 remain open until their respective product workflows are designed.


---

## Owner acceptance record — 14 December 2026

The Project Owner explicitly accepted the current amendment text identified at commit `92f79605a336ddfe5264390341c3a954bf6d278f` and approved its integration through PR #8.

Accepted scope includes:
- no duplicate numeric amount or balance snapshot in Tracking Start;
- positive-confirmed Tracking Start must link to its posted financial Opening Balance, committed atomically;
- system-managed user Account coverage and system Ledger Account exclusion;
- negative / overdraft opening amounts outside scope;
- Pre-Launch Reset exclusion of experimental Hive Account / Genesis backfill;
- OD-05 direction and boundaries in Section 5.1.

**Owner decision:** OWNER-ACCEPTED — 14 December 2026. OD-06 and OD-07 remain open. Technical implementation and validation are still pending and are not represented as passed.
