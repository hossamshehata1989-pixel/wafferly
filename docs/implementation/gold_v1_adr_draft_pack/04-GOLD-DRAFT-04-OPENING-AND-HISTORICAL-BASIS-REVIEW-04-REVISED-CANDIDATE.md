# GOLD-DRAFT-04 — Opening Positions & Historical Basis

**Status:** Proposed — revised candidate after owner-approved Review 04 direction  
**Date:** 2026-11-28  
**Official ADR number:** TBD  
**Implementation status:** Not authorized

## 1. Context

Users may own Gold acquired before Wafferly tracking begins. The lifecycle depends on whether the Gold is entered as part of creating the Gold Investment User Account or added after that Account's sole Genesis Opening Balance has already been committed.

Adding pre-existing Gold must not fabricate a present-day cash purchase or reduce a cash Account. Genesis and later Investment Position Recognition are distinct financial events. The original acquisition date is provenance and is not automatically the event date of either operation.

## 2. Decision — three lifecycle cases

### A. Existing Gold entered while the Gold Investment Account is created

Existing Gold entered as part of creating the Gold Investment User Account is included in that Account's **one Genesis Opening Balance operation**, with the opening Lot details attached to that same Genesis event. The positive asset opening direction is Gold Control debit / Opening Equity credit, in accordance with the applicable shared opening contract. No current cash Purchase or cash movement is fabricated.

If no holdings exist at account creation, ADR-021 still requires exactly one zero-value Genesis operation. However, the supplied ADR-082 opening detail describes positive amount/currency. The shared zero-Genesis representation discrepancy remains open and must be resolved before implementation; this draft does not silently override either ADR.

### B. Pre-existing Gold added after Genesis has already been committed

A second Genesis is prohibited. The later holdings are entered through the distinct Gold-domain FinancialOperation **Investment Position Recognition**.

For positive accepted Book Basis, the selected Review 04 posting direction is:

```text
Dr Gold Control Ledger Account          recognized Book Basis
Cr balance_reconciliation_equity        recognized Book Basis
```

The operation creates the relevant historical Lot(s) and append-only Lot Movement(s) in the Position Register in the same approved Unit of Work as its Transaction/result record(s), Journal, Ledger Entries and durable idempotency result.

It creates no Cash/payment leg, no Purchase, and no second Genesis. It is **not** a generic Balance Reconciliation: do not use `type=balance_reconciliation`, `source=balance_reconciliation`, `ReconciliationReason`, or `reconciliation_details`.

The exact persisted operation/type/source identifiers, `operation_namespace`, `LedgerPurpose`, basis validation, zero-basis behavior, and detailed replay DTO remain open for the new Recognition ADR. The existing Ledger counterpart selection is approved; the executable contract is not.

### C. New Gold genuinely acquired after tracking starts

A genuine new acquisition uses the normal Gold Acquisition/Purchase operation and the actual funding source. It is not Investment Position Recognition.

## 3. Distinct dates

| Date / instant | Meaning | Rule |
|---|---|---|
| `OriginalAcquisitionDate` | Historical date the user acquired the Gold | Lot provenance; retain supported precision, source and confidence. Never use it to backdate the Recognition financial event. |
| `TrackingStartDate` | Date Wafferly starts tracking the position/account | Tracking/reporting fact; not automatically the Recognition event date. |
| `RecordedAt` / Recognition event instant | When the pre-existing Gold is actually recognized in Wafferly | This is the actual Recognition event; do not backdate it to the original purchase date. |
| `occurred_at_utc`, `local_date`, `time_zone_id` | Canonical financial event metadata | Must follow ADR-082 for the actual Genesis/Recognition/Purchase event. |

OriginalAcquisitionDate is not used to reorder the V1 WAC/ledger event history or to alter historical Net Worth. Any historical valuation or return view is a separate valuation/reporting decision.

For Genesis-at-creation, the opening event metadata follows the shared Opening Balance contract; this draft does not decide the unresolved zero-value representation.

## 4. Proposed Book Basis and evidence paths — still subject to separate approval

The following paths are retained as proposals from the earlier draft; Review 04 did not independently approve their final enum names, thresholds, or acceptance rules.

### A. Documented historical cost

The user has an old invoice/receipt supporting a historical amount. Preserve the document reference and evidence provenance. The current Wafferly event remains Genesis or Recognition according to its lifecycle timing; it is not a new current Purchase cash leg.

### B. User-declared historical cost

The user declares original cost without supporting evidence. Preserve the declared source and confidence. Do not represent the amount as an evidenced invoice cost.

### C. Deemed basis at tracking/recognition time

If original cost is unknown and the user selects a deemed-basis path, the proposed calculation is Net Gold Weight multiplied by the qualified Local Dealer Buyback reference price applicable to the selected valuation/event date. Preserve the exact PriceSnapshot and basis reference. The precise choice of date for the Genesis case versus later Recognition, provider qualification, unavailable historical price behavior, and manual override rules require explicit approval.

### D. User-approved estimated basis

If the user explicitly elects to use an estimated historical value as Book Basis, keep it labeled Estimated with method/source/confidence and user acceptance. It must never be reclassified as documented actual acquisition cost. Post-recognition changes to accepted Book Basis require the applicable approved correction path; that path is not defined here.

## 5. Historical Metal Value Annotation

If the original purchase date is known but original cost is not, Wafferly may estimate **Estimated Metal Value at Acquisition** using a licensed and qualified historical price series, subject to a separate approved method.

- Exact day known: use the qualified daily price for that date.
- Month known: a monthly estimate may be shown only if coverage is sufficient; otherwise show an interval or unavailable.
- Year known only: show a defensible range, not a fabricated day or misleading annual average.
- Unknown date: no historical estimate.
- Historical metal value excludes unknown making charges, stamp/tax, premiums and other purchase costs. It is not actual purchase cost.

Store method/version, source series, coverage, date precision/range, confidence, calculation timestamp and supersession history. Adding/correcting this Annotation does not change Book Basis, Ledger, Lot Movements, or past DisposalCostAssignments.

## 6. Separate dimensions — do not overload `basisMethod`

Keep these dimensions distinct:

- Financial operation category: Genesis Opening vs Investment Position Recognition vs new Purchase.
- Basis selection method: how Book Basis was selected.
- Evidence type: invoice/receipt, user declaration, provider price, or estimate.
- Confidence: documented, declared, estimated, or unavailable.
- Original acquisition date precision/source: a separate provenance fact.

A historical receipt does not make the current Recognition a Purchase operation or create a historical cash movement in the current Wafferly Book. Exact basis method/evidence enum names remain open.

## 7. Separate reconciliation rules

### Genesis

For each Gold Genesis Opening Operation, reconcile that operation's Gold Control posting to the Book Basis of the Lots created by that same Genesis operation, with its corresponding Opening Equity Ledger entry. Do not reconcile one Genesis event against the entire Opening Equity account balance.

### Later Investment Position Recognition

For each Recognition operation, reconcile its Gold Control debit and `balance_reconciliation_equity` credit to the accepted Book Basis of the Lots created by that same Recognition operation. The Position Register and Ledger effects must commit atomically.

Generic Balance Reconciliation is not eligible for the Gold Investment User Account / mapped Gold Control balance while it is controlled by the Position Register. The Recognition operation is independent and is not the generic reconciliation type.

## 8. Acceptance criteria

- [ ] Each Gold Investment User Account has exactly one Genesis operation; Recognition never creates another.
- [ ] Existing Gold at Account creation attaches to that Account's Genesis event; no cash Purchase is fabricated.
- [ ] Existing Gold entered after Genesis uses distinct Investment Position Recognition, not Opening or Purchase.
- [ ] New Gold bought after tracking uses actual Acquisition/Purchase funding.
- [ ] Recognition posts Gold Control debit / `balance_reconciliation_equity` credit for the accepted Book Basis, subject to the approved executable contract.
- [ ] Recognition creates its Lots/Movements and Ledger/Journal/idempotency effects in one Unit of Work.
- [ ] `OriginalAcquisitionDate`, `TrackingStartDate`, and actual event metadata remain distinct; no Recognition backdating.
- [ ] Generic Balance Reconciliation cannot alter a Position Register-controlled Gold balance.
- [ ] Historical estimates are not represented as actual purchase cost.
- [ ] Zero Genesis, basis acceptance, zero-basis Recognition, and correction rules have separately approved shared contracts before runtime implementation.
