# Wafferly — Schema v3 / Prime 86 Reconciliation Status
**Date:** 2026-12-10  
**Workstream:** Schema authority reconciliation feeding Patch 2B / Gate C  
**Repository branch:** `cleanup/drift2310-20261209`  
**Status:** Owner-authorized review workstream; schema candidate and Schema V1 remain NOT APPROVED.

## 1. Purpose and authority

This is the current dated continuation point for the v3 ↔ Prime 86 reconciliation. It preserves the approved boundaries and the latest evidence/status so the next agent continues from the existing work rather than restarting it.

Authority order:
1. Explicit owner-approved decisions and approved product/architecture scope.
2. Owner-approved ADRs and domain contracts, including scope and exclusions.
3. Later accepted architecture freezes and implementation contracts that do not conflict with owner decisions.
4. Historical Schema v3 and other proposals as requirements to reassess, not automatic authority.
5. Candidate SQL/Drift files and probes as implementation evidence, not product authority.
6. Application code/tests as evidence of implementation and consumers, not architectural approval.

This review may prepare a successor-candidate recommendation. It does not select or promote a candidate, approve DDL, close gates, or authorize production wiring/cutover.

## 2. Owner-approved decisions and resolved conflicts

### 2.1 Local-first / Supabase

**Resolved at the canonical Rules level on 2026-12-07.** The root `Wafferly_Project_Rules.md` on this branch records:
- Hive is the current legacy local store until an approved cutover.
- Drift/SQLite becomes the sole authoritative local store after the approved cutover.
- Supabase is only a possible future cloud/synchronization capability, requiring a separate decision; it is not a competing financial source of truth.
- Local database operation must continue offline; any future cloud sync is post-commit and recoverable.

Rules 26, 27, 37, 53 and 66 carry the aligned direction. The older unresolved-conflict wording in §6 of `PATCH_2A_SCHEMA_EVOLUTION_SCOPE_ADDENDUM_2026-12-04.md` and older matrix notes is historical snapshot wording and is superseded by the 7-Dec Rules alignment and the approved Patch 2A Closeout. It should not be reopened as an unresolved owner architecture decision. The old text should be marked superseded in a later controlled documentation edit.

### 2.2 Pre-Launch Reset

Owner-approved on 2026-12-10 and documented in:
`WAFFERLY_PRELAUNCH_RESET_GATE_C_SCOPE_REASSESSMENT_2026-12-10.md`

Consequences:
- No need to migrate historical experimental Hive development/test data.
- No support requirement for every historical Hive box/schema version.
- Fresh Drift database creation, financial integrity, seed integrity, future versioned migrations, Android/runtime validation and release safety remain mandatory.
- Do not delete Hive code/data/backups, remove Hive, dual-write, or change the current app Source of Truth until a separate cutover approval.
- No already-approved V1 product capability is silently deferred.

The decision is also registered as a non-numbered owner clarification in `docs/01-architecture/Architecture Decision Log.md`. No new ADR number was assigned because `docs/02-ADR/ADR-INDEX.md` explicitly remains an audit draft, not an authoritative numbering register.

### 2.3 D-13 replay result contract

D-13 is an owner-approved logical contract for the First Drift Slice only: `expense` and `opening_balance`.
- A replay result contains one durable operation receipt, an ordered contiguous 1-based list of created Transactions, and exact operation balance deltas derived from posted Ledger evidence.
- `idempotency_balance_changes` is excluded because the balance delta is derivable from immutable posted Ledger Entries and primary Journals.
- `idempotency_mutations` is excluded from First Slice replay because Traceability mutation history is a separate responsibility.
- Preserve legacy Hive `FinancialExecutionSummary` compatibility fields and `TraceabilityRecord.mutationIds` until the separately authorized Engine/API transition and consumer checks.
- Do not generalize D-13 to Scheduled, Credit Card, Correction/Invalidation, or autonomous operations.

The P0-09/D-13 fingerprint wording conflict is resolved in favor of the owner-accepted D-13 / P0-10A.1 rule: Principal is immutable provenance and excluded from the fingerprint; Book is operation identity/authorization scope; Actor is included only when explicit actor choice changes canonical intent. P0-09's original status header remains stale and needs a controlled documentary correction.

## 3. Candidate identity — keep candidates separate

| Artifact | Identity | Current disposition |
|---|---|---|
| D1 | 77 SQLite schema objects | Historical baseline; not selected |
| D2 Candidate | 80 named objects | Separate candidate; not selected |
| D2 Restored | 80 named objects | Separate restored candidate and safeguard reference; not selected |
| Historical Prime 71 | 71-object historical revision | Separate artifact; do not mix with Prime 86 |
| D2-B′ Prime 86 | 19 tables, 16 explicit indexes, 50 triggers, 1 view = 86 objects | Preferred review base for operation identity/result cardinality and category persistence; not canonical, not promoted, not approved as Schema V1 |

**Schema Candidate Authority is OPEN.** No candidate has been selected or promoted. Do not copy Prime 86 into the active application project or infer approval from object count, parity, SQL execution, or a probe.

## 4. Reconciliation findings and known gaps

### 4.1 Scheduled Money / scheduling persistence

The reviewed Prime 86 table inventory does not contain the following Schema v3 scheduling records:
- `commitments`
- `schedule_rules`
- `schedule_occurrences`
- `scheduled_execution_journal`
- `scheduled_execution_transactions`

Prime 86 contains `schedule_occurrence_keys`, but that is an idempotency/canonical-slot key registry; it does not by itself represent the full commitment, rule, occurrence lifecycle, or execution recovery model.

This is a confirmed review gap, **not** an instruction to add those five tables. Reconcile responsibilities against the approved Scheduled Money architecture, domain ownership and ADR-076 recovery semantics. Determine whether each responsibility belongs in a domain-owned table, shared table, projection, or separately approved phase.

### 4.2 Other v3 capabilities requiring disposition

The reconciliation must also disposition:
- Traceability parent/child persistence.
- Credit Card profile and reminder configuration.
- Financing contracts, schedules, installments, contributions and conversion events.
- Planning allocations, budgets, goals and goal activities.
- Manual reserve names and other UI metadata.
- Currency, Book, member, account, transaction, Ledger, correction/invalidation and reconciliation responsibilities.

Presence in v3 does not automatically make an object required in the successor schema. Absence from Prime 86 does not automatically make a capability out of scope. Each disposition must reference the current owner-approved scope, domain contract, consumers, data ownership and cutover requirements.

## 5. Gate C evidence — current known position

### 5.1 Drift 2.31.0 isolated validation

Target graph used in the isolated validation:
- `drift 2.31.0`
- `drift_dev 2.31.0`
- `build_runner 2.15.1`
- `sqlite3 2.9.4`
- Dart `>=3.10.7 <4.0.0`

Recorded results in `D:\wafferly-cleanup-20261209\_validation\drift2310`:
- 23 package files copied and hash-verified.
- Offline `pub get --enforce-lockfile`: PASS; manifests/lock unchanged.
- Drift codegen: PASS, 51 outputs; circular-reference warning remains.
- Dart analyze: no issues.
- Migration probe, basic spike and schema SQLite probe: PASS within their recorded isolated scenarios.
- Structural PRAGMA audit: 19 tables; `table_xinfo`, `foreign_key_list`, `index_list` and `index_xinfo` matched.
- Inventory: 19 tables, 14 indexes, 46 triggers and 1 view.
- Circular deferred-FK probe: tested valid pair commit and orphan rejection/rollback.
- Tokenized SQL↔Drift comparator: 14 assertions reported PASS, including DDL token parity and seed comparisons. The independent process exit code was not captured immediately; do not claim it.
- AOT compile attempt timed out at 60 seconds: INCONCLUSIVE, not a pass.

The legacy comparator's textual DDL mismatch output was false-positive-prone because of identifier quoting/format normalization. Do not treat that old output as a current schema failure. The later tokenized comparison improved that normalization, but it is not business-behavior parity.

### 5.2 Evidence boundaries

- Structural PRAGMA parity does not prove trigger/view semantics.
- Static trigger-source equality does not prove runtime behavior.
- The synthetic migration probe does not satisfy the full typed-domain schema-evolution requirement.
- The separate Drift 2.35.3 / sqlite3 3.8.0 probe cannot substitute for the 2.31.0 target graph.
- The app has not completed Hive-to-Drift production cutover; isolated probes do not prove root-app dependency/generator compatibility or Android runtime readiness.
- Detailed Tokenized Parity evidence remains in the local validation audit; the dedicated report path was not verified as registered on GitHub during the earlier audit.

### 5.3 Gate status — unchanged

| Gate / item | Status |
|---|---|
| Schema Candidate Authority | OPEN — no candidate selected |
| Gate C | NOT PASS / EVIDENCE INCOMPLETE (also described as PARTIALLY VALIDATED) |
| Gate A — Atomicity | OPEN |
| Gate B — Durable Idempotency | OPEN |
| D5 | BLOCKED |
| Schema V1 | NOT APPROVED |
| Hive-to-Drift cutover | NOT AUTHORIZED |

## 6. Required remaining work

Complete the v3 ↔ Prime 86 reconciliation before presenting a successor-candidate recommendation:

1. Freeze exact source identities, dates, hashes and authority status for v3, D2 Restored, Prime 86, D-13, the current capability matrix, the consumer audit, Scheduled Money architecture and ADR-076.
2. Complete the v3 capability/child-entity inventory.
3. Complete the Prime 86 object inventory for every table, index, trigger and view.
4. Build the object-by-object and capability-by-capability disposition matrix using only: RETAIN, ADD, MODIFY, EXCLUDE, OWNER DECISION REQUIRED.
5. Complete the conflict/supersession register and financial-safeguard matrix.
6. Reconcile Scheduled Money, Commitments, Schedule Rules, Occurrences and execution recovery against ADR-076 and source-domain ownership.
7. Reconcile Credit Card, Financing, Debt, Investment, budgets/goals, Traceability and other approved V1 domains against their latest contracts and consumers.
8. Complete the consumer/compatibility map, preserving all legacy Hive readers and Traceability identities until approved transition.
9. Produce a proposed consolidated successor design and explicit list of unresolved owner decisions.
10. Present the recommendation for explicit owner review. Only after candidate authority is decided can candidate-specific Gate C / Patch 2B work proceed.

Do not restore the two D-13-excluded result tables solely because v3 contains them. Do not delete legacy compatibility fields. Do not treat `schedule_occurrence_keys` as the full scheduling subsystem.

## 7. Exact next stop

**Next task:** continue the existing v3 ↔ Prime 86 reconciliation by building the source/authority register and finishing the scheduling persistence responsibility map against the approved Scheduled Money V4 architecture and ADR-076.

Do not restart Patch 2A. Do not repeat already-passing isolated Drift 2.31.0 probes without a specific evidence gap. Do not select a Schema V1 candidate in the agent's name. Gate C remains open until its remaining evidence is completed and accepted.

## 8. Primary Git references

- `Wafferly_Project_Rules.md` — canonical Local-first / Drift-after-cutover / future-Supabase rules.
- `docs/implementation/PATCH_2A_CLOSEOUT_RECORD_2026-12-07.md` — owner-approved Patch 2A documentation/evidence closeout; not schema/gate approval.
- `docs/implementation/PATCH_2A_SCHEMA_EVOLUTION_SCOPE_ADDENDUM_2026-12-04.md` — owner-approved future schema evolution requirement.
- `docs/implementation/WAFFERLY_PATCH_2A_CAPABILITY_TO_PERSISTENCE_MATRIX_2026-12-07.md` — product capability-to-persistence mapping and remaining gaps.
- `docs/implementation/WAFFERLY_GATE_C_SCHEMA_V4_STRUCTURAL_PRAGMA_AUDIT_2026-12-09.md` — structural PRAGMA result and limitations.
- `docs/implementation/WAFFERLY_GATE_C_MIGRATION_PROBE_SOURCE_REVIEW_2026-12-09.md` — migration source review boundary.
- `docs/implementation/WAFFERLY_PRELAUNCH_RESET_GATE_C_SCOPE_REASSESSMENT_2026-12-10.md` — owner-approved reset scope.
- `docs/implementation/P0-09_Approval_Provenance_Audit_2026-12-07.md` — P0-09 approval and D-13 fingerprint wording reconciliation.

## 9. Source and authority register — latest archive / Git verification

The latest owner-supplied `docs(9).zip` was used as the source snapshot for this update. The following identities were checked to prevent filenames or historical snapshots from being mistaken for current authority.

### 9.1 Canonical / approved sources verified on the repository branch

| Source | Git blob on `feature/drift-cutover` / `cleanup` | Role |
|---|---|---|
| `Wafferly_Project_Rules.md` | `43c5609f8dccb38ce5f5c158a644242e8d6c6ef9` | Canonical Rules; Local-first / Drift-after-cutover / future-Supabase direction |
| `docs/02-ADR/ADR-075-HIVE-TO-SQLITE-DRIFT-MIGRATION.md` | `d7a510b291379eabf60635e73c0ea0a728134fda` | Hive → Drift cutover boundaries |
| `docs/02-ADR/ADR-087-DRIFT-SCHEMA-EVOLUTION-AND-DOMAIN-EXTENSIBILITY.md` | `f936ef89671e632950e883b571b1b665320f0235` | Versioned schema evolution and domain extensibility |
| `docs/02-ADR/ADR-088 — Product Scope Baseline V1V2 .md` | `6cfbcb96513ca15a591e380a7d4aa89921456514` | Governing Product Scope Baseline authority |
| `docs/02-ADR/ADR-076-SCHEDULED-EXECUTION-ATOMICITY-AND-RECOVERY.md` | `dd7e678cd8351f01d65566aac2955a60c42f0a9b` | Scheduled execution recovery protocol |
| `docs/ARCHITECTURE_FREEZE_SCHEDULED_MONEY_V4.md` | `644ef2ceaef87d2f35ef393ee07c764829be1a38` | Approved Scheduled Money V4 architecture freeze |
| `docs/01-architecture/Scheduled Actions Architecture.md` | `079a205a473f590ac97d1db90f350281a7c06173` | Approved Scheduled Actions V1 architecture |
| `docs/01-architecture/Architecture Decision Log.md` | `b361d140b1670a37be7f636dffc878bc0a51caa9` | Owner-approved non-numbered clarifications, including Pre-Launch Reset |
| `docs/02-ADR/ADR-INDEX.md` | `c68b537e2e4b332236b4bf58e0ba0d296de01e3c` | Explicitly marked audit draft; not an authoritative ADR numbering register |

### 9.2 Important source artifacts in the latest ZIP not yet registered byte-for-byte on this PR branch

| Source artifact from `docs(9).zip` | Source identity | Repository disposition at this update |
|---|---|---|
| `WAFFERLY_SCHEMA_V3_TO_PRIME86_RECONCILIATION_WORKING_RECORD_2026-12-09.md` | Git blob of ZIP bytes: `4ad7edb110b300be1915d45fa533b78426cb7f28`; SHA-256: `059787e1dc9effc63d9b5b799b458c8ab3e7b7ce02b7e502109ce47cc3347b19` | This PR registers the dated continuation summary, not this full original working record. Exact source registration remains pending. |
| `D13_IDEMPOTENT_REPLAY_RESULT_CONTRACT_20261111.md` | ZIP Git blob: `b56d3058889e38264a5ce6f9aa0ddd7e25e2eba3`; SHA-256: `41e5b88ea9dba7a5a92ab8cf1c9adfb7cc4875bb5c7bb7e1b889fa0bb0d1e9c9` | Owner-approved logical contract; exact file is not yet registered on this PR branch. |
| `D1_Restored_Prime_Reconciliation_Matrix_2026-11-27_AMENDED_D8_ME_SESSION.md` | ZIP Git blob: `45d36566e3ff6b2943a343a43152d98e82447865`; SHA-256: `4bf64a1d108eab9d70f984c3c916b811e8e2148e56b1c28cff1b1a37ee53fefb` | Detailed candidate comparison; exact file not yet registered on this PR branch. |
| `WAFFERLY_PATCH_2A_CONTINUITY_AND_RESULTS_REGISTER_2026-12-06.md` (Rev 2 source in ZIP) | ZIP Git blob: `896d30b5ab341bf0c0eea0a17c03be8f89ebe2c0`; SHA-256: `58d4266e77696561d7d0da86f29587e62162162c2cf4a51d1b09433e2139f5bf` | Latest Rev 2 continuity source is in the ZIP under `docs/`; it declares `docs/implementation/` as its intended location. It is not yet registered there on this PR branch. |

Do not treat the missing source artifacts as absent from the owner's latest documentation set; they are present in `docs(9).zip`. This register distinguishes source-snapshot presence from repository registration. The D2 Restored candidate SQL is intentionally not promoted or copied by this documentation-only PR; it remains a candidate artifact and requires source/authority control.

## 10. Change log


- **2026-12-10 — Rev 1:** Established this as the current continuation point from the owner-supplied latest `docs(9).zip` and reconciled it with the current cleanup-branch Rules, Patch 2A Closeout and Gate C evidence records. Confirmed Local-first/Supabase wording is resolved at the canonical Rules level; confirmed Pre-Launch Reset owner approval; kept Schema Candidate Authority and Gate C open. No DDL, application code, dependencies, generated code, or runtime wiring changed.
