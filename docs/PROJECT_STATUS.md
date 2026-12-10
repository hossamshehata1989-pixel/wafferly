# Wafferly — Current Project Status & Work Handoff

> Last updated: 2026-12-10  
> Purpose: Persistent handoff for every coding agent and human contributor. Read this before continuing the active workstream.  
> This file records progress; it does not approve architecture, schema, implementation, cutover, or release decisions.

## 1. Read these files first

1. Wafferly_Project_Rules.md — project/product/architecture/financial source of truth.
2. AGENTS.md — repository operating and safety rules.
3. CLAUDE.md or GEMINI.md — short entry points for those agent environments.
4. This file — current workstream status, evidence, unresolved work, and last stopping point.

If this file conflicts with an approved ADR, owner decision, or Wafferly_Project_Rules.md, do not resolve the conflict by guessing. Stop and surface it.

## 2. Repository and worktree boundaries

- Repository: hossamshehata1989-pixel/wafferly
- Active review branch for this workstream: cleanup/drift2310-20261209
- Main local worktree: D:\wafferly — contains user changes; do not modify it without explicit permission.
- Cleanup worktree: D:\wafferly-cleanup-20261209
- Isolated validation package: D:\wafferly-cleanup-20261209\_validation\drift2310

### Non-negotiable safety rules

- Do not run Codegen, pub get, tests, or formatters in the main worktree unless explicitly authorized.
- Do not use git add ., git reset, git clean, git stash, bulk restore, or delete/overwrite files without explicit approval.
- Do not modify broad filesystem permissions.
- Do not commit, push, merge, or change branches unless the user explicitly authorizes that action.
- Preserve existing user changes and untracked files.
- Keep temporary probes, raw logs, and test harnesses in _validation; put approved project reports/decisions in docs/implementation.
- Never infer that a local file is committed, that a commit is pushed, or that a branch is merged. Verify each separately.

## 3. Active workstream: Drift 2.31.0 isolated validation

### Target dependency set

- drift: 2.31.0
- drift_dev: 2.31.0
- build_runner: 2.15.1
- sqlite3: 2.9.4
- Dart constraint: >=3.10.7 <4.0.0
- Validated environment: Dart 3.11.5 / Flutter 3.41.9

Do not mix Drift 2.31.0 with 2.35.3. Do not mix D1/D2 or Restored/Prime 71/Prime 86 artifacts.

### Completed validation in the isolated copy

The following results were reported from the isolated validation package:

1. 23 package files copied and hash-verified.
2. Offline dart pub get --enforce-lockfile succeeded without changing the package manifests/lockfile.
3. Drift code generation completed with 51 outputs. A circular-reference warning remains for accounts ↔ ledger_accounts.
4. dart analyze: no issues found.
5. Migration probe: PASS.
6. Basic spike: PASS.
7. Schema SQLite probe: PASS.
8. Structural PRAGMA audit: 19 tables compared; table_xinfo, foreign_key_list, index_list, and index_xinfo matched in the recorded audit.
9. Inventory: 19 tables, 14 indexes, 46 triggers, and 1 view.
10. Circular-FK probe: valid pair insert/commit succeeded; orphan rejected at COMMIT and rolled back. This is a narrow behavior test only.
11. Legacy comparator reported many DDL mismatches caused by comparison/quoting normalization limitations. Do not treat those old false positives as current schema failures.
12. Tokenized comparator tokenizer tests: 7/7 passed.
13. Tokenized comparator reported 14 passing assertions, including matching DDL token sequences, matching 80 schema objects, matching currency and chart-account seeds, FK enforcement, and clean foreign_key_check.
14. Tokenized parity report SHA-256 recorded locally: A08DF3545498192658CC0AFB60F4B41EEED1AAFACE91DEC9575B17C230BD999D.

### Limits of the evidence

These results do not prove all trigger/view/CHECK behavior, all financial application paths, migration rollback/recovery, Android runtime, release readiness, or app-level integration. Structural parity is not behavior parity. Do not close Gate C based only on comparator or PRAGMA results.

A previous AOT compile attempt timed out after 60 seconds; it is neither a pass nor a conclusive failure.

## 4. Owner-approved scope decision: Pre-Launch Reset

The owner approved a pre-launch reset because Wafferly has not launched and has no real user data requiring preservation. Historical experimental Hive data migration is therefore not required for this cutover.

This does not authorize deleting Hive code/data/backups, removing Hive from the app, changing the app's source of truth, wiring Drift into production, or performing cutover. Those require separate approval.

Future Drift schema evolution remains mandatory. Gate C still requires, among other items:

- Fresh database creation from the selected target schema and seed definitions.
- Financial/schema integrity and required trigger, view, constraint, and FK behavior.
- Versioned future migrations.
- A synthetic typed-domain table addition through a new migration.
- Proof that unrelated tables are not rebuilt or semantically changed.
- Preservation of existing rows, stable IDs, FKs, CHECK/UNIQUE, Book and financial invariants.
- Fresh-at-new-version versus upgraded-from-old-version schema/seed equivalence.
- Failure injection, rollback/recovery, and offline migration proof.
- Android/runtime validation.
- Backup/restore testing before release.
- If Hive and Drift generators coexist in one app build, prove compatibility; otherwise prove Hive is removed from the app build only as part of an approved cutover.

The full owner decision and Gate C reassessment is recorded in:
docs/implementation/WAFFERLY_PRELAUNCH_RESET_GATE_C_SCOPE_REASSESSMENT_2026-12-10.md

That document is registered on the cleanup branch. Canonical ADR registration remains pending.

## 5. Current gate status

| Gate / item | Status | Notes |
|---|---|---|
| Gate A | OPEN | Not closed by the isolated probes. |
| Gate B | OPEN | Not closed by the isolated probes. |
| Gate C | PARTIALLY VALIDATED — EVIDENCE INCOMPLETE | More behavior, migration, and runtime evidence required. |
| D5 | BLOCKED | Remains blocked pending required gates. |
| Schema V1 | NOT APPROVED | No schema candidate is approved by these validation results. |

Do not promote any candidate to approved status based on this handoff.

## 6. Project documents verified on the cleanup branch

The following paths were confirmed on cleanup/drift2310-20261209:

- docs/implementation/WAFFERLY_GATE_C_SCHEMA_V4_STRUCTURAL_PRAGMA_AUDIT_2026-12-09.md
- docs/implementation/WAFFERLY_GATE_C_MIGRATION_PROBE_SOURCE_REVIEW_2026-12-09.md
- docs/implementation/WAFFERLY_PRELAUNCH_RESET_GATE_C_SCOPE_REASSESSMENT_2026-12-10.md

Important verification note: A fetch of docs/implementation/WAFFERLY_GATE_D2_TOKENIZED_SCHEMA_PARITY_2026-12-10.md on this branch returned NOT_FOUND during this status update. The report exists in the local validation audit folder, but its registration at that repository path is not currently verified. Do not claim it is committed until the exact path is fetched successfully.

## 7. Validation package housekeeping decisions

Inside D:\wafferly-cleanup-20261209\_validation\drift2310:

- README_AR.md is valid UTF-8. The apparent mojibake was PowerShell output encoding; do not rewrite the file.
- No root README.md was found. Do not invent one just to satisfy the Arabic README's reference.
- docs/implementation/schema_v4_core.sql (46,802 bytes) is a reference SQL input for Schema Parity tests; keep it with the isolated validation package.
- _audit contains raw logs, diagnostics, scripts, a pre-fix comparator copy, and the tokenized parity report. Keep these as validation evidence; do not bulk move them into project docs.
- candidate_parity.stderr.log documents the legacy comparator's false-positive DDL mismatch output. Preserve it as historical diagnostic evidence, not as current proof of schema mismatch.
- No files were deleted or moved during this housekeeping review.

## 8. Remaining work — ordered

1. Complete Patch 2A evidence/authority review and resolve any outstanding registration/authority items.
2. Make the Candidate Authority decision through the required owner-controlled process; do not infer it.
3. Execute Patch 2B / Gate C remaining proofs, especially the Schema Evolution Addendum scenarios and representative behavior tests.
4. Prove Android/runtime behavior and release-relevant backup/restore readiness.
5. Resolve the Hive/Drift generator coexistence question for the actual app build, or establish the approved post-cutover removal path.
6. Close Gate C only when the acceptance evidence is complete and reviewed.
7. Continue the agreed sequence only after prerequisites: D2-C0 → Gate A → Gate B → D2-C1 → D2-D → domain persistence/cutover. D5 stays blocked until its required gates close.

Do not rerun already-passing validation without a concrete reason. Record exact commands, exit codes, log paths, hashes, and limitations for every new proof.

## 9. Session update protocol — keep this file alive

At the end of every meaningful work session, update this file with:

- Date and active branch/commit.
- What changed (exact paths).
- What was run (exact commands and exit codes).
- Evidence created (paths and hashes where relevant).
- What passed, failed, or remains inconclusive.
- Owner decisions (distinguish discussion, approval, and canonical repository registration).
- Gate status and why it changed or did not change.
- Exact next action and last stopping point.

Never replace an unresolved item with an assumption. Mark unknowns as NOT VERIFIED.

### Last stopping point — 2026-12-10

The user clarified that the priority is a shared, repository-resident work log visible to Codex, Claude, and Antigravity—not a local-only note and not an exercise in moving every validation artifact into Git. The validation package was inventoried; README_AR.md, schema_v4_core.sql, and the legacy comparator logs were reviewed. The next work should continue from this handoff, not restart the audit.
