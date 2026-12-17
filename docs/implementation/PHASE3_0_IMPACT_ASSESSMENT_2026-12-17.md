# Phase 3.0 — Impact Assessment (read-only)

**Date:** 17 Dec 2026
**Branch / worktree:** `phase3/uow-gates-20261217` at `D:\wafferly-phase3-20261217`, created from `origin/feature/drift-cutover`
**HEAD:** `1678d12` — "Merge pull request #10 … phase2/drift-integration-20261216" (the PR #10 merge commit is HEAD)
**Scope:** Facts only. No code, schema, test or generated file was changed. This report is not staged or committed.
**Owner input:** enum policy Option C (Hybrid), as stated in the Phase 3.0 request.

Path abbreviations used below:

- **S** = `lib/infrastructure/database/schema/schema_v4_prime86_successor.drift` (the OD-02 baseline, 1,098 lines)
- **DC** = `packages/wafferly_storage/lib/src/database/database_connection.dart`
- **PP** = `packages/wafferly_storage/lib/src/database/pragma_policy.dart`
- **DB** = `lib/infrastructure/database/wafferly_database.dart`
- **H** = `lib/infrastructure/database/wafferly_database_holder.dart`
- **PR** = `docs/implementation/WAFFERLY_HIVE_TO_DRIFT_EXECUTION_PROGRESS_2026-12-11.md`

Baseline inventory (S, confirmed by `test/infrastructure/database/wafferly_database_test.dart:36-41`): 20 tables, 18 indexes, 54 triggers, 1 view.

---

## 1. PRAGMA foreign_keys

**Answer: yes. It is set ON for every connection, including the background isolate, and tests check this.**

How it is set:

- `PP:10-17`: `createPragmaSetup` returns a Drift `DatabaseSetup` callback that runs `PRAGMA foreign_keys = ON`, `synchronous = FULL` and `busy_timeout`. The callback captures only primitives, so it can be sent to Drift's background isolate (`PP:8-9`). Drift runs the `setup` callback each time it opens a native connection, inside the isolate that owns that connection.
- App path: `DC:261-281` `createStorageExecutor` passes that setup to `NativeDatabase.createInBackground(file, setup: setup, readPool: 0)` (`DC:278`) or `NativeDatabase(file, setup: setup)` (`DC:280`). Because `readPool: 0`, the background executor has exactly one connection. No read-pool connection could skip the PRAGMA.
- The shared holder always uses the background isolate: `H:103` (`inBackgroundIsolate = true`) and `H:272-283` (`_defaultDatabaseFactory` → `createStorageExecutor`).
- Storage-foundation path: `DC:110-166` (`openStorageConnection`) uses the same setup (`DC:124-137`).

How it is checked when a connection opens (fail-closed):

- `DB:30-36`: `onCreate` calls `verifyStoragePragmas` before any DDL runs.
- `DB:45-51`: `beforeOpen` calls it on every open.
- `H:153-157`: the holder calls it again after forcing the open.
- `DC:289-304` → `DC:217-236` (`_validateRequiredPragmas`) throws `StorageConfigurationException(setting: 'foreign_keys')` unless the value is 1.

Tests:

| Test | What it proves | Isolate coverage |
|---|---|---|
| `test/infrastructure/database/wafferly_database_test.dart:43-44, 78-87` (A1–A4) | `report.foreignKeys == 1` and `PRAGMA foreign_key_check` is empty on the real app schema | Runs for both `false` and `true` |
| same file `:104-139` (A4) | An orphan `books` insert fails with `FOREIGN KEY constraint failed` on the app schema | Both |
| `packages/wafferly_storage/test/storage_executor_test.dart:142, 177, 213, 225` | foreign_keys = 1 on create and on reopen | Both |
| same file `:232-247` (E4a) | Fail-closed when foreign_keys is off; `onCreate` is never called | Both |
| `packages/wafferly_storage/test/storage_foundation_test.dart:122-160` (T4) | An orphan insert is rejected on a real file | Foreground only |
| same file `:205-243` (T6) | A `disableForeignKeys` fault fails closed and releases the file | Both |
| `test/infrastructure/database/wafferly_database_holder_test.dart:181-207` (H5) | A background executor without the setup fails with `reason=configuration setting=foreign_keys`, with the error unwrapped from `DriftRemoteException` | Background |
| `integration_test/wafferly_database_device_test.dart:40` | `diagnostic.foreignKeys == 1` on an Android device | Background |

Gaps relevant to Phase 3:

- (a) No test checks foreign_keys **inside an open Drift transaction**. This is expected: the PRAGMA is per connection and only takes effect outside a transaction.
- (b) There is no migration path yet. `DB:25-52` has `schemaVersion => 1` and no `onUpgrade`. A table rebuild under SQLite's 12-step procedure needs `foreign_keys = OFF`, set outside any transaction. That conflicts with the current fail-closed policy unless the migration restores the setting and runs `PRAGMA foreign_key_check` before `beforeOpen` checks again. See §3.4 and Question 7.

---

## 2. CHECK lists and what each value means

### 2.1 `accounts.group_code`: S:152

`liquidity`, `investments`, `liabilities`, `receivable`, `savings` (5 values)

### 2.2 `accounts.type_code`: S:153-156

`cash`, `bank`, `wallet`, `debitCard`, `investment`, `gold`, `stocks`, `certificates`, `debt`, `loan`, `creditCard`, `installment`, `lent`, `rosca`, `realSaving`, `savingCircle`, `moneyBorrowed` (17 values)

The group/type/nature mapping is already enforced by a table CHECK at S:181-187:

| group_code | nature_code | type_code values |
|---|---|---|
| liquidity | asset | cash, bank, wallet, debitCard |
| investments | asset | investment, gold, stocks, certificates |
| liabilities | liability | debt, loan, creditCard, installment, moneyBorrowed |
| receivable | asset | lent, rosca, savingCircle |
| savings | asset | realSaving |

Related literals in the same table:

- S:157: `nature_code IN ('asset','liability')`
- S:178-179: `system_key='temp_debt_account'` requires `group_code='liabilities' AND type_code='debt' AND nature_code='liability'`

Dart side:

- `lib/models/account_type.dart:7-44`: the Hive enum has the same 17 values.
- `lib/models/enums/account_type_definition.dart:62-181`: the type → group mapping matches the SQL table above.
- **Divergence:** `account_type_definition.dart:200-212` treats `moneyBorrowed` as a *legacy* type that normalizes to `debt`, and no definition entry exists for it. SQL still accepts `moneyBorrowed` as a first-class liability type. See Question 3.

### 2.3 `transactions.transaction_type`: S:301-304, with shape rules in S:343-355

| Value | Shape rule (S:343-355) | Classification |
|---|---|---|
| `expense` | from = asset, to = NULL, category required | **Money-movement shape.** The name is also the D-13 namespace `expense`. |
| `income` | from = NULL, to required, no category | **Money-movement shape** |
| `transfer` | from and to required and different, no category | **Money-movement shape** |
| `credit_card_charge` | from = NULL, to required, no category. The trigger also requires `to.type_code='creditCard'` (S:380-382, S:429-431). | **Feature/domain name** (Credit Card). The shape is "liability increase with an external counterparty". |
| `initial_balance` | from and to NULL, no category. Detail lives in `opening_balance_details`. | **Feature/domain name** (Opening Balance lifecycle). D-13 namespace is `opening_balance`, a different spelling. |
| `balance_reconciliation` | from and to NULL. Detail lives in `reconciliation_details`. | **Feature/domain name** (Reconciliation; outside D-13; TC-01 still open) |
| `debt` | **No from/to constraint**; only "no category" | **Feature/domain name** (Generic Debt). The shape is not constrained at all. |
| `balance_adjustment` | **No from/to constraint**; only "no category" | **Unclear.** It reads like a generic shape, but the schema constrains nothing about it and no owner is documented. |

**Finding:** the current list is mixed. Three values are pure shapes. Four values (`credit_card_charge`, `initial_balance`, `balance_reconciliation`, `debt`) are domain or feature names. One (`balance_adjustment`) is unconstrained. Option C describes this column as a "small fixed list of money-movement shapes", which does not match its current contents. See Question 2. PR:297 already warns that this CHECK does **not** enable any operation.

---

## 3. What references `type_code`, `group_code`, `operation_namespace`, and the rebuild trigger set

### 3.1 `accounts.type_code` / `accounts.group_code`

| Kind | Object | Location | Uses |
|---|---|---|---|
| Column CHECK | `accounts.group_code`, `accounts.type_code` | S:152, S:153-156 | both |
| Table CHECK | temp-debt system account | S:178-179 | both, plus nature |
| Table CHECK | group/nature/type mapping | S:181-187 | both, plus nature |
| Index | `ix_accounts_book_group_state (book_id, group_code, lifecycle_state)` | S:192 | group_code |
| Trigger #11 | `account_classification_immutable_after_post` (ON accounts) | S:244-252 | UPDATE OF group/type/nature |
| Trigger #13 | `system_account_classification_immutable` (ON accounts) | S:263-272 | both |
| Trigger #15 | `transaction_account_currency_insert` (ON transactions) | S:364-383 | literal `group_code IN ('liquidity','savings')` (S:375), literal `type_code='creditCard'` (S:381) |
| Trigger #19 | `transaction_account_currency_and_semantics_update` (ON transactions) | S:412-432 | same literals (S:424, S:430) |
| View | `posted_ledger_entries` | S:1086-1092 | **none** |

No other table has an FK to `type_code` or `group_code`.

### 3.2 `operation_namespace`

| Kind | Object | Location |
|---|---|---|
| Column + CHECK (non-empty only) | `transactions.operation_namespace` | S:299 |
| UNIQUE / FK | `transactions` UNIQUE (book, ns, op, tx), FK (book, ns, op) → receipts | S:332, S:334-335 |
| Column / UNIQUE / FK | `financial_corrections` | S:544, S:549, S:554-555 |
| Column / UNIQUE / FK | `financial_invalidations` | S:567, S:571, S:574-575 |
| Column + CHECK (non-empty) / **PK (D-2 key)** | `financial_idempotency_receipts` PK (book_id, operation_namespace, operation_id) | S:859, S:866 |
| Column / PK / FKs | `idempotency_transactions` | S:873, S:877, S:879-882 |
| Column / FK / CHECK literal `'opening_balance'` | `tracking_starts.opening_balance_operation_namespace` | S:925, S:935-942, S:945 |
| Partial unique index, literal `'opening_balance'` | `uq_opening_balance_single_result` | S:962-964 |
| Triggers that read it | #16 `transaction_receipt_initiator_guard` (S:386-394), #17 `transaction_operation_identity_immutable` (S:396-403), #20 `transaction_frozen_after_journal_post` (S:436-449), #35 (S:607-615), #36 (S:617-625), #46 `idempotency_transaction_result_guard` (S:885-905), #47 (S:969-997), #48 (S:999-1022), #50 `idempotency_opening_balance_tracking_start_guard` (S:1034-1056) | |
| View | none | |

**Structural note:** every table that carries `operation_namespace` reaches `financial_idempotency_receipts` through a composite FK: transactions, corrections, invalidations, and idempotency_transactions directly; tracking_starts through idempotency_transactions. So **one FK from `financial_idempotency_receipts.operation_namespace` to a namespace catalog governs every namespace value transitively.** Only the receipts table needs rebuilding to add it. The D-2 key (S:866) stays the same.

### 3.3 Which triggers need recreating if `accounts` and `financial_idempotency_receipts` are rebuilt

This was produced by parsing all 54 trigger bodies in S, then checked by reading them.

**A. Triggers defined ON the rebuilt tables.** SQLite drops these with `DROP TABLE`, so they must be recreated. 7 triggers:

| # | Trigger | ON | Lines |
|---|---|---|---|
| 9 | `account_ledger_currency_insert` | accounts | S:224-232 |
| 10 | `account_ledger_currency_update` | accounts | S:234-242 |
| 11 | `account_classification_immutable_after_post` | accounts | S:244-252 |
| 12 | `account_system_identity_immutable` | accounts | S:256-261 |
| 13 | `system_account_classification_immutable` | accounts | S:263-272 |
| 51 | `idempotency_receipt_no_update` | financial_idempotency_receipts | S:1069-1071 |
| 52 | `idempotency_receipt_no_delete` | financial_idempotency_receipts | S:1072-1074 |

The two `accounts` indexes are also dropped and must be recreated: `uq_accounts_system_key_per_book` (S:190-191) and `ix_accounts_book_group_state` (S:192). The receipts table has no explicit index.

**B. Triggers on other tables whose body reads a rebuilt table.** These are not dropped automatically. During the drop → rename window their bodies point at a missing table. 10 triggers:

| # | Trigger | ON | Reads | Lines |
|---|---|---|---|---|
| 14 | `ledger_account_mapping_update_guard` | ledger_accounts | accounts | S:274-294 |
| 15 | `transaction_account_currency_insert` | transactions | accounts | S:364-383 |
| 19 | `transaction_account_currency_and_semantics_update` | transactions | accounts | S:412-432 |
| 23 | `opening_balance_currency_guard` | opening_balance_details | accounts | S:490-500 |
| 24 | `reconciliation_currency_guard` | reconciliation_details | accounts | S:502-511 |
| 42 | `journal_posting_validation` | journals | accounts | S:743-839 |
| 16 | `transaction_receipt_initiator_guard` | transactions | receipts | S:386-394 |
| 35 | `financial_correction_receipt_initiator_guard` | financial_corrections | receipts | S:607-615 |
| 36 | `financial_invalidation_receipt_initiator_guard` | financial_invalidations | receipts | S:617-625 |
| 46 | `idempotency_transaction_result_guard` | idempotency_transactions | receipts | S:885-905 |

**Total: 17 of 54 triggers.** Group A (7) must be recreated. Group B (10) should be dropped and recreated around the swap, or at minimum verified after it. The only view, `posted_ledger_entries`, reads neither table, so it is not affected.

### 3.4 Rebuild mechanics: risks to prove with a probe, not assume

1. **FK window.** Child tables reference `accounts` and the receipts table with `ON DELETE RESTRICT`: transactions, opening/reconciliation details, ledger_accounts, tracking_starts, corrections, invalidations, idempotency_transactions. Per the SQLite foreign-key documentation, with `foreign_keys = ON` a `DROP TABLE` runs an implicit `DELETE FROM` that can violate those constraints. The documented 12-step procedure therefore sets `foreign_keys = OFF`, outside a transaction, and runs `PRAGMA foreign_key_check` before commit. This interacts with the fail-closed check at `DB:45-51` (see §1 gap (b)).
2. **Rename and dangling trigger bodies.** On the bundled SQLite version, with `legacy_alter_table` OFF, check whether `ALTER TABLE … RENAME` fails or rewrites while group-B triggers point at a dropped table. I have not verified this in this session; a probe is required.
3. **Drift `TableMigration` / `alterTable`.** Check what Drift 2.31.0 recreates. My understanding is that it covers only indexes and triggers ON the altered table, which is group A, not group B. Not verified in this session.
4. **Current data at risk is minimal.** Repository search shows no writer into Drift tables other than the seeds (`WafferlyDatabase` is referenced only by DB, H, `lib/main.dart:404` and tests). Existing schema-v1 files, including the Phase 2 device-gate file, should therefore hold only the 6 currencies and 7 chart accounts. The rebuild would run on empty `accounts` and receipts tables. The mechanics still need proof.
5. **Fresh installs need no rebuild.** `onCreate` (`DB:30-44`) would simply create the new schema. A rebuild applies only to upgrading existing v1 files.

---

## 4. The 8 NEEDS TEST triggers

The classification source is PR:105-158 (the table at rows 19, 24, 35, 36, 39, 42, 48, 49) and the follow-up list at PR:158. OD-02 condition 2 says these must be tested before their domains are enabled (`docs/implementation/OD-02_SCHEMA_AUTHORITY_DECISION_PACKET_2026-12-14.md:35`).

| PR # | Trigger | Table / event | What it guards | Existing test |
|---|---|---|---|---|
| 19 | `transaction_account_currency_and_semantics_update` (S:412-432) | transactions, BEFORE UPDATE OF type/from/to/currency/amount, WHEN draft | Re-applies the insert-time currency match and semantic rules: Expense source must be a liquidity/savings asset, Income target an asset, Card Charge target a creditCard liability | **None.** The probe's "ordinary Expense source" scenario 16 (`tools/drift_231_probe/bin/run_prime86_successor_probe.dart:1136, 1424`) exercises the INSERT trigger #15, not this UPDATE trigger. |
| 24 | `reconciliation_currency_guard` (S:502-511) | reconciliation_details, BEFORE INSERT | Detail must belong to a `balance_reconciliation` transaction, with currency matching both the transaction and the target account | **None.** Tied to TC-01: `amount_minor = abs(difference_minor)` is not enforced. |
| 35 | `financial_correction_receipt_initiator_guard` (S:607-615) | financial_corrections, BEFORE INSERT | Correction must match its operation receipt (book, namespace, op_id) and initiating principal | **None** |
| 36 | `financial_invalidation_receipt_initiator_guard` (S:617-625) | financial_invalidations, BEFORE INSERT | Same as #35 for invalidations | **None** |
| 39 | `ledger_entry_immutable_after_post_insert` (S:704-710) | ledger_entries, **BEFORE UPDATE** (the name says insert) | Blocks updating an entry whose journal is posted | **None** |
| 42 | `journal_posting_validation` (S:743-839) | journals, BEFORE UPDATE OF status draft→posted | At least 2 entries; balanced per currency; primary/reversal/replacement role rules; Expense, Opening Balance and Reconciliation direction branches | **Partial, probe only:** Expense direction (scenarios 13/14), asset Opening Balance (5), liability Opening Balance (18). No coverage for the <2-entry rule, imbalance, reversal, replacement, or the reconciliation branch. |
| 48 | `tracking_start_positive_result_guard_update` (S:999-1022) | tracking_starts, BEFORE UPDATE OF state/op refs/identity, WHEN positive_confirmed | A positive state after update must point at the same account's posted Opening Balance D-13 result | **None.** The probe covers only the INSERT trigger #47 (scenarios 6/7). |
| 49 | `tracking_start_account_identity_immutable` (S:1024-1029) | tracking_starts, BEFORE UPDATE OF book_id/account_id | The Tracking Start's book and account cannot change | **None** |

**Where tests run today:** the only behavioural trigger evidence is the standalone probe `tools/drift_231_probe/bin/run_prime86_successor_probe.dart` (20 scenarios, `NativeDatabase.memory`). It is not part of `flutter test` or `dart test`. Under `test/`, the app suite checks only inventory, seeds, foreign_keys and integrity (`test/infrastructure/database/wafferly_database_test.dart`). No message from any of the 8 triggers appears in `test/`, `integration_test/` or `packages/`.

Two of these triggers are also affected by the Option C rebuild:

- #19 is in group B for `accounts`.
- #35 and #36 are in group B for the receipts table.
- #42 is in group B for `accounts`.

---

## 5. D-13 allow-list: where it is enforced today

**It is not enforced anywhere today.**

- **Defined:** D-13 First Slice = `expense` and `opening_balance` only (PR:202, PR:223, PR:297, PR:372). OD-02 condition 3 requires it to be "enforced in the Engine and tested in Phase 3" (OD-02 packet:36).
- **Database:** only non-empty CHECKs (S:299, S:859). The gap is recorded at PR:156: "this candidate does not constrain them to D-13's closed namespace list". The only namespace literals in S are `'opening_balance'`, in the tracking-start CHECK and guards (S:945, S:964, S:991, S:1016, S:1036). They restrict Tracking Start linkage; they are not an allow-list.
- **Engine:** there is no namespace concept at all.
  - `FinancialOperationEngine.execute` (`lib/financial_engine/engine/financial_operation_engine.dart:55-75`) keys idempotency on a single `context.idempotencyKey` string (`lib/financial_engine/execution_context/execution_context.dart:2`).
  - The key goes into `IdempotencyGuard` (`lib/financial_engine/idempotency/idempotency_guard.dart:26, 35`), which uses an in-memory in-flight map, and is stored in Hive (`hive_idempotency_store.dart:14-21`).
- **Not an allow-list:** `FinancialOperationFingerprint._operationType` (`lib/financial_engine/idempotency/financial_operation_fingerprint.dart:69-89`) maps 13 operation classes to stable strings, including `expense` and `opening_balance`. It is a fingerprint discriminator only and accepts all 13. Using it as the D-13 gate would expand D-13 implicitly.

---

## 6. Existing UnitOfWork / transaction wrapper / Engine code touching Drift

**None of the financial engine touches Drift.**

- `lib/financial_engine/execution/financial_unit_of_work.dart:3-8`: interface `execute(Future<void> Function(FinancialTransactionContext))`.
- `lib/financial_engine/execution/financial_transaction_context.dart:1-4`: only `registerRollback(...)`. This is compensating-callback semantics, not a SQL transaction.
- `lib/financial_engine/execution/memory_financial_unit_of_work.dart:9-64`: the only implementation. It runs rollback callbacks in reverse on error.
- Wiring: `lib/bootstrap/financial_engine_bootstrap.dart:201-203` (`DefaultFinancialExecutor(unitOfWork: const MemoryFinancialUnitOfWork())`). The executor wraps all mutation handlers in it (`lib/financial_engine/execution/default_financial_executor.dart:26`).
- No file under `lib/financial_engine`, `lib/services` or `contracts/` imports `drift`, `sqlite3` or `WafferlyDatabase` (search result: none).
- The only Drift transactions in app code are the atomic `onCreate` (`DB:39-43`).
- Related constraint: `packages/wafferly_storage/test/storage_foundation_test.dart:513-592` (T12, `BEGIN IMMEDIATE`) is **skipped**. Drift 2.31.0 uses a deferred `BEGIN` (skip reason at :592; Phase 2 open item 1). Same-key concurrency under a Drift UoW will run on deferred transactions unless the toolchain is upgraded.

---

## 7. Seeds

`DB:56-79` `seedReferenceData()`, called inside the atomic `onCreate` transaction (`DB:39-43`). Tests check the exact rows (`test/infrastructure/database/wafferly_database_test.dart:75-76`).

**Currencies (6)**, `DB:58-64`:

| code | minor_unit_scale | input_enabled |
|---|---|---|
| EGP | 2 | 1 |
| USD | 2 | 1 |
| EUR | 2 | 1 |
| SAR | 2 | 1 |
| AED | 2 | 1 |
| KWD | 3 | 0 |

**The 7 seeded "accounts" are `chart_accounts` rows** (shared Chart Account definitions, S:128-138), **not** rows in `accounts`. `DB:68-78`:

| chart_account_id | account_class | normal_side | is_system |
|---|---|---|---|
| account_asset | asset | debit | 0 |
| account_liability | liability | credit | 0 |
| expense | expense | debit | 1 |
| income | income | credit | 1 |
| opening_balance_equity | equity | credit | 1 |
| balance_reconciliation_equity | equity | credit | 1 |
| system | system | debit | 1 |

**Consequences:**

- **No seed uses any `type_code` or `group_code`.** `chart_accounts` has neither column. `accounts` is empty after create; per `DB:54-55`, user and system Accounts come from the application bootstrap workflow, which does not exist on Drift yet.
- A new `account_types` catalog would therefore be the **first** seed that uses these codes. Under Option C it would hold 17 rows (16 if `moneyBorrowed` is excluded) plus the group/nature mapping.
- A namespace catalog would add 2 rows (`expense`, `opening_balance`) if it equals D-13.
- `chart_accounts` already shows the pattern for an immutable catalog: no-update and no-delete triggers at S:141-146.

---

## Questions for the Owner

1. **Migration policy for this change.** Phase 2 open item 8 (`PHASE2_COMPLETION_EVIDENCE_2026-12-16.md:118`) is still undecided: edit V1 in place before launch, or use numbered migrations from now on. OD-02 condition 1 says "numbered migration under ADR-087", and ADR-087 §2.3.5 requires Owner approval for any table rebuild. Do the Option C catalogs ship as **schema v2 with `onUpgrade` (a rebuild of `accounts` and `financial_idempotency_receipts`)**, or as an **amended v1 baseline**? The amended baseline would need a documented reset of existing v1 files, which hold only seeds today (§3.4 item 4).
2. **`transaction_type` contents.** The CHECK mixes 3 shapes, 4 feature names and 1 unconstrained value (§2.3). Under Option C, does the current 8-value list stay unchanged for Phase 3, or must it be reduced to true shapes? Reducing it means rebuilding `transactions` and touching triggers #15, #19, #20, #23, #24, #42, #47, #48 and #50. **Recommendation:** leave it unchanged in Phase 3 and record the mismatch.
3. **`moneyBorrowed`.** SQL accepts it as a liability type, but Dart treats it as a legacy alias of `debt` (`account_type_definition.dart:200-212`). Include it in the `account_types` catalog, or exclude it?
4. **Namespace catalog contents.** Should the catalog equal the D-13 list exactly (`expense`, `opening_balance`)? Or should it be a wider governed list, where D-13 membership is a separate Engine-checked fact or flag? Should the catalog also fix the namespace → `transaction_type` relation (`opening_balance` ↔ `initial_balance`)?
5. **Shape of the consistency FK.** Composite FK `accounts(type_code, group_code, nature_code)` → `account_types(type_code, group_code, nature_code)`, with a UNIQUE triple in the parent? Or `(type_code, group_code)` only, with nature still covered by a CHECK? **Recommendation:** the triple, since nature is also stored and checked today (S:181-187).
6. **Remaining hard-coded literals.** After the catalog exists, triggers #15 and #19 still hard-code `group_code IN ('liquidity','savings')` and `type_code='creditCard'`, and S:178-179 hard-codes the temp-debt mapping. Keep them as literals (a new catalog row then needs a trigger review), or move them into catalog attributes?
7. **Rebuild procedure vs. the fail-closed PRAGMA policy.** Do you approve a migration that sets `foreign_keys = OFF` outside a transaction, rebuilds the tables, recreates the 17 triggers and 2 indexes (§3.3), runs `PRAGMA foreign_key_check`, and restores ON before `beforeOpen` checks again? Or should the alternative be considered: keep the CHECKs and add catalog-validating triggers (no rebuild), which departs from the "FK" wording of Option C?
8. **Catalog immutability.** Should the catalogs get no-update and no-delete triggers like `chart_accounts` (S:141-146), so that inserts by approved migrations are the only way to change them?
9. **Sequencing.** **Recommended order:**
   1. Test the 8 NEEDS TEST triggers on the current v1 baseline.
   2. Run the catalog migration.
   3. Re-run all trigger tests on v2.
   4. Run the Drift UoW gates (A/B).

   Accept, or change the order?
10. **T12 / concurrency.** Should Gate B (same-key concurrency) run on Drift 2.31.0 with deferred `BEGIN`, or does the toolchain upgrade to drift ≥ 2.34.0 (`BEGIN IMMEDIATE`) come first?
