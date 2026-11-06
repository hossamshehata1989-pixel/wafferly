# Gate D Drift Compatibility Report

**Date:** 2026-11-06
**Pinned existing package:** `drift 2.35.3`, `sqlite3 3.8.0`, `drift_dev 2.35.2`, `build_runner 2.15.1` from the pre-existing `drift_probe/pubspec.yaml`. No package was upgraded or added.

## Executed compatibility proof

Command, run inside the existing `drift_probe` directory:

```powershell
dart --suppress-analytics run --packages=.dart_tool/package_config.json bin/run_probe.dart
```

Result: **exit 0**. The existing generated Drift database probe verified foreign-key activation, composite key constraints, Book isolation, integer checks on insert/update, same-Book Ledger Account validation, generated named query use, and one Drift transaction rolling back all enclosed writes. The pre-existing probe was read/run only; it was not modified.

The Gate D schema was separately executed against a real temporary on-disk SQLite database provided by the same pinned `sqlite3` package via [test/schema_v4_sqlite_probe.dart](test/schema_v4_sqlite_probe.dart). Full Schema v4 core DDL creation, posted balanced expense, normal-side opening directions, unbalanced journal rejection, explicit rollback, currency seed, cross-Book FK, immutable posted rows, duplicate idempotency key rejection, date snapshot stability, schedule-slot uniqueness and receipt/result persistence after close/reopen passed. See [GATE_D_SCHEMA_VALIDATION_REPORT.md](GATE_D_SCHEMA_VALIDATION_REPORT.md).

## Compatibility assessment

- SQLite DDL and triggers use standard features exercised by the installed SQLite runtime. The cyclic Account ↔ Ledger Account mapping uses deferred composite foreign keys and requires both rows inside one explicit database transaction; the probe validates this insertion pattern.
- A future Drift implementation can install the SQL using a migration/custom statement path and use one Drift transaction/executor for all writes. The current generated probe is not this schema's generated model and was not altered to make it appear so.
- `PRAGMA foreign_keys=ON` is part of the schema setup contract and must be enabled for every connection. Confirm the actual production Drift connection factory sets it before writes.
- Drift table code generation from the full DDL, typed companions/DAOs, schema versioning, migrations and repositories remain unimplemented and out of Gate D scope.
- The schema's status-trigger sequence cannot enforce a multi-table commit by itself. Production Engine/UnitOfWork must perform journal finalization, transaction posting, and receipt/result persistence in one SQLite transaction.
- Transaction identity replay, checked BigInt balance accumulation, immutable mapping policy, and complete correction/reversal semantics require repository/operation code and additional integration tests.

## Flutter environment restriction

Flutter analyze and Flutter tests could not run. Calling the Flutter wrapper stalled without output; invoking Flutter's cached tool snapshot directly returned exit 1 because the process cannot open `C:\src\flutter\bin\cache\lockfile`. This is an SDK cache access restriction, not a reported analyzer or test failure. The direct Dart SQLite probe and pre-existing Drift probe did run and passed.

## Conclusion

The installed Drift/SQLite versions are compatible with the SQL core and transaction mechanisms demonstrated here. This is compatibility evidence for schema execution and SQLite atomicity primitives, not evidence of a completed Drift schema, generated repository layer, production `FinancialUnitOfWork`, or app cutover.
