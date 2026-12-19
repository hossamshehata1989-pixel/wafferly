# Phase 3 Migration Gate Status (A / B / C): Owner closure decision for the First Slice

**Status date:** 2026-12-19
**Status:** OWNER-ACCEPTED — Gates A and B CLOSED for the First Slice only; Gate C remains OPEN.
**Owner decision (2026-12-19):** Close A and B for Expense and Opening Balance on one shared app database connection only. Any additional financial operation type or a second app database connection reopens both gates for validation before relying on the expanded scope. Gate C remains OPEN.
**Code judged:** branch `phase3/uow-gates-20261217` @ `da6705f` (HEAD `4fa8cf4` adds evidence files only)
**Previous record:** `PHASE3_GATE_STATUS_2026-12-18.md`, judged at `1b66c8f`. It stays unchanged as the "before" state and holds the criteria sources, the full criterion wording and the Owner decision of 2026-12-18.
**Plan:** `PHASE3_GATE_CLOSING_PLAN_2026-12-18.md` (revision 2, approved with Q2–Q9 as recommended). "Q" numbers below refer to its §10.

## Summary

| Gate | Rows | 2026-12-18: PROVEN / PARTIAL / MISSING | Recorded row labels: PROVEN / PARTIAL / MISSING / DEFERRED-PUBLIC-RELEASE | Gate status |
|---|---|---|---|---|
| A: atomicity | 9 | 5 / 2 / 2 | 9 / 0 / 0 / 0 | **CLOSED — First Slice only** |
| B: durable idempotency | 13 | 5 / 6 / 2 | 13 / 0 / 0 / 0 | **CLOSED — First Slice only** |
| C: target-version compatibility | 8 | 2 / 3 / 3 | 5 / 2 / 0 / 1 | **OPEN** |
| **Total** | **30** | **12 / 11 / 7** | **27 / 2 / 0 / 1** | — |

- **Gate A is CLOSED for the First Slice only.** Its 9/9 row-level criteria are PROVEN for Expense and Opening Balance on one shared app database connection.
- **Gate B is CLOSED for the First Slice only.** Its 13/13 row-level criteria are PROVEN for Expense and Opening Balance on one shared app database connection.
- **Gate C stays OPEN.** Its row-level labels remain proposals only: C1 is PARTIAL (Drift code generation was not run on the clean locked graph), C8 is PARTIAL (Hive is still in the app), and C7 is deferred to Public Release (backup, restore, encryption, downgrade). This decision does not accept or close Gate C.
- **Reopening rule:** any additional financial operation type or a second app database connection reopens both A and B for validation. The expanded scope must be tested before relying on either closure.
- **No cutover is authorised.** Hive remains the source of truth; the blockers below still apply.
- **PROVEN only within a stated scope:** A9, B6, B11, B12, C5, C6. Each row gives its limit.
- **B6 has two parts** and is counted once, as PROVEN. Its independent-connection part stays N/A-FIRST-SLICE.
- **Proven gates would not be enough for cutover.** The blockers outside the gates are listed below.

## Labels and evidence

- **Labels:** PROVEN, PARTIAL, MISSING, N/A-FIRST-SLICE, DEFERRED-PUBLIC-RELEASE.
- **Commits:** G1a `6124217`, G1b `7bc3ecf`, G3 `3eb3690`, H5 cleanup fix `2699cfd`, G2 `9d43d1e`, G4 `36122c5`, review follow-ups `36d95fa`, G5 `da6705f`, G6 evidence `4fa8cf4`.
- **Existing evidence:** the tests cited in the 2026-12-18 record. They are still in the suite, except three Principal tests cited there under A3 and B10 ("a Principal that does not exist …", "… from another Principal after commit …" and "another Principal while the first is in flight …"). G3 changed them to expect a denial; the new G1a and G3 tests below replace that evidence.
- **Latest full run:** every test cited here was in the G6 clean-clone run at `da6705f`: 855 passed, 0 failed, 0 skipped (`evidence/PHASE3_G6_CLEAN_CLONE_2026-12-19_root_test.txt`).
- **Paths:** `tdb/` = `test/infrastructure/database/`, `db/` = `lib/infrastructure/database/`, `evidence/` = `docs/implementation/evidence/`.

## Gate A: Drift atomicity (status: CLOSED — FIRST SLICE ONLY)

| # | Criterion (short) | Current | Proposed | Evidence and limits |
|---|---|---|---|---|
| A1 | Expense and Opening Balance run through the real Drift transaction | PROVEN | PROVEN | Existing evidence. |
| A2 | All dependent writes are in one transaction | PROVEN | PROVEN | Existing evidence. A3 now shows it stage by stage. |
| A3 | A failure after each write stage leaves no partial state | PARTIAL | **PROVEN** | G1a `6124217`, `tdb/drift_gate_atomicity_test.dart`, group "A3 failure after each write stage leaves no partial state": 8 Expense stages ("Expense: after …") and 12 `openAccount` stages ("openAccount: after …"). Each asserts unchanged rows, no Receipt, and that the same key then succeeds. |
| A4 | Receipt, result and financial rows commit or roll back together | PROVEN | PROVEN | Existing evidence, plus A3. |
| A5 | A deferred-FK failure at COMMIT leaves no partial state | PROVEN | PROVEN | Existing evidence. The earlier limit is removed by G1a `6124217`, `tdb/drift_gate_atomicity_test.dart` "openAccount: a deferred-FK failure at its own COMMIT rolls back the whole unit". |
| A6 | Reopening confirms the state after success and after failure | MISSING | **PROVEN** | G1a `6124217`, `tdb/drift_gate_durability_test.dart`, group "A6 close, reopen and re-query", two tests: one after a successful and one after a failed Expense and Opening Balance. |
| A7 | Reproducible from a clean workspace, output kept | PARTIAL | **PROVEN** | G6 `4fa8cf4`, `evidence/PHASE3_G6_CLEAN_CLONE_2026-12-19_summary.txt` and 10 full outputs. Fresh clone of `da6705f`. Root: lock enforced, 855 passed. `packages/wafferly_storage`: 39 passed, only T12 skipped. Limit: the package's indirect dependencies are not locked. |
| A8 | Open item (e): a failed check after commit is reported, and a retry replays | MISSING | **PROVEN** | G1a `6124217`, `tdb/drift_gate_atomicity_test.dart`, group "A8 the real saveRecord check fails": "Expense: the data is committed, the first response is the failure, a retry replays it without duplicates"; "openAccount: the check runs inside the outer transaction, so the whole unit rolls back and a retry creates it"; and a control test. These force `receipt_missing_after_commit`. The second reason is covered at store level by G2 `9d43d1e`, `tdb/drift_replay_result_test.dart` "saveRecord rejects a result whose delta differs from the stored rows, although the Transaction ids match". |
| A9 | D-3: no general Drift `FinancialUnitOfWork` | PROVEN (scoped) | PROVEN (scoped) | Owner decision 2026-12-18. Limit: Expense and Opening Balance on the single-connection architecture only. |

## Gate B: durable idempotency (status: CLOSED — FIRST SLICE ONLY)

| # | Criterion (short) | Current | Proposed | Evidence and limits |
|---|---|---|---|---|
| B1 | Operation identity is persisted | PROVEN | PROVEN | Existing evidence. Limit unchanged: nothing stores a pending key before execution, so a key lost with the process cannot be retried. D-13 §7 accepts this. |
| B2 | Same key and fingerprint: Replay, no new rows | PROVEN | PROVEN | Existing evidence. |
| B3 | Same key, different fingerprint: Conflict, no new rows | PARTIAL | **PROVEN** | G1a `6124217`, `tdb/drift_gate_durability_test.dart`, group "B3 same key, one changed field: conflict and zero new rows": "Expense: …" for source Account, category, currency and time; "positive Opening Balance: time". Amount was already covered. |
| B4 | Replay after reopen and after a process restart | MISSING | **PROVEN** | G1a `6124217`, `tdb/drift_gate_durability_test.dart`. Group "B4 replay after close and reopen": Expense, the three opening states, and a conflict after reopen. Group "B4 process kill": "(a) killed before COMMIT: no partial rows and no Receipt, and the same key then runs as new" and "(b) killed after COMMIT, before any response: the retry is a Replay with no duplicate effect". Limit: the killed process is a SQLite helper writing real Engine rows, not the coordinator itself. |
| B5 | A failure before commit leaves no Receipt | PROVEN | PROVEN | Existing evidence. A3 covers every write stage, and B4 (a) adds a real process kill. |
| B6 | Concurrency: one effect | PROVEN (composition) / N/A-FIRST-SLICE (independent connections) | Unchanged | Existing evidence, same holder only. Independent connections stay N/A-FIRST-SLICE while one connection is in force. Revisit if a second connection is added, and after the Drift >= 2.34 upgrade. |
| B7 | D-13 replay result: `createdTransactions` and `balanceDeltas` | PARTIAL | **PROVEN** | G2 `9d43d1e`, `tdb/drift_replay_result_test.dart`. Group "B7 the first response and every replay carry the same result": "Expense: a negative delta on the asset", "positive Opening Balance of an asset: a positive delta", "positive Opening Balance of a loan: a positive delta", "the coordinator's own race re-read returns the same result". Also groups "B7 the reader on hand-written rows" and "B7 balance-delta overflow (D-13 §3.2)". Hive path: `test/financial_engine/durable_idempotency_pipeline_test.dart` "G2 B7: replayResult is null on the Hive path, first response and replay; the legacy summary and the stored record are unchanged". Limit: several Transactions or currencies in one operation are tested on the reader only, because no First Slice operation creates them. |
| B8 | Completeness checks before commit | PARTIAL | **PROVEN** | Code and tests: G2 `9d43d1e`, `tdb/drift_replay_result_test.dart`, group "B8 an incomplete result": 7 faults, each with "… fails before commit and leaves zero rows" and "… fails closed on replay and is not repaired"; "in openAccount it rolls back the whole unit"; "a result linked to a Transaction of another operation fails closed". Follow-up `36d95fa`: "one Transaction linked twice fails closed in the reader". Schema half: G1b `7bc3ecf`, `tdb/schema_trigger_guards_test.dart`, the two "B8 schema half" groups. Limit: the schema alone still lets a bare Receipt commit; the coordinator's check is what prevents it. |
| B9 | Replay after a later balance change returns the original delta | MISSING | **PROVEN** | G2 `9d43d1e`, `tdb/drift_replay_result_test.dart` "replay returns the original delta while the balance has moved, also after reopen". |
| B10 | D-4: access is checked before any result is returned | PARTIAL | **PROVEN** | G3 `3eb3690`, `db/drift_book_access_policy.dart` and `tdb/drift_book_access_policy_test.dart`: "only the Book owner is allowed, with no Member fallback"; "a stored result is not replayed to a non-owner; the owner still gets it"; "a non-owner does not share an in-flight result"; "a failing access check fails closed, without throwing"; and, for each of the three opening states, "… creation by a non-owner is denied with zero rows; the owner …" and "… an existing Account is neither replayed nor described to a non-owner; the owner still replays it". Limits: the check trusts the Principal it is given (open item (f)), and `book_not_found` reveals whether a Book exists. |
| B11 | D-5: receipt claim, or an approved alternative | PROVEN (scoped) | PROVEN (scoped) | Owner decision 2026-12-18. Limit: First Slice operations on one connection. It is not the literal `ON CONFLICT DO NOTHING`. |
| B12 | D-10: connection settings and BEGIN mode | PARTIAL | **PROVEN** (scoped, Q2) | G1a `6124217`, `tdb/drift_gate_durability_test.dart`, group "B12 the app connection": "synchronous FULL, busy_timeout 5000, foreign_keys ON, journal_mode delete, and the recorded SQLite version" and "BEGIN is deferred: after a read only, a lock observer can take the RESERVED lock; after a write it cannot". Limit: this records deferred `BEGIN`, with no minimum SQLite version. Q2 accepts that while there is one connection. |
| B13 | Legacy fields are empty on Drift | PARTIAL | **PROVEN** | G2 `9d43d1e`, `tdb/drift_replay_result_test.dart` "balanceChanges and createdMutationIds stay empty on Drift, first response and replay". The replacement `balanceDeltas` now exists (B7). |

## Gate C: target-version compatibility (status: OPEN)

| # | Criterion (short) | Current | Proposed | Evidence and limits |
|---|---|---|---|---|
| C1 | Root graph is Drift 2.31.0, sqlite3 2.9.4, drift_dev 2.31.0; generator conflict resolved | PARTIAL | PARTIAL | **Proven:** G6 `4fa8cf4`, `evidence/PHASE3_G6_CLEAN_CLONE_2026-12-19_root_pubget.txt`: `--enforce-lockfile` succeeded in a clean clone and resolved exactly these three versions; the full suite passed on that graph. `hive_generator` is not in the graph. **Missing evidence:** "Drift code generation on the approved locked graph successfully regenerates `lib/infrastructure/database/wafferly_database.g.dart` in a reproducible manner." `build_runner` / `drift_dev` was not run on the clean graph. This will be proven at the first real schema change. Limit: the Hive adapters cannot be regenerated on this graph. |
| C2 | Canonical schema baseline and fail-closed guard | PROVEN | PROVEN | Existing evidence. The blob is still `af3bf641f42e93afe57a564bbaa1df65d739bfa5` at HEAD. Limit unchanged: the guard checks catalog rows, not every schema object. |
| C3 | Trigger and view behaviour | PARTIAL | **PROVEN** | G1b `7bc3ecf`, `tdb/schema_trigger_guards_test.dart`: group "C3 trigger rejections" covers the remaining 39 triggers, so all 59 are tested. "coverage: these cases plus the existing tests name every trigger of the baseline exactly once" checks the list. Group "C3 view posted_ledger_entries" covers the only view. |
| C4 | Fresh database creation, seeds and integrity | PROVEN | PROVEN | Existing evidence. Also checked on Android in G5. |
| C5 | Versioned migration support | MISSING | **PROVEN** (mechanism only, Q7) | G4 `36122c5`, `tdb/wafferly_database_migration_test.dart`: "fresh V2: user_version is 2 after the first open and after reopen; reopening does not migrate again"; "V1 with an Expense and an Opening Balance upgrades to version 2 and keeps every row and schema object; reopening does not migrate again"; "on the upgraded file the real Engine replays both V1 operations, accepts a new one, and the new table is usable"; "fresh V2 and upgraded V2 have the same schema objects and the same reference data"; "a failure in the middle of the upgrade leaves version 1 with no new table and every row; V1 still opens, and a retry upgrades". Stricter row comparison: `36d95fa`. Limit: version 2 is a test-only subclass. No production migration exists, so none is proven. |
| C6 | Android run on the Phase 3 baseline | MISSING | **PROVEN** (x86_64 emulator, Q5) | G5 `da6705f`, `evidence/PHASE3_G5_EMULATOR_RUN_2026-12-19.txt`: Android 14 (API 34), SQLite 3.52.0. Run 1: PASS 25/25. Run 2 after force-stop: the first attempt FAILED (two BEGIN lines after the PC went into standby); the repeat with the same APK PASSED 25/25, and the Owner accepted it. The committed entrypoint matches the recorded SHA-256. Limit: not evidence for arm64 phones. |
| C7 | Backup and restore (with encryption and downgrade, D-6) | MISSING | **DEFERRED-PUBLIC-RELEASE** | Owner decision 2026-12-18 and D-6. Still no code or test. The label moves the work to its gate; it does not mean the work is done. |
| C8 | Hive removed after the approved cutover, or generator coexistence proven | PARTIAL | PARTIAL | Unchanged. `hive_generator` is gone (C1), but Hive is still in the app build and is the source of truth. This row stays PARTIAL until Hive is actually removed after an approved cutover. |

## Owner decisions kept

- **A9 and B11 (2026-12-18):** accepted as First Slice equivalents for Expense and Opening Balance on the single-connection architecture. Not a general rule.
- **B6:** independent SQLite connections are N/A-FIRST-SLICE.
- **C6:** a prerequisite for Development Cutover, not for Public Release only.
- **C7:** backup, restore, encryption and downgrade are Public Release gates.
- **A and B (2026-12-19):** the Owner closed both gates for the First Slice only: Expense and Opening Balance on one shared app database connection. Any additional financial operation type or a second app database connection reopens both gates for validation. Gate C remains OPEN.

## External review (ChatGPT): G5 and G6

Both were **accepted**, with these limits:
- Android evidence is x86_64 only.
- The package's indirect dependencies are unlocked.
- The root analyzer baseline is still 776 issues, including 262 errors. In the G6 output all 262 are in side projects: `packages/wafferly_storage` (210), `tools/drift_231_probe` (39) and `drift_probe` (13). None is in the app's `lib/` or `test/`. With its own dependencies resolved, `packages/wafferly_storage` has no issues.
- Hive remains the source of truth.

A review acceptance does not close a gate.

## What still blocks Development Cutover outside the gates

### Must be resolved before cutover

| Item | What is missing |
|---|---|
| (a) | Real time zones with daylight saving, including `Africa/Cairo`. Needs an Owner decision on a dependency. |
| (b) | Mapping from Hive category ids to Drift `categories` rows. |
| (c) | Mapping from `actor_member_id` to Drift `members` rows. |
| (d) | Domain guards that read Drift, including sufficient balance. The current balance guard reads Hive. |
| (f) | A trusted application source for the Principal. B10 checks the Principal it is given but cannot tell whether it is genuine. |
| (h) | Creating the system Ledger Accounts (Expense, Opening Balance Equity) for each Book and currency. Tests insert them by hand today. |
| (i) | A decision on Hive `moneyBorrowed` Accounts. Drift rejects them today. |
| (l) | A typed Guard conflict. The service still recognises a conflict by the start of an error text (`db/drift_account_opening_service.dart:776`). |
| (m) | After a race replay, the in-memory trace lists the Planner's unused Transaction id instead of the stored one. |
| Operation coverage | Not a lettered item. The Drift path supports only Expense and Opening Balance and refuses every other operation kind. The Owner approved A/B closure for this limited First Slice only on 2026-12-19; any additional operation type reopens both gates for validation. The operation scope required for a broader Development Cutover remains to be decided. |
| Database open time | Opening took 6.2 s against the 10 s limit on a loaded emulator (G5, repeated run). On timeout the app continues without Drift, which is harmless only while Hive is the source of truth. Measure on a real phone; this needs separate Owner approval. |

**Earlier open items no longer listed:** within the documented scope, (e) is covered by A8, and (g) and (j) by G3 for an owner-only Book (Q3 accepts that no creator is recorded for zero and not-entered Accounts). (k) remains closed by OD-06.

### Before the first real schema change

From G4, required whenever the production schema first moves past version 1:
1. Run the migration in its own transaction.
2. Set `user_version` inside that transaction.
3. Fix the hard-coded `PRAGMA user_version = 1` in `onCreate` (`db/wafferly_database.dart:86`).
4. Test the real migration. C5 proves the mechanism only.

The same change must also supply the evidence missing from C1: a reproducible regeneration of `lib/infrastructure/database/wafferly_database.g.dart` on the approved locked graph.

### Before Public Release

- arm64 evidence (C6 is x86_64 only).
- Backup, restore, encryption and downgrade (C7).

### Open decision, not a blocker by itself

- **Lock file for `packages/wafferly_storage`:** it is git-ignored, so a later clean clone may resolve other indirect versions. Committing one would be a separate change.

## Wording fix applied with this record (documentation only)

Git tracks the G5 entrypoint as `Tool/device_gate/phase3_device_check.dart` (capital T), because the `Tool/` folder already existed. The plan and the G5 evidence said `tool/`. Windows treats both as the same folder; a case-sensitive system does not.

- `PHASE3_GATE_CLOSING_PLAN_2026-12-18.md` §7: both references now say `Tool/device_gate/`.
- `evidence/PHASE3_G5_EMULATOR_RUN_2026-12-19.txt`: the `Entrypoint:` line is corrected and has a short casing note. The recorded build command is unchanged, because it shows what was actually run.
- The folder was not renamed.

## Owner decision recorded 2026-12-19

The Owner selected the First Slice closure option and expressly accepted:

1. **Gate A — CLOSED for the First Slice only:** atomicity evidence applies to Expense and Opening Balance on one shared app database connection.
2. **Gate B — CLOSED for the First Slice only:** durable-idempotency evidence applies to Expense and Opening Balance on one shared app database connection.
3. **Automatic re-opening condition:** adding any further financial operation type or introducing a second app database connection reopens both A and B for validation. No expanded scope may rely on the existing closure until the additional tests are complete and reviewed.
4. **Gate C remains OPEN.** The C1, C8 and C7 row labels above remain proposals; this decision neither accepts a closure for C nor changes its evidence.

This is a scoped gate-status decision only. It does not authorise production cutover, removal of Hive, schema or dependency changes, or any change to the current source of truth.

## Not authorised by this record

- No Development Cutover is authorised. Hive remains the production app's source of truth.
- No schema, application code, dependency, test or migration change is authorised.
- The blockers listed above remain in force. Gate C remains OPEN.
