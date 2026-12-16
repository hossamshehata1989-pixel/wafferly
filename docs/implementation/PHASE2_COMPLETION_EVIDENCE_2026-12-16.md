# Wafferly — Phase 2 Completion Evidence (2026-12-16)

Branch: `phase2/drift-integration-20261216`, created from `feature/drift-cutover` at `72da3e0`, which is the merge of PR #9.

**Scope.** Phase 2 integrates Drift 2.31.0 next to Hive. **Hive remains the source of truth.**

Not in scope:
- data migration
- cutover
- Hive removal
- Gate closure

## 1. Sub-phase summary

| Sub-phase | Result | Commit |
|---|---|---|
| 2.0 Baseline | Integration branch and worktree created from `72da3e0` | (none) |
| 2.1 Hive generator freeze | `hive_generator` removed from root dev_dependencies; the 36 Hive `.g.dart` adapters are kept as tracked files | `66c8def` |
| 2.2 OD-08 toolchain spike | drift 2.35.3 / sqlite3 3.8.0 failed at `flutter pub get` (details below). The Owner chose OD-08 option (a): drift 2.31.0 / sqlite3 2.9.4 / sqlite3_flutter_libs 0.5.42 | (none; spike not merged) |
| 2.4 Storage Foundation | `packages/wafferly_storage` integrated (path dependency); root pins drift 2.31.0, sqlite3 2.9.4, sqlite3_flutter_libs 0.5.42 | `86c2436` |
| 2.5 Drift app database | `drift_dev` 2.31.0 (dev); `build.yaml` scoped to the database files; `WafferlyDatabase` (schemaVersion 1) on the OD-02 baseline schema | `ee9849b` |
| 2.6 Startup wiring | `WafferlyDatabaseHolder` opened once in `main.dart` after Hive and before `runApp`; non-fatal; device gate | `6589959` |

Sub-phase number 2.3 was not used as a separate step.

### 2.2 spike failure
The Flutter SDK pins `meta 1.17.0`. sqlite3 >= 3.6.0 requires `hooks ^2.2.0`, which pulls in `record_use`, which requires `meta ^1.19.0`, so resolution fails.

### 2.4 Owner-approved deviations
1. On sqlite3 2.9.4, the raw `sqlite3.Database` handles in the package tests use `.dispose()` instead of `.close()`.
2. T12 (BEGIN IMMEDIATE) is skipped: drift 2.31.0 uses a deferred `BEGIN`; `BEGIN IMMEDIATE` arrives in drift 2.34.0.

### 2.5 details
- `onCreate` runs `createAll`, the reference seeds and `PRAGMA user_version = 1` inside one transaction.
- With a background isolate, opening errors arrive wrapped in two nested `DriftRemoteException` layers. The original typed error is the innermost `remoteCause`.

### 2.6 details
- Dependencies:
  - `path_provider` 2.1.5 moved from transitive to direct.
  - `integration_test` (sdk) was added as a dev dependency.
- Holder settings:
  - background isolate
  - `busyTimeout` 5000 ms
  - 10 s open timeout
  - one-shot state
  - never throws
  - `sqlite3.tempDirectory` set on Android before the first connection
  - one sanitized diagnostic line, emitted only under `kDebugMode`
- An architecture test enforces two rules:
  - `package:drift*` / `package:sqlite3*` are imported only under `lib/infrastructure/database/`.
  - The database and its holder are reachable only from `lib/main.dart`.

## 2. Schema identity (OD-02 baseline)

- File: `lib/infrastructure/database/schema/schema_v4_prime86_successor.drift`.
- It was copied from the Git blob, never from a working-tree file.
- Git blob: `f80e67a7537ecff45ab0af1f36bb610f0c0e7179`
- Raw SHA-256: `d0187fee2e703bba610f506638d37f25a40cb1c33c3b3b4b16a01ac9efac7899`
- Canonical SHA-256: `0eec1a2da110a6ad9c4688fc8a6b13f05e39680f2049efa9669ee226aeb56b94`. The OD-02 method normalizes CRLF/CR to LF and strips terminal LFs.
- Inventory: 20 tables, 18 indexes, 54 triggers, 1 view.
- Seeds: 6 currencies and 7 chart accounts.

## 3. Final host gates (at `6589959`)

| Gate | Result |
|---|---|
| `flutter test` | 479 / 479 passed |
| `flutter analyze lib test integration_test` | 0 errors / 78 warnings / 333 info (unchanged baseline) |
| `wafferly_storage`: `dart analyze --fatal-infos` / `dart test` | No issues / 39 passed, 1 skipped (T12) |
| Runtime dependency set (`flutter pub deps --no-dev`) | 99 packages, unchanged across 2.5 and 2.6 |
| Hive adapters | 36 / 36 unchanged |
| Tracked `.g.dart` | 39 pre-existing files unchanged; one new generated file (`wafferly_database.g.dart`, 2.5) |
| Schema blob | `f80e67a7` unchanged |
| `flutter build apk --debug` | OK; minSdk 24, targetSdk 36; `libsqlite3.so` for arm64-v8a, armeabi-v7a, x86_64 |

## 4. Device gate (PASS)

Device: Xiaomi 24116RACCG, Android 14 (API 34), arm64-v8a.

SQLite on device: `sqlite_version()` = **3.52.0**, the version bundled by sqlite3_flutter_libs 0.5.42. Host tests use the system SQLite.

| Step | Action | Result |
|---|---|---|
| a | Integration test APK (`integration_test/wafferly_database_device_test.dart`), fresh create | `[wafferly.db] state=opened elapsed_ms=629 existed_before=false sqlite=3.52.0 user_version=1 fk=1 sync=2 busy_ms=5000 bg=true` — checks: 20 tables / 18 indexes / 54 triggers / 1 view; seeds 6 currencies / 7 chart accounts; `integrity_check` = ok; 0 foreign-key violations; all tests passed |
| b | Owner-approved deletion of the Drift file only (`files/database/wafferly.sqlite`) | Removed; no other file touched |
| c | Normal app APK, first start | `[wafferly.db] state=opened elapsed_ms=453 existed_before=false sqlite=3.52.0 user_version=1 fk=1 sync=2 busy_ms=5000 bg=true` |
| d | Force-stop and restart | `[wafferly.db] state=opened elapsed_ms=318 existed_before=true sqlite=3.52.0 user_version=1 fk=1 sync=2 busy_ms=5000 bg=true` |

### Data safety
- A local backup of the app's Hive data was taken before any install.
- All Hive files were compared after steps a, b and d. Name, size and modification time were unchanged.
- The app was never uninstalled.

## 5. Finding: Flutter tool uninstalls the app (Flutter 3.41.9)

- **`flutter test` (integration tests on Android)** stops and **uninstalls** the app when the run ends (`flutter_tools/lib/src/test/integration_test_device.dart`, `kill()` → `uninstallApp`). The app's local data is lost.
- **`flutter run` / `flutter install`.** If `adb install -r` fails for any reason, `installApp` prints "Uninstalling old version..." and uninstalls before retrying (`flutter_tools/lib/src/android/android_device.dart`). Devices that require an on-screen "Install via USB" confirmation make such a failure plausible.

### Safe procedure (used for the device gate)
1. Take a local backup of the app data first, with `adb exec-out run-as <app id> tar -c app_flutter shared_prefs`. Verify that every Hive file is present with the same size.
2. Build locally:
   - test APK: `flutter build apk --debug -t integration_test/<test>.dart`
   - app APK: `flutter build apk --debug`
3. Before installing, confirm that the APK signing certificate equals the installed app's certificate (`apksigner verify --print-certs`).
4. Install only with `adb install -r` (add `-t` for the test APK). On `Failure` or a non-zero exit: stop. Never retry another way. Never run `adb uninstall`.
5. Launch with `adb shell am start -n com.example.wafferly/.MainActivity`. Read results from logcat (`adb logcat -d -s flutter:I | findstr /L /C:"[wafferly.db]"`).
6. Compare the Hive file listing (name, size, modification time) before and after.

## 6. Open items

1. **T12** (`BEGIN IMMEDIATE`): re-enable in the Toolchain Upgrade phase (drift ≥ 2.34.0).
2. **8 NEEDS TEST triggers** in the OD-02 baseline: still to be tested.
3. **D-13 Engine namespace allow-list**: Phase 3.
4. **Android backup policy**: decide before launch. The manifest sets no `allowBackup`, so the platform default applies to the Hive files and the Drift file.
5. **V1 schema snapshot** (drift_dev schema dump): commit before the first release; every later schemaVersion bump uses ADR-087 numbered migrations with step-by-step upgrade tests.
6. **Untrack `.flutter-plugins-dependencies`**: it is regenerated by `pub get` and stays modified locally.
7. **Impeller opt-out warning**: the Android manifest opts out of Impeller; Flutter logs a deprecation warning at startup.
8. **Pre-launch Owner decision**: production V1 policy for the OD-02 baseline (edit V1 in place before launch vs numbered migrations from now). Recommendation: schemaVersion 1 = the schema actually shipped.
9. **Pre-launch**: versioned Wafferly Export/Import using a consistent SQLite snapshot (VACUUM INTO or the Online Backup API, integrity-checked), plus a combined Hive + SQLite backup/restore test on a clean install.
10. **Rule**: no permanent dual write; each domain has exactly one source of truth at every stage.
