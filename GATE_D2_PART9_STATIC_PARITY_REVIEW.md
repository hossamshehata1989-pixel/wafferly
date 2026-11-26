# Gate D2 — Part 9 Static Parity Review

**Date:** 2026-11-06  
**Status:** Static SQL-source comparison completed; runtime generated-schema parity script prepared but not yet run by project owner.

## 1. Files compared

| File | Size reported by user / package | SHA-256 of supplied candidate |
|---|---:|---|
| `docs/implementation/schema_v4_core_d2_candidate.sql` | 40,313 bytes | `f350edaf0c3698f587fb0aec89d68e54ae2f5f8646afa6054b2248637273264a` |
| `drift_probe/lib/schema_v4_core.drift` | 39,965 bytes | `8db5d0c40c531b428ade3b17fb323fef4e87308f1af29849968c1d19f3181c4c` |
| `drift_probe/lib/schema_v4_database.dart` | 1,982 bytes | `d585c0aef04b8fb72f301a46838adbb2052f64459375ec348bdaa287e00c7d6c` |

The user-reported sizes match the supplied candidate artifacts. A local SHA-256 check is still recommended to establish byte-for-byte identity with the files in `D:\\wafferly`.

## 2. Static schema comparison result

Both the D2 SQL Candidate and the `.drift` source were executed independently against SQLite. After removing SQL comments and normalizing whitespace/case outside string literals:

- Schema objects in SQL Candidate: **71**.
- Schema objects in `.drift` source: **71**.
- Objects present only in SQL: **0**.
- Objects present only in Drift source: **0**.
- Table/index/trigger/view definition mismatches: **0**.
- Tables: **19** in both.
- Triggers: **38** in both.
- Explicit indexes: **14** in both.
- `PRAGMA foreign_key_check`: no violations in either database.

The 71 explicit schema objects include the tables, triggers and explicit indexes. This comparison establishes that the SQL declarations present in the supplied `.drift` source match the D2 SQL Candidate structurally at the SQLite DDL level.

## 3. Reference data placement

The SQL Candidate contains seed INSERT statements. The `.drift` source intentionally contains schema definitions only; `schema_v4_database.dart` inserts reference rows in `seedReferenceData()` during database creation.

Expected seed content in both paths:

- 6 currencies: AED, EGP, EUR, KWD, SAR, USD.
- 7 Chart Accounts: `account_asset`, `account_liability`, `balance_reconciliation_equity`, `expense`, `income`, `opening_balance_equity`, `system`.

The user's Drift smoke probe already confirmed the correct row counts. The Part 9 Dart parity test additionally compares every seeded value, not just counts.

## 4. What this proves — and does not prove

Proves:

- The static SQL Candidate and `.drift` source declare the same schema objects and normalized DDL.
- Both independent SQLite executions pass foreign-key validation.
- Drift code generation completed successfully in the user's environment.
- The Drift-created database smoke probe passed all reported checks.

Does not yet prove:

- Exact parity between the generated Drift database's `sqlite_master` and the SQL Candidate at runtime. Run `bin/compare_schema_v4_parity.dart` for that.
- Repository correctness, FinancialOperationEngine behavior, durable same-key replay, fingerprint conflict policy, concurrent request serialization or authorization on replay.
- Production readiness, app integration, Hive cutover, backup/restore or migration safety.

## 5. Next action

Copy `bin/compare_schema_v4_parity.dart` into `D:\\wafferly\\drift_probe\\bin\\` and run it from the `drift_probe` package root. Do not replace the official D1 SQL or Probe files until runtime parity passes and the D2 candidate is explicitly promoted.
