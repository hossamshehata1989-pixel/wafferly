# OD-02 — Schema Authority Decision Brief

**Date:** 14 December 2026  
**Decision requested:** Owner ACCEPT / REJECT the exact successor candidate below as the Schema Authority candidate. No decision is implied by this brief.

## Candidate identity

| Field | Exact value |
|---|---|
| Source | `tools/drift_231_probe/lib/schema_v4_prime86_successor.drift` |
| Branch / PR | `phase1/prime86-derived-successor-20261214` / [PR #9](https://github.com/hossamshehata1989-pixel/wafferly/pull/9) — OPEN, Draft |
| Raw SHA-256 | `d0187fee2e703bba610f506638d37f25a40cb1c33c3b3b4b16a01ac9efac7899` |
| Canonical SHA-256 | `0eec1a2da110a6ad9c4688fc8a6b13f05e39680f2049efa9669ee226aeb56b94` (UTF-8, LF-normalized, terminal LF removed) |
| Git blob SHA-1 | `f80e67a7537ecff45ab0af1f36bb610f0c0e7179` (Git object ID, not SHA-256) |
| Probe commit | `c51a31c1a26e2690c22b1caca3f2f6be37a9c4f0` (probe runner only) |
| Inventory | 20 tables · 18 indexes · 54 triggers · 1 view |
| Prime 86 parent hashes | Drift `5dfd7d5a10995e809229adca48e3117f495c4d964a17192b530fd84f6dd31237` · SQL `fc93de69436bebb5219aa05ce463bd32ad0615fde5c59f14c272c214d5319b0b` |

**Fingerprint verification / withdrawal:** Both SHA-256 values above were recomputed directly from GitHub blob `f80e67a7537ecff45ab0af1f36bb610f0c0e7179`. The raw blob is LF-terminated with one final LF. Canonical processing normalizes CRLF/CR to LF, then removes terminal LF characters. The previously recorded `24a38060d4329bacae489879552277625859612f70ce2c1ed6a3813edfba5c98` first appeared in Progress Register commit `9634f8d1efacd3bd1776ce1fd7ad647f0777b818` as an asserted “LF-normalized work artifact”; no retained artifact or hash output substantiates it. It is withdrawn as an unverified local-artifact value and is not a fingerprint of the committed candidate.

## Evidence

- Target graph: Drift / `drift_dev 2.31.0`, `sqlite3 2.9.4`, `build_runner 2.15.1`; codegen + Fresh Create reported PASS.
- Runtime probe: **20/20 PASS**, `dart analyze` clean, exit 0; Windows `NativeDatabase.memory`, SQLite 3.43.2.
- First Slice covers categorized Expense, explicitly assigned Uncategorized Expense, Expense Journal debit/credit shape, Receipt-first success and missing-Receipt rejection, invalid investments source rejection, D-13 result ordinal 1 / ordinal 2 rejection, and Liability Opening Balance (Debit Equity / Credit Liability). Expense uses D-13 namespace `expense` (not `manual_expense`). The Owner reports an independent Claude review found the probe result consistent.
- All 54 triggers were classified on 14 December: 46 KEEP IN DATABASE, 8 NEEDS TEST, 0 MOVE TO ENGINE, 0 SIMPLIFY. No trigger was changed or removed.

## Known limits

1. Probe SQL runs **through Drift directly**, not through `FinancialOperationEngine` or the production `DriftFinancialUnitOfWork`; this is constraint evidence, not app-path or Gate A/B evidence.
2. Runtime is Windows + in-memory only. File-backed reopen and Android remain untested.
3. Uncategorized is explicitly seeded and assigned; the schema does not auto-provision or auto-assign it.
4. Schema checks `operation_namespace` is non-empty but does not enforce D-13's closed allow-list. The Engine must enforce it, or a DB guard must be separately reviewed.
5. Eight triggers still need targeted tests (draft updates, reconciliation, correction/invalidation Receipt links, Ledger Entry update guard, full Journal-posting branches, and Tracking Start update/identity guards). Gate A/B remain OPEN; Gate C remains PARTIALLY VALIDATED / EVIDENCE INCOMPLETE. Hive remains the current app store.

## Later-phase work / decision boundary

- **Phase 2:** app integration alongside Hive; file-backed/reopen, Android and regression proof.
- **Phase 3:** real Engine/shared-UnitOfWork atomicity, idempotency, failure/restart/concurrency tests; separate Gate A/B acceptance.
- **Phase 4:** production Manual Expense walking skeleton; Opening Balance remains separate.
- **Phase 5:** start with full Hive read/write inventory, then V1 domain persistence/migrations. OD-06, OD-07 and TC-01 remain pre-V1-release blockers, not Phase 1 exit blockers.

## Owner decision — 14 December 2026

<badge color="success">OWNER-ACCEPTED WITH CONDITIONS</badge>

The candidate is accepted as the **Schema baseline for Phase 2 only**, subject to:
1. Any later Schema addition must use a numbered migration under ADR-087.
2. The eight `NEEDS TEST` triggers must pass their tests before the associated domain/workflow is enabled.
3. The closed D-13 `operation_namespace` allow-list must be enforced in the Engine and tested in Phase 3.
4. This acceptance closes no Gate and does not authorize cutover or Hive removal.

**Execution consequence:** Phase 2 may begin with Drift integrated alongside Hive. Hive remains the current application store until separately gated and owner-authorized cutover. Gate A/B/C status is unchanged.
