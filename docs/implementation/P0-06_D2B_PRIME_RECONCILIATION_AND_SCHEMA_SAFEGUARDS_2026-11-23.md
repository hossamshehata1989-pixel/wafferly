# Wafferly P0-06 — D2B′ Prime Reconciliation & Schema Safeguard Review

**Review date:** 2026-11-23  
**Mode:** Read-only reconciliation of supplied SQL candidates, object inventories, ADR/decision-lock material, and migration evidence  
**Disposition:** **OPEN — no schema promotion authorized**  
**Project changes:** None. No source, SQL, `.drift`, ADR, dependency, or test files were modified.

---

## 1. Executive decision

The restored D2 candidate is the stronger structural baseline than the earlier D2B′ Prime SQL **for the safeguards visible in the supplied SQL artifacts**. Prime must not be promoted unchanged.

Direct SQLite execution of the three supplied SQL scripts in an in-memory review database succeeded. The resulting object counts were:

| Artifact | Tables | Explicit indexes | Triggers | Views | Total |
|---|---:|---:|---:|---:|---:|
| D1 / baseline `schema_v4_core.sql` | 18 | 12 | 46 | 1 | 77 |
| D2B′ Prime `schema_v4_core_d2_candidate.sql` | 19 | 14 | 38 | 0 | 71 |
| D2 restored `schema_v4_core_d2_restored_candidate.sql` | 19 | 14 | 46 | 1 | 80 |

This is static SQL execution evidence only. It does **not** prove Drift code generation, SQL↔Drift parity, app integration, production transaction ownership, or migration acceptance.

**Recommendation:** retain the restored D2 SQL + matching restored `.drift` as the leading reconciliation candidate. Do not call it canonical, do not overwrite the project’s active schema, and do not cut over until all acceptance gates below pass.

## 2. Exact object-level reconciliation

### 2.1 D2B′ Prime → D2 restored

The restored candidate adds these eight safeguards as named triggers:

1. `currencies_identity_scale_immutable`
2. `account_system_identity_immutable`
3. `system_account_classification_immutable`
4. `transaction_insert_must_be_draft`
5. `transaction_account_currency_and_semantics_update`
6. `transaction_frozen_after_journal_post`
7. `journal_insert_must_be_draft`
8. `ledger_entry_draft_only_update_validation`

It also restores the `posted_ledger_entries` view.

Additionally, `ledger_account_mapping_update_guard` has a changed definition and must be reviewed as a semantic change, not merely counted as the same object name.

No named object was removed when comparing the Prime object inventory with the restored candidate. The restored candidate therefore has a strict superset of named objects plus at least one changed trigger definition.

### 2.2 Why these differences matter

- **Draft-only insertion and update validation:** prevent bypassing the intended Draft → validation → Posted lifecycle.
- **Post-posting transaction freeze:** protects the financial event after its Journal is posted.
- **Currency identity/scale immutability:** prevents reinterpretation of stored minor-unit amounts by changing currency precision after data exists.
- **System-account identity/classification immutability:** protects stable system accounts and their financial meaning.
- **Posted ledger view:** provides a defined read surface that includes only eligible posted Journal/Transaction rows; it is relevant to ADR-082's post-cutover balance authority.

The view is necessary but not sufficient for ADR-082. The actual balance repository must still query the correct Book-scoped Account→Ledger mapping and currency, with exact arithmetic and correct asset/liability signs.

### 2.3 Baseline → restored differences

The restored candidate adds:
- `principals` table;
- `ix_books_owner_principal`;
- `ix_transactions_initiator_date`.

The following baseline triggers have changed definitions in the restored candidate:
- `account_classification_immutable_after_post`
- `receipt_requires_posted_transaction_insert`
- `system_account_classification_immutable`
- `transaction_frozen_after_journal_post`

The restored schema also has the Principal and initiator provenance model required by the approved identity decisions: Book owner Principal and Transaction initiating Principal remain separate from the optional selected Member Actor.

## 3. Decision-lock and ADR alignment

### 3.1 Atomicity and durable idempotency — ADR-075 / P0 lock / D-13

The schema must support, but cannot itself implement, the required single SQLite transaction:
- resolve trusted Principal and Book before replay;
- insert/claim the operation receipt first inside the same transaction;
- detect replay vs changed-payload conflict using the scoped operation identity and fingerprint;
- write all Transactions, Journals, Ledger Entries, corrections/invalidations, and result associations through the same transaction-scoped executor;
- validate complete results before commit;
- roll back the receipt and all financial effects together on any failure.

The restored schema’s receipt/result associations and immutability constraints are structural support. They do not prove that a production `FinancialUnitOfWork` exists or that every repository shares its executor. Gate A and Gate B remain OPEN.

### 3.2 Identity — approved D2-A decisions / P0-03

The candidate must preserve:
- one stable local Principal;
- one uniquely resolved owned Book;
- owner Principal separate from Financial Member;
- `initiated_by_principal_id` separate from `actor_member_id`;
- `actor_member_id = NULL` unless a user explicitly selected an actor;
- canonical logical operation identity `(book_id, operation_namespace, operation_id)`.

The restored candidate contains Principal and initiator provenance columns/indexes. This is consistent with the approved identity decisions, but does not prove runtime Principal/Book resolution or BookAccessPolicy enforcement. Scheduled/system operation provenance remains outside the approved First Slice unless separately resolved.

### 3.3 Money, currency, and balance authority — ADR-081 / ADR-082 / P0-04

Required target behavior:
- exact bounded integer minor-unit persistence;
- no SQLite REAL/double as financial truth;
- Book-scoped Accounts, Ledger Accounts, Transactions, Journals and Entries;
- Account→Ledger mapping constrained by Book and currency;
- post-cutover balance derived from Posted Ledger Entries, filtered by Book and currency;
- corrections and invalidations append new financial effects rather than mutating posted history;
- FX/cross-currency transfers remain prohibited until a separately approved FX operation exists.

The restored candidate contains the currency and mapping safeguards identified in P0-04. The current Hive app remains the source of truth before cutover, and the legacy `double` balance/projection path remains a migration boundary risk. No claim of exact legacy conversion is supported.

## 4. Index and foreign-key review disposition

The supplied object inventories show 14 explicit indexes in both D2 Prime and D2 restored. Restored retains the Prime index set and adds no further named explicit index relative to Prime. It includes the two identity-related indexes absent from D1:
- `ix_books_owner_principal`
- `ix_transactions_initiator_date`

This is directionally aligned with the Principal/Book model. Index existence alone does not prove query plans, uniqueness semantics, or performance.

The supplied restoration evidence records the following specific FK/constraint safeguards:
- `UNIQUE (book_id, account_id, currency_code)` on `accounts` as the parent key for the Balance Change composite FK;
- restored composite FK from `idempotency_balance_changes(book_id, account_id, currency_code)` to the matching Account tuple;
- `ledger_entries.line_number BETWEEN 0 AND 999`;
- a clean `PRAGMA foreign_key_check` in the restoration fixture.

These are positive candidate-level evidence. Before promotion, the final review must compare every table’s `PRAGMA foreign_key_list`, primary/unique constraints, CHECK expressions, and index columns/order across the exact SQL and generated Drift schema. The available review evidence does not establish production migration compatibility for all historical Hive records.

## 5. Migration and toolchain evidence — what is and is not proven

### Proven in supplied evidence / review execution
- All three SQL scripts execute in an in-memory SQLite database.
- The restored candidate produces 19 tables, 14 explicit indexes, 46 triggers, and one view.
- The restoration report records SQL and raw `.drift` DDL producing the same 80 named object/type pairs in its preparation environment.
- The restoration report records targeted fixture checks for currency immutability, system account identity/classification, mapping compatibility, composite balance-change FK, Draft-only writes, ledger line bounds, posted-view filtering, initiator/event freeze, and foreign-key integrity.
- Prior Drift 2.31.0 isolated compatibility evidence records successful dependency resolution, code generation, targeted analysis, schema smoke test and preliminary rollback probes.

### Not proven / must remain open
- Combined application dependency resolution for Drift 2.31.0 with the current Hive generator/toolchain.
- Reproducible clean Dart code generation and full package analysis in the actual project.
- SQL↔generated Drift parity for the exact restored files staged in the project.
- Two independent SQLite connections and concurrent receipt-claim behavior on the selected target dependency/runtime.
- Crash/restart recovery and receipt-first atomicity in the production `FinancialOperationEngine`.
- A production Drift `FinancialUnitOfWork` shared by every participating repository.
- Complete Hive-to-Drift import (if any) with exact-value diagnostics and financial equality checks.
- Android/iOS application startup, persistence, backup/restore, and recovery after interrupted operations.
- End-to-end Posted Ledger balance correctness for assets and liabilities, including reconciliation and correction/invalidation cases.

The migration inventory describes a clean Drift cutover before external friend testing and does not authorize dual-write. Hive remains the source of truth until a separately approved cutover.

## 6. Consolidated P0 blockers carried forward

| Area | Current finding | Required proof before closure |
|---|---|---|
| Atomicity (Gate A) | Active app still uses compensating/in-memory rollback; no production SQLite UoW | Failure injection across all participating repositories proves all-or-nothing SQLite commit/rollback |
| Durable idempotency (Gate B) | Existing Hive receipt is saved after financial action; target receipt-first design not production-wired | Same request replay, changed payload conflict, concurrent independent connections, process interruption/restart, durable result completeness |
| Identity (P0-03) | Current command context lacks trusted Book/Principal; placeholder operation IDs and implicit actor selection remain | Composition-root Principal/Book resolution, fail-closed access policy, stable operation IDs, explicit actor selection only |
| Currency/ledger (P0-04) | Current Hive balance uses double; projection converts double; transfer guard invocation not proven globally | Exact import diagnostics, complete guard-path trace, posted-ledger balance/sign matrix |
| Schema/compatibility | Restored candidate is not canonical and actual app parity/toolchain remains incomplete | Exact restored SQL/.drift parity, FK/index/trigger semantic audit, combined dependency resolution |
| Migration/recovery | No full Hive import/equality/restore proof | Deterministic fixture import, source-to-target reconciliation, backup/restore and interrupted-cutover tests |

## 7. Required acceptance sequence

1. Freeze the exact restored SQL and `.drift` files as review inputs only; record hashes. Do not replace active project files yet.
2. Generate Drift code from the exact restored `.drift` in a disposable, reproducible workspace.
3. Run SQL↔generated-Drift parity and compare tables, columns, PKs, unique constraints, FKs, indexes, triggers, views, CHECKs, and seed data.
4. Execute trigger/FK negative tests, including each of the eight restored safeguards and the changed mapping guard.
5. Prove receipt-first idempotency using two independent connections and failure/restart injection.
6. Implement and test a real transaction-scoped Drift UnitOfWork in the authorized implementation phase; prove all repositories share the same executor.
7. Run the approved First Slice identity and operation commands with trusted Principal/Book resolution.
8. Run exact-money, currency-mapping, Posted Ledger balance, reconciliation, correction, and invalidation matrices.
9. Decide whether the clean cutover requires data import. If import is used, prove exact representability and financial equality; otherwise record the approved clean-start boundary explicitly.
10. Only after Gate A, B and C are formally closed may D5 Financial Operations integration proceed.

## 8. Final disposition

**Keep:** D2 restored SQL + its exact matching restored `.drift` as the leading reconciliation candidate.

**Do not promote:** D2B′ Prime unchanged; it omits eight restored trigger safeguards and the `posted_ledger_entries` view.

**Do not replace:** D1/current project schema yet. It remains the active baseline until a separately approved and verified cutover.

**Gate status:** Gate A OPEN · Gate B OPEN · Gate C PARTIALLY VALIDATED · D5 BLOCKED.

**Authorization boundary:** This report is a review decision only. It does not authorize copying candidates over project files, editing ADRs, changing dependencies, wiring Drift into the application, migrating data, enabling dual-write, or committing/pushing changes.
