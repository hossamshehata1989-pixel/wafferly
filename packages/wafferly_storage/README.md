# Wafferly Storage Foundation — Patch 1

Status: isolated development foundation only. This package is not wired into the Wafferly application and is not a production persistence path.

## Scope

- Open a real SQLite file using Drift's native executor.
- Apply and verify per-connection pragmas: `foreign_keys=ON`, `synchronous=FULL`, and the caller-supplied `busy_timeout`.
- Read a runtime report without recording the database path.
- Verify connection lifecycle and optional background-isolate use.

## Explicit non-goals

No schema, generated database class, `.drift` files, code generation, migrations, repositories, Hive integration, Root path dependency, financial UnitOfWork, idempotency, replay, production Book, dual-write, database path selection, or journal-mode changes.

D-6 is not closed by this package alone. The independent Android/iOS Example harness, app identity, database-file isolation, native-assets validation, and 16KB alignment remain later platform/Gate C work. This Patch 1 can only provide host-runtime evidence on the machine where its tests are executed.

## Dependency pins

The pins are intentionally exact and provisional:

- `drift: 2.35.3`
- `sqlite3: 3.8.0`
- `test: 1.33.0`

Drift 2.35.3 and sqlite3 3.8.0 were already resolved together in Wafferly's isolated `drift_probe`. The test package pin is exact and compatible with Dart 3.11. The package lockfile is generated locally by `dart pub get` for repeatable standalone development and testing. It is not committed with this library package; consuming applications resolve dependencies in their own lockfile. Exact direct dependency pins are listed above.

No `drift_dev`, `build_runner`, `hive*`, `drift_flutter`, `sqlite3_flutter_libs`, `path_provider`, or Pub workspace is used here. An `analyzer` transitive dependency is allowed (for example, through the test toolchain).

## API stability warning

`QueryExecutor` is an internal/low-level Drift API and may change. Its use is intentionally contained inside this package's adapter boundary. Other Wafferly modules must not depend directly on `QueryExecutor`. Any Drift upgrade requires reviewing this boundary and rerunning the relevant tests.

## Runtime behavior

- The caller provides an absolute database file path. This package does not choose a default path or create parent directories.
- `:memory:` and `file:` URIs are rejected.
- Drift migrations are explicitly disabled. The executor is initialized with `ensureOpen()` using a minimal `QueryExecutorUser` (`schemaVersion` 0 and an empty `beforeOpen` callback). This ensures the executor is ready before runtime probes while avoiding a `GeneratedDatabase`, schema creation, migration execution, or application-managed schema versioning in this foundation.
- Background mode uses `NativeDatabase.createInBackground(..., readPool: 0)`; the connection runs on a worker isolate without a read pool.
- Journal mode is read and reported only. It is not modified. WAL is not enabled by this package.
- `THREADSAFE` is reported from `PRAGMA compile_options` when present; no value is required.
- `busyTimeout` has no default and must be supplied. It must be a non-negative whole number of milliseconds no larger than signed int32 max.

## Run on Windows

From this directory:

```powershell
dart --version
dart pub get
dart pub deps --style=compact
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test --reporter expanded | Tee-Object $env:TEMP\storage_runtime_windows.txt
```

Inspect the dependency list. `analyzer` may appear transitively; `drift_dev`, `build_runner`, and all `hive*` packages must not appear.

The successful Windows runtime report is evidence for this host only. It is not evidence for Android/iOS runtime versions or build behavior.

## Test-only seam

A setup-fault enum and opener exist in `lib/src/database/pragma_policy.dart` and `lib/src/database/database_connection.dart`. They are intentionally not exported from the public barrel. They allow tests to corrupt a pragma during setup and prove fail-closed validation and resource cleanup.


## Optional runtime evidence files

Set `WAFFERLY_STORAGE_REPORT_DIR` to an existing directory before running the
package tests. T9 writes two JSON snapshots there, one for in-process mode and
one for background-isolate mode. The report intentionally omits the database
file path. This is test evidence for the host on which the tests run; it is not
Android/iOS evidence.
