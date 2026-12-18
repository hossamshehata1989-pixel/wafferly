# Phase 3, Step 3 — D-13 Allow-List in FinancialOperationEngine

**Date:** 17 Dec 2026
**Worktree / branch:** `D:\wafferly-phase3-20261217`, `phase3/uow-gates-20261217`, HEAD `3a9b04f`
**Scope:** Owner amendment D of `PHASE3_1_PLAN`. D-13 is enforced in the Engine and is **path-scoped to the Drift path only**. The Hive path keeps its current behavior.
**Status:** revised per the Owner amendments A–F of 17 Dec 2026 (recorded in §8), executed and committed: plan in `6ae9e2c`, implementation in `34d3c1f`, both pushed to `origin/phase3/uow-gates-20261217`. The execution made no schema, SQL, trigger, seed, `.drift`, `.g.dart`, `build.yaml`, `pubspec` or codegen change.

---

## 1. Where operations enter the Engine, and how the Engine knows what it may admit

### 1.1 Entry today

- **Single entry point:** `FinancialOperationEngine.execute(FinancialOperation operation, ExecutionContext context)` (`lib/financial_engine/engine/financial_operation_engine.dart`).
- **Order inside `execute` (before this step):**
  1. `final startedAt = DateTime.now();`
  2. Inside a `try`: `FinancialOperationFingerprint.compute`.
  3. `_idempotencyGuard.run(key: context.idempotencyKey, …)`. This reserves the key in memory, then calls `store.findRecord`, and saves through `store.saveRecord` only on `OperationSucceeded` (`lib/financial_engine/idempotency/idempotency_guard.dart`).
  4. `_executeOnce`: interpreter → domain guard → policy → planner → integrity → executor. The executor runs mutations inside the injected `FinancialUnitOfWork` (`lib/financial_engine/execution/default_financial_executor.dart:26`).
  5. `_recordTrace` writes to the `TraceabilityPort`. The `catch` branches also trace (`idempotency_conflict` / `failed`).
- **Construction:** the only production constructor call is `FinancialEngineBootstrap.create` (`lib/bootstrap/financial_engine_bootstrap.dart`). It is used by `lib/main.dart:388` and `lib/application/accounts/account_bootstrap.dart:13`. The ~27 Engine test files under `test/financial_engine/` go through the bootstrap. No test constructed `FinancialOperationEngine` directly before this step.
- **Callers of `engine.execute`:** `lib/services/transaction_application_service.dart`, `lib/application/accounts/account_transaction_service.dart`, `lib/services/goal_allocation_service.dart`, `lib/services/manual_reserve_application_service.dart`, `lib/features/financial_action_center/services/financial_action_executor.dart`, `lib/screens/planning/goal_details_screen.dart`. **None changes in this step.**

### 1.2 The operation contract today

- `abstract class FinancialOperation` (`lib/financial_engine/operations/financial_operation.dart`) had no identity field.
- There are 13 concrete `final class … extends FinancialOperation` in `lib/financial_engine/operations/`. No subclass exists in `test/`.
- The only stable discriminator was the private `FinancialOperationFingerprint._operationType` switch (`lib/financial_engine/idempotency/financial_operation_fingerprint.dart:69-89`). It is a fingerprint input, and this step does not edit it.

### 1.3 Two separate typed concepts (amendment A)

The earlier draft used one 13-value `OperationNamespace` enum. That conflated two different things, so it is replaced by two types.

**(a) `OperationKind`: the submitted operation class (13 values).** New file: `lib/financial_engine/operations/operation_kind.dart`.

```dart
enum OperationKind {
  balanceReconciliation('balance_reconciliation'),
  commitmentPayment('commitment_payment'),
  correction('correction'),
  createGoalAllocation('create_goal_allocation'),
  creditCardCharge('credit_card_charge'),
  creditCardPayment('credit_card_payment'),
  deletion('deletion'),
  expense('expense'),
  goalSavingTransfer('goal_saving_transfer'),
  goalTransfer('goal_transfer'),
  income('income'),
  openingBalance('opening_balance'),
  transfer('transfer');

  const OperationKind(this.wireName);
  final String wireName;
}
```

- Each `wireName` equals, exactly, the existing `FinancialOperationFingerprint._operationType` string for that class.
- The fingerprint file is **not edited**. Its outputs are pinned by golden tests (§6.4).
- `FinancialOperation` gains the abstract getter `OperationKind get operationKind;`. Each of the 13 classes overrides it with one constant, for example `OperationKind get operationKind => OperationKind.expense;`. The compiler forces every current and future operation to declare it.
- Nothing is derived from `runtimeType`, `transaction_type`, `ExecutionContext.commandType` or UI labels.

**(b) `OperationNamespace`: the persisted DB value of `operation_namespace`.** New file: `lib/financial_engine/operations/operation_namespace.dart`. It holds **only the catalog values**:

```dart
enum OperationNamespace {
  expense('expense'),
  openingBalance('opening_balance');

  const OperationNamespace(this.wireName);
  final String wireName;
}
```

- `'correction'` and `'deletion'` are **operation kinds, never namespace values**.
- The two enums intentionally share the strings `expense` and `opening_balance`, but they are different types. Code cannot pass one where the other is expected.
- `operation_namespace` also stays distinct from `transaction_type`. For example, `OpeningBalanceOperation` → namespace `opening_balance`, while its Transaction type is `initial_balance`. No mapping between those two is introduced (a `PHASE3_1_PLAN` non-goal).

---

## 2. Identifying the Drift path, and keeping the Hive path unchanged

### 2.1 Mechanism: a required constructor-injected policy (amendment B)

New file: `lib/financial_engine/policies/operation_namespace_policy.dart`.

```dart
const String operationNamespaceNotAllowedReason = 'operation_namespace_not_allowed';

final class OperationNamespacePolicy {
  /// Hive path: every operation kind is admitted (current behavior).
  const OperationNamespacePolicy.unrestricted() : _restricted = false;

  /// Drift path: D-13 First Slice only.
  const OperationNamespacePolicy.d13FirstSlice() : _restricted = true;

  /// The only kinds admitted on the Drift path, each with its fixed namespace.
  static const Map<OperationKind, OperationNamespace> d13FirstSliceNamespaces = {
    OperationKind.expense: OperationNamespace.expense,
    OperationKind.openingBalance: OperationNamespace.openingBalance,
  };

  bool admits(OperationKind kind);                // unrestricted: always true
  OperationNamespace? namespaceFor(OperationKind kind); // D-13 mapping or null
  static bool d13AdmitsWireName(String value);    // exact, case-sensitive
}
```

- **Admission is by operation KIND.** Only `OperationKind.expense` and `OperationKind.openingBalance` are admitted on the Drift path. Each maps to its fixed `OperationNamespace`.
- Every other kind is rejected on the Drift path. This includes `correction` and `deletion`, **whatever the original transaction's namespace is**. Admitting a correction because its original is an expense would require amendment G (§5) to be enforced first.
- `FinancialOperationEngine` gets a **required** constructor parameter `required OperationNamespacePolicy namespacePolicy`, with no default.
  - `lib/bootstrap/financial_engine_bootstrap.dart` passes `const OperationNamespacePolicy.unrestricted()` explicitly.
  - Any test that builds the Engine directly also passes the policy explicitly.
- **"Drift path" means an Engine instance constructed with `OperationNamespacePolicy.d13FirstSlice()`.** The path is fixed per Engine instance at construction, together with its executor, UnitOfWork and idempotency guard.
  - It is not a global.
  - It is not a per-call flag that a caller could forget or forge.
  - It is not inferred from the UnitOfWork's runtime type.
- **Limit of the required parameter:** it makes the choice visible at every construction site. It does **not** stop a deliberate wrong pairing, such as a Drift UnitOfWork with `unrestricted()`. That is why the **Step 4 Drift-engine factory and its architecture test remain MANDATORY** (§7, Step 4 rules).

### 2.2 Proof the Hive path is unchanged

1. **Behavior files not changed:** `lib/main.dart`, `lib/application/accounts/account_bootstrap.dart`, all six caller files in §1.1, the idempotency guard and store, the fingerprint, and the executor and UnitOfWork.
   - The bootstrap changes by **one named argument**, `namespacePolicy: const OperationNamespacePolicy.unrestricted()`, and nothing else.
2. **No change to the pipeline itself:** `unrestricted().admits(...)` is always true, and the new check runs before the existing pipeline without reordering it.
3. **Regression evidence:** the full existing suite stays green with no edits to existing tests. This covers in particular `income_pipeline_test`, `transfer_*`, `credit_card_*`, `correction_pipeline_test`, `deletion_pipeline_test`, `durable_idempotency_pipeline_test`, `traceability_pipeline_test` and `financial_operation_fingerprint_test`.
4. **New explicit test:** the bootstrap-built Engine executes an `IncomeOperation` and a `TransferOperation` to `OperationSucceeded` (§6.3).

---

## 3. Rejection point and result type (amendments C and D)

- **Where:** the literal **first executable statement** of `execute()`. It runs **before `DateTime.now()`** and **outside the existing try/catch**:

  ```dart
  Future<OperationResult> execute(FinancialOperation operation, ExecutionContext context) async {
    final kind = operation.operationKind;
    if (!_namespacePolicy.admits(kind)) {
      return OperationRejected(reason: '$operationNamespaceNotAllowedReason:${kind.wireName}');
    }
    final startedAt = DateTime.now();
    ...
  ```

- **Consequences of a rejected call:**
  - It does not compute the fingerprint. A fingerprint `ArgumentError`, such as an operation key that differs from the context key, therefore cannot replace the policy result (test §6.2, precedence).
  - It does not reserve the in-flight key.
  - It does not call `IdempotencyStore.findRecord` or `saveRecord`.
  - It does not run the interpreter, domain guard, planner, integrity checker or executor, so no UnitOfWork is opened.
  - No Receipt, Transaction, Journal, Ledger Entry or result row is created.
- **Trace (Q2, unchanged):** **no trace** is written for this rejection, so the call has zero side effects. Because the check sits outside the try/catch, neither `catch` branch can add a trace.
- **Result type (Q1, unchanged):** the existing `OperationRejected` (`lib/financial_engine/results/operation_result.dart`), with the stable, deterministic reason `operation_namespace_not_allowed:<kind wireName>`, for example `operation_namespace_not_allowed:income`.
  - The same input always gives the same result.
  - The guard persists only `OperationSucceeded`, and the guard is never reached anyway, so the rejection is never cached and never consumes the key.
- **Why not a new subtype (corrected rationale):** `OperationResult` is `sealed`. A new subtype would add a result that existing consumers do not handle specifically.
  - The switch in `lib/screens/accounts/liabilities/credit_card_payment_screen.dart:378-389` has a `_ => t.creditCardPaymentFailed` **wildcard fallback**, so it is **not strictly exhaustive**. A new subtype would compile, but it would silently fall into the generic message.
  - Reusing `OperationRejected` keeps the existing handling and needs no UI edit in this step. The R4 note about the UI message still applies.

---

## 4. Relationship with the database layer (Q5, unchanged)

- **Two layers:**
  1. **First line (this step):** the Engine policy rejects with a domain result before any write.
  2. **Backstop (already committed, `62d3191`):** `operation_namespaces` (2 rows) plus the direct FK from `financial_idempotency_receipts`. The other five namespace columns are covered transitively. Step 2 tests already prove that unknown, case-variant, whitespace-padded, blank, `income` and `correction` namespaces are rejected in SQL.
- **The lists must be equal for the D-13 First Slice.** The `OperationNamespace` wire names, `WafferlyDatabase.operationNamespaceCatalog` and the seeded rows must all be `{expense, opening_balance}`.
  - If the Engine maps a kind to a namespace the catalog lacks, the DB backstop raises a low-level FK error.
  - If the catalog has a namespace that `OperationNamespace` lacks, the DB is wider than the approved contract.
- **How a mismatch is detected:** the `lib/` import boundary (`test/architecture/drift_sqlite_import_boundary_test.dart`) forbids `lib/financial_engine/` from importing `wafferly_database.dart`. So the two lists stay separate in `lib/`, and **a test in `test/`** compares them (§6.5).
- **Unknown or empty values:** the typed enums make unknown and empty kinds and namespaces unrepresentable at the Engine boundary. Evidence for them is the wire-level check (`d13AdmitsWireName`) plus the Step 2 DB backstop tests.
- **Future change rule:** a later catalog migration, the `OperationNamespace` enum and the policy mapping must change together. The parity test fails on any side alone.

---

## 5. Amendment G: correction and invalidation namespace (open invariant; text only, no code now)

- **Rule:** a correction or invalidation must persist the **original transaction's namespace**, with its **own distinct `operation_id`**.
- **Current state at `3a9b04f`: NOT enforced.**
  - The initiator guards in `schema_v4_phase3_initial_baseline.drift` only match a receipt by book / namespace / `operation_id` / principal. Nothing compares a correction's or invalidation's namespace with the original transaction's namespace.
  - `FinancialCorrectionRecord` and `FinancialInvalidationRecord` carry no namespace field.
- **Open invariant, required before the Drift path supports corrections or invalidations, and before Gate A/B is complete:**
  - Enforce it in the Drift persistence path, and preferably also with a DB guard.
  - Add negative tests: a mismatched namespace is rejected, and a reused `operation_id` is rejected.
- **Until then**, the Engine rejects `OperationKind.correction` and `OperationKind.deletion` on the Drift path, regardless of the original transaction (§2.1, test §6.2).

---

## 6. Tests

Drift-path Engines in the tests are built directly as `FinancialOperationEngine(…, namespacePolicy: const OperationNamespacePolicy.d13FirstSlice())` with spy collaborators:

- a recording `IdempotencyStore` (wrapping the memory store);
- a recording interpreter (wrapping `DefaultFinancialInterpreter`);
- a recording planner (wrapping `DefaultFinancialPlanner`);
- a recording `TraceabilityPort` (wrapping the memory port);
- a recording **`FinancialUnitOfWork` wired through the real `DefaultFinancialExecutor`**, with recording mutation handlers in its registry (amendment F5).

A spy that is not connected to the executor the Engine uses is not evidence. The positive tests therefore first prove the wiring: on an admitted operation, the UoW spy and the handlers record calls.

### 6.1 Positive (Drift path)

- `ExpenseOperation` is admitted: one store lookup and one save, the interpreter and planner run once, the UoW opens once, handlers run, one trace is written, and the result is `OperationSucceeded`.
- `OpeningBalanceOperation` is admitted, with the same assertions.

### 6.2 Negative (Drift path), each with zero side effects

- `IncomeOperation` → `OperationRejected` with reason `operation_namespace_not_allowed:income`.
- `TransferOperation` → rejected the same way (`…:transfer`).
- One table-driven test runs **all 11 non-D-13 kinds**, one operation each. For each, it asserts:
  - the result is `OperationRejected` with the exact reason;
  - `findRecord` and `saveRecord` were called 0 times;
  - the interpreter, planner, UoW and handlers were called 0 times;
  - there were 0 trace writes;
  - nothing is left in the in-flight map: an immediate retry with the same key on an unrestricted Engine runs normally.
- **Correction and Delete (amendment F2):** both are rejected on the Drift path even when the original transaction is an `expense` or an `opening_balance` (`initial_balance`) transaction, with zero side effects.
- **Precedence (amendment F1):** a disallowed operation whose operation-level idempotency key differs from the `ExecutionContext` key returns the policy `OperationRejected`, with 0 store calls and 0 trace writes.
  - The test first shows that the same pair makes `FinancialOperationFingerprint.compute` throw `ArgumentError`, so it is a real precedence check.
  - It also shows that an admitted kind with mismatched keys still reaches the existing `failed` path, which proves the check did not change that behavior.
- **Unknown and empty values:** unrepresentable with the typed enums. Wire-level coverage: `OperationNamespacePolicy.d13AdmitsWireName` is false for `''`, `'   '`, `'not_registered'`, `'Expense'`, `'expense '`, `'income'`, `'correction'` and `'deletion'`, and true for exactly `expense` and `opening_balance`.
- **Determinism:** the same rejected request twice gives an identical result, with zero effects both times.

### 6.3 Hive path regression

- The bootstrap-built Engine executes `IncomeOperation` and `TransferOperation` to `OperationSucceeded`, each producing one journal entry.
- `const OperationNamespacePolicy.unrestricted().admits(k)` is true for all 13 kinds.
- The full existing `flutter test` suite passes unchanged. The baseline is 582/582, and no existing test is edited.

### 6.4 Identity hygiene (amendment F3)

- `OperationKind.values` has 13 entries, with unique, non-empty, lower-snake-case wire names.
- A table of instance → expected kind checks each of the 13 operation classes, to catch copy-paste errors.
- `OperationKind.wireName` equals the fingerprint discriminator strings for all 13 classes, using a fixed table of the strings in `financial_operation_fingerprint.dart:69-89`.
- **Fingerprint outputs unchanged:** golden SHA-256 values for all 13 operations were captured at HEAD `3a9b04f` **before** any code change, and the test asserts that `FinancialOperationFingerprint.compute` still returns them.

### 6.5 Catalog parity (amendment F4) — `test/infrastructure/database/operation_namespace_catalog_parity_test.dart`

- `OperationNamespace.values` wire names == `WafferlyDatabase.operationNamespaceCatalog` == the rows of `operation_namespaces` in a freshly created file-backed temp DB (foreground; no device).
- The D-13 policy mapping's namespaces == `OperationNamespace.values`.
- Every non-D-13 `OperationKind.wireName`, including `correction` and `deletion`, is absent from the live catalog.

### 6.6 Validation for the execution step

- Full `flutter test` and `flutter analyze`, compared with the previous run: 582 passing, and an identical analyzer issue list with no new issues.
- Review of `git status` and `git diff`. No Android, device or emulator.

---

## 7. Files, risks and Step 4 rules

### 7.1 Files changed in Step 3

| File | Change | Reason |
|---|---|---|
| `lib/financial_engine/operations/operation_kind.dart` (new) | `OperationKind` enum (13), `wireName` | Typed submitted-operation identity |
| `lib/financial_engine/operations/operation_namespace.dart` (new) | `OperationNamespace` enum (2, catalog values only) | Typed persisted namespace |
| `lib/financial_engine/operations/financial_operation.dart` | Abstract `OperationKind get operationKind;` | Compiler-enforced identity on the contract |
| The 13 operation files in `lib/financial_engine/operations/` | One getter override each | Each operation declares its kind explicitly |
| `lib/financial_engine/policies/operation_namespace_policy.dart` (new) | Policy, D-13 kind → namespace map, wire check, reason constant | Single owner of the allow-list in the Engine layer |
| `lib/financial_engine/engine/financial_operation_engine.dart` | **Required** `namespacePolicy`; the check as the first statement of `execute`, before `DateTime.now()` and outside try/catch | Path-scoped rejection before any effect |
| `lib/bootstrap/financial_engine_bootstrap.dart` | Passes `namespacePolicy: const OperationNamespacePolicy.unrestricted()` | The Hive path declares its policy explicitly |
| `test/financial_engine/operation_namespace_allowlist_test.dart` (new) | §6.1–§6.4 | Engine contract evidence |
| `test/infrastructure/database/operation_namespace_catalog_parity_test.dart` (new) | §6.5 | Engine/DB parity, kept in `test/` to respect the `lib/` boundary |

**Explicitly not changed:** schema `.drift`, SQL, triggers, seeds, `wafferly_database.dart` and its `.g.dart`, `build.yaml`, `pubspec.*`, `main.dart`, the callers, the fingerprint, the idempotency guard and store, and the executor and UnitOfWork. No codegen: the change is plain Dart with no Drift annotations.

### 7.2 Risks

| # | Risk | Mitigation |
|---|---|---|
| R1 | The Engine enum or mapping and the DB catalog diverge | Parity test (§6.5); the catalog changes only through approved migrations, in the same change set as the enum |
| R2 | A Drift-path Engine is built with `unrestricted()` | The parameter is now required, so the choice is explicit. The Step 4 factory and architecture test are **mandatory**, because a deliberate wrong pairing still compiles |
| R3 | The in-flight guard and the Hive store key on `idempotencyKey` only, not on (book, namespace, operation_id) | Out of scope here: the D-2 key mapping belongs to Step 4 / Gate B. See the Step 4 rule on stores |
| R4 | `OperationRejected` gets a generic UI message | Only produced on the Drift path, which has no UI caller yet; revisit when the Drift path is wired to the UI |
| R5 | `OperationKind` wire names for the 11 non-D-13 kinds look like future namespace names | They are kinds, not namespaces. They never reach the DB until a catalog migration adds them to `OperationNamespace` |
| R6 | Corrections and invalidations do not persist the original namespace | Amendment G (§5): open invariant, blocking before Drift corrections and invalidations and before Gate A/B |
| R7 | A future `FinancialOperation` subclass, including in `test/`, must implement `operationKind` | Intended: compile-time enforcement |

### 7.3 Step 4 rules (recorded now, implemented in Step 4)

1. **One Drift-engine factory** constructs the Drift UnitOfWork, the Drift idempotency store and `OperationNamespacePolicy.d13FirstSlice()` together. An **architecture test** fails if any `lib/` code constructs `FinancialOperationEngine` with the Drift UnitOfWork outside that factory, or with a policy other than `d13FirstSlice()`. **Mandatory** (amendment B).
2. **A Drift Engine must not share a Hive idempotency store** (amendment F7). A Drift-path Engine uses only the Drift receipt store, keyed by D-2 `(book_id, operation_namespace, operation_id)`. It never uses `HiveIdempotencyStore` or a store instance also used by the Hive-path Engine. The factory is the place to enforce this, with a test.
3. Amendment G (§5) must be enforced before the Drift path admits `correction` or `deletion`.

---

## 8. Owner decisions (17 Dec 2026)

| Item | Decision |
|---|---|
| A | Separate `OperationKind` (13, wire names = fingerprint strings) from `OperationNamespace` (catalog values only). Admission is by kind; only `expense` and `opening_balance` are admitted on Drift |
| B / Q4 | `namespacePolicy` is a required parameter with no default. The bootstrap passes `unrestricted()` explicitly. The Step 4 factory and architecture test remain mandatory |
| C / Q1, Q2, Q5 | Reuse `OperationRejected` with reason `operation_namespace_not_allowed:<kind wireName>`; no trace on rejection; typed boundary plus Step 2 DB tests. Rationale corrected: the screen switch has a wildcard fallback |
| D | The check is the literal first statement of `execute()`, before `DateTime.now()`, outside try/catch |
| E | Amendment G recorded as an open invariant (§5); no code now |
| F | Added tests F1–F5 (§6); F6: all earlier tests kept; F7: Step 4 store rule (§7.3) |
| Q3 | Superseded by A: the fingerprint is not edited, and its outputs are pinned by golden tests |
