# Phase 3, Step 4 — Drift-backed FinancialUnitOfWork

**Date:** 17 Dec 2026  
**Status:** Step 4a (Expense on the Drift path) EXECUTED; Step 4b (Opening Balance at Account creation) IMPLEMENTED 2026-12-18 (see `PHASE3_STEP4B_OPENING_BALANCE_PLAN_2026-12-18.md` §13). Drift cutover not done. Open items before cutover in section 11.  
**Intended repository path:** `docs/implementation/PHASE3_STEP4_DRIFT_UOW_PLAN_2026-12-17.md`  
**Intended worktree:** `D:\wafferly-phase3-20261217`  
**Expected branch / HEAD:** `phase3/uow-gates-20261217` / `34d3c1f`  
**Verified remote HEAD:** `34d3c1fd2211e431080d02a2736eb31b8df575bc` on the GitHub branch above. The local Windows worktree HEAD and clean status were not directly inspectable in this review; the owner must verify them before execution.

---

## 0. Purpose, scope and execution boundary

Implement a Drift-backed `FinancialUnitOfWork` for the D-13 First Slice only:

- `OperationKind.expense` → `OperationNamespace.expense`.
- `OperationKind.openingBalance` → `OperationNamespace.openingBalance`.
- The database baseline remains `lib/infrastructure/database/schema/schema_v4_phase3_initial_baseline.drift` at `34d3c1f`.
- The implementation is infrastructure/test-only. It is **not** wired into `main.dart`, UI, application bootstrap, Hive callers or any production user flow in this step.
- Hive remains the authoritative source of truth. The existing Hive path and its stores/adapters must remain unchanged.
- The Drift engine must use a distinct Drift idempotency store and must never share the Hive idempotency store or its instance.
- Drift code stays under `lib/infrastructure/database/`. `lib/financial_engine/` may depend only on Engine contracts/ports and must not import `WafferlyDatabase`, generated Drift code, or Drift-specific infrastructure.
- No schema, SQL, trigger, seed, `.drift`, `.g.dart`, `build.yaml`, `pubspec.*`, dependency, or codegen changes are in scope. Any schema gap is an Owner question; do not patch around it by changing the baseline.
- No app wiring, Android/device/emulator, migration/cutover, Git staging, commit or push.

**Execution stop condition:** stop before any implementation if the local worktree branch/HEAD differs from the values above, or if it is not clean. The GitHub branch head is verified at `34d3c1f`; the local worktree check remains an owner-side prerequisite.

## 1. Current UoW contract and mutation inventory

### 1.1 Existing contract

`lib/financial_engine/execution/financial_unit_of_work.dart` exposes only:

```dart
abstract interface class FinancialUnitOfWork {
  Future<void> execute(
    Future<void> Function(FinancialTransactionContext context) action,
  );
}
```

`FinancialTransactionContext` currently exposes `registerRollback(Future<void> Function())` only.

`MemoryFinancialUnitOfWork` creates a memory context, awaits the action, and on failure:

1. copies registered callbacks in reverse registration order (LIFO);
2. attempts every callback, even when an earlier callback fails;
3. reports/suppresses callback failures so they do not replace the original exception;
4. rethrows the original operation error with its stack trace.

`DefaultFinancialExecutor.execute(plan)` invokes `_unitOfWork.execute`, walks `plan.mutations` in the order supplied by the Planner, looks up a handler by exact mutation runtime type, and awaits each handler sequentially. It returns `OperationSucceeded` after the UoW completes or `OperationFailed` if the UoW throws. For `CreateTransactionMutation`, it adds the transaction ID to `FinancialExecutionSummary.createdTransactionIds`.

The existing `JournalEntryMutationHandler` and `CreateTransactionMutationHandler` are Hive/memory-oriented adapters. They persist through their existing ports and register compensating rollback callbacks. They must not be reused as Drift writers: SQL rollback must be owned by the SQLite transaction, not by compensating deletes against rows that SQLite has already rolled back.

### 1.2 Exact current Planner output

| Operation | Current mutation list (in order) | Important current values |
|---|---|---|
| Expense | `JournalEntryMutation`, then `CreateTransactionMutation` | Transaction type `expense`; `fromAccountId` is the source Account; `toAccountId=null`; category is populated. `operationId='operation'` and `idempotencyKey='temporary'` are constant placeholders. |
| Opening Balance | `JournalEntryMutation`, then `CreateTransactionMutation` | Transaction type `initial_balance`; Account is currently placed in `toAccountId` for Asset or `fromAccountId` for Liability; `categoryId='initial_balance'`. `operationId='operation'` and `idempotencyKey='temporary'` are constant placeholders. |

The current Opening Balance plan does **not** emit an `OpeningBalanceDetailsMutation`. Neither Expense nor Opening Balance emits a Receipt mutation or an `idempotency_transactions` result mutation. Neither record currently supplies Book or initiating Principal identity.

### 1.3 Consequence for Step 4

The current mutation lists describe the Engine's intended accounting work, but they are not a directly executable SQL write sequence. `DefaultFinancialExecutor` preserves their order, while the database has immediate FKs and posting triggers that require a different order. Step 4 must explicitly resolve this mismatch without changing Hive behavior. Do not assume that implementing `FinancialUnitOfWork.execute(action)` alone makes the current sequence valid.

## 2. Drift persistence mapping against the Phase 3 baseline

### 2.1 D-2 identity and receipt root

`financial_idempotency_receipts` is the root of D-13 identity. Its primary key is:

`(book_id, operation_namespace, operation_id)`

Required columns:

- `book_id`
- `operation_namespace`
- `operation_id`
- `fingerprint_version`
- `request_fingerprint`
- `initiated_by_principal_id`
- `result_version`
- `created_at_utc`

The namespace FK points to the governed catalog containing exactly `expense` and `opening_balance`. The principal FK requires a pre-existing row in `principals`.

The D-2 tuple must be the identity used consistently by the Drift idempotency lookup, in-flight coalescing, Receipt insert, `transactions`, and result mapping. A plain global `ExecutionContext.idempotencyKey` is not, by itself, the D-2 tuple.

### 2.2 Expense mapping

| Engine input / mutation | Baseline destination | Mapping / invariant |
|---|---|---|
| D-13 operation envelope | `financial_idempotency_receipts` | Insert the Receipt first, with namespace `expense`, stable operation ID, fingerprint/version, Book, Principal and UTC creation time. |
| `CreateTransactionMutation.record` | `transactions` | Insert a draft row. `transaction_type='expense'`; `from_account_id` is the source Account; `to_account_id=NULL`; category/subcategory, amount, currency, payment method, note, exceptional flag, actor member, source code and schedule linkage are mapped from the record/context. Add Book, namespace, operation ID, initiating Principal, local date, time zone and created time from the operation envelope / Book. |
| `JournalEntryMutation` | `journals` | Insert a primary Journal in `draft` state, linked to the already-inserted Transaction. Use the Transaction's timestamp snapshot and Book. |
| Each `EntryLine` | `ledger_entries` | Insert one row per line with deterministic `line_number`, entry ID, `ledger_account_id`, debit/credit side, positive amount in minor units, currency and timestamp snapshot. Expense must debit the Book/currency system Expense Ledger Account and credit the source Account's mapped Ledger Account. |
| Journal completion | `journals.status` | Update draft → posted only after all Ledger Entries exist. `journal_posting_validation` checks at least two entries, balance per currency, and the Expense-specific debit/credit mapping. |
| Transaction completion | `transactions.posting_state` | Update draft → posted only after a valid posted primary Journal exists. |
| Result mapping | `idempotency_transactions` | Insert ordinal 1 for the posted Transaction, after posting. This row must share the same Book/namespace/operation ID and references both the Receipt and the exact posted Transaction. |

The baseline allows a general one-to-many result mapping, but the current Expense Planner emits one `CreateTransactionMutation`; Step 4 should therefore prove ordinal 1 and not invent extra results.

### 2.3 Opening Balance mapping

Opening Balance requires all Expense persistence steps plus two additional structures:

| Engine input / mutation | Baseline destination | Mapping / invariant |
|---|---|---|
| Account-creation workflow / opening operation scope | `tracking_starts` | A positive Tracking Start must already exist in the same enclosing database transaction before the `idempotency_transactions` result row is inserted. It must reference namespace `opening_balance`, the same operation ID and result ordinal 1. |
| D-13 operation envelope | `financial_idempotency_receipts` | Insert Receipt with namespace `opening_balance` and the same D-2 identity used by the Transaction, Tracking Start reference and result row. |
| `CreateTransactionMutation.record` | `transactions` | Persist `transaction_type='initial_balance'`, but obey the schema shape: `from_account_id=NULL`, `to_account_id=NULL`, `category_id=NULL`, `subcategory_id=NULL`. The account identity belongs in `opening_balance_details`, not in the Transaction's from/to fields. The current Planner record does not conform to this DB shape and needs an explicit Drift projection/translation or an Owner-approved Engine model change; do not change the schema. |
| Required missing detail mutation / projection | `opening_balance_details` | Insert `book_id`, `transaction_id`, `account_id`, amount in minor units, currency, `effective_at_utc`, local date and Book time zone. This row is required by `opening_balance_currency_guard` and by `journal_posting_validation`. Current Planner output does not produce it. |
| `JournalEntryMutation` | `journals` and `ledger_entries` | Insert draft primary Journal and exactly two balanced rows. Asset Opening Balance: debit the Account Ledger Account, credit Opening Balance Equity. Liability Opening Balance: debit Opening Balance Equity, credit the Liability Account Ledger Account. The trigger verifies direction against `accounts.nature_code`. |
| Posting | `journals`, then `transactions` | Post Journal after details and Ledger Entries; then post Transaction. The trigger requires a posted primary/replacement Journal before Transaction can be posted. |
| Result mapping | `idempotency_transactions` | Insert ordinal 1 after the Transaction is posted. `idempotency_opening_balance_tracking_start_guard` requires the matching positive Tracking Start, posted Transaction and Opening Balance Details at this moment. |

**Critical Tracking Start ordering constraint:**

- `accounts` has a deferred reverse FK to `tracking_starts`; Account and Tracking Start may need to be created in one transaction.
- `tracking_start_positive_result_guard_insert` allows a new positive row to be inserted before its result exists (its guard condition only runs when that result already exists), with the deferred result FK resolved by commit.
- `tracking_start_positive_result_guard_update`, however, requires a matching posted result already to exist when a row is updated into `positive_confirmed`.
- `idempotency_opening_balance_tracking_start_guard` requires a positive Tracking Start before the Opening Balance result is inserted.

Therefore the current schema's valid positive-Opening-Balance sequence is to **insert a new positive Tracking Start row before the result row, in the same transaction**, with the final operation ID and ordinal 1 already known. Updating an existing non-positive Tracking Start to positive does not satisfy this order. The existing `SchemaFixture.accountWithOpeningBalance` test helper demonstrates the intended sequence: Account rows → positive Tracking Start → Receipt → draft Transaction → Opening Balance Details → Journal → Ledger Entries → post Journal → post Transaction → result row, all inside one `db.transaction`.

This means Opening Balance cannot be treated as a simple stand-alone transaction against an already-created Account whose Tracking Start is already `zero_confirmed` or `not_entered`. This is an Owner workflow decision, not something the UoW should guess.

### 2.4 Foreign-key-safe write order

The database write order for Expense must be:

1. `financial_idempotency_receipts` (root row; required by Transaction FK).
2. `transactions` as draft.
3. `journals` as draft (the Journal FK requires the Transaction to exist).
4. `ledger_entries` (only while Journal is draft).
5. `journals.status='posted'` (fires journal validation).
6. `transactions.posting_state='posted'` (requires posted Journal).
7. `idempotency_transactions` ordinal 1 (requires matching posted Transaction and Receipt).

The database write order for positive Opening Balance must be:

1. In the same enclosing transaction, create/confirm Account and insert the new `tracking_starts` row already set to `positive_confirmed`, referencing namespace `opening_balance`, the final operation ID and ordinal 1.
2. Insert `financial_idempotency_receipts`.
3. Insert normalized draft `transactions` row with no from/to/category/subcategory fields.
4. Insert `opening_balance_details`.
5. Insert draft `journals` row.
6. Insert two `ledger_entries` with correct Asset/Liability sides.
7. Post Journal.
8. Post Transaction.
9. Insert `idempotency_transactions` ordinal 1; its trigger validates Tracking Start, Transaction and Details.
10. Commit; the deferred Tracking Start result FK must resolve.

A Drift-specific persistence coordinator/executor may be required to implement this safe order. Do not blindly iterate the legacy Planner list and issue each corresponding SQL statement in that same order. Do not reorder the shared Hive Planner path as a shortcut unless the Owner explicitly authorizes that cross-path behavior change.

### 2.5 Inputs the Engine cannot currently supply

`ExecutionContext`, `TransactionMetadata` and `FinancialTransactionRecord` at `34d3c1f` do not contain all fields required by the Phase 3 baseline.

| Required DB value | Current source gap | Proposed source / handling |
|---|---|---|
| `book_id` | Not in `ExecutionContext` or `FinancialTransactionRecord` | Required active Book scope supplied by the application boundary for each Drift execution (or an Engine instance explicitly scoped to one Book, subject to Owner approval). Never infer it from `account_id` or silently use a default Book. |
| `initiated_by_principal_id` | Not in the record/context. `actor_member_id` is a different identity. | Authenticated/current Principal supplied by the application boundary. It must exist in `principals`. Never substitute `actor_member_id` or silently fall back to the Book Owner. |
| `operation_namespace` | Not in the transaction record | `OperationNamespacePolicy.namespaceFor(operation.operationKind)`; never derive it from `transaction_type` or UI labels. |
| `operation_id` | Planner currently hard-codes `'operation'`; `ExecutionContext.idempotencyKey` is a separate current field | Requires an Owner decision: is the existing idempotency key itself the D-2 `operation_id`, or is a distinct stable operation ID supplied at command ingress? Whichever is chosen must be stable across retries and identical in Receipt, Transaction, and result mapping. The placeholders `'operation'` and `'temporary'` must not reach Drift persistence. |
| `request_fingerprint` | Engine computes it, but UoW/executor does not receive it | Pass the computed fingerprint through a typed operation-execution envelope to the transaction coordinator. |
| `fingerprint_version`, `result_version` | Not represented in Engine context or plan | Use explicit version constants and an Owner-approved versioning contract; do not infer from package version. |
| `initiated_by_principal_id` on each Transaction | Not in `FinancialTransactionRecord` | Same execution Principal as Receipt; preserve equality required by `transaction_receipt_initiator_guard` and result guard. |
| `local_date`, `time_zone_id` | `TransactionMetadata` has only `occurredAt`; no Book timezone | Read `books.time_zone_id` for the selected Book and convert `occurredAt` deterministically. Do not use the device's current timezone. Snapshot identical local date/time zone across Transaction, Journal and Ledger Entries. |
| `created_at_utc` | No explicit operation creation timestamp | Inject a UTC clock at the infrastructure boundary; use the same operation timestamp policy consistently. |
| Opening Balance `effective_at_utc` | Not a dedicated field | Map from the agreed Opening Balance effective/occurred time; confirm whether this must be exactly `TransactionMetadata.occurredAt`. |
| `amount_minor` | `Money` uses exact Decimal but exposes no minor-unit conversion API | Read `currencies.minor_unit_scale`; convert using exact Decimal arithmetic with overflow/scale validation. Do not route through `double`. Owner must decide reject-vs-round behavior if the value has more fractional precision than the currency allows. |
| `source_code` | `FinancialTransactionRecord.source` is a string | Add an explicit, tested source-code mapper; do not persist arbitrary UI text. |
| `ledger_account_id` | `EntryLine.accountId` is a logical/symbolic account identifier | User Account IDs resolve through `accounts(book_id, account_id).ledger_account_id`. The Expense Planner currently uses the symbolic mapping `'expense_account'`, while the schema Chart Account ID is `expense` and the Book/currency Ledger Account has its own ID. Add an explicit resolver mapping the Planner's chart intent to the correct Book/currency Ledger Account. Opening Balance Equity uses chart account `opening_balance_equity` and still needs its Book/currency Ledger Account row. |
| Opening Balance account / positive Tracking Start values | No `OpeningBalanceDetailsMutation` or Tracking Start mutation currently exists | The account-creation application workflow must provide the Account + positive Tracking Start context and final operation identity in the same enclosing DB transaction, or the Owner must approve a different lifecycle contract. |

## 3. Atomicity and rollback design

### 3.1 One operation, one SQLite transaction

All database writes for one successful D-13 operation must occur in one `WafferlyDatabase.transaction(() async { ... })` scope using the holder's existing database object. The scope includes:

- Receipt insertion;
- Transaction draft insertion;
- Opening Balance Details and Tracking Start work where applicable;
- Journal draft insertion;
- Ledger Entries;
- Journal posting;
- Transaction posting;
- `idempotency_transactions` result row(s).

The Receipt must be inserted inside this same transaction and before Transaction because the Transaction has a composite FK to the Receipt. Result rows must be inserted after posting because `idempotency_transaction_result_guard` requires a matching posted Transaction.

### 3.2 Error propagation and trigger failures

SQLite `RAISE(ABORT, ...)` aborts the failing statement; it does not by itself prove that all earlier statements in the surrounding transaction were rolled back. The exception must escape the `WafferlyDatabase.transaction` callback so Drift rolls the enclosing transaction back. Do not catch a trigger/SQL exception inside the transaction and return normally or convert it to an apparent success; that can permit earlier writes to commit.

`DefaultFinancialExecutor` may convert the exception to `OperationFailed` only after the UoW transaction has aborted. A forced-failure test must prove that no partial rows remain, including the Receipt.

### 3.3 Rollback callback semantics

- `MemoryFinancialUnitOfWork` currently runs registered rollback callbacks LIFO and best-effort on failure; it preserves the original exception if callbacks fail.
- A Drift UoW relies on SQLite transaction rollback for SQL rows. Drift mutation handlers must not register compensating DELETE callbacks for rows created within that SQLite transaction; doing so duplicates rollback and can mask errors or target unrelated state.
- If a handler performs a genuinely external/non-transactional side effect, its compensation policy must be explicitly separate and must not be required to restore SQLite state. Step 4 should avoid such external effects entirely.
- Preserve the `FinancialTransactionContext` abstraction for Hive/Memory. Any Drift-specific context extension must not alter the existing Hive callback behavior.

### 3.4 D5 blocking condition

The current `IdempotencyGuard` calls `store.saveRecord` only **after** its `action()` has returned. The current action enters `DefaultFinancialExecutor`, whose UoW returns after its transaction is complete. Therefore a naive `DriftIdempotencyStore.saveRecord()` would write the Receipt after the financial transaction has committed, outside the same transaction, and too late for the Transaction FK.

Step 4 must explicitly solve this orchestration boundary. The proposed design is a typed operation-execution envelope passed from `FinancialOperationEngine` through the Drift executor/UoW. It carries Book, Principal, D-13 namespace, D-2 operation ID, fingerprint/version and result version. The Drift transaction coordinator inserts the Receipt first, persists/post rows, and inserts result mapping before the SQL transaction commits. A later `IdempotencyGuard.saveRecord()` call must not perform an independent Receipt write; for Drift it can verify the transactionally-created Receipt/result, or the Guard/store API can be refactored so success persistence is part of the same transactional coordinator. The exact port shape is an Owner/architecture decision before code execution.

## 4. Drift idempotency store and replay semantics

### 4.1 Isolation from Hive

- The Drift Engine receives a dedicated `DriftIdempotencyStore` and a dedicated `IdempotencyGuard` instance.
- It must not receive `HiveIdempotencyStore`, a Hive `Box<Map>`, `MemoryIdempotencyStore` used by the Hive Engine, or a shared store instance.
- The Hive bootstrap remains unchanged except for the already-approved explicit `unrestricted()` policy.

### 4.2 D-2 key

The persistent identity is exactly `(book_id, operation_namespace, operation_id)`. The in-memory `_inFlight` key must be scoped consistently so equal operation IDs under different Books or namespaces do not collide.

Current `IdempotencyStore` methods accept a single `String key`, and `IdempotencyGuard` reserves a `Map<String, ...>` keyed only by that string. Step 4 must define a lossless, deterministic mapping from the D-2 tuple to the Guard/store key, or introduce a typed key abstraction. Do not concatenate values with an ambiguous delimiter or silently use the unscoped `ExecutionContext.idempotencyKey` as the whole D-2 key.

The key must be stable on retry. The Owner must decide whether `ExecutionContext.idempotencyKey` becomes `operation_id` or remains a separate client token mapped to a distinct operation ID.

### 4.3 Read, replay and conflict

- `findRecord` queries `financial_idempotency_receipts` by the full D-2 tuple.
- If absent, the operation may proceed under the transaction design in §3.
- If present, compare stored `request_fingerprint` with the newly computed fingerprint. Same key + same fingerprint replays the stored successful result. Same key + different fingerprint throws `IdempotencyConflictException` and does not create any financial rows.
- Reconstruct `OperationSucceeded.summary.createdTransactionIds` from `idempotency_transactions` ordered by ordinal. Current executor summary has empty `balanceChanges` and `createdMutationIds`; persist/version additional summary fields only if that contract changes.
- A Receipt with no complete result mapping must be treated as an inconsistent/corrupt state and fail closed; do not interpret it as a cache miss and rerun the financial operation.
- The result mapping ordinals must be contiguous from 1. Opening Balance has a partial unique index limiting it to one result per Book/operation ID.
- Only successful operations leave Receipt + result records. A failure must roll back the Receipt with all other rows.

### 4.4 Concurrency scope

The Guard's in-memory coalescing is per Guard instance; database uniqueness is the durable boundary. Step 4 may test same-instance replay and conflict, but it does not close Gate B's cross-call/concurrent serialization proof. Same-key concurrent calls, different payload conflicts while a write is active, and connection serialization remain Gate B evidence.

## 5. Single Drift-engine factory and architecture boundary

### 5.1 Factory responsibility

Add one factory under `lib/infrastructure/database/` (for example `drift_financial_engine_factory.dart`) that constructs the complete Drift path together:

1. Requires an already-open `WafferlyDatabaseHolder` and takes its exact `holder.database` instance; fail closed if the holder has not opened or has failed.
2. Constructs the Drift-backed UoW / persistence coordinator around that same `WafferlyDatabase`.
3. Constructs the Drift idempotency store for that scope and a new, non-shared `IdempotencyGuard`.
4. Constructs a `DefaultFinancialExecutor` or Drift-specific executor with Drift-only mutation handlers and the Drift UoW.
5. Constructs `FinancialOperationEngine` with `OperationNamespacePolicy.d13FirstSlice()`.
6. Requires/receives Book and authenticated Principal execution scope as defined by Owner decisions in §2.5.

This factory is infrastructure composition. It is not wired from `main.dart`, `FinancialEngineBootstrap`, UI or current application callers in Step 4.

### 5.2 Factory-only construction test

Add an architecture test that scans production `lib/` Dart sources and enforces:

- the only production constructor call pairing a Drift UoW / Drift executor with `FinancialOperationEngine` is inside the Drift factory;
- the factory passes exactly `OperationNamespacePolicy.d13FirstSlice()`;
- no Drift path construction uses `unrestricted()`;
- no Drift engine receives the Hive idempotency store or a store shared with the Hive bootstrap;
- no `lib/financial_engine/` file imports `WafferlyDatabase`, generated Drift code, `drift`, or `wafferly_storage`;
- no other app/UI/bootstrap caller is wired to the Drift factory in this step.

The existing `test/architecture/drift_sqlite_import_boundary_test.dart` remains authoritative and must pass unchanged.

## 6. Connection and test database strategy

### 6.1 Production connection source

Use `WafferlyDatabaseHolder.shared` / the injected holder instance only. Its current contract is:

- one app-wide holder, one `open()` future, no close/reopen lifecycle;
- `database` is non-null only when holder state is `opened`;
- `inBackgroundIsolate=true`;
- `createStorageExecutor` uses `NativeDatabase.createInBackground(..., readPool: 0)` for that path;
- `DatabaseOptions` currently contains `busyTimeout` (holder uses 5000 ms).

Do not instantiate a second `WafferlyDatabase`, open a second executor, or create a separate connection for the Drift Engine. `readPool: 0` is a connection configuration fact, not proof that all transaction scopes are serialized; Gate B must still prove runtime behavior.

### 6.2 File-backed tests

Use `TempWafferlyDatabase.open()` from `test/infrastructure/database/support/schema_fixture.dart` or a narrowly extended equivalent. It creates a real temporary file named `wafferly.sqlite`, opens the actual generated Phase 3 baseline schema through `createStorageExecutor`, defaults to foreground (`inBackgroundIsolate=false`), and closes/deletes the temp directory in `dispose()`.

- No `:memory:` database; the storage foundation deliberately rejects it.
- No device or emulator.
- Use file-backed temp DBs so FK, trigger, transaction and reopen behavior match the actual SQLite schema.
- Use the test's existing short busy timeout unless a specific concurrency test requires a different controlled value.
- Add a background-isolate file-backed test only if needed to exercise the production executor mode; it remains a desktop test, not a device test.

## 7. Files to add/change

The exact class/file split may change during implementation, but responsibilities must remain within these boundaries.

| File | Proposed action | Reason / boundary |
|---|---|---|
| `lib/infrastructure/database/drift_financial_unit_of_work.dart` (new) | Add | Implements the Engine UoW port using the existing `WafferlyDatabase` instance and one Drift transaction. |
| `lib/infrastructure/database/drift_financial_transaction_context.dart` (new) | Add if needed | Drift-side transaction context. SQL rollback is automatic; do not compensate DB writes with DELETE callbacks. |
| `lib/infrastructure/database/drift_financial_engine_factory.dart` (new) | Add | Sole composition point pairing holder DB, Drift UoW, Drift store, dedicated Guard and D-13 policy. |
| `lib/infrastructure/database/drift_idempotency_store.dart` (new) | Add | Queries Receipt + result rows using D-2 identity and reconstructs replay result. It must participate in transaction orchestration; no post-commit Receipt write. |
| `lib/infrastructure/database/drift_financial_executor.dart` or `drift_operation_persistence_coordinator.dart` (new) | Add if required by order | Persists the full operation envelope in FK/trigger-safe order without changing the shared Hive executor path. |
| `lib/infrastructure/database/drift_*_mutation_handler.dart` (new) | Add | Specialized Drift handlers/projections for Transaction, Journal/Ledger, Opening Balance Details and result mapping. Do not reuse Hive/Memory write handlers. |
| `lib/financial_engine/execution/financial_unit_of_work.dart` | Change only if required | Pass typed operation metadata into UoW while keeping generic Engine port and Memory implementation. |
| `lib/financial_engine/execution/financial_transaction_context.dart` | Change only if required | Add typed staging/transaction lifecycle capability only if the chosen executor/UoW design needs it. Keep Hive rollback contract stable. |
| `lib/financial_engine/execution/default_financial_executor.dart` | Change only if required | Pass operation envelope to UoW or preserve Hive behavior while supporting a Drift-specific executor. |
| `lib/financial_engine/engine/financial_operation_engine.dart` | Change only if required | Pass computed fingerprint, D-2 identity and required scope into executor/transaction coordinator. Preserve Step 3 first-statement D-13 rejection. |
| `lib/financial_engine/idempotency/idempotency_guard.dart` and `idempotency_store.dart` | Change only if required | Add typed/composite key or transactional persistence protocol. Keep Hive legacy key semantics via an explicit adapter; do not share stores. |
| `lib/financial_engine/planning/default_financial_planner.dart` / `financial_execution_plan.dart` | Change only if required | Remove placeholder operation identity for Drift, supply deterministic operation identity and explicit Opening Balance details. Avoid changing shared Hive behavior. |
| `lib/financial_engine/mutations/` | Add an Opening Balance Details mutation only if Planner/Executor remains the correct domain boundary | Current plan emits no detail mutation required by schema. Do not add a generic Receipt mutation without deciding transaction-aware idempotency orchestration. |
| `test/infrastructure/database/drift_financial_unit_of_work_test.dart` (new) | Add | File-backed end-to-end UoW/Engine persistence tests against real schema. |
| `test/infrastructure/database/drift_idempotency_store_test.dart` (new) | Add | D-2 lookup, replay reconstruction and fingerprint conflict tests. |
| `test/architecture/drift_engine_factory_boundary_test.dart` (new) | Add | Factory-only Drift Engine construction and no-Hive-store-sharing proof. |
| `test/infrastructure/database/support/schema_fixture.dart` | Change only if needed | Reuse current real-schema fixture; add narrowly scoped builders only, no schema edits. |

**Explicitly out of scope:** `.drift` schema files, SQL, triggers, catalog seeds, generated `.g.dart`, schemaVersion/user_version, `build.yaml`, `pubspec.*`, dependency graph, codegen, `main.dart`, `FinancialEngineBootstrap`, Hive adapters/stores, existing UI/callers, Android/device/emulator, Hive-to-Drift cutover.

## 8. Required tests and acceptance evidence

All database tests use fresh file-backed temp DBs and the actual generated Phase 3 baseline. Assert rows and values, not only `OperationSucceeded`.

### 8.1 Expense positive write

Run an Expense through the Drift factory and assert:

- exactly one Receipt under `(book, expense, operation_id)` with the expected fingerprint/version and initiating Principal;
- exactly one posted Transaction with correct Book, namespace, operation ID, `transaction_type='expense'`, source/destination shape, category, amount_minor, currency, Principal, actor and timezone snapshot;
- exactly one posted primary Journal linked to that Transaction;
- exactly two Ledger Entries with contiguous line numbers, correct resolved Ledger Accounts, debit/credit sides, amount and currency;
- exactly one `idempotency_transactions` result row at ordinal 1 referencing that Transaction;
- the full FK check and integrity check pass.

### 8.2 Opening Balance positive write

Test both Asset and Liability directions. Assert:

- Account, positive Tracking Start, Receipt, Transaction, Opening Balance Details, Journal, Ledger Entries, posted Transaction and result mapping all commit atomically;
- Transaction shape conforms to schema (`initial_balance`, no from/to/category/subcategory);
- `opening_balance_details.account_id`, amount, currency, effective time, local date and timezone are correct;
- Asset debits the Account Ledger Account and credits Opening Balance Equity; Liability debits Opening Balance Equity and credits the Liability Account Ledger Account;
- Tracking Start references `opening_balance`, the exact operation ID and ordinal 1;
- idempotency result row is ordinal 1 and the tracking-start trigger accepts it;
- FK check and integrity check pass.

If the workflow cannot create the Account and positive Tracking Start in the same enclosing transaction, stop and return to the Owner question in §9; do not simulate a successful independent Opening Balance by bypassing the real triggers.

### 8.3 Replay

Execute the same D-2 key and same fingerprint twice. The second call must return the same successful result reconstructed from the durable receipt/result rows. Assert row counts and IDs in receipts, transactions, journals, ledger entries, opening details and result mappings are unchanged after replay.

### 8.4 Fingerprint conflict

Reuse the same `(book_id, operation_namespace, operation_id)` with a different payload/fingerprint. Expect `IdempotencyConflictException` / the approved Engine conflict result and assert no additional receipt, transaction, Journal, Ledger Entry or result row is created.

Also prove key isolation: the same operation ID under another Book or another allowed namespace is a different D-2 identity and does not falsely replay/collide.

### 8.5 Forced mid-operation failure

In a test-only setup, inject a trigger `RAISE(ABORT, 'injected failure')` or an equivalent controlled failure after the Receipt and at least one earlier financial row have been attempted. Let the exception propagate out of the transaction callback. Assert zero newly-created rows across all operation tables, specifically including:

- `financial_idempotency_receipts`
- `transactions`
- `journals`
- `ledger_entries`
- `opening_balance_details` (Opening Balance case)
- `idempotency_transactions`

For an Opening Balance bundle, also assert the new positive Tracking Start/Account rows are rolled back when they belong to the same operation transaction. Confirm the externally returned result is failure, not success.

### 8.6 D-13 rejection

For all 11 non-D-13 kinds, run through the Drift factory. Assert `OperationRejected` with exact `operation_namespace_not_allowed:<kind>` and zero new rows in every relevant operation table. Also assert no receipt lookup/write transaction, no executor/UoW transaction, and no trace. Keep Step 3's precedence test and retry proof.

### 8.7 Hive regression

Run the unchanged Hive bootstrap path for existing representative operations (at least Expense, Opening Balance where its current flow supports it, Income, Transfer, correction/deletion and existing idempotency tests). Assert Hive transactions/journal/balance and Hive idempotency remain as before. Confirm no Drift factory is imported or invoked by Hive bootstrap, UI or current callers.

### 8.8 Static and runtime integrity

- Existing Drift import boundary test passes unchanged.
- Factory architecture test passes.
- Check `PRAGMA foreign_key_check` is empty and `PRAGMA integrity_check` returns `ok`.
- Full `flutter test` and `flutter analyze` on PC only; compare with the Step 3 baseline (owner-reported 605/605, analyzer unchanged). No codegen or dependency command is needed unless the implementation unexpectedly changes generated Drift declarations; any such need is a stop-and-ask because codegen/schema are out of scope.

## 9. What Step 4 does NOT prove, risks and Owner questions

### 9.1 Not proved by this step

Step 4 is a controlled test/infrastructure implementation, not a source-of-truth cutover. It does not:

- wire Drift into `main.dart`, UI, Hive caller services or production bootstrap;
- migrate Hive data or establish Hive/Drift parity for all operations;
- admit correction/deletion or any non-D-13 namespace;
- close Gate A or Gate B;
- prove cross-isolate/process concurrency, exactly-one physical connection under all runtime conditions, transaction serialization, or concurrent same-key behavior beyond the explicit tests;
- prove `BEGIN IMMEDIATE`/T12 semantics (revisit only with the approved Drift version change and separate evidence);
- constitute Android/device/emulator validation;
- approve Schema V1 or authorize any application cutover.

Gate A/B evidence remains separate. In particular, configuration `readPool=0` is not proof that operation scopes are serialized; that requires Gate B behavioral tests.

### 9.2 Risks / stop conditions

| Risk | Required response |
|---|---|
| Receipt write still occurs after UoW commit | Stop. D5 atomicity is not met. Redesign the operation envelope / Guard / UoW coordination before persistence tests. |
| Current planner order writes Journal before Transaction | Stop. Add a Drift-specific FK-safe coordinator/order; do not change Hive behavior by accident. |
| Expense/Opening Balance leave operation ID placeholders `operation` / `temporary` | Stop. No D-2-safe identity exists until Owner approves the mapping. |
| Opening Balance Transaction projection violates schema CHECK | Stop. Normalize through an explicit Drift projection or obtain an Owner-approved Engine model adjustment; no schema workaround. |
| Opening Balance details or Tracking Start is absent | Stop. Triggers will reject the operation or leave its relationship incomplete. Resolve account-creation workflow. |
| Account/Principal/Book identity is inferred from actor or fallback values | Stop. Require explicit scope and preserve initiator/actor distinction. |
| Planner symbolic account IDs are written directly as `ledger_account_id` | Stop. Add tested resolver to the Book/currency Ledger Account IDs. |
| Trigger/SQL failure is swallowed inside transaction callback | Stop. Ensure the failure escapes the callback and SQLite rolls back all prior statements. |
| Drift Engine shares Hive store or creates another DB executor | Stop. Factory architecture boundary must reject it. |
| Local worktree does not match expected branch/HEAD/clean status | Stop before implementation and report exact local status to Owner. |

### 9.3 Owner decisions required before Step 4 execution

1. **D-2 operation ID:** Is `ExecutionContext.idempotencyKey` the operation ID stored as `operation_id`, or must a separate stable operation ID be generated/passed? The existing Planner's `'operation'` and `'temporary'` placeholders are unusable.
2. **Execution scope:** What typed boundary supplies `book_id` and `initiated_by_principal_id` to the Drift Engine? Recommendation: both required per operation; never derive Principal from `actor_member_id` or Book Owner. Is the Engine instance scoped to one Book/Principal, or is scope passed per `execute` call?
3. **Receipt atomicity API:** Approve a typed operation-execution envelope / transactional idempotency coordinator so Receipt insertion, financial rows and result mapping happen in one UoW transaction. The current Guard's post-action `saveRecord` behavior cannot be used as an independent Drift Receipt write.
4. **Opening Balance lifecycle:** Is positive Opening Balance exclusively part of Account creation (Account + positive Tracking Start + Receipt + Opening Balance rows in one transaction), or must existing Accounts support a later positive Opening Balance? The current trigger pair supports the former insertion sequence but not a simple update from non-positive Tracking Start.
5. **Opening Balance projection:** Approve a Drift-only transaction projection that maps the current Engine record to schema-compliant `initial_balance` Transaction fields (`from/to/category/subcategory=NULL`) and writes account/amount into `opening_balance_details`, or approve an Engine mutation/model adjustment. Schema changes are not proposed.
6. **Opening Balance detail ownership:** Should Step 4 add `OpeningBalanceDetailsMutation`, or should it be emitted by a separate account-creation orchestration contract? The current Planner emits neither detail nor Tracking Start mutation.
7. **Ledger Account resolver:** Approve explicit resolution from logical Planner `EntryLine.accountId` to Book/currency `ledger_account_id`, including the current `expense_account` symbol → `chart_accounts.chart_account_id='expense'` system Ledger Account mapping. No fuzzy name lookup.
8. **Date/time and money policy:** Confirm Book timezone is authoritative for `local_date` and `time_zone_id`; confirm exact `Money` → minor-unit conversion and whether excess fractional precision is rejected (recommended) or rounded. Confirm the source-code mapping and injected created-time policy.
9. **Receipt/result versioning:** Confirm `fingerprint_version` and `result_version` for the first Drift write and the forward-compatibility rules for reconstructing `OperationSucceeded` from `idempotency_transactions`.
10. **Planner/executor ordering:** Approve a Drift-specific persistence coordinator/executor that uses FK-safe SQL order while preserving existing Hive Planner/executor behavior, or authorize a narrowly scoped shared plan-order change only after separate Hive regression evidence.

---

## 10. Proposed execution order after Owner approval

1. Verify local worktree branch, HEAD `34d3c1f`, and clean status; make no changes if different.
2. Lock decisions in §9 and translate them into one typed operation-execution envelope and D-2 key contract.
3. Implement Drift idempotency/transaction coordination first so Receipt insertion is inside the UoW transaction.
4. Implement Expense persistence in FK-safe order and pass row-level, replay, conflict and rollback tests.
5. Resolve Opening Balance lifecycle/projection and implement its Account/Tracking Start/Details/Journal/Transaction/result sequence; test Asset and Liability.
6. Add the single factory and architecture/import-boundary tests.
7. Run Hive regressions, full desktop tests and analyzer; inspect diff/status; stop with evidence. No main/UI wiring, schema/codegen changes, device tests, Git staging or pushes.

**Final Step 4 gate:** do not begin implementation until Owner decisions 1–10 that affect the implementation contract are resolved. A plan-only review does not authorize code or schema changes.

---

## 11. Owner decisions (2026-12-18)

| # | Decision |
|---|---|
| D1 | `operation_id` = `ExecutionContext.idempotencyKey`, validated non-empty, scoped by `(book_id, operation_namespace)`. The Planner placeholders `'operation'` / `'temporary'` must never reach Drift. |
| D2 | `book_id` and `initiated_by_principal_id` are a required typed scope passed per `execute()` call on the Drift path. No fallback; never taken from `actor_member_id` or the Book owner. The Hive path is unchanged. |
| D3 | Approved: a typed operation-execution envelope plus a transactional coordinator. Receipt, financial rows and result mapping are written in ONE Drift transaction; no post-commit Receipt write. |
| D4 | Opening Balance is recorded ONLY at account creation: Account + positive Tracking Start + Opening Balance in one transaction. Any later change is a balance reconciliation, never a later Opening Balance. Owner rule: no account balance change without a reason, so reconciliation must require a reason (to be verified when reconciliation work starts). Recorded only; implemented in Step 4b. |
| D5 / D6 | Opening Balance projection and Opening Balance details ownership: deferred to Step 4b. |
| D7 | Approved: an explicit, tested resolver from `EntryLine.accountId` to the Book/currency `ledger_account_id`. No fuzzy lookup. |
| D8 | The Book time zone is authoritative for `local_date` / `time_zone_id`. Exact Decimal → minor units; excess precision is REJECTED (no rounding). Explicit source-code mapper. Injected UTC clock. |
| D9 | `fingerprint_version = 1`, `result_version = 1`. |
| D10 | Approved: a Drift-specific, FK-safe coordinator. The Hive Planner/executor order is unchanged. |

**Step 4a scope:** Expense only on the Drift path. On the Drift factory Engine, Opening Balance fails closed with a typed "not yet supported on Drift" failure before any write (zero rows).

**D8 implementation for 4a (Owner, 2026-12-18):** an injected time-zone resolver, required by the Drift factory, with no default, failing closed. 4a supports fixed-offset zones only (`UTC`, `Etc/GMT±N`). Any other zone, including `Africa/Cairo`, is rejected with a typed failure before any write (tested, zero rows). No `pubspec` or dependency change.

**Open items before Drift cutover:**

- (a) Real IANA zone support, including `Africa/Cairo` daylight saving time. This needs a separate Owner dependency decision.
- (b) Mapping from Hive category IDs to Drift `categories` rows.
- (c) Mapping from `actor_member_id` to Drift `members` rows.
- (d) The Drift path has no domain guards: the existing balance guard reads Hive. Drift-backed domain guards, including sufficient balance, are required before cutover.
- (e) If verification after commit fails, the call returns a failure although the data committed; a retry replays the saved result. Gate A must prove:
  - the data exists after commit;
  - the first response is the verification failure;
  - a retry returns the saved result;
  - there are no duplicate financial rows.
- (f) When Drift is wired, the Principal must come from a trusted application source. Principal isolation is a cutover precondition. In 4a the same D-2 key from another Principal is a conflict, both while in flight and after commit.

4a tests insert the required category and member rows explicitly.
