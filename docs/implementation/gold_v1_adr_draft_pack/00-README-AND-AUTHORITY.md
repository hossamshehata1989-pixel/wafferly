# Wafferly Gold V1 — ADR Authoring Pack

**Prepared:** 2026-11-27  
**Pack status:** Owner-directed ADR drafts; not yet merged into the Wafferly repository  
**Decision status:** Product and domain directions reflect the owner's approvals recorded in the Gold V1 design discussion. Cross-domain dependencies remain conditional or deferred.  
**Implementation status:** Not authorized by this pack.

## Purpose

This pack turns the agreed Gold V1 financial model into reviewable ADR drafts. It deliberately uses temporary document identifiers (`GOLD-DRAFT-XX`) rather than official ADR numbers. The latest live `docs/02-ADR/ADR-INDEX.md` and the exact Git HEAD were not available for direct verification in this session, and existing review artifacts warn against assigning numbers based on stale indexes or filenames.

After checking the live repository, these drafts should be mapped to new ADR numbers or used as amendments to existing ADRs. Do not copy the temporary IDs into the canonical ADR index.

## Included drafts

| Draft | Subject | Status in this pack |
|---|---|---|
| GOLD-DRAFT-01 | Gold Domain Model & Position Register | Proposed — owner-directed draft |
| GOLD-DRAFT-02 | Book Basis & Cost Components | Proposed — owner-directed draft |
| GOLD-DRAFT-03 | Instrument, Pool Identity & Costing | Proposed — owner-directed draft |
| GOLD-DRAFT-04 | Opening Positions & Historical Basis | Proposed — owner-directed draft |
| GOLD-DRAFT-05 | Acquisition, Disposal & Accounting | Proposed — owner-directed draft |
| GOLD-DRAFT-06 | Market Data, PriceObservation & Qualification | Proposed — owner-directed draft; provider/licensing conditions |
| GOLD-DRAFT-07 | Valuation, Net Worth & FX Boundary | Proposed — owner-directed draft; Multi-Currency dependency |
| GOLD-DRAFT-08 | Historical Valuation, Evidence & Local-First | Proposed — owner-directed draft |
| GOLD-DRAFT-09 | Custody & Reconciliation Invariants | Proposed — owner-directed draft |
| GOLD-DRAFT-10 | Gold Correction Compatibility Requirements | Deferred — requirements only; no correction mechanism decision |
| CROSSWALK | Existing ADR and Foundation dependencies | Review artifact; not an ADR |
| DECISION-REGISTER | Consolidated decision states | Review artifact; not an ADR |
| PAPER-TEST-MATRIX | 26+ deterministic scenarios | Test-design artifact; not executed test evidence |

## Status vocabulary

- **Owner-approved direction:** The user explicitly agreed to the product/architectural direction in the conversation. It still needs canonical repository documentation and dependency reconciliation.
- **Approved with Conditions:** The direction is agreed, but a named dependency, release gate, or policy parameter must be satisfied before the affected part can be considered closed.
- **Deferred:** Requirements are documented, but the mechanism is intentionally not decided here.
- **Proposed:** Draft text prepared for canonical ADR review. It is not yet an accepted repository ADR.

## Non-goals

This pack does not contain SQL, Dart code, a persistence schema, migrations, UI implementation, a provider selection, market-data credentials, a Gold engine implementation, or permission to execute new financial operations. It does not establish that any Foundation Gate has closed.

## Important project constraints preserved

1. `FinancialOperationEngine` remains the sole financial command boundary.
2. Gold Position Register changes and Ledger effects must be atomic in the same approved Unit of Work.
3. No independent Gold writer, shadow balance, or second Ledger is introduced.
4. No Mark-to-market Journal Entries are created.
5. Price retrieval is separated from investment execution and accounting.
6. The Gold domain is specialized; no Generic Investment Engine is introduced from Gold-only evidence.
7. Corrections depend on the shared Correction Architecture; this pack does not invent Gold correction tables or mechanics.
8. Multi-currency account cardinality and posting rules remain dependent on the canonical Multi-Currency decision.
9. Gate A, B, and C remain prerequisites for Financial Operations integration according to the latest retrieved migration status evidence.

## Authoring and repository installation checklist

- [ ] Verify the current Git HEAD and branch.
- [ ] Read the current `docs/02-ADR/ADR-INDEX.md` and canonical register from the live repository.
- [ ] Verify whether ADR-010 is an existing umbrella/domain ADR and whether Gold details belong in a domain ADR or amendments.
- [ ] Verify the canonical source/status of ADR-012 Multi-Currency.
- [ ] Verify current correction authority (ADR-015 / ADR-021 / relevant implementation ADRs) and current Correction Architecture.
- [ ] Confirm the latest approved Book/Account currency model before closing GOLD-DRAFT-07 currency scope.
- [ ] Verify current ADR high-water mark; allocate official numbers only after that.
- [ ] Cross-reference the approved financial writer, accounting, money precision, and Book/ledger ADRs.
- [ ] Keep every implementation status separate from ADR decision acceptance.
- [ ] Do not close Foundation gates or start implementation based on this pack.

## Evidence limitations

The available Library materials include:
- `ADR_CANONICAL_REGISTER.md`, whose content identifies itself as a 2026-11-05 Gate A review copy for ADR-052–066 and is therefore stale for later decisions.
- `ADR_CANONICAL_AUTHORITY_REGISTER_P0_REVIEW_2026-11-22.md`, explicitly marked read-only review artifact, not an ADR or approval record.
- Project rules that list Investment Domain (ADR-010) and Multi-Currency (ADR-012) in scope and separate investment execution/accounting from external price retrieval.
- Accepted ADR sources for exact Money (ADR-034), Opening Balance boundary (ADR-021), Book/ledger authority (ADR-082), and Drift cutover/atomic execution (ADR-075).
- Migration gate evidence last updated in the retrieved materials as Gate A OPEN, Gate B OPEN, Gate C PARTIALLY VALIDATED, and Financial Operations integration BLOCKED.

The live repository was not directly mounted or modified in this task. These drafts must be reconciled against the live repository before installation.
