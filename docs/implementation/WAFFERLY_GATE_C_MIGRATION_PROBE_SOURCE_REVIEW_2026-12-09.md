# Wafferly — Gate C Migration Probe Source Review

**Review date:** 9 December 2026  
**Review type:** Read-only source inspection and evidence-boundary assessment  
**Repository:** `hossamshehata1989-pixel/wafferly`  
**Reviewed branch/ref:** `feature/drift-cutover`  
**Reviewed branch tip at inspection:** `5707c331a2e1f7048c238ef0a2b2caf4ad02abeb`  
**Disposition:** Evidence note only — no source, schema, dependency, generated-code, ADR, or gate-status changes are authorized or made by this review.

---

## 1. Executive finding

The isolated `drift_probe` migration package contains a concrete Drift V1→V2 migration experiment. Its source is designed to test a narrow set of migration behaviors: preserving one pre-existing row, adding a nullable column, creating an index and trigger, rejecting a fractional Minor Unit update, and rolling back the schema changes when an intentional failure is injected after DDL.

This is useful **migration-source evidence**. It is **not, by itself, evidence that the probe ran successfully**: no raw terminal transcript or reproducible execution output was inspected as part of this review. It is also not a migration of the Wafferly production schema, not a Hive-to-Drift data migration, not proof of fresh-create/upgraded-schema equivalence, and not proof of the Gate C target dependency graph or Android runtime compatibility.

**Gate disposition is unchanged:** Gate C remains `NOT PASS / EVIDENCE INCOMPLETE` (or `PARTIALLY VALIDATED` where an older status record uses that wording); Gate A and Gate B remain `OPEN`; D5 remains blocked by the approved sequence; no schema candidate is promoted and no Hive-to-Drift cutover is established by this probe.

## 2. Exact source scope inspected

The following files were fetched from `feature/drift-cutover` at the branch tip recorded above:

| File | Role in the probe |
|---|---|
| `drift_probe/bin/run_migration_probe.dart` | Creates synthetic V1 databases, invokes the migration, checks preservation and V2 objects, tests a rejected update, and injects a migration failure. |
| `drift_probe/lib/migration_database.dart` | Defines `MigrationDatabase`, schema version 2, the `onUpgrade` migration, transaction scope, intentional failure hook, and `foreign_keys` verification. |
| `drift_probe/lib/migration_probe.drift` | Defines the synthetic V2 target table `migration_records`. |
| `drift_probe/lib/migration_database.g.dart` | Drift-generated code for the probe database. Its presence is not proof of production app integration or a fresh code-generation run during this review. |
| `drift_probe/pubspec.yaml` | Isolated package dependency declaration. |
| `drift_probe/pubspec.lock` | Resolved package versions for that isolated package. |

The isolated package declares `drift: 2.35.3`, `sqlite3: 3.8.0`, `drift_dev: 2.35.2`, and `build_runner: 2.15.1`. These versions identify this probe package only; they must not be treated as the selected root-app/Gate C target graph.

## 3. What the source is designed to verify

### 3.1 Synthetic V1 fixture

The runner creates a temporary SQLite database directly through `sqlite3`. It creates one table, `migration_records`, with `id` and `amount_minor`, inserts one existing row (`existing-1`, amount `1250`), enables foreign keys, and sets `PRAGMA user_version = 1`.

This is a deliberately small fixture. It is not created from the Wafferly D1, D2 Restored, or Prime candidate schema.

### 3.2 V1→V2 migration

`MigrationDatabase` declares `schemaVersion = 2`. Its `onUpgrade` callback, for the V1→V2 step, explicitly wraps the schema changes in a Drift `transaction()` and:

1. Adds a nullable `note` column to `migration_records`.
2. Creates `idx_migration_records_amount` on `amount_minor`.
3. Creates `migration_records_integer_update`, a trigger intended to reject non-integer values written to `amount_minor`.
4. Optionally throws an intentional `StateError` after the DDL when the failure-injection flag is enabled.

The database setup executes `PRAGMA foreign_keys = ON`, and `beforeOpen` checks that `PRAGMA foreign_keys` is enabled.

### 3.3 Success-path assertions

The runner is written to assert that:

- Drift advances `user_version` from 1 to 2.
- The pre-existing row remains present with the same ID and amount.
- The newly added `note` value is `NULL` for that existing row.
- The `note` column, named index, and named trigger exist.
- An update that attempts to store a fractional value in `amount_minor` fails with a SQLite exception.

### 3.4 Failure-path assertions

The runner creates a second synthetic V1 database, enables the intentional failure after DDL, and expects the migration to fail. It then checks that:

- `user_version` remains 1.
- The `note` column is absent.
- The V2 index is absent.
- The V2 trigger is absent.

These assertions are intended to demonstrate rollback of the particular DDL sequence in this isolated fixture.

## 4. What this review establishes — and what it does not

| Item | Review finding | Evidence classification |
|---|---|---|
| Migration runner source exists | Confirmed in the inspected branch | Source inspected |
| Synthetic V1 fixture and V2 target are defined | Confirmed | Source inspected |
| Existing-row preservation assertions are present | Confirmed | Assertion present; execution not verified here |
| Column/index/trigger creation assertions are present | Confirmed | Assertion present; execution not verified here |
| Fractional Minor Unit rejection assertion is present | Confirmed | Assertion present; execution not verified here |
| Failure injection and rollback assertions are present | Confirmed | Assertion present; execution not verified here |
| Drift-generated code is present | Confirmed | Generated artifact present; freshness not verified here |
| Probe execution succeeded on the inspected target graph | No raw terminal output inspected in this review | **Not established** |
| Wafferly D1/D2/Prime schema successfully upgraded | Not what this runner tests | **Not established** |
| Full Wafferly schema migration equivalence (fresh create vs upgrade) | Not tested by this runner | **Not established** |
| Typed future-domain table migration required by Patch 2A addendum | Not tested by this runner | **Not established** |
| Combined root Hive + Drift dependency/generator compatibility | Isolated package only | **Not established** |
| Android/iOS SQLite/runtime compatibility | No mobile runtime execution in this evidence | **Not established** |
| Hive data export/import, preservation, or reconciliation | Not tested | **Not established** |
| FinancialOperationEngine / production UnitOfWork integration | Not tested | **Not established** |
| Gate A atomicity or Gate B durable idempotency | Not tested | **Not established** |

## 5. Target-version separation — do not combine probe evidence

The inspected package uses Drift 2.35.3 / `sqlite3` 3.8.0. The Patch 2A closeout record separately identifies `tools/drift_231_probe` as the Drift 2.31.0 target compatibility workstream and says its synthetic V1→V2 migration source existed, while successful target-runtime execution, full Wafferly D2 evolution proof, combined root Hive+Drift dependency/generator proof, and Android runtime evidence had not been established in that closeout.

These are distinct packages/evidence tracks. A result from the 2.35.3 isolated package cannot be substituted for a result required on the selected Gate C target graph. Patch 2B must first establish the exact target dependency graph and then produce reproducible evidence on that graph.

## 6. Relationship to approved Patch 2A / Gate C requirements

The existing Patch 2A schema-evolution addendum requires Gate C planning to include a representative synthetic post-cutover domain addition. That proof is broader than the migration runner inspected here. It must start from the accepted initial schema version, add a typed domain-owned table through a versioned migration, preserve unrelated shared-core and domain tables and their invariants, compare a fresh database at the target version with an upgraded database, inject failure and prove rollback or a recoverable non-operational state, and work offline.

The inspected migration probe covers a useful subset of generic migration mechanics, but its one-table synthetic fixture does not satisfy that full representative schema-evolution proof.

The Patch 2A closeout record also explicitly keeps Schema Candidate Authority open, Gate C not passed / evidence incomplete, Gate A and Gate B open, and D2-C0/D2-C1/D2-D/D5 blocked or not started by sequence. This review does not change those dispositions.

## 7. Required evidence to close the gap

The next Gate C evidence package should, at minimum:

1. Record the owner-selected schema candidate identity and exact artifact hash before target migration validation.
2. Pin one exact combined target dependency graph, including the root app and required code generators; keep isolated probe package locks clearly separate.
3. Run code generation, analysis, SQL↔Drift parity, and runtime checks against the selected candidate and selected graph, retaining raw commands and terminal output.
4. Execute the representative typed-domain schema evolution probe required by the Patch 2A addendum.
5. Compare a fresh database created at the target version with a database upgraded from the accepted prior version, including schema objects, seed invariants, IDs, foreign keys, CHECK/UNIQUE constraints, Book boundaries, and financial invariants.
6. Retain failure-injection output proving the migration does not leave a partially upgraded operational database.
7. Produce the required Android runtime evidence on the selected target graph; do not infer mobile compatibility from desktop-only or isolated SQLite execution.
8. Keep Gate A and Gate B as separate later acceptance gates on the real D2-C0 production UnitOfWork boundary. This migration probe cannot close either gate.

## 8. Repository and implementation boundary

This note is a read-only review record. It does not:

- select or promote D1, D2 Restored, Prime 71, or Prime 86;
- change any schema, migration implementation, dependency, lockfile, generated file, or application bootstrap;
- authorize Drift production wiring, Hive/Drift dual-write, Hive fallback, data import, D2-C0, D2-C1, D2-D, or D5;
- change the status of Gate C, Gate A, Gate B, or the cutover.

The local working tree previously reported by the Owner contains staged, unstaged, and untracked work. The remote branch tip inspected for this note is not the same as the previously recorded local HEAD. Therefore this note is prepared as a standalone review artifact for controlled placement into the current local worktree; no remote commit or local repository mutation was performed as part of preparing it.

## 9. Final disposition

**Disposition: Source review completed; execution evidence still required.**

The migration probe is a useful isolated test design for V1→V2 mechanics, especially the explicit transaction around DDL and failure-injection assertions. Until its raw run output is captured on the selected target graph, classify it as **source inspected / execution not verified**. Even after successful execution, it remains supplementary evidence and must be combined with the broader Gate C dependency, schema-evolution, parity, and Android-runtime evidence.

**Gate status remains unchanged:** Gate C `NOT PASS / EVIDENCE INCOMPLETE`; Gate A `OPEN`; Gate B `OPEN`; D5 `BLOCKED`; schema candidate promotion and Hive-to-Drift cutover `NOT AUTHORIZED`.

---

## Source register

1. `drift_probe/bin/run_migration_probe.dart` — inspected from `feature/drift-cutover`.
2. `drift_probe/lib/migration_database.dart` — inspected from `feature/drift-cutover`.
3. `drift_probe/lib/migration_probe.drift` — inspected from `feature/drift-cutover`.
4. `drift_probe/lib/migration_database.g.dart` — inspected from `feature/drift-cutover`.
5. `drift_probe/pubspec.yaml` and `drift_probe/pubspec.lock` — inspected from `feature/drift-cutover`.
6. `docs/implementation/PATCH_2A_CLOSEOUT_RECORD_2026-12-07.md` — authority and gate boundary reference.
7. `docs/implementation/WAFFERLY_PATCH_2A_CAPABILITY_TO_PERSISTENCE_MATRIX_2026-12-07.md` — schema/evidence limitations and candidate context.
8. `docs/implementation/PATCH_2A_SCHEMA_EVOLUTION_SCOPE_ADDENDUM_2026-12-04.md` — required representative Gate C schema-evolution proof.
9. `docs/implementation/Wafferly_Patch2_Migration_Gate_Dependency_Map_Review_2026-12-06.md` — gate dependency order and target-version separation.


---

## 10. Subsequent target-graph execution update — 2026-12-10

This original source review inspected the separate `drift_probe` package pinned to Drift 2.35.3 / sqlite3 3.8.0 and correctly classified that package's migration runner as source-inspected / execution-not-verified at the time of review.

A later run in the isolated target validation package `D:\wafferly-cleanup-20261209\_validation\drift2310`, using the Drift 2.31.0 target set, recorded the Migration Probe as **PASS**. This is a separate package and run; it does not retroactively change the evidence boundary of the 2.35.3 source review and does not substitute for the required full Wafferly typed-domain schema-evolution proof or Android/runtime evidence.

The later 2.31.0 result is summarized in `WAFFERLY_TECHNICAL_DECISIONS_AND_EXECUTION_STATUS_2026-12-10.md` and `WAFFERLY_SCHEMA_V3_TO_PRIME86_RECONCILIATION_STATUS_2026-12-10.md`.

**Gate status is unchanged:** Gate C remains NOT PASS / EVIDENCE INCOMPLETE; Gate A and Gate B remain OPEN; D5 remains BLOCKED.
