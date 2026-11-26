# Gate D2 — Part 4 SQL Candidate Handoff

**Date:** 2026-11-06  
**Scope:** Identity and operation-provenance DDL only.  
**Baseline:** Gate D1 `schema_v4_core.sql` supplied in the current source package.  
**Status:** Candidate validated with supplementary Python/SQLite checks; Dart probe still pending.

## Exact DDL changes

1. Add minimal provider-independent `principals(principal_id, created_at_utc)`.
2. Replace `books.owner_id` with required `books.owner_principal_id` and a real FK to `principals`; add an owner lookup index.
3. Remove `accounts.owner_id` and `accounts.member_id`, their Account FK/CHECK dependencies, and only the corresponding Account trigger update-column references. Preserve unrelated financial classification, Book, currency, system-account and Ledger mapping protections.
4. Keep `transactions.actor_member_id` as the optional Book-scoped selected Member Actor; add required `transactions.initiated_by_principal_id` as a separate Principal FK.
5. Remove duplicated actor/provenance fields from `reconciliation_details`; the parent Transaction remains the source.
6. Replace correction/invalidation `actor_member_id` with required `initiated_by_principal_id` Principal FKs.
7. Store `initiated_by_principal_id` on `financial_idempotency_receipts`; enforce that each linked result Transaction has the same initiating Principal.
8. Preserve the Gate D1 financial schema outside this narrow identity/provenance delta. Do not merge the separate hardened SQL draft into this successor.

## Terminology correction

The reviewed current Transaction model has `actorMemberId`, not a separate `Transaction.memberId` property. The selected Member Actor means the person chosen in the current UI as having made/performed the transaction. It is not the app Principal and is not automatically financial-beneficiary attribution. Financial Attribution remains a separate concept with a deferred relationship model.

## Verification completed

`python /mnt/data/validate_gate_d2_sqlite.py` was run against the successor candidate and reported **36/36 checks passed**. The checks include full DDL execution, FK enforcement, Principal/Book ownership, field separation, posted Expense/Journal behavior, reconciliation, Temporary Debt uniqueness, money constraints, rollback, receipt provenance, immutability, reopen persistence and `foreign_key_check`.

The exact standalone SQL copy in this handoff is byte-for-byte identical to the validated successor candidate.

## Verification pending

The environment has no Dart executable (`dart: command not found`). The updated Dart SQLite Probe is included but has not been run here. Run it from the live `D:\\wafferly` checkout using the project-pinned package configuration before promoting this candidate.

## Promotion boundary

This handoff does not overwrite the canonical Gate D1 `docs/implementation/schema_v4_core.sql` or the existing probe. Keep this as a candidate until the Dart Probe passes on the live branch, the live source searches are rerun, and the exact diff is reviewed. No Drift generation, repository code, Engine wiring, Hive import or cutover is included.
