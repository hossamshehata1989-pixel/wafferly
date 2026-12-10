# Wafferly — Pre-Launch Reset Owner Decision & Gate C Scope Reassessment

**Decision date:** 10 December 2026  
**Decision status:** Owner-approved; registered in `docs/01-architecture/Architecture Decision Log.md` as a non-numbered owner clarification and in this decision/evidence record  
**Document status:** Additive decision/evidence draft — not a canonical ADR and not a schema approval  
**Repository context:** `hossamshehata1989-pixel/wafferly`  
**Relevant workstream:** Hive → SQLite/Drift, Gate C / Patch 2B planning

---

## 1. Decision

The Project Owner confirms that Wafferly has not been released and has no real users or production user data requiring preservation. Therefore, the Hive-to-Drift transition is permitted to use a **Pre-Launch Reset**: create a new Drift database from the approved target schema rather than migrating the existing development/test data stored in Hive.

This decision removes the requirement to preserve or import historical Hive development records. It does not authorize deletion of repositories, source files, local databases, backups, test fixtures, or Git history.

### 1.1 Approved consequences

- Historical Hive development/test data does not need to be exported, imported, reconciled, or mapped field-by-field into Drift.
- Compatibility with every historical Hive box/schema version is not a Gate C acceptance requirement.
- The target Drift database must be created cleanly from its selected schema and seed definitions.
- Test fixtures and deterministic test data needed to prove financial and persistence invariants must still be retained or recreated.
- The existing Hive implementation and its working copies remain untouched until a separately approved cutover.
- No Hive/Drift dual-write, silent fallback, schema promotion, or production wiring is authorized by this decision.

### 1.2 Explicit non-effects

This decision does not:

- Select or approve D1, D2 Restored, Prime 71, Prime 86, or the current D2 candidate as Schema V1.
- Close Gate C, Gate A, or Gate B.
- Unblock D5 or authorize D2-C0, D2-C1, D2-D, production Engine integration, or cutover.
- Defer any previously approved V1 product capability automatically. Any scope deferral still requires a separate Owner decision.
- Remove the requirement for safe, versioned Drift migrations after the initial release.

## 2. Rationale and governing distinction

The absence of production Hive data removes the business requirement to migrate that historical data. It does not remove the engineering requirement to prove that Drift can create, operate, and safely evolve its own database.

In particular, the owner-approved Patch 2A Schema Evolution Addendum requires a synthetic post-cutover typed-domain migration proof. That is a test of future Drift schema evolution, not a Hive-data import. It remains required under this Pre-Launch Reset decision.

The following two scopes must remain separate:

1. **Legacy Hive-data migration:** out of scope for this pre-launch transition.
2. **Drift schema evolution:** required for future app versions and remains in Gate C.

## 3. Gate C scope reassessment

| Work item | Reassessed classification | Acceptance boundary |
|---|---|---|
| Export historical Hive development data | NOT REQUIRED | No production data exists to preserve. |
| Import Hive records into Drift | NOT REQUIRED | No legacy Hive data migration for this transition. |
| Field-by-field Hive record mapping and reconciliation | NOT REQUIRED for this pre-launch reset | Retain domain requirements and data contracts; do not mistake this for permission to defer approved capabilities. |
| Support every historical Hive box/schema version | NOT REQUIRED | The new installation starts from the selected Drift schema. |
| Delete existing Hive source, backups, or working copies | NOT AUTHORIZED | Preserve until a separately approved cutover and cleanup decision. |
| Fresh Drift database creation | REQUIRED | Create the selected schema from zero with deterministic seeds and connection configuration. |
| Exact target dependency graph | REQUIRED | Validate one exact app-level Drift/SQLite/toolchain graph; isolated package success is not root-app proof. |
| SQL ↔ Drift schema parity | REQUIRED | Candidate SQL and generated Drift definitions must match within the approved semantic comparison scope. |
| 46 Trigger definitions and View definition | REQUIRED | Static parity plus behavioral tests; matching names alone is insufficient. |
| CHECK / UNIQUE / FK behavior | REQUIRED | Test accepted and rejected writes, not metadata alone. |
| Seed data and seed invariants | REQUIRED | Verify exact records, stable values, and intended mutability rules. |
| Drift schema versioning mechanism | REQUIRED | Document canonical migration mechanism, ordered deterministic upgrades, preconditions, transformations, postconditions, and failure semantics. |
| Fresh-create vs upgraded Drift database equivalence | REQUIRED | Compare databases created at the same target version by fresh creation and supported versioned upgrade. This is not Hive import. |
| Synthetic typed-domain evolution proof | REQUIRED | Add a typed domain-owned table through a later versioned migration and preserve unrelated core/domain invariants. |
| Offline migration behavior | REQUIRED | Opening/upgrading the local database must not depend on a network service. |
| Android runtime validation | REQUIRED | Execute the selected target graph on Android; desktop SQLite evidence is not a substitute. |
| Hive Generator coexistence | CONDITIONAL | Prove combined compatibility only if Hive and Drift generators coexist in the actual selected app graph. Otherwise prove the final graph after the authorized Hive removal. |
| Backup / Restore / Recovery | BEFORE RELEASE | Validate recovery for post-launch user data; preserving current development Hive databases is not required by this decision. |
| Gate A Atomicity | SEPARATE GATE — OPEN | Must be proven on the real D2-C0 production UnitOfWork boundary. |
| Gate B Durable Idempotency | SEPARATE GATE — OPEN | Must be proven on the same D2-C0 boundary after Gate A sequencing. |
| D5 Financial Operations | BLOCKED | Remains blocked until Gates A, B, and C satisfy the approved dependency order. |

## 4. Existing evidence retained — no unnecessary reruns

The following results remain valid only within their documented test scope. They should not be repeated without a specific evidence gap or source/target change.

| Evidence | Current disposition | Limitation |
|---|---|---|
| Drift 2.31.0 isolated dependency resolution | PASS | Isolated probe package only. |
| Drift 2.31.0 code generation | PASS | 51 outputs; circular-reference warning remains a review item. |
| Drift 2.31.0 analysis | PASS | Isolated validation package only. |
| Migration probe | PASS for recorded run/scenarios | Synthetic mechanics only; not the required full typed-domain evolution proof. |
| Basic Drift spike and Schema V4 SQLite probes | PASS | Probe-specific runtime coverage. |
| Circular deferred-FK probe | PASS for tested scenarios | Does not establish every FK or financial workflow invariant. |
| Structural PRAGMA comparison | PASS | 19 tables: `table_xinfo`, `foreign_key_list`, `index_list`, and `index_xinfo` surfaces compared. |
| Tokenizer unit tests | 7/7 PASS | Tests normalization behavior, not database semantics. |
| Tokenized SQL-versus-Drift comparator | 14 assertions PASS as reported | Independent process exit code was not separately captured for that run. |
| SQL/Drift object inventory | PASS for names/counts | Inventory is not behavior proof. |

Do not rerun successful probes merely to recreate the same result. Re-run only if the selected schema, exact dependency graph, runtime, or tested behavior changes.

## 5. Trigger and View source review — initial static pass

### 5.1 Source identity reviewed

The candidate SQL and Drift schema were fetched from `feature/drift-cutover` for this source-level review:

- Candidate SQL: `docs/implementation/schema_v4_core_d2_candidate.sql` — Git blob `6bdd752a0c2684963c87c52415e8f31596193311`.
- Drift source: `tools/drift_231_probe/lib/schema_v4_core.drift` — Git blob `6b2aa69d3c5225d0a15868f3eff3ca1610b91f70`.

Both artifacts describe 46 triggers and the `posted_ledger_entries` view. The trigger name sets match. A basic source cross-check after whitespace/comment normalization found no per-trigger block differences. The locally reported tokenized comparator also passed its 14 assertions. These are source/parity findings, not runtime trigger behavior evidence.

The SQL header identifies the artifact as a **candidate only**, not the approved official schema. This review does not promote it.

### 5.2 Trigger coverage groups

**Currency, reference data, and account/ledger mapping (10):**

- `currencies_identity_scale_immutable`
- `chart_account_no_update`
- `chart_account_no_delete`
- `ledger_account_mapping_nature_insert`
- `account_ledger_currency_insert`
- `account_ledger_currency_update`
- `account_classification_immutable_after_post`
- `account_system_identity_immutable`
- `system_account_classification_immutable`
- `ledger_account_mapping_update_guard`

**Transaction creation, semantics, and immutability (6):**

- `transaction_account_currency_insert`
- `transaction_insert_must_be_draft`
- `transaction_account_currency_and_semantics_update`
- `transaction_frozen_after_journal_post`
- `transaction_immutable_when_posted`
- `transaction_no_delete_when_posted`

**Opening balance, reconciliation, correction, and invalidation records (12):**

- `opening_balance_currency_guard`
- `reconciliation_currency_guard`
- `opening_details_immutable_after_post`
- `opening_details_no_delete_after_post`
- `reconciliation_details_immutable_after_post`
- `reconciliation_details_no_delete_after_post`
- `correction_terminal_source_guard`
- `invalidation_terminal_source_guard`
- `financial_corrections_no_update`
- `financial_corrections_no_delete`
- `financial_invalidations_no_update`
- `financial_invalidations_no_delete`

**Journal and ledger posting (9):**

- `journal_insert_must_be_draft`
- `ledger_entry_draft_only_insert`
- `ledger_entry_immutable_after_post_insert`
- `ledger_entry_immutable_after_post_delete`
- `ledger_entry_draft_only_update_validation`
- `journal_posting_validation`
- `transaction_post_requires_journal`
- `posted_journal_immutable`
- `posted_journal_no_delete`

**Idempotency receipt and result protection (9):**

- `receipt_requires_posted_transaction_insert`
- `idempotency_receipt_no_update`
- `idempotency_receipt_no_delete`
- `idempotency_transaction_no_update`
- `idempotency_transaction_no_delete`
- `idempotency_mutation_no_update`
- `idempotency_mutation_no_delete`
- `idempotency_balance_change_no_update`
- `idempotency_balance_change_no_delete`

**Inventory check:** The five thematic groups contain 10 + 6 + 12 + 9 + 9 = **46 named triggers**, matching the source inventory.

### 5.3 View contract

`posted_ledger_entries` selects ledger entries joined to journals with `status='posted'` and transactions with `posting_state='posted'`, using Book and record identifiers in the joins. This is intended to keep draft or partially finalized records out of balance reads. Runtime tests must cover all four combinations of Journal/Transaction status and confirm only the both-posted case appears.

### 5.4 Static review questions — not yet confirmed defects

The following areas deserve targeted tests and design review. They are recorded as questions, not as confirmed defects, because some invariants may intentionally be owned by the application UnitOfWork or FinancialOperationEngine.

1. **Journal-role coverage:** `journal_posting_validation` contains specific semantic branches for primary Expense, Initial Balance, and Balance Reconciliation, plus relationship checks for reversal/replacement. It does not contain equivalent explicit branches for Income, Transfer, Credit Card Charge, Debt, or Balance Adjustment. Confirm the intended owner of those posting invariants and test the behavior for every supported transaction type.
2. **Extra balanced lines:** the posting trigger checks minimum entry count, balance by currency, and the existence of required lines for selected roles. Test whether extra balanced ledger lines can be added to a primary Expense, Initial Balance, or Reconciliation Journal and still pass. Confirm whether this is allowed by the accounting contract.
3. **Reversal correctness:** reversal posting checks that the reversal Journal references an eligible posted original transaction through a correction/invalidation record. Test whether the reversal entries must exactly negate the original posted Journal by ledger account, currency, side, and amount, and identify where that invariant is enforced.
4. **Correction/invalidation atomic lifecycle:** terminal-source guards prevent a correction and invalidation from both being attached to the same original transaction, and the records are append-only. Test whether a correction/invalidation record can commit without its required reversal/replacement Journal and corresponding Transaction state changes. If possible, establish that the production UnitOfWork makes the full sequence atomic before Gate A acceptance.
5. **Book-boundary updates:** test attempts to change `book_id` or composite identity fields on Accounts, Ledger Accounts, Transactions, Journals, and Ledger Entries, both with and without related rows. Confirm that FK behavior and intended immutability rules preserve Book isolation.
6. **Idempotency result integrity:** the Transaction-result insert trigger checks for a posted Transaction and matching receipt initiator. Verify that all supported result cardinalities and mutation/balance-change rows are tied to the correct receipt and are durable across reopen/replay, on the production UnitOfWork in Gate B.
7. **Trigger event names and coverage:** `ledger_entry_immutable_after_post_insert` is named as an insert guard but is a `BEFORE UPDATE` trigger. This is a naming clarity issue, not by itself a behavioral defect.

## 6. Required behavioral test matrix

The Trigger/View audit must retain exact commands, test fixtures, expected outcomes, actual outcomes, and process exit codes. It must test both valid and invalid paths where applicable.

| Area | Required positive cases | Required rejection / boundary cases |
|---|---|---|
| Currency identity | `input_enabled` may change if intended | Changing currency code or minor-unit scale is rejected. |
| Chart Accounts | Seeded definitions can be read | UPDATE and DELETE are rejected. Confirm whether INSERT is controlled by an explicit policy. |
| Ledger Account mapping | Valid user asset/liability mapping | Chart class/nature mismatch, system Chart Account used for user mapping, Account/Ledger currency mismatch, divergence from linked Account, and mutation after posted history. |
| Account identity | Valid user/system Account creation | Invalid group/type/nature combinations; system identity/classification mutation; posted classification mutation. |
| Transactions | Valid draft creation for every supported transaction type | Non-draft insertion; account currency mismatch; invalid Expense source; invalid Income destination; non-credit-card Charge destination; mutation after Journal post; posted update/delete. |
| Opening Balance / Reconciliation | Correct detail rows matching transaction/account/date/currency snapshot | Wrong transaction type, amount, target Account, currency, date/time-zone snapshot; posted detail update/delete. |
| Correction / Invalidation | One valid correction flow and one valid invalidation flow | Both terminal paths on one source; orphan/incomplete lifecycle; incorrect reversal or replacement linkage; update/delete of terminal records. |
| Journal / Ledger | Draft Journal, valid balanced posting, final Transaction transition | Journal inserted posted; fewer than two lines; unbalanced totals by currency; mismatched date snapshot; invalid role/transaction relation; extra balanced lines; posted Journal update/delete; posted Ledger Entry update/delete. |
| Idempotency | Receipt with correctly posted result and matching initiator | Missing receipt, draft Transaction result, initiator mismatch, duplicate result keys/ordinals, mutation/deletion of durable records, restart/replay/conflict cases on Gate B. |
| `posted_ledger_entries` | Both Journal and Transaction are posted | Draft Journal + posted Transaction, posted Journal + draft Transaction, both draft; none should leak into the view. |

## 7. Gate and sequencing status after this decision

| Item | Status | Effect of Pre-Launch Reset |
|---|---|---|
| Pre-Launch Reset | OWNER-APPROVED / REGISTERED | Recorded as a non-numbered owner clarification in `Architecture Decision Log.md` and detailed in this Gate C scope reassessment; no new ADR number allocated. |
| Hive historical data import | NOT REQUIRED | Removed from this transition's scope. |
| Gate C | PARTIALLY VALIDATED / EVIDENCE INCOMPLETE | Scope narrowed only for Hive data preservation; target compatibility and Drift evolution proof remain. |
| Gate A | OPEN | No change. |
| Gate B | OPEN | No change. |
| D5 | BLOCKED | No change; preserve dependency order. |
| Schema V1 | NOT APPROVED | No candidate selected or promoted. |
| Hive Source of Truth | CURRENT UNTIL APPROVED CUTOVER | No application wiring change made. |

## 8. Execution and repository boundary

This document is an additive decision/evidence draft. It does not itself modify the repository, create a canonical ADR number, select a schema, run tests, change dependencies, or authorize code generation, DDL changes, staging, commit, push, merge, or cutover.

The first implementation action after controlled registration should be a read-only inventory of the existing Trigger/View tests and their exact source paths, followed by a dedicated behavior probe only for uncovered cases. Do not rerun successful probes without a specific reason. Keep all temporary test code and databases inside the authorized isolated Validation Copy.

---

## 10. Subsequent decision-log registration — 2026-12-10

The owner-approved Pre-Launch Reset is now also recorded in `docs/01-architecture/Architecture Decision Log.md` as a non-numbered owner clarification, following the existing Local-First clarification pattern. The `docs/02-ADR/ADR-INDEX.md` explicitly identifies itself as an audit draft and not an authoritative canonical numbering map; therefore no new ADR number has been allocated. This does not change the decision's technical boundary, select a schema candidate, or close Gate C.

---

## Source register

1. `docs/implementation/schema_v4_core_d2_candidate.sql` — candidate SQL source reviewed from `feature/drift-cutover`; Git blob `6bdd752a0c2684963c87c52415e8f31596193311`.
2. `tools/drift_231_probe/lib/schema_v4_core.drift` — Drift definition reviewed from `feature/drift-cutover`; Git blob `6b2aa69d3c5225d0a15868f3eff3ca1610b91f70`.
3. `tools/drift_231_probe/lib/schema_v4_database.dart` — Drift 2.31.0 isolated probe database; Git blob `4faefde8c19090abfd0604061047e68cf4b19f61`.
4. `tools/drift_231_probe/pubspec.yaml` and `pubspec.lock` — isolated Drift 2.31.0 package graph; Git blobs `288aaf9c2149ee6d0fdb7ed7f6ffba15cff5aab7` and `fc5afc5628c3254c9782e12d5362dd38f14763eb`.
5. `PATCH_2A_SCHEMA_EVOLUTION_SCOPE_ADDENDUM_2026-12-04.md` — owner-approved Patch 2A schema-evolution requirements.
6. `WAFFERLY_GATE_C_SCHEMA_V4_STRUCTURAL_PRAGMA_AUDIT_2026-12-09.md` — 19-table structural PRAGMA audit and limitations.
7. `WAFFERLY_GATE_C_MIGRATION_PROBE_SOURCE_REVIEW_2026-12-09.md` — migration probe boundaries and remaining Gate C evidence.
8. `Wafferly_Patch2_Migration_Gate_Dependency_Map_Review_2026-12-06.md` — approved sequencing relationships and gate boundaries.

**End of draft.**