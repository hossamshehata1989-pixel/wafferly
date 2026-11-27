# ADR Canonical Crosswalk and Dependencies — Review 04 Addendum

**Date:** 2026-11-28  
**Status:** Review addendum only. `ADR-INDEX.md` remains an Audit Draft in the supplied archive; no canonical numbering is assigned.

## 1. Newly approved Gold direction

| Topic | Gold Review authority | Shared authority impact |
|---|---|---|
| Gold Account ↔ Ledger ↔ Position Register | Review 03 owner-approved resolution | ADR-082 Book-scoped User Account/Ledger identity and mapping boundary |
| Gold pre-existing holding after Genesis | Review 03 approved lifecycle concept | Must not create second Opening Balance under ADR-021 |
| Investment Position Recognition counterpart | Review 04 owner-approved B | Reuses ADR-037/039's existing `balance_reconciliation_equity` Ledger Account, but with a distinct operation contract |
| Generic Reconciliation eligibility | Review 04 approved requirement | Narrow proposed amendment to ADR-039 §2 |
| Recognition correction | Deferred | ADR-038 and ADR-039 must be reconciled before Gold correction is designed |

## 2. Important semantic distinction

Review 04 does **not** extend generic Balance Reconciliation to Gold. It reuses only the named system Ledger Account `balance_reconciliation_equity` as the balancing counterpart of an independent Gold-specific Recognition operation.

Recognition is not `type=balance_reconciliation`, does not use `source=balance_reconciliation`, and does not use `ReconciliationReason` or `reconciliation_details`.

## 3. New shared-documentation outputs

1. New unnumbered ADR draft: Investment Position Recognition operation, with its own FinancialOperation identity, posting rules, Position Register effects, atomicity and replay behavior.
2. Unnumbered ADR-039 §2 amendment proposal: exclude position-register-controlled Accounts from generic Balance Reconciliation.
3. Separate future shared clarification: zero Genesis discrepancy between ADR-021 and ADR-082.
4. Separate future correction review: reconcile ADR-038 and ADR-039 semantics before defining Recognition correction.

## 4. No renumbering

Do not allocate an ADR number, amend `ADR-INDEX.md`, or move any Review 04 artifact into `docs/02-ADR/` until the live canonical repository register and Git HEAD have been verified. The present source archive does not contain all later authority files referenced in project discussion.
