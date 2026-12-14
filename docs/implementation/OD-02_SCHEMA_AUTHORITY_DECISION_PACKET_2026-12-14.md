# OD-02 — Schema Authority Decision Brief

**Date:** 14 December 2026 · **Owner decision:** ACCEPTED WITH CONDITIONS

## Exact accepted baseline

| Field | Value |
|---|---|
| Candidate | `tools/drift_231_probe/lib/schema_v4_prime86_successor.drift` |
| Branch / PR | `phase1/prime86-derived-successor-20261214` · [PR #9](https://github.com/hossamshehata1989-pixel/wafferly/pull/9) (Draft; not merged) |
| Raw SHA-256 | `d0187fee2e703bba610f506638d37f25a40cb1c33c3b3b4b16a01ac9efac7899` |
| Canonical SHA-256 | `0eec1a2da110a6ad9c4688fc8a6b13f05e39680f2049efa9669ee226aeb56b94` |
| Git blob SHA-1 | `f80e67a7537ecff45ab0af1f36bb610f0c0e7179` (Git object ID, not SHA-256) |
| Inventory | 20 tables · 18 indexes · 54 triggers · 1 view |

Canonical hash method: UTF-8 bytes; normalize CRLF/CR to LF; remove terminal LF characters. The committed raw file is LF and has one final LF. Both values were recomputed directly from the Git blob above.

**Withdrawn fingerprint:** `24a38060d4329bacae489879552277625859612f70ce2c1ed6a3813edfba5c98` first appeared in Progress Register commit `9634f8d1efacd3bd1776ce1fd7ad647f0777b818` as a claimed “LF-normalized work artifact”. No retained artifact or hash output substantiates it. It matches neither the current Git blob nor the prior committed candidate blob `68fba2f36fe6e6a240b30c3a7af103566e62937b`. Its underlying source cannot be established; it is withdrawn as an unverified local-artifact assertion.

## Evidence and boundaries

- Pinned graph: Drift / `drift_dev 2.31.0`, `sqlite3 2.9.4`, `build_runner 2.15.1`; Codegen + Fresh Create reported PASS.
- Probe: **20/20 PASS**, `dart analyze` clean, exit 0; Windows `NativeDatabase.memory`, SQLite 3.43.2. Manual Expense uses D-13 namespace `expense`. Owner reports independent Claude review found it consistent.
- Probe SQL runs through Drift directly, not through `FinancialOperationEngine` / production `DriftFinancialUnitOfWork`. File-backed reopen and Android remain untested.
- Uncategorized was explicitly seeded/assigned; no automatic provision/assignment is demonstrated.
- 54-trigger classification: 46 KEEP, 8 NEEDS TEST, 0 MOVE, 0 SIMPLIFY. Eight need tests before their associated domains/workflows are enabled.
- The candidate does not enforce D-13's closed `operation_namespace` allow-list; the Owner requires Engine enforcement and Phase 3 tests.
- Gate A/B remain OPEN; Gate C remains PARTIALLY VALIDATED / EVIDENCE INCOMPLETE. Hive remains the current app store.

## Owner decision and conditions

**ACCEPTED as the Schema baseline for Phase 2 only**, subject to:

1. Any later Schema addition must be a numbered migration under ADR-087.
2. The eight `NEEDS TEST` triggers must be tested before enabling their associated domains/workflows.
3. The closed D-13 `operation_namespace` allow-list must be enforced in the Engine and tested in Phase 3.
4. This acceptance closes no Gate and does not authorize cutover or Hive removal.

**Execution:** Phase 2 may begin with Drift integration alongside Hive. Phase 3 must prove the real Engine/shared-UnitOfWork atomicity and idempotency gates. Phase 4 delivers the production Manual Expense walking skeleton. Phase 5 begins with the full Hive read/write inventory, then migrates approved V1 domains. OD-06, OD-07 and TC-01 remain pre-V1-release blockers, not Phase 1 exit blockers.

