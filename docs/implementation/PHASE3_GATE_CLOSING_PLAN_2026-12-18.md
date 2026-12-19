# Phase 3 Gate-Closing Plan

**Date:** 2026-12-18
**Status:** Revision 2, APPROVED by Owner 2026-12-18, including Q2-Q9 as recommended. Chunks are executed one at a time, each stopping before commit.
**Base:** branch `phase3/uow-gates-20261217` @ `874643a`
**Inputs:** `PHASE3_GATE_STATUS_2026-12-18.md`; `D13_IDEMPOTENT_REPLAY_RESULT_CONTRACT_20261111.md` §3, §5, §7, §8

**In scope:** A3, A6, A7, A8, B3, B4, B8, B9, B12, C3, C5, C6, plus code for B7 and B10.
**Out of scope:** C7, encryption and downgrade (Public Release), Hive removal, new operation types, wiring Drift into the app.

Paths are shortened: `db/` = `lib/infrastructure/database/`, `tdb/` = `test/infrastructure/database/`.

## 1. Order and result

| Chunk | Content | Production code | Schema / SQL file / trigger change |
|---|---|---|---|
| **G1a** | A3, A6, A8, B3, B4, B12 | None | None |
| **G1b** | C3, and the schema half of B8 | None | None |
| **G3** | B10 owner-only access | Yes | None |
| **G2** | B7, B9, and the code half of B8 | Yes | None |
| **G4** | C5 migration harness | None (test-only) | None; any production change is flagged in §6 |
| **G5** | C6 emulator run | None | None |
| **G6** | A7 clean-checkout run | None | None |

**Changes I recommend to the proposed order:**

1. **Split G1.** G1a tests financial behaviour; G1b adds about 45 schema tests. They are easier to review apart.
2. **Do G3 before G2.** D-13 §5 step 1 puts authorization before any replay result, so the richer result should never exist without the check. G3 also rewrites the tests that use a second Principal, which G2 would otherwise touch twice.
3. **B8 is not test-only.** D-13 §5 step 9 requires a completeness check before commit, and the coordinator has none. The check needs the same reader as B7, so it belongs in G2.

Each chunk is its own commit, after the full test suite passes and `flutter analyze` shows no new entries. If a new test exposes a defect in the schema or in code outside its chunk, work stops and the Owner decides.

## 2. G1a: atomicity, durability and conflict tests (test-only)

**Files:** new `tdb/drift_gate_atomicity_test.dart` (A3, A8) and `tdb/drift_gate_durability_test.dart` (A6, B3, B4, B12). A small shared fixture, `tdb/support/drift_engine_fixture.dart`, adds "close and reopen the same file". A child-process helper, `tdb/support/crash_child.dart`, serves B4 only. Existing test files stay as they are.

| Item | What to add | Risk |
|---|---|---|
| **A3** | One failure after each write, using TEMP triggers that exist only on the test connection. Every case asserts unchanged row counts, no Receipt, and that the same key then succeeds. **Expense, 8 stages:** Receipt, draft Transaction, draft Journal, entry 1, entry 2, Journal posting, Transaction posting, result row. **`openAccount`, 12 stages:** Ledger Account, Account, Tracking Start, then the same 8 plus Opening Balance details. Also one COMMIT failure inside `openAccount` itself. | Low. The COMMIT case needs a trigger that breaks a deferred FK; if that proves impractical, 8.0-4 remains the evidence. |
| **A6** | After a success and after a failure: close, reopen with a new holder, re-query all rows, `foreign_key_check`, `integrity_check`. Expense and positive Opening Balance. | Low |
| **A8** | Two separate cases, Expense and `openAccount`, both failing in the **real** `saveRecord` check. See "A8 detail" below. | Medium. The factory offers no injection point, so the test composition must mirror it. No production hook is added. |
| **B3** | Same key, one changed field at a time, zero new rows. Expense: source Account, category, currency, time. Positive Opening Balance: time. | Low. For Opening Balance, time is caught by the Tracking Start comparison before the fingerprint; the test asserts the conflict, not which layer raised it. |
| **B4** | Replay after close and reopen, for Expense, positive, `zero_confirmed` and `not_entered`; also a conflict after reopen. Real process kill, before and after commit, using a child process. See "B4 detail" below. | Medium. It depends on killing a process reliably on Windows. |
| **B12** | On the app connection: `synchronous` = 2 (FULL), `busy_timeout` = 5000, `foreign_keys` = 1, `journal_mode` = `delete`, and `sqlite_version()` recorded. BEGIN is deferred, shown with a lock observer. See "B12 detail" below. | Low. This records current behaviour. Drift >= 2.34 will change the BEGIN result, and the test must then be updated on purpose. |

### A8 detail

The test builds the Engine from its public parts and gives its Guard a thin wrapper around the real `DriftIdempotencyStore`. On `saveRecord` the wrapper:
1. saves the SQL of `idempotency_receipt_no_update`, drops that trigger **in the isolated temp database only**, and changes the stored `request_fingerprint`;
2. calls the real `saveRecord`;
3. in a `finally` block, restores the fingerprint and recreates the trigger from the saved SQL.

**Proof that the real check fired:** the wrapper never throws an exception of its own. It records what the real store threw and lets it pass through. The test requires `DriftIdempotencyIntegrityException` with reason `receipt_missing_after_commit`. A control run without tampering must succeed.

| Case | When the check runs | Expected |
|---|---|---|
| **Expense** | After COMMIT | The data is committed, yet the first response is a failure. A retry replays the saved result, with no duplicate rows. |
| **`openAccount`** | Inside the outer transaction, before its COMMIT | The whole unit rolls back: no Account, Ledger Account, Tracking Start, Receipt or financial row. The trigger and Receipt changes roll back too. A retry is a new creation, not a replay. |

The sibling reason `result_mismatch_after_commit` is not forced here.

### B4 detail: child process

**The helper** is a small Dart script started with `Process.start`. It uses the raw `sqlite3` package only. It is a test instrument: it never imports `WafferlyDatabase`, the holder or the Engine. The parent closes its own database before starting it, so only the helper has the file open.

**Its data:** the parent first runs the Expense through the real Engine on a twin database, and passes those exact rows to the helper. The helper writes them in the coordinator's order. The stored fingerprint and ids are therefore real, not typed by hand.

| Case | Helper | After the kill, the parent verifies |
|---|---|---|
| **(a) Before commit** | Writes the rows in an open transaction with a very small page cache, so changes reach the disk early. Prints `READY` and waits. | Before the kill: the journal file is not empty and the database file has changed, otherwise the test fails as not meaningful. After reopening the original file: no partial rows, no Receipt, `integrity_check` = ok, and the same key then runs as new. |
| **(b) After commit** | Writes the rows, commits, prints `COMMITTED`, and is killed before returning any response. | The real Engine retries with the same operation identity: Replay with the stored transaction id, and no row added. |

**What B4 proves:** SQLite process-crash recovery, and replay through the real Engine. It does **not** kill the process while the Wafferly coordinator itself is executing. A3 provides the application-level failure-injection coverage.

**Killing it on Windows:**
- `Process.kill` ends the process immediately there, with no cleanup code.
- `dart.exe` starts a second process, `dartvm.exe`, which is the one holding the file. The helper therefore prints its own process id. The parent kills **that id**, waits for exit with a time limit, and confirms the process is gone before reopening the file.
- Only processes started by the test are killed.

**If it cannot be killed reliably** (time limit reached, process still present, or file still locked): the test fails, work stops, and the result is reported. There is no fallback to a simulated crash and no skip.

**Feasibility:** a scratch probe outside the repository passed once for each case on this PC. Before commit, the file had grown and a journal existed; after the kill, SQLite rolled back to the original row with `integrity_check` = ok. After commit, all rows survived.

### B12 detail: lock observer

The observer is one raw `sqlite3` connection opened by the test on the same file, with `busy_timeout` 0. It is a test-only lock observer, not an app connection.

1. The app connection opens a transaction and only reads.
2. The observer runs `BEGIN IMMEDIATE`, which takes SQLite's RESERVED (write-intent) lock. Success proves the app's transaction did not hold that lock, so its BEGIN was deferred. An immediate BEGIN would give `SQLITE_BUSY`.
3. The observer runs `ROLLBACK` at once and closes. It never writes a row and never commits.
4. The app transaction then finishes normally.

This proves the BEGIN mode only. It is not evidence for financial operations over two connections, which stay N/A-FIRST-SLICE (B6).

## 3. G1b: trigger and view behaviour (test-only)

**File:** new `tdb/schema_trigger_guards_test.dart`, using the existing `tdb/support/schema_fixture.dart`.

**C3.** One rejected write per trigger, asserting that trigger's own message and that the row is unchanged. The 39 untested triggers:

| Group | Triggers |
|---|---|
| Receipts and results (4) | `idempotency_receipt_no_update`, `idempotency_receipt_no_delete`, `idempotency_transaction_no_update`, `idempotency_transaction_no_delete` |
| Transactions (6) | `transaction_insert_must_be_draft`, `transaction_post_requires_journal`, `transaction_frozen_after_journal_post`, `transaction_immutable_when_posted`, `transaction_no_delete_when_posted`, `transaction_operation_identity_immutable` |
| Journals and entries (5) | `journal_insert_must_be_draft`, `posted_journal_immutable`, `posted_journal_no_delete`, `ledger_entry_draft_only_update_validation`, `ledger_entry_immutable_after_post_delete` |
| Opening Balance and Reconciliation (6) | `opening_balance_currency_guard`, `opening_details_immutable_after_post`, `opening_details_no_delete_after_post`, `tracking_start_positive_result_guard_insert`, `reconciliation_details_immutable_after_post`, `reconciliation_details_no_delete_after_post` |
| Corrections and Invalidations (6) | `financial_corrections_no_update`, `financial_corrections_no_delete`, `financial_invalidations_no_update`, `financial_invalidations_no_delete`, `correction_terminal_source_guard`, `invalidation_terminal_source_guard` |
| Accounts and ledger mapping (5) | `account_ledger_currency_insert`, `account_ledger_currency_update`, `account_system_identity_immutable`, `ledger_account_mapping_nature_insert`, `ledger_account_mapping_update_guard` |
| Reference and identity (7) | `book_id_immutable`, `principal_id_immutable`, `currencies_identity_scale_immutable`, `chart_account_no_update`, `chart_account_no_delete`, `category_system_identity_protection`, `category_system_no_delete` |

**View `posted_ledger_entries`:** includes entries only when both the Journal and the Transaction are posted; excludes entries of a draft Journal and of a posted Journal whose Transaction is still draft.

**B8, schema half:** reject an ordinal gap, a first ordinal other than 1, a Transaction linked twice, a result whose operation id differs from its Transaction's, posting without a posted primary Journal, and a second primary Journal. Rules already tested are mapped in §5 and not repeated. Also cover the untested rules in `journal_posting_validation` (Expense direction, Opening Balance mismatch, primary Journal without a matching draft Transaction).

**Risk:** medium. Some triggers overlap, so one can hide another. Those cases drop the overlapping trigger in the temp file only, as the existing tests do. A trigger that cannot fire at all is reported, not "fixed".

## 4. G3: owner-only `BookAccessPolicy` (B10)

**Rule (D-4):** `principal_id == books.owner_principal_id`, with no Membership or Member fallback.

| File | Change |
|---|---|
| new `db/drift_book_access_policy.dart` | One small class that reads the Book's owner and returns allowed, denied or Book not found. No general permission framework. |
| `db/drift_financial_engine_factory.dart` | Creates the policy. `DriftFinancialEngine.execute` checks it **before** the Engine and its Guard, so a denied request can neither replay nor share an in-flight result. |
| `db/drift_account_opening_service.dart` | Checks it in the existing Book read at the start of `_openInTransaction`, before stored state is classified. This covers positive, `zero_confirmed` and `not_entered`, for creation and replay. |
| `test/architecture/drift_engine_factory_boundary_test.dart` | Adds the new file and construction rule. |

**Results:** `OperationRejected` / `DriftAccountOpeningRejected` with the fixed reason `book_access_denied`. No Receipt, Account or result detail is returned.

**Tests:** new `tdb/drift_book_access_policy_test.dart`. A non-owner is denied for new execution, stored replay, in-flight request and all three opening states, with zero rows written. The owner is unaffected. An owner of Book A is denied on Book B.

**Existing tests that must change:** those where `p2` acts on `p1`'s Book now expect a denial instead of a conflict (two in `drift_financial_engine_test.dart`, at least one in `drift_account_opening_test.dart`), and the non-existent-Principal test. The Guard's own Principal comparison stays, and is still tested at component level.

**Risk:** medium. This closes open item (j), and the isolation half of (g); no creator is recorded (Q3). It does **not** make the Principal trustworthy: that is open item (f), at wiring time.

## 5. G2: D-13 replay result (B7, B9, B8 code half)

**Result types.** New `lib/financial_engine/results/financial_operation_replay_result.dart`, pure Dart, exactly as D-13 §3: `FinancialOperationReplayResult`, `CreatedTransactionResult`, `AccountBalanceDelta`.

**How it travels.** `OperationSucceeded` gets one optional field, `replayResult`, which is null on the Hive path. The Guard and Engine already pass this object through unchanged, so neither is edited. The legacy `summary` stays as it is, as D-13 §3.3 requires.

| File | Change |
|---|---|
| `lib/financial_engine/results/operation_result.dart` | The optional field. This is the only shared file touched. |
| `db/drift_idempotency_store.dart` | One reader rebuilds the result from stored rows. `findRecord` returns it; `saveRecord` compares the full result, not only ids. |
| `db/drift_operation_persistence_coordinator.dart` | After the result row is written and before commit, calls the same reader. Any incompleteness throws and rolls back. `persist` returns the full result, so the first response and every replay have the same shape. |

**`primaryJournalId`:** the one posted Journal with role `primary` for each created Transaction. None, several or unposted is an integrity failure.

**`balanceDeltas`:**
- Source: posted entries of this operation's Transactions, in their primary Journals only. A later reversal Journal therefore cannot change an old result.
- Accounts: only Ledger Accounts linked to a user Account. Expense and Equity totals are never returned.
- Sign: from `chart_accounts.normal_side`. Debit-normal is debit minus credit; credit-normal is credit minus debit.
- Arithmetic: summed per (Account, currency) with `BigInt`; out of range is a failure. No `double` anywhere.
- Order: by Account id, then currency, so results compare exactly.

**Completeness check (B8).** Before commit, and again on every replay, the reader loads two full sets for the identity `(book_id, operation_namespace, operation_id)`: the Transactions created under it, and its rows in `idempotency_transactions`. It requires that:
- every created Transaction has exactly one result link, including any Transaction the coordinator did not expect;
- every linked Transaction belongs to the same Receipt identity;
- there is at least one result, and ordinals run 1 to N without gaps;
- every Transaction is posted and has exactly one posted primary Journal.

Checking only the linked rows would miss a created but unlinked Transaction. No schema rule prevents that case today.

**Tests:** new `tdb/drift_replay_result_test.dart`, plus the Hive cases in `test/financial_engine/durable_idempotency_pipeline_test.dart`.

| Item | Cases |
|---|---|
| **B7, Drift** | The first response and **every** replay (same Engine, new Engine, after reopen, and the coordinator's own race re-read) carry the same **non-null** `replayResult`, compared field by field, for Expense and positive Opening Balance. Expense gives a negative delta on an asset; asset and loan openings both give a positive delta. Two Transactions and two currencies in one operation are tested on the reader with hand-written rows, since no First Slice operation creates them. |
| **B7, Hive** | `replayResult` is **null** on the first response and on replay. The legacy summary and stored Hive record are unchanged, and all existing Hive tests pass without edits. |
| **B7, overflow** | Balance-delta aggregation (D-13 §3.2): entries that are each valid but whose exact `BigInt` sum for one (Account, currency) is out of range, in both directions. The read must fail. The sum is never wrapped, rounded or clamped. A sum exactly at the limit still succeeds. |
| **B9** | Run an Expense, run a second one, then replay the first: its original delta returns, while the balance computed from posted entries has changed. Repeat after reopen. |
| **B8** | Each fails before commit and leaves zero rows: a created but unlinked Transaction, a Receipt without a result, a missing or unposted primary Journal, an ordinal gap. The same states fail closed on replay. Test-only TEMP triggers inject the fault; a schema trigger is dropped in the temp file where it would fire first. |
| **B13 (small extra)** | Assert that the legacy fields stay empty on Drift. |

**Identity rules already covered by named tests** (first four rows in `tdb/schema_catalog_constraints_test.dart`):

| Rule | Existing test |
|---|---|
| A Transaction must match a Receipt of the same identity | "negative: unregistered namespace rejected (receipt guard first)"; "negative (FK edge isolated: receipt guard dropped on this temp file): rejected by the composite FK" |
| A result must reference a posted Transaction of the same identity | "negative: unregistered namespace rejected (result guard), then by FK alone" |
| A result cannot link a Transaction of another namespace | "negative: cross-link - result namespace differs from its Transaction namespace (both registered)" |
| A positive Tracking Start needs its result at COMMIT | "negative: registered namespace without a D-13 result fails at COMMIT (deferred FK), leaving nothing behind" |
| A Receipt without a result fails closed on replay | `tdb/drift_financial_engine_test.dart`: "a Receipt without a result fails closed and is not re-run" |
| **Not covered today** | Different operation id in the same namespace, Transaction linked twice, and ordinal gap (all G1b); created but unlinked Transaction (G2) |

**Risk:** highest in this plan, because it changes what a successful operation returns. No stored data changes, so `result_version` stays 1 (Q4). The Hive path must show no behaviour change in the full suite.

## 6. G4: versioned migration harness (C5)

**File:** new `tdb/wafferly_database_migration_test.dart`. A test-only subclass of `WafferlyDatabase` sets version 2 and adds one table; an existing test already subclasses the database this way.

**Cases:**
- **Fresh V2: `PRAGMA user_version` must equal 2.** This is an explicit pass/fail assertion, read after the first open and again after reopen.
- Upgrade a V1 file containing an Expense and an Opening Balance: version 2, and every row kept.
- Fresh V2 has the same schema objects as upgraded V2.
- A failure mid-upgrade leaves version 1 and no new table.
- Reopening V2 does not migrate again.

Everything runs on local files, with no network. If the fresh V2 assertion fails, C5 stays open and work stops, because the fix would be in production code.

**What this proves:** the mechanism works with our schema and startup checks. It does **not** prove a production migration, because none exists.

**FLAGGED, not included; each needs a separate Owner decision:**
- Any change to the production `schemaVersion` or a production `onUpgrade`.
- `onCreate` hard-codes `PRAGMA user_version = 1` (`db/wafferly_database.dart`). Drift 2.31.0 writes the real version after the open callbacks, so the assertion above is expected to pass. The hard-coded line is still wrong for any future version and must be corrected with the first real schema change.
- A committed V1 schema snapshot from `drift_dev`, which is codegen and a Phase 2 open item.

**Risk:** low for the harness.

## 7. G5: Android emulator run (C6)

**Recommendation: a standalone diagnostic app entrypoint**, not an `integration_test` run. New file: `Tool/device_gate/phase3_device_check.dart`. It is **not** an integration_test suite and is not reported as one.

| Option | Assessment |
|---|---|
| **Standalone entrypoint (recommended)** | Built as a normal APK and started with `adb`. No Flutter device tool is involved, so nothing can uninstall the app. The result is one explicit line in logcat. |
| `flutter drive --use-existing-app` | Supported, and in this Flutter version it does not uninstall an app it did not install. But it needs a driver file, the app's debug address and port forwarding. Without that one flag, `flutter drive` installs the app itself and **uninstalls it** at the end. |

**What it checks:**
- On the app's own database path, through a holder: 22 tables, 18 indexes, 59 triggers, 1 view; 6 currencies, 7 chart accounts, 16 account types, 2 namespaces; the connection settings; `integrity_check` and `foreign_key_check`. Nothing financial is written there.
- In a separate temporary database file: one Expense and one Opening Balance, then close, reopen and replay.

**Markers.** The build receives a unique run id and the commit hash through `--dart-define`. The app prints:

```
[wafferly.gate] BEGIN run=<id> commit=<hash> pid=<pid> existed_before=<bool>
[wafferly.gate] CHECK <name> PASS|FAIL run=<id> pid=<pid>
[wafferly.gate] RESULT PASS|FAIL run=<id> pid=<pid> checks=<passed>/<total>
```

**Expected CHECK names (25):**
- App database: `db_opened`, `user_version`, `foreign_keys`, `synchronous`, `busy_timeout`, `background_isolate`, `tables`, `indexes`, `triggers`, `views`, `currencies`, `chart_accounts`, `account_types`, `operation_namespaces`, `integrity_check`, `foreign_key_check`.
- Temporary database: `fin_db_opened`, `fin_opening_balance`, `fin_expense`, `fin_reopened`, `fin_opening_balance_replay`, `fin_expense_replay`, `fin_no_duplicate_rows`, `fin_integrity_check`, `fin_foreign_key_check`.

**PASS requires all of these, for this run id and process id:**
- exactly one BEGIN line and one RESULT line, and it says `RESULT PASS`;
- **each expected CHECK name appears exactly once, with PASS.** A matching total alone is not enough;
- no CHECK name outside the list, and `checks=25/25`.

Any exception prints `RESULT FAIL`. A missing or repeated line, a timeout or an old run id counts as FAIL, so a crash or a run that never started cannot look like a pass.

**Procedure:**
1. Use a dedicated, empty emulator (Q5). This PC already has the Android 14 x86_64 image.
2. Disconnect every phone. `adb devices` must list only `emulator-…`; otherwise stop. Every command uses `adb -s emulator-…`.
3. Build: `flutter build apk --debug -t Tool/device_gate/phase3_device_check.dart` with the two `--dart-define` values.
4. Install only with `adb -s emulator-… install -r -t`. If it fails, stop.
5. First launch with `adb -s emulator-… shell am start`. Read the markers; `existed_before` must be `false`.
6. `am force-stop`, then launch again. Expect a new process id, `existed_before=true` and `RESULT PASS`.
7. Save the full marker output and SQLite version in `docs/implementation/evidence/` as `.txt`.

**Existing file:** `integration_test/wafferly_database_device_test.dart` changes only from 20/54 to 22/59, so that it is no longer wrong. It is not run on a device and is not the C6 evidence.

**Never:** the Owner's phone, Clear App Data, any uninstall, or `flutter run`, `flutter install`, `flutter test` or `flutter drive` on a device. If an old 20/54 database is present, the app correctly refuses it: stop and use an empty emulator.

**Risk:** medium. x86_64 evidence does not cover arm64 phones.

## 8. G6: clean-checkout run (A7)

Runs last, on the commit that contains G1 to G5.

1. Fresh `git clone` from origin into a short path such as `D:\wg6`. Three tracked files have very long, corrupted names, so a long path could break the checkout.
2. Record the commit, `flutter --version` and the `pubspec.lock` hash.
3. `flutter pub get --enforce-lockfile`, in the clone only. It also generates the ignored localization files. **This needs approval, because `pub get` is currently forbidden** (Q6).
4. Run `flutter analyze`, then `flutter test`, at the root and in `packages/wafferly_storage`. T12 there remains a known skip.
5. Keep the full output with exit codes as `.txt` in `docs/implementation/evidence/` (`*.log` is ignored by git). Replace the Windows user name in paths before committing.

**Risk:** low. No code generation is expected, because the Drift `.g.dart` file is committed.

## 9. What closing these items does not do

- No gate closes automatically. After G6, a separate docs commit proposes new labels, and the Owner decides.
- Drift cutover stays blocked by the other open items in the Step 4 and 4b plans: time zones including `Africa/Cairo` (a), category and member mapping (b, c), Drift balance guards (d), trusted Principal (f), system Ledger Account provisioning (h), `moneyBorrowed` (i), typed Guard conflict (l) and race-replay trace identity (m).

## 10. Questions for the Owner / advisor

All recommendations below were approved by the Owner on 2026-12-18.

| # | Question | Recommendation |
|---|---|---|
| Q1 | B4: what counts as "process restart"? | **Resolved in review:** a real child process killed before and after commit, plus the emulator force-stop in G5. |
| Q2 | B12: is deferred BEGIN, with `journal_mode=delete` and no minimum SQLite version, accepted for the First Slice? | Yes, while there is one connection. Revisit with the Drift >= 2.34 upgrade. |
| Q3 | B10: does the owner-only check fully close open item (g), although no creator is recorded for zero/not-entered Accounts? | Yes, for an owner-only Book. Recording a creator would need a schema change. |
| Q4 | B7: keep `result_version` at 1? | Yes. The result is derived from rows that already exist. |
| Q5 | C6: create a dedicated empty emulator, and accept x86_64 evidence for Development Cutover? | Yes to both. Consider arm64 evidence before Public Release. |
| Q6 | A7: allow `flutter pub get --enforce-lockfile` in the fresh clone only? | Yes. The run is impossible without it. |
| Q7 | C5: does a test-only harness satisfy Gate C now, with a real production migration proven at the first schema change? | Yes, labelled as mechanism only. |
| Q8 | B7: if a system-origin Account (such as Temporary Debt) is ever affected, should its delta be returned? D-13 says "user Account" only. | No. Return only `account_origin = 'user'`. |
| Q9 | Approve the order G1a, G1b, G3, G2, G4, G5, G6? | Yes. |
