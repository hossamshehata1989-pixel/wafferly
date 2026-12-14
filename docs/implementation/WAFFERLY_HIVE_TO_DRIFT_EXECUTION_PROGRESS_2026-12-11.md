# Wafferly — Hive-to-Drift Execution Progress Register

**Date opened:** 11 December 2026  
**Plan status:** OWNER-APPROVED — Version 2  
**Implementation status:** NOT STARTED  
**Owner:** Hossam Shehata  
**Repository:** hossamshehata1989-pixel/wafferly  
**Governance branch:** docs/hive-to-drift-execution-v2-20261211 (merged)  
**Current Phase 1 branch:** `phase1/prime86-derived-successor-20261214` (PR #9)  
**Base branch:** feature/drift-cutover  
**Base commit:** deefcbb3abea9aac792955c55dc28fd3463757f8 (PR #5, PR #6 and PR #7 merged)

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
| Schema V1 | No production Schema V1 approved; exact candidate accepted as Phase 2 baseline only under conditional OD-02 |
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
| 1 | Schema V1 decision | PHASE 1 CLOSEOUT COMPLETE — OD-02 OWNER-ACCEPTED WITH CONDITIONS (14 DEC 2026) | Exact successor candidate accepted as the Schema baseline for Phase 2 only. Candidate identity is corrected to the raw/canonical SHA-256 pair below and Git blob `f80e67a7`. Eight NEEDS TEST triggers must pass before their associated domains are enabled; D-13 namespace allow-list is an Engine requirement for Phase 3. This acceptance closes no Gate and authorizes no cutover or Hive removal. OD-06, OD-07 and TC-01 remain pre-V1-release blockers. | PR #9 / OD-02 packet and owner decision recorded in progress register |
| 2 | Drift app integration alongside Hive | AUTHORIZED TO BEGIN — OD-02 CONDITIONAL BASELINE | Use the accepted candidate as the Phase 2 Schema baseline only. Keep Hive as the current app store and alongside Drift during integration; no cutover/removal. Any later Schema addition must be a numbered migration under ADR-087. File-backed open/close/reopen, Android runtime and regression evidence remain required. | OD-02 owner acceptance 14 Dec 2026; PR #9 baseline |
| 3 | Drift UnitOfWork and idempotency | BLOCKED BY PHASE 2 | Gate A Atomicity and Gate B Durable Idempotency have separate acceptance results on the same real Drift UnitOfWork; failure injection; deferred-FK commit failure; Created/Replay/Conflict; D-13 result-link completeness; restart; same-key concurrency; money precision and journal-shape tests. | Pending |
| 4 | Manual Expense walking skeleton | BLOCKED BY PHASE 3 | Real mobile flow: screen → FinancialOperationEngine → Drift repositories → Transaction + Journal + Ledger Entries + Receipt + Result in one SQLite transaction; process restart; correct balance; no duplicate on repeated save. Opening Balance remains a separate operation. | Pending |
| 5 | Domain migration | BLOCKED BY PHASE 4 | Inventory all actual Hive reads/writes; Voice in the Expense path first; then Income/Transfer; SMS after A/B; Commitments/Scheduling before Debt; Investment Core V4; Planning and remaining in-scope domains; zero Hive access for each completed domain; contracts and lifecycle tests green. | Pending |
| 6 | Pre-launch acceptance and Hive removal | BLOCKED BY PHASE 5 | Migration path from V1 through every intermediate version to the final release schema; fresh-vs-upgraded equivalence; injected migration failure/recovery; complete Android Backup/Restore over entities, IDs and relationships; all V1 engine financial tests; no active Hive path; clean Android install. | Pending |

## Current active work

**Phase:** 1 — Schema V1 decision  
**Status:** IN PROGRESS — The exact Prime-86-derived successor has target-toolchain codegen + Fresh Create PASS, Tracking Start 12/12 PASS, and First-Slice Manual Expense + Liability Opening probe 20/20 PASS on Drift 2.31.0 / drift_dev 2.31.0 / sqlite3 2.9.4; reported runtime is Windows `NativeDatabase.memory`, SQLite 3.43.2, with `dart analyze` clean and exit code 0 (probe-only commit `c51a31c`). The 54-trigger classification and logical product-domain placement appendix are complete; the separate OD-02 one-page decision brief is prepared and awaits explicit Owner decision. The behavioral probe uses SQL executed through Drift, not FinancialOperationEngine or the production DriftFinancialUnitOfWork. First Slice remains limited to Principal/Book/Member bootstrap, Account/Category/Expense, Opening Balance and shared records needed by that slice. Full Hive read/write inventory and detailed domain persistence design belong at the start of Phase 5. OD-06, OD-07 and TC-01 remain pre-V1-release blockers, not Phase 1 exit blockers. Gate A/B remain OPEN; Gate C remains PARTIALLY VALIDATED / EVIDENCE INCOMPLETE. No Schema V1 candidate is approved or promoted; Hive remains the current app store. 
**Phase 0 remains non-blocking** and must not delay Phase 1.



### Phase 1 — Prime-86-derived Tracking Start successor (14 December 2026)

**Branch:** `phase1/prime86-derived-successor-20261214`  
**Base:** merged PR #8, `1084755949dfe7a3aaa29a6183fea434e18c3372`  
**Candidate:** `tools/drift_231_probe/lib/schema_v4_prime86_successor.drift`  
**Prime 86 parent Drift SHA-256:** `5dfd7d5a10995e809229adca48e3117f495c4d964a17192b530fd84f6dd31237`  
**Prime 86 parent SQL SHA-256:** `fc93de69436bebb5219aa05ce463bd32ad0615fde5c59f14c272c214d5319b0b`  
**Verified candidate source fingerprints:** raw SHA-256 `d0187fee2e703bba610f506638d37f25a40cb1c33c3b3b4b16a01ac9efac7899`; canonical SHA-256 `0eec1a2da110a6ad9c4688fc8a6b13f05e39680f2049efa9669ee226aeb56b94`; Git blob SHA-1 `f80e67a7537ecff45ab0af1f36bb610f0c0e7179`. Raw is SHA-256 over the committed UTF-8 bytes (LF line endings, one final LF); canonical normalizes CRLF/CR to LF and removes terminal LF characters before hashing.  
**Previous `24a38060…` provenance correction:** this value first appears in the Progress Register in commit `9634f8d1efacd3bd1776ce1fd7ad647f0777b818` (14 Dec 2026 18:16:35 UTC), described there as a “LF-normalized work artifact” whose repository content was committed separately. No retained artifact or hash command output substantiates that value. It does not match the committed blob at `f80e67a7`, nor the prior committed candidate blob `68fba2f36fe6e6a240b30c3a7af103566e62937b` at parent commit `8b2d0033480c47fe8561c26a8ffac920d00c46b9`. Its underlying source cannot now be established; it was an unverified local-artifact assertion and is withdrawn, not a valid fingerprint of the PR candidate.  
**Candidate SHA-256 fingerprints (verified from GitHub blob bytes):** raw SHA-256 `d0187fee2e703bba610f506638d37f25a40cb1c33c3b3b4b16a01ac9efac7899`; canonical SHA-256 `0eec1a2da110a6ad9c4688fc8a6b13f05e39680f2049efa9669ee226aeb56b94`. GitHub blob SHA-1 `f80e67a7537ecff45ab0af1f36bb610f0c0e7179`; the blob contains LF line endings and one final LF. Canonical calculation: UTF-8 bytes, CRLF/CR normalized to LF, then terminal LF characters removed.  

**Candidate content:**
- Prime 86 19-table / 16-index / 50-trigger / 1-view source carried forward as the starting point; one `tracking_starts` table and its supporting unique index / guards are added. Current candidate inventory: 20 tables, 18 indexes, 54 triggers, 1 view.
- `tracking_starts` stores the categorical opening state and provenance only; it has no numeric amount or balance column. Exactly one row per user Account is enforced by its composite primary key, and a deferred reverse FK from Account means an Account cannot commit without Tracking Start.
- A positive-confirmed state carries a logical reference to the Opening Balance financial D-13 result, not a Tracking Start receipt. Zero-confirmed and not-entered states carry no operation reference and create no financial Receipt or financial rows.
- The link is enforced in both directions: a positive Tracking Start cannot commit without its matching posted Opening Balance D-13 result, and an Opening Balance D-13 result cannot be inserted unless it matches that Account's positive Tracking Start and Opening Balance detail.
- Account creation is outside D-13 and has no financial Receipt. The stable Account ID / reuse-on-retry and Application Service outer SQLite transaction are OD-05 owner requirements; exact deterministic operation_id derivation and Engine external-transaction participation remain application/technical contracts, not claimed as implemented by DDL.

**SQL-mirror validation — PASS, limited scope:** executed Fresh Create and invariant tests with Python's SQLite `3.46.1`: foreign_keys=ON; `foreign_key_check` clean; seed counts currencies=6 / chart_accounts=7; inventory 20 tables / 18 indexes / 54 triggers / 1 view; Account-without-TrackingStart commit rejected; duplicate Tracking Start rejected; Temporary Debt Account requires Tracking Start; zero/not-entered states have no financial link; positive state maps to same-Account posted Opening Balance D-13 result; cross-Account link rejected; orphan Opening Balance D-13 result rejected; positive Tracking Start without D-13 result fails commit; Account creation creates no financial Receipt.

**Target Drift 2.31.0 validation — PASS (reported local run; Windows / in-memory):**
- Pinned package graph: drift 2.31.0, drift_dev 2.31.0, sqlite3 2.9.4, build_runner 2.15.1; code generation completed.
- NativeDatabase.memory runtime reported sqlite_version() = 3.43.2; dart analyze reported No issues found.
- Commit `c51a31c1a26e2690c22b1caca3f2f6be37a9c4f0` changes only `tools/drift_231_probe/bin/run_prime86_successor_probe.dart`; the earlier 12 Tracking Start scenarios remain and the runner now reports **20/20 PASS**. The eight added First-Slice cases are: (13) Manual Expense with a user Category; (14) Manual Expense with explicitly assigned system Uncategorized Category; (15a) Receipt-first success; (15b) Transaction without Receipt rejected at INSERT; (16) Expense from investments/investment Account rejected; (17a) Manual Expense D-13 result ordinal 1; (17b) first D-13 result with ordinal 2 rejected; and (18) Liability Opening Balance with Debit Opening Balance Equity / Credit Liability. `dart analyze` is clean and the local process exit code is 0. The candidate `.drift` source and all 54 triggers were not changed by this commit. The Expense helper now uses `operation_namespace='expense'` (not `manual_expense`), matching D-13. The Owner reports an independent Claude review on GitHub found the result consistent; this is recorded as a supplied review report, not a separate formal PR review state.
- Negative scenarios assert the relevant SQLite extended result code and message, plus unchanged row counts / clean FK state after rollback. Deferred FK scenarios complete the transaction body and observe failure at COMMIT. SQL statements are issued through Drift; the underlying native handle is used only to inspect autocommit state after rollback.

**Evidence boundaries (not claimed):** (1) The scenarios use direct SQL through Drift, not FinancialOperationEngine or a production `DriftFinancialUnitOfWork`; they prove the tested candidate constraints/triggers, not the application write path or shared-transaction boundary. (2) Runtime evidence is Windows + `NativeDatabase.memory` only; file-backed persistence/reopen and Android runtime remain untested. (3) The Uncategorized Category is explicitly seeded/assigned by the probe; the schema does not automatically provision or assign it. (4) The 20 scenarios are not a full behavioral test of all 54 triggers; see the exact-source classification below, including the eight `NEEDS TEST` entries. This does not close Gate A, Gate B or Gate C, and does not prove app integration or schema migration.

### Exact successor trigger classification — completed 14 December 2026 (one-day pass)

**Frozen source:** `tools/drift_231_probe/lib/schema_v4_prime86_successor.drift`  
**Candidate source fingerprints:** raw SHA-256 `d0187fee2e703bba610f506638d37f25a40cb1c33c3b3b4b16a01ac9efac7899`; canonical SHA-256 `0eec1a2da110a6ad9c4688fc8a6b13f05e39680f2049efa9669ee226aeb56b94`. Both recomputed from GitHub blob `f80e67a7537ecff45ab0af1f36bb610f0c0e7179`. Canonical method: UTF-8, line endings normalized to LF, terminal LF characters removed.  
**Inventory checked:** 54 trigger declarations. Each trigger receives exactly one classification below.

**Classification result:** 46 `KEEP IN DATABASE`; 8 `NEEDS TEST`; 0 `MOVE TO ENGINE`; 0 `SIMPLIFY`. No trigger was deleted, altered, weakened, renamed or moved. No Schema/SQL/generated file was changed. The two zero categories are deliberate: every current trigger enforces a persisted identity, referential, ledger, posting, idempotency, provenance or immutability condition; moving those protections wholesale to the Engine would remove the database's final integrity boundary. No redundancy has yet been proven safe to simplify. The Engine remains responsible for command orchestration and pre-write domain validation; it does not make persistent integrity guards redundant.

| # | Trigger | Classification | Reason / probe evidence |
|---:|---|---|---|
| 1 | `currencies_identity_scale_immutable` | **KEEP IN DATABASE** | Currency code and minor-unit scale define the interpretation of persisted amounts and must remain immutable; no direct scenario. |
| 2 | `principal_id_immutable` | **KEEP IN DATABASE** | Principal identity is a durable referenced key; no direct scenario. |
| 3 | `book_id_immutable` | **KEEP IN DATABASE** | Book identity anchors all Book-scoped records and must not be rewritten; no direct scenario. |
| 4 | `category_system_identity_protection` | **KEEP IN DATABASE** | Protects the per-Book system Uncategorized identity and active state; scenario 14 explicitly assigns the category but does not attempt a protected update. |
| 5 | `category_system_no_delete` | **KEEP IN DATABASE** | Prevents deletion of the protected system Uncategorized row; scenario 14 uses it explicitly but does not test deletion. |
| 6 | `chart_account_no_update` | **KEEP IN DATABASE** | Shared Chart Account definitions determine accounting class/normal side and are durable reference data; no direct scenario. |
| 7 | `chart_account_no_delete` | **KEEP IN DATABASE** | Shared Chart Account definitions must not disappear under posted Ledger mappings; no direct scenario. |
| 8 | `ledger_account_mapping_nature_insert` | **KEEP IN DATABASE** | Validates the Ledger Account ↔ Asset/Liability Chart Account class at insertion; scenarios 13/14/18 create matching mappings, but no mismatched-class rejection case. |
| 9 | `account_ledger_currency_insert` | **KEEP IN DATABASE** | Enforces same-Book Ledger mapping and Account currency consistency; positive Account paths in scenarios 13/14/18. |
| 10 | `account_ledger_currency_update` | **KEEP IN DATABASE** | Prevents later Account currency/Ledger mapping drift; no direct update scenario. |
| 11 | `account_classification_immutable_after_post` | **KEEP IN DATABASE** | Protects posted Account classification and currency/Ledger mapping from historical reinterpretation; no direct mutation scenario. |
| 12 | `account_system_identity_immutable` | **KEEP IN DATABASE** | System Account origin/key are durable identity attributes; no direct mutation scenario. |
| 13 | `system_account_classification_immutable` | **KEEP IN DATABASE** | System Account group/type/nature/currency/Ledger mapping must remain fixed; no direct mutation scenario. |
| 14 | `ledger_account_mapping_update_guard` | **KEEP IN DATABASE** | Prevents mapped Ledger Account currency/counterpart/nature divergence and edits after posted history; no direct update scenario. |
| 15 | `transaction_account_currency_insert` | **KEEP IN DATABASE** | Protects currency and allowed source/destination nature; scenario 16 rejects Expense from investments/investment, while 13/14 prove valid Expense paths. |
| 16 | `transaction_receipt_initiator_guard` | **KEEP IN DATABASE** | A Transaction must match its operation Receipt and Principal before insertion; scenarios 15a (valid Receipt-first) and 15b (missing Receipt rejected). |
| 17 | `transaction_operation_identity_immutable` | **KEEP IN DATABASE** | Book/Transaction/operation identity and initiating Principal must not change after creation; no direct update scenario. |
| 18 | `transaction_insert_must_be_draft` | **KEEP IN DATABASE** | Enforces the persisted draft-first posting lifecycle; valid operation paths 13/14/18 exercise subsequent posting, not the negative non-draft insert. |
| 19 | `transaction_account_currency_and_semantics_update` | **NEEDS TEST** | Draft Transaction updates repeat the insert-time currency and semantic checks; add positive and negative UPDATE cases before treating this guard as proven. |
| 20 | `transaction_frozen_after_journal_post` | **KEEP IN DATABASE** | Freezes financial event fields once a related Journal is posted; no direct mutation scenario. |
| 21 | `transaction_immutable_when_posted` | **KEEP IN DATABASE** | Provides a whole-row posted-Transaction immutability fence; retain separately from the Journal-posted field guard until lifecycle equivalence is proven. |
| 22 | `transaction_no_delete_when_posted` | **KEEP IN DATABASE** | Prevents hard deletion of posted financial history; no direct delete scenario. |
| 23 | `opening_balance_currency_guard` | **KEEP IN DATABASE** | Opening Balance details must match the Transaction, Account, currency, amount and date snapshot; positive paths in scenario 5 and Liability scenario 18. |
| 24 | `reconciliation_currency_guard` | **NEEDS TEST** | Requires reconciliation detail to match the target Transaction/Account currency; outside First Slice and needs dedicated cases alongside the unresolved TC-01 amount-vs-absolute-difference invariant. |
| 25 | `opening_details_immutable_after_post` | **KEEP IN DATABASE** | Posted Opening Balance detail is immutable; no direct mutation scenario. |
| 26 | `opening_details_no_delete_after_post` | **KEEP IN DATABASE** | Posted Opening Balance detail cannot be hard-deleted; no direct delete scenario. |
| 27 | `reconciliation_details_immutable_after_post` | **KEEP IN DATABASE** | Posted reconciliation detail is immutable; no direct mutation scenario. |
| 28 | `reconciliation_details_no_delete_after_post` | **KEEP IN DATABASE** | Posted reconciliation detail cannot be hard-deleted; no direct delete scenario. |
| 29 | `correction_terminal_source_guard` | **KEEP IN DATABASE** | Prevents the same original Transaction from entering both correction and invalidation terminal paths; preserve the cross-record guard. |
| 30 | `invalidation_terminal_source_guard` | **KEEP IN DATABASE** | Prevents invalidating an original Transaction already corrected; preserve the cross-record guard. |
| 31 | `financial_corrections_no_update` | **KEEP IN DATABASE** | Correction provenance is append-only and must not be rewritten; no direct update scenario. |
| 32 | `financial_corrections_no_delete` | **KEEP IN DATABASE** | Correction provenance must not be hard-deleted; no direct delete scenario. |
| 33 | `financial_invalidations_no_update` | **KEEP IN DATABASE** | Invalidation provenance is append-only and must not be rewritten; no direct update scenario. |
| 34 | `financial_invalidations_no_delete` | **KEEP IN DATABASE** | Invalidation provenance must not be hard-deleted; no direct delete scenario. |
| 35 | `financial_correction_receipt_initiator_guard` | **NEEDS TEST** | Correction must match the operation Receipt and initiating Principal; no Correction scenario exists in the current probe. |
| 36 | `financial_invalidation_receipt_initiator_guard` | **NEEDS TEST** | Invalidation must match the operation Receipt and initiating Principal; no Invalidation scenario exists in the current probe. |
| 37 | `journal_insert_must_be_draft` | **KEEP IN DATABASE** | Journal must enter through the draft lifecycle before posting; valid posting paths 13/14/18 exercise the positive transition only. |
| 38 | `ledger_entry_draft_only_insert` | **KEEP IN DATABASE** | Ledger Entries may only be appended to a draft Journal; valid Journal construction paths 13/14/18. |
| 39 | `ledger_entry_immutable_after_post_insert` | **NEEDS TEST** | Despite its name, the actual event is BEFORE UPDATE (not INSERT); explicitly test blocked updates after posting and confirm the intended lifecycle. |
| 40 | `ledger_entry_immutable_after_post_delete` | **KEEP IN DATABASE** | Prevents deletion of Ledger Entries from a posted Journal; no direct delete scenario. |
| 41 | `ledger_entry_draft_only_update_validation` | **KEEP IN DATABASE** | Restricts Ledger Entry updates to draft Journals; retain as a persisted lifecycle guard; no direct update scenario. |
| 42 | `journal_posting_validation` | **NEEDS TEST** | This dense trigger checks Journal balance/shape, roles, Expense, Opening Balance and reconciliation branches. Partial evidence: scenarios 13/14 cover Expense direction, scenario 5 Asset Opening Balance, and scenario 18 Liability direction; remaining branches require targeted tests. |
| 43 | `transaction_post_requires_journal` | **KEEP IN DATABASE** | A Transaction cannot become posted without a posted primary/replacement Journal; successful operation paths 13/14/18. |
| 44 | `posted_journal_immutable` | **KEEP IN DATABASE** | A posted Journal is an immutable financial record; no direct update scenario. |
| 45 | `posted_journal_no_delete` | **KEEP IN DATABASE** | A posted Journal cannot be hard-deleted; no direct delete scenario. |
| 46 | `idempotency_transaction_result_guard` | **KEEP IN DATABASE** | Result must reference the matching posted Transaction/Receipt Principal and contiguous 1-based ordinal; scenarios 17a (ordinal 1 success) and 17b (ordinal 2 rejected). |
| 47 | `tracking_start_positive_result_guard_insert` | **KEEP IN DATABASE** | A positive Tracking Start must resolve to its own Account's posted Opening Balance result; matching and cross-Account negative paths in scenarios 5 and 7b-reverse. |
| 48 | `tracking_start_positive_result_guard_update` | **NEEDS TEST** | The UPDATE-side positive-state/result relationship is separate from INSERT; no Tracking Start update case in the current probe. |
| 49 | `tracking_start_account_identity_immutable` | **NEEDS TEST** | The guard prevents changing Tracking Start Book/Account identity; no attempted identity mutation case in the current probe. |
| 50 | `idempotency_opening_balance_tracking_start_guard` | **KEEP IN DATABASE** | An Opening Balance result must match the positive Tracking Start and same Account; rejection paths in scenarios 7a, 7b and 7b-reverse. |
| 51 | `idempotency_receipt_no_update` | **KEEP IN DATABASE** | Idempotency Receipt is immutable after creation to preserve durable request identity; no direct update scenario. |
| 52 | `idempotency_receipt_no_delete` | **KEEP IN DATABASE** | Idempotency Receipt is durable and cannot be deleted; no direct delete scenario. |
| 53 | `idempotency_transaction_no_update` | **KEEP IN DATABASE** | Persisted operation result links are immutable; no direct update scenario. |
| 54 | `idempotency_transaction_no_delete` | **KEEP IN DATABASE** | Persisted operation result links are durable and cannot be deleted; no direct delete scenario. |

**D-13 namespace allow-list gap (not one of these 54 trigger declarations):** `transactions.operation_namespace` and `financial_idempotency_receipts.operation_namespace` are constrained to non-empty text, but this candidate does not constrain them to D-13's closed namespace list. The Receipt/Transaction matching guard checks equality of the supplied namespace; it does not validate membership in the closed list. The allow-list must be enforced in the Engine or separately resolved as a database CHECK/trigger responsibility in the next controlled trigger/schema disposition. This is a recorded gap, not an existing trigger and not permission to change the candidate now.

**NEEDS TEST follow-up set:** draft-Transaction UPDATE semantics (#19); reconciliation currency/TC-01 relationship (#24); Correction Receipt/Principal (#35); Invalidation Receipt/Principal (#36); actual BEFORE UPDATE behavior of the misleadingly named Ledger Entry guard (#39); complete Journal-posting branches beyond current Expense/Opening Balance proof (#42); Tracking Start positive-result UPDATE (#48); and Tracking Start Account-identity immutability (#49). These are evidence gaps, not authorization to remove or weaken the guards. TC-01 remains a pre-V1-release blocker, not a Phase 1 exit blocker.

**Still open / not claimed:** explicit Owner OD-02 Schema Authority decision; Application Service + FinancialOperationEngine shared-transaction integration; Phase 2 file-backed/reopen and Android validation; Phase 3 retry/failure/restart/same-ID concurrency and separate Gate A/Gate B acceptance; eight trigger-specific evidence items listed below; and later-phase product-domain migration. OD-06, OD-07 and TC-01 remain pre-V1-release blockers outside the Phase 1 exit list. The candidate remains a technical draft, not an approved or promoted Schema V1.

## Phase 1 — Preliminary read-only source review (11 December 2026)

**Review branch:** phase1/rev11-status-correction-20261211  
**Base:** feature/drift-cutover at 6c3971821b30bc0da04a876f351c072951a9f32d  
**Review mode:** GitHub source inspection + Library artifact inspection. No local working tree, SQL execution, code generation, dependency resolution, or runtime test was run in this milestone.

### Source identities and candidate status

| Source / artifact | Recorded identity / evidence | Phase 1 disposition |
|---|---|---|
| D1 SQL baseline — docs/implementation/schema_v4_core.sql | Present on feature/drift-cutover; Git blob a24714dd2c1cd763abff99acde7de5336747455530. Historical 6-Dec snapshot SHA-256 00758aa9360e3a64d1af3f88897afc0e8b0b955a285667be65b9549c1cade2d8; 77 objects (18 tables, 12 indexes, 46 triggers, 1 view). | Preserve as historical D1 baseline; not selected as Schema V1. Snapshot hash must not be presented as a fresh hash of the current branch file. |
| Current D2 candidate path — docs/implementation/schema_v4_core_d2_candidate.sql | Present on feature/drift-cutover; Git blob 6bdd752a0c2684963c87c52415e8f31596193311. The 6-Dec Matrix identifies this path as an 80-object Restored-content revision, not the older 71-object D2 candidate. | Keep artifact identity separate from filename/history; not selected. |
| D2 Restored / current D2 candidate content | 6-Dec Restored raw SHA-256 `B7CB177769512C920476E690BF3F87BC03162BE311CA2BF69F48534232EEF55F` (CRLF); 27-Nov comparison copy raw SHA-256 `B5BEEA5141E604C42B40C0ED9AF084E88202CADA1EAAEACA261CE6A55FBEED5B` (LF); current GitHub path `docs/implementation/schema_v4_core_d2_candidate.sql` raw SHA-256 `678E1A0FC48CF809E6AD0E8B859B1CCE83A2E54C831D309CCCDA6866166A76E7` (LF). These are the same SQL content after canonical normalization: UTF-8, CRLF/CR → LF, then remove terminal LF characters only; canonical SHA-256 `5D4F923FA55A8B254270C810C89EA2D1EF970D0BAE48D19907547F016E84D2C7`. Inventory: 19 tables, 14 indexes, 46 triggers, 1 view. Keep each raw hash for provenance; do not treat line-ending/EOF differences as separate candidates. | One 80-object Restored-content candidate identity across the three representations; safeguard reference only, not promoted. |
| D2-B′ Prime 86 | Review archive SHA-256 7556239e061a242b40b71426b4ed654e9985bad5990d33730968ce4d8ad2544d. Drift SHA-256 5dfd7d5a10995e809229adca48e3117f495c4d964a17192b530fd84f6dd31237; SQL SHA-256 fc93de69436bebb5219aa05ce463bd32ad0615fde5c59f14c272c214d5319b0b. Inventory: 19 tables, 16 indexes, 50 triggers, 1 view. | Preferred review/design base for D-13 operation identity/results and category persistence, but not canonical, not on the active branch as an app schema, and not selected. |
| Historical Prime 71 | Separate older revision: 19 tables, 14 indexes, 38 triggers, no view = 71 objects. | Historical artifact only. Never substitute for Prime 86. |
| Target Drift 2.31.0 isolated lane | Existing project records report drift 2.31.0 / drift_dev 2.31.0 / sqlite3 2.9.4; schema inventory 19 tables, 14 indexes, 46 triggers, 1 view. | Keep as the target compatibility lane. Prime 86's 2.35.3 / sqlite3 3.8.0 evidence cannot close target Gate C. |

### Source provenance and owner upload package

The Project Owner will place the reproducibility sources under `docs/sources/`: Rev 11; the owner-approved D-13 logical replay contract; the 4-Dec Product Scope Baseline; Prime 86 SQL and `.drift`; and the exact D2 Restored SQL. These files are not yet present under `docs/sources/` on this branch at this commit; their upload remains an Owner action. This register records the source package and the artifacts/hashes already inspected, rather than adding per-claim verification labels. After upload, verify the committed paths and raw hashes against the source artifacts before treating repository copies as canonical evidence.

### Confirmed findings affecting the successor schema

1. **Shared financial core:** Book, Principal, Member Actor, Account, Currency, Transaction, Journal, Ledger, Receipt, D-13 Result Links, Idempotency and Source Attribution must be mapped as separate concepts with their approved ownership boundaries. Posted Ledger Entries remain the post-cutover balance authority.
2. **D-13 and Traceability:** Prime's one-to-many created-Transaction result relation is directionally aligned with D-13 First Slice. Broader Traceability and its mutation references are separate from Source Attribution and D-13 Result Links; Prime 86 has no complete Traceability persistence model.
3. **Receipt-first constraints:** `receipt_requires_posted_transaction_insert` is a `BEFORE INSERT` guard on `idempotency_transactions`; it checks the referenced Transaction/result-link condition and does not prevent Receipt-first insertion. The exact D2 Restored source does not itself add Prime's operation-specific Transaction→Receipt / initiator guard. Prime 86's `transaction_receipt_initiator_guard` and `idempotency_transaction_result_guard` remain stronger design references; verify them against the exact Prime SQL/`.drift` bytes and prove complete results inside one real SQLite UnitOfWork. The trigger name `ledger_entry_immutable_after_post_insert` is misleading: its actual event is `BEFORE UPDATE`, so tests must follow behavior rather than its name.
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

Prime 86 is the strongest design reference among the inspected candidates for First Slice operation identity, ordered one-to-many result links, and persisted Book-scoped Categories. D2 Restored and the current GitHub D2 candidate path are the same 80-object SQL content after line-ending/EOF normalization; retain their distinct raw fingerprints only for provenance. D2's `receipt_requires_posted_transaction_insert` does not contradict Receipt-first; Prime 86's separate `transaction_receipt_initiator_guard` is the relevant stronger design reference, subject to exact-source and target-2.31 validation. D1 remains the historical baseline. **No candidate is accepted yet.** The successor must combine the accepted core contracts with explicit dispositions for all approved V1 source domains, retain source-domain ownership and required financial safeguards, and run against Drift 2.31.0 / sqlite3 2.9.4 before an owner selection.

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

**OWNER-APPROVED — 11 DECEMBER 2026; DO NOT REOPEN THE APPROVED DIRECTION**

- **OD-01 — Zero Genesis replacement direction (Owner-approved 11 Dec; ADR-021 amendment accepted 14 Dec):** every Wafferly user Account receives one non-financial `Tracking Start`, including system-managed user Accounts such as Temporary Debt; system Chart/Ledger Accounts are excluded. Tracking Start stores only the opening-information state category and provenance, never the numeric amount or a duplicate balance. It references the linked positive Opening Balance operation when one exists. A positive-confirmed Tracking Start and its FinancialOperationEngine-created Opening Balance, Transaction, Journal and posted Ledger Entries must form one all-or-nothing committed business result. Explicit zero and no amount entered remain distinct and produce no zero-value financial rows. Negative / overdraft start balances are outside the accepted amendment. Gold V1 follows “Tracking Start then Position Recognition.”
- **CSV/Excel Import — V1:** import historical transactions exported by the user from other personal-finance / expense-tracking applications. This does **not** include bank or broker statements. Bank/broker statement import in PDF/Excel/CSV formats and bank/broker integrations remain V2 under ADR-088; PDF and image/OCR import also remain V2. This clarifies two distinct use cases and does not amend the approved Product Scope Baseline.
- **Voice Input:** V1 and highest priority; on-device speech recognition at launch. The Cloud path may be architecturally prepared but remains disabled at launch until compliance with Egypt's Personal Data Protection Law is established.

**OWNER DECISION CLOSED — 14 DECEMBER 2026**

- **OD-05 — Tracking Start and Receipt/Idempotency:** closed by explicit Owner direction. Tracking Start receives no financial Receipt of its own; Account creation is not added to D-13. The Account ID is generated once at the start of creation and reused across retries; retry for a saved Account returns the same Account. A database uniqueness constraint permits exactly one Tracking Start per Account. When a positive Opening Balance exists, its `operation_id` is derived deterministically from the Account ID in the Opening Balance namespace, so retries resolve the same financial Receipt and D-13 result without duplicate financial effects. The Receipt belongs only to the financial operation. Account + Tracking Start + (when present) the financial Opening Balance are committed in one SQLite transaction opened by the Application Service. FinancialOperationEngine executes inside that transaction. Exact `operation_id` derivation, field/constraint names and external-transaction integration remain technical design items.
- **Required Phase 3 tests:** Engine execution inside the Application Service transaction; retries after success and injected failure; retry after app closure/restart; and concurrent attempts to create the same Account ID. Prove exactly one Account / Tracking Start and no duplicate Opening Balance financial effect. This Owner decision does not close Gate A or Gate B; implementation evidence remains pending.

**OWNER DECISION REQUIRED**

| ID | Actual decision | Timing / effect |
|---|---|---|
| OD-02 | Accept the exact successor Schema candidate, path and SHA-256. | Only after the reconciled successor and target-toolchain evidence package exist. No candidate is currently selected. |
| OD-03 | Approve any material reduction/deferral of a capability already inside explicitly approved cutover scope. | Conditional: required only if a concrete scope-reduction proposal is made. Product Release Scope and Initial Drift Cutover Scope must be separate columns. |
| OD-04 | Financial Attribution / joint-Account ownership semantics, only if a concrete V1 use case requires them. | Not a First Slice blocker. Keep distinct from Actor and do not invent a mapping. |

| OD-06 | Decide how imported transactions dated before an account's `Tracking Start` or financial Opening Balance date are treated. | Open Owner question; present it before closing the CSV/Excel import contract. No backdating, exclusion, opening-balance recalculation or balance-order policy is selected. |
| OD-07 | Decide treatment of opening information entered or corrected after Tracking Start, including the effective date/time and whether the path is a new Opening Balance, Balance Reconciliation under ADR-039, or a separately approved Opening Balance correction contract. | Open Owner question; resolve before implementing post-creation opening-balance entry/correction. ADR-038's current generic correction scope does not establish Opening Balance correction support. |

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
| TC-14 | Historical transaction import from other personal-finance / expense apps via CSV/Excel | Define Import Batch and source provenance; prevent duplicate import of the same source file using source-level fingerprint/deduplication, separate from FinancialOperationEngine financial idempotency; map accounts and categories; require Review → Confirm before saving; route every financial effect through FinancialOperationEngine only. Keep OD-06 unresolved until its temporal/balance policy is owner-decided. |

**IMPLEMENTATION / EVIDENCE PENDING**

EV-01 to EV-08 remain open: atomic Principal+Book+initial Member bootstrap and fail-closed resolver; complete Principal/Book/operation provenance; D-13 Replay DTO/API and consumer transition; one real Drift FinancialUnitOfWork with failure injection; target dependency-graph codegen/parity/runtime; current-source reader/writer and migration mapping; Traceability/replay/ledger consistency tests; and separate Gate A/B/C plus migration/cutover evidence. None is marked PASS by this source review.

### 2. First Slice implications confirmed by the crosswalk

- Keep shared `chart_accounts` separate from Book-scoped `ledger_accounts`; Account ID, Ledger Account ID and Chart Account ID are distinct. Account-to-Ledger mapping must match Book, currency and nature and become immutable after posted history.
- Categories are Book-scoped metadata. Every Expense Transaction has exactly one Category; missing selection resolves to that Book's protected `Uncategorized`. Subcategory is optional but must share Book and parent Category.
- The partial unique index for an Expense Ledger Account permits **at most one** per `(book_id, currency_code)`; it does not create one. Bootstrap/provisioning must prove existence before Expense is enabled.
- **Receipt-first evidence:** `receipt_requires_posted_transaction_insert` applies to `idempotency_transactions` result-link insertion and does not prevent the transaction from being recorded after the Receipt. It does not compare the initial Receipt and Transaction Principal. The D2 Restored copies identified by B7CB (CRLF) and B5BEEA (LF) are the same SQL content after canonical normalization; the GitHub D2 candidate path is the same content as well. Prime 86 adds the separate `transaction_receipt_initiator_guard` and `idempotency_transaction_result_guard`, which are stronger design references for enforcing Receipt/Operation/Principal/result linkage, subject to exact-source and target-2.31 validation and a real production UoW.
- The legacy `LedgerPurpose` values (`expense`, `income`, `transfer`, `debt`, `adjustment`, `investment`) are persisted in the inspected Hive snapshot. In that builder, `debt` denotes the Credit Card liability line, not all Debt products. Preserve Hive compatibility until every semantic consumer is migrated and tested.
- The 2.31.0 isolated package evidence belongs to D2 Restored (19 tables, 14 indexes, 46 triggers, 1 view), not Prime 86. Prime 86's recorded probe uses Drift 2.35.3 / drift_dev 2.35.2 / sqlite3 3.8.0. Prime has no demonstrated target-2.31 codegen/runtime acceptance. Do not substitute either lane for the root app combined-dependency test.

### 2A. Operation → Journal/Ledger readiness crosswalk (Prime 86 static review)

This matrix records candidate DDL behavior from Rev 4, not runtime acceptance or permission to enable commands.

| Operation / event | D-13 First Slice | Prime 86 static posting evidence | Required boundary before enablement |
|---|---|---|---|
| Expense | IN | Explicit Expense Journal validation; Expense requires one Category; source Account and Expense Ledger directions are checked. | Enforce First Slice namespace; atomic Receipt + one/many Transactions + Journal + Ledger Entries + ordered result links; one Category per Transaction; Book-scoped Uncategorized and Expense Ledger Account must exist. |
| Account creation / Tracking Start / Opening Balance | D-13 First Slice remains limited to financial `expense` and positive, non-zero `opening_balance`; Account creation and Tracking Start are not D-13 financial operations and do not receive a financial Receipt | Prime 86 provides positive financial detail/Transaction/Entry and Receipt structures for financial operations; Tracking Start remains a separate non-financial contract. | Use one stable Account ID generated at the start and reused on retries; enforce one Tracking Start per Account with a unique database constraint. Derive the Opening Balance `operation_id` deterministically from the Account ID in its own namespace; Opening Balance Receipt / D-13 replay is financial-operation-only. Commit Account + Tracking Start + optional Opening Balance in one SQLite transaction opened by the Application Service; FinancialOperationEngine must execute inside it. Exact ID derivation / field names / external transaction mechanism are technical design. Phase 3 must test same-Account retries after success/failure/restart and simultaneous requests. The accepted ADR-021 amendment governs Tracking Start's amount/state rules. |
| Balance Reconciliation | OUT | Typed detail stores observed/reference/signed difference; Journal validation uses the absolute difference for lines. | Fix TC-01: candidate SQL does not prove Transaction amount equals absolute detail difference. Add a DB invariant or tested same-UoW invariant; include positive/negative sign cases. |
| Income | OUT | Transaction name and basic destination checks exist; no equivalent Income Journal posting-shape validation is present. | Define its operation/Journal/Income Ledger Account rules and tests before exposing the command. |
| Transfer | OUT | Transaction type is allowed, but no equivalent Transfer Journal posting-shape validation is present. | Prove source/destination posting, same-currency checks, all command guards and atomicity. Different-currency transfer stays rejected until a separate FX operation exists. |
| Credit Card Charge | OUT | Basic liability Account type/currency checks exist; no complete Credit Card Charge Journal-shape validation. | Keep Card as a specialist Generic Debt Core adapter. Do not treat legacy LedgerPurpose `debt` on a Card liability line as all Debt products; no second balance/ledger. |
| Debt / Balance Adjustment | OUT | SQL type labels alone; no complete product-specific posting/Journal contracts. | Define six Debt specialist contracts and operation-to-ledger mapping; enable only after Generic Debt Core routing and Engine/UoW tests. |
| Correction / Invalidation | OUT | Append-only source records and reversal/replacement Journal roles are represented; candidate date equality currently implies a source policy that the later contract leaves open. | Complete TC-02 before freezing date triggers. Map `adjustment` legacy purpose and prove reversal, replacement and invalidation semantics. |
| Investment operations / valuation | OUT of D-13 and not represented as typed Investment V4 persistence in Prime 86. | Prime shared core does not prove asset-class operation or Position Register persistence. | Define asset-class-specific operations, Position Register and valuation history. FinancialOperationEngine/shared Ledger records cash effects; price/NAV/valuation observations do not post to Ledger. |

**Enablement rule:** D-13 remains limited to `expense` and `opening_balance`. Do not infer executable readiness from the SQL Transaction type CHECK, a row shape, or a successful isolated DDL probe. Each later operation needs its own accepted contract and test gate.

### 2B. Product Release Scope vs Initial Drift Cutover Scope — V1 domain coverage

**Controlling product source:** `Wafferly_Product_Scope_Baseline_V1_V2_AR_v1.0.docx` (4 December 2026; scope approved through Q190). Its approval is at product/user-behavior level only; it is not technical approval of tables, DDL, ADR implementation or tests. The two scope columns below must therefore remain separate. On 11 December the Project Owner clarified that V1 CSV/Excel import means historical transaction files exported from other personal-finance / expense apps. It excludes bank/broker statements. ADR-088's V2 treatment of bank/broker statement import in PDF/Excel/CSV formats and bank/broker integrations remains unchanged; PDF and image/OCR import also remain V2. This is a clarification of distinct use cases, not a change to the approved Product Scope Baseline.

| Product capability | Product Release Scope | Candidate persistence coverage (D2 Restored / Prime 86) | Initial Drift Cutover / phase disposition |
|---|---|---|---|
| Gold / Silver | V1. Manual entry and valuation fallback; automated price retrieval is conditional on source rights, quality and cost. | No typed lot/holding, metal purity/weight or valuation-history domain in either candidate. | Phase 5 V1 asset-domain migration before V1 release; not part of the Phase 4 Expense walking skeleton. |
| Listed Stocks | V1. EGX is primary automated market; Saudi is conditional; other markets manual. Executed trades only; ownership follows trade date, cash follows settlement date. | No typed instruments, brokerage holdings, executed trade/settlement, corporate-action or security-price history model. | Phase 5 V1 migration before release; preserve distinct trade and settlement effects. |
| Mutual Funds | V1. Units, NAV, subscriptions/redemptions, fees and request/execution/settlement dates; manual NAV alternative. Only received distributions are income. | No typed fund holding, NAV observation, subscription/redemption or distribution records. | Phase 5 V1 migration before release; fund and underlying holdings must not be double-counted. |
| REITs | V1 split by instrument: listed follows Stocks; unlisted follows Funds where terms are calculable. Advanced gates/windows are V2. | No typed REIT/asset-class persistence; general account labels do not represent subscription/redemption lifecycle. | Phase 5 V1 base-case migration; advanced V2 redemption complexity stays deferred. |
| Bonds / T-bills | V1. Face, purchase price, contractual value, coupons, sale and settlement are distinct; manual market value allowed. | No typed instrument/holding, coupon schedule/receipt, accrued-interest or contractual/market valuation records. | Phase 5 V1 migration before release; maturity is not settlement. |
| Certificates / Term Deposits | V1. Each certificate/deposit is an independent contract-backed asset; break/penalty and actual settlement are tracked. | No typed deposit contract, accrual, premature-break or maturity-settlement records. | Phase 5 V1 migration before release; reuse shared financial truth, no asset-class Ledger. |
| Other Investments | V1 manual record for permitted asset types, with minimum identity/cost-or-start-value/tracking-start fields; current value optional and typed. Crypto excluded. | No typed asset identity/position/valuation record beyond broad Account classification. | Phase 5 V1 manual persistence before release; no universal catch-all Engine and no Crypto. |
| CSV / Excel Import from Other Apps | V1: historical transactions exported by the user from other personal-finance / expense apps in CSV/Excel. Bank and broker statements are excluded. | Import Batch, source provenance, file-level duplicate detection, account/category mapping and review/confirmation persistence still require a technical contract; neither candidate proves this workflow. | Define the V1 import contract before release; require Review → Confirm and route every financial save through FinancialOperationEngine. Bank/broker statement imports in PDF/Excel/CSV and bank/broker integrations remain V2 under ADR-088; PDF/image/OCR import remains V2. OD-06 temporal handling is open. |
| Direct Real Estate | V1: ownership share, property/purpose, manual valuation history, inclusion choice, partial/full sale history. | No typed property, ownership-share, building/unit or valuation-history persistence in either candidate. | Phase 5 V1 property migration before release; prevent building + units double-counting. |
| Basic Rental / Lease | V1: per-unit lease, tenant/unit, term, rent/currency/frequency/due and occupancy, collected/receivable/arrears/partial collection, advance rent and deposit semantics. Complex revenue-linked/overlapping schedules are V2. | No typed property-unit lease/tenancy/collection lifecycle in either candidate. | Phase 5 V1 basic lease migration before release; complex V2 lease variants remain deferred. |
| Off-plan Property | V1: project/unit/contract/ownership and actual Developer Advances. Unpaid installments remain expected obligations, not posted liabilities/assets; complex cancellation/claim lifecycle is V2. | No typed project/unit/contract/advance record in either candidate. | Phase 5 V1 off-plan migration before release; only actual paid advances create financial effects. |
| FX / Valuation / Net Worth | V1: original/account/base currencies as applicable; preserve rate date/source/type; manual FX entry if source unavailable; separate market/contractual/reported/book values; Modified Dietz where data supports it. | Currency master exists, but neither candidate has FX history/provenance, cross-currency operation legs, investment valuation observations or typed Position Register. | Phase 5 cross-domain FX/valuation migration; Phase 4 keeps same-currency guards. Valuation updates never post to Ledger. |
| Planning (Goals, Activities, Allocations, Budgets) | Approved Planning domain direction; exact Product Release placement must follow the controlling Planning decisions, not infer a new V1 promise from v3. | v3 has proposed Goal/Activity/Allocation/Budget tables; Prime 86 has none. Neither proves current domain consumer contract or derived projections. | Phase 5 Planning persistence mapping; derive progress/reserved/available/budget remaining. Release placement follows controlling Planning decisions, not v3 inference. |
| Debt / Credit Card / Financing | Six specialist Debt products and Generic Debt Core are owner-approved domain direction; Credit Card must use common ingress. Financing V1.4 is approved supporting scope, not a seventh Debt product. | Prime has Account type labels and generic transaction types only; v3 has card-linked financing persistence, but not six specialist Debt models or full Financing V1.4 allocation/history. | Phase 5 Debt migration after Scheduling; specialist contracts, no shadow balance/ledger. Financing V1.4 sequencing remains distinct from product approval. |
| Commitments / Scheduled Money | Scheduled Money is a derived V1 presentation; source domains own their schedules, rules, occurrences and execution lifecycle. | Prime has only `schedule_occurrence_keys` and nullable text references; v3 has generic schedule tables but predates current source-domain ownership and occurrence-identity constraints. | Phase 5 source-domain schedule migration before Debt; preserve ADR-076 recovery and ADR-082 identity. Scheduled Money stays derived; do not copy v3's generic scheduler wholesale. |
| Voice Input | V1; non-negotiable and highest priority. Recognition runs on-device at launch. The Cloud path may be architecturally prepared but remains disabled at launch until compliance with Egypt's Personal Data Protection Law is established. | No new financial schema object is required merely for speech input; the confirmed command still resolves through the same Expense/Income operation and FinancialOperationEngine. | Phase 5 input-channel integration, beginning with Expense after the Manual Expense walking skeleton; no alternate writer or separate Ledger. |
| SMS / bank-message intake | Owner-directed local-first, Regex-first, Suggest → Confirm → Save path; final ADR-074 acceptance remains separate from these persistence findings. | No new financial Transaction/ledger type merely for the message source; sender/instrument/account resolution and review provenance still need mapping. | Phase 5 only after Gate A/B; live SMS and optional independently consented backfill; ambiguous/cross-currency messages remain Review, not auto-post. |
| Traceability | Required separate audit/diagnostic contract; distinct from D-13 Replay and Source Attribution. | Prime 86 has no typed Traceability persistence. | Phase 3–5: typed Traceability contract and consumers must be mapped before Hive compatibility is retired; keep it separate from D-13. |

**V2 / excluded boundaries from the Product Scope Baseline:** advanced performance analytics (TWR/XIRR, benchmark comparisons, advanced look-through), PDF and image/OCR import, **bank/broker statement import in PDF/Excel/CSV formats and bank/broker integrations**, incomplete broker transfers, real-time pricing and automated non-primary markets, advanced corporate actions, complex rentals/partner workflows, advanced property management/ERP, complex off-plan cancellation/claims, and advanced unlisted-REIT redemption are V2. V1 CSV/Excel import is limited to historical transaction files exported by the user from other personal-finance / expense apps; this is not bank/broker statement import and does not amend ADR-088. Crypto, personal-use assets inside Investment Domain, generic per-investment attachments, brokerage/property-management ERP, a new universal Investment Engine, per-asset-class Ledgers and Ledger postings from price/NAV changes are excluded.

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

The four NEEDS TEST entries require: draft update positive/negative cases; reconciliation Transaction amount = absolute signed detail difference; verification of `ledger_entry_immutable_after_post_insert` actual `BEFORE UPDATE` behavior despite its name; and operation-specific Journal posting tests, including the approved Tracking Start / non-zero Opening Balance boundary and types outside D-13. The five legacy-result triggers remain until D-13 DTO/API/consumer transition and the replacement result model are tested; their retirement is not currently authorized.

#### Prime 86 exact candidate identity — SQL SHA-256 `FC93DE69436BEBB5219AA05CE463BD32AD0615FDE5C59F14C272C214D5319B0B`

The 27-Nov amended source matrix records the alternate LF representation (raw SHA-256 `B5BEEA…`) of the same D2 Restored SQL content identified by the 6-Dec CRLF raw SHA-256 `B7CB…` after canonical line-ending/EOF normalization. Retain both raw hashes for provenance; the matrix's content findings may be used for this same SQL identity, but they do not replace direct verification against the exact committed source bytes.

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
| Opening Balance / account start | Prime requires positive Transaction/detail/Entry amounts and Journal posting requires at least two Entries. ADR-082 distinguishes user Accounts from system Chart/Ledger Accounts and defines one lazily created Temporary Debt user Account per Book. | Owner-approved OD-01 direction is formalized in the OWNER-ACCEPTED ADR-021 amendment (14 Dec): every user Account receives Tracking Start, including system-managed Temporary Debt; system Chart/Ledger Accounts are excluded. Tracking Start stores only the opening-information state category, never the numeric amount or duplicate balance snapshot. Positive-confirmed state references its sole amount source: the linked FinancialOperationEngine Opening Balance + Transaction + Journal + posted Ledger Entries. Account + Tracking Start + optional Opening Balance commit atomically. Explicit zero and no amount entered create no financial rows. Negative / overdraft opening amounts are outside scope. Account retry/Receipt direction follows closed OD-05. |
| Reconciliation | Typed observed/reference/signed difference and currency guard exist; trigger does not enforce `Transaction.amount_minor = abs(difference_minor)`. | Close TC-01 using a DB invariant or tested same-UoW equivalent with positive/negative difference cases. Reconciliation is outside D-13 First Slice. |
| Exact money / currency | Integer minor-unit columns and bounded amounts; currency master has scale. Account/Transaction currency guards preserve same-currency operations. | Apply ADR-081 end-to-end: Decimal domain, exact scale conversion, no REAL/double, no silent rounding, checked int64/BigInt aggregate bounds. Keep cross-currency transfers blocked until a separate FX operation/rate contract is approved. |
| Later operation types | SQL names Income, Transfer, Credit Card Charge, Debt and Balance Adjustment, but reviewed posting validator does not fully define all their Journal shapes. | Keep these paths disabled until each has an accepted operation/authorization/Journal/Ledger/Idempotency contract and tests. Do not infer readiness from a Transaction type CHECK. |

**First Slice closeout result:** Prime 86 is structurally closer to the approved First Slice contract than D2 Restored, especially for the Receipt-before-Transaction identity guard, Categories and D-13 one-to-many results. OD-01 is Owner-approved and its ADR-021 amendment is OWNER-ACCEPTED (14 Dec). The accepted amendment makes Tracking Start categorical only (no duplicated amount), requires a linked posted Opening Balance whenever its state is positive-confirmed, includes system-managed Temporary Debt user Accounts but excludes system Ledger Accounts, excludes negative / overdraft starts, and applies Pre-Launch Reset to experimental Hive backfill. OD-05 is CLOSED at the Owner-decision level: no Tracking Start financial Receipt and no Account-creation expansion of D-13; stable Account natural idempotency and atomic Application Service transaction requirements are recorded above. Phase 3 runtime/concurrency/retry proof remains pending. OD-06 and OD-07 remain open. TC-01, bootstrap and production-UoW evidence gaps remain, and no target-2.31.0 Prime codegen/runtime has been proven. No Schema V1 candidate is selected until the successor evidence package is ready.

### 2E. Preliminary successor direction — NOT a Schema V1 selection

**Technical recommendation for the next design pass:** prepare one reconciled **Prime-derived successor** as the leading candidate, rather than promoting Prime 86 unchanged or copying Schema v3 wholesale.

Why this is the current leading direction:
- Prime 86 is closer to the approved shared core for explicit Principal/Book identity, Chart-vs-Book Ledger separation, Book-scoped Categories/Subcategories, Receipt-before-Transaction guards, and D-13 ordered one-to-many Transaction results.
- D2 Restored remains useful for the earlier 2.31.0 isolated probe lane and its integrity/immutability baseline. The B7CB, B5BEEA and current GitHub D2-path bytes are one SQL content identity after canonical normalization; that D2 content lacks the Prime-level Receipt-before-Transaction guard and typed Category/Subcategory model.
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

This paragraph records the earlier document/source reconciliation milestone only. At that time no SQL, Drift codegen, Dart/Flutter tests, dependency resolution, Android runtime, or application source modification was run. It is superseded for the fixed successor source by the 14 December 2026 20/20 target-runtime probe and the one-day 54-trigger source classification recorded below. No trigger was removed, weakened, edited or moved.

---

### Remaining Phase 1 work — owner-approved closeout list

Phase 1 remains bounded by the Version 2 plan: resolve the Shared Core and First Slice (Manual Expense + its Account/Category/Opening Balance requirements), not the full V1 Hive migration inventory and not the detailed persistence design of later domains.

**Approved closeout checklist (deadline: 18 December 2026):**

1. **Candidate identity and source SHA-256 — COMPLETE.** Exact candidate path, branch, parent identity and recorded source hash are above.
2. **Pinned Codegen + Fresh Create — COMPLETE.** Drift 2.31.0 / drift_dev 2.31.0 / sqlite3 2.9.4 toolchain evidence is recorded above.
3. **Tracking Start behavioral probe — COMPLETE, 12/12 PASS.** Scope and limitations are recorded above.
4. **First-Slice behavioral probe — COMPLETE, 20/20 PASS (reported local run).** Commit `c51a31c1a26e2690c22b1caca3f2f6be37a9c4f0` changes only the probe runner. Covers normal and explicitly assigned Uncategorized Expense, Expense Journal direction, Receipt-first acceptance and missing-Receipt rejection, ineligible investments Account rejection, D-13 ordinal 1 / ordinal 2, and Liability Opening Balance direction. Pinned Drift 2.31.0 graph; Windows in-memory SQLite 3.43.2; `dart analyze` clean; exit 0. No Engine/UoW, file-backed or Android claim.
5. **Exact classification of all 54 successor triggers — COMPLETE, 14 December 2026 (one-day pass).** One table below assigns exactly one category and rationale to each trigger. Result: 46 KEEP IN DATABASE, 8 NEEDS TEST, 0 MOVE TO ENGINE, 0 SIMPLIFY. This is a source-level disposition only; no trigger was removed, edited, weakened or moved.
6. **Logical placement of every product/domain capability — COMPLETE.** Appendix A classifies the release and cutover placement (First Slice / Phase 5 before V1 release / V2 or Excluded). It is placement only, not typed-table design or Hive consumer inventory. The full Hive read/write inventory remains the first task of Phase 5.
7. **Owner OD-02 Schema Authority decision — OWNER-ACCEPTED WITH CONDITIONS, 14 DECEMBER 2026.** The candidate is accepted as the Schema baseline for Phase 2 only. Conditions: (a) later additions only through numbered migrations under ADR-087; (b) all 8 NEEDS TEST triggers must be tested before enabling their associated domains; (c) the closed D-13 `operation_namespace` allow-list must be enforced in the Engine and tested in Phase 3; (d) this acceptance closes no Gate and does not authorize cutover or Hive removal. See [OD-02_SCHEMA_AUTHORITY_DECISION_PACKET_2026-12-14.md](OD-02_SCHEMA_AUTHORITY_DECISION_PACKET_2026-12-14.md).

**Not Phase 1 exit blockers — carry as pre-V1-release blockers:** OD-06 (pre-Tracking-Start imported historical transactions), OD-07 (later entry/correction/effective-date treatment), and TC-01 (Reconciliation Transaction amount versus absolute detail difference). Keep these visible in the release blocker register and resolve them before V1 release at the relevant later phase. They are outside D-13 First Slice, which remains Expense + positive non-zero Opening Balance.

**Phase 1 guardrails:** no Schema/SQL/Trigger changes before Owner approval; no detailed typed-table design for Phase 5 domains; no full Hive source-consumer inventory before Phase 5; no Gate A/B closure claim; Gate C remains PARTIALLY VALIDATED / EVIDENCE INCOMPLETE; Hive remains the current app store.

### Appendix A — Product / domain placement for V1-to-Drift planning (logical scope only)

This appendix answers **where each capability belongs in the approved delivery sequence**, not how its tables are designed. “Phase 5 before V1 release” means it is not part of the Phase 4 Manual Expense First Slice but remains required for the applicable V1 release scope. Conditional automation does not remove the corresponding V1 manual capability.

| Capability / domain | Product release placement | Initial Drift cutover placement | Scope boundary / note |
|---|---|---|---|
| Principal, Book, initial Member/ME, Account, Chart Account, Ledger Account, Currency and shared financial core | V1 foundation | Phase 4 First Slice | Only the minimum bootstrap, Book ownership, IDs, money/currency and shared financial records required for Expense + Opening Balance. |
| Categories, Subcategories and protected Uncategorized | V1 | Phase 4 First Slice | Book-scoped category metadata; Expense requires one category. Uncategorized must be provisioned/protected per Book; do not assume SQL silently creates it. |
| Manual Expense + positive Opening Balance | V1 | Phase 4 First Slice | First real financial slice. D-13 first-slice operations are limited to expense and opening_balance. Opening Balance remains its own financial operation; Tracking Start itself is non-financial. |
| Income and Transfer | V1 | Phase 5, after Expense walking skeleton | Extend shared Engine/UnitOfWork and validate each operation's posting shape before enablement. |
| Voice Input | V1, highest-priority non-negotiable input channel | Phase 5, first channel integrated into Expense flow | Voice → Intent → Review → Confirm → FinancialOperationEngine. On-device recognition at launch; no alternate writer. |
| SMS / bank-message intake | V1 | Phase 5, only after Gate A and Gate B | Local-first, Regex-first, Suggest → Confirm → Save. Parsing/review does not post; confirmed save routes through the shared Engine. |
| Commitments and source-owned Scheduling / Occurrences | V1 where the approved source-domain workflows require scheduling | Phase 5, before Debt | Each source domain owns its instruction, schedule, occurrence and lifecycle; Scheduled Money is a derived view only. |
| Generic Debt Core and its six specialist types: Credit Cards, Loans, BNPL, Temporary Debt, Borrowed Money, ROSCA / Saving Circle | Approved V1 debt/financing scope | Phase 5, after Commitments/Scheduling | One common ingress and FinancialOperationEngine/shared Ledger; specialist rules and lifecycles remain domain-owned. A liability is recognized only at the approved financial event (e.g. ROSCA after actual receipt). |
| Financing contracts, installments, allocations and settlement lifecycle | Approved Financing V1 scope | Phase 5, with Debt after Scheduling | Preserve principal / interest / fee distinctions; no parallel loan ledger or duplicate property-financing liability. |
| Investment Core V4: Gold, Silver, Stocks, Funds/NAV, listed and applicable non-listed REITs, T-bills/Bonds, Certificates/Deposits, Other Investments | V1 base capabilities; automated market sources conditional where specified | Phase 5, after shared financial core and Debt sequence | Manual tracking/valuation alternatives remain V1 where specified. Position Register is not a Ledger; actual cash effects use the shared Engine; valuation updates do not post. Advanced analytics and complex product workflows remain V2. |
| FX, manual FX rates, valuation history, Market Data provenance and Net Worth projections | V1 foundation needed by supported multi-currency/assets | Phase 5 cross-domain capability | Preserve rate/value type, effective date, source and quality. Automated providers are conditional; no real-time feed required for V1. Net Worth is derived and must avoid double counting. |
| Direct Real Estate / Property ownership | V1 | Phase 5, before V1 release | Manual valuation, ownership shares, building/unit distinction and no-double-counting. Advanced property automation/geography is V2. |
| Basic Rental / Lease | V1 core lease tracking | Phase 5, with Real Estate | Due/collected/arrears/partial collection, advance rent and deposit distinctions. Revenue-linked, compound and overlapping lease scenarios are V2. |
| Off-plan Property / Developer Advances | V1 core tracking | Phase 5, with Real Estate | Record actual paid advances; unpaid installments remain expected obligations, not automatic posted liabilities/assets. Complex cancellation, assignment and claims are V2. |
| Planning: Goals, Goal Activities, Allocations and Budgets | Approved Planning domain; release placement follows its controlling approved decisions | Phase 5 domain mapping | Do not infer release placement from legacy Hive presence or design tables in Phase 1. Allocation/reservation is not cash. |
| CSV/Excel import of historical transactions exported from other personal-finance apps | V1 | Phase 5 / before V1 release | Separate import batch, provenance, mapping and Review → Confirm contract required. This does not include bank/broker statements. |
| Traceability and audit/diagnostic records | Required cross-cutting contract; distinct from Source Attribution and D-13 Result Links | Minimum source attribution for the First Slice; broader traceability mapping in Phase 5 before Hive retirement | Do not conflate the three contracts. Include only the minimum First-Slice provenance now; full domain coverage is later work. |
| Bank/broker statement imports and integrations; bank/broker PDF/Excel/CSV statements; PDF/image/OCR import | V2 | Outside V1 cutover | Not the V1 CSV/Excel import of historical files exported from other personal-finance apps. |
| Advanced investment performance (TWR/XIRR, benchmarks, look-through), real-time prices and advanced market automation | V2 / conditional automation beyond V1 requirements | Outside Phase 4; only approved V1 manual/conditional foundations in Phase 5 | Do not make real-time providers a blocker where manual V1 valuation is supported. |
| Advanced corporate actions, complex rental/property-management workflows, complex off-plan cancellation/claims and advanced non-listed REIT redemption gates | V2 | Outside V1 cutover | Preserve the base V1 transaction/holding/contract facts without importing advanced V2 lifecycle scope. |
| Crypto | Excluded | No Drift persistence commitment | Must not enter through the Other Investments manual fallback. |
| Optional cloud synchronization | Future optional capability, not the local financial source of truth | Not a Phase 1 / First Slice blocker | Local-first Drift/SQLite remains authoritative; sync requires separate scope and design. |

**Appendix boundary:** this matrix is a logical release/cutover placement register, not an acceptance of new product scope, a final migration inventory, an ADR, a schema design, a typed-table proposal or authorization to modify DDL. Where the approved Planning or specialist-domain decision controls release placement, that decision remains authoritative.


---

## OD-02 Owner decision — 14 December 2026

**OWNER-ACCEPTED WITH CONDITIONS.** The exact candidate identified by path, raw/canonical SHA-256 and Git blob `f80e67a7` is accepted as the **Schema baseline for Phase 2 only**, subject to all four conditions:
1. Any later Schema addition is introduced only through a numbered migration under ADR-087.
2. The eight `NEEDS TEST` triggers are tested before enabling the domain/workflow associated with each.
3. The closed D-13 `operation_namespace` allow-list is enforced in the Engine and tested in Phase 3.
4. This acceptance closes no Gate and does not authorize cutover or Hive removal.

**Consequence:** Phase 2 may begin as Drift integration alongside Hive, using this baseline. Hive remains the current application store until separately gated and owner-authorized cutover. No Gate A/B/C closure is implied.

## Decision record

The Project Owner approved on 11 December 2026:
1. Version 2 as the governing execution sequence.
2. Schema V1 timebox of no more than one week, with Prime 86 as a reference only and target validation pinned to Drift 2.31.0 / sqlite3 2.9.4.
3. One-day trigger classification into four categories, with no automatic deletion.
4. Freeze of Hive Models, Type IDs, field order and generated Adapters for the transition.
5. Historical transaction import from other personal-finance / expense apps via CSV/Excel remains in V1. Bank/broker statement import in PDF/Excel/CSV formats, bank/broker integrations, and PDF/image/OCR import remain V2 under ADR-088; this is a clarification, not a Baseline amendment.
6. Voice recognition is on-device at launch; the Cloud path may be architecturally prepared but remains disabled at launch until compliance with Egypt's Personal Data Protection Law is established.
7. OD-01 replaces zero-value financial Genesis postings with non-financial Tracking Start; positive Opening Balance remains a financial operation. Its amendment was OWNER-ACCEPTED on 14 December 2026 and linked from the original ADR-021 without altering historical implementation or test records. OD-05 is CLOSED at the Owner-decision level: no Tracking Start financial Receipt; no Account-creation expansion of D-13; stable Account ID reused for retries; unique Tracking Start per Account; deterministic Opening Balance `operation_id` in the financial namespace; and Account + Tracking Start + optional Opening Balance in one Application Service SQLite transaction with FinancialOperationEngine inside it. Phase 3 retry/failure/restart/concurrency tests remain required. OD-06 and OD-07 remain open. The accepted amendment includes Temporary Debt user Accounts, excludes system Ledger Accounts and overdraft starts, prohibits duplicate numeric amounts in Tracking Start, and applies Pre-Launch Reset to experimental Hive backfill.

Previously approved engine boundaries remain unchanged:
- Voice Input is V1 and highest priority; on-device recognition is used at launch and Cloud remains disabled pending compliance.
- SMS is Local-first, Regex-first, Suggest → Confirm → Save.
- Debt uses a Generic Core with specialized lifecycle rules and depends on Scheduling.
- Investment Core V4 remains the approved direction; Position Register is not the Ledger.
- FinancialOperationEngine remains the only writer of authoritative financial effects.

## Permanent safeguards

- No Hive/Drift dual-write and no silent Hive fallback.
- No domain-owned shadow Ledger or alternate financial writer.
- Tracking Start is never a numeric balance store or duplicate snapshot; a positive-confirmed state cannot be committed without its linked posted Opening Balance and required accounting records.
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
| 2026-12-11 | Phase 1 source review / Rev 11 correction | PR #4 merged the preliminary source review. PR #5 consolidates Rev 11 classification, normalized D2 source identity, corrected Receipt-first analysis, Owner decisions and V1 scope coverage in this progress register. | Source/document inspection only; no SQL/codegen/app/runtime tests. | PR #4 merge 6c3971821b30bc0da04a876f351c072951a9f32d; PR #5 |
| 2026-12-11 | CSV/Excel source-scope clarification | Distinguishes V1 historical transactions exported from other personal-finance apps (CSV/Excel) from V2 bank/broker statement imports and integrations; adds TC-14 and leaves OD-06 open for pre-Tracking-Start dates. | Source/document clarification only; no import design, schema, SQL, Drift, codegen or runtime tests. | PR #7 merged: deefcbb3abea9aac792955c55dc28fd3463757f8 |
| 2026-12-14 | ADR-021 amendment acceptance and OD-05 closure | Owner accepted the amendment (commit `92f79605a336ddfe5264390341c3a954bf6d278f`); accepted status dated 14 Dec; added prospective supersession note to original ADR-021 without changing historical implementation / test records. Closed OD-05: stable Account-ID natural idempotency; unique Tracking Start per Account; no Tracking Start financial Receipt or Account-creation D-13 expansion; deterministic positive Opening Balance operation identity / financial Receipt; one Application Service SQLite transaction containing Account + Tracking Start + optional Opening Balance with FinancialOperationEngine inside. OD-06 and OD-07 remain open. PR #8 merged as `1084755949dfe7a3aaa29a6183fea434e18c3372`. | Documentation / governance updates only. No schema, SQL, Drift, codegen, Dart or runtime work. Phase 3 retry/failure/restart/concurrency tests remain required; Gate A/B remain open. | PR #8 merge `1084755949dfe7a3aaa29a6183fea434e18c3372` |
| 2026-12-14 | Prime-86-derived Tracking Start successor candidate | Added isolated successor `.drift`, Drift 2.31 database wrapper and runtime runner on `phase1/prime86-derived-successor-20261214`. DDL carries bidirectional positive-state/D-13 result link, deferred Account→TrackingStart requirement, no Tracking Start receipt, and no numeric opening amount in Tracking Start. | SQL mirror Fresh Create / foreign-key / seed / invariant suite PASS on Python SQLite 3.46.1. Drift 2.31.0 codegen and NativeDatabase runtime NOT RUN (Dart SDK unavailable here); target SQLite package 2.9.4 therefore not yet validated. No Gate closed / no Schema V1 approval. | PR #9 draft: https://github.com/hossamshehata1989-pixel/wafferly/pull/9; current branch head includes this progress-register update |
| 2026-12-14 | Prime 86 successor — target Drift behavioral validation | Recorded commit 709afb3, which changes only the isolated probe runner; no Schema, SQL, Trigger or generated file change in that commit. | Reported local run: pinned Drift 2.31.0 / drift_dev 2.31.0 / sqlite3 2.9.4; codegen PASS; Windows NativeDatabase.memory, SQLite 3.43.2; 12/12 scenarios PASS; dart analyze clean. Limits: direct SQL via Drift (not FinancialOperationEngine/production UoW), Asset-only positive journal, no file-backed or Android run. No Gate closed / no Schema V1 approval. | Commit 709afb364ae2f1ffbe56994f45ede6fb7b661609; PR #9 draft |
| 2026-12-14 | Phase 1 boundary correction and logical domain-placement appendix | Owner reaffirmed V2 sequencing: Phase 1 persistence scope is limited to the First Slice (Manual Expense + Account/Category/Opening Balance/shared core); full Hive read/write inventory and typed domain persistence design begin in Phase 5. Added Appendix A to classify product/domain placement only. OD-06, OD-07 and TC-01 are pre-V1-release blockers, not Phase 1 exit blockers. | Documentation/scope correction only. No Schema, SQL, Trigger, dependencies, code, codegen or tests changed. First-Slice Expense and Liability Opening behavioral tests remain pending. | Progress-register documentation update; PR #9 draft |
| 2026-12-14 | First-Slice behavioral evidence, 54-trigger classification and OD-02 packet | Commit `c51a31c1a26e2690c22b1caca3f2f6be37a9c4f0` changes only the isolated probe runner. Recorded reported target run 20/20 PASS on pinned Drift 2.31.0 graph, Windows `NativeDatabase.memory`, SQLite 3.43.2; `dart analyze` clean; exit 0. Completed one-day classification of all 54 triggers: 46 KEEP / 8 NEEDS TEST / 0 MOVE / 0 SIMPLIFY; added D-13 closed-namespace gap note. Prepared one-page OD-02 packet. | Probe is direct SQL through Drift, not Engine/UoW; Windows in-memory only; Uncategorized explicitly assigned; no Schema/SQL/Trigger changed. Gates A/B OPEN; Gate C PARTIALLY VALIDATED / EVIDENCE INCOMPLETE; Owner OD-02 decision pending. | Probe commit `c51a31c`; OD-02 packet commit `f69f60946e4fabfd8c7b5c79aa9f12120e93c42e`; progress-register update follows; PR #9 remains Draft |
| 2026-12-14 | Candidate fingerprint correction and conditional OD-02 acceptance | Recomputed raw and canonical SHA-256 directly from Git blob `f80e67a7537ecff45ab0af1f36bb610f0c0e7179`; withdrew unsupported `24a38060…` and traced its first appearance to progress commit `9634f8d`. Owner ACCEPTED the candidate as the Phase 2 baseline only with four conditions: numbered ADR-087 migrations; 8 NEEDS TEST triggers before their domains are enabled; D-13 namespace allow-list enforced in Engine and tested in Phase 3; no Gate closure, cutover or Hive removal. | Git blob bytes independently hashed; no Schema bytes changed. Phase 2 is authorized alongside Hive. | OD-02 packet/progress correction; PR #9 remains Draft |