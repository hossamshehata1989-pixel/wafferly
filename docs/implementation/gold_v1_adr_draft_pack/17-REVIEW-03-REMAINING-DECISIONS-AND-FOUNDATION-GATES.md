# Wafferly Gold V1 — Review 03 Remaining Decisions and Foundation Gates

**Date:** 2026-11-27  
**Status:** Review checklist; no implementation authorization.

## 1. Decisions still requiring owner / shared-architecture resolution

| ID | Decision needed | Existing authority / reason | Required output |
|---|---|---|---|
| R03-01 | Resolve zero Genesis representation | ADR-021 requires exactly one Genesis even at zero; ADR-082 describes positive amount/currency. | Explicit shared ADR clarification/amendment and paper tests; do not silently edit either source ADR. |
| R03-02 | Choose Investment Position Recognition counterpart | Later recognition concept approved, but no counterpart Ledger Account selected. | Approved account semantics, debit/credit direction and Book-scoped mapping. |
| R03-03 | Define Recognition FinancialOperation contract | No executable intent/plan/type/idempotency schema approved. | FinancialOperation design, operation identity, links, replay behavior and journal contract. |
| R03-04 | Define opening-lot aggregation | Lots may have distinct basis provenance; opening event affects one Account. | Per-Lot audit detail plus aggregate opening amount and exactness/rounding rules. |
| R03-05 | Verify target schema for Gold mapping | Gold 1:1 User Account ↔ dedicated Ledger Account and one Register per Account are approved directions; target schema not approved. | Schema/constraint review, mapping uniqueness, same-Book/currency FK rules and reconciliation tests. |
| R03-06 | Confirm currency/FX scope | No canonical Multi-Currency authority verified in uploaded snapshot. | Retrieve/approve canonical authority or restrict V1 supported currency; no FX assumptions. |
| R03-07 | Complete investment return formulas | Return Since Tracking and Estimated Lifetime Return are distinct approved views. | Formula/denominator/cash-flow/disposal/annualization spec. |
| R03-08 | Confirm canonical ADR identity and numbering | ADR-INDEX is Audit Draft; Project Rules ADR-010/012 references conflict with files; ADR-007 filename/heading conflict. | Live repository canonical register and Git-reference audit before numbering. |
| R03-09 | Reconcile missing newer authority files | Uploaded snapshot contains ADR files through 084; ADR-085/086 not present in this archive despite prior decisions discussed. | Obtain exact current ADR-085/086 source files and update crosswalk from their text, not conversation summaries alone. |

## 2. Foundation gates — latest state in uploaded snapshot

Source: `docs/implementation/D1_Restored_Prime_Reconciliation_Matrix_2026-11-27_AMENDED_D8_ME_SESSION.md`.

| Gate / item | Source state | Consequence for Gold |
|---|---|---|
| Gate A — real SQLite atomicity | OPEN | No Gold multi-record financial write path |
| Gate B — durable idempotency / replay | OPEN | No Recognition or Acquisition operation can be enabled |
| Gate C — exact target compatibility | PARTIALLY VALIDATED | No claim of target schema/cutover compatibility |
| D5 Financial Operations integration | BLOCKED | Gold financial writes remain blocked |
| Schema V1 | NOT APPROVED | No Gold DDL/migration into active schema |
| Current store | Hive remains current | No claim that production is Drift/ledger-authoritative |

## 3. Work permitted within the current review scope

- Improve documentation and crosswalks.
- Write paper tests and invariants.
- Compare the approved design against the actual canonical repository once the exact current source is supplied.
- Prepare a separate shared ADR amendment proposal for zero Genesis, without editing the accepted ADR.

## 4. Work not authorized by this review

- Gold financial runtime implementation or enabling writes.
- SQL/Drift schema or migration changes.
- Creating `Investment Position Recognition` as an executable FinancialOperation type or Journal template.
- Selecting the recognition counterpart Ledger Account.
- Editing ADR-021, ADR-082, ADR-083, ADR-INDEX or renumbering canonical ADR files.
- Claiming any Foundation gate has closed.
