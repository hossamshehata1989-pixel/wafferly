# Wafferly P0-07 — Restored D2 Candidate Acceptance Runbook

**Review date:** 2026-11-23  
**Scope:** Prepare one controlled, reproducible acceptance run for the restored D2 SQL + Drift candidate.  
**Mode:** Read-only planning and evidence design. No project files changed; no codegen or Dart tests executed in this review environment.  
**Disposition:** READY FOR CONTROLLED STAGING — NOT READY FOR PROMOTION.

---

## 1. Executive decision

P0-06 selected the Gate D2 Part 10 restored candidate as the leading reconciliation candidate, not as the canonical schema.

The supplied restoration package contains:
- `docs/implementation/schema_v4_core_d2_restored_candidate.sql`
- `drift_probe/lib/schema_v4_core.drift`
- `drift_probe/bin/run_schema_v4_codegen_probe_restored.dart`
- `drift_probe/bin/run_schema_v4_restoration_probe.dart`
- `drift_probe/bin/compare_schema_v4_parity_restored.dart`

The restoration review reports static SQLite 3.46.1 validation and a targeted fixture covering the restored safeguards. It explicitly says Dart/Drift code generation and SQL↔generated-Drift parity remain to be run on the user's Windows toolchain.

**Recommendation:** run these exact supplied probes in an isolated staging copy. Do not overwrite either active `lib/schema_v4_core.drift` or the project's canonical `schema_v4_core.sql`; do not wire the generated database into the app.

## 2. Evidence boundary

### Existing evidence from the supplied restoration package
The restoration review records:
- SQL and raw DDL from the restored `.drift` both execute and produce the same 80 named object/type pairs in its preparation environment.
- 19 tables, 14 explicit indexes, 46 triggers, and one view.
- Six Currency seeds and seven Chart Account seeds are the expected codegen/parity counts.
- Targeted fixture checks cover currency identity/scale immutability, adjustable `input_enabled`, system-account identity/classification, Chart Account mapping compatibility, Balance Change composite currency FK, Draft-only Transaction/Journal insertion, Draft Transaction account/currency semantics, Ledger Entry update validation, line 999/1000 boundary, posted-view filtering, Transaction initiator/event freeze, and `PRAGMA foreign_key_check`.

### Not established by that evidence
- Reproducible Drift codegen in the actual Windows project toolchain.
- Generated schema parity for the exact candidate files staged for this run.
- Combined application dependency compatibility with Hive generators/tooling.
- Production `FinancialUnitOfWork`, atomicity, durable idempotency, or app integration.
- Hive import/equality, backup/restore, Android/iOS persistence, or cutover safety.

Do not relabel static fixture evidence as application runtime evidence.

## 3. Safe staging boundary

Use a separate disposable directory, for example:

`D:\\wafferly_acceptance\\D2_restored_probe`

Extract/copy only the restoration package's `drift_probe` workspace and candidate SQL into that directory. Keep the original project and the evidence ZIP untouched.

Before running:
1. Record SHA256 for the candidate SQL, candidate `.drift`, and three probe files.
2. Record `dart --version`, `flutter --version`, OS version, and package lockfile hash.
3. Confirm the candidate `.drift` used by the probe is the exact file from the restoration package.
4. Confirm no path in the run commands points to `D:\\wafferly\\lib\\schema_v4_core.drift` or the active app database/schema.

The two staged Drift files, if the probe workspace has two copies, must have matching SHA256 hashes. A hash mismatch is an immediate stop.

## 4. Single acceptance run sequence

Run from the isolated staging copy's `drift_probe` directory. Stop at the first non-zero exit code and preserve the complete output.

```powershell
$ErrorActionPreference = 'Stop'

dart --version
flutter --version
Get-FileHash .\lib\schema_v4_core.drift -Algorithm SHA256

dart --suppress-analytics run build_runner build
if ($LASTEXITCODE -ne 0) { throw 'FAIL: Drift code generation' }

dart --suppress-analytics run bin/run_schema_v4_codegen_probe_restored.dart
if ($LASTEXITCODE -ne 0) { throw 'FAIL: restored codegen/schema smoke probe' }

dart --suppress-analytics run bin/run_schema_v4_restoration_probe.dart
if ($LASTEXITCODE -ne 0) { throw 'FAIL: restored behavioral/constraint probe' }

dart --suppress-analytics run bin/compare_schema_v4_parity_restored.dart
if ($LASTEXITCODE -ne 0) { throw 'FAIL: SQL/generated-Drift parity' }
```

The commands above are the package's prescribed acceptance sequence. Do not add `--delete-conflicting-outputs`, clean generated files, or alter dependency constraints as an improvised fix. Any failure should be captured first and reviewed before changing the candidate or toolchain.

## 5. Pass criteria

| Check | Required result | Failure disposition |
|---|---|---|
| Code generation | Exit 0; generated artifacts created from the staged `.drift` | Stop; inspect exact error and dependency graph |
| Schema smoke probe | 19 tables, 46 triggers, 14 explicit indexes, 1 view; 80 named objects | Stop; candidate/codegen mismatch |
| Seed checks | Six Currency seeds and seven Chart Account seeds | Stop; seed drift |
| Restoration behavior probe | All named positive/negative cases pass | Stop; safeguard regression |
| FK integrity | `PRAGMA foreign_key_check` returns no violations | Stop; structural integrity failure |
| SQL↔Drift parity | No DDL/object mismatch | Stop; do not promote |
| Reproducibility | Same inputs and toolchain produce same results on rerun | Keep Gate C open |

A pass in this run closes only the candidate-level codegen, restoration-probe, and SQL↔Drift parity evidence. It does not close Gate A, Gate B, Gate C as a whole, or authorize D5.

## 6. Evidence bundle to retain

Capture one folder containing:
- `environment.txt` — OS, Dart, Flutter, SQLite/runtime versions where available.
- `input-hashes.txt` — SHA256 of candidate SQL, `.drift`, three probes, `pubspec.yaml`, and `pubspec.lock`.
- `codegen.log`
- `codegen_probe.log`
- `restoration_probe.log`
- `parity.log`
- `exit-codes.txt`
- `generated-artifact-hashes.txt`

Do not include secrets, signing files, personal data, or production financial records.

## 7. What happens after a pass

If all checks pass, the next review is a single evidence assessment:
1. Verify hashes match the intended restoration package.
2. Review full logs, not just the final PASS line.
3. Confirm object counts, seeds, FK checks, and parity.
4. Record any warnings and environment deviations.
5. Update only the review disposition; do not promote the schema automatically.

Then proceed to the separate Gate A/B implementation proof: a real transaction-scoped Drift UnitOfWork and durable receipt-first idempotency across independent connections, with failure/restart injection. These are application architecture proofs, not schema-only tests.

## 8. Current gate status

- Gate A — Atomicity: **OPEN**
- Gate B — Durable Idempotency: **OPEN**
- Gate C — Target compatibility: **PARTIALLY VALIDATED**
- Gate D2 restored candidate: **LEADING CANDIDATE; ACCEPTANCE RUN PENDING**
- D5 Financial Operations: **BLOCKED**
- Hive source of truth: **UNCHANGED**
- Cutover / dual-write: **NOT AUTHORIZED**

---

## 9. Authorization boundary

This runbook does not authorize:
- replacing active project schema or `.drift` files;
- changing dependencies or lockfiles;
- integrating Drift into the application;
- implementing the persistence boundary;
- importing user financial data or enabling dual-write;
- committing or pushing changes.

**Next action:** perform the isolated staging acceptance run and provide its complete logs for one consolidated pass/fail review.
