# P0-05 — Schema Candidates & Migration Evidence Consolidated Review

**Review date:** 2026-11-23  
**Scope:** Read-only comparison of the uploaded Wafferly source archive and Gate D2 evidence archive.  
**Disposition:** No source, schema, ADR, project-rule, or migration files were modified. No project-side runtime test was executed as part of this review.

## 1. Executive decision

**Do not promote any existing candidate to canonical Schema V1 and do not start D2-C or application cutover.**

The most promising *design base* is **Gate D2-B′ Prime**, not the older D2 raw candidate and not the Part 10 restored candidate unchanged. Prime addresses material operation-identity, Principal/Book provenance, multi-Transaction operation results, and category integrity gaps. However, Prime removed several financial safeguards restored by Part 10, and it still has unresolved application identity/actor, UnitOfWork, runtime, and decision-reconciliation blockers.

Recommended disposition:
- **Retain D2-B′ Prime as the preferred review candidate/base only.** It is not approved, canonical, integrated, or ready for V1 freeze.
- **Do not continue the older `schema_v4_core_d2_candidate.sql`** as a final candidate. It is superseded by restoration/Prime work and has a materially weaker safeguard set.
- **Do not promote `schema_v4_core_d2_restored_candidate.sql` unchanged.** It restores important D1 financial safeguards but retains the older idempotency/result model that Prime deliberately revises and retains legacy result tables that Prime removes.
- **Keep `docs/implementation/schema_v4_core.sql` and `lib/schema_v4_core.drift` as the current D1 baseline** until a successor is explicitly approved and all required gates close.

This is a recommendation for the next review step, not owner approval to edit or replace files.

## 2. Exact artifacts inspected

From `ZIP(20261122-191901).zip`:
- `docs/implementation/schema_v4_core.sql` (current D1 SQL baseline)
- `docs/implementation/schema_v4_core_d2_candidate.sql` (older D2 candidate)
- `docs/implementation/schema_v4_core_d2_restored_candidate.sql` (Part 10 restoration candidate)
- `lib/schema_v4_core.drift` (current checked-in Drift source in this snapshot)
- `SCHEMA_V4_P0_DECISION_LOCK.md`
- `SCHEMA_V4_P0_DECISION_LOCK_AMENDMENT.md`
- `SCHEMA_V4_CORE_DECISION_REGISTER.md`
- `SCHEMA_V4_RECONCILED_TARGET_SPEC_PROPOSAL.md`
- Gate B/C reports, migration status addendum, migration inventory, and `results.txt`.

From `Wafferly_Review_Evidence.zip`:
- Gate D2 Part 10 restoration review and probes
- Gate D2-B′ Prime schema review and SQL probe report
- isolated Prime Drift code-generation probe package
- isolated Prime two-connection concurrency probe package
- source for migration and SQL/Drift parity probes.

The Prime SQL/Drift candidate itself is present in the evidence archive, not as the active project schema in the uploaded root project snapshot.

## 3. Candidate comparison

The following counts were independently reproduced by executing each SQL file with Python's SQLite 3.46.1 and inspecting `sqlite_master`. They describe static DDL object counts only.

| Artifact | Tables | Triggers | Explicit indexes | Views | Total objects | Static execution |
|---|---:|---:|---:|---:|---:|---|
| D1 `schema_v4_core.sql` | 18 | 46 | 12 | 1 | 77 | Passed; FK check clean |
| Older D2 candidate | 19 | 38 | 14 | 0 | 71 | Passed; FK check clean |
| Part 10 restored D2 | 19 | 46 | 14 | 1 | 80 | Passed; FK check clean |
| D2-B′ Prime | 19 | 50 | 16 | 1 | 86 | Evidence report says SQL probe passed on SQLite 3.46.1 |

The checked-in `lib/schema_v4_core.drift` in the project snapshot has 19 table declarations, 46 trigger declarations, 14 index declarations and 1 view declaration. That count matches the Part 10 restored candidate's reported object inventory, but **counts alone do not establish exact SQL/Drift definition parity**.

### 3.1 Older D2 candidate — reject as final basis

The older candidate has 38 triggers and no view in the reproduced SQL object inventory. The Part 10 restoration review explicitly records that this candidate had lost eight Gate D1 financial-safeguard triggers and the Chart Account compatibility check in the ledger mapping update guard. It should not be used as the final candidate.

### 3.2 Part 10 restored candidate — useful safeguard restoration, but superseded design

Part 10 restores eight triggers and structural safeguards, including:
- currency identity/minor-unit scale immutability;
- system Account identity/classification protections;
- Draft-only Transaction and Journal insertion;
- Transaction account/currency/type-semantic update validation;
- posted-Journal event freeze including Principal initiator provenance;
- Ledger Entry Draft-Journal and currency/date validation;
- Chart Account compatibility in the Ledger Account mapping update guard;
- the composite Account key/FK needed by Balance Changes.

Its restoration review records SQLite 3.46.1 execution, 80 named objects, a clean foreign-key check, and a fixture of the listed safeguards. It explicitly says Drift code generation and user-side SQL/Drift parity remain required.

However, this candidate retains `idempotency_balance_changes` and `idempotency_mutations` and the older Receipt/result arrangement. Prime's review says those structures were removed because the accepted replay-result contract is a 1-based ordered list of created Transactions, while legacy `FinancialExecutionSummary` and traceability mutation IDs were not revised. The Part 10 candidate is therefore not a clean final reconciliation of the newer operation-result contract.

### 3.3 D2-B′ Prime — preferred design base, not accepted

The Prime review and its SQL probe report describe these material changes:
- Book-scoped categories/subcategories and composite same-Book category relationship;
- Expense category requirements and rejection of category fields on non-Expense transactions;
- protected per-Book `Uncategorized` category key;
- at-most-one system Expense Ledger Account per Book/currency;
- Receipt identity based on `operation_id`, with fingerprint/result versions and claim timestamp;
- removal of the single-Transaction-per-operation uniqueness restriction;
- ordered, 1-based, created-only `idempotency_transactions` result links;
- matching Posted Transaction and Principal-initiator checks;
- removal of `idempotency_balance_changes` and `idempotency_mutations` and their table-specific triggers;
- Receipt linkage and Principal-initiator guards for Correction/Invalidation records;
- Principal ID, Book ID and Transaction operation-identity immutability;
- strict calendar-date validation.

The packaged SQL probe report states: SQL-vs-Drift object parity PASS, 19 tables, 50 triggers, 16 explicit indexes, 1 view, and clean `PRAGMA foreign_key_check`. The listed positive/negative checks include receipt-first insertion, multiple Transactions under one operation, category integrity, ordered result links, Posted Transaction enforcement, date validation, and removal of the legacy idempotency result tables.

**But Prime does not include all Part 10 restorations.** Its review reports 50 triggers, compared with the restored candidate's 46, but the review's change list and explicit limitations do not establish that every Part 10 financial safeguard was carried forward. The candidate needs a deliberate trigger-by-trigger reconciliation, not an assumption that the higher trigger count means stronger or complete protection.

## 4. Required reconciliation before any promotion

The next schema candidate should be a single owner-reviewed successor assembled from Prime's operation/identity/result design plus the applicable restored D1 safeguards. The reconciliation must be explicit and testable:

1. **Currency and account safeguards:** preserve currency code/minor-unit scale immutability; system Account identity/classification immutability; Book/currency mapping protections; composite Account keys/FKs required by dependent records.
2. **Transaction/Journal lifecycle:** Draft-only insertion; Draft update semantics; posted-event immutability; Journal posting validation; Ledger Entry insert/update validation; posted Journal immutability.
3. **Ledger mapping:** preserve Chart Account class compatibility and account nature checks; preserve currency and Book scoping.
4. **Idempotency:** use the Prime operation identity and ordered created-Transaction result contract only after reconciling it against the owner-approved D-13 contract and actual `FinancialExecutionSummary`/traceability consumers. Do not silently discard result semantics needed by existing application code.
5. **Correction/Invalidation:** verify append-only source linkage, Principal provenance, operation Receipt linkage, terminal-source guards and atomic correction/invalidation behavior.
6. **Category/bootstrap invariants:** confirm category policy is consistent with the approved product/category model; prove bootstrap creates the default Book/Member and protected `Uncategorized` row atomically.
7. **Identity/actor:** resolve the P0-03 findings before accepting Prime. Its own review says the selected actor path still defaults to an owner Member in multiple controller locations, contrary to the rule that `actor_member_id` remains NULL unless the user explicitly selects an actor. Planner placeholders such as `operation`/`temporary` also remain in the reviewed source snapshot.
8. **Operation completeness:** the real UnitOfWork must enforce complete Receipt/result coverage, created-Transaction coverage, primary Journal cardinality and contiguous result ordinals before commit. SQLite DDL alone cannot guarantee all commit-time completeness conditions.

No trigger set should be copied or merged mechanically. Every trigger needs a contract reference, a positive test, a negative test, and a decision on whether it belongs to the First Drift Slice.

## 5. ADR and authority alignment

The P0 decision lock states that Hive remains the current source of truth until a separately approved Drift cutover; posted Ledger Entries become balance authority only after cutover; and a real SQLite transaction must atomically contain financial writes, postings, correction/invalidation history and durable replay records. It also says schema-only artifacts cannot prove deterministic replay or UnitOfWork atomicity.

The P0 amendment file is explicitly marked **Review proposal; not yet merged** into the accepted Gate D decision record. It must not be silently treated as the canonical authority document. Its identity direction (Principal, Book ownership, access membership and financial attribution as separate concepts) must be reconciled with the current accepted ADR set and the Prime schema.

ADR-081/082 remain the binding money/ledger direction in the reviewed lock: exact integer minor-unit persistence with Decimal/checked arithmetic, and Book-scoped Ledger balance authority after cutover. Do not reintroduce floating-point money or treat Hive balance projections as post-cutover authority.

## 6. Migration and compatibility evidence — what is and is not proven

### Evidence present
- The supplied `results.txt` records a SQLite 3.46.1 spike with a broad set of PASS checks, including cross-Book constraints, source snapshots, currency/minor-unit guards, rollback of dependent writes, and transaction/ledger/idempotency receipt/result rollback together. This is useful static SQLite evidence for the specific spike represented by that file.
- The Gate D2 Part 10 review records SQL and restored `.drift` DDL execution with matching 80 object names/types/normalized definitions in its preparation environment, plus a clean FK check and fixture checks.
- The Prime SQL probe report records SQL-vs-Drift object parity PASS and the listed DDL checks on SQLite 3.46.1.
- The evidence archive includes separate Prime code-generation and two-connection concurrency probe packages. Their READMEs specify the intended test procedures and boundaries.
- Earlier migration inventory documents 24 Hive boxes and 31 Hive adapters in its inspected snapshot, but explicitly says it is an inventory for planning, not migration approval or proof of complete source coverage.

### Not proven / still open
- **Current project codegen:** no fresh Drift code generation was executed during this review. The Prime codegen package README is an instruction set, not a recorded successful run result.
- **Current exact SQL/Drift parity:** the Prime JSON report says its own packaged SQL and transformed `.drift` candidate matched. This does not prove that the uploaded project's current `lib/schema_v4_core.drift` matches Prime or that generated code in the user's current project is fresh.
- **Migration probe on selected target graph:** Gate C evidence completion dated 2026-11-19 says the migration probe source was inspected but not run in that review. The older compatibility review also documents stale imports and no successful target-package execution in that review. Do not infer a current pass from the existence of `run_migration_probe.dart` or generated `.g.dart` files.
- **Hive-to-Drift data import/equality:** no complete export/import run, row-count reconciliation, identity preservation proof, financial aggregate equality, or post-import invariant report is present in the inspected evidence.
- **Restore/backup:** no end-to-end backup restore into a separate database followed by financial equality/reconciliation is established here.
- **Combined dependency graph:** Gate C remains PARTIALLY VALIDATED. The documented Drift and Hive generator graphs differ; combined resolution in a disposable copy is not proven by the isolated Drift lockfile.
- **Android/iOS runtime:** the Prime report explicitly does not test actual Android/iOS SQLite versions, connection PRAGMAs, BEGIN mode, or two-connection concurrency on mobile.
- **Application UnitOfWork:** no evidence shows the real application FinancialUnitOfWork uses one SQLite transaction across all participating repositories and atomically commits/rolls back transaction, journal, ledger entries, correction/invalidation and replay receipt/result.
- **Actor and Principal audit:** Prime explicitly records incomplete legacy identity-source audit and noncompliant selected-actor default path.

### Gate status remains unchanged
- Gate A — Drift Atomicity: **OPEN**.
- Gate B — Durable Idempotency: **OPEN**.
- Gate C — Target-version compatibility: **PARTIALLY VALIDATED**.
- D5 Financial Operations integration: **BLOCKED**.
- D2 candidate acceptance / Schema V1 freeze: **NOT APPROVED**.
- Hive remains the current application source of truth; no cutover or dual-write is authorized.

## 7. Recommended next action — one consolidated closure package

Do not run another broad discovery cycle. Prepare one controlled **D2-B′ Prime Reconciliation & Acceptance Package** containing:

1. a line-by-line object/column/FK/index/trigger diff: D1 baseline vs Part 10 restored vs Prime;
2. a trigger restoration matrix tied to ADR/decision references and positive/negative tests;
3. an identity/Principal/Book/actor resolution matrix carrying forward P0-03 findings;
4. an operation receipt/result contract mapping to current application consumers;
5. exact codegen + generated Drift parity + SQL parity evidence for the single reconciled candidate;
6. Gate C dependency and migration probe results on the selected pinned graph;
7. explicit owner approval boundary before any canonical file replacement or D2-C work.

After that package is approved, run the required target-runtime probes and the real UnitOfWork tests. Only then consider Schema V1 freeze and the next migration gate. Keep all existing source candidates immutable during this review.

## 8. Final P0-05 disposition

**Preferred base:** D2-B′ Prime, provisional only.  
**Rejected as final:** older D2 raw candidate.  
**Retain as reference, not final:** Part 10 restored candidate (valuable financial safeguards).  
**Canonical/current:** D1 `schema_v4_core.sql` plus current project `.drift` baseline, pending exact parity confirmation.  
**Promotion / D2-C / cutover:** blocked.

This review is based on the uploaded snapshots and packaged evidence available on 2026-11-23. It does not claim fresh Windows execution of Dart/Flutter commands or any project-side modifications.
