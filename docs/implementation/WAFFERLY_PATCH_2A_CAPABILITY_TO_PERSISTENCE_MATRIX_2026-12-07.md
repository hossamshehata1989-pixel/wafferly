# Wafferly — Patch 2A Capability-to-Persistence Matrix

**Review date:** 2026-12-07  
**Status:** Final Patch 2A capability-to-persistence evidence matrix — owner-approved documentation closeout; not an ADR, schema approval, DDL approval, implementation authorization, or gate pass  
**Source snapshots:** `docs(7).zip` (latest documentation set supplied in this conversation) and `ZIP(20261206-162237).zip` (source snapshot containing `docs/`, `lib/`, and `test/`)  
**Governing product source:** `Wafferly_Product_Scope_Baseline_V1_V2_AR_v1.0.docx`, Version 1.0 dated 2026-12-04  
**Architecture sources:** ADR-075, ADR-087, ADR-088, Patch 2A Addendum (2026-12-04), D1/Restored/Prime reconciliation matrices, P0-10 Stage 0/1 review.

---

## 1. Executive result

The uploaded source snapshot is not ready to support a production Drift cutover. It contains a useful isolated D2 Restored schema candidate and several existing Hive-backed domains, but the persistence mapping from approved V1 capabilities to Drift tables is incomplete. In particular:

1. The D2 Restored schema is DDL-consistent with `lib/schema_v4_core.drift` in this snapshot (80 SQLite schema objects after normalization). This is evidence of SQL/Drift DDL parity for the candidate only; it does not establish production approval, app integration, migration acceptance, or financial-operation readiness.
2. The schema provides shared financial foundations, but the snapshot does not show typed persistence for many existing domain records (credit-card profiles and financing lifecycle records, goals/budgets/allocations, schedules/occurrences/execution journal) and does not show investment or real-estate domain code/tables.
3. The approved Product Scope Baseline puts multiple investment and property capabilities in V1. ADR-087 and Patch 2A do not permit silently moving those capabilities to post-cutover. Each approved V1 capability must be mapped to initial-cutover persistence or deferred by a separate explicit Project Owner decision.
4. The D2 Restored candidate still has the documented D-2/D-13 operation identity/result-linkage mismatch. Schema production approval is therefore not recommended, irrespective of DDL parity.
5. The uploaded code snapshot has no `pubspec.yaml`, `pubspec.lock`, `bin/`, `drift_probe/`, or `tools/drift_231_probe/`. Dart analysis, build_runner/codegen, test execution, and current runtime compatibility cannot be reproduced from this archive.

**Closeout determination:** The Project Owner approved Patch 2A documentation/evidence closeout on 2026-12-07. This matrix records the required product-to-persistence mapping and remaining technical gates. Do not edit DDL, run code generation in the live worktree, wire Drift into app startup, alter Hive persistence, promote D1/D2/Prime, or implement domain persistence as part of this closeout.

### 1.1 Continuity with the existing Patch 2 roadmap — no restart

This document is a **deliverable inside the already-existing Patch 2A**, not a new migration plan and not a replacement for the 29-November roadmap.

The established sequence remains:

`Patch 1 (c3bea54 Storage Foundation)` → `Patch 2A (Source / Schema / Evidence Reconciliation)` → `Schema Candidate Authority Decision` → `Patch 2B / Gate C (Target Stack Compatibility)` → `D2-C0 (Minimum Production Transaction Kernel)` → `Gate A (Atomicity proof)` → `Gate B (Durable Idempotency proof)` → `D2-C1 (Complete Production Persistence)` → `D2-D (Manual Expense Walking Skeleton)` → `Domain Migration` → `Backup / Restore / Security / Recovery` → `Full Hive-to-Drift Cutover`.

Important distinction: **Patch 2A §3.1 already requires this capability-to-persistence matrix.** The matrix is being completed from the existing addendum, not invented again. P0-10 Stage 0/1 has already completed the core-schema-to-contract traceability and repository inventory; this review does not repeat that work. It adds the product-capability/domain view that Patch 2A §3.1 separately requires.

The field-by-field mapping of every active Hive box (IDs, nullability, date/currency precision, transforms, defaults, and loss checks) remains a later **Domain Migration** deliverable. It is not being pulled into Patch 2A as a new patch. Patch 2A identifies which domains need that later mapping and which decisions/evidence are still missing.

Patch 2A remains documentation/evidence/reconciliation only. Patch 2B/Gate C is not started by this matrix, and neither D2-C0 nor a production workflow is authorized here.

## 2. Evidence boundary

### Inspected

- Latest supplied docs archive: 340 entries; two additional documents not present in the source snapshot's `docs/` folder are ADR-032 Addendum REV1 and SMS V1 Final Spec Rev2.2.
- Full source snapshot: 1,351 entries — 340 under `docs/`, 847 under `lib/`, 164 under `test/`.
- Product Scope Baseline V1/V2, Version 1.0 (2026-12-04), 20 pages.
- D1, D2 Restored, D2B Prime reconciliation material; ADR-075/087/088; Patch 2A Addendum; P0-10; migration status; Hive inventory.
- Local source file inventory and SQLite execution/comparison of the SQL/Drift schema artifacts.
- `Gate_D2B_Prime_Concurrency_Probe_20261111_FIXED(1).zip`, a separate Prime 86-object probe package with `schema_v4_core.drift`, `schema_v4_database.dart`, a two-connection runner, `pubspec.yaml`, and `pubspec.lock`.

### Not available in this source snapshot

- Root `pubspec.yaml` and `pubspec.lock`.
- `bin/`, `drift_probe/`, `tools/drift_231_probe/` and their launchers/results.
- A complete current Git worktree or current local `git status` produced at review time.
- Reproducible Dart / Drift code generation / test logs for this exact snapshot.

Accordingly, all source-code findings below are snapshot-scoped. A missing path in this archive is **not** proof that it is absent from the user's current local working tree.

**Authority hierarchy used in this review:** ADR-088 and the approved Product Scope Baseline V1/V2 (2026-12-04) govern the current product V1/V2/deferred/excluded classification. Patch 2A §2's capability list is explicitly derived from a 2026-11-29 Project Rules snapshot; it is an inventory prompt to reconcile, not a substitute for the later approved baseline. For example, imports/integrations and real-time pricing are V2 in the Product Baseline, while Crypto is excluded. Conversely, V1 manual/conditional asset tracking must not be deferred just because automation or a market-data feed is not ready.

## 3. Current candidate schema facts

### 3.1 DDL inventory

| Artifact | Tables | Explicit indexes | Triggers | Views | Total objects | SQLite integrity |
|---|---:|---:|---:|---:|---:|---|
| `docs/implementation/schema_v4_core.sql` (D1) | 18 | 12 | 46 | 1 | 77 | `integrity_check=ok`; FK check clean |
| `docs/implementation/schema_v4_core_d2_candidate.sql` | 19 | 14 | 46 | 1 | 80 | `integrity_check=ok`; FK check clean |
| `docs/implementation/schema_v4_core_d2_restored_candidate.sql` | 19 | 14 | 46 | 1 | 80 | `integrity_check=ok`; FK check clean |
| `lib/schema_v4_core.drift` (root Drift source) | 19 | 14 | 46 | 1 | 80 | `integrity_check=ok`; FK check clean |

The current root Drift source and both D2 SQL candidates have the same normalized SQLite object definitions in this archive. They are not byte-for-byte identical files. The current hashes differ from the 2026-11-27 reconciliation matrix hashes, so the old hash matrix must be refreshed against this snapshot before it is reused as an integrity baseline.

### 3.2 D2 Restored shared-core tables

The current D2 Restored candidate contains:

`currencies`, `principals`, `books`, `members`, `chart_accounts`, `accounts`, `ledger_accounts`, `transactions`, `opening_balance_details`, `reconciliation_details`, `financial_corrections`, `financial_invalidations`, `journals`, `ledger_entries`, `financial_idempotency_receipts`, `idempotency_transactions`, `idempotency_mutations`, `idempotency_balance_changes`, and `schedule_occurrence_keys`.

This is a meaningful shared-core foundation. It is not a complete persistence map for every V1 product capability or for all existing Hive records.

### 3.3 Candidate selection status — keep identity separate from filename

- **D1:** `docs/implementation/schema_v4_core.sql` is the D1 SQL baseline recorded by the earlier gate decisions. Keep it as the historical/canonical D1 reference; do not overwrite it.
- **D2 Restored 80-object definition:** retain the exact restored SQL/Drift definitions as a review candidate and parity evidence. Do not promote to production Schema V1.
- **Root `lib/schema_v4_core.drift` in the 6-Dec source snapshot:** its current contents are 80 objects and normalize to the same DDL definitions as the two current 80-object D2 SQL files. Therefore, for this snapshot, it is **D2 Restored-content evidence**, not the 77-object D1 definition. This conflicts with the older P0-05 snapshot description of the root `.drift` as D1; the current file hash/content must control this snapshot-specific identity, not the filename or the older description.
- **`schema_v4_core_d2_candidate.sql` in the current 6-Dec source snapshot:** despite the filename, its current contents are 80 objects and match D2 Restored. It is not the historical 71-object / 38-trigger D2 Candidate described in earlier P0 reports. Record it as `D2 candidate path — current 80-object restored-content revision` until provenance is reconciled.
- **D2-B′ Prime 86-object revision:** it exists as a separate isolated probe package, not as the active root-app schema. It is a review candidate only; it is not an approved production schema.
- **D2-B′ Prime 71-object revision:** P0-06 reviewed a different Prime revision with 19 tables, 14 indexes, 38 triggers and no view. Do not apply P0-06's 71-object comparison to the separate 86-object Prime probe as though they were the same artifact.
- **Older `.bak` variants:** retain their historical evidence until reference/dependency checks finish. No further archive/delete action is recommended in this phase.

### 3.4 Prime probe package — what it proves and what it does not

The newly inspected `Gate_D2B_Prime_Concurrency_Probe_20261111_FIXED(1).zip` contains a Prime `.drift` file whose SHA-256 is `5dfd7d5a10995e809229adca48e3117f495c4d964a17192b530fd84f6dd31237`. Its declaration inventory is **19 tables, 16 explicit indexes, 50 triggers and 1 view (86 objects)**. The package pins `drift 2.35.3`, `sqlite3 3.8.0`, `drift_dev 2.35.2` and `build_runner 2.15.1`.

The included runner contains assertions for two independent Drift connections against one on-disk SQLite file: one Created plus one Replay for a same-key/same-fingerprint race; Conflict for same identity with a different fingerprint; rollback of a receipt after a dependent FK failure; connection PRAGMAs; and a clean foreign-key check.

**Limitations:** the ZIP contains the runner and schema but no raw terminal transcript proving that this exact package was run successfully. The runner tests receipt reservation/rollback, not the real Wafferly `FinancialOperationEngine`; it does not exercise the ordered `idempotency_transactions` result-link table, create a real set of Transactions/Journals/Ledger Entries, test application result reconstruction, or demonstrate process-restart recovery. It does not test Android/iOS. Its dependency graph is not the older Gate C target (`Drift 2.31.0 / sqlite3 2.9.4`) and cannot close Gate C by substitution.

A direct static object/DDL comparison was then performed between this Prime 86 Drift source and the current source-snapshot D2 Restored SQL. Both scripts execute in SQLite with `integrity_check=ok` and clean `foreign_key_check`. The exact comparison is summarized in the separate Schema Candidate Reconciliation review document. In brief: Prime contains 13 named objects absent from Restored, Restored contains 7 objects absent from Prime, and 8 table definitions differ. All 41 same-named triggers not explicitly removed have the same normalized definitions; Prime adds 9 trigger protections and removes 5 legacy/result-related triggers.

Prime 86's multi-Transaction structure is directionally aligned with the owner-approved D-2/D-13 contract, but it still needs application-consumer review and P0-10A.1 reconciliation. The removal of `idempotency_mutations` and `idempotency_balance_changes` cannot be accepted until all replay-result and traceability consumers are proven transitioned. The runner does not test those result links. Higher trigger count is not by itself proof of complete correctness.

## 4. Capability-to-persistence matrix

**Status meanings:**
- **Present (shared):** candidate has relevant shared tables; still requires runtime and contract verification.
- **Partial:** shared support exists, but domain-specific persisted records or required constraints are missing/unproven.
- **Gap in snapshot:** no corresponding typed persistence was found in the inspected source archive.
- **Not a table by itself:** derived presentation/logic; its source domain still owns persisted records.

| Capability / domain | Canonical owner / source | Persisted records required by product behavior | Current snapshot evidence | Initial cutover disposition | Financial effect / boundary | Main gap or evidence needed |
|---|---|---|---|---|---|---|
| Books, principals, members, ownership | Books / identity decisions; ADR-075/087 | Book, Principal, Member, owner/actor attribution, stable IDs and scoped references | D2 has `books`, `principals`, `members`; D2B discussion identifies unresolved actor/owner semantics | **Required** | Shared identity; no domain-specific owner model | Resolve actor/null semantics and Account/Principal relationships. Verify all domain records are Book/owner scoped. |
| Accounts and account classification | Accounts domain; ADR-082 etc. | Accounts, account type/group/nature/currency, lifecycle and immutable classification once posted | D2 has `accounts`, `ledger_accounts` and related constraints/triggers; current app still Hive-backed | **Required** | Account identity and financial execution via shared engine | Account create/update/archive still bypasses target Drift engine in P0-10 evidence. Prove bootstrap and lifecycle against trusted Book/Principal. |
| Transactions, journals, ledger, corrections | FinancialOperationEngine / Ledger; ADR-075/081/087 | Transactions, journals, ledger entries, opening/reconciliation details, corrections, invalidations | D2 has these shared tables | **Required** | Authoritative financial effect only via FinancialOperationEngine and shared UnitOfWork | No real app-level SQLite UnitOfWork in snapshot evidence; P0-10 says callback compensation only. D5 remains blocked. |
| Durable idempotency and operation results | Shared FinancialOperationEngine contract; D-2/D-13; ADR-087 | One operation identity, request fingerprint/version, durable receipt, result links to one-or-more created transactions/mutations | D2 has receipt and result tables, but P0-10 reports D-2/D-13 identity and transaction-cardinality mismatches | **Required** | Atomic with all dependent writes | `transactions` uniqueness by `(book_id, operation_namespace, operation_id)` conflicts with operations returning multiple transactions; receipt identity uses `idempotency_key` rather than canonical `operation_id`; result-linkage/namespace constraints need correction before schema freeze. |
| Currency master | Shared money/monetary contract | Currency code, scale/precision and immutable identity | D2 has `currencies` | **Required** | Shared monetary representation | Verify all amounts use approved integer/exact-decimal contract consistently; preserve historical scale rules. |
| Multi-currency / FX | Shared monetary contract; Product Baseline §4.4 | Historical FX rate, base/quote currencies, rate value/type, timestamp/date, source/provenance, manual rate marker | Currency master exists; no FX-rate history table or FX domain implementation found in this snapshot | **Required for V1 behavior** unless separately re-sequenced by Owner | FX conversion and realized/unrealized effects must be classified; no guessed rates | Currency master alone is insufficient. Need historical rates/provenance and deterministic conversion/rounding; do not fabricate historical FX. |
| Gold / precious metals | Investments domain; Product Baseline §§5.1–5.2 | Instrument/type, lot/item, purity, weight/quantity, cost, acquisition/tracking date, buy/sell movements, valuation history and source | No investment/metal code paths or typed tables found in this `lib/` snapshot | **Required V1 capability; persistence gap** | Purchases/sales through FinancialOperationEngine; valuation changes are non-posting | No typed persistence for gold/silver positions/lots/valuations; need explicit manual fallback and data-source gate. Daleelak remains proposed, not approved production source. |
| Stocks / EGX and conditional markets | Investments domain; Product Baseline §5.3 | Instrument identity, brokerage account position, executed trades, lot/cost history, trade and settlement dates, supported corporate actions, valuations | No stock/investment module or typed tables found in archive | **Required V1 capability; persistence gap** | Buy/sell, fees and settlements through shared engine; pricing/corporate actions do not create duplicate financial postings | Need typed instrument/holding/trade/valuation data and safeguards for trade-date ownership vs settlement-date cash. Saudi only conditional; other markets manual. |
| Mutual funds / NAV / REITs | Investments domain; Product Baseline §§5.4, 5.12 | Fund identity, holding per account, units, NAV observations and sources, subscriptions/redemptions, distributions received, fees | No typed fund/REIT tables or investment module found | **Required V1 within stated conditions; persistence gap** | Subscription/redemption and received distributions create real effects; NAV updates do not post | Need typed records and explicit settlement lifecycle; complex nonlisted REIT quotas/windows are V2. |
| T-bills, bonds, certificates and deposits | Investments domain; Product Baseline §§5.5–5.6 | Instrument/contract, face value, purchase cost, contractual value, optional market value, coupon/interest expectations vs receipts, maturity and settlement state, early-break proceeds | No typed investment/contract tables found | **Required V1; persistence gap** | Interest only when received; maturity does not close before actual receipt; financial settlement through shared engine | Must preserve distinct value types; cannot use Book Basis as Market Value or treat expected coupons as cash. |
| Direct real estate / ownership | Real Estate domain; Product Baseline §5.7 | Property/building/unit, property type/use, ownership share, owner, valuation history/source, inclusion in net worth, acquisition/tracking dates | No property/building/unit schema or module found | **Required V1; persistence gap** | Asset register is domain-owned; cash purchase/sale/expense through shared engine | Need building-vs-unit no-double-count logic, ownership share and valuation choice; property finance remains separate. |
| Rentals / lease contracts | Real Estate/Rental domain; Product Baseline §5.8 | Unit lease, party, period, rent amount/currency/frequency, due dates, occupancy, amendments/effective dates, due/paid/arrears/partial receipts, operating expenses | No rental or lease tables/module found | **Required V1 core lease behavior; persistence gap** | Actual receipts/expenses through shared engine; accrual/projection not mistaken for cash | Need contract history and receivable/settlement provenance. Complex revenue-linked/stacked schedules are V2. |
| Off-plan property / developer advances | Real Estate domain; Product Baseline §5.9 | Developer/project/unit/contract, dates/value/currency/ownership, delivery state, actual paid advances, contractual upcoming installments | No off-plan tables/module found | **Required V1 core tracking; persistence gap** | Actual paid amount posts as real movement; unpaid installments stay contractual/future projections | Need separate developer-advance position from delivered property value; no automatic liability for unpaid amount and no fake cash posting. |
| Loans / financing / installments | Financing domain; ADR-032 and relevant financing ADRs; Product Baseline §5.10 | Loan/financing contract, principal/terms, schedule, installment, interest/fees, allocation, settlement and historical contribution records | Hive financing models/services exist (contracts, schedules, installments, allocation/conversion); no matching typed D2 domain tables | **Existing persisted domain requires mapping; preserve approved scope or obtain explicit Owner sequencing** | Principal reduces liability; interest/fees classified separately; every posted effect via shared engine/UoW | No separate mortgage/loan ledger or engine. Preserve contract/installment lifecycle; financing execution remains gated by A/B/C and applicable financing ADRs. |
| Credit Cards | Credit Card specialist module within Generic Debt Core; ADR-032; owner-confirmed boundary in Addendum REV1 (submitted for final document approval) | Canonical card Account/profile, limit, billing-cycle/closing date, due date, statements, charges, installment conversion, settlements and contribution history | Hive profile/statement/financing models exist; D2 Restored has no card-profile/statement/installment tables; Addendum REV1 is not registered in current GitHub branch | **Existing persisted domain must be mapped; do not silently omit** | Specialist card rules remain; shared debt ingress and FOE/one Ledger remain authoritative; no parallel card balance/ledger | Accounts owns card identity/configuration/lifecycle; Manage owns charges/conversion/payment workflows. Same canonical Account/profile, no separate engine. Implementation deferred until migration is stable. |
| BNPL | BNPL specialist module under Generic Debt Core; ADR-032 taxonomy and BNPL-specific approved decisions | Provider/plan identity, purchase/contract principal, terms, schedule, due events, settlement state and source provenance | No matching typed D2 tables found in this source archive; persistence path requires live-source confirmation | **Scope/records must be mapped; any sequencing change requires an explicit Owner decision** | Financial effects through shared debt command ingress and FOE; no provider-side parallel balance authority | Keep BNPL distinct from general loans and from temporary debt; verify its approved product lifecycle before proposing storage. |
| Temporary Debt | Temporary Debt specialist module under Generic Debt Core; ADR-032 / account and debt decisions | Per-Book temporary liability identity, originating operation/link, principal outstanding, repayment/settlement lifecycle and provenance | Application concepts exist in the project context, but the source snapshot does not prove complete typed persistent records/workflow | **Existing approved behavior must be represented or explicitly re-sequenced** | One authoritative liability position; repayment through FOE and shared Ledger | Do not create a parallel balance ledger. Preserve original expense/operation provenance and settlement rules; implementation remains after migration gates. |
| Borrowed Money | Borrowed Money specialist module under Generic Debt Core; ADR-032 | Counterparty, agreement, direction (borrowed/lent where supported), principal, terms, due events, receipts/payments and lifecycle | No matching typed D2 domain tables found; source snapshot evidence is incomplete | **Scope and persistence path require evidence; no implicit deferral** | Actual receipt/payment through FOE; expected repayments are projections only | Keep this workflow distinct from Loans and Temporary Debt; confirm the active Hive storage source and approved subtypes. |
| Rotating Savings / Saving Circle | ROSCA specialist module under Generic Debt Core; ADR-032 | Circle/participation, contribution schedule and history, payout order/status, actual receipt, and liability activation provenance | No matching typed D2 domain tables found in this source snapshot | **Map only the approved lifecycle** | Liability is activated only after the user actually receives the amount; contribution tracking before receipt must not create a premature loan liability | Keep ROSCA distinct; preserve the “liability after actual receipt” boundary. No financial effect from a mere expected turn/payout. |
| Generic Debt Core (shared ingress) | ADR-032 owner-approved Generic Debt Core boundary / debt taxonomy | Shared command routing/operation context and references to the six typed specialist domains; no universal debt row replacing product records | Core schema has shared Account/Transaction/Ledger/idempotency foundations; no proof of production GenericDebtCommandService integration | **Shared architecture required for debt-domain financial commands; implementation after migration gates** | Every debt command routes to the shared ingress → specialist adapter/rules → FOE → shared Transactions/Journals/Ledger | Not a universal generic posting schema; each specialist retains its own typed lifecycle. Credit Cards are included, not isolated. |
| Goals / allocations / budgets | Planning domain; prior accepted project decisions Q1–Q180 remain in force unless contradicted by ADR-088 | Goal, GoalActivity, allocation, budget, periods, funding source and lifecycle history | Models/services and Hive boxes `goals`, `goal_activities`, `planning_allocations`, `budgets` exist in the inspected snapshot; no typed D2 tables | **Existing persisted scope requires a source-decision trace and cutover disposition; do not silently omit or automatically classify as V1 from legacy presence alone** | Funding/transfer through FOE; reservation/allocation is planning state, not duplicate cash | Preserve IDs and account/book links. Link each persisted entity to its Q1–Q180 decision; any deferral needs Owner sequencing. |
| Scheduled Money / recurring / scheduled execution | Source domains own schedules; Scheduled Money is derived; Product Baseline §6 | Domain-owned schedule rules/occurrences/commitments/execution journal; shared occurrence identity/idempotency and authorized Principal provenance | Hive models/boxes exist: commitments, schedule rules/occurrences, scheduled execution journal; D2 has only `schedule_occurrence_keys` | **Source scheduling persistence required where V1 schedules are approved** | Display/projection itself posts nothing; actual execution must use shared engine/UoW | Shared key table is not full schedule persistence. P0-10 notes missing Principal provenance in scheduled execution; preserve owner-domain lifecycle. |
| Categories / subcategories / categorization | Expense categorization domain; Patch 2A shared/domain classification | Book-scoped category/subcategory, stable IDs, archive/restore and references from expense transactions | D2 Restored lacks category/subcategory tables; the isolated Prime 86-object `.drift` includes them; app implementation exists in the source snapshot | **Required for the initial expense capture slice and V1 categorization behavior** | Descriptive/analytical; no independent money authority | Reconcile category policy/default Uncategorized bootstrap and same-Book constraints. Category tables in Prime do not approve Prime as a whole. |
| Other Investments (manual fallback) | Investments domain; Product Baseline §5.13 and Q189 | Minimal record for permitted unspecialized asset: name, general type, currency, share if needed, opening cost/value, tracking start date, optional typed current value with date/source | No specialized Other Investments persistence model found in this source archive | **Required V1 manual fallback for permitted unspecialized holdings** | Opening recognition/valuation does not invent a purchase or realized financial effect; any actual buy/sell must use approved shared operation path | This is a limited typed manual registry for eligible assets only; it is not a universal catch-all/EAV replacement for Gold, Stocks, Funds, Bonds, Property, Rental or Financing. Crypto remains excluded. |
| SMS V1 / ProcessedMessage / Event Draft & Review | Owner-confirmed `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06`; ADR-074 amendment proposal remains pending | Eligible-only ProcessedMessage metadata, source occurrence/fingerprint/key-version, Candidate/Event Draft, Review state, AI-attempt state after readiness, optional consent-based CandidateCorrectionAudit, retention/checkpoint/tombstone metadata | No persistent SMS domain tables/models found in the inspected app source snapshot; docs(7) includes Rev2.2 product spec and a separate proposed ADR-074 alignment review | **V1 product capability; persistent implementation must wait for Drift-backed migration/readiness** | Parser/AI/review only propose; explicit user confirmation and supported domain ingress → FOE → atomic Drift operation; Credit Card events route through Generic Debt Core, not ExpenseOperation | Raw SMS body is memory-only; NOT_RELEVANT/CUSTOM_KEYWORD_MISS do not create per-message persistent rows. HMAC fingerprint vs distinct source occurrence uniqueness (Rev2.2 A6-01) remains OPEN. No executable AI Provider/Runtime or SMS financial save before required Drift persistence and gates. |
| Market data / valuations | Market Data domain; Product Baseline §§4.3, 12, 13 | Price/NAV/FX observations, value type, date/time, source, currency, quality/staleness, manual-vs-provider origin | No market-data domain schema/code found | **Required to support V1 valuation behavior; automated sources conditional** | Valuation updates never create Ledger entries | Implement manual valuation records before relying on source integrations. Shared budget cap EGP 2,000/month; free/EOD first; no real-time requirement in V1. |
| Analytics / net worth / portfolio performance | Net Worth / Analytics projections; Product Baseline §§4.4, 13 | Persist source facts and valuation history; reports/projections may be derived | D2 contains shared financial facts only; no investment/property assets to aggregate in this archive | **Core net worth correctness required; advanced analytics V2** | Derived; must not become financial truth | Must avoid double counting property vs units, fund vs components, assets vs financing. Modified Dietz is basic V1 method when input data supports it. |
| Authentication / security / sync | Identity/security/cross-cutting; ADR-075, project rules conflict | Local ownership and secure identifiers; optional sync metadata/queue/conflict records if sync is implemented | Principals/Books exist; current root Project Rules on GitHub still states Supabase Cloud Source of Truth | **Local identity and offline database required; optional cloud sync sequencing needs canonical rule reconciliation** | Sync is transport/consistency, not a second financial engine | Local-first is approved direction in current project decisions, but tracked root Project Rules remains outdated. Resolve authority text before application wiring. |

## 5. What this means for the initial cutover

**Terminology guard:** “Initial cutover scope” in this section means the complete pre-release Hive → Drift cutover contract, not the earlier D2-D first walking skeleton. D2-D is deliberately a narrow first production workflow (Manual Expense under the approved D-13 boundary, with Opening Balance where authorized). Other V1 domains are handled in the subsequent Domain Migration stage before Full Cutover; they must not be treated as silently deferred or assumed to be part of the first walking skeleton.

### Must be in the cutover contract

At minimum, the initial cutover scope needs an explicit answer for:

- Shared financial core: Books, Accounts, Transactions, Journals/Ledger, monetary/currency rules, ownership/identity, operation receipts/results, correction/reconciliation, and real SQLite UnitOfWork.
- Migration of every currently persisted Hive record that remains in approved V1 scope, including credit-card, financing, planning and scheduled-action records.
- V1 product domains in the approved Product Scope Baseline: precious metals, stocks, funds, bonds/T-bills, certificates/deposits, direct property, rental, off-plan tracking, and Other Investments, with the typed records and history necessary for their stated behaviors.
- FX rates and valuation provenance needed to preserve and display the historical facts correctly.
- Book/owner scope, stable IDs, currency, source history and financial effect classification for every domain-owned record.

This is not a demand to implement every advanced V2 feature before cutover. It is a demand not to downgrade approved V1 or already-persisted approved capabilities without a separate Owner decision.

### Can remain outside the initial cutover if the baseline already marks it V2 or excluded

- Real-time prices, advanced market automation outside the conditional V1 sources, advanced TWR/XIRR and benchmark analytics, look-through, advanced stock corporate actions, complex lease scenarios, complex non-listed REIT gates/windows, advanced property-management workflows, and AI features that fail quality/privacy/performance gates.
- Crypto remains excluded; it must not acquire schema or implementation commitments through the catch-all Other Investments path.

### Important interpretation of Other Investments

The Product Scope Baseline permits a manual Other Investments record for permitted assets that do not have a specialized V1 model. This does **not** permit one universal catch-all asset/EAV table to replace typed Gold, Stocks, Funds, Bonds, Real Estate, Rental, or Financing models. The generic record is a deliberately limited fallback domain, not the universal storage architecture.

## 6. Schema and migration blockers that remain independent of domain mapping

1. **D-2/D-13 operation identity/cardinality:** resolve the operation identity field and ensure one logical operation can return multiple Transactions when required; verify receipt/result links and allowed namespaces.
2. **Gate A — Atomicity:** implement/prove one transaction-scoped Drift/SQLite UnitOfWork shared by every repository in a logical operation. Callback compensation is not equivalent.
3. **Gate B — Durable idempotency:** receipt, fingerprint comparison, operation result, and all financial writes must commit/rollback atomically; prove Created/Replay/Conflict and restart recovery.
4. **Gate C — Migration compatibility:** demonstrate actual Hive export/import/data preservation and fresh-create vs upgraded-database equivalence on the chosen Drift/runtime target, plus rollback, offline upgrade and restore behavior.
5. **Gate C evolution probe:** a synthetic new typed domain table must be added in a later schema version without rebuilding or changing unrelated records; prove constraints/Book scope/IDs/financial invariants, fresh-vs-upgraded parity, failure recovery and offline behavior.
6. **D5 — Financial integration:** remains blocked until A, B and C are closed, and actual source-domain workflows use the shared Engine/UnitOfWork.
7. **Target dependency graph:** the old evidence distinguishes Drift 2.31.0 from an earlier 2.35.3 concurrency probe. Select one canonical dependency graph and rerun the required tests on it; evidence from one version must not be generalized to another.

## 7. Repository/document governance findings

- ADR-087 and ADR-088 are present on the current GitHub branch `feature/drift-cutover` and both are referenced in `docs/01-architecture/Architecture Decision Log.md`. Older local snapshot notes saying their registration was pending are superseded for that branch.
- The tracked root `Wafferly_Project_Rules.md` on that branch still contains Rule 26/27 wording that makes Supabase the cloud source of truth and Hive a local offline cache. This conflicts with the current approved Local-First direction and must be corrected through an explicitly reviewed documentation patch before relying on it as the current authority.
- `Wafferly_Project_Rules_P0-01_REVIEW_CANDIDATE.md` is not the root canonical rules file; do not replace the master with it without review.
- `docs(7).zip` includes ADR-032 Addendum REV1 and SMS Rev2.2, which are not in the source snapshot's docs folder. The ADR-032 Addendum REV1 says repository registration is pending and implementation is deferred until Hive-to-Drift migration is stable. Treat it as latest supporting direction, not as proof of canonical repository registration.
- `docs/02-ADR/ADR-INDEX.md` labels itself an audit draft, not an authoritative ADR map; do not update it blindly.
- Patch 2A §2's 2026-11-29 capability inventory must be reconciled row-by-row against ADR-088 before classifying initial cutover scope. Do not treat every old item in that inventory as V1: the later baseline explicitly places several capabilities in V2 and excludes Crypto. Do not treat V1 manual/conditional support as deferred merely because automated data sourcing is conditional.

## 8. Recommended next sequence — continuation of the existing plan

This is the next work **inside Patch 2A**, followed by the already-defined next patches. It does not restart Patch 2.

1. **Complete Patch 2A evidence register:** attach exact source path, SHA-256, source package, snapshot date and status to D1, D2 Restored, current 80-object root Drift, Prime 71 and Prime 86 artifacts. Reconcile the conflicting descriptions in P0-05/P0-06 without renaming or moving files in this phase.
2. **Finalize the capability-to-persistence matrix (this document):** add the V1 domains and existing persisted Hive domains, classify shared-core vs domain-owned, map financial effects to FOE/UoW, and mark evidence/open decisions. Do not redo P0-10's core schema-to-contract matrix.
3. **Create/refresh the Patch 2A dependency map:** connect the candidate authority decision and D-2/D-13 corrections to Gate C, D2-C0, Gate A, Gate B, D2-C1 and D2-D. Preserve the established anti-circular dependency sequence: Gate C → D2-C0 → Gate A → Gate B → D2-C1 → D2-D.
4. **Resolve Patch 2A open decisions only:** candidate identity/authority, required restored trigger safeguards, operation identity/result/cardinality, typed categories/bootstrap, actor/Principal provenance, migration-version evidence and Local-first document authority. Any product-scope deferral remains a separate Project Owner decision.
5. **Close Patch 2A with review artifacts only:** provenance register, candidate reconciliation, capability-to-persistence matrix and gate dependency map. No DDL, schema promotion, dependency edits, Codegen, app wiring, UoW or financial workflow implementation.
6. **Then proceed to Patch 2B / Gate C:** choose the target dependency graph only after candidate/evidence reconciliation; prove the exact selected Drift/sqlite3 versions, Hive-generator compatibility, Codegen, analysis, SQL↔Drift/generated parity, runtime/migration tests and Android validation.
7. **Then follow the existing D2-C0 → Gate A → Gate B → D2-C1 → D2-D chain**, followed by Domain Migration (including detailed Hive-record mapping), recovery/security/backup, and the final clean cutover.

### Explicitly not the next action

Do **not** start field-by-field Hive box mapping, typed domain DDL design, code generation, or application integration as a new Patch 2 effort. Those activities belong to the already-planned later stages once Patch 2A and candidate authority are closed. Do not use the Financing Provider preview-only UX as evidence of a missing production persistence path.

## 9. Read-only audit decision

**Current result: NOT READY FOR PRODUCTION CUTOVER.**

The current 80-object D2 Restored-content definition is a valid isolated DDL-parity artifact for continued review, but is not the production schema. The separately packaged Prime 86-object revision is a different review candidate and its concurrency runner lacks raw run evidence and does not test complete financial results/restart recovery. The capability-to-persistence matrix remains materially incomplete for approved V1 capabilities and existing persisted domains. D-2/D-13, real UnitOfWork atomicity, durable idempotency, target dependency compatibility, and Local-first document authority remain to be reconciled.

No project source files were edited, moved, staged, committed, or pushed while producing this review. This Rev 2 is an audit artifact that continues the existing Patch 2A work; it does not authorize repository changes.


---

## 10. Evidence refresh — Principal / Actor, Correction / Invalidation & Categories (7 Dec 2026)

**Revision status:** Rev 3 review addendum; the Rev 2 matrix above is preserved verbatim as the historical base. This addendum updates the evidence and disposition using the current `feature/drift-cutover` source commit and the owner-approved D-2/D-13 / First Slice documents. It does not register or modify the project matrix in Git.

### 10.1 Exact repository source baseline

- Branch: `feature/drift-cutover`
- Commit: `2f4d50e9595b572851d1e4e4dfa41a5f25e5ed34`
- Current D2 Candidate SQL path: `docs/implementation/schema_v4_core_d2_candidate.sql`
- Candidate Git Blob: `6bdd752a0c2684963c87c52415e8f31596193311`
- Object inventory: 80 objects (19 tables, 14 explicit indexes, 46 triggers, 1 view)

This is the current 80-object content at the D2 Candidate path. It remains distinct from D1 77, historical Prime 71, and the separate Prime 86 concurrency-probe package. No schema-authority decision is made here.

### 10.2 Refreshed identity and actor matrix row

| Capability | Approved persistence / rule | Current D2 Candidate evidence | Prime 86 evidence | Updated disposition |
|---|---|---|---|---|
| Principal / Book identity | Provider-independent Principal; Book has one canonical `owner_principal_id`; IDs stable and immutable; BookAccessPolicy owner-only for First Slice | `principals`, `books`, `members` exist; `owner_principal_id` references `principals`; no dedicated `principal_id_immutable` or `book_id_immutable` trigger; transaction initiator is FK-linked to `principals` but DDL does not prove same Principal owns the Book | Adds Principal-ID and Book-ID immutability triggers; still does not implement the runtime authorization service | **Partial in D2; structurally stronger in Prime.** Runtime Principal provider, exactly-one-owned-Book derivation and owner-only authorization still require evidence at the command boundary. |
| Selected Member Actor | Nullable, Book-scoped Member selected explicitly in UI; NULL remains NULL; never Principal fallback or Financial Attribution | `transactions.actor_member_id` is nullable and FK-linked to `(book_id, member_id)`, but live controller defaults new entries to the Owner Member | No Prime schema delta proves UI selection semantics | **Schema relation present; application behavior conflicts with approved rule.** Current controller sets `_sessionMemberId` to the Owner Member during initialization and tests expect `member-me` by default. This must be reconciled in a later authorized code change. |
| Financial Attribution | Separate person/persons-to-record reporting concept; not encoded through `actor_member_id` | No First Slice attribution persistence contract is approved | No Prime evidence resolves it | **Not a First Slice persisted field.** Preserve the distinction; do not infer or invent a one-person attribution model. |
| Member meaning | Approved Shared Finance Rule: Members are actors, not money containers or balance owners | Book-scoped `members` table and optional Actor FK | Same overall identity separation | **Keep as a shared rule.** Do not map Member to Principal, Account owner, or Member-owned balance. |

**Specific source finding:** `TransactionEntryController._initializeDefaultMember()` assigns the owner Member to `_defaultSessionMemberId` and `_sessionMemberId`; for non-editing entries, `selectedMemberId` returns `_sessionMemberId`. The corresponding controller test expects `member-me` for a newly created controller/session. Editing a historical Transaction whose `actorMemberId` is NULL preserves NULL. The new-entry default is therefore not aligned with the approved “explicit selection only / NULL remains NULL” rule; do not relabel it as explicit selection without evidence of an actual user action.

### 10.3 Refreshed Correction / Invalidation matrix row

| Capability | Approved persistence / rule | Current D2 Candidate evidence | Prime 86 evidence | Updated disposition |
|---|---|---|---|---|
| Financial Correction | Immutable write model with original and replacement Transaction references; own operation identity and Receipt; append-only reversal/replacement accounting effects; same-Book links | `financial_corrections` stores original/replacement transaction IDs, its own namespace/operation ID, reason and initiator; Book-scoped Transaction FKs and append-only triggers exist; **no composite FK to its own Receipt** | Adds composite Receipt FK and `financial_correction_receipt_initiator_guard` | **Partial in D2; Prime structurally closer.** Receipt ownership must be reconciled with the exact operation identity and tested in the later correction slice. |
| Financial Invalidation | Immutable invalidation write model retaining original financial truth; own operation identity and Receipt; append-only reversal effects | `financial_invalidations` stores original Transaction, own namespace/operation ID, reason and initiator; Book-scoped FK and append-only triggers exist; **no composite FK to its own Receipt** | Adds composite Receipt FK and `financial_invalidation_receipt_initiator_guard` | **Partial in D2; Prime structurally closer.** Same receipt/initiator/replay tests remain required. |
| Correction / Invalidation effect references | Original Transaction, created/replacement Transaction, reversal Journal and replacement Journal have role-specific meaning; created-only replay list must not include pre-existing originals | Current correction/invalidation rows and Journal role links provide some direct relations; this review does not establish a complete separate role-bearing effect-reference contract | No evidence here proves the later role-bearing contract is complete | **Separate later-slice contract remains open.** Do not overload `idempotency_transactions` or treat its created-only FK as an effect-reference model. |

The current D2 Candidate tables contain unique operation tuples but do not prove that those tuples reference the matching durable Receipt. Prime 86 adds that structural relationship and initiator checks. The approved D-2/D-13 contract still requires each correction/invalidation to be its own logical operation; a reference to an original Transaction created by an earlier operation must not appear in the new operation's created-Transaction replay list.

### 10.4 Refreshed Category / Subcategory matrix row

| Capability | Approved persistence / rule | Current D2 Candidate evidence | Prime 86 evidence | Updated disposition |
|---|---|---|---|---|
| Book-scoped Categories | `categories` keyed by `(book_id, category_id)`; stable per-Book identity; protected system `Uncategorized`; historical references retained | No `categories` table; `transactions.category_id` is nullable text with no category FK | Adds `categories`, `uq_categories_system_key_per_book`, and system identity protection/no-delete triggers | **Gap in D2; partial structural coverage in Prime.** Exact category columns, Book scoping, protected system key and per-Book seed/bootstrap still need validation. |
| Subcategories | `subcategories` keyed by `(book_id, category_id, subcategory_id)` and composite FK to parent category | No `subcategories` table or parent relationship FK; `transactions.subcategory_id` is nullable text | Adds `subcategories` | **Gap in D2; partial structural coverage in Prime.** Must verify same-Book/same-parent constraints and transaction composite references. |
| Expense category policy | Every First Slice Expense has exactly one category; missing selection maps to that Book's system `Uncategorized`; invalid cross-Book category is rejected; optional subcategory belongs to selected category; no split | D2 `category_id` / `subcategory_id` are nullable and have no FK/check enforcing the First Slice rules | Category tables and system protection exist, but policy and startup bootstrap were not proven by object counts | **Required for First Slice; not proven in either candidate's complete runtime path.** |
| Non-Expense First Slice category behavior | Opening Balance and other non-Expense First Slice rows have both fields NULL; Income categorization is a later explicit extension | D2 has no relevant type/category CHECK enforcing this | No runtime result supplied to demonstrate this | **Required test and persistence invariant.** Do not infer a broader Income category scope. |
| Category / accounting boundary | Category is descriptive classification; one Book/currency Expense Ledger Account; reports join posted Ledger effects to source Transaction/category | D2 includes Transaction category text fields and shared Ledger, but no category domain table | Prime adds categories and an index for Expense account per Book/currency | **Maintain one Ledger authority.** Never map each category to a separate Expense Ledger Account. |

The current app's `CategoryConfig` / `CategoryRegistry` builds static in-memory category/subcategory maps. It does not replace the approved persisted Book-scoped tables or prove per-Book `Uncategorized` bootstrap. The First Slice contract also requires archive-not-hard-delete for referenced historical categories and category reporting from Posted Ledger Entries joined through Journal to the source Transaction.

### 10.5 Fingerprint decision status — later owner clarification applied

The older P0-10 identity/replay decision sheet says the P0-09 / D-13 fingerprint wording conflict awaits owner clarification. The later P0-10A.1 plan (§8, 2026-11-23) explicitly records the owner's acceptance of the D-13 rule:

- `initiated_by_principal_id` is immutable provenance and is excluded from the request fingerprint;
- Principal authorization is checked before execution and before replay disclosure;
- Book belongs to the operation identity and Book access scope;
- `actor_member_id` is included only when explicit Actor selection is part of canonical user intent.

**Updated matrix disposition:** the semantic fingerprint clarification is **RESOLVED by P0-10A.1**; do not keep it as an open Owner question solely because the older P0-10 sheet has not been refreshed. A separate document-governance inconsistency remains: the P0-09 file header says “Proposed / not yet owner-approved,” whereas the later P0-10 implementation plan and P0-10A.1 refer to P0-09 as owner-approved. Reconcile the approval metadata in the canonical document register; do not silently alter the P0-09 file during Patch 2A.

### 10.6 Revised initial-cutover gap register

| Gap ID | Capability | D2 Candidate 80 | Prime 86 | Required owner / evidence action |
|---|---|---|---|---|
| ID-01 | Principal / Book identity immutability | No explicit identity triggers | Identity triggers added | Verify exact triggers and negative tests on selected candidate |
| ID-02 | Trusted Book owner authorization | No runtime `BookAccessPolicy` proof | Not solved by DDL alone | Verify Principal provider, owned-Book derivation, owner-only policy and replay authorization |
| ID-03 | Explicit Actor / NULL semantics | Nullable same-Book FK; current app defaults Owner Member | No schema delta resolves UI behavior | Reconcile controller defaults with approved explicit-only selection rule in later authorized implementation |
| COR-01 | Correction/Invalidation receipt linkage | No receipt FKs | Composite receipt FKs and Principal guards added | Verify own operation receipt and same-Book/same-initiator relation |
| COR-02 | Role-bearing effect references | Not established as complete; deferred | Not established as complete by this review | Separate Correction/Invalidation contract before that domain slice |
| CAT-01 | Book-scoped category storage | Missing tables/FKs | Tables and system protection objects added | Verify full table shape, constraints, indexes and bootstrap |
| CAT-02 | Expense-only category policy / Uncategorized | Not enforced | Not runtime-proven | Verify same-Book selection, Uncategorized fallback, invalid category rejection, non-Expense NULL semantics |
| FP-01 | Fingerprint Principal/Actor semantics | App builder not transitioned to D-13 result contract | Not an application implementation proof | Semantics resolved by P0-10A.1; reconcile P0-09 approval metadata |

**Initial cutover decision:** none of these gaps may be silently accepted because a UI path or table appears in a candidate. Each must either be closed with source/runtime evidence or explicitly handled by an Owner-approved scope decision. No product V1 capability is deferred by implication.

### 10.7 Candidate and gate disposition

- D2 Candidate 80: retain as a reference artifact; it does not meet the operation identity/cardinality, correction/invalidation receipt, or category persistence requirements above.
- Prime 86: retain as a review candidate; it is materially closer in identity/cardinality, receipt linkage and category persistence, but it remains unapproved, application authorization/Actor semantics are unresolved, and its Drift 2.35.3/sqlite3 3.8.0 package cannot close a separate 2.31.0 Gate C target.
- D1 77 and historical Prime 71 remain separate artifact identities; do not blend their object counts or reuse their conclusions for Prime 86.
- Gate C remains NOT PASS / EVIDENCE INCOMPLETE. Gates A/B remain OPEN. No D2-C0/D2-C1/D2-D/D5 or Hive cutover is authorized.

### 10.8 Next Patch 2A actions

1. Add these exact findings to the consolidated candidate reconciliation and source-to-contract traceability evidence.
2. Reconcile the P0-09 approval metadata conflict against the owner-approved decision register; preserve the already accepted D-13 fingerprint semantics.
3. Complete the row-level Product Baseline / ADR references and initial-cutover disposition for each approved V1 domain in §§4–6.
4. Finish the Architecture Decision Log HEAD / Index / CleanFiltered / Raw identity check and keep the missing standalone D2 Restored SQL as a provenance limitation.
5. Complete the migration/versioning readiness assessment and compile the Patch 2A Exit Review.
6. Keep all work read-only; do not change project files or run Gate C/codegen in the active worktree.

---

**End of Capability-to-Persistence Matrix — Rev 3 Review Addendum.**


## 11. Product Baseline V1/V2 row-level reconciliation — 7 December 2026

**Source reviewed:** `Wafferly_Product_Scope_Baseline_V1_V2_AR_v1.0.docx`, Version 1.0, dated 2026-12-04, 20 pages. The source explicitly says it is approved for product scope and user behavior, not for ADRs, schema, DDL, Dart implementation, or test execution. The acceptance scenarios are desired user outcomes, not evidence that the code has passed them.

### 11.1 Scope authority and interpretation

The Product Scope Baseline is the governing V1/V2/excluded product classification for this review. It supersedes older snapshot-only assumptions where those assumptions conflict with the 2026-12-04 baseline. It does not authorize a technical schema candidate or implementation.

The baseline's classifications are:

- **V1 essential:** must exist for a truthful V1 user workflow.
- **Conditional V1:** may use an external/automated source only after quality, rights, coverage, and cost validation; a usable manual alternative remains part of V1.
- **V2:** explicitly deferred convenience, automation, or advanced lifecycle, not a license to show misleading financial values.
- **Excluded:** outside the current product direction; not an implied future V2 promise.
- **External validation:** evidence required before activating a claim or data source; it does not silently change the product scope.

“Initial cutover” continues to mean the complete pre-release Hive-to-Drift cutover contract, not the earlier D2-D walking skeleton. D2-D remains a narrow manual Expense / authorized Opening Balance slice. V1 domain persistence that is not in D2-D still requires a later Domain Migration stage before Full Cutover, unless the owner explicitly re-sequences it.

### 11.2 V1 capability and source-section reconciliation

| Capability | Product Baseline reference | V1 capability / required persisted facts | Conditional or V2 boundary | Persistence / truth boundary |
|---|---|---|---|---|
| Gold | §§5.1, 4.3, 12 | Track each item/lot, quantity, cost, movements, valuation type/date/source/currency; user can distinguish Confirmed, Personal and Extended values where provided | Automated price retrieval is conditional on source quality, rights, coverage and cost. Manual valuation remains a valid V1 alternative. Daleelak is proposed, not production-approved. | Position/lot and valuation records are domain-owned. Buy/sell cash effects go through FinancialOperationEngine and the shared Ledger. A price update is not a financial posting. |
| Silver | §§5.2, 4.3, 12 | Track bars, coins and jewelry; gross weight, purity and fine silver quantity; recognized purity grades plus a manual purity input; making charges remain cost, not guaranteed resale value | Automated pricing follows the same external-source gate; manual entry remains available | Typed silver holding/lot and valuation history; actual acquisition/sale effects via shared FinancialOperationEngine; valuation only updates the valuation record. |
| Stocks | §5.3 | Stable instrument identity; holdings separated per brokerage account; executed trades only; quantity/cost and trade/settlement dates; actual cash settlement; cash distributions only when received; supported corporate-action handling | EGX is the primary automated V1 market target. Saudi market is conditional on rights/quality/cost; other markets may be manual. Pending orders, partial executions and advanced reservations are not V1. Full rights cycle, merger/spin-off, tender offer, cash-in-lieu, shorting, margin, lending and pledge are V2. | Separate instrument, holding/lot, executed trade, supported event and valuation records. Trade date changes ownership/quantity/performance; settlement date changes cash. No duplicate settlement posting. |
| Mutual funds / NAV | §5.4 | Open-ended individual funds in Egypt; subscriptions/purchases and full/partial redemptions; units, amount, NAV, optional fees, net proceeds and separate request/execution/receipt dates; NAV history with timestamp/source; manual NAV alternative; distributions only when received | Closed/private funds may use Other Investments when they fit its rules. Advanced look-through and advanced performance are V2. | Typed fund/holding/units and NAV observations; subscription/redemption and received distributions via shared engine. NAV changes do not create Ledger entries. Do not double-count a fund and its components. |
| T-bills / bonds | §5.5 and Q190 | Preserve Face Value, actual purchase price, Contractual Value and Market Value separately; T-bill contractual yield; expected vs received coupons; holding-to-maturity and early-sale path; manual market value explicitly labelled with date/source; accrued interest separated where possible | No invented periodic T-bill coupon. Market source validation applies. | Instrument/contract and cash-flow/valuation observations typed separately. Actual sale/maturity settlement via shared engine; due date alone does not close the asset. |
| Certificates / term deposits | §5.6 | Each certificate/deposit is a separate contract-backed asset with terms and maturity; fixed/variable/stepped/tiered/index-linked return where terms are enterable; early break records date, actual proceeds, discount/penalty and realized return; manual renewal creates a new linked contract while preserving old history | Automatic renewal is V2. Savings accounts remain Accounts; their interest is income only upon receipt. | Typed contract/term/maturity/lifecycle records. Actual receipt/break proceeds via shared engine. Do not close solely because maturity date arrived. |
| Direct real estate | §5.7, Q182, Q188 | Residential/commercial/administrative/industrial/land/mixed use; purpose; ownership share distinct from expense share/rent entitlement/actual payments; manual valuation history/source/basis; user can include/exclude from Net Worth without deleting record/cash flows; choose building OR unit valuations; sale/partial sale/ownership share history | Automatic valuation, geographic analytics and forecast are V2. Personal-use assets remain outside Investment Domain. | Property/building/unit and co-ownership facts are domain-owned. Shared costs are posted once; analytical allocation does not create partner cash flows. Property asset and its financing liability remain separate. |
| Rental / lease | §5.8 and Q183 | Independent lease per unit; tenant/unit, period, rent value/currency/frequency, due dates and occupancy; due vs collected vs overdue and partial receipt; advance rent cash on receipt but revenue distributed over service period; deposits are not income until settlement; actual operating expenses; amendment history/effective dates | Simple variable rent known in advance or entered per period with effective date is V1. Revenue-linked, compound increases, overlapping schedules and complex lease scenarios are V2. Property-management workflow is not Wafferly's product purpose. | Lease/contract and occurrence/collection records owned by Rental domain. Receipts/expenses and deposit settlement through shared engine; no separate rental Ledger. |
| Off-plan property / developer advances | §5.9 | Developer/project/unit/contract, contract date/value/currency, user share, expected delivery; each actual payment recorded on its own date; paid amounts shown as Developer Advances based only on amounts actually paid; status includes under construction/ready/delivered/cancelled | Complex cancellation, assignment, compensation, claims and disputes are V2. Remaining contract value is expected contractual amount, not automatically a registered asset or liability. | Typed project/unit/contract/payment/advance records. Each payment is an actual operation via shared engine; upcoming installments only appear as expected Scheduled Money items. |
| Property financing | §5.10 | Use existing Financing / Liabilities domain; principal reduces liability and is not an expense; interest is financing cost; fees separate; operating return, financing cost, owner net cash flow and property value change are shown separately | Advanced combined Owner Equity Return is V2. Do not create a separate mortgage/loan engine for real estate. | Financing owns loan/contract/installments; property domain owns property and operations; one shared Debt Core/FinancialOperationEngine/Ledger. Prevent duplicate loan liability in property and financing. |
| Shared expenses / capitalization | §5.11 and Q181 | Actual expense once; analytical allocation may be disclosed when actual payer shares are unknown; property shared expense may be analyzed per unit; user classifies and explicitly confirms capitalization | Automatic partner distribution/settlement/transfers/approvals/partner accounts are V2 | One actual financial operation and posting. Analytical distributions are not cash contributions or extra postings. Capitalization is explicit user-confirmed classification, not inferred from expense name/category. |
| REITs | §5.12 and Q184 | Traded REIT follows stock workflow. Non-traded REIT follows fund workflow where applicable. Non-traded subscription/redemption V1 only when terms are known and actionable. | Complex quotas/gates, multiple NAV windows, complex exit fees and advanced redemption suspension are V2. | Instrument/holding and typed subscription/redemption records. Request alone is not cash and does not close holding; cash requires acceptance, execution and settlement. No real-estate property double count. |
| Other Investments | §5.13, Q189 | Manual fallback for permitted unspecialized investments only: name, general type, currency, user share where needed, starting cost/value, tracking start; current value optional with type/date/source | Not a universal asset table replacing specialized Gold, Stocks, Funds, Bonds, Property, Rental or Financing models. Personal-use assets and Crypto do not become eligible through this fallback. | Limited typed manual registry with preserved reclassification history. Reclassification does not create a new purchase. Any actual buy/sell effect still goes through shared engine. |
| Multi-currency and performance | §§4.3–4.5, 4.4 specifically | Retain original asset currency/account/base currency as relevant; FX rate/date/source/type; separate asset-currency performance from FX effect; Modified Dietz V1 when dates/flows/valuations support it; explicit coverage warnings when data incomplete | Real-time pricing not required. V2 includes advanced TWR/XIRR and benchmarks. | Currency and valuation observations retain provenance; exact conversion/rounding must be deterministic. No unsupported historic FX guessing or aggregation of unlike currencies. |
| Scheduled Money | §6 and §13 | Unified Dashboard section plus contextual Manage access; source domains retain schedule rules, due dates, states and execution lifecycle; display separates expected, due, executed and received | This is not a new financial source/domain and does not independently execute | Derived shared presentation over source-domain data. No posting from expected event; actual execution uses owning domain and FinancialOperationEngine. |

### 11.3 Product-owner boundaries that constrain persistence ownership

The Baseline §13 makes the following ownership split explicit:

| Owner | Owns | Must not do |
|---|---|---|
| FinancialOperationEngine | Actual financial effect: payment, receipt, purchase, sale, fee, transfer, settlement | Decide market values or create operations from future expectations |
| Ledger | Shared financial record of cash/effects | Create a separate ledger per asset class |
| Position Register | Quantities, units, lots and asset characteristics | Become a second financial ledger or independent cash source |
| Net Worth Engine | Consolidate assets/liabilities and select the correct values without double counting | Convert Book Basis into Market Value or aggregate both parent asset and its child units/components |
| Market Data | Prices, valuations, sources, timestamps and quality | Create accounting entries when prices change |
| Financing | Loans, installments, interest and obligations | Duplicate a property-financing liability inside Real Estate |
| Real Estate / Rental | Property, lease, occupancy and rent records | Create a parallel Ledger or fabricate partner payments |
| Scheduled Money | Present future events/flows from source domains | Execute operations or become an independent financial source of truth |

These are source-backed domain boundaries, not implementation findings. They must be implemented/validated in the relevant later technical work. They do not prove that such persistence exists today.

### 11.4 V2 and excluded scope guard

The following explicit V2 items must not be accidentally treated as V1 cutover blockers unless another approved V1 behavior depends on their correct absence: advanced TWR/XIRR and benchmarks/look-through; PDF/Excel/CSV import and broker/bank integrations; incomplete broker-transfer tracking; Stamp Duty automation; non-primary market automation, adjusted historical series and real-time pricing; full corporate-action/right cycles and advanced stock features; advanced property automation/geography; tenant maintenance/contractor/complaint/legal management; revenue-linked/compound/overlapping rental; advanced off-plan cancellation/assignment/compensation/claims; automatic property partner allocations/settlements; advanced leveraged Owner Equity Return; complex non-traded REIT gates/windows; and AI that fails accuracy/privacy/performance criteria.

Crypto is explicitly excluded, not implicitly V2. Personal-use assets are outside the Investment Domain. Wafferly is not a brokerage, property-management ERP, or trading platform. A new universal Investment Engine, domain-specific ledgers, posting a price/NAV update, or using Book Basis as Market Value are expressly prohibited by the Baseline.

### 11.5 Product acceptance versus technical evidence

The Product Baseline §11 states that its scenarios express required user-visible outcomes and do not mean the code has passed. Convert these into technical acceptance tests during the later implementation/domain migration stage. In Patch 2A, they are persistence and invariant requirements only.

Examples that must be preserved in the later test plan:

- Gold/NAV price update changes valuation only, not cash or Ledger.
- Stock purchase changes ownership by trade date and cash by settlement date without duplicate effect.
- Fund switch is one redemption plus one separate purchase with its own NAV, execution and settlement data.
- Coupon/interest expected but unreceived is not cash income.
- Asset maturity does not close before actual settlement.
- Off-plan contract total is not the delivered property value; unperformed future installments are not automatically booked liabilities.
- Building and units, fund and components, property and financing, shared expense and partner analytic allocation are not double counted.
- Unvalued/stale assets remain present and coverage limitations are disclosed.

### 11.6 Cutover disposition after this review

1. **Do not defer a V1 domain solely because its automated market-data source has not passed validation.** Where the Baseline states a manual alternative, that manual V1 capability and the persistence needed to represent it remain part of the eventual cutover contract.
2. **Keep conditional automation gated.** No provider is production-approved merely because it is named or an API is available. The Baseline states Daleelak is a proposed initial Gold source, not approved production source; all data-source use requires quality, rights, coverage and cost evidence, within the shared EGP 2,000/month data budget.
3. **Do not pull V2 workflows into the cutover by over-interpreting their V1 foundation.** For example, basic lease tracking is V1; revenue-linked/compound/overlapping schedules are V2. Basic off-plan paid-advance tracking is V1; complex cancellation/claims are V2.
4. **Do not use absence in the inspected Git source as a product deferral.** It is an engineering persistence gap against the V1 Baseline unless the Baseline itself classifies the feature as conditional/V2/excluded.
5. **No new product-owner question is opened by this review.** The Baseline says Q181–Q190 are closed and there are no product-scope questions pending. Technical conflicts should be presented as engineering findings unless they materially alter user behavior or financial truth.
6. **The product Baseline itself does not authorize DDL, schema choice, code generation or implementation.** No Patch 2B, D2-C0 or Gate closure follows from this section.

### 11.7 Row-level source coverage summary

| Baseline section | Matrix row(s) requiring it | Status in Rev 3 |
|---|---|---|
| §§2–4 | Product purpose, financial truth, legacy asset recognition, value types, FX, liquidity, performance | Referenced in prior matrix; detail reinforced here |
| §§5.1–5.2 | Gold and Silver | Explicitly mapped here |
| §5.3 | Stocks | Explicitly mapped here |
| §5.4 | Funds / NAV | Explicitly mapped here |
| §§5.5–5.6 | T-bills, Bonds, Certificates, Deposits | Explicitly mapped here |
| §5.7 | Direct Real Estate | Explicitly mapped here |
| §5.8 | Rentals / leases | Explicitly mapped here |
| §5.9 | Off-plan / Developer Advances | Explicitly mapped here |
| §5.10 | Property Financing | Explicitly mapped here |
| §5.11 | Shared expenses / capitalization | Explicitly mapped here |
| §5.12 | REITs | Explicitly mapped here |
| §5.13 | Other Investments | Explicitly mapped here |
| §6 | Scheduled Money | Explicitly mapped here and aligned to the prior owner decision |
| §7 | V2 classification | Explicitly guarded here |
| §8 | Exclusions | Explicitly guarded here |
| §§9–10 | Q181–Q190 / preserved prior decisions | Preserved in the prior matrix; key technical implications refreshed here |
| §11 | Product acceptance scenarios | Explicitly distinguished from technical test evidence |
| §§12–13 | External source validation / domain ownership | Explicitly mapped here |
| §§14–15 | Required next review outputs / scope freeze | Used as governance boundary, not implementation authorization |

**Disposition:** Matrix Rev 3 remains a read-only audit draft. The Product Baseline V1/V2 is now mapped by domain and source section for review purposes. This does not close artifact provenance, candidate authority, migration/versioning evidence, Patch 2A Exit Review, or Gate C.

---

**End of Capability-to-Persistence Matrix — Rev 4 Review Addendum.**


## 12. Prime 86 source-level verification — 7 December 2026

The exact Prime 86 `.drift` source was reopened from the archived package and inspected directly, not inferred solely from the earlier object-set comparison. The package is `Gate_D2B_Prime_Concurrency_Probe_20261111_FIXED(1).zip`, SHA-256 `b9c0c0d3dcb9004326bd8c777bd6c37afd6f999d4cec698dbbea5ea1221fd05a`; its `.drift` source SHA-256 remains `5dfd7d5a10995e809229adca48e3117f495c4d964a17192b530fd84f6dd31237`.

### 12.1 Principal / Book / authorization

Prime 86 has `principal_id_immutable` and `book_id_immutable`, and the receipt/transaction/correction/invalidation triggers require their related records to use the same Principal initiator. The `books.owner_principal_id` FK proves only that the Principal exists. The inspected package does not prove `initiated_by_principal_id = books.owner_principal_id` at the runtime command boundary and does not supply the owner-only `BookAccessPolicy`. **Principal persistence is structurally stronger; owner authorization remains unproven.**

### 12.2 Category / subcategory / Uncategorized

Prime 86 has Book-scoped `categories`, parent-scoped `subcategories`, category/subcategory composite FKs on Transactions, an Expense category-required CHECK, per-Book unique system key, and system-category protection/no-delete triggers. This is materially stronger than D2 Candidate 80.

Two material gaps remain:

- The package does **not** seed `Uncategorized`. Despite the `.drift` header comment, `schema_v4_database.dart` only creates tables and checks `foreign_keys`; the runner seed inserts Currency, Principal and Book only. There is no valid `Uncategorized` insert in the supplied bootstrap path.
- The inspected constraints do not prove that a new Expense cannot reference an archived user category/subcategory. Foreign keys prove existence and parent/Book relation, not `lifecycle_state='active'`.

Thus Prime category persistence is **partial**, not closed.

### 12.3 Operation identity and replay result

Prime improves D-2/D-13 structure:
- Receipt uses `(book_id, operation_namespace, operation_id)` and carries fingerprint/result versions and `created_at_utc`.
- Transactions may be many per operation; each is uniquely identified by its own `transaction_id` under the operation tuple and has a composite Receipt FK.
- `idempotency_transactions` is created-Transaction-only by its operation/Transaction composite FK, with 1-based ordinal and unique ownership of each created Transaction.
- The result trigger requires the referenced Transaction to be posted, to match the exact operation tuple, and to have the Receipt's Principal; ordinals must be contiguous.

Remaining gaps:
- `operation_namespace` is only checked for non-empty text; no explicit First Slice allow-list (`expense`, `opening_balance`) is present.
- The database and runner do not prove receipt/result completeness at UnitOfWork commit. The runner tests only Receipt reservation, Created/Replay/Conflict and rollback after a dependent FK failure; it does not create result rows or FinancialOperationEngine postings.
- The package does not reconstruct and replay the D-13 DTO from real posted Ledger Entries.

### 12.4 Correction / Invalidation

Prime adds each correction/invalidation's own composite Receipt FK and a trigger requiring Receipt/record Principal equality. This closes the specific Restored D2 missing Receipt-link gap at schema level. It does **not** complete the separate role-bearing effect-reference contract for original Transaction, replacement Transaction, reversal Journal and replacement Journal in the later correction slice. Keep the created-only Replay result table separate from correction effect references.

### 12.5 Updated matrix disposition

| Requirement group | D2 Candidate 80 | Prime 86 | Remaining evidence |
|---|---|---|---|
| Principal/Book immutable identity | Missing explicit ID immutability triggers | Added | Runtime owner-only BookAccessPolicy not shown |
| Categories/Subcategories | Missing tables and FKs | Added tables, FKs, system key protection | No valid per-Book Uncategorized bootstrap in package; archived-category write policy unproven |
| D-2 operation 1:N | Operation-only UNIQUE blocks 1:N | Composite 1:N structure added | Real UnitOfWork multi-Transaction result proof missing |
| Receipt identity | Legacy `idempotency_key` shape | Canonical `operation_id`, versions and claim timestamp | First Slice namespace allow-list absent |
| Result ownership | Weak Book/Transaction FK + old trigger | Composite receipt/transaction identity and created-only unique link | Result completeness / real Replay DTO not tested |
| Correction/Invalidation Receipt | Missing composite Receipt FK | Added composite Receipt FKs and Principal guards | Later role-bearing effect-reference contract remains separate |
| Runtime / toolchain | Root compatibility unresolved | Isolated 2.35.3 package only | Exact 2.31.0 target + root Hive generator compatibility + Android evidence absent |

**Candidate authority remains undecided.** Prime 86 is the strongest inspected structural candidate for these specific requirements, but the missing bootstrap/runtime/target evidence means it cannot be promoted from review candidate to authoritative schema.

---

**End of Capability-to-Persistence Matrix — Rev 5 Review Addendum.**

---

## 13. P0-09 approval provenance and fingerprint authority reconciliation — 7 December 2026

### 13.1 P0-09 status evidence

The original `P0-09_ATOMIC_EXECUTION_AND_IDEMPOTENCY_CONTRACT_2026-11-23.md` still labels itself `Proposed implementation contract — not yet owner-approved`, including in §11. However, subsequent project records dated 2026-11-23 — `P0-10_IMPLEMENTATION_PLAN_AND_ACCEPTANCE_SEQUENCE`, `P0-10_STAGE0_1_REPO_INVENTORY_AND_SCHEMA_TRACEABILITY`, `P0-10A_IDENTITY_AND_REPLAY_RESULT_RECONCILIATION_DECISION_SHEET`, and `P0-12_PURCHASE_BUNDLE_FINAL_IMPLEMENTATION_PLAN` — explicitly identify P0-09 as owner-approved.

**Disposition:** Treat P0-09 as owner-approved at the design-contract level according to those subsequent project records. Record the original P0-09 header and §11 status as stale and unreconciled. The direct owner approval message itself was not included in the inspected source files; do not invent a quotation or more precise approval time.

### 13.2 Fingerprint rule

The specific P0-09 §2 vs D-13 §6 fingerprint wording conflict is resolved for the First Drift Slice by P0-10A.1 §8, which records the owner's 2026-11-23 acceptance of the D-13 rule: Principal initiator is immutable provenance and excluded from the fingerprint; authorization is checked before execution and replay disclosure; Book is included in operation identity/authorization scope; Actor is included only when explicitly selected and semantically relevant. The original P0-09 wording should receive a governed documentation correction, not a new product decision.

### 13.3 Approval does not close gates or authorize implementation

P0-09 approval establishes a design baseline only. It does not authorize source/DDL/Drift/generated-code/pubspec changes, UnitOfWork implementation, bootstrap changes, code generation, schema promotion, Gate closure, D2-C0/D2-C1/D2-D/D5, Patch 2B, Hive cutover, or Git mutations. Gate A/B remain OPEN; Gate C remains NOT PASS.

### 13.4 Required documentation follow-up

A separately authorized documentation patch should update P0-09's header and §11 status, reconcile its fingerprint text to D-13/P0-10A.1, retain its implementation boundary, and register/cross-reference it only after canonical path and repository authority are verified. No source or project document has been changed by this review.

**Disposition:** P0-09 owner approval is corroborated by subsequent project records; original file metadata is stale; repository registration and direct approval transcript remain unverified.

---

**End of Capability-to-Persistence Matrix — Rev 6 Review Addendum.**


## 14. Latest-source and owner-decision reconciliation — 7 December 2026

This update is an internal review continuation. It does not replace the prior matrix evidence or authorize source, DDL, Drift, manifest, code-generation, or Git changes.

### 14.1 Latest documentation archive and evidence boundary

The owner supplied `docs(8).zip`, containing 342 entries. It includes the canonical ADR-088 text, ADR-075, ADR-087, ADR-032, the ADR-032 Account Lifecycle / Manage Operations Addendum REV1, the Generic Debt D1–D5 review documents, the Scheduled Money V4 architecture freeze, and the Financing MVP V1.4 approved scope. It does not contain the referenced `Wafferly_Product_Scope_Baseline_V1_V2_AR_v1.0.docx`; ADR-088 identifies that DOCX as the governing baseline. The detailed Product Baseline row mapping already performed in this matrix remains based on the previously reviewed baseline source; this latest archive independently confirms ADR-088's scope-authority and non-implementation boundaries, but is not a fresh copy of the DOCX itself.

The separately supplied 6-Dec Patch 2 input archive and `tools.zip` were also reconciled. The target `tools/drift_231_probe/` package is already present in the owner's tools inventory; eight key files were byte-identical to the recovered package, including the migration runner, migration database, `.drift` definition, generated snapshot, runner script, manifest, lockfile, and README. Do not copy or overwrite this package again.

### 14.2 D2 Restored SQL provenance update

The standalone D2 Restored SQL is now recovered from the 6-Dec Patch 2 archive and its exact SHA-256 is:

`B7CB177769512C920476E690BF3F87BC03162BE311CA2BF69F48534232EEF55F`

The owner showed it present at `D:\wafferly\docs\implementation\schema_v4_core_d2_restored_candidate.sql`. Any earlier statement in this matrix or companion reports that the standalone SQL is absent is superseded. This closes source discovery and local placement only. It does not select, authorize, or promote D2 Restored. D1 77, current D2 candidate-path 80, standalone D2 Restored 80 and Prime 86 remain separate artifact identities.

### 14.3 Local-first and future Supabase direction

The owner clarified that Wafferly is Local-first now, with a possible future transition to Supabase. This is a settled owner-direction clarification, not an open architecture dispute.

The latest `Wafferly_Project_Rules_P0-01_REVIEW_CANDIDATE.md` in `docs(8).zip` contains Rule 26 and Rule 27 marked `[APPROVED]`: Supabase is an optional cloud capability/synchronization target; Drift/SQLite is the authoritative local store after the approved cutover; cloud synchronization must be separate from local financial operations and must not become a competing local source of truth. However, the file is explicitly named and located as a review candidate, not the canonical root `Wafferly_Project_Rules.md`. Its content is strong alignment evidence, but the supplied archive does not prove that this candidate has been adopted at the canonical root path or registered in the live repository.

Revised disposition:
- Current owner intent: **CONFIRMED — Local-first**.
- Future Supabase stage: **OWNER-IDENTIFIED FUTURE DIRECTION; exact future authority/sync/migration design not yet specified here**.
- Canonical Project Rules adoption/registration: **DOCUMENTATION GOVERNANCE CHECK OPEN**.
- Do not describe the owner-intent issue itself as unresolved, and do not infer current Supabase cloud source-of-truth behavior, dual-write, or a migration implementation.

### 14.4 Credit Card integration — owner direction supersedes adapter-only D2 proposal

The owner's 2026-12-05 clarification is the governing direction for future debt architecture: Credit Cards must be integrated into the shared Debt Engine / Generic Debt Core and must not operate as an isolated standalone debt engine. The specialist Credit Card module remains responsible for card-specific lifecycle and policy (for example statements, limits, cycle timing, charges and card-specific payment rules). Shared debt capabilities and financial execution must use the common debt/financial boundaries, with one authoritative financial position and no duplicate balance or parallel debt ledger.

This is more specific than the earlier working proposal in `GENERIC_DEBT_CORE_CONTRACTS_V1.md` (D2, dated 10-Nov-2026, status: working proposal / not an Accepted ADR). That proposal's D2-C09 and §13 say Credit Card integration can be limited to additive compatibility adapters/validators, that no command routing is required, and that Credit Card need not call the Generic Core to count as integrated. That adapter-only/optional-routing wording must not be treated as the current owner-approved target. It needs controlled reconciliation in the Generic Debt design documents before those proposals are used as the implementation contract.

The following older material remains compatible and should be preserved:
- Do not move statement, credit-limit, cycle, interest, installment-conversion or other card-specific rules into a universal Core policy.
- Do not create a universal Debt aggregate or balance table.
- Keep FinancialOperationEngine as the sole financial writer, and keep the shared Account/Ledger as the sole financial position/history authority.
- Preserve existing Credit Card behavior and regression tests during the migration; no Credit Card code changes are authorized during Patch 2A.
- The Generic Debt D5 proposal's Personal Debt-first sequencing may remain a staged implementation sequence, but it does not cancel the owner's required eventual Credit Card integration into the common Debt Engine boundaries.

**Matrix correction:** Credit Cards are a required specialist module within the shared Debt Engine architecture, not an isolated engine and not merely an optional compatibility client. Current code/persistence integration remains unproven and implementation remains deferred behind migration gates.

### 14.5 ADR-032 Addendum REV1 — exact status

`ADR-032-ADDENDUM-ACCOUNT-LIFECYCLE-AND-MANAGE-OPERATIONS-BOUNDARY-2026-12-06-REV1.md` says its owner direction is confirmed, while the revision is submitted for final document approval and repository registration is pending. Its implementation status is explicitly deferred until the Hive-to-Drift migration is completed and stable. Use its Accounts-versus-Manage boundary as confirmed owner direction for review, but do not overstate final document approval or canonical Git registration.

For Credit Cards, the addendum places card identity/configuration/lifecycle in Accounts and card purchases, installment conversion and payments in Manage, both using the same canonical Account/profile and one financial position. This is consistent with retaining card-specialist rules while integrating shared financial execution boundaries; it does not support a duplicate card balance or parallel debt engine.

### 14.6 Scheduled Money and Financing evidence confirmation

`ARCHITECTURE_FREEZE_SCHEDULED_MONEY_V4.md` is marked FROZEN and is present remotely at `docs/ARCHITECTURE_FREEZE_SCHEDULED_MONEY_V4.md` (blob `100962f8231f714f6e18711eb45431a524920890`). The remote `docs/05-SCHEDULED-MONEY-CONTRACT_V2.md`, `docs/domains/commitments.md`, and `docs/01-architecture/Scheduled Actions Architecture.md` are also present. The no-second-ledger / future-event-not-Transaction principles and the provider-based derived-action pattern remain compatible. However, V4's Manage-only placement and central Commitment/ScheduleRule/Occurrence ownership, plus the Commitments Domain V4 assignment of loan/installment schedules to Commitments, are superseded by the 2-Dec owner decision. The tracked architecture documents require controlled owner-reviewed reconciliation before implementation.

The latest archive also includes `FINANCING_MVP_SCOPE_V1_4-APPROVED.md`, marked approved product scope with implementation deferred. The existing matrix must preserve its financing requirements and its no-shadow-balance / FinancialOperation boundary; no financing payment integration is authorized by this scope approval.

### 14.7 Revised consolidated matrix disposition

| Area | Current disposition after latest-source review |
|---|---|
| Product Scope authority | ADR-088 is OWNER-APPROVED / CANONICAL; the referenced baseline DOCX is not inside `docs(8).zip` and remains a prior-reviewed source artifact |
| D2 Restored standalone SQL | Recovered, exact B7 hash verified, and shown in project folder; not promoted |
| Target Drift 2.31.0 package | Already present locally; key files match recovered source; no need to recopy |
| 2.31.0 synthetic migration source | Present by source in `migration_database.dart` / `run_migration_probe.dart`; no execution proof |
| Local-first | Owner direction confirmed; possible future Supabase transition identified; future design details not specified |
| Project Rules canonicalization | Candidate Rules 26/27 are aligned, but Rule 53 still puts Supabase cloud persistence/RLS in pre-launch scope; both candidate and root contain transcript preambles; candidate is not safe as a wholesale replacement |
| Credit Card / Generic Debt Core | Owner requires integrated specialist module using common debt/financial boundaries; earlier D2 adapter-only optional-routing proposal needs reconciliation |
| ADR-032 Addendum REV1 | Owner direction confirmed; final document approval/registration pending; implementation deferred |
| Scheduled Money | V4 freeze is present remotely and marked FROZEN; its compatible financial-truth rules remain, but its Manage-only / central ownership model is superseded by the 2-Dec owner decision; controlled reconciliation open |
| Financing MVP V1.4 | Approved product scope; implementation deferred |
| Gate C / candidate authority | Gate C NOT PASS / EVIDENCE INCOMPLETE; no schema candidate selected |

**No production implementation, SQL/Drift schema change, manifest change, code generation, application wiring, Git staging, commit or push occurred in this review.**

---

**End of latest-source reconciliation update to Matrix Rev 6.**


## 14.8 Canonical GitHub branch cross-check — Project Rules and ADR registration (7 December 2026)

A read-only GitHub connector inspection was performed against repository `hossamshehata1989-pixel/wafferly`, branch `feature/drift-cutover`. The checks below are remote-branch evidence, not proof of the current local dirty worktree.

| Document | Remote branch result | Updated disposition |
|---|---|---|
| Root `Wafferly_Project_Rules.md` | Present; blob `de90bd65c5d000418d77e9a44f8b63b0c0a6949c`. Its Rule 26 says Supabase is an active implementation phase; Rule 27 says Supabase is cloud source of truth and Hive is local offline cache. | **LIVE DOCUMENTATION CONFLICT CONFIRMED.** It contradicts the owner's current Local-first direction and ADR-075's local-first clean cutover. Must be corrected through an owner-controlled documentation change before source-of-truth wiring or implementation relies on it. The fetched file also begins with pasted conversation/transcript material before the actual rules body; review its cleanliness when the controlled update is prepared. |
| `docs/implementation/Wafferly_Project_Rules_P0-01_REVIEW_CANDIDATE.md` | Not found on `feature/drift-cutover` (404). It exists in the supplied `docs(8).zip` only. | Review candidate only; not currently the registered canonical root Rules file. Do not silently replace the root file with it. |
| ADR-075 | Present; blob `d7a510b291379eabf60635e73c0ea0a728134fda`; header status `Accepted` (Gate D P0 amendment 2026-11-06). | Accepted canonical cutover policy. Clean Drift start under stated pre-release/no-external-user-data assumption; no general customer Hive importer; optional developer-only export/import; no dual-write or Hive fallback. |
| ADR-087 | Present; blob `f936ef89671e632950e883b571b1b665320f0235`; header says OWNER-APPROVED — CANONICAL ADR. The remote Architecture Decision Log contains its registration/reference. | Owner approval and remote registration are established. The ADR body still contains an outdated note saying the supplied repository snapshot identifies it as untracked; that note is stale relative to the fetched remote branch where the file exists. |
| ADR-088 | Present; blob `6cfbcb96513ca15a591e380a7d4aa89921456514`; header says OWNER-APPROVED — CANONICAL ADR. The remote Architecture Decision Log contains its registration/reference. | Owner approval and remote registration are established. Product Scope Baseline remains authoritative; this is scope approval, not technical implementation approval. |
| ADR-032 Account Lifecycle / Manage Addendum REV1 | Not found on `feature/drift-cutover` (404); present in `docs(8).zip`. | Owner direction confirmed in the source; final document approval and repository registration remain pending according to the addendum itself. Implementation is deferred until Hive-to-Drift migration is completed and stable. |
| `GENERIC_DEBT_CORE_CONTRACTS_V1.md` (D2) | Not found on `feature/drift-cutover` (404); present in `docs(8).zip` as a working proposal. | Not a canonical Accepted ADR on the remote branch. Its adapter-only/optional-routing wording must not override the later owner direction requiring Credit Cards to use shared Debt Engine / financial boundaries. Reconcile the proposal before using it as an implementation contract. |
| `docs/domains/commitments.md` | Present on `feature/drift-cutover`; blob `5bb63ff58e0bb02990c4363d9f7c59ae31194fee`; status APPROVED | Assigns Loan Payment / Installment Payment schedules to the central Commitments domain; these assignments are superseded by the later owner decision in favor of Financing ownership and require controlled reconciliation. |
| `ARCHITECTURE_FREEZE_SCHEDULED_MONEY_V4.md` | Present on `feature/drift-cutover` at `docs/ARCHITECTURE_FREEZE_SCHEDULED_MONEY_V4.md`; blob `100962f8231f714f6e18711eb45431a524920890`; status FROZEN. | Remote presence verified; no-second-ledger / expected-event-not-Transaction rules remain. Manage-only placement and central schedule ownership are superseded by the later owner decision; controlled reconciliation required. |

### Governance impact

1. The Local-first owner-intent question is **CLOSED**; the canonical root Project Rules content conflict is **OPEN and directly verified**.
2. ADR-075, ADR-087 and ADR-088 are present on the remote branch; the old generic statement that ADR-087/088 registration is unverified must be narrowed/corrected for this branch.
3. The review-candidate Rules file, ADR-032 Addendum REV1, and Generic Debt D2 working contract are present in the latest supplied docs archive but were not found at their supplied remote branch paths. Scheduled Money V4 is different: its exact remote path and blob were fetched successfully. These remote checks do not prove the user's current local tracked/untracked state; local status was not inspected.
4. No remote file was changed. Do not update root Rules or register other docs without separately scoped owner authorization.

**Updated matrix governance disposition:** source authority has been checked against the remote branch and latest user-supplied documentation. The Local-first rule conflict is documented and must be carried as a governance blocker before application wiring; it is not an unresolved owner-intent decision.


## 14.9 Scheduled Money V4 and source-domain ownership reconciliation — 7 December 2026

A direct remote fetch corrected the earlier branch-presence statement:

- `docs/ARCHITECTURE_FREEZE_SCHEDULED_MONEY_V4.md` exists on `feature/drift-cutover`, blob `100962f8231f714f6e18711eb45431a524920890`, with header status `FROZEN`.
- `docs/05-SCHEDULED-MONEY-CONTRACT_V2.md` also exists on the remote branch, blob `2d9bc20936a7891754d0913d931f917c963e5097`, and is labelled `Implementation Contract`.
- `docs/01-architecture/Scheduled Actions Architecture.md` exists on the remote branch and states that Scheduled Actions are derived, reproducible, immutable read models, and each source domain owns its business rules through domain-specific providers. This part aligns with the 2-Dec decision.
- `docs/domains/commitments.md` exists on the remote branch and is marked APPROVED, but it places Loan Payment / Installment Payment schedules inside the central Commitments domain. Those ownership assignments are superseded by the later owner decision and need controlled reconciliation.
- The legacy implementation snapshot contains a centralized Hive `Commitment` box and `ScheduleRule` / `ScheduleOccurrence` models, plus `CommitmentActionProvider`. The provider reads global `commitments` and `schedule_rules` boxes. `ScheduleOccurrence` identifies only `scheduleRuleId`, `dueDate` and status. The `Commitment` model holds generic type/amount/account references and scheduleRuleId, but does not persist Book, source-domain owner, source-domain record reference, or authorizing Principal. `ScheduleRule` likewise has no durable domain-owner or authorizing-Principal field in the inspected model.
- `ScheduledExecutionJournal` is a durable orchestration/recovery journal in the legacy architecture, not financial truth. Its inspected fields include occurrenceId, idempotencyKey, state and transactionIds, but not Book / source-domain / authorizing-Principal identity.
- D2 Restored's `schedule_occurrence_keys` table provides `(book_id, occurrence_id)` identity and uniqueness by `(book_id, schedule_rule_id, canonical_slot_key)`, plus timezone. It does not itself persist source-domain schedule ownership, occurrence lifecycle, authorized Principal/version, execution journal state or transaction linkage.

### Owner decision reconciliation

The owner's 2026-12-02 decision governs: Scheduled Money is a unified derived view, shown as a main Dashboard section and contextually inside relevant Manage sub-screens using the same shared projection source. Source financial domains own their financial rules, schedules, occurrences and execution lifecycle. Scheduled Money is presentation/projection, not a source of financial truth.

Therefore, the following parts of the earlier V4 / generic contract need controlled reconciliation:

1. Navigation: Manage-only placement must be extended to the approved Dashboard + contextual Manage presentation.
2. Older ownership text: `docs/domains/commitments.md` places Loan Payment and Installment Payment schedules in Commitments; those two source-domain assignments must move to Financing ownership.
3. Domain ownership: a central Scheduled Money domain must not become owner of loan installments, card statements/due dates, financing schedules, investment contribution plans, goal contribution schedules, rental obligations, or other source-domain events. Generic timing/evaluation code may be reusable infrastructure only.
4. Commitments: generic commitment representation may remain for general recurring bills/subscriptions/rent/salary where that is the owning source domain, but it must not replace the native domain records/lifecycles of financing, credit cards, investments, goals, rentals or ROSCA.
5. Projection: Scheduled Money / Financial Action Center items remain derived read models built from domain-owned source records. They are not independently persisted financial obligations or a second execution owner.
6. Execution: providers discover domain-owned eligible events; the relevant source-domain executor/policy owns the command meaning; actual financial effects pass through FinancialOperationEngine and the shared UnitOfWork. A displayed action or expected occurrence is not a Transaction.

### Source-domain schedule ownership map required for the matrix

The following ownership map is the required interpretation for the later persistence design. Shared recurrence/evaluation code may be reusable infrastructure; it must not take over each source domain's financial meaning or lifecycle.

| Scheduled source | Owner of source meaning / schedule / occurrence lifecycle | Shared presentation / infrastructure role | Financial execution boundary |
|---|---|---|---|
| Bills, subscriptions, salary and other genuinely generic recurring events | The owning Commitment / recurring-event record for that event type | Provider contributes a derived action to the unified Scheduled Money projection | Owning policy plus FinancialOperationEngine; expected item itself posts nothing |
| Loan / property-financing installments | Financing contract / financing domain | Shared schedule evaluator may calculate due dates; projection reads Financing-owned obligations | Financing policy → common debt/FOE/UnitOfWork; no separate installment posting ledger |
| Credit-card statement cycle / due payment | Credit Card specialist module | Shared timing primitives may be reused; statement amount, minimum due, grace period and card cycle remain card-owned | Credit Card specialist validation through common Debt Core → FOE / one Account and Ledger |
| Goal contribution schedule | Goal / Planning domain | Shared recurrence/evaluation and projected action display | Goal/Planning operation through approved shared financial execution; allocation is not cash |
| Investment contribution / buy / sell schedule | Investment domain / relevant investment plan | Shared timing/evaluation only; asset and trade semantics remain investment-owned | Investment specialist policy → FOE; only actual execution changes financial position |
| Rental / lease payments and collections | Rental / lease domain | Shared due-date evaluation and cross-domain projection | Rental/lease policy → FOE for actual receipts/expenses; receivable/projection not cash |
| Saving Circle / ROSCA contributions and payout | ROSCA / Saving Circle domain | Shared timing/display only | Liability is recognized only after actual receipt; a scheduled payout is not debt or cash |
| Other future source-domain events | The domain that owns the underlying contract, obligation or instruction | A common projection adapter/provider may expose it without taking ownership | Source domain authorizes execution; FOE remains sole financial writer |

This map is a persistence ownership requirement, not a final table design. Each persisted schedule/instruction/occurrence must have a traceable source-domain record and Book scope; the authorizing Principal/version required by the approved Gate D2-A policy must be preserved before scheduled financial writes are enabled.

### Scheduled initiator and identity constraints

The approved Gate D2-A Scheduled/System Initiator Decision (7-Nov-2026) additionally requires:

- for a schedule derived from a human-authorized instruction, the authorizing Principal of the applicable immutable/versioned schedule-rule terms is the `initiated_by_principal_id`; the background scheduler is not a Principal;
- durable schedule-rule/instruction authorization provenance must exist before scheduled Drift writes are enabled;
- the same Principal must reach the Transaction and Idempotency Receipt;
- `actor_member_id` remains a separate, explicitly selected Member Actor and must not be a Principal fallback;
- an autonomous operation without a human-authorized instruction is not supported by the current D2 schema and requires a separately approved typed System Actor model;
- legacy schedule-rule remapping to Book Owner is not recovered fact and requires a separate explicit migration-policy approval even for a single-user personal Book.

This must also reconcile with the D-13 operation identity `(book_id, operation_namespace, operation_id)`. The legacy key `scheduled-commitment:<occurrenceId>` cannot be assumed to satisfy the full Book-scoped operation identity and provenance contract without an explicit mapping and proof.

### Updated status

| Item | Status |
|---|---|
| Scheduled Money V4 / Contract V2 / Commitments Domain docs remote presence | VERIFIED — all three remote files exist; V4 FROZEN, Commitments domain APPROVED |
| Older Scheduled Money V4 / Commitments ownership rules full alignment with later owner decision | NOT ALIGNED / controlled reconciliation required |
| Scheduled Money presentation (Dashboard + Manage) | OWNER DECISION CONFIRMED; V4 Manage-only navigation is superseded |
| Source-domain ownership of schedules / occurrences / execution | OWNER DECISION CONFIRMED; centralized legacy ownership is a persistence/design gap |
| Legacy Hive scheduled entities | SOURCE PRESENT; lacks explicit Book/source-domain/authorized-Principal provenance in inspected model |
| D2 Restored scheduled persistence | Partial occurrence-key infrastructure only; full source-owned records/lifecycle not established |
| Scheduled Drift writes | BLOCKED until authorizing Principal/version and shared operation identity requirements are satisfied |

**Matrix disposition:** do not state that Scheduled Money V4 fully aligns with the latest owner decision. Preserve its compatible no-second-ledger and expected-versus-executed rules, but reconcile its navigation, source ownership and persistence boundaries before using it as a final implementation contract.

**No source, code, DDL, schema, repository or Git state was modified.**


## 14.10 Project Rules review-candidate forensic inspection and continuity-source reconciliation — 7 December 2026

A direct inspection of `docs/implementation/Wafferly_Project_Rules_P0-01_REVIEW_CANDIDATE.md` inside the owner-supplied `docs(8).zip` narrows the prior governance finding and shows that the candidate is **not ready for wholesale replacement of the root Rules file**.

### 14.10.1 Root Rules and candidate both contain transcript contamination

- The remote root `Wafferly_Project_Rules.md` exists on `feature/drift-cutover` (blob `de90bd65c5d000418d77e9a44f8b63b0c0a6949c`) and begins with pasted conversation/transcript material before the actual `Wafferly Project Rules` body.
- The supplied P0-01 review candidate also begins with a pasted conversation/transcript block. Its actual rules body begins at line 155 of the archive entry.
- Both inspected bodies enumerate Rules 1–70. The transcript embedded before the candidate says “66 Rules”, which does not match its actual 70-rule body. Rules 67–70 are present as approved debt/account workflow rules; they must not be dropped because of the stale transcript statement.

### 14.10.2 The candidate fixes Rules 26/27 but still contains a scope contradiction

The P0-01 candidate's Rules 26/27 are marked `[APPROVED]` and align with the owner-confirmed direction:
- Supabase is an optional future cloud synchronization capability, not the current authoritative local financial store.
- Drift/SQLite becomes the sole authoritative local store after the approved cutover; Supabase is a non-competing future cloud target.
- Cloud sync must be post-commit, recoverable and not required for local operation; no Hive/Drift dual-write or silent Hive fallback after cutover.

However, the same candidate's Rule 53 still lists **“Supabase cloud persistence”** and “RLS and cloud security controls” under **Current / Pre-Launch Scope**. The remote root Rule 53 has the same pre-launch listing. This is inconsistent with the owner's clarification that the current architecture is Local-first and Supabase is a possible future transition, and it is not cured merely by updating Rules 26/27.

The approved Product Scope Baseline V1/V2 does not itself name Supabase as a present pre-launch implementation requirement. Therefore the safe alignment is to preserve future Supabase capability as a possible future phase, while removing any implication that cloud persistence/RLS must be delivered as part of the initial local-first Hive-to-Drift cutover. Do not silently classify it as excluded forever; the future stage requires its own design and owner-approved sequencing.

### 14.10.3 Correct Project Rules remediation

Do not replace the root file with the candidate wholesale. A controlled canonical cleanup must:
1. Compare the actual Rules 1–70 bodies, not the pasted transcript preambles or embedded chat statements.
2. Preserve all substantive current rules, including Rules 67–70, unless a documented conflict/change-control decision says otherwise.
3. Align Rule 26 and Rule 27 to Local-first now / possible future Supabase transition.
4. Reconcile Rule 53 so Supabase cloud persistence and RLS are not presented as mandatory initial pre-launch cutover deliverables; preserve their possible future scope subject to separate design/approval.
5. Review Rules 37–46, 59–66 and all cross-references for internal consistency with that timing and the approved ADR-075 clean-start boundary.
6. Remove pasted conversation/transcript material from the final canonical rules document without deleting actual rules or referenced scope decisions.
7. Preserve a source-to-source diff and owner approval record before replacing the remote root file.

This remains a documentation-governance task. No root Rules file, candidate, ADR, code, or Git branch was modified.

### 14.10.4 Longer duplicate continuity register — unique evidence must be carried forward

`docs(8).zip` contains two files with the same Patch 2A Continuity & Results Register identity:
- `docs/implementation/WAFFERLY_PATCH_2A_CONTINUITY_AND_RESULTS_REGISTER_2026-12-06.md` — 496 lines / 45,495 bytes.
- `docs/WAFFERLY_PATCH_2A_CONTINUITY_AND_RESULTS_REGISTER_2026-12-06.md` — 763 lines / 70,948 bytes.

The longer root copy has unique §§15–18 not present in the implementation-folder copy. Those sections include owner-supplied local worktree state from 6-Dec, staged/unstaged/untracked classifications, local fingerprints, a continued capability-to-persistence review, Financing V1.4 invariants, mandatory Credit Card Generic Debt Core consumption, Scheduled Money / Principal provenance constraints, and an older continuation prompt. These are evidence-bearing historical sections, not a reason to keep two parallel current masters.

Carry their still-relevant evidence into the one final closeout/continuity record. Treat their local worktree state and fingerprints as **owner-supplied historical evidence from 6-Dec**, not fresh current state. In particular, the old missing-standalone-Restored-file finding is superseded by the subsequent B7 recovery and owner-confirmed local placement; the Architecture Decision Log raw-hash concern is superseded by the later owner output showing `HEAD = Index = CleanFiltered = 0cd7f40b55a6088adf2ac36948a8c2f3efc316f8` and blank path status (the raw-hash difference was not conclusively attributed to a line-ending cause).

Do not delete or overwrite either duplicate until the final record has absorbed the unique material and its provenance. The final handling list should leave one authoritative continuity/closeout record, archive or remove the duplicate only after owner approval, and preserve the original source archives outside the active project if required for audit.

### 14.10.5 Updated governance statuses

| Item | Status |
|---|---|
| Root Project Rules Rule 26/27 | CONFLICT VERIFIED on remote branch |
| Project Rules P0-01 review candidate Rule 26/27 | ALIGNED in content, but candidate is not canonical and is transcript-contaminated |
| Project Rules Rule 53 | CONFLICT REMAINS in both root and candidate: Supabase cloud persistence/RLS listed as pre-launch |
| Rules candidate as wholesale replacement | NOT SAFE; actual-body comparison, Rule 53 scope correction and clean canonical rewrite required |
| Duplicate continuity source files | VERIFIED in latest docs archive; one copy contains unique §§15–18 |
| Owner-supplied worktree state | HISTORICAL 6-Dec evidence; not refreshed |
| Architecture Decision Log identity | Later owner output: HEAD=Index=CleanFiltered; blank path status; raw normalization cause not proven |

**Matrix disposition:** canonical Project Rules alignment requires a broader, controlled Rule 26/27/53 and transcript-cleanup review; the supplied P0-01 candidate cannot simply replace the root file. Continuity deduplication must preserve the longer copy's unique evidence before final cleanup.

**No repository or Git changes occurred.**

## 14.11 Scheduled source-domain persistence ownership — concrete record inventory (7 December 2026)

The matrix's previous owner map is now expanded from ownership labels into the minimum persisted concepts that later design must preserve. This is still a logical persistence mapping, not final table names, SQL, Drift classes or DDL.

| Source domain | Minimum source-owned persisted concepts | Required Book / source / authorization trace | Derived Scheduled Money role | Financial execution boundary |
|---|---|---|---|---|
| Generic commitments (only genuinely generic Bills, Subscriptions, Salary and similar events) | Commitment/recurring instruction; recurrence terms/version; concrete due occurrence; source-owned lifecycle and retry/result state | Book scope; stable instruction/occurrence identity; authorizing Principal on the applicable immutable instruction version; preserve exact source record and authorization history | Provider projects eligible future/due items; central view owns no underlying obligation | Owning Commitment policy → FinancialOperationEngine → shared UnitOfWork/Transaction/Ledger for actual movement |
| Financing / loans / property financing | Financing contract/plan; stable installment schedule; installment identity and original due date; evidenced obligation amounts/components; historical settlement provenance and per-operation allocations | Book and contract links; each installment traceable to its Financing contract/version; schedule authorization Principal/version retained; operation/receipt linkage for actual settlements | Provider projects due/overdue installment read models; it does not own the schedule or classify the debt | Financing policy and Generic Debt Core as applicable → FOE/shared UoW; Fees → Interest → Principal only where approved scope/contracts support component allocation; no duplicate Payment/ledger |
| Credit Cards | Canonical card Account/profile; statements/cycles; statement balance/minimum/due date; eligible purchase/installment conversion references; card-specific payment and settlement lifecycle | Same canonical Account/profile and Book; card rule/statement version and authorized Principal context where scheduled payment instruction is human-authorized; no parallel card profile or balance | Provider projects card-statement payment actions using card-owned amount/due/cycle rules | Credit Card specialist adapter is a required Generic Debt Core consumer for debt-affecting commands; preserve card policy, then common FOE/shared UoW and one Ledger |
| Goals / Planning | Goal contribution instruction/schedule; occurrence/eligibility state; associated allocation/reservation state kept distinct from actual funding Transaction | Book and Goal identity; authorization Principal/version on executable scheduled instructions; exact linkage to Goal and any Allocation; Actor separate | Provider projects eligible goal-contribution actions; allocations remain planning reservation state, not cash | Goal/Planning policy → authorized FOE operation for actual transfer/contribution; allocation alone does not post cash |
| Investments | Typed investment plan/instruction where V1 supports a recurring purchase/contribution; effective instruction version; due occurrence and execution state; linked holding/trade/settlement records after execution | Book and typed asset/holding/plan references; human authorizing Principal/version; transaction/receipt linkage; maintain trade-date vs settlement-date semantics | Provider projects eligible investment actions, but never creates an order, holding, price or financial effect by projection alone | Investment specialist policy → common FOE/shared UoW; actual executed buy/sell/fees only; valuation/NAV updates are non-posting |
| Rental / Real Estate | Lease contract/version; rent schedule and due occurrences; receivable/collection state; amendment/effective-date history; actual receipt/expense linkage | Book, property/unit and lease identity; source record/version; authorizing Principal where executable schedule is human-authorized; maintain due/paid/arrears/partial collection distinctions | Provider projects rent due/collection actions; it does not own lease policy or receivables | Rental policy → FOE for actual receipts/expenses; receivable/projection is not cash |
| ROSCA / Saving Circle | Circle and participation; contribution schedule/occurrences; payout order and receipt state; liability activation provenance | Book and circle/participation identity; source-owned instruction/version and Principal provenance; preserve actual receipt source evidence | Provider projects contribution/payout reminders; expected payout is not a liability | Liability recognition only after actual receipt and approved operation; actual effects through FOE/shared Ledger |

### Cross-domain invariants for all executable scheduled instructions

1. The persisted schedule/instruction version must retain `authorized_by_principal_id` (or an explicitly approved equivalent) and preserve historical authorization when terms change. A mutable `updated_by` field is not enough.
2. Each occurrence must trace to the exact source-owned instruction/version and its Book; a shared projection record cannot become the source of obligation or execution lifecycle.
3. For human-authorized scheduled operations, the applicable Principal passes unchanged to `FinancialOperationEngine` and is stored consistently in the resulting Transaction and Idempotency Receipt.
4. `actor_member_id` remains an optional, separately selected Book-scoped Member Actor; it must never be used as a Principal fallback.
5. Autonomous system-originated financial events are not supported by the current D2 policy. Do not fabricate a Principal or use `books.owner_principal_id`; any future System Actor model requires separate approval.
6. One recurrence slot has stable occurrence identity. The logical financial operation still uses D-13 `(book_id, operation_namespace, operation_id)`; legacy `scheduled-commitment:<occurrenceId>` cannot be assumed equivalent.
7. The source domain owns occurrence status, eligibility, retries, settlement/received lifecycle and recovery contract. Shared timing/evaluation code may calculate generic temporal labels, but it cannot own the domain's policy or schedule terms.
8. A reusable action provider emits a derived read model only. A Scheduled Money/Financial Action Center display must not persist a duplicate obligation, execute, or become a financial truth owner.

### Document reconciliation required

- The approved `Scheduled Actions Architecture` already uses per-domain providers and domain-owned business rules. Its examples currently enumerate Commitment, Goal, Budget and Investment providers; Financing, Credit Card, Rental and ROSCA provider ownership still need to be explicitly represented in the later domain provider inventory where those V1 workflows require scheduled actions.
- The generic `Schedule Evaluator` may own shared date arithmetic / temporal evaluation only when fed the source-domain instruction and its policy. Any reading that it centrally owns financial recurrence terms, due-date policies or lifecycle is superseded by the 2-Dec owner decision.
- `ARCHITECTURE_FREEZE_SCHEDULED_MONEY_V4` remains FROZEN but its Manage-only navigation / central Commitment-ScheduleRule-Occurrence ownership require controlled reconciliation.
- `docs/domains/commitments.md` remains APPROVED remotely, but its statements that loan and installment payment schedules “belong here” are superseded by Financing source ownership.
- `05-SCHEDULED-MONEY-CONTRACT_V2` remains a useful execution/atomicity/idempotency contract. Its lifecycle, atomic execution and transaction-linkage requirements should be preserved where compatible; it must be extended/reconciled to carry source-domain ownership and Principal/version provenance.

**Disposition:** the conceptual source-domain and provenance mapping is now specified. The existing Hive/D2 artifacts still do not demonstrate conformance; that is an explicit persistence/schema gap to carry into candidate authority and later Gate C. No DDL or implementation is implied.

## 15. Final Owner Closeout Reconciliation — 7 December 2026

The Project Owner approved Patch 2A closeout at the documentation/evidence boundary on 7 December 2026. This section supersedes earlier "next action" and "open governance" dispositions in the historical review sections above where those items are explicitly closed below. It does not pass any runtime gate or select a schema candidate.

| Governance item | Final disposition |
|---|---|
| Project Rules Local-first / Supabase wording | CLOSED for documentation alignment. The canonical root Rules file is cleaned and aligned: Drift/SQLite is the local authority after cutover; Supabase is possible future cloud scope only; Rule 53 no longer makes cloud persistence/RLS a pre-launch cutover requirement. |
| ADR-032 Addendum REV1 | CLOSED for owner approval/registration. Registered as a non-numbered ADR-032 Addendum reference; implementation remains deferred until the Hive-to-Drift cutover is complete and stable. |
| Generic Debt Core / Credit Card | CLOSED for design-document alignment. D1 v1.1, D2 v1.1, D5 v1.1 and the D0 owner-direction addendum require mandatory Generic Debt Core ingress for all six Debt types, including debt-affecting Credit Card commands. Specialist card guards, semantics and FinancialOperation types remain. Code integration remains NOT IMPLEMENTED / deferred by the migration gates. |
| Scheduled Money V4 / Contract V2 | CLOSED for presentation/source-ownership alignment. Dashboard main section and contextual Manage access share one projection source. Source domains own their instructions, schedules, occurrences, eligibility, execution and recovery lifecycle. |
| P0-09 / D-13 | CLOSED for authority reconciliation, with a source-availability limitation. P0-09 approval is corroborated by subsequent 23-Nov project records; the original P0-09 file and direct approval transcript were not present in the inspected current branch/archive, so no reconstructed replacement is claimed. D-13 / P0-10A.1 §8 remains controlling for fingerprint semantics. |
| Duplicate continuity registers | CLOSED for active-document governance. The Git closeout set uses one final matrix and one closeout record; the two 6-Dec source copies (one at the docs root and one under docs/implementation) are historical snapshot duplicates. The longer copy's unique sections 15–18 have been carried into this matrix; both originals are archive-only and must not be maintained as competing live registers. |

### 15.1 Remaining technical work is deliberately outside Patch 2A

- No schema candidate is selected or promoted.
- Gate C remains NOT PASS / EVIDENCE INCOMPLETE; no fresh target 2.31.0 run or full Wafferly D2 evolution proof was established.
- Gate A and Gate B remain OPEN.
- The combined application Hive + Drift generator/dependency graph remains unproven.
- The 2.31.0 synthetic V1→V2 migration probe is preliminary mechanism evidence only.
- D2-C0, D2-C1, D2-D, D5, production financial writes and full cutover remain subsequent gated work.

### 15.2 Final Patch 2A disposition

**OWNER-APPROVED FOR DOCUMENTATION / EVIDENCE CLOSEOUT — 7 DECEMBER 2026.**

The next separate owner decision is Schema Candidate Authority. Patch 2B / Gate C does not begin automatically from this closeout.


## 16. Subsequent authority update — 2026-12-10

The statement in §6 that the supplied Project Rules described Supabase as the cloud source of truth was based on the historical 2026-11-29 snapshot used when this Addendum was drafted. It is **superseded as a current-authority statement** by the canonical root `Wafferly_Project_Rules.md` updated on 2026-12-07.

The current canonical Rules on this branch explicitly establish:
- Hive is the legacy/current local store only until the approved cutover.
- Drift/SQLite is the sole authoritative local persistence layer after the approved cutover.
- Supabase is a possible future cloud/synchronization capability only, requiring a separate decision and never becoming a competing local financial source of truth.

Rules 26, 27, 37, 53 and 66 carry this aligned direction. The Local-first/Supabase authority conflict is therefore **RESOLVED at the canonical Rules level**. The older §6 wording remains as a historical snapshot finding, not an open architecture decision.

This clarification does not select a Schema V1 candidate, close Gate C, authorize DDL or production wiring, or alter the approved schema-evolution requirements in this Addendum.
