# Wafferly — Debt Delta Reconciliation

**Review date:** 2026-12-05  
**Source package:** `Wafferly_Debt_Delta_20261205-130525.zip`  
**Review type:** Read-only source and repository-evidence reconciliation  
**Code/schema/ADR changes:** None  
**Tests executed in this review:** None (Dart/Flutter SDK is not available in the review runtime)

## 1. Source package integrity and limitations

- The archive contains `RECONCILIATION_REPORT.txt`, `DEBT_SOURCE_SHA256.csv`, and the project source tree.
- The PowerShell transcript reports `robocopy` copied 2,840 files with 0 failed files.
- The archive was independently opened and all entries were read successfully with Python's ZIP reader (`testzip()` returned no corrupt entry).
- `Compress-Archive` printed an error involving a long Unicode path, then the script printed `Created` regardless. Therefore its success message was misleading. The resulting ZIP is nevertheless readable and contains all 2,840 file entries.
- The archive excludes `.git`; the repository identity/status is therefore taken from the included PowerShell report, not reconstructed from Git objects.
- The copy includes generated/platform tooling output under `windows/flutter/ephemeral` and Android `.kotlin` logs. These are not used as debt implementation evidence.

## 2. Repository identity — reconciled

| Item | Captured value |
|---|---|
| Branch | `feature/drift-cutover` |
| HEAD | `b64a9fe4783db66dcd2ff6c9bb43753dbb9640cb` |
| Upstream | `origin/feature/drift-cutover` |
| Ahead / behind | `+0 / -0` |
| Working tree | Dirty |
| Tracked modified files | 14 |
| Staged diff | Empty |
| Tracked diff vs HEAD | 2,005 insertions / 1,104 deletions |

The 14 tracked modifications include localization, account/debt screens/navigation, Manage, budget service, payment-method sheet, Drift probe, configuration/lock/platform generated files. The largest displayed diff is `lib/widgets/expense_entry/payment_method_sheet.dart`; it is not part of the Generic Debt implementation slice. Do not discard or bulk-restore any of these changes.

The report contains the full `git status --porcelain=v2 --branch --untracked-files=all` and untracked inventory. D3/D4 directories and tests remain untracked in this captured tree.

## 3. D3 / D4 source presence and fingerprint baseline

The archive contains the complete expected path set:

- D3: 10 source files under `lib/core/debt/domain/` and 2 test files under `test/core/debt/`.
- D4: 5 source files under `lib/features/personal_debt/domain/` and 3 test files under `test/features/personal_debt/`.

`DEBT_SOURCE_SHA256.csv` records SHA-256 for all 20 D3/D4 source and test files. These are now the fingerprints for this captured 2026-12-05 working-tree snapshot. The prior audit evidence register recorded the paths but did not include a comparable per-file SHA-256 table; therefore these hashes establish a new exact baseline and must not be described as proof that every file is byte-identical to the November archive.

### D3 evidence

- `DebtCommandContext` requires Book, Principal Initiator, idempotency key, occurred-at time and normalized source channel; Member Actor is optional.
- Recognition/settlement request types are typed and carry source, counterparty, direction/position, movement or settlement asset account, and amount.
- `DebtRequestValidator` performs pure cross-field checks for Book, counterparty Book, direction, currency and avoiding use of the debt position account as the movement/settlement asset account.
- These checks do not establish repository existence, Principal authorization, Account status/nature or durable same-Book foreign-key enforcement.

### D4 evidence

- `PersonalDebtAgreement` is immutable and deliberately has no outstanding balance, paid total, due total or independent settlement status.
- `PersonalDebtRecognitionCommand.toGenericRequest()` and `PersonalDebtSettlementCommand.toGenericRequest()` map to Generic Debt requests.
- Personal Debt validation is pure and snapshot-based; the source comments leave existence/access/Account/Book-scoped FK checks to application/infrastructure.
- The adapter tests prove request mapping and identity/source preservation. They do not call `FinancialOperationEngine` or prove persisted financial execution.

## 4. D5 delta findings — blockers remain present in the captured source

### D5-P0-01 — Real Drift/SQLite FinancialUnitOfWork: OPEN

- `FinancialUnitOfWork` is an abstraction.
- The inspected concrete implementation is `MemoryFinancialUnitOfWork`, which uses rollback callbacks rather than a database transaction.
- `FinancialEngineBootstrap` wires `const MemoryFinancialUnitOfWork()` into `DefaultFinancialExecutor`.
- No production Drift-backed FinancialUnitOfWork was found in the application Dart source.

### D5-P0-02 — Atomic durable idempotency: OPEN

- Bootstrap selects `HiveIdempotencyStore` when an idempotency Hive box is supplied, otherwise `MemoryIdempotencyStore`.
- `IdempotencyGuard` executes the financial action first, then calls `store.saveRecord(...)` after a successful result.
- The receipt/result persistence is therefore outside the executor's UnitOfWork and is not proven atomic with transaction/journal/ledger effects.

### D5-P0-03 / P0-04 — Book and Principal provenance: OPEN

- `ExecutionContext` contains idempotency, schedule references, optional Member Actor, source and command type; it has no Book ID or Principal Initiator ID.
- `FinancialTransactionRecord` has optional Member Actor and schedule references; it has no Book ID or Principal Initiator ID.
- D3's `DebtCommandContext` already requires Book and Principal, so the shared financial execution contract still cannot durably carry the complete debt provenance.

### D5-P1 — Generic Debt application/operation integration: OPEN

A whole-Dart-source search found no implementation of:

- `GenericDebtCommandService`;
- `CreditCardDebtAdapter`;
- a Personal Debt application adapter preparing and executing a `FinancialOperation`;
- Personal Debt operation branches in the interpreter/planner/fingerprint pipeline.

`toGenericRequest()` is mapping only. No Personal Debt financial write path is demonstrated.

### Credit Card mandatory Generic Debt ingress: NOT IMPLEMENTED

- `TransactionApplicationService.addCreditCardCharge()` constructs `CreditCardChargeOperation` and directly calls `_engine.execute(operation, context)`.
- `addCreditCardPayment()` constructs `CreditCardPaymentOperation` and directly calls `_engine.execute(operation, context)`.
- Both specialized operations remain in the shared FinancialOperationEngine path, preserving the existing specialist model.
- No Generic Debt ingress/adapter appears before those calls in the captured source.

Thus the current code satisfies “Credit Card uses the shared FinancialOperationEngine” but does not satisfy the owner-confirmed stronger rule: “Credit Card is a mandatory Generic Debt Core consumer.” The required change is routing through the shared ingress and adapter while retaining the existing specialized operations and card-specific guards/policies. Do not replace card operations with generic posting logic.

## 5. Phase 0 disposition

**Delta-only baseline reconciliation: COMPLETE for the captured 2026-12-05 source package.** The active branch/HEAD/status, tracked/staged/untracked state, D3/D4 path presence and current D3/D4 fingerprints are recorded. The earlier audit findings were checked against the newly supplied source where the relevant paths exist; D5 blockers and the mandatory Credit Card ingress gap remain.

**Limitations:** this review did not compare every D3/D4 file byte-for-byte against the November archive because the earlier evidence register did not retain per-file hashes and that archive was not part of this upload. It also did not run Flutter/Dart tests. The current 20-file hash manifest is the new reproducible baseline.

## 6. Next implementation gate — do not start product writes yet

Proceed in this order:

1. **Phase 1 contract closure:** reconcile D5 design docs with the owner-confirmed mandatory Credit Card consumer decision; settle module-code persistence compatibility, source-reference serialization, Personal Debt agreement persistence and position-account strategy.
2. **Phase 2 financial foundation:** implement/verify one real Drift/SQLite transaction-scoped UoW; move durable idempotency lookup/conflict/result into the same transaction; propagate Book and Principal independently from Member Actor; revalidate settlement preconditions inside the transaction.
3. **Phase 3/4 shared ingress + Credit Card adapter:** introduce the shared debt command ingress and mandatory Credit Card adapter. Route existing charge/payment through it while preserving specialist operations and regression behavior.
4. **Phase 5 Personal Debt adapter:** only after Phase 2 gates pass, convert Personal Debt requests into approved FinancialOperations and persist agreement/source linkage atomically without a duplicate balance.

Do not enable production debt writes until atomicity, idempotency, provenance, source persistence, concurrency and Credit Card regression gates are demonstrated.

## 7. Preservation rules

- No `git reset --hard`, `git clean`, broad checkout/restore, or deletion of untracked files.
- No claim that D4 tests passed; they were not run in this review.
- No claim that Drift probes prove production Drift UoW wiring.
- No parallel debt balance, card balance or debt ledger.
- No direct writes from debt UI/product modules; FinancialOperationEngine remains the sole authoritative financial execution boundary.
- Update the implementation/evidence registers after each closed gate, before moving to the next phase.