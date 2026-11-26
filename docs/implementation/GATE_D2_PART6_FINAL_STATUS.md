# Wafferly — Gate D2 Part 6 Final Status

**Date:** 2026-11-06  
**Scope:** Consolidated status after the user's successful execution of the Part 5 Dart SQLite Probe.  
**Baseline:** Gate D1 remains the canonical baseline until explicit promotion of the D2 candidate.

## 1. Latest live validation result

The user executed from `D:\wafferly`:

```powershell
dart --suppress-analytics run --packages=drift_probe/.dart_tool/package_config.json drift_probe/test/schema_v4_sqlite_probe_d2_part5.dart
```

The supplied console log reports **37 successful PASS / PASS reject checks**. The probe created the schema, confirmed foreign-key enforcement, and completed the test scenarios without a reported failure.

Validated areas include:

- Principal existence and `books.owner_principal_id` enforcement.
- One Principal owning multiple Books.
- Removal of ambiguous Account identity columns in the candidate schema.
- Separation of `initiated_by_principal_id` from optional same-Book `actor_member_id`.
- Rejection of a missing Principal and cross-Book Selected Member Actor.
- Expense posting, opening balance, reconciliation and Temporary Debt per-Book uniqueness.
- Integer money type/range checks and currency/Ledger mapping guards.
- Rollback, posted-record immutability and append-only invalidation.
- Receipt uniqueness, receipt-to-Transaction initiator consistency and receipt persistence after database reopen.
- Date/time-zone snapshot stability and schedule-slot uniqueness.

## 2. Correct identity terminology

The source-audit terminology is:

1. `initiated_by_principal_id`: the Wafferly application Principal that initiated the command.
2. `actor_member_id`: optional same-Book Selected Member Actor, preserving the current Transaction behavior (the Member selected as having made/performed the transaction).
3. Financial Attribution: a separate concept for assigning value/event responsibility or splits for reporting. It is not represented by either of the two fields above; its schema relationship remains deferred.

Any earlier wording describing `actor_member_id` as Financial Attribution must be corrected using `PARTS_1_3_IDENTITY_TERMINOLOGY_CORRIGENDUM.md` before copying those drafts into project documentation.

## 3. What the probe proves — and does not prove

The successful Dart probe proves the D2 candidate DDL and the assertions explicitly present in that probe work with the project's pinned Dart SQLite package in the user's checkout.

It does not prove FinancialOperationEngine/Repository behavior for:

- Same key + same fingerprint returning the exact original stored result without re-execution.
- Same key + different fingerprint being rejected by an actual fingerprint comparison before financial writes.
- Replay authorization for another Principal.
- Concurrent duplicate operations.
- End-to-end persistence of financial effects and receipt through a real Drift UnitOfWork.

Those require Engine/Repository/UnitOfWork tests and are not SQL-probe acceptance criteria.

## 4. Gate disposition

### Gate D2-A — Identity and contract decisions

**Conditionally closed for the human-initiated First Drift Slice.** The owner-approved mapping and the candidate schema agree on Principal, Book ownership, Selected Member Actor, correction/invalidation provenance and receipt initiator provenance.

**Still open before general system/scheduled operation support:** the candidate makes `initiated_by_principal_id` mandatory. The project must decide how scheduled/system-originated operations obtain valid initiator provenance. Do not create a fake human Principal. This does not need to block the human-initiated manual-expense slice, but it must be resolved before claiming the identity model covers every operation type.

### Gate D2-B — Successor DDL

**Dart SQLite Probe passed in the user's live checkout (37/37 reported checks).** The candidate has passed the focused schema/constraint validation described above.

The canonical Gate D1 SQL and Probe have not yet been promoted/replaced. Promotion remains a separate deliberate step after reviewing the exact D1→D2 diff and confirming the latest live source audit.

### Gate D2-C — Persistence boundary

**Not started / not proven.** Real Drift transaction-backed `FinancialUnitOfWork`, transaction-scoped repository wiring, durable Engine-level replay and concurrency behavior remain implementation work.

### Gate D2-D — Expense Walking Skeleton

**Not started / not proven.** End-to-end manual Expense UI → FinancialOperationEngine → Drift → Transaction/Journal/Ledger/Receipt, atomic commit/rollback and balance read are not established by the schema Probe.

## 5. Worktree and promotion safety

The user's earlier `git status --short` showed many unrelated modified and untracked files. No broad staging is appropriate.

The earlier `git diff --check` emitted no whitespace errors, but warned that several modified text files have LF→CRLF conversion pending. The earlier `git diff` against canonical Gate D1 SQL and Probe was empty; the D2 candidates were separate untracked files.

Before promotion:

1. Re-run `git status --short` and preserve all unrelated changes.
2. Review the exact candidate SQL and Probe diff against the Gate D1 backup/canonical files.
3. Re-run the live source search for `memberId`, `actorMemberId`, Account constructors/adapters, Transaction writers/readers, reports and import/export paths.
4. Record the migration disposition of legacy Hive `Account.memberId` values. Do not discard them silently.
5. Decide the system/scheduled initiator policy before declaring the Principal provenance model universal.
6. Promote only the reviewed SQL and Probe files; do not use `git add .`.
7. Run `git diff --check` and the Dart Probe again against the canonical paths after promotion.

## 6. Final conclusion

The D2 candidate schema has passed its focused Dart SQLite validation in the user's project checkout. This is a meaningful schema milestone, but it is not a Drift migration or financial-engine completion.

**Recommended state:** retain Gate D1 as the canonical committed baseline until the D2 candidate diff, live source audit and system/scheduled initiator policy are reviewed. Then promote the D2 successor in a narrowly scoped change. Continue next with Drift schema generation/reconciliation and the real transaction-backed persistence boundary; do not broaden into general repository migration or Hive cutover yet.
