# Gate D Schema Validation Report

**Date:** 2026-11-06
**Branch / HEAD:** `feature/drift-cutover` / `d37f05a473bbfa5302bafa7ae5f5f8f471a6142a`
**Schema artifact:** [docs/implementation/schema_v4_core.sql](docs/implementation/schema_v4_core.sql)
**SQLite probe:** [test/schema_v4_sqlite_probe.dart](test/schema_v4_sqlite_probe.dart)

## Decision and scope

Gate D records Accepted ADR-081 and ADR-082 (2026-11-06) and amends ADR-075 only for the explicitly approved P0 scope. The executable artifact is the Schema v4 **core**, not the full target model or an application migration. Existing `representative_schema.sql` and conceptual database documentation were not modified. No financing ADR-052–066 decision was promoted.

## Repository baseline and preservation

At Gate D start, branch/HEAD were `feature/drift-cutover` / `d37f05a473bbfa5302bafa7ae5f5f8f471a6142a`, with no tracked modifications and 44 preexisting untracked paths. At completion, branch and HEAD are unchanged, four tracked files are modified, 54 paths are untracked, and nothing is staged. The preexisting untracked Gate A/B/C artifacts, patches, archives and review files remain present. Gate D added 10 lasting untracked files; an additional temporary Gate D Python test draft was removed after it was found to target a different schema shape and replaced by the SQLite Dart probe. No preexisting file was deleted.

## SQLite execution

Executed against the pinned `sqlite3` package 3.8.0 used by the repository's existing `drift_probe` package:

```powershell
dart --suppress-analytics run --packages=drift_probe/.dart_tool/package_config.json test/schema_v4_sqlite_probe.dart
```

Exit code: **0**. The probe opened a real temporary on-disk SQLite database through the `sqlite3` native package and executed the complete schema file. It later closed and reopened the database for the receipt check. Results:

- Schema DDL creates successfully from empty database; `PRAGMA foreign_keys` is 1.
- A balanced 2,000 EGP expense posts with a matching expense debit and cash credit.
- An unbalanced journal cannot finalize. When enclosed with its Transaction, Journal and receipt in one SQLite transaction, rollback removes all of them.
- Opening Asset posting uses debit to Asset/credit to Opening Equity; Opening Liability uses credit to Liability/debit to Opening Equity. Checked sample balance expressions produce asset debit-normal and liability credit-normal results.
- Inconsistent Group/Type/Nature and Account/Ledger Account currency combinations are rejected. Positive Reconciliation difference posts to Reconciliation Equity.
- Stored Transaction local date/timezone is unchanged after a Book timezone update. Duplicate `(Book, rule, canonical_slot_key)` is rejected.
- One Temporary Debt system key is rejected twice in one Book and accepted once in each of two Books. This proves schema readiness only; it does not implement lazy workflow creation.
- REAL insert/update, out-of-range integer update, posted Transaction hard deletion/mutation, posted Ledger Entry mutation, Financial Invalidation update/deletion, shared Chart Account mutation, Ledger Account remapping, Account ownership mutation, cross-Book Account reference, and conflicting duplicate receipt key are rejected.
- A scoped idempotency receipt and its stored Transaction result remain present after closing and reopening the SQLite file. This tests durable replay data storage, not the repository's same-fingerprint replay decision.
- KWD scale 3 seed exists and is input-disabled.

The probe is intentionally a focused smoke/constraint proof. It does not claim coverage of every constraint or operation lifecycle. It does not convert an instant through the IANA timezone database around an Africa/Cairo DST transition; the application must use an IANA-aware timezone provider when creating the immutable snapshot.

## Precision and balance contract

The schema uses integer minor units and inclusive ±9e15 bounds for non-null money. Positive-only operation amounts and Ledger Entries require `> 0`; reconciliation observations/differences are signed. The shared currency catalog carries scale; amount columns reference a currency code. SQLite `CHECK` enforces type and range on insert and update. The SQL contains no `REAL` or `total()` calculation. Journal finalization uses integer `SUM` grouped by currency; SQLite integer overflow fails the statement explicitly. It is not used for unbounded account balance aggregation.

The balance query contract in SQL is: read posted Ledger Entries joined to posted Journals and the Book Account's mapped Ledger Account; filter by Book and currency; aggregate debit and credit with checked `BigInt`/Decimal in the repository; apply `chart_accounts.normal_side`; validate the final supported range. Draft/unposted entries are excluded. The SQL comment describes this contract, while a production BalanceService/query is not part of Gate D.

`SqliteMinorUnitsAdapter` uses `Money`/Decimal, rejects excess precision and overflow, and exposes the named half-away-from-zero rounding helper. Automated Flutter tests cover 2- and 3-decimal conversion, exact round trip, precision rejection, signed limits, rounding ties, and intermediate/final checked aggregate overflow. These Dart unit tests were authored but could not be executed because Flutter cannot access its SDK cache lock in this environment (details below).

## Schema table roles

Per-table purpose, truth/metadata role, identity, Book scope, lifecycle and delete contract are recorded in [SCHEMA_V4_P0_DECISION_LOCK.md](SCHEMA_V4_P0_DECISION_LOCK.md). Core tables cover Books, members, currency definitions, shared chart-account identities, Book-owned accounts and mappings, Transactions, Journals, Ledger Entries, opening and reconciliation detail, correction/invalidation links, idempotency receipt/results, and schedule occurrence keys.

Budgets, Commitments, investment instruments/lots, FX, financing lifecycle, Money Cycle, Temporary Debt operation events and IFUP ingestion are intentionally absent pending approved domain contracts. The schema does contain Investments as an Account group/type foundation and supports the approved Temporary Debt system liability Account identity.

## Automated test and environment record

| Command | Result | Notes |
|---|---|---|
| `dart --suppress-analytics run --packages=drift_probe/.dart_tool/package_config.json test/schema_v4_sqlite_probe.dart` | Pass, exit 0 in ~8.4 sec | Complete DDL executed by real temporary on-disk SQLite; includes rollback of receipt with financial writes and close/reopen receipt persistence. |
| `dart --packages=.dart_tool/package_config.json test/core/money/sqlite_minor_units_adapter_test.dart` | Not run | This is a Flutter test file; direct execution is not a test runner. |
| `flutter test --no-pub test/services/budget_service_currency_test.dart` | Interrupted after 60 seconds with no output | Flutter wrapper stalled; Ctrl-C returned exit 1. No pass is claimed. |
| Direct cached Flutter analyze (`flutter_tools.snapshot analyze --no-pub --no-version-check`) | Failed, exit 1 in ~6.4 sec | Flutter reports it cannot open `C:\src\flutter\bin\cache\lockfile` due SDK directory access permissions. |
| Direct cached full Flutter test (`flutter_tools.snapshot test --no-pub --no-version-check`) | Failed, exit 1 in ~2.7 sec | Same SDK cache lock permission failure; full suite did not run. |
| Direct cached targeted budget test (`flutter_tools.snapshot test ... test/services/budget_service_currency_test.dart`) | Failed, exit 1 in ~1.8 sec | Same SDK cache lock permission failure. The Flutter wrapper also stalled with no output for ~60 seconds before interruption. |
| `dart --suppress-analytics analyze lib/core/money/sqlite_minor_units_adapter.dart lib/services/budget_service.dart lib/screens/manage/manage_screen.dart test/core/money/sqlite_minor_units_adapter_test.dart test/services/budget_service_currency_test.dart` | Analyzer completed, exit 0 in ~7.6 sec | No errors; 10 existing `withOpacity` deprecation infos in Manage screen. This is not full `flutter analyze`. |
| `git diff --check` | Initially reported ADR-075 trailing whitespace; corrected | Rerun recorded in final status. Line-ending normalization warnings are from Git configuration. |

Earlier pre-change baseline attempts recorded during Gate D also stalled: targeted existing debt test and `flutter analyze --no-pub --no-version-check` after 30 seconds; full `flutter test --no-pub` after 30 seconds. These were interrupted; no exit code 0 was obtained. A pre-existing budget-specific test did not exist before the fix. A direct Dart analyzer run over the changed Money/Budget sources and tests completed with no issues; the Manage screen produced only existing deprecation infos.

## Open implementation blockers

- No production Drift schema generation/migration, Drift repository, `FinancialUnitOfWork`, Engine wiring, or Ledger-based BalanceService exists in this Gate D change.
- Owner/member identity needs an authoritative relationship. `accounts.owner_id` is text without a FK; current Hive `Account` has `memberId` but no `ownerId`.
- Same-key deterministic replay after database reopen is repository behavior; the schema only guarantees one scoped receipt and stores ordered result data.
- Correction/invalidation needs operation-specific complete reversal/replacement constraints and atomic writer coverage.
- Account display-name/archive lifecycle policy and negative reconciliation direction need additional validation before workflow release.
- Drift's installed probe proves the project's pinned SQLite/Drift stack works with representative custom SQL/transactions. It does not generate Dart row APIs from this entire SQL artifact.

No application-wide schema migration or Hive cutover is claimed.
