# Review 04 — Investment Position Recognition Contract Boundaries

**Date:** 2026-11-28  
**Status:** Design boundary derived from the owner-approved B decision; exact executable contract remains unapproved.  
**Related:** Review 03 decisions A/B/C; ADR-021, ADR-037, ADR-038, ADR-039, ADR-082; D13 idempotent replay-result contract.

## 1. Command shape (conceptual only)

`Investment Position Recognition` is a Gold-domain FinancialOperation used when pre-existing Gold is entered after the Gold Investment User Account's sole Genesis Opening Balance has already been committed.

It is not a generic Balance Reconciliation and it is not a Purchase.

The operation is expected to carry enough domain intent to identify:

- the Book and target Gold Investment User Account;
- that Account's mapped Gold Control Ledger Account;
- the Pool/instrument identity for each recognized holding;
- one or more recognized Lots and their quantity/weight facts;
- accepted Book Basis facts and evidence/provenance, as later defined;
- original acquisition-date provenance (including unknown/partial precision where appropriate);
- the actual recognition event metadata;
- the stable operation identity and canonical fingerprint inputs.

This list is a domain boundary, not an approved DTO, SQL table, or Dart class.

## 2. Target journal shape

For a positive Book Basis amount accepted by the eventual operation contract:

```text
Dr Gold Control Ledger Account        recognized Book Basis
Cr balance_reconciliation_equity      recognized Book Basis
```

The two accounts are Ledger Accounts in the same Book/currency context. `balance_reconciliation_equity` is not a User Account foreign key.

No Cash Account, payment source, cash receipt, Purchase, Expense, or income leg is created by Recognition. The credit-side equity account is the accounting counterpart only; it is not evidence of a cash event.

The zero/positive amount boundary, permitted basis provenance, and exact line grouping must be specified before an executable plan is approved.

## 3. Position Register effects

The same operation must create the recognized Lot record(s) and append-only Lot Movement record(s) in the Position Register owned by the target Gold Investment User Account.

The operation must preserve the distinction between:

| Fact | Meaning |
|---|---|
| `OriginalAcquisitionDate` | Historical acquisition fact/provenance, with honest precision/source |
| `TrackingStartDate` | Beginning of Wafferly tracking |
| Recognition/`RecordedAt` | Actual time the position is recognized in Wafferly |
| `occurred_at_utc`, `local_date`, `time_zone_id` | Financial event metadata under ADR-082 |

Do not set the FinancialOperation event date to `OriginalAcquisitionDate` merely to recreate historical ownership. A historical market valuation or return view, if later required, is a separate valuation/reporting decision.

## 4. Atomicity, sole writer, and idempotency

The target Unit of Work must include all financial and domain effects belonging to the Recognition operation:

- operation/command receipt;
- Transaction/result record(s);
- primary Journal and balanced Ledger Entries;
- Gold Control posting and Reconciliation Equity counterpart;
- Position Register/Lot/Lot Movement effects;
- required operation result links and durable replay data.

All financial writes pass through FinancialOperationEngine. All linked writes commit or roll back together. No partial Lot-only or Ledger-only recognition is acceptable.

Use the D13 durable replay-result contract as the reference for receipt identity, fingerprint comparison, deterministic replay/conflict, and atomic receipt/effect persistence. The operation-specific `operation_namespace`, operation-ID rules, fingerprint version/fields, created-Transaction cardinality, and result references still require explicit approval in the new operation ADR.

## 5. Separate from generic Balance Reconciliation

The Recognition operation does not use:

- `type = balance_reconciliation`;
- `source = balance_reconciliation`;
- `ReconciliationReason` (including `previouslyUnrecorded`);
- `reconciliation_details` (`observed/reference/difference` fields);
- the generic Balance Reconciliation intent/planner.

The operation shares only the selected existing system Ledger counterpart account `balance_reconciliation_equity`; it retains independent domain semantics, operation identity, Lot effects, and reporting attribution.

The proposed ADR-039 §2 restriction must prevent generic Balance Reconciliation from targeting a position-register-controlled User Account or directly altering its mapped Gold Control balance.

## 6. Reporting boundary

A reporting view may group Genesis-with-lots and later Recognition under **Previously Owned Assets Recognized**. The view must preserve the original operation category and equity posting source for audit, filtering, and reconciliation.

It must not label Recognition as Opening Balance or generic Balance Reconciliation, and must not mix Recognition amounts into a generic reconciliation-only report without an operation-type distinction.

## 7. Correction boundary

No generic edit/delete is allowed. The Recognition operation requires a domain-aware correction/invalidation design because the operation affects both posted Book Basis and Lot lineage.

The correction lifecycle is deferred. In particular, do not implement a reversal that adjusts Ledger without reversing or otherwise reconciling the corresponding Lot effects, and do not define post-disposal correction behavior in this document.

ADR-038 and ADR-039 correction semantics need a shared review before a Gold correction path is designed. This document does not silently choose one interpretation.

## 8. Names and fields intentionally left unassigned

No final values are assigned here for:

- persisted Transaction type and source;
- FinancialOperation intent/plan/action type;
- `operation_namespace` and operation ID shape;
- `LedgerPurpose` (do not assume ADR-039's `adjustment` is correct for Recognition);
- fingerprint version and field set;
- actor/principal attribution fields (ADR-083 is Proposed in the supplied archive and must be checked against current canonical authority);
- Book Basis method/evidence enum names;
- SQL/Drift table and column names.

These are required outputs of the new unnumbered Recognition ADR and subsequent schema review, not ad hoc implementation choices.
