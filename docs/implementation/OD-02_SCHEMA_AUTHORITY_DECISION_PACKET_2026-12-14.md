# OD-02 — Schema Authority Decision Brief

**Date:** 14 December 2026  
**Decision required:** Owner acceptance or rejection of the exact successor candidate as the Schema Authority candidate. This brief is evidence for OD-02; it does not record an Owner decision.

## 1. Exact candidate identity

| Field | Value |
|---|---|
| Candidate | `tools/drift_231_probe/lib/schema_v4_prime86_successor.drift` |
| Branch / review | `phase1/prime86-derived-successor-20261214` / [PR #9](https://github.com/hossamshehata1989-pixel/wafferly/pull/9) — OPEN, Draft, not merged |
| Candidate source SHA-256 | `24a38060d4329bacae489879552277625859612f70ce2c1ed6a3813edfba5c98` (recorded LF-normalized source hash; the source file was not changed by the later probe-only commit) |
| GitHub file blob SHA-1 | `f80e67a7537ecff45ab0af1f36bb610f0c0e7179` (Git blob identity; not a SHA-256) |
| Validation commit | `c51a31c1a26e2690c22b1caca3f2f6be37a9c4f0` — changed only `tools/drift_231_probe/bin/run_prime86_successor_probe.dart` |
| Candidate inventory | 20 tables, 18 indexes, 54 triggers, 1 view |
| Parent Prime 86 source hashes | Drift `5dfd7d5a10995e809229adca48e3117f495c4d964a17192b530fd84f6dd31237`; SQL `fc93de69436bebb5219aa05ce463bd32ad0615fde5c59f14c272c214d5319b0b` |

## 2. Evidence available

- Pinned target graph: Drift `2.31.0`, `drift_dev 2.31.0`, `sqlite3 2.9.4`, `build_runner 2.15.1`; code generation and Fresh Create reported PASS.
- Probe report: **20/20 PASS**, `dart analyze` clean, process exit code 0. Runtime: Windows, `NativeDatabase.memory`, SQLite `3.43.2`.
- Coverage includes the 12 Tracking Start cases and First-Slice scenarios: normal Category Expense; explicitly assigned system Uncategorized Expense; Receipt-first success and missing-Receipt rejection; rejection of Expense from an investments Account; D-13 result ordinal 1 success / ordinal 2 rejection; and Liability Opening Balance with Debit Opening Balance Equity / Credit Liability.
- The Manual Expense probe uses `operation_namespace='expense'`, matching D-13 (the former `manual_expense` value was corrected). This proves the tested operation's namespace value; it does not enforce the schema-wide closed namespace allow-list described below. The Owner also reports that an independent Claude review on GitHub found the probe result consistent.
- Exact-source review classified all 54 candidate triggers on 14 December 2026: 46 KEEP IN DATABASE, 8 NEEDS TEST, 0 MOVE TO ENGINE, 0 SIMPLIFY. No trigger or schema object was changed by this review.

## 3. Known limitations / unresolved evidence

1. The probe issues SQL directly through Drift. It does **not** exercise `FinancialOperationEngine` or the production `DriftFinancialUnitOfWork`; therefore it is constraint/trigger evidence, not application write-path or Gate A/B evidence.
2. Runtime evidence is Windows + in-memory only. File-backed persistence/reopen and Android runtime remain untested.
3. The Uncategorized Category is explicitly inserted and assigned by the probe. The schema does not automatically provision or assign it.
4. `operation_namespace` is constrained to a non-empty value, but the schema does not enforce D-13's closed namespace allow-list. That allow-list must be enforced by the Engine or resolved through a separately reviewed database-trigger/schema decision.
5. Eight triggers remain NEEDS TEST, including draft-Transaction update semantics, reconciliation currency behavior, Correction/Invalidation Receipt initiator guards, the misleadingly named Ledger Entry update guard, full Journal-posting branches, and Tracking Start update/identity guards.
6. Gate A and Gate B remain OPEN; Gate C remains PARTIALLY VALIDATED / EVIDENCE INCOMPLETE. Hive remains the current app store. No app integration, migration, cutover, or production promotion is evidenced.

## 4. Work that remains in later phases

- **Phase 2:** integrate Drift alongside Hive on the pinned graph; verify file-backed open/close/reopen, Android runtime and app regression without switching the current source of truth.
- **Phase 3:** prove the real shared SQLite UnitOfWork / FinancialOperationEngine boundary, atomicity, durable idempotency, rollback/failure injection, restart/replay, same-key and same-Account concurrency, and complete result persistence. Close Gate A and Gate B only on their own acceptance evidence.
- **Phase 4:** deliver the real Manual Expense walking skeleton through screen → Engine → repositories → Transaction / Journal / Ledger / Receipt / Result in one UnitOfWork. Opening Balance remains a separate operation.
- **Phase 5:** begin with the full Hive read/write inventory, then domain-specific persistence design and migration for the approved V1 domains. OD-06, OD-07 and TC-01 remain pre-V1-release blockers, not Phase 1 exit blockers; resolve them in their relevant later work.

## 5. Decision boundary

**Requested Owner action:** accept or reject the exact path and source SHA-256 above as the Schema Authority candidate under OD-02, or return it with explicit conditions.

Acceptance of this candidate must not be interpreted as closing Gate A/B/C, proving the production Engine/UnitOfWork, authorizing app integration or Hive retirement, or waiving the later-phase blockers and tests above. No schema approval, promotion, merge or cutover is assumed until the Owner records the explicit OD-02 decision.
