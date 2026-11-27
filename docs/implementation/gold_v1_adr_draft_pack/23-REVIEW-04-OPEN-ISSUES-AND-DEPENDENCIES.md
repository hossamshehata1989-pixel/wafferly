# Review 04 — Open Issues and Dependencies

**Date:** 2026-11-28  
**Status:** Open register; these matters are not resolved by selecting B.

| ID | Open issue | Evidence / why open | Required next output |
|---|---|---|---|
| R04-01 | Exact Recognition operation kind, Transaction type/source, intent/plan and operation namespace | Review 04 approves the domain operation but intentionally does not invent persisted identifiers. | New unnumbered Recognition ADR with exact semantics and identity contract. |
| R04-02 | `LedgerPurpose` for Recognition | ADR-039 uses `adjustment` for generic Balance Reconciliation; Recognition is a separate operation. | Decide whether an existing purpose is semantically valid or a new purpose is required, then update canonical Ledger contract if needed. |
| R04-03 | Book Basis and evidence policy | Existing GOLD-DRAFT-04 has documented/declaration/deemed/estimated proposals; Claude's suggestion to restrict basis method values was not separately approved. | Owner-reviewed basis/evidence decision, zero-basis and aggregate/rounding rules. |
| R04-04 | Identity/actor attribution | ADR-083 is Proposed in the supplied archive; current canonical status was not fully verified. | Reconcile live principal/actor contract before freezing required Recognition fields. |
| R04-05 | Zero-value Genesis | ADR-021 says exactly one Opening Balance operation including zero; ADR-082 describes positive amount/currency detail; Review 03 explicitly left the discrepancy open. | Shared clarification/amendment to ADR-021/082 with storage and test representation. |
| R04-06 | Correction/invalidation conflict | ADR-038's generic path currently supports expense/income/transfer and rejects type changes; ADR-039 describes reversing/corrected reconciliation effects. Recognition has both Ledger and Lot lineage. | Shared correction-policy reconciliation and domain-specific Gold correction ADR, deferred until that is resolved. |
| R04-07 | Generic Balance Reconciliation eligibility guard | ADR-039 §2 currently defines eligibility by AccountNature; the Gold position-register exclusion is proposed here. | Merge the ADR-039 §2 amendment only after canonical identity/path verification; later verify planner/engine/DB guards. |
| R04-08 | Canonical ADR numbering and authority | ADR-INDEX in the supplied docs archive is an Audit Draft and the archive contains known numbering/reference inconsistencies. | Live Git HEAD / canonical register audit before allocating any ADR number. |
| R04-09 | Newer ADR-085/086 source files | They were not present in the supplied docs archive; prior conversation context is not a substitute for those exact source files. | Obtain the current source files and update the crosswalk from their text. |
| R04-10 | Foundation/runtime authorization | Latest Review 03 evidence: Gate A OPEN, Gate B OPEN, Gate C PARTIALLY VALIDATED, D5 BLOCKED, Schema V1 NOT APPROVED, Hive remains current store. | Close the required gates with real runtime evidence before any financial implementation. |

## Decisions explicitly not made

- No exact `operation_namespace` or idempotency key format.
- No `LedgerPurpose` value.
- No `initiated_by_principal_id` requirement asserted as canonical.
- No zero-basis/zero-amount Recognition behavior.
- No correction/reversal/post-disposal procedure.
- No schema table, field, trigger, migration, or Dart implementation.
- No official ADR number.
