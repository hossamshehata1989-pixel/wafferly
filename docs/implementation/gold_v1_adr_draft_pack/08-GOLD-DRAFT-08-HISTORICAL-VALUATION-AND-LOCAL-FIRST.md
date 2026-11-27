# GOLD-DRAFT-08 — Historical Valuation, Evidence & Local-First

**Status:** Proposed — owner-directed ADR draft  
**Date:** 2026-11-27  
**Official ADR number:** TBD  
**Implementation status:** Not authorized

## 1. Context

Wafferly is local-first. A central price service may distribute common public market prices, but each user's historical valuation must remain reproducible locally and must not change silently when a shared quote is corrected or a provider is replaced.

## 2. Decision — immutable valuation evidence

Each ValuationSnapshot stores the actual normalized values used at calculation time, together with source references. References alone are insufficient because an external provider may change, remove, or stop serving historical data.

The snapshot preserves enough evidence to reproduce the result, including as applicable:
- Lot quantity used and its unit.
- Net/fine weight and fineness used.
- Price value, currency, unit, price basis, scope, and quote key.
- PriceSnapshot/revision and the confirming PriceObservation reference.
- Source/provider identity and qualification rule version.
- `asOf`, freshness state, expected quote schedule/limits applied, and calculation time.
- Derived-price formula and its source lineage.
- FX rate value, direction, currency pair, source, timestamp, and rounding policy when converted.
- Per-Lot status and resulting value.
- Aggregation and rounding method/version.

The normalized values are authoritative for reproducing **As Known Then**. References support audit and source traceability. If a later replay does not match the stored values, surface a data-integrity warning; do not silently rewrite the snapshot.

## 3. As Known Then and Restated View

- **As Known Then:** the closed ValuationSnapshot and exact evidence locally preserved at the original calculation/approval time.
- **Restated View:** a later, explicitly initiated Revaluation Run using corrected PriceSnapshot revisions or updated valuation rules. It creates a new ValuationSnapshot version and moves the applicable ApprovalPointer only through the explicit approval policy.

A correction to a shared price creates a new PriceSnapshot revision with `Supersedes`. It never edits an existing snapshot or closed valuation.

A new shared price does not automatically restate every historical valuation. A Revaluation Run is explicit and traceable.

## 4. Export reproducibility

For a report/export, retain:
- ValuationSnapshot identifiers and version selection policy.
- Exact input data bundle or a stable reference to the snapshot bundle.
- Report template/version and rendering engine/version where exact reproduction is required.
- Creation time and content hash.
- Where byte-identical output is a requirement, preserve the original exported artifact; a hash alone verifies content but cannot recreate it.

A later price correction must not change a previously exported monthly report.

## 5. Local-first and offline behavior

- Device retains the exact valuation evidence needed by local snapshots.
- Shared market prices may be centrally fetched/cached and synchronized as public market data; this is not financial account sync and does not authorize sending private holdings/transactions to the provider.
- When offline, display the most recent locally retained ValuationSnapshot and its freshness status. Do not claim it is current merely because the device can display it.
- After restore, newly received central price revisions are available for future explicit revaluation; closed valuations remain unchanged until a Revaluation Run is approved.
- Backup/restore must preserve Prices/Observations referenced by closed valuations, normalized valuation evidence, ApprovalPointers, and export evidence required by policy.

## 6. Personal valuation history

User-specific manual prices are isolated by user scope. A change creates new evidence for future Personal valuations; it does not alter old snapshots. A manual price entered with an earlier effective date must not rewrite closed valuations without an explicit Revaluation Run.

## 7. Acceptance criteria

- [ ] As Known Then can be reproduced offline without calling the external provider.
- [ ] Shared provider correction does not mutate closed valuation snapshots.
- [ ] Restated versions are created only by explicit Revaluation Runs.
- [ ] Exported historical reports remain pinned to their source valuation version.
- [ ] Backup/restore preserves all evidence required by closed snapshots.
- [ ] Provider replacement does not erase prior source identity or normalized values.
