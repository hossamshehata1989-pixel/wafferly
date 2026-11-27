# Wafferly Gold V1 — ADR Canonical Crosswalk & Dependencies

**Review:** 03  
**Prepared:** 2026-11-27  
**Basis:** Uploaded `docs(5).zip` snapshot, including Review 02, accepted ADR source texts, and the owner's explicit approval of the Gold-specific architecture direction in this conversation.  
**Status:** Read-only reconciliation and decision-recording artifact; not a canonical ADR, schema approval, or implementation authorization.  
**Supersedes for review purposes:** `11-ADR-CANONICAL-CROSSWALK-AND-DEPENDENCIES-REVIEW-02.md` (Review 02 retained unchanged).

> This review is limited to the uploaded documentation snapshot and the owner's approval in this conversation. It does not verify live Git HEAD, the uncommitted working tree, source-code state, or remote repository. No official ADR numbers are assigned here. Owner approval applies to the Gold V1-specific design choices recorded below; it does not amend or override accepted shared ADRs.

## 1. Purpose and authority rule

Gold V1 specializes Waffer's approved Investment Domain. It must preserve the existing Accounts, Financial Operation, Transaction, Ledger, Money, Opening Balance, correction, and local-persistence boundaries rather than create parallel financial truth.

Evidence order for this review:

1. An individual ADR marked Accepted, read with its explicit accepted amendments/addenda.
2. An approved domain document for domain scope (`docs/domains/investments.md`, APPROVED V4).
3. A dated review/evidence artifact only for the implementation facts and limitations it actually inspected.
4. A Review Candidate, Audit Draft, or review-only patch is not promoted to canonical authority by its filename or references.

`docs/02-ADR/ADR-INDEX.md` in the uploaded snapshot identifies itself as an Audit Draft generated from an older snapshot. It is not sufficient to allocate the next ADR number or resolve conflicting files.

## 2. Verified authority crosswalk

| Topic | Source in uploaded snapshot | What it establishes | Gold V1 disposition |
|---|---|---|---|
| Investment Domain | `docs/domains/investments.md` — APPROVED V4 | Gold is an Investment Asset; Investment Accounts are real Accounts in the Accounts Layer; investment activity is represented by Transactions; investment valuation is derived; current valuation contributes to Net Worth. | Gold-specific Position Register and lot detail may specialize this domain, without redefining Accounts, Transactions, or Ledger. |
| Opening Balance / Genesis | `docs/02-ADR/ADR-021-Financial Truth Boundary & Opening Balance Modeling.md` — Accepted | Opening Balance is a Financial Operation, not Account state. Every Account has exactly one Genesis Opening Balance operation, including zero-value opening balances. | A Gold Account has one Genesis only. At-create existing Gold belongs to that Genesis. A later recognition event must not be another Genesis. |
| Opening Balance detail contract | `docs/02-ADR/ADR-082-BOOKS-ACCOUNTS-LEDGER-AND-BALANCE-AUTHORITY.md` — Accepted | Opening Balance details identify one affected User Account, a **positive** amount/currency, effective instant/local date and stable operation identity; positive asset opening debits the asset and credits Opening Equity. | This wording is in tension with ADR-021's explicit zero-value Genesis. The shared-contract discrepancy must be resolved before implementation; this Review 03 does not amend either ADR. |
| Books / Accounts / Ledger | ADR-082 — Accepted | User Account and Ledger Account IDs are distinct; actual Ledger Account instances and postings are Book-scoped; account balances are read through Account-to-Ledger mapping and filtered by Book/currency; unlike currencies are not aggregated without explicit conversion. | Gold-specific owner-approved specialization: each Gold Investment User Account maps to its own dedicated Gold Control Ledger Account in the same Book and account currency. IDs remain distinct. |
| Investment Account status | `docs/domains/investments.md` — APPROVED V4; ADR-082 | Investment Accounts are real asset Accounts; they are not fake system or cash Accounts. | One Position Register belongs to one Gold Investment User Account. Do not use one Book-wide Register that loses account identity. |
| Identity / attribution | `docs/02-ADR/ADR-083-IDENTITY-BOOK-OWNERSHIP-MEMBERSHIP-AND-FINANCIAL-ATTRIBUTION.md` | Book ownership, access membership, financial attribution and Account association are distinct; some Account association semantics remain deferred. | This does not define Gold Account↔Ledger cardinality. Do not use Member/Owner identity as a substitute for the Account-to-Ledger mapping. |
| Financial corrections | `docs/02-ADR/ADR-0015-Financial Corrections.md` — Accepted | Generic Create/Correct/Invalidate boundaries preserve financial history. | It does not define Gold WAC cascade or retroactive disposal allocation; GOLD-DRAFT-10 remains Deferred. |
| Exact domain money | `docs/02-ADR/ADR-034-Exact-Money-Representation.md` — Accepted | Money uses exact Decimal-based domain representation; `double` is not authoritative financial arithmetic. | Do not redefine money arithmetic in Gold documents. |
| Persistence precision | `docs/02-ADR/ADR-081-MONEY-PERSISTENCE-AND-PRECISION.md` — Accepted | Currency amounts persist as bounded integer minor units; Decimal conversion is exact; quantities and unit prices use separate precision from currency scale. | Gold weight, fine weight, quantity and unit price need asset-specific precision; no schema is approved here. |
| Financial execution / persistence boundary | ADR-075 — Accepted, with Gate D P0 amendment dated 2026-11-06 | FinancialOperationEngine is the sole command boundary; eventual Drift UnitOfWork and durable idempotency must be atomic; Hive remains current until approved cutover. | `Investment Position Recognition` is a conceptual Gold operation name only. Its executable command/intent/plan/journal contract is not approved by this review. |
| Engine and mutation boundary | `ADR-003-financial-operation-engine.md`; `ADR-004 #U2014 Domain Mutation Execution.md`; ADR-082 | FinancialOperationEngine is the financial mutation boundary; application services must not mutate Financial Truth directly. | No direct Register write may create/update financial holdings or Book Basis outside a FinancialOperationEngine operation. Read-only derived views are separate. |
| Currency / FX current limit | P0-04, P0-05 and P0-06 reviews dated 2026-11-23 | Reviewed evidence rejects assuming cross-currency execution or implicit FX operations. | Gold Account uses its own approved account currency. No multi-currency cash legs, hidden FX or unlike-currency aggregation are authorized. Read-side FX remains conditional on an approved currency/FX contract. |
| Foundation / migration status | `D1_Restored_Prime_Reconciliation_Matrix_2026-11-27_AMENDED_D8_ME_SESSION.md` | Gate A OPEN, Gate B OPEN, Gate C PARTIALLY VALIDATED, D5 BLOCKED, Schema V1 NOT APPROVED; Hive remains current. | Gold financial writes, schema changes and migrations remain blocked. This snapshot does not authorize implementation. |

## 3. Corrections retained from Review 02

1. ADR-015 is present as `ADR-0015-Financial Corrections.md` and is Accepted. Gold-specific correction mechanics remain unresolved.
2. The approved Investment Domain source is `docs/domains/investments.md`; the Project Rules Review Candidate's ADR-010 label conflicts with the actual `ADR-0010-Financial Transaction Record.md` file.
3. The Project Rules Review Candidate's ADR-012 Multi-Currency label conflicts with the actual `ADR-0012 Financial Execution Plan Completeness.md` file. No canonical accepted Multi-Currency authority was verified in this snapshot.
4. The source ADR-082 requires Account-to-Ledger mapping but does not itself state a universal one-to-one cardinality. The Gold-specific one-to-one rule below comes from the owner's explicit Gold V1 approval in this conversation; it must not be misrepresented as a universal ADR-082 rule.
5. The original Review 02 Genesis question is now resolved at the Gold product/domain workflow level, but the shared ADR-021/ADR-082 wording and the later recognition journal counterpart remain open as described below.
6. Return Since Tracking and Estimated Lifetime Return remain separate owner-approved product views; formula and cash-flow rules remain open.

## 4. Owner-approved Gold V1 architecture resolutions (Review 03)

The following Gold-specific design directions were explicitly approved by the owner on 2026-11-27. They are decision-recorded here, but are not yet canonical ADRs and do not authorize implementation.

### 4.1 Gold Investment Account ↔ Ledger mapping ↔ Position Register

```text
Gold Investment User Account (real Accounts Layer Account)
        │  one-to-one Gold-specific Account-to-Ledger mapping
        ▼
Dedicated Gold Control Ledger Account
        │  same Book and account currency; distinct ID
        ▼
Gold Position Register (belongs to this Gold Investment User Account)
        ├── Instrument Pools
        ├── Acquisition Lots
        ├── Append-only Lot Movements
        └── Immutable Disposal Cost Assignments
```

Approved Gold V1 invariants:

- Each Gold Investment User Account maps to exactly one dedicated Gold Control Ledger Account.
- A Gold Control Ledger Account is not a User Account. It is a Ledger Account with its own ID and same-Book mapping; the two IDs must never be conflated.
- Each Gold Investment User Account owns exactly one Position Register. The Register is not a Book-wide shared register.
- All Pools, Lots and movements in that Register remain attributable to that Investment User Account and Book.
- The mapped Ledger Account carries the aggregate currency-denominated Book Basis. The Position Register carries detailed quantities, Lots and remaining Book Basis components; it is a quantity/cost subledger, not a second GL.
- No fake cash Account, shadow balance, second Ledger, or per-Lot User Account is introduced.
- The account currency and its mapped Ledger currency must match. This decision does not authorize FX or cross-currency postings.

**Boundary:** This is a Gold V1-specific specialization. ADR-082 remains the authority for the underlying identity distinction, Book scope, mapping and post-cutover ledger balance authority. The exact physical schema, mapping row cardinality constraints and implementation are not approved here.

### 4.2 Existing Gold and the single Genesis operation

Three lifecycle cases are now distinguished:

**Case A — Existing Gold is entered during Gold Investment Account creation.**

- The Gold Account receives its one Genesis Opening Balance operation.
- The existing Gold lots and their accepted Book Basis are represented as the opening position detail associated with that same Genesis event.
- The opening asset effect is represented through the dedicated Gold Control Ledger Account and the applicable Opening Equity counterpart under the existing Opening Balance direction.
- No cash purchase or cash movement is fabricated.
- If the Account is created with no holdings, ADR-021's zero-value Genesis rule still applies; the ADR-021/ADR-082 zero-versus-positive wording conflict must be resolved before implementation.

**Case B — The Gold Account has already completed a zero Genesis; the user later adds pre-existing Gold.**

- Do not create a second Genesis Opening Balance.
- Do not record the holdings as a current purchase or fabricate a cash movement.
- Use a distinct conceptual operation named **Investment Position Recognition**.
- The operation records the pre-existing holdings as Lots in the Account's Position Register and distinguishes the original acquisition date, tracking start date and actual recognition/recorded date.
- It is a financial event and must ultimately pass through FinancialOperationEngine and have a matching accounting effect; direct Register mutation is not permitted.
- The exact command/intent schema, recognition counterpart Ledger Account, amount/basis evidence policy and posting rules remain open. This Review 03 does not select Opening Equity, Reconciliation Equity or a new recognition-equity account as the counterpart for the later operation.

**Case C — Gold is acquired after tracking has started.**

- Use the normal Acquisition/Purchase financial operation and actual funding source.
- The cash/funding leg and Gold asset leg must be recorded according to the approved acquisition accounting policy.
- Do not use Investment Position Recognition for a genuinely new purchase.

Additional pre-existing lots added after tracking starts follow Case B's recognition route, not Case A's Genesis route and not Case C's purchase route.

### 4.3 Approved operational boundary

All operations that create or alter Gold financial holdings or Book Basis must ultimately pass through the approved FinancialOperationEngine boundary and commit their financial effects atomically with required Transaction, Journal, Ledger Entry and idempotency records under the applicable shared contracts. Gold services must not directly mutate Financial Truth.

This is a target architecture rule, not a statement that current production implementation already supports it. Gate A/B/C and D5 remain open/partial/blocked in the uploaded evidence.

## 5. Remaining compatibility questions — still open

### 5.1 ADR-021 zero Genesis vs ADR-082 positive amount

ADR-021 explicitly says every Account receives exactly one Genesis Opening Balance operation, including a zero-value opening. ADR-082's detailed Opening Balance section describes a positive amount/currency. The two source texts are not identical. Gold V1 must not silently amend either. A shared ADR amendment or explicit authoritative clarification is needed to state whether zero-value Genesis creates a zero Journal/Entry set or follows another already-approved representation, while preserving one Genesis identity per Account.

### 5.2 Investment Position Recognition accounting

The owner approved the existence and role of a distinct later-recognition operation, but not its accounting implementation. Resolve:

- canonical FinancialOperation/intent/plan identity and idempotency contract;
- whether recognition uses an existing equity Ledger Account or a new dedicated chart account;
- debit/credit direction and the exact Book Basis amount recognized;
- evidence and authorization required for actual, declared or deemed basis;
- how the operation links its Lots, Transaction, Journal and Ledger Entries;
- treatment of partial recognition, corrections and duplicate/replayed submissions.

No implementation should guess these fields or counterpart account.

### 5.3 Genesis detail linkage and basis

Specify how opening Lots and Book Basis detail attach to the one Genesis operation while the financial effect remains one Account-scoped Opening Balance. Confirm whether a Gold opening position can have mixed basis provenance across Lots but one aggregated Book Basis posting. Retain the rule that no fake cash movement is created.

### 5.4 Precision and currency

The Gold-specific mapping is within one Account's Book and currency. Confirm supported V1 currency scope against a canonical currency authority; do not infer Multi-Currency support from the Project Rules Review Candidate or ADR-081 precision scales. Quantity/weight and unit price precision remain separate from currency precision.

### 5.5 Gold returns and corrections

Return Since Tracking and Estimated Lifetime Return remain distinct. Complete formulas, denominator, cash-flow treatment, partial disposal logic and annualization labels before calculation implementation. GOLD-DRAFT-10 remains Deferred for WAC cascades, corrected lots already consumed, realized result restatement and prior-period handling.

## 6. Draft disposition after Review 03

| Draft | Review 03 disposition | Remaining blocker |
|---|---|---|
| GOLD-DRAFT-01 — Domain & Position Register | Gold-specific 1:1 Account-to-dedicated-Ledger mapping and one Register per Gold Investment Account approved in principle | Physical schema, account currency, Book constraints, reconciliation tests and canonical ADR placement |
| GOLD-DRAFT-02 — Book Basis & Cost Components | Retain as candidate Gold-specific ADR | Final posting and fee account mapping against common accounting policy |
| GOLD-DRAFT-03 — Instrument, Pool & Costing | Retain as candidate Gold-specific ADR | Final validation of Pool invariants and immutable disposal assignments; corrections deferred |
| GOLD-DRAFT-04 — Opening & Historical Basis | Genesis vs later-recognition workflow direction approved | ADR-021/082 zero-opening clarification; recognition counterpart, basis/evidence policy and operation contract |
| GOLD-DRAFT-05 — Acquisition, Disposal & Accounting | Retain as candidate Gold-specific ADR | Engine operation contract, account mapping, fees and realization posting |
| GOLD-DRAFT-06 — Market Data & Price Qualification | Retain as candidate Gold-specific ADR | Provider, licensing, caching, refresh cost/quota and source qualification |
| GOLD-DRAFT-07 — Valuation, Net Worth & FX | Retain as candidate Gold-specific ADR | Canonical currency/FX authority and completed return formula semantics |
| GOLD-DRAFT-08 — Historical Valuation & Local-First | Retain as candidate ADR or merge after scope comparison | Evidence retention and As-Known-Then reproducibility |
| GOLD-DRAFT-09 — Custody & Reconciliation | Split/merge: custody with Draft-01; invariants stay with owning drafts | Avoid duplicated controls |
| GOLD-DRAFT-10 — Correction Compatibility | Deferred; no correction mechanism ADR | Shared correction, WAC cascade and prior-period policy |

No universal Investment Engine ADR should be created from Gold-only evidence.

## 7. Foundation and implementation status

Latest dated evidence in the uploaded snapshot (`D1_Restored_Prime_Reconciliation_Matrix_2026-11-27_AMENDED_D8_ME_SESSION.md`):

| Gate / item | Snapshot status | Gold consequence |
|---|---|---|
| Gate A — real SQLite atomicity | OPEN | No Gold multi-record financial write integration |
| Gate B — durable idempotency / replay | OPEN | No Gold financial operation can be enabled |
| Gate C — exact target compatibility | PARTIALLY VALIDATED | No production target/cutover claim |
| D5 Financial Operations integration | BLOCKED | Gold remains design/documentation only |
| Schema V1 | NOT APPROVED | No Gold schema or migration into active schema |
| Current application storage | Hive remains current until approved Drift cutover | Do not claim production Drift/ledger-authoritative balances today |

## 8. Numbering and installation controls

- Do not assign official ADR numbers from this snapshot.
- Do not update `docs/02-ADR/ADR-INDEX.md`; it remains an Audit Draft in the uploaded snapshot.
- Verify live Git HEAD, canonical ADR register and reference graph before renumbering, moving or amending ADRs.
- Keep original drafts and Reviews 01/02 unchanged. Review 03 is an additional owner-approved Gold design-decision layer, not a replacement of accepted source ADRs.
- Do not move the ten Gold drafts into `docs/02-ADR/` until each is accepted as a new ADR, approved as an amendment, merged, or explicitly deferred.

**Review 03 conclusion:** The Gold-specific Account/Ledger/Register structure and the three existing-Gold lifecycle routes are owner-approved design directions. The shared ADR-021/ADR-082 zero-opening wording conflict, later-recognition counter-account and executable operation contract remain open. Foundation gates remain open/partial/blocked; no financial implementation is authorized.
