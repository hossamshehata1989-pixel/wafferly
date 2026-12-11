# Wafferly — Hive-to-Drift Execution Progress Register

**Date opened:** 11 December 2026  
**Plan status:** OWNER-APPROVED — Version 2  
**Implementation status:** NOT STARTED  
**Owner:** Hossam Shehata  
**Repository:** hossamshehata1989-pixel/wafferly  
**Governance branch:** docs/hive-to-drift-execution-v2-20261211 (merged)  
**Current Phase 1 branch:** phase1/rev11-status-correction-20261211  
**Base branch:** feature/drift-cutover  
**Base commit:** 6c3971821b30bc0da04a876f351c072951a9f32d

## Operating rule

This is the single progress register for the approved Version 2 execution plan. Update it briefly after each meaningful milestone and at every phase exit. Do not create a long report for every phase.

Every progress update must record:
- Current phase and status.
- Exact branch and commit/PR reference.
- Changed paths (only the relevant scope).
- Commands/tests actually executed, with exit codes.
- Result: PASS / FAIL / NOT RUN, and concise evidence.
- Remaining blocker or next executable step.
- Owner acceptance where the plan requires an explicit decision.

A Git commit is a traceability checkpoint, not proof that a phase passed. A phase closes only when its behavioral acceptance conditions pass and the evidence is recorded here. Do not mark a test PASS from source inspection or from an isolated probe that did not run on the target graph.

## Current baseline (11 December 2026)

| Item | Recorded status |
|---|---|
| Active app persistence | Hive remains the current application store |
| Drift in root application | Not yet integrated |
| Schema V1 | No candidate selected |
| Gate A — Atomicity | OPEN |
| Gate B — Durable Idempotency | OPEN |
| Gate C — Target compatibility | PARTIALLY VALIDATED / EVIDENCE INCOMPLETE |
| Pre-Launch Reset | OWNER-APPROVED; no import of experimental Hive data required |
| Drift target lane | Drift 2.31.0 / drift_dev 2.31.0 / sqlite3 2.9.4; do not mix with Prime 86's Drift 2.35.3 / sqlite3 3.8.0 evidence |

These are the recorded baseline statuses from the owner-approved Version 2 plan and existing migration governance. This register does not claim a fresh app build or test run.

## Phase status

| Phase | Name | Status | Exit evidence required | Commit / PR |
|---|---|---|---|---|
| 0 | Repository protection | NOT STARTED — NON-BLOCKING | Dedicated clean work branch; Windows clone check; verify the ten problematic filenames and references/hashes before any removal; preserve all protected worktrees and unrelated changes. | Pending |
| 1 | Schema V1 decision | IN PROGRESS — READ-ONLY REVIEW | Within a maximum one-week timebox: complete first-slice contract mapping and V1 scope disposition; classify every successor trigger within one day after source identity is fixed; produce one reconciled .drift source; run codegen and fresh-create/FK/seed checks on the pinned 2.31.0 target graph; obtain explicit Owner candidate acceptance. | PR #5 OPEN |
| 2 | Drift app integration alongside Hive | BLOCKED BY PHASE 1 | Freeze Hive storage contract; verify no build/generation dependency before removing hive_generator; integrate pinned Drift stack; Android open/close/reopen; regression suite without new failures. | Pending |
| 3 | Drift UnitOfWork and idempotency | BLOCKED BY PHASE 2 | Gate A Atomicity and Gate B Durable Idempotency have separate acceptance results on the same real Drift UnitOfWork; failure injection; deferred-FK commit failure; Created/Replay/Conflict; D-13 result-link completeness; restart; same-key concurrency; money precision and journal-shape tests. | Pending |
| 4 | Manual Expense walking skeleton | BLOCKED BY PHASE 3 | Real mobile flow: screen → FinancialOperationEngine → Drift repositories → Transaction + Journal + Ledger Entries + Receipt + Result in one SQLite transaction; process restart; correct balance; no duplicate on repeated save. Opening Balance remains a separate operation. | Pending |
| 5 | Domain migration | BLOCKED BY PHASE 4 | Inventory all actual Hive reads/writes; Voice in the Expense path first; then Income/Transfer; SMS after A/B; Commitments/Scheduling before Debt; Investment Core V4; Planning and remaining in-scope domains; zero Hive access for each completed domain; contracts and lifecycle tests green. | Pending |
| 6 | Pre-launch acceptance and Hive removal | BLOCKED BY PHASE 5 | Migration path from V1 through every intermediate version to the final release schema; fresh-vs-upgraded equivalence; injected migration failure/recovery; complete Android Backup/Restore over entities, IDs and relationships; all V1 engine financial tests; no active Hive path; clean Android install. | Pending |

## Current active work

**Phase:** 1 — Schema V1 decision  
**Status:** IN PROGRESS — source/authority and candidate review only. PR #3 merged as ab3b0e76859884132d3424d0f3c83b035b721b4e; PR #4 merged as 6c3971821b30bc0da04a876f351c072951a9f32d; PR #5 is open for the Rev 11 status correction. No schema candidate has been selected or promoted; no SQL, Drift source, app code, dependencies or generated files have been changed.  
**Phase 0 remains non-blocking** and must not delay Phase 1.


## Phase 1 — Preliminary read-only source review (11 December 2026)

**Review branch:** phase1/rev11-status-correction-20261211  
**Base:** feature/drift-cutover at 6c3971821b30bc0da04a876f351c072951a9f32d  
**Review mode:** GitHub source inspection + Library artifact inspection. No local working tree, SQL execution, code generation, dependency resolution, or runtime test was run in this milestone.

### Source identities and candidate status

| Source / artifact | Recorded identity / evidence | Phase 1 disposition |
|---|---|---|
| D1 SQL baseline — docs/implementation/schema_v4_core.sql | Present on feature/drift-cutover; Git blob a24714dd2c1cd763abff99acde7de5336747455530. Historical 6-Dec snapshot SHA-256 00758aa9360e3a64d1af3f88897afc0e8b0b955a285667be65b9549c1cade2d8; 77 objects (18 tables, 12 indexes, 46 triggers, 1 view). | Preserve as historical D1 baseline; not selected as Schema V1. Snapshot hash must not be presented as a fresh hash of the current branch file. |
| Current D2 candidate path — docs/implementation/schema_v4_core_d2_candidate.sql | Present on feature/drift-cutover; Git blob 6bdd752a0c2684963c87c52415e8f31596193311. The 6-Dec Matrix identifies this path as an 80-object Restored-content revision, not the older 71-object D2 candidate. | Keep artifact identity separate from filename/history; not selected. |
| D2 Restored SQL | Newer 6-Dec Library copy SHA-256 B7CB177769512C920476E690BF3F87BC03162BE311CA2BF69F48534232EEF55F; 19 tables, 14 indexes, 46 triggers, 1 view. Not present as a standalone path on the current GitHub branch. An older copy has a different SHA-256 (B5BEEA...); do not conflate them. | Safeguard reference only; not promoted. |
| D2-B′ Prime 86 | Review archive SHA-256 7556239e061a242b40b71426b4ed654e9985bad5990d33730968ce4d8ad2544d. Drift SHA-256 5dfd7d5a10995e809229adca48e3117f495c4d964a17192b530fd84f6dd31237; SQL SHA-256 fc93de69436bebb5219aa05ce463bd32ad0615fde5c59f14c272c214d5319b0b. Inventory: 19 tables, 16 indexes, 50 triggers, 1 view. | Preferred review/design base for D-13 operation identity/results and category persistence, but not canonical, not on the active branch as an app schema, and not selected. |
| Historical Prime 71 | Separate older revision: 19 tables, 14 indexes, 38 triggers, no view = 71 objects. | Historical artifact only. Never substitute for Prime 86. |
| Target Drift 2.31.0 isolated lane | Existing project records report drift 2.31.0 / drift_dev 2.31.0 / sqlite3 2.9.4; schema inventory 19 tables, 14 indexes, 46 triggers, 1 view. | Keep as the target compatibility lane. Prime 86's 2.35.3 / sqlite3 3.8.0 evidence cannot close target Gate C. |

### Confirmed findings affecting the successor schema

1. **Shared financial core:** Book, Principal, Member Actor, Account, Currency, Transaction, Journal, Ledger, Receipt, D-13 Result Links, Idempotency and Source Attribution must be mapped as separate concepts with their approved ownership boundaries. Posted Ledger Entries remain the post-cutover balance authority.
2. **D-13 and Traceability:** Prime's one-to-many created-Transaction result relation is directionally aligned with D-13 First Slice. Broader Traceability and its mutation references are separate from Source Attribution and D-13 Result Links; Prime 86 has no complete Traceability persistence model.
3. **Receipt constraints:** the exact 6-Dec D2 Restored source (B7CB…EEF55F) does not enforce Receipt-before-Transaction or Receipt/Transaction Principal matching; its `receipt_requires_posted_transaction_insert` only guards the later result link to a Posted Transaction. Prime 86 adds operation-specific Receipt/Transaction/Result guards. Revalidate those guards on the exact Prime bytes and prove complete result persistence inside one real SQLite UnitOfWork.
4. **Scheduling:** schedule_occurrence_keys is only a canonical occurrence-slot/idempotency key registry. It does not replace domain-owned Commitments, Schedule Rules, Occurrences or ADR-076 execution-recovery state. Source domains own schedules and lifecycle; Scheduled Money remains a derived view. Debt's Scheduling dependency must be preserved.
5. **Debt:** neither D2 Restored nor Prime 86 provides the complete Generic Debt Core and specialist persistence contracts for Credit Cards, Loans, BNPL, Temporary Debt, Borrowed Money and ROSCA. No parallel balance or Ledger is permitted.
6. **Investment and asset domains:** neither D2 Restored nor Prime 86 includes typed persistence for Investment Core V4 (Gold/Silver, Stocks, Funds/REITs, Bonds/T-bills, Certificates/Deposits and Other Investments). The approved V1 product scope also includes direct real estate, basic rental/lease lifecycle and off-plan paid advances. These cannot be silently deferred or replaced by a generic catch-all table.
7. **FX and valuation:** the Matrix identifies historical FX rate/provenance and manual valuation history as V1 persistence requirements where the Product Baseline requires them. A Currency master alone does not supply FX history. Valuation changes are non-posting; cash trades/settlements use FinancialOperationEngine.
8. **Planning and categories:** Goals, Budgets, Allocations and activities exist in the Hive inventory but are not represented in the candidate shared core. Prime's Categories/Subcategories are useful for the Expense slice, but its review package does not prove a per-Book Uncategorized bootstrap.
9. **Identity compatibility:** Prime/D2 remove legacy Account owner/member fields relative to older shapes. The meaning and migration of those fields must be checked against current readers/writers and the approved Principal / Book Owner / Member / Actor model. D-8's ME-per-Expense-session behavior is a UI session rule; it must not become a Principal fallback or overwrite historical NULL actor values.


### Target-lane and replay-contract review

- The repository's `tools/drift_231_probe/` is the actual pinned compatibility package: Drift 2.31.0, drift_dev 2.31.0, sqlite3 2.9.4, build_runner 2.15.1. Its `schema_v4_core.drift` and generated database represent the D2 Restored 80-object lane (19 tables, 14 indexes, 46 triggers, 1 view), not Prime 86.
- The 2.31 restored probe already has targeted codegen/fresh-create checks, six Currency seeds, seven Chart Account seeds, FK enforcement and FK integrity checks, plus restoration negative/positive constraint scenarios and SQL↔Drift parity runners. Existing passing results should be reused; do not repeat them without a new evidence gap.
- That isolated package does not prove the root app's combined dependency compatibility with `hive_generator`; the package README explicitly leaves that combined dependency check for Phase 2. Root `pubspec.yaml` still declares Hive/Hive Generator and no Drift package. Drift 2.35.3 exists in a separate `drift_probe/` package and must not be used as target-lane evidence.
- The current 2.31 D2 Restored `onCreate` seeds only currencies and Chart Accounts. It has no Categories/Subcategories or per-Book Uncategorized bootstrap. Prime adds typed Categories/Subcategories and requires a tested Book bootstrap; this must be included in the successor's first-slice creation/failure criteria if Prime's category model is retained.
- D-13 is limited to `expense` and `opening_balance` First Slice results. It does not define replay DTOs for Scheduled, Credit Card, Correction/Invalidation or autonomous operations. Prime's removal of `idempotency_balance_changes` and `idempotency_mutations` is conditional on the coordinated Engine/API/consumer transition. Keep legacy Hive compatibility fields until that transition is complete; keep Traceability mutation IDs in a distinct Traceability persistence contract.
- ADR-076 scheduler recovery is separate from the financial Receipt. A committed financial effect followed by failed occurrence/rule advancement must resume scheduling without creating a second effect; the occurrence journal needs an independent durable recovery contract.

**Effect on Phase 1 disposition:** the existing Drift 2.31.0 evidence proves only the isolated D2 Restored lane and its tested surfaces. No target-version Prime 86 codegen/runtime acceptance is presently evidenced by the inspected branch artifacts.

### Preliminary recommendation — not a selection

Prime 86 is the strongest design reference among the inspected candidates for First Slice operation identity, ordered one-to-many result links, and persisted Book-scoped Categories. D2 Restored is the 46-trigger 6-Dec source; its result-link guard does not enforce Receipt-before-Transaction. Prime 86 has stronger operation-specific Receipt/Transaction/Result guards, subject to exact-source and target-2.31 validation. D1 remains the historical baseline. **No candidate is accepted yet.** The successor must combine the accepted core contracts with explicit dispositions for all approved V1 source domains, retain source-domain ownership and required financial safeguards, and run against Drift 2.31.0 / sqlite3 2.9.4 before an owner selection.

## Phase 1 — Rev 11 decision-status correction and crosswalk follow-through (11 December 2026)

**Controlling source:** `WAFFERLY_SCHEMA_V3_TO_PRIME86_DECISION_STATUS_AND_BLOCKER_CLASSIFICATION_REV11_2026-12-09.md`. Rev 11 explicitly supersedes Rev 10 §4.3 **only for classification**. The technical findings in Rev 10 remain; its old OD-01…OD-10 labels must not be repeated as ten outstanding Owner Decisions.

### 1. Correct status classification

**OWNER-APPROVED — DO NOT REOPEN**

- Principal is the stable local application identity; Book ownership is explicit; First Slice Book resolution and access are owner-only and fail closed.
- Principal, Book Owner, Financial Member, Selected Member Actor and Financial Attribution are separate. No inferred Actor fallback. The Expense-page `ME` selection is UI/session-local only.
- Legacy `Account.memberId` is not reinterpreted as Principal, Book Owner, Actor or Financial Attribution under the clean-start First Slice disposition.
- One operation identity is `(book_id, operation_namespace, operation_id)`. One operation may produce multiple Transactions with ordered result links.
- D-13 First Slice covers only `expense` and `opening_balance`; Replay Result and broader Traceability are separate. Excluding the two legacy idempotency result tables is conditional on the Engine/API/consumer transition; legacy Hive compatibility stays until coordinated cutover.
- Generic Debt Core is one mandatory ingress with six specialist products; Credit Card is included. FinancialOperationEngine and the shared Account/Transaction/Journal/Ledger remain the only financial-effect authority.
- Investment Domain V4, ADR-081 exact-money rules, ADR-082 Book-scoped Ledger authority, ADR-087 versioned schema evolution, ADR-088 product-scope baseline, and the Scheduled Money/source-domain ownership boundary remain binding.

**OWNER DECISION REQUIRED**

| ID | Actual decision | Timing / effect |
|---|---|---|
| OD-01 | Resolve the zero-value Opening Balance Genesis conflict: ADR-021 requires one Genesis operation even at zero; ADR-082 describes positive Opening Balance detail; Prime 86 rejects zero Transaction/detail/Entry values. | Direct design blocker for complete Opening Balance acceptance. Do not invent a positive amount or weaken constraints without resolution. |
| OD-02 | Accept the exact successor Schema candidate, path and SHA-256. | Only after the reconciled successor and target-toolchain evidence package exist. No candidate is currently selected. |
| OD-03 | Approve any material reduction/deferral of a capability already inside explicitly approved cutover scope. | Conditional: required only if a concrete scope-reduction proposal is made. Product Release Scope and Initial Drift Cutover Scope must be separate columns. |
| OD-04 | Financial Attribution / joint-Account ownership semantics, only if a concrete V1 use case requires them. | Not a First Slice blocker. Keep distinct from Actor and do not invent a mapping. |

**TECHNICAL / DOMAIN CONTRACT OPEN — approved direction exists**

| ID | Contract | Required closeout |
|---|---|---|
| TC-01 | Reconciliation amount/detail consistency | Enforce or prove `transactions.amount_minor = abs(reconciliation_details.difference_minor)` in the same operation, with negative tests. |
| TC-02 | Correction/Invalidation dates and effect references | Separate typed contract; do not inherit candidate date assumptions before the later slice is defined. |
| TC-03 | Legacy LedgerPurpose mapping | Map all six values and every producer/consumer; neither copy the field blindly nor remove its semantics. |
| TC-04 | Traceability persistence | Typed target persistence for transaction/mutation audit IDs, lifecycle and queries, independent of D-13 Replay. |
| TC-05 | Scheduling persistence | Domain-owned Commitment/Rule/Occurrence/execution lifecycle, ADR-076 recoverability and ADR-082 occurrence identity; Scheduled Money remains derived. |
| TC-06 | Credit Card + Financing | Specialist card lifecycle and Financing V1.4 contracts, including allocation and historical settlement, without duplicate liability/balance. |
| TC-07 | Other Debt products | Separate specialist contracts for Loans, BNPL, Temporary Debt, Borrowed Money and ROSCA behind the shared Core ingress. |
| TC-08 | Investment V4 | Typed asset-class records, operations, Position Register, Book Basis and non-posting valuation/market observations. |
| TC-09 | FX | Typed FX operation and historical rate/provenance; preserve same-currency guards until that contract is implemented. |
| TC-10 | Planning | Goals, Goal Activities, Allocations and Budgets with derived progress; no shadow balance. |
| TC-11 | Transaction-type / executable-operation matrix | A declared SQL type does not enable a command. Map operation, authorization, Journal shape, ledger lines, idempotency and tests for each type. |
| TC-12 | Financing allocations / historical settlement | Allocation, provenance, reversal and outstanding calculations without duplicate principal. |
| TC-13 | Category / Budget relationship | Same-Book composite relationship and category granularity; include protected per-Book Uncategorized bootstrap. |

**IMPLEMENTATION / EVIDENCE PENDING**

EV-01 to EV-08 remain open: atomic Principal+Book+initial Member bootstrap and fail-closed resolver; complete Principal/Book/operation provenance; D-13 Replay DTO/API and consumer transition; one real Drift FinancialUnitOfWork with failure injection; target dependency-graph codegen/parity/runtime; current-source reader/writer and migration mapping; Traceability/replay/ledger consistency tests; and separate Gate A/B/C plus migration/cutover evidence. None is marked PASS by this source review.

### 2. First Slice implications confirmed by the crosswalk

- Keep shared `chart_accounts` separate from Book-scoped `ledger_accounts`; Account ID, Ledger Account ID and Chart Account ID are distinct. Account-to-Ledger mapping must match Book, currency and nature and become immutable after posted history.
- Categories are Book-scoped metadata. Every Expense Transaction has exactly one Category; missing selection resolves to that Book's protected `Uncategorized`. Subcategory is optional but must share Book and parent Category.
- The partial unique index for an Expense Ledger Account permits **at most one** per `(book_id, currency_code)`; it does not create one. Bootstrap/provisioning must prove existence before Expense is enabled.
- **Receipt-first evidence must not be conflated:** the exact 6-Dec D2 Restored SQL SHA-256 `B7CB1777…EEF55F` has no Transaction→Receipt FK or insert guard enforcing that a matching Receipt exists before Transaction creation. Its `receipt_requires_posted_transaction_insert` only blocks adding a result link unless the referenced Transaction is already Posted; in that exact file it does not compare Receipt and Transaction Principal. The 27-Nov amended matrix describes a different Restored SHA-256 `B5BEEA…EED5B` and must not be used as proof for the 6-Dec `B7CB…` file. Prime 86 adds `transaction_receipt_initiator_guard` and `idempotency_transaction_result_guard`, which are stronger design references for matching Receipt/Operation/Principal/result links, but remain unproven on the target 2.31 graph and production UoW.
- The legacy `LedgerPurpose` values (`expense`, `income`, `transfer`, `debt`, `adjustment`, `investment`) are persisted in the inspected Hive snapshot. In that builder, `debt` denotes the Credit Card liability line, not all Debt products. Preserve Hive compatibility until every semantic consumer is migrated and tested.
- The 2.31.0 isolated package evidence belongs to D2 Restored (19 tables, 14 indexes, 46 triggers, 1 view), not Prime 86. Prime 86's recorded probe uses Drift 2.35.3 / drift_dev 2.35.2 / sqlite3 3.8.0. Prime has no demonstrated target-2.31 codegen/runtime acceptance. Do not substitute either lane for the root app combined-dependency test.

### 2A. Operation → Journal/Ledger readiness crosswalk (Prime 86 static review)

This matrix records candidate DDL behavior from Rev 4, not runtime acceptance or permission to enable commands.

| Operation / event | D-13 First Slice | Prime 86 static posting evidence | Required boundary before enablement |
|---|---|---|---|
| Expense | IN | Explicit Expense Journal validation; Expense requires one Category; source Account and Expense Ledger directions are checked. | Enforce First Slice namespace; atomic Receipt + one/many Transactions + Journal + Ledger Entries + ordered result links; one Category per Transaction; Book-scoped Uncategorized and Expense Ledger Account must exist. |
| Opening Balance / Genesis | IN | Typed Opening Balance detail and Asset/Liability posting directions are checked; detail/Transaction/Entries must be positive. | Resolve OD-01: ADR-021 requires one Genesis even at zero, while ADR-082/Prime require positive amounts. Then prove the typed detail, Journal and D-13 replay are atomic. |
| Balance Reconciliation | OUT | Typed detail stores observed/reference/signed difference; Journal validation uses the absolute difference for lines. | Fix TC-01: candidate SQL does not prove Transaction amount equals absolute detail difference. Add a DB invariant or tested same-UoW invariant; include positive/negative sign cases. |
| Income | OUT | Transaction name and basic destination checks exist; no equivalent Income Journal posting-shape validation is present. | Define its operation/Journal/Income Ledger Account rules and tests before exposing the command. |
| Transfer | OUT | Transaction type is allowed, but no equivalent Transfer Journal posting-shape validation is present. | Prove source/destination posting, same-currency checks, all command guards and atomicity. Different-currency transfer stays rejected until a separate FX operation exists. |
| Credit Card Charge | OUT | Basic liability Account type/currency checks exist; no complete Credit Card Charge Journal-shape validation. | Keep Card as a specialist Generic Debt Core adapter. Do not treat legacy LedgerPurpose `debt` on a Card liability line as all Debt products; no second balance/ledger. |
| Debt / Balance Adjustment | OUT | SQL type labels alone; no complete product-specific posting/Journal contracts. | Define six Debt specialist contracts and operation-to-ledger mapping; enable only after Generic Debt Core routing and Engine/UoW tests. |
| Correction / Invalidation | OUT | Append-only source records and reversal/replacement Journal roles are represented; candidate date equality currently implies a source policy that the later contract leaves open. | Complete TC-02 before freezing date triggers. Map `adjustment` legacy purpose and prove reversal, replacement and invalidation semantics. |
| Investment operations / valuation | OUT of D-13 and not represented as typed Investment V4 persistence in Prime 86. | Prime shared core does not prove asset-class operation or Position Register persistence. | Define asset-class-specific operations, Position Register and valuation history. FinancialOperationEngine/shared Ledger records cash effects; price/NAV/valuation observations do not post to Ledger. |

**Enablement rule:** D-13 remains limited to `expense` and `opening_balance`. Do not infer executable readiness from the SQL Transaction type CHECK, a row shape, or a successful isolated DDL probe. Each later operation needs its own accepted contract and test gate.

### 2B. Product Release Scope vs Initial Drift Cutover Scope — V1 domain coverage

**Controlling product source:** `Wafferly_Product_Scope_Baseline_V1_V2_AR_v1.0.docx` (4 December 2026; scope approved through Q190). Its approval is at product/user-behavior level only; it is not technical approval of tables, DDL, ADR implementation or tests. The two scope columns below must therefore remain separate.

| Product capability | Product Release Scope | Candidate persistence coverage (D2 Restored / Prime 86) | Initial Drift Cutover / phase disposition |
|---|---|---|---|
| Gold / Silver | V1. Manual entry and valuation fallback; automated price retrieval is conditional on source rights, quality and cost. | No typed lot/holding, metal purity/weight or valuation-history domain in either candidate. | Phase 5 V1 asset-domain migration before V1 release; not part of the Phase 4 Expense walking skeleton. |
| Listed Stocks | V1. EGX is primary automated market; Saudi is conditional; other markets manual. Executed trades only; ownership follows trade date, cash follows settlement date. | No typed instruments, brokerage holdings, executed trade/settlement, corporate-action or security-price history model. | Phase 5 V1 migration before release; preserve distinct trade and settlement effects. |
| Mutual Funds | V1. Units, NAV, subscriptions/redemptions, fees and request/execution/settlement dates; manual NAV alternative. Only received distributions are income. | No typed fund holding, NAV observation, subscription/redemption or distribution records. | Phase 5 V1 migration before release; fund and underlying holdings must not be double-counted. |
| REITs | V1 split by instrument: listed follows Stocks; unlisted follows Funds where terms are calculable. Advanced gates/windows are V2. | No typed REIT/asset-class persistence; general account labels do not represent subscription/redemption lifecycle. | Phase 5 V1 base-case migration; advanced V2 redemption complexity stays deferred. |
| Bonds / T-bills | V1. Face, purchase price, contractual value, coupons, sale and settlement are distinct; manual market value allowed. | No typed instrument/holding, coupon schedule/receipt, accrued-interest or contractual/market valuation records. | Phase 5 V1 migration before release; maturity is not settlement. |
| Certificates / Term Deposits | V1. Each certificate/deposit is an independent contract-backed asset; break/penalty and actual settlement are tracked. | No typed deposit contract, accrual, premature-break or maturity-settlement records. | Phase 5 V1 migration before release; reuse shared financial truth, no asset-class Ledger. |
| Other Investments | V1 manual record for permitted asset types, with minimum identity/cost-or-start-value/tracking-start fields; current value optional and typed. Crypto excluded. | No typed asset identity/position/valuation record beyond broad Account classification. | Phase 5 V1 manual persistence before release; no universal catch-all Engine and no Crypto. |
| Direct Real Estate | V1: ownership share, property/purpose, manual valuation history, inclusion choice, partial/full sale history. | No typed property, ownership-share, building/unit or valuation-history persistence in either candidate. | Phase 5 V1 property migration before release; prevent building + units double-counting. |
| Basic Rental / Lease | V1: per-unit lease, tenant/unit, term, rent/currency/frequency/due and occupancy, collected/receivable/arrears/partial collection, advance rent and deposit semantics. Complex revenue-linked/overlapping schedules are V2. | No typed property-unit lease/tenancy/collection lifecycle in either candidate. | Phase 5 V1 basic lease migration before release; complex V2 lease variants remain deferred. |
| Off-plan Property | V1: project/unit/contract/ownership and actual Developer Advances. Unpaid installments remain expected obligations, not posted liabilities/assets; complex cancellation/claim lifecycle is V2. | No typed project/unit/contract/advance record in either candidate. | Phase 5 V1 off-plan migration before release; only actual paid advances create financial effects. |
| FX / Valuation / Net Worth | V1: original/account/base currencies as applicable; preserve rate date/source/type; manual FX entry if source unavailable; separate market/contractual/reported/book values; Modified Dietz where data supports it. | Currency master exists, but neither candidate has FX history/provenance, cross-currency operation legs, investment valuation observations or typed Position Register. | Phase 5 cross-domain FX/valuation migration; Phase 4 keeps same-currency guards. Valuation updates never post to Ledger. |
| Planning (Goals, Activities, Allocations, Budgets) | Approved Planning domain direction; exact Product Release placement must follow the controlling Planning decisions, not infer a new V1 promise from v3. | v3 has proposed Goal/Activity/Allocation/Budget tables; Prime 86 has none. Neither proves current domain consumer contract or derived projections. | Phase 5 Planning persistence mapping; derive progress/reserved/available/budget remaining. Release placement follows controlling Planning decisions, not v3 inference. |
| Debt / Credit Card / Financing | Six specialist Debt products and Generic Debt Core are owner-approved domain direction; Credit Card must use common ingress. Financing V1.4 is approved supporting scope, not a seventh Debt product. | Prime has Account type labels and generic transaction types only; v3 has card-linked financing persistence, but not six specialist Debt models or full Financing V1.4 allocation/history. | Phase 5 Debt migration after Scheduling; specialist contracts, no shadow balance/ledger. Financing V1.4 sequencing remains distinct from product approval. |
| Commitments / Scheduled Money | Scheduled Money is a derived V1 presentation; source domains own their schedules, rules, occurrences and execution lifecycle. | Prime has only `schedule_occurrence_keys` and nullable text references; v3 has generic schedule tables but predates current source-domain ownership and occurrence-identity constraints. | Phase 5 source-domain schedule migration before Debt; preserve ADR-076 recovery and ADR-082 identity. Scheduled Money stays derived; do not copy v3's generic scheduler wholesale. |
| Voice Input | V1; non-negotiable and highest priority. Recognition is on-device first; Cloud path is prepared but closed at launch pending its separate compliance/approval gate. | No new financial schema object is required merely for speech input; the confirmed command still resolves through the same Expense/Income operation and FinancialOperationEngine. | Phase 5 input-channel integration, beginning with Expense after the Manual Expense walking skeleton; no alternate writer or separate Ledger. |
| SMS / bank-message intake | Owner-directed local-first, Regex-first, Suggest → Confirm → Save path; final ADR-074 acceptance remains separate from these persistence findings. | No new financial Transaction/ledger type merely for the message source; sender/instrument/account resolution and review provenance still need mapping. | Phase 5 only after Gate A/B; live SMS and optional independently consented backfill; ambiguous/cross-currency messages remain Review, not auto-post. |
| Traceability | Required separate audit/diagnostic contract; distinct from D-13 Replay and Source Attribution. | Prime 86 has no typed Traceability persistence. | Phase 3–5: typed Traceability contract and consumers must be mapped before Hive compatibility is retired; keep it separate from D-13. |

**V2 / excluded boundaries from the Product Scope Baseline:** advanced performance analytics (TWR/XIRR, benchmark comparisons, advanced look-through), PDF/Excel/CSV import and bank/broker integrations, incomplete broker transfers, real-time pricing and automated non-primary markets, advanced corporate actions, complex rentals/partner workflows, advanced property management/ERP, complex off-plan cancellation/claims, and advanced unlisted-REIT redemption are V2. Crypto, personal-use assets inside Investment Domain, generic per-investment attachments, brokerage/property-management ERP, a new universal Investment Engine, per-asset-class Ledgers and Ledger postings from price/NAV changes are excluded.

**Cutover rule:** this matrix does not yet mark any omitted V1 capability as deferred. The final successor package must identify which required V1 persistence is present in the initial cutover and which, if any, needs an explicit owner-approved sequencing decision with a concrete pre-release migration path. V2 work should not be pulled forward merely because an old v3 proposal contains tables.

### 2C. Trigger inventory — preliminary classification on frozen source identities

**Review rule:** no trigger is removed, weakened or moved solely because a reviewer prefers application logic. The classification below is a source-level proposal. The final successor trigger pass must be revalidated against its exact SQL + `.drift` hashes and completed within the owner-approved one-day window after that source is fixed.

#### Exact 6-Dec D2 Restored source — SHA-256 `B7CB177769512C920476E690BF3F87BC03162BE311CA2BF69F48534232EEF55F`

The SQL source was read directly from the 6-Dec snapshot. It declares 46 triggers. Proposed disposition:

| Classification | Trigger names | Count |
|---|---|---:|
| KEEP IN DATABASE | `currencies_identity_scale_immutable`, `chart_account_no_update`, `chart_account_no_delete`, `ledger_account_mapping_nature_insert`, `account_ledger_currency_insert`, `account_ledger_currency_update`, `account_classification_immutable_after_post`, `account_system_identity_immutable`, `system_account_classification_immutable`, `ledger_account_mapping_update_guard`, `transaction_account_currency_insert`, `transaction_insert_must_be_draft`, `transaction_frozen_after_journal_post`, `transaction_immutable_when_posted`, `transaction_no_delete_when_posted`, `opening_balance_currency_guard`, `opening_details_immutable_after_post`, `opening_details_no_delete_after_post`, `reconciliation_details_immutable_after_post`, `reconciliation_details_no_delete_after_post`, `correction_terminal_source_guard`, `invalidation_terminal_source_guard`, `financial_corrections_no_update`, `financial_corrections_no_delete`, `financial_invalidations_no_update`, `financial_invalidations_no_delete`, `journal_insert_must_be_draft`, `ledger_entry_draft_only_insert`, `ledger_entry_immutable_after_post_delete`, `ledger_entry_draft_only_update_validation`, `transaction_post_requires_journal`, `posted_journal_immutable`, `posted_journal_no_delete`, `idempotency_receipt_no_update`, `idempotency_receipt_no_delete`, `idempotency_transaction_no_update`, `idempotency_transaction_no_delete` | 37 |
| NEEDS TEST | `transaction_account_currency_and_semantics_update`, `reconciliation_currency_guard`, `ledger_entry_immutable_after_post_insert`, `journal_posting_validation` | 4 |
| NEEDS TEST — conditional legacy-result retirement / replacement proof | `idempotency_balance_change_no_delete`, `idempotency_balance_change_no_update`, `idempotency_mutation_no_delete`, `idempotency_mutation_no_update`, `receipt_requires_posted_transaction_insert` | 5 |
| MOVE TO ENGINE | None identified from these 46 definitions. Engine/UI orchestration rules are not a reason to remove database integrity guards. | 0 |
| SIMPLIFY | None approved. No simplification is justified before the replacement is proven. | 0 |

The four NEEDS TEST entries require: draft update positive/negative cases; reconciliation Transaction amount = absolute signed detail difference; verification of `ledger_entry_immutable_after_post_insert` actual `BEFORE UPDATE` behavior despite its name; and operation-specific Journal posting tests, including the zero-Genesis authority conflict and types outside D-13. The five legacy-result triggers remain until D-13 DTO/API/consumer transition and the replacement result model are tested; their retirement is not currently authorized.

#### Prime 86 exact candidate identity — SQL SHA-256 `FC93DE69436BEBB5219AA05CE463BD32AD0615FDE5C59F14C272C214D5319B0B`

The 27-Nov amended source matrix records 9 Prime-only triggers and 5 Restored-only triggers for the **older Restored source hash B5BEEA…**, not the 6-Dec B7CB… artifact. Treat this as a bounded design reference, not proof of direct parity against B7CB.

| Classification | Prime-only trigger names | Count |
|---|---|---:|
| KEEP IN DATABASE | `book_id_immutable`, `principal_id_immutable`, `transaction_operation_identity_immutable`, `category_system_identity_protection`, `category_system_no_delete` | 5 |
| NEEDS TEST | `transaction_receipt_initiator_guard`, `idempotency_transaction_result_guard`, `financial_correction_receipt_initiator_guard`, `financial_invalidation_receipt_initiator_guard` | 4 |

For the final comparison, first obtain/reconfirm the exact Prime SQL and `.drift` bytes by their hashes, then compare all 50 definitions against the selected successor. In particular, verify Receipt-before-Transaction, same Operation + initiating Principal, contiguous 1-based result ordinals, Correction/Invalidation Receipt links, and that each immutable guard protects the intended rows/fields. No missing proof is marked PASS.

### 2D. First Slice contract-to-schema acceptance matrix

This is a candidate-level static crosswalk, not an implementation pass. “Present in Prime” means the relevant structure/constraint exists in the reviewed Prime 86 artifact; it does not prove application bootstrap, 2.31 compatibility, production UnitOfWork or Gate A/B.

| Contract | Prime 86 static position | Required acceptance / unresolved evidence |
|---|---|---|
| Local Principal + Book ownership | `principals`, `books.owner_principal_id`, owner index and required `transactions.initiated_by_principal_id` exist. | Composition Root must resolve exactly one local Principal and exactly one owned Book; zero/multiple fail closed. First Slice BookAccess is owner-only. Prove no Member/Actor fallback. |
| Initial Member / ME | Book-scoped `members` and nullable composite `transactions.actor_member_id` exist; schema alone does not prove initial ME row. | Atomic bootstrap of Principal + owned Book + initial ME Member; Expense page supplies ME as a page-session UI default only. Never synthesize an Engine Actor or backfill NULL history. |
| Account / Chart / Ledger separation | Global `chart_accounts`; Book-scoped `ledger_accounts`; Book-composite Account→Ledger mapping; nature/currency/mapping triggers. | Preserve distinct Account ID, Ledger Account ID and Chart Account ID. Prove same Book/currency/nature, unique counterpart mapping and immutability after posting. Posted Ledger Entries alone become balance authority after cutover. |
| System account provisioning | Unique/partial indexes and system Account identity guards exist. Expense Ledger Account partial unique index limits to at most one per Book/currency. | Provisioning must create/resolve exactly one system Expense Ledger Account for each required Book/currency. A partial unique index prevents duplicates; it does not ensure existence. Test first use, retry and rollback. |
| Category / Subcategory / Uncategorized | Book-scoped `categories` and `subcategories`; Expense Category FK/required check; same-Book/parent composite relationship; system-category identity/no-delete guards. | Bootstrap one protected `Uncategorized` per Book, verify active state and no-delete semantics. Subcategory remains optional. Test cross-Book, wrong-parent and inactive/system-row mutations. |
| Expense transaction and category | Expense type shape and Category requirement are checked; category is metadata, not Ledger Account selection. | Every Expense Transaction has exactly one Category; one operation may create multiple Transactions under the approved bundle, but each row still has one Category. No Category-specific Ledger Account. |
| Receipt-first operation identity | Prime adds `transaction_receipt_initiator_guard`; Receipt and Transaction carry matching operation identity/Principal. | Test that Receipt is inserted before any Transaction; wrong Book/namespace/operation/Principal fails; no Transaction can commit without matching Receipt. A single SQLite UnitOfWork must prevent Receipt-only or partial effects from committing. |
| Journal / Ledger posting sequence | Draft-only Transaction/Journal/Entries, posting validation, immutable posted records and Transaction-requires-posted-Journal guards exist. Expense/Opening Balance/Reconciliation have explicit posting validation. | Prove actual sequence: Receipt → draft Transaction(s) → draft Journal(s) → Ledger Entries → post Journal(s) → post Transaction(s) → complete ordered D-13 results → commit. Verify per-currency balance and failure injection at each boundary. No separate connection/transaction per repository. |
| D-13 Replay Result | Prime has operation Receipt with versioned fingerprint/result fields and ordered one-to-many Transaction result rows; result guard checks matching operation, Posted Transaction, Principal and contiguous 1-based ordinal. | DTO/API/consumer transition is still absent. Before commit, result list must be complete, ordered 1-based and contiguous; exact balanceDeltas must be derived from posted Ledger/primary Journal. Verify replay returns same result, changed fingerprint conflicts, and no duplicate effects after restart/reopen. |
| Operation namespace | Prime type/identity columns accept non-empty text; D-13 First Slice only approves `expense` and `opening_balance`. | Enforce the closed First Slice namespace set at Engine/UoW boundary (and decide whether SQL also constrains it). A SQL Transaction type CHECK does not enable an operation. |
| Opening Balance / Genesis | Prime requires positive Transaction/detail/Entry amounts and Journal posting requires at least two Entries. | OD-01 blocks complete acceptance: ADR-021 explicitly requires Genesis Operation + Journal + Transaction at zero; ADR-082 detail contract is positive-only. Resolve without fabricating positive value or silent ADR rewrite. |
| Reconciliation | Typed observed/reference/signed difference and currency guard exist; trigger does not enforce `Transaction.amount_minor = abs(difference_minor)`. | Close TC-01 using a DB invariant or tested same-UoW equivalent with positive/negative difference cases. Reconciliation is outside D-13 First Slice. |
| Exact money / currency | Integer minor-unit columns and bounded amounts; currency master has scale. Account/Transaction currency guards preserve same-currency operations. | Apply ADR-081 end-to-end: Decimal domain, exact scale conversion, no REAL/double, no silent rounding, checked int64/BigInt aggregate bounds. Keep cross-currency transfers blocked until a separate FX operation/rate contract is approved. |
| Later operation types | SQL names Income, Transfer, Credit Card Charge, Debt and Balance Adjustment, but reviewed posting validator does not fully define all their Journal shapes. | Keep these paths disabled until each has an accepted operation/authorization/Journal/Ledger/Idempotency contract and tests. Do not infer readiness from a Transaction type CHECK. |

**First Slice closeout result:** Prime 86 is structurally closer to the approved First Slice contract than 6-Dec D2 Restored, especially for enforced Receipt-before-Transaction identity, Categories and D-13 one-to-many results. It still has OD-01 and TC-01 blockers, bootstrap and production-UoW evidence gaps, and no verified target-2.31.0 Prime codegen/runtime. No Schema V1 recommendation is final until those are resolved.

### 2E. Preliminary successor direction — NOT a Schema V1 selection

**Technical recommendation for the next design pass:** prepare one reconciled **Prime-derived successor** as the leading candidate, rather than promoting Prime 86 unchanged or copying Schema v3 wholesale.

Why this is the current leading direction:
- Prime 86 is closer to the approved shared core for explicit Principal/Book identity, Chart-vs-Book Ledger separation, Book-scoped Categories/Subcategories, Receipt-before-Transaction guards, and D-13 ordered one-to-many Transaction results.
- D2 Restored remains useful for the earlier 2.31.0 isolated probe lane and its 6-Dec integrity/immutability baseline, but the exact B7CB artifact lacks the Prime-level Receipt-before-Transaction guard and typed Category/Subcategory model.
- Schema v3 contributes useful domain capability inventory, but its older identity/Account/Ledger/Scheduler/Idempotency shapes conflict with later approved boundaries and must not be copied as a complete table set.
- Neither candidate is a complete Wafferly V1 schema: typed Investment V4, FX history/operations, Planning, specialist Debt/Financing, source-owned Scheduling, Real Estate/Rental/Off-plan and Traceability need explicit successor contracts.
- Prime's package toolchain is 2.35.3/2.35.2/sqlite3 3.8.0, whereas target validation is pinned to Drift 2.31.0/sqlite3 2.9.4. The existing 2.31 isolated evidence is D2 Restored, not Prime.

**Proposed successor design principles:** keep the shared Transaction → Journal → Posted Ledger core and one FinancialOperationEngine; add only typed, domain-owned persistence needed by approved V1 capabilities; preserve Position Register as distinct from Ledger; keep market valuation non-posting; let each source domain own its schedule lifecycle; retain one shared Generic Debt ingress with specialist adapters; keep Planning progress/reserves/available money derived; and keep Traceability separate from D-13 Replay.

**Not authorized by this recommendation:** selecting Prime 86's current file/hash, adding v3 tables by default, changing SQL/Drift/Dart, changing dependencies, removing Hive protection, or closing any Gate. Exact successor path + fresh SQL/Drift hashes + target-2.31 evidence still go to the Owner for the separate OD-02 Schema Authority Decision.

### 3. Required scope control

The successor matrix must carry separate release and migration timing fields:

1. `Product Release Scope`: V1 / V1 conditional / V2 / Excluded / External validation, per the approved product baseline and ADR-088.
2. `Initial Drift Cutover / phase`: Phase 4 First Slice, a named Phase 5 pre-release domain migration, or an explicit Owner-approved defer.

The approved execution plan deliberately stages later V1 domains after the Manual Expense walking skeleton. Therefore “not in the Phase 4 First Slice” does **not** mean “deferred from V1”: each approved V1 capability must be delivered by the final pre-release gate through its planned Phase 5 migration unless the Owner explicitly approves a concrete change. Do not pre-build V2 features merely because they exist in v3.

### 4. Validation declaration

This milestone is document/source reconciliation only. No SQL, Drift codegen, Dart/Flutter tests, dependency resolution, Android runtime, or application source modification was run. No trigger was removed or weakened. Trigger classification for a successor remains pending until the exact source set is fixed; when started, complete it within the owner-approved one-day window and classify every trigger as `KEEP IN DATABASE / MOVE TO ENGINE / SIMPLIFY / NEEDS TEST`, with replacement evidence before any protection is removed.

---

### Remaining Phase 1 work

1. First Slice static contract matrix is recorded above. Remaining evidence: bootstrap/BookAccess runtime, Category and Expense Ledger provisioning, target-2.31 candidate codegen/fresh-create, complete D-13 DTO/UoW/failure-injection tests, OD-01 and TC-01.
2. Resolve OD-01's zero-Genesis conflict before claiming full Opening Balance coverage. Keep OD-02 candidate acceptance as a separate final owner action after technical evidence.
3. Finish the exact Prime 86 vs D2 Restored object/column/FK/trigger crosswalk; classify every trigger for the exact successor within one day, after its source identity is fixed.
4. Product Release vs phase-aware cutover matrix now covers the V1 asset, real-estate, FX/valuation, Planning, Debt/Financing, Scheduling, Voice, SMS and Traceability domains. Remaining work is to reconcile any exact Planning/Debt release-placement clauses and bind each domain to its owning module and migration acceptance tests.
5. Pin the actual target 2.31.0 dependency graph and map existing probe evidence versus uncovered acceptance requirements. Do not rerun already-passing isolated probes absent a specific gap; do not call Prime 2.35.3 evidence Gate C.
6. Present one exact successor candidate path + fresh SHA-256, proposed .drift path, seeds/bootstrap, trigger classifications, technical-contract dispositions and test evidence for explicit Owner Schema Authority Decision.

The Phase 1 timebox remains at most one week from 11 December 2026 (through 18 December 2026). No schema candidate has been selected.

**Validation this milestone:** Source/document inspection only. No candidate schema run, codegen, Dart/Flutter test, Android build, SQL change or implementation. Gate A OPEN; Gate B OPEN; Gate C PARTIALLY VALIDATED / EVIDENCE INCOMPLETE; Schema V1 NOT APPROVED; Hive remains current app store.

---

## Decision record

The Project Owner approved on 11 December 2026:
1. Version 2 as the governing execution sequence.
2. Schema V1 timebox of no more than one week, with Prime 86 as a reference only and target validation pinned to Drift 2.31.0 / sqlite3 2.9.4.
3. One-day trigger classification into four categories, with no automatic deletion.
4. Freeze of Hive Models, Type IDs, field order and generated Adapters for the transition.

Previously approved engine boundaries remain unchanged:
- Voice Input is V1 and highest priority; recognition mode (Local/Cloud/Hybrid) remains a separate owner decision.
- SMS is Local-first, Regex-first, Suggest → Confirm → Save.
- Debt uses a Generic Core with specialized lifecycle rules and depends on Scheduling.
- Investment Core V4 remains the approved direction; Position Register is not the Ledger.
- FinancialOperationEngine remains the only writer of authoritative financial effects.

## Permanent safeguards

- No Hive/Drift dual-write and no silent Hive fallback.
- No domain-owned shadow Ledger or alternate financial writer.
- Source-level deduplication, financial-operation idempotency, and possible-duplicate matching remain three distinct mechanisms.
- Source Attribution, D-13 Result Links, and broader Traceability remain distinct contracts.
- Receipt insertion order is determined by the selected schema's actual constraints; atomicity and complete persisted operation results remain mandatory.
- No migration or candidate promotion is inferred from a successful DDL/codegen probe.
- No Gate is marked closed without its own acceptance evidence.
- Every implementation phase is worked on a dedicated branch and pushed through a reviewed PR; no direct push to main.

## Update log

| Date | Phase / milestone | Change | Validation | Commit / PR |
|---|---|---|---|---|
| 2026-12-11 | Plan approval and Git registration | Owner approved Version 2 and the four decisions listed above; plan, progress register and Architecture Decision Log entry merged. | PR #3 merged; no code/schema tests run. | Merge: ab3b0e76859884132d3424d0f3c83b035b721b4e |
| 2026-12-11 | Phase 1 source review / Rev 11 correction | PR #4 merged the preliminary source review; PR #5 records Rev 11 classification, first-slice and operation matrix, product-scope coverage and preliminary trigger dispositions in this same progress register. | Source/document review only; no SQL/codegen/app/runtime tests. | PR #4 merge 6c3971821b30bc0da04a876f351c072951a9f32d; PR #5 OPEN |
