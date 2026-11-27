# Review 04 — Decision Impact and Gold Draft Revision Matrix

**Date:** 2026-11-28  
**Status:** Approved design impact; replacement candidates supplied separately in this patch.

## 1. Approved decision carried forward

Review 04 selects alternative B:

- independent Gold-specific `Investment Position Recognition` operation;
- existing `balance_reconciliation_equity` as the Ledger counterpart;
- no generic Balance Reconciliation type/reason/details for Recognition;
- no cash leg, fabricated Purchase, or second Genesis;
- Lot/Movement and Ledger/Journal/idempotency effects in one approved Unit of Work;
- no backdating of the financial event to the original acquisition date;
- generic Balance Reconciliation excluded from Position Register-controlled Accounts;
- domain-aware correction remains deferred.

## 2. Drafts requiring revised candidate text

| Existing draft | Conflict found | Review 04 correction |
|---|---|---|
| `04-GOLD-DRAFT-04-OPENING-AND-HISTORICAL-BASIS.md` | Treats all existing Gold as Opening and uses TrackingStartDate as Opening event date, including cases after Genesis may already exist. | Separate Genesis-at-account-creation from later Investment Position Recognition. Keep original acquisition, tracking start, and actual event date distinct. Keep zero Genesis discrepancy open. |
| `05-GOLD-DRAFT-05-ACQUISITION-DISPOSAL-ACCOUNTING.md` | Defines Opening as the only route for pre-existing Gold and always credits Opening Equity. | Define Genesis / Recognition / new Purchase as three separate lifecycle cases. Recognition uses `balance_reconciliation_equity`, no cash leg, and no second Opening. |
| `09-GOLD-DRAFT-09-CUSTODY-AND-RECONCILIATION-INVARIANTS.md` | R3 covers Opening only; no Recognition posting invariant or explicit block on generic reconciliation against position-controlled Accounts. | Keep Genesis-specific Opening reconciliation; add Recognition-specific ledger-to-Lot invariant and eligibility guard; include Recognition in atomicity requirement. |

## 3. Candidate replacement files in this patch

The following files are complete revised candidates, not silent overwrites:

- `04-GOLD-DRAFT-04-OPENING-AND-HISTORICAL-BASIS-REVIEW-04-REVISED-CANDIDATE.md`
- `05-GOLD-DRAFT-05-ACQUISITION-DISPOSAL-ACCOUNTING-REVIEW-04-REVISED-CANDIDATE.md`
- `09-GOLD-DRAFT-09-CUSTODY-AND-RECONCILIATION-INVARIANTS-REVIEW-04-REVISED-CANDIDATE.md`

They retain the existing drafts' still-unresolved basis/valuation/disposal proposals and mark those details as proposed rather than promoting them into owner-approved decisions. They do not add SQL, Dart, DDL, or implementation authorization.

## 4. Shared ADR outputs required later

| Output | Nature | Status after Review 04 |
|---|---|---|
| Investment Position Recognition ADR | New unnumbered ADR draft specifying the operation contract | Required; not numbered or canonical |
| ADR-039 §2 amendment | Narrow eligibility restriction for position-register-controlled Accounts | Direction approved; text proposal supplied; not merged |
| ADR-021 / ADR-082 zero Genesis resolution | Shared contract clarification | Still open; separate from B |
| ADR-038 / ADR-039 correction semantics reconciliation | Shared correction-policy review | Still open; no Recognition correction implementation |
| ADR-INDEX / canonical number reconciliation | Repository authority cleanup | Still open; no number assigned |

## 5. No change to existing canonical files

This patch does not overwrite the original GOLD-DRAFT-04/05/09 files, any file under `docs/02-ADR/`, any file under `docs/03-architecture-freeze-v1/`, the Schema Candidate, or `ADR-INDEX.md`. Review the candidate replacements and merge them deliberately after confirming the exact live Git state.
