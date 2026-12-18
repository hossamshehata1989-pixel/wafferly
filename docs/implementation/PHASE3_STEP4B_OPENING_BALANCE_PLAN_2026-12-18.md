# Phase 3, Step 4b — Opening Balance at Account Creation on the Drift Path

**Date:** 18 Dec 2026
**Worktree / branch:** `D:\wafferly-phase3-20261217`, `phase3/uow-gates-20261217`, HEAD `e9f1c15` (verified; tree clean)
**Status:** IMPLEMENTED 2026-12-18 (execution record in §13). Owner decisions recorded in section 11 (2026-12-18). Implemented with no schema, SQL, trigger, seed, `.drift`, `.g.dart`, `build.yaml`, `pubspec` or codegen change. This does not close migration Gate A, B or C, D5, Schema V1 approval or the Hive-to-Drift cutover (meeting the §11.1 item 2 "Gate B requirement" test is not closure of migration Gate B). Hive remains the current app store.
**Revision R1–R7 (2026-12-18):** **Accepted by Owner 2026-12-18** (§12). The source facts above are unchanged: `e9f1c15` is the commit this plan was based on; `3f09f62` is the commit that added this plan.
**Builds on:** `PHASE3_STEP4_DRIFT_UOW_PLAN_2026-12-17.md` (§2.3, §2.4, §8.2, §8.5 and the §11 Owner decisions) and Step 4a (`e9f1c15`).

**Owner decision D4 (binding):** an Opening Balance is recorded ONLY at Account creation. Account + positive Tracking Start + Receipt + Opening Balance rows are written in ONE transaction. Any later change is a balance reconciliation (with a reason), never a later Opening Balance.

---

## 1. Findings that shape the design (verified at `e9f1c15`)

| # | Finding | Evidence |
|---|---|---|
| F1 | On Hive, Account creation and the Opening Balance are two separate writes. `CreateAccountUseCase` calls `AccountService.createAccount` (a Hive `put`), then `AccountTransactionService.createInitialBalance`. This always runs an `OpeningBalanceOperation`, even when the balance is 0, with key `opening-balance-<accountId>` and `isLiability` taken from the UI `SectionType`. | `lib/application/accounts/use_cases/create_account_use_case.dart`, `account_transaction_service.dart:30-60` |
| F2 | The schema already enforces D4. A positive Tracking Start can only be **inserted** before its result exists, because `tracking_start_positive_result_guard_insert` is skipped while the result is absent. Updating a row to positive requires the result to exist, while `idempotency_opening_balance_tracking_start_guard` requires the positive row before the result. So an existing Account can never receive a later Opening Balance. | baseline `.drift` lines 1029-1140 |
| F3 | The deferred FKs make Account + Ledger Account + Tracking Start + result one commit unit: accounts → ledger_accounts, accounts → tracking_starts, ledger_accounts → accounts, and tracking_starts → idempotency_transactions. A positive Tracking Start whose Opening Balance result was not written **fails at COMMIT**, which is a built-in backstop. | baseline `.drift` lines 189-247, 970-1015 |
| F4 | The Planner's Opening Balance record places the Account in `to_account_id` (Asset) or `from_account_id` (Liability), with `categoryId='initial_balance'` and `source='account_creation'`. The schema requires `initial_balance` with from/to/category/subcategory all NULL, and the account identity belongs in `opening_balance_details`. | `default_financial_planner.dart:493-540`; transactions CHECK |
| F5 | The Planner's Opening Balance lines use the symbolic account `opening_balance_equity` (`LedgerSystemAccountIds.openingBalanceEquity`) and the user Account ID. `journal_posting_validation` checks the direction against `accounts.nature_code`: Asset → debit the Account Ledger Account and credit Opening Balance Equity; Liability → the reverse. | planner, trigger lines 836-857 |
| F6 | The Drift `account_types` catalog has 16 rows and no `moneyBorrowed`. The Hive type strings match the catalog codes except `moneyBorrowed`. The Hive `AccountGroup` names (`liquidity`, `investments`, `liabilities`, `receivable`, `savings`) match `group_code`. | `wafferly_database.dart:38-55`, `models/account_type.dart` |
| F7 | `accounts` has no creator/Principal column. A zero/not_entered Account creation therefore leaves no durable Principal or idempotency record. ADR-021 (schema header) says "no Tracking Start financial Receipt / no Account-creation D-13 operation". | baseline `.drift` header and `accounts` table |
| F8 | The schema header names "Engine participation in an external Application Service transaction" as an open technical contract. | baseline `.drift` line 26 |
| F9 | Step 4a: `DriftFinancialEngine.execute` fails closed for `openingBalance` before any read or write. The coordinator accepts only the Expense shape. The source-code mapper and the Ledger resolver list only `manual` and `expense_account`. | Step 4a code |

---

## 2. The Account-creation operation boundary on the Drift path

### 2.1 What creates what

A new Drift-only **Account-opening service** (`DriftAccountOpeningService`) is the only writer of a new Account on the Drift path. It is created only by `DriftFinancialEngineFactory` and exposed as `DriftFinancialEngine.openAccount(request, context, {required OperationScope scope})`. In one SQLite transaction it creates:

1. the Account's **Ledger Account**: `chart_account_id` = `account_asset` or `account_liability` by nature, `linked_account_id` = the Account ID, `linked_account_nature` = the nature, and the Account's currency;
2. the **Account** row: Book from the scope, ID, name, `type_code`/`group_code`/`nature_code` validated against `account_types`, currency, `account_origin='user'`, `ledger_account_id`, and `created_at_utc` from the injected UTC clock;
3. the **Tracking Start** row, in exactly one of three states (§5);
4. for a **positive** opening only, the D-13 Opening Balance operation through the existing Engine (§3).

The request is a typed, Drift-only value (`DriftAccountOpeningRequest`) holding:

- the Account fields above;
- the opening state as a sealed type: `positive(amount, occurredAt, paymentMethod, note)`, `zeroConfirmed(occurredAt)` or `notEntered(occurredAt)`.

The Book and the initiating Principal come only from the required `OperationScope` (D2), as in 4a.

### 2.2 How the Engine joins the same transaction (recommended: Option B)

- **Option A — carry the Account bundle through the Engine.** Extend `OperationExecutionEnvelope` with a typed Account-opening attachment, and let the coordinator write the Account rows first. This changes the Engine contract again, and puts Account-creation data into the financial operation's envelope although ADR-021 says Account creation is not a D-13 operation.
- **Option B (recommended) — the service owns the outer transaction and the Engine joins it.**
  1. The service opens `db.transaction`.
  2. It inserts the Ledger Account, the Account and the positive Tracking Start (already referencing `opening_balance` / operation ID / ordinal 1).
  3. It calls the inner Engine with the `OpeningBalanceOperation`. The coordinator's own `db.transaction` becomes a **savepoint** inside the outer transaction (Drift nested-transaction semantics, routed by zone).
  4. If the Engine result is not `OperationSucceeded`, the service **throws** inside the outer callback, so SQLite rolls back the Account, Ledger Account and Tracking Start too.
  5. Even if a future caller swallowed that failure, the deferred FK from the positive Tracking Start to the missing result would fail at COMMIT (F3).

  Option B needs **no Engine, Guard or fingerprint change** and matches F8. "One transaction" still holds: all rows commit together or not at all.
- **Verification gate (first execution step):** a desktop test on the production holder path (background isolate) must prove two things:
  - a nested `transaction` inside an outer `transaction` commits and rolls back as one unit;
  - Guard reads (`findRecord`) inside the outer transaction see the uncommitted rows.

  If either fails, stop and return to the Owner with Option A.

### 2.3 Standalone Opening Balance stays impossible (D4)

- `DriftFinancialEngine.execute` keeps failing closed for `openingBalance`, exactly as in 4a. The only path to an Opening Balance is `openAccount`.
- **Defence in depth:** before any write, the coordinator's Opening Balance path checks that a positive Tracking Start for this Account already exists in the current transaction and references this exact operation ID. If not, it raises a typed `opening_balance_requires_account_opening` failure.
- The database also enforces D4 (F2). A test proves both layers.
- An `openAccount` call for an Account that already exists is never a "later Opening Balance". It is either a replay or a conflict (§6).

---

## 3. Drift-only projection to the schema shape

The Planner and the shared Hive path stay unchanged (D10). The Drift coordinator translates the current Opening Balance plan:

| Source (Planner) | Drift row | Rule |
|---|---|---|
| `CreateTransactionMutation.record` (type `initial_balance`) | `transactions` | `transaction_type='initial_balance'`. `from_account_id`, `to_account_id`, `category_id` and `subcategory_id` are all **NULL**. `source_code` comes from the explicit mapper, `account_creation` → `account_creation` (one new mapper entry). Amount, currency, payment method, note, occurred time, local date and time zone are handled as in 4a. Book, namespace `opening_balance`, operation ID and Principal come from the envelope. |
| Record: the non-null one of `toAccountId` / `fromAccountId` | `opening_balance_details.account_id` | It must equal the opened Account and the Tracking Start's `account_id`; otherwise a typed failure before any write. |
| Record amount / currency | `opening_balance_details.amount_minor`, `currency_code` | Exact minor units, rejecting excess precision (D8). The currency must equal the Account currency. |
| `TransactionMetadata.occurredAt` | `opening_balance_details.effective_at_utc`, `local_date`, `time_zone_id` | UTC instant, Book-local date through the injected resolver; the same snapshot as the Transaction (Q4). |
| `JournalEntryMutation` | `journals` + 2 `ledger_entries` | The Ledger resolver gains one explicit symbol, `opening_balance_equity` → Chart Account `opening_balance_equity` (Book/currency system Ledger Account). The Account line resolves through `accounts.ledger_account_id`. |

**Plan-shape check:** exactly `[JournalEntryMutation, CreateTransactionMutation]`, record type `initial_balance`, exactly two lines, one of which is the Opening Balance Equity symbol. Anything else is a typed failure before any write.

**Liability check:** `OpeningBalanceIntent.isLiability` must equal (`accounts.nature_code == 'liability'`). Otherwise a typed failure before any write. On Hive `isLiability` comes from the UI section; on Drift the Account's nature is authoritative.

### 3.1 Asset vs Liability ledger sides

| Account nature | Debit | Credit |
|---|---|---|
| Asset (e.g. `cash`, `bank`, `realSaving`) | Account Ledger Account (`account_asset`) | Opening Balance Equity |
| Liability (e.g. `loan`, `creditCard`) | Opening Balance Equity | Account Ledger Account (`account_liability`) |

The Planner already emits these sides (F5). The coordinator persists them unchanged, and `journal_posting_validation` re-checks them against `accounts.nature_code`.

---

## 4. FK/trigger-safe write order (plan §2.4, positive case)

All steps run inside the service's single outer transaction. Steps 4–11 run in the coordinator's savepoint.

| # | Write | Why this position |
|---|---|---|
| 0 | Reads only: Book time zone, currency scale, `account_types` row, Account does not exist yet, Opening Balance Equity Ledger Account exists, and the minor-unit/resolver/mapper checks | Every typed failure happens before the first write |
| 1 | `ledger_accounts` (the Account's Ledger Account) | `account_ledger_currency_insert` on `accounts` needs it; its FK to `accounts` is deferred |
| 2 | `accounts` | FKs to `ledger_accounts` and `tracking_starts` are deferred |
| 3 | `tracking_starts`, already `positive_confirmed`, namespace `opening_balance`, final operation ID, ordinal 1 | The insert guard is skipped while the result is absent; it must exist before step 11 |
| 4 | `financial_idempotency_receipts` | Root of the Transaction FK |
| 5 | `transactions` (draft, normalized NULL from/to/category) | Needs the Receipt |
| 6 | `opening_balance_details` | Needed by `opening_balance_currency_guard`, Journal validation and the result guard |
| 7 | `journals` (draft, primary) | Needs the Transaction |
| 8 | 2 × `ledger_entries` | Only while the Journal is draft |
| 9 | Post the Journal | `journal_posting_validation` checks direction against the details and nature |
| 10 | Post the Transaction | Needs the posted primary Journal |
| 11 | `idempotency_transactions` ordinal 1 | Its guard needs the posted Transaction, the details and the positive Tracking Start |
| 12 | Savepoint release, then outer COMMIT | All deferred FKs resolve |

---

## 5. Zero-balance and not-entered Accounts

| Opening state | Rows written (one transaction) | D-13 operation |
|---|---|---|
| `positive_confirmed` | Ledger Account, Account, Tracking Start (positive), Receipt, Transaction, details, Journal, 2 entries, result | Yes (`opening_balance`) |
| `zero_confirmed` | Ledger Account, Account, Tracking Start (`zero_confirmed`, all opening references NULL) | **No.** No Receipt, Transaction or Journal (ADR-021) |
| `not_entered` | Ledger Account, Account, Tracking Start (`not_entered`, all opening references NULL) | **No** |

- A zero amount is **never** written as an Opening Balance: `amount_minor > 0` is required, and an exactly-zero opening is `zero_confirmed`. This differs from Hive, which runs a zero `OpeningBalanceOperation` (F1).
- A negative opening amount is rejected before any write (Q6).
- Moving from `zero_confirmed` / `not_entered` to a non-zero balance later is a balance reconciliation with a reason (D4), never an Opening Balance. The schema blocks the alternative (F2).

---

## 6. Replay, conflict and Principal isolation

### 6.1 Positive opening (has a D-13 identity)

- **D-2 key:** (Book, `opening_balance`, operation ID = `ExecutionContext.idempotencyKey`, D1), with the 4a `ScopedRequestIdentity` (Principal + fingerprint).
- The fingerprint covers the Opening Balance operation (account ID, amount, `isLiability`, metadata, contexts) but **not** the Account attributes (name, type/group, currency), so the service compares those itself.

`openAccount` first reads, inside the outer transaction, whether the Account `(book, accountId)` exists:

| Situation | Outcome |
|---|---|
| Account absent | Create (§4) |
| Account exists, positive Tracking Start references this exact operation ID, stored Account attributes equal the request, Principal and fingerprint equal | **Replay.** The Engine returns the stored result; zero new rows |
| Same, but another Principal | **Conflict** (4a mechanism; no replay) |
| Same, but another amount or metadata (fingerprint differs) | **Conflict** |
| Account exists but its attributes differ from the request | **Conflict** (typed `account_opening_conflict`) |
| Account exists with `zero_confirmed` / `not_entered`, or a positive Tracking Start for another operation ID | **Conflict.** Never a second Opening Balance (D4) |

- **In flight:** Drift runs transactions on the holder's single connection one after another, so a second `openAccount` for the same Account starts after the first commits and takes the stored path above. The Engine's in-flight Principal check from 4a still applies inside a call.
- True cross-connection concurrency remains Gate B evidence.

### 6.2 Zero / not-entered opening (no D-13 identity)

- An identical retry (same Account ID and attributes, same opening state) is idempotent and returns the existing Account.
- A retry with any difference is a conflict.
- **Principal isolation is not possible** here: `accounts` has no creator column and there is no Receipt (F7). This is Owner question Q5.

---

## 7. Forced-failure rollback, including Account and Tracking Start

- Every typed failure (time zone, precision, resolver, mapper, liability mismatch, plan shape, missing Opening Balance Equity Ledger Account, catalog mismatch) is raised at step 0. Zero rows are written.
- A SQL/trigger failure inside the savepoint (steps 4–11) escapes the coordinator. The executor returns `OperationFailed`, the service throws inside the outer callback, and SQLite rolls back steps 1–3 too.
- **Test 8.5 for Opening Balance:** a test-only TEMP trigger aborts step 10 (posting the Transaction). The test asserts:
  - the result is a failure;
  - zero new rows in `accounts`, `ledger_accounts`, `tracking_starts`, `financial_idempotency_receipts`, `transactions`, `opening_balance_details`, `journals`, `ledger_entries` and `idempotency_transactions`;
  - after the trigger is dropped, the same request succeeds.
- **Backstop test:** a positive Tracking Start without its result, committed directly through the fixture, fails at COMMIT on the deferred FK. This documents F3.

---

## 8. Tests

All tests are desktop-only, on real file-backed databases opened through `WafferlyDatabaseHolder` (production settings). Book time zone `Etc/GMT-2`.

### 8.0 Gate for Option B
- A nested transaction inside an outer transaction commits and rolls back as one unit on the background-isolate executor.
- A read inside the outer transaction sees the uncommitted rows.

### 8.2 Opening Balance positive write (Asset and Liability)
- **Asset (`cash`/`liquidity`) and Liability (`loan`/`liabilities`, plus `creditCard`).** Assert every row value:
  - Ledger Account (chart, linked nature);
  - Account;
  - Tracking Start (`positive_confirmed`, `opening_balance`, exact operation ID, ordinal 1);
  - Receipt (fingerprint, Principal, versions 1/1);
  - Transaction (`initial_balance`, from/to/category/subcategory NULL, `source_code='account_creation'`, posted);
  - details (Account, amount, currency, `effective_at_utc`, local date, time zone);
  - Journal (posted, primary);
  - the two entries with sides per §3.1;
  - result ordinal 1.
- `PRAGMA foreign_key_check` is empty and `PRAGMA integrity_check` is `ok`.
- **`zero_confirmed` and `not_entered`:** Ledger Account + Account + Tracking Start only, and zero rows in every D-13 table.

### 8.3 / 8.4 Replay, conflict, Principal
- Replay with the same key, Principal and payload: zero new rows.
- Conflicts, each with zero new financial or Account rows:
  - another amount;
  - another Principal (stored);
  - other Account attributes;
  - an existing zero/not_entered Account;
  - a positive Tracking Start for another operation ID.
- The same Principal and Account ID in another Book is independent.

### 8.5 Forced failure
- The forced-failure test from §7.
- Engine-level failures roll back the Account bundle: `Africa/Cairo` Book, excess precision, `isLiability` mismatch, missing Opening Balance Equity Ledger Account, `moneyBorrowed`, unknown type.

### D4 enforcement
- `DriftFinancialEngine.execute(OpeningBalanceOperation)` still fails closed: zero rows.
- The coordinator's Opening Balance path without a positive Tracking Start in the transaction fails with `opening_balance_requires_account_opening`: zero rows.

### Architecture and regression
- `DriftAccountOpeningService` is constructed only by the factory, and nothing outside `lib/infrastructure/database/` imports it.
- The existing boundary tests pass unchanged.
- The full `flutter test` and `flutter analyze` match the 4a baseline (652 passing; analyzer list identical).
- Hive account creation and Opening Balance tests are unchanged.

---

## 9. Files to change (Option B; none touched now)

| File | Change |
|---|---|
| `lib/infrastructure/database/drift_account_opening_service.dart` (new) | Request type, sealed opening state, the service (outer transaction, Account bundle, replay/conflict, throw-on-failure) |
| `lib/infrastructure/database/drift_operation_persistence_coordinator.dart` | Opening Balance path: shape check, positive-Tracking-Start precondition, liability check, normalized projection, details insert, §4 order; Expense path unchanged |
| `lib/infrastructure/database/drift_persistence_mappers.dart` | Source mapper `account_creation`; Ledger symbol `opening_balance_equity`; typed failure reasons |
| `lib/infrastructure/database/drift_financial_engine_factory.dart` | `openAccount` on `DriftFinancialEngine`; `execute` keeps failing closed for Opening Balance |
| `test/infrastructure/database/drift_account_opening_test.dart` (new) | §8.0–§8.5 and D4 tests |
| `test/infrastructure/database/drift_persistence_units_test.dart` | Mapper/resolver additions |
| `test/architecture/drift_engine_factory_boundary_test.dart` | Service construction and import rules |
| `docs/implementation/PHASE3_STEP4_DRIFT_UOW_PLAN_2026-12-17.md` | Status line after execution only |

**Not changed:**
- schema/SQL/triggers/seeds, `.drift`, `.g.dart`, `build.yaml`, `pubspec`, codegen;
- the Engine, Guard, fingerprint, Planner, Hive executor/unit of work, bootstrap, `main.dart`, UI and callers;
- Hive `CreateAccountUseCase` / `AccountTransactionService`.

**Option A instead:** it would also change `operation_execution_envelope.dart` and `financial_operation_engine.dart`.

---

## 10. Owner questions

| # | Question | Recommendation |
|---|---|---|
| Q1 | **Transaction ownership:** Option B (the service owns the outer transaction; the Engine joins as a savepoint) or Option A (an Account bundle in the Engine envelope)? | **B**, subject to the §8.0 gate |
| Q2 | **Operation ID of the opening:** keep the Hive convention `opening-balance-<accountId>` (deterministic per Account) or a command-ingress ID supplied by the caller? | Caller-supplied `ExecutionContext.idempotencyKey` (D1), with the Hive-style value acceptable. It must be stable across retries |
| Q3 | **Ledger Account ID** of a new user Account: deterministic (e.g. `la_<accountId>`) or a generated UUID? | Deterministic, for replay comparison |
| Q4 | **`effective_at_utc`** = `TransactionMetadata.occurredAt` exactly, and Tracking Start `tracking_started_at_utc` = the same instant? | Yes, both, with the Book-local date from the resolver |
| Q5 | **zero/not_entered idempotency and Principal:** accept Account-ID-plus-attributes idempotency with no Principal isolation, or record a creator? Recording one needs a schema change, out of scope here. | Accept for 4b and record it as open item (g) before cutover |
| Q6 | **Negative opening amounts** (e.g. an overdrawn bank account as an Asset): reject at creation (then reconcile with a reason), or model them differently? | Reject; follow with a reconciliation |
| Q7 | **Account attributes in idempotency:** which fields must match for a replay (name, type, group, nature, currency)? | All five; any difference is a conflict |
| Q8 | **System Ledger Accounts per Book/currency** (Expense, Opening Balance Equity): who provisions them in production? 4a and 4b tests insert them. | Record as open item (h) before cutover; Book bootstrap workflow |
| Q9 | **Hive → Drift Account classification:** Hive type strings match `type_code` except `moneyBorrowed` (not in the catalog). How should a `moneyBorrowed` Account map at cutover? | Open item (i); 4b rejects it with a typed failure |
| Q10 | **zero vs not_entered at the boundary:** Hive's request carries only a `double balance`, so 0 cannot distinguish "confirmed zero" from "not entered". Should the Drift request require an explicit opening state? | Yes; the sealed opening state is required, with no default |

No schema, SQL, trigger or `pubspec` change is needed for Option B. If the §8.0 gate fails, the fallback (Option A) is still schema-free but changes the Engine contract, so it returns to the Owner first.

---

## 11. Owner decisions (2026-12-18)

These answers to Q1–Q10 are binding for Step 4b execution.

| # | Decision |
|---|---|
| Q1 | **Option B**, subject to the §8.0 nested-transaction gate. If the gate fails, **stop** and return to the Owner with Option A. |
| Q2 | Operation ID = caller-supplied `ExecutionContext.idempotencyKey` (D1). It must be stable across retries. The Hive-style value `opening-balance-<accountId>` is acceptable. |
| Q3 | The Ledger Account ID is **deterministic per Account**. |
| Q4 | `opening_balance_details.effective_at_utc` and `tracking_starts.tracking_started_at_utc` = `TransactionMetadata.occurredAt` (UTC). The Book-local date comes from the injected resolver. |
| Q5 | Accepted for 4b. Open item **(g)** before cutover: a zero/not_entered Account creation has no Principal isolation or creator record. |
| Q6 | A **negative** opening amount is rejected at creation with a typed failure before any write. Later changes go through reconciliation with a reason. |
| Q7 | **All five** Account attributes (name, type, group, nature, currency) must match for a replay. Any difference is a conflict. |
| Q8 | Open item **(h)** before cutover: provisioning of system Ledger Accounts (Expense, Opening Balance Equity, …) per Book/currency, through the Book bootstrap workflow. |
| Q9 | Open item **(i)** before cutover: Hive `moneyBorrowed` mapping at cutover. 4b rejects `moneyBorrowed` with a typed failure. |
| Q10 | An explicit sealed opening state (`positive` / `zeroConfirmed` / `notEntered`) is **required**, with no default. **UI requirement:** account creation must ask the user to choose "zero" vs "enter later". |

### 11.1 Additions from the Step 4a code review

1. **Expense plan-shape check (in 4b scope).** The coordinator gets an explicit Expense plan-shape check: the Journal has **exactly two lines**; anything else is a typed failure before any write. A test covers it.
2. **Gate B requirement.** Two engine instances, both created by `DriftFinancialEngineFactory` over the same database, run concurrently with the same D-2 key. The outcome must be a **replay or a conflict**, never a generic write failure.
3. **Open item (j) before cutover:** Principal **authorization** for the Book. An FK existence check is not authorization.

### 11.2 Open items before Drift cutover (continuing Step 4 plan §11 (a)–(f))

- **(g)** zero/not_entered Account creation: no Principal isolation, no creator record.
- **(h)** System Ledger Account provisioning per Book/currency (Book bootstrap).
- **(i)** Hive `moneyBorrowed` → Drift catalog mapping.
- **(j)** Principal authorization for the Book.
- **(k)** Treatment of imported transactions relative to an Account's Tracking Start (rows dated before vs at/after it, date-only rows, import shortfall). This item did not exist before this revision; it is added here and is **closed by OD-06** (§11.3).
- **(l) Typed Guard conflict — pre-cutover requirement.** The service currently detects `IdempotencyConflictException` from the message string/prefix that the Engine returns in `OperationFailed`. This is not a stable typed contract. A typed conflict result must replace string-prefix classification before cutover. Added 2026-12-18 after implementation.
- **(m) Race-replay trace identity.** When the coordinator's race check replays a committed result, the returned result is correct, but the in-memory trace still lists the Planner's unused transaction ID instead of the stored transaction ID. This is an open trace-consistency issue. Step 4b is not expanded to modify the Engine. Added 2026-12-18 after implementation.

### 11.3 Owner decision OD-06 (2026-12-18): imports and the Tracking Start boundary

1. **Before the Tracking Start:** imported rows dated before the Account's Tracking Start are **history-only**. They create no Transaction, Journal or Ledger entry, have no balance effect, and never create a Temporary Debt automatically.
2. **At or after the Tracking Start:** imported rows go through Review → Confirm → `FinancialOperationEngine`.
3. **Import shortfall:** a shortfall never auto-creates a Temporary Debt. The user resolves it, or explicitly confirms a borrowing.
4. **Boundary:** the comparison uses UTC instants.
5. **Date-only rows:** a date-only row on the Tracking Start's local day goes to the user. The system never invents a time (for example, midnight).
6. **Engine input:** any row sent to the Engine must carry a valid instant.
7. **History-only store:** a requirement for the next baseline.
8. **Scope:** Step 4b implements no import behaviour.

### 11.4 Note for the next schema baseline: Owner-approved G1 (Temporary Debt per Book and currency)

**Scope:** a requirement for the next schema baseline only. Step 4b does not change the schema, SQL, Drift declarations, generated files or code for G1.

- **Reference:** commit `bd0b6709dd1a1a1c703f433982ae89098bb9675e`.
- Temporary Debt uses `system_key = 'temp_debt_account'`, with **one system Account per `(book_id, currency_code)`**.
- Settlement must use the same currency. Cross-currency settlement requires an explicit Exchange operation first.
- The current `uq_accounts_system_key_per_book(book_id, system_key)` uniqueness rule must be reconciled with G1 in the next schema baseline.
- **Do not weaken uniqueness for every System Account.** Keep the existing cardinality rules for the other system keys. Design the Temporary Debt per-currency uniqueness and its exact-key lookup specifically.

---

## 12. Revision R1–R7 (2026-12-18) — Accepted by Owner 2026-12-18

**Approval:** the Owner explicitly accepted R1–R7 on 2026-12-18. That acceptance is the controlling approval. The R7 advisory below is kept as historical input only and is not an approval authority. Owner decision Q1 (Option B, subject to Gate 8.0) remains binding and unchanged.

**R7 — ChatGPT advisory review:** Option B is technically acceptable subject to Gate 8.0 passing. This is advisory input, not an Owner approval. Existing Owner decision Q1 remains binding.

R1–R6 refine §2, §3, §5, §6 and §7. Where they are stricter than the earlier text, they govern.

### R1 — Pre-INSERT state table (evaluated before any write)

`openAccount` reads the stored state for `(book, accountId)` and the D-2 key inside the outer transaction, and classifies it before writing anything:

| State | Condition | Outcome |
|---|---|---|
| **Create** | No Account; no conflicting Ledger Account ID; no prior Receipt or Result for the D-2 key | Write the bundle (§4) |
| **Replay** | Account + Tracking Start + ledger identity (R2) complete, **and** Receipt + Result complete, **and** all match the request | Return the stored result; zero new rows |
| **Conflict** | The stored chain is complete, but the new request differs from the stored data | Typed conflict; zero new rows |
| **Integrity failure** | Any of Account / Tracking Start / Receipt / Result is present but incomplete, or the relationships between them do not match | Typed integrity failure; zero new rows |

- An Account with a missing part of the chain is **not** a replay and is **never** auto-completed.
- A Receipt without a complete Result is never treated as "nothing happened".
- For `zeroConfirmed` / `notEntered`, a complete chain is Account + Tracking Start + ledger identity, with no Receipt or Result for the D-2 key.

### R2 — Ledger identity in replay validation

The account-opening replay validation compares:
- `ledger_account_id`, `chart_account_id`, `linked_account_id`, `linked_account_nature`, currency;
- `account_origin`;
- the five Account attributes (name, type, group, nature, currency; Q7).

This is a **separate account-opening replay validation**. The shared Engine financial request fingerprint is **not** changed.

### R3 — Sealed `openAccount` result

`openAccount` returns a sealed result: an **Account snapshot** plus an **optional** Opening Balance operation result.
- `zeroConfirmed` / `notEntered` have **no** D-13 operation (ADR-021). Their result carries no operation result.
- An `OperationSucceeded` is never fabricated for them.

### R4 — Semantic plan validation (content, not line count)

| Plan | Required content |
|---|---|
| **Opening Balance** | Exactly the Account's Ledger Account and Opening Balance Equity; the same amount and currency on both lines; debit/credit direction correct for the Account nature (§3.1); consistent with `OpeningBalanceIntent` (account, amount, currency, nature) |
| **Expense** | The two correct accounts (Expense; source Account), directions (debit Expense, credit source), amount and currency |

This replaces the "exactly two lines" check of §11.1 item 1 with a content check.

### R5 — Opening Balance Equity resolver

- Exact lookup of `chart_account_id = 'opening_balance_equity'` in the same Book and currency.
- It verifies the system-account identity: the Chart Account is a system equity account with normal side credit, and the Ledger Account is not linked to a user Account.
- No fuzzy lookup and no auto-creation. Provisioning is open item (h).

### R6 — Typed failures, all before any write

| Input | Outcome |
|---|---|
| Zero balance | Must be `zeroConfirmed`: no D-13 operation, no financial row |
| `positive(0)` | Rejected; a zero balance may come only from an explicit `zeroConfirmed` |
| Negative amount | Rejected (Q6) |
| Non-UTC instant | Rejected; no silent conversion |
| Missing Opening Balance Equity Ledger Account | Rejected |
| Account / Ledger Account ID collision | A distinct typed failure, separate from Replay and from incomplete data (integrity failure) |
| `moneyBorrowed` | Rejected; no invented mapping (Q9, open item (i)) |

---

## 13. Execution record (2026-12-18)

**Status:** Step 4b IMPLEMENTED on `phase3/uow-gates-20261217`, starting from `3f09f62`. Option B was implemented under Q1, only after Gate 8.0 passed. Revision R1–R7 was accepted by the Owner on 2026-12-18.

### 13.1 Gate 8.0: PASSED, 3/3 runs

Gate 8.0 ran on the real path: production holder settings, the factory-built Engine with its real `IdempotencyGuard`, the real `DriftIdempotencyStore` and the real coordinator, on one database. No mocked Guard or Store.

1. **Uncommitted rows are visible:** inside the outer transaction, the Guard and Store see uncommitted rows. The real Guard replays from them with zero new rows. An uncommitted Receipt with no Result raises `receipt_without_result`.
2. **Outer failure rolls back the nested Engine work:** zero rows remain, and the same key afterwards runs fresh.
3. **Engine failure rolls back the outer unit:** the `OperationFailed` is turned into a throw, and the whole unit rolls back, including the Account rows.
4. **Commit-time failure rolls back the whole unit:** a deferred-FK failure at the outer COMMIT rolls back the whole unit, and the connection stays usable.

Scope limitation: The nested Engine operation exercised by Gate 8.0 was an Expense, which was the operation available on the Drift persistence path at the time. Gate 8.0 validates the real Engine/Guard/Store/coordinator transaction integration and rollback behavior; it does not constitute an end-to-end test of an Opening Balance command through the Engine. Opening Balance persistence through `openAccount` on the real Drift database is covered separately by the Step 4b tests in `test/infrastructure/database/drift_account_opening_test.dart`. At the time of the original Step 4b validation (§13.2), that file contained 35 tests. The two R4 semantic-validation tests added in the follow-up bring the file's total to 37 tests. Together with the 4 tests in `drift_account_opening_gate_test.dart`, the two files now contain 41 tests.

### 13.2 Validation evidence

| Check | Baseline (`3f09f62`, clean tree) | After Step 4b |
|---|---|---|
| `flutter test` (full suite) | 652 total: 651 passed, 1 failed (the 4a "8.5 forced mid-operation failure" timeout under load; that file passed 19/19 in isolation), 0 skipped | **691 passed, 0 failed, 0 skipped** (652 + 4 Gate 8.0 + 35 Step 4b) |
| `flutter analyze` (full, sorted diagnostic list) | 776 entries: 262 errors, 81 warnings, 433 infos | **Identical to the baseline**: 776 entries (262 errors, 81 warnings, 433 infos) |

- **The analyzer is not clean.** The pre-existing diagnostics are unchanged. The new and changed Step 4b files add no diagnostics.
- **Transient failure:** the first post-change full run had one failure. In `wafferly_database_holder_test.dart`, the H5 teardown hit a Windows file lock (`PathAccessException`, errno 32) while deleting its temp directory. That file passed in isolation (6/6), and the full-suite rerun passed 691/691.

### 13.3 Not changed

- Schema, SQL, triggers and seeds; `.drift`, `.g.dart`, `build.yaml`, `pubspec` and codegen.
- The Engine, Guard, fingerprint and Planner; the Hive path, bootstrap, `main.dart` and the UI.

### 13.4 Not completed by Step 4b

- Migration Gate A, B and C closure; D5; Schema V1 approval; the Hive-to-Drift cutover. Hive remains the current app store.
- Open items (a)–(j), (l) and (m) remain open before cutover; (k) is closed by OD-06. The G1 note (§11.4) is for the next schema baseline.
