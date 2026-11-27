# Wafferly Gold V1 — ADR Canonical Crosswalk & Dependencies

**Review:** 02  
**Prepared:** 2026-11-27  
**Basis:** Uploaded `docs(4).zip` snapshot  
**Status:** Read-only reconciliation artifact; not an ADR, approval record, or canonical register update  
**Supersedes for review purposes:** `11-ADR-CANONICAL-CROSSWALK-AND-DEPENDENCIES.md` (original retained unchanged)

> This review is limited to the uploaded documentation snapshot. It does not verify the live Git branch/HEAD, uncommitted working tree, source-code state, or remote repository. No official ADR numbers are assigned here.

## 1. Purpose and authority rule

Gold V1 specializes Waffer's approved Investment Domain. It must preserve the existing Accounts, Financial Operation, Transaction, Ledger, Money, Opening Balance, correction, and local-persistence boundaries rather than create parallel financial truth.

For this review, use the following evidence order:

1. The text of an individual ADR marked Accepted, read together with any explicit later accepted amendment/addendum.
2. An approved domain document for domain scope (for example `docs/domains/investments.md`).
3. A dated review/evidence artifact only for the implementation facts and limitations it actually inspected. A review artifact is not itself an ADR or approval.
4. A document marked Review Candidate, Audit Draft, or similar is not promoted to canonical authority by its filename or by references inside it.

The `ADR-INDEX.md` in this snapshot explicitly identifies itself as an Audit Draft generated from an older snapshot. It is not sufficient to allocate the next ADR number or resolve conflicting files.

## 2. Verified authority crosswalk

| Topic | Source found in this snapshot | What the source actually establishes | Gold V1 disposition |
|---|---|---|---|
| Investment Domain scope | `docs/domains/investments.md` — **Status: APPROVED, Version V4** | Investments are distinct from Savings; Gold is an Investment Asset; Investment Accounts are real Accounts in the Accounts Layer; investment activity is represented by Transactions; current valuation contributes to Net Worth; ownership chain is Accounts → Transactions → Ledger, while valuations are derived from investment data. | Use this approved domain document as the current scope authority. Gold drafts may specialize the position, lot, pricing, and valuation detail that this document does not define. |
| Project Rules investment reference | `docs/implementation/Wafferly_Project_Rules_P0-01_REVIEW_CANDIDATE.md` | This **Review Candidate** labels “ADR-010 — Investment Domain” and includes Gold, precious metals, stocks, cost basis, valuation, and market prices in scope. | Do not cite this as proof that a canonical accepted ADR-010 Investment Domain file exists. Reconcile the candidate numbering before using it in ADR metadata. |
| Actual ADR-0010 file | `docs/02-ADR/ADR-0010-Financial Transaction Record.md` | Its filename identifies Financial Transaction Record, not Investment Domain. | This conflicts with the ADR-010 label in the Project Rules Review Candidate. Do not assign or cite ADR-010 as Investment Domain until the canonical mapping is resolved. |
| Project Rules multi-currency reference | `docs/implementation/Wafferly_Project_Rules_P0-01_REVIEW_CANDIDATE.md` | This **Review Candidate** labels “ADR-012 — Multi-Currency Support” as in scope. | This is a scope statement in a review candidate, not proof of an accepted Multi-Currency ADR. |
| Actual ADR-0012 file | `docs/02-ADR/ADR-0012 Financial Execution Plan Completeness.md` | Its title and content concern Financial Execution Plan Completeness, not Multi-Currency. | The ADR-012 numbering reference is unresolved. Do not cite ADR-012 as currency authority. No separate accepted Multi-Currency ADR was identified in this snapshot. |
| Opening Balance / Genesis | `docs/02-ADR/ADR-021-Financial Truth Boundary & Opening Balance Modeling.md` — **Accepted** | Opening Balance is a Financial Operation, not an Account property. Every Account has exactly one Genesis Opening Balance Financial Operation, including a zero-value opening. | Gold onboarding must reconcile with the one-Genesis-operation-per-Account invariant. See Section 4; this is an open compatibility issue, not permission to create multiple Opening Balance operations for one Account. |
| Financial corrections | `docs/02-ADR/ADR-0015-Financial Corrections.md` — **Accepted** | The Financial Engine supports Create, Correct, and Invalidate Financial Truth; corrections are not generic CRUD and the Planner/Financial Policies determine the correction strategy. | Correct the previous crosswalk: ADR-015 exists in the uploaded snapshot and is Accepted. Its general policy does not decide the Gold-specific WAC cascade or prior-period restatement. Keep GOLD-DRAFT-10 deferred. |
| Exact domain money | `docs/02-ADR/ADR-034-Exact-Money-Representation.md` — **Accepted** | `Money` backed by `Decimal` is the authoritative domain representation; `double` is not authoritative financial arithmetic. | Reference; do not redefine money arithmetic in Gold ADRs. |
| Persistence precision | `docs/02-ADR/ADR-081-MONEY-PERSISTENCE-AND-PRECISION.md` — **Accepted** | Currency amounts persist as bounded integer minor units; Decimal↔storage conversion must be exact; asset quantities and unit prices use separate precision from currency scale. | Gold weight, fine weight, quantity, and unit-price precision must be asset-specific. No SQL/schema is authorized by these drafts. |
| Drift cutover and atomic operation boundary | `docs/02-ADR/ADR-075-HIVE-TO-SQLITE-DRIFT-MIGRATION.md` — **Accepted** (Gate D P0 amendment dated 2026-11-06) | Drift/SQLite is the target local source of truth after cutover; a real SQLite UnitOfWork and atomic effects/idempotency are required; Hive remains current until the approved cutover. The ADR references ADR-003, ADR-004, ADR-007, and ADR-034. | Gold writes must eventually use the one approved FinancialOperationEngine and one real UnitOfWork. This is not implementation authorization; Gate status remains open/blocked (Section 5). |
| Engine / mutation boundary | `ADR-003-financial-operation-engine.md` and `ADR-004 #U2014 Domain Mutation Execution.md` | ADR-003 describes the FinancialOperationEngine single entry point and is marked Accepted – Implementation Pending; ADR-004 states the Engine executes financial mutations and the Application Layer does not mutate Financial Truth directly. | Reference these actual files by verified filename/title only, subject to their implementation status. Do not create a Gold-specific writer or independent register mutation path. |
| Single-writer filename conflict | `docs/02-ADR/ADR-007 Financial Engine is the only writer of Financial Truth..md` | Filename says ADR-007, but the document heading says **ADR-0012**. ADR-075 and ADR-082 reference the single-writer boundary by the ADR-007 label. | Treat as an unresolved document identity/number conflict. For Gold's operational boundary, cite the explicit accepted rule in ADR-082 and ADR-075 pending canonical cleanup; do not silently rename or renumber source files. |
| Book / Account / Ledger authority | `docs/02-ADR/ADR-082-BOOKS-ACCOUNTS-LEDGER-AND-BALANCE-AUTHORITY.md` — **Accepted** | User Accounts and Ledger Accounts have distinct identities; Investment Accounts are asset Accounts; Account↔Ledger mapping is required; Book and currency scope balances/postings; posted Ledger Entries become balance authority after Drift cutover; unlike currencies must not be summed without explicit conversion. | The Gold draft must explicitly reconcile its Investment User Account identity, Account→Ledger mapping, and Position Register scope. Do not assume one Gold Control Ledger Account per Book/currency until its cardinality and mapping are proven against ADR-082 and the unresolved currency policy. |
| Currency / FX current limit | `docs/implementation/P0-04_CURRENCY_FINANCIAL_GUARDS_LEDGER_MAPPING_REVIEW_2026-11-23.md`; `P0-05_SCHEMA_CANDIDATES_AND_MIGRATION_EVIDENCE_REVIEW_2026-11-23.md`; `P0-06_D2B_PRIME_RECONCILIATION_AND_SCHEMA_SAFEGUARDS_2026-11-23.md` | Current transfer guard rejects cross-currency transfers; no FX operation contract is approved by these reviews; DDL/schema candidate evidence does not prove production operation support. | No hidden FX or cross-currency Gold cash legs. Read-side FX valuation remains conditional on an approved ExchangeRateSnapshot and account/currency policy. Currency scales in ADR-081 do not themselves authorize FX operations. |
| Latest Foundation / migration evidence | `docs/implementation/D1_Restored_Prime_Reconciliation_Matrix_2026-11-27_AMENDED_D8_ME_SESSION.md` | The latest dated matrix states Gate A OPEN, Gate B OPEN, Gate C PARTIALLY VALIDATED, D5 BLOCKED, and Schema V1 NOT APPROVED. It explicitly says production Drift UnitOfWork, complete replay/idempotency proof, runtime balance correctness, and cutover are not yet proven. | Keep Gold financial operations design-only. Draft acceptance cannot close these gates or authorize implementation. |

## 3. Corrections to Review 01

1. **ADR-015:** the file `docs/02-ADR/ADR-0015-Financial Corrections.md` is present and says `Status: Accepted`. Review 01's statement that the exact source was not verified is corrected. Gold-specific correction mechanics remain unresolved.
2. **ADR-010:** the approved Investment Domain source found is `docs/domains/investments.md` (APPROVED V4). The Project Rules Review Candidate's ADR-010 label conflicts with the actual `ADR-0010-Financial Transaction Record.md` file. Do not treat ADR-010 as a verified Investment Domain ADR.
3. **ADR-012:** the Project Rules Review Candidate's Multi-Currency label conflicts with `ADR-0012 Financial Execution Plan Completeness.md`. Do not treat ADR-012 as a verified Multi-Currency ADR.
4. **Investment Account / Ledger mapping:** `docs/domains/investments.md` requires real Investment Accounts, and ADR-082 requires distinct User Account and Ledger Account identities with mapping. The Gold draft's `one Gold Control Account per supported Book/currency scope` is not yet reconciled with this requirement.
5. **Opening Genesis:** ADR-021's one-and-only Genesis Opening Balance operation applies to every Account, including zero-value Accounts. GOLD-DRAFT-04 must handle a Gold Account whose Genesis operation has already been committed.
6. **Return metrics:** the Gold decision record must include the previously owner-approved separation between Return Since Tracking and Estimated Lifetime Return; exact calculation rules are still to be specified.
7. **Gate evidence:** use the 2026-11-27 amended D1 matrix as the latest dated gate evidence in this archive, not only the older November 18/23 summaries.

## 4. Gold-specific compatibility questions that remain open

### 4.1 Investment User Account ↔ Ledger mapping ↔ Position Register

The approved Investment Domain makes a Gold Portfolio an Investment Account (a real User Account). ADR-082 distinguishes that User Account from its mapped Ledger Account and requires the posting/balance relationship to be Book- and currency-consistent.

GOLD-DRAFT-01 currently describes a Gold Control Ledger Account per supported Book/currency scope, while the Position Register holds Lots and detailed remaining Book Basis. The current text does not yet fully specify:

- whether the Gold Position Register belongs to one Gold Investment User Account or is shared at Book level;
- whether each Gold Investment Account maps to its own Gold Control Ledger Account or whether a shared control account is intended;
- how several Gold portfolios, if allowed in one Book, remain attributable and reconcilable;
- whether the Book/currency cardinality follows the user-account mapping or an independently shared control-account design.

**Disposition:** keep the control-account cardinality open. Before accepting GOLD-DRAFT-01, draw and validate the complete identity/mapping chain against ADR-082 and the approved schema target. Do not create a fake cash Account, a second Ledger, or a Book-wide balance that loses user-account identity.

### 4.2 Gold onboarding versus the one Genesis Opening Balance

ADR-021 says every Account has exactly one Genesis Opening Balance Financial Operation, even when the opening value is zero. GOLD-DRAFT-04 says existing Gold enters through an Opening Operation effective at TrackingStartDate.

These requirements are compatible only if the workflow defines how the Gold position is represented in the Account's single Genesis operation, or defines an explicitly approved non-Genesis operation for a later onboarding event. The current draft does not settle that lifecycle.

At minimum, review these cases separately:

1. Existing Gold is entered while the Gold Investment Account is first created and its Genesis operation is being prepared.
2. The Gold Investment Account has already been created with a zero Genesis operation, and the user later adds pre-existing Gold.
3. A user adds additional historical holdings after tracking has already started.

**Disposition:** no second Genesis Opening Balance operation may be assumed. Do not silently reinterpret a later onboarding event as a purchase, cash movement, or correction. Resolve this in GOLD-DRAFT-04 and, if necessary, an explicit amendment/extension to the shared Opening Balance contract before implementation.

### 4.3 Return metrics and historical-price estimates

The Gold decision set includes two distinct views:

- **Return Since Tracking:** performance over the period Wafferly has tracked the position.
- **Estimated Lifetime Return:** an explicitly estimated view that may use historical metal-price evidence for a known/estimated acquisition period. It must not be presented as actual historical purchase cost or as a documented invoice return.

Where an actual invoice/cost record is available, any invoice-based result must be labelled separately from the estimated historical-metal-value result. The current drafts do not yet specify complete formulas, denominator rules, partial disposals, cash-flow treatment, or annualization; those remain to be written before calculation implementation. XIRR/TWR remain deferred.

### 4.4 Currency and valuation scope

ADR-081's list of currency precision scales is not a cross-currency transaction approval. Current P0 reviews reject implicit FX/cross-currency transfers and require an explicit FX operation contract before such execution is allowed.

**Disposition:** Gold V1 may preserve a local-currency valuation and show a second-currency read-side figure only after ExchangeRateSnapshot semantics and the Investment Account / Ledger currency mapping are approved. No multi-currency purchase/sale cash legs or implicit base-currency conversion are authorized by this pack.

### 4.5 Correction / WAC dependency

ADR-015 and ADR-082 establish generic correction/invalidation boundaries (preserve history, append compensating/replacement effects, atomic links and ledger entries). They do not decide how to replay a WAC pool after a corrected historic lot changes downstream disposals.

**Disposition:** GOLD-DRAFT-10 remains Deferred. No Gold-specific correction table, adjustment journal, mutation of prior DisposalCostAssignments, or automatic WAC restatement is approved.

## 5. Foundation and implementation status

The latest dated evidence in the archive is `D1_Restored_Prime_Reconciliation_Matrix_2026-11-27_AMENDED_D8_ME_SESSION.md`:

| Gate / item | Snapshot status | Gold consequence |
|---|---|---|
| Gate A — real SQLite atomicity | OPEN | No Gold multi-record financial write integration |
| Gate B — durable idempotency / replay | OPEN | No Gold financial operation can be enabled |
| Gate C — exact target compatibility | PARTIALLY VALIDATED | No production target/cutover claim |
| D5 Financial Operations integration | BLOCKED | Gold stays design/documentation only |
| Schema V1 | NOT APPROVED | No Gold schema or migration should be added to the active schema |
| Current application storage | Hive remains current until approved Drift cutover | Do not describe Gold or balances as production Drift/ledger-authoritative today |

Gold market-price retrieval and valuation design can be documented separately from the financial operation path. But this does not authorize a provider choice, credentials, redistribution/caching beyond licensed terms, or production ingestion implementation.

## 6. Recommended disposition of the ten Gold drafts

This is a document-architecture recommendation only; it is not final ADR numbering.

| Draft | Recommended disposition | Blocking reconciliation |
|---|---|---|
| GOLD-DRAFT-01 — Domain & Position Register | Candidate Gold-specific ADR or approved domain addendum | User Account ↔ Ledger Account mapping; Register scope; Gold Control cardinality |
| GOLD-DRAFT-02 — Book Basis & Cost Components | Candidate Gold-specific ADR | Must reference ADR-034/081; confirm posting/rounding rules against shared accounting policies |
| GOLD-DRAFT-03 — Instrument, Pool & Costing | Candidate Gold-specific ADR | Confirm pool invariants and immutable disposal assignment semantics; correction remains deferred |
| GOLD-DRAFT-04 — Opening & Historical Basis | Candidate Gold-specific ADR, with possible shared Opening Balance amendment | Resolve all three Genesis/onboarding cases in Section 4.2 |
| GOLD-DRAFT-05 — Acquisition, Disposal & Accounting | Candidate Gold-specific ADR | Confirm FinancialOperationEngine operation contract, account mapping, fee posting and operation-level realization |
| GOLD-DRAFT-06 — Market Data & Price Qualification | Candidate Gold-specific ADR | Provider, licensing, caching, refresh cost/quota, source qualification and shared/personal data boundary |
| GOLD-DRAFT-07 — Valuation, Net Worth & FX | Candidate Gold-specific ADR | Currency cardinality and ExchangeRateSnapshot; add/define return metric semantics in Section 4.3 |
| GOLD-DRAFT-08 — Historical Valuation & Local-First | Candidate Gold-specific ADR or merge with Draft-06 after scope comparison | Evidence retention, As-Known-Then reproducibility, correction/revaluation versioning |
| GOLD-DRAFT-09 — Custody & Reconciliation | Split/merge: custody policy with Draft-01; each accounting invariant stays with its owning draft | Avoid a catch-all ADR duplicating the same invariants across multiple decisions |
| GOLD-DRAFT-10 — Correction Compatibility | Remains Deferred; no mechanism ADR now | Shared Correction Architecture and WAC historical cascade policy |

Do not make a new universal Investment Engine ADR from Gold-only evidence. The approved Investment Domain remains the umbrella scope; the Gold drafts are specialized decisions.

## 7. Numbering and installation controls

- Do not assign official ADR numbers from this snapshot.
- Do not update `docs/02-ADR/ADR-INDEX.md` yet; it is labelled Audit Draft and based on an older source snapshot.
- The archive contains duplicate/conflicting ADR artifacts and title/number discrepancies. The live repository's exact Git HEAD and reference graph must be checked before any renumbering or file movement.
- Keep the original Crosswalk and Decision Register unchanged. Use the `REVIEW-02` documents as the working review copies only.
- Do not move the ten draft files into `docs/02-ADR/` until each is either accepted as a new ADR, approved as an amendment, merged, or deferred through an explicit owner decision.

## 8. Required next review sequence

1. Reconcile the account identity chain: Gold Investment User Account → mapped Ledger Account → Position Register scope.
2. Resolve the three Genesis/onboarding cases in Section 4.2 without violating ADR-021.
3. Add Return Since Tracking and Estimated Lifetime Return semantics to the relevant Gold drafts, clearly separating invoice-based and estimated historical results; define formula rules before implementation.
4. Retrieve/approve the canonical Multi-Currency decision or explicitly restrict the first supported Gold account currency; do not infer this from the Project Rules Review Candidate.
5. Compare the shared Correction Architecture with GOLD-DRAFT-10; keep Gold corrections deferred until WAC cascade and prior-period policy are decided.
6. Verify actual repository Git HEAD, canonical ADR register, references, and any Gold ADRs added after this uploaded snapshot.
7. Only then propose final ADR numbering, index edits, and acceptance sequence.

---

**Review 02 conclusion:** the Gold draft set is still a valid design-authoring package, but GOLD-DRAFT-01, GOLD-DRAFT-04, and GOLD-DRAFT-07 require explicit compatibility resolution before canonical acceptance. ADR-015 is confirmed present/Accepted; ADR-010 and ADR-012 numbering references are unresolved; Foundation gates remain open/partial/blocked according to the 2026-11-27 evidence.
