# Gate D2 — Part 5 Probe and Test Review

**Date:** 2026-11-06  
**Status:** Candidate Probe updated; extra SQL scenarios independently checked with Python SQLite; Dart execution on the user's live checkout is still required for this revised Part 5 Probe.

## 1. What the user has already run

The user ran `schema_v4_sqlite_probe_d2_candidate.dart` successfully against the D2 candidate SQL. The pasted console log reports successful execution of the DDL, Principal/Book ownership, identity separation, same-Book and cross-Book financial constraints, posting, rollback, immutability, receipt constraints and database reopen persistence.

That result validates the Part 4 candidate Probe as run on the live checkout. It does not mean the canonical Gate D1 SQL or Probe was replaced: the user's `git diff` for those official files was empty, while the candidate files appear as untracked files.

## 2. Part 5 changes to the Probe

The Part 5 Probe adds/clarifies:

1. Structural assertions that `financial_corrections` and `financial_invalidations` contain `initiated_by_principal_id` and do not duplicate `actor_member_id`.
2. Structural assertion that `reconciliation_details` does not duplicate either initiator or selected Member Actor.
3. Structural assertion that Transactions carry both `initiated_by_principal_id` and `actor_member_id` as separate columns.
4. A negative test for a Transaction using a non-existent Principal.
5. A negative test proving that `actor_member_id` cannot reference a Member from another Book.
6. Corrected wording for the duplicate receipt-key test.

## 3. Important interpretation of Idempotency tests

The schema Probe can prove receipt uniqueness and durable storage, but it cannot prove repository/Engine behavior for:

- Same scoped key + same fingerprint: return the exact original stored result without repeating financial effects.
- Same scoped key + different fingerprint: deterministic conflict before any financial writes.
- Replay authorization for a different current Principal.
- Concurrent duplicate commands.

The prior Probe printed `idempotency key fingerprint conflict` after testing a duplicate primary key. That proves only scoped receipt uniqueness, not fingerprint comparison. The Part 5 Probe corrects the label and documents the repository responsibility.

These semantic behaviors require tests against the actual FinancialOperationEngine + Drift UnitOfWork + Idempotency repository once those components are implemented. They must not be reported as proven by the DDL Probe.

## 4. Source terminology correction

The source audit says the reviewed Transaction model has `actorMemberId`, selected in the current UI as the Member who made/performed the transaction. It is not Principal identity and is not necessarily financial beneficiary/split attribution.

Use these separate concepts:

- `initiated_by_principal_id`: Wafferly application Principal that initiated the command.
- `actor_member_id`: optional same-Book Selected Member Actor retained from current Transaction behavior.
- Financial Attribution: separate concept; no relationship model is approved by this amendment.

Do not adopt earlier drafts that label `actor_member_id` as Financial Attribution.

## 5. Promotion blocker requiring explicit decision

The candidate DDL makes `transactions.initiated_by_principal_id` NOT NULL for every Transaction row. It also requires Principal provenance for correction/invalidation rows and successful idempotency receipts.

This is valid for the human-initiated manual Expense First Slice. Before promoting the DDL as the long-term core schema, explicitly decide how system-originated or scheduled operations are represented. Do not invent a synthetic Principal or leave this universal NOT NULL rule unreviewed if such operations can exist without a human initiator.

Possible future approaches include a typed operation initiator (human Principal vs system actor) or a separately governed system identity, but neither is approved by this Part 5 document.

## 6. Validation performed for Part 5

- Candidate DDL executes in Python SQLite.
- Added missing-Principal rejection was exercised against a real SQLite connection.
- Added cross-Book Selected Member Actor rejection was exercised against a real SQLite connection.
- Structural columns for corrections, invalidations and reconciliation details were checked.
- `PRAGMA foreign_key_check` returned no violations in the test database.
- Static assertions verified the revised Dart Probe contains the new assertions and no longer mislabels receipt uniqueness as a fingerprint conflict.

The revised Dart Probe itself has not yet been run on the user's machine. Run it using the command below before considering Part 5 Probe verification complete.

## 7. Live-checkout command

After copying the package files into the project root, run:

```powershell
dart --suppress-analytics run --packages=drift_probe/.dart_tool/package_config.json drift_probe/test/schema_v4_sqlite_probe_d2_part5.dart
```

The Probe loads:

`docs/implementation/schema_v4_core_d2_candidate.sql`

Do not promote the candidate to the canonical `schema_v4_core.sql` until:

- The revised Dart Probe passes on the live checkout.
- The Principal/system-initiator policy is explicitly resolved.
- Live `lib/` and `test/` identity readers/writers are re-audited.
- The precise D1→D2 diff is reviewed.

No generated Drift code, repository implementation, Hive import, cutover, staging or commit is included.
