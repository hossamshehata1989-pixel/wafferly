# GOLD-DRAFT-04 — Opening Positions & Historical Basis

**Status:** Proposed — owner-directed ADR draft  
**Date:** 2026-11-27  
**Official ADR number:** TBD  
**Implementation status:** Not authorized

## 1. Context

Users may own gold acquired before Wafferly tracking begins. Adding this gold must not invent a new cash purchase or reduce a cash Account. The Opening Balance is a Financial Operation, consistent with Wafferly's existing financial-truth boundary.

## 2. Decision — Add Existing Gold is an Opening Position

Existing gold enters the Position Register through an Opening Operation effective at the user's `TrackingStartDate`.

The operation:
- Creates one or more Opening Lots.
- Creates the corresponding Gold Control / Opening Equity accounting effect through the FinancialOperationEngine.
- Does not create a cash debit, purchase cash movement, or fake purchase Transaction.
- Is reconciled per Opening Operation and its resulting Lots, not against the aggregate Opening Balance Equity account, which may include other assets and corrections.

## 3. Distinct dates

| Date | Meaning | Use in V1 |
|---|---|---|
| TrackingStartDate | Date the user starts tracking this existing gold in Wafferly | Effective date of Opening Operation and ordering of the Opening Lot within its Pool |
| OriginalAcquisitionDate | Historical date when the user acquired the gold, if known | Annotation and historical analysis only; not used to reorder V1 WAC/ledger events |
| RecordedAt | Time the Opening data was recorded in Wafferly | Audit/provenance |

OriginalAcquisitionDate is stored with Precision: Day, Month, Year, or Unknown, plus source and confidence. A month-only or year-only date is represented as an interval with its precision. No day is invented. Year 2018 is not silently converted into 2018-01-01 as an acquisition fact.

## 4. Opening Book Basis paths

### A. Documented historical cost

The user has an old invoice/receipt supporting the historical amount. The financial event remains an Opening Operation, not a new purchase cash leg. Store evidence as documented and preserve the document reference; do not label the Wafferly operation as a purchase.

### B. User-declared historical cost

The user declares the original cost without supporting evidence. Store the value as declared and preserve confidence/source. It is not to be represented as documented actual cost.

### C. Deemed basis at tracking start

If original cost is unknown and the user selects this option, Book Basis is based on Net Gold Weight multiplied by the qualified Local Dealer Buyback price applicable on TrackingStartDate. The exact PriceSnapshot and valuation basis must be preserved. If there is no qualified historical price for that date, the user may provide a manual value/price as a user-specific input, clearly labeled and explicitly accepted; it is not a shared qualified price.

### D. User-approved estimated basis

If the user explicitly elects to use an estimated historical value as the Opening Book Basis, it must remain labeled Estimated with the method, source, confidence, and user's explicit acceptance. It must never be reclassified as actual documented acquisition cost. Changes after Opening require the general Correction path.

## 5. Historical Metal Value Annotation

If the original purchase date is known but the original cost is not, Wafferly may estimate **Estimated Metal Value at Acquisition** using a licensed and qualified historical price series.

- Exact day known: use the qualified daily price for that date.
- Month known: a monthly estimate may be shown only if coverage is sufficient; otherwise show an interval or unavailable.
- Year known only: show a defensible range, not a single fabricated day or a simple annual average where intra-year volatility makes it misleading.
- Unknown date: no historical estimate.
- Historical metal value excludes unknown making charges, stamp/tax, premiums, and other purchase costs. It is not the actual purchase cost.

Store method/version, source series, coverage, date precision/range, confidence, timestamp of calculation, and supersession history. Adding or correcting this Annotation does not change Book Basis, Ledger, Lot Movements, or past DisposalCostAssignments.

## 6. Separate dimensions — do not overload `basisMethod`

The following are distinct:
- Financial Operation Type: Purchase vs Opening.
- Basis Method: how the initial Book Basis was selected.
- Evidence Type: invoice/receipt, user declaration, provider price, or estimate.
- Confidence: documented, declared, estimated, or unavailable.

A historical opening supported by a receipt is still an Opening Operation. It does not create a historical cash movement in the current Wafferly Book. It may be documented evidence, but not a new `actual` purchase leg.

## 7. Opening reconciliation

For each Opening Operation, reconcile its Gold Control debit and Opening Balance Equity credit (for a positive asset opening) to the Book Basis of the Lots created by that operation, within the same Book/currency scope. Do not compare a single Opening Operation to the whole Opening Equity account balance.

## 8. Acceptance criteria

- [ ] Opening creates no cash movement.
- [ ] Operation effective date is TrackingStartDate.
- [ ] OriginalAcquisitionDate preserves precision/range and source without invented day.
- [ ] Basis/evidence/confidence/operation type are separate dimensions.
- [ ] Deemed basis links to the exact qualified price evidence.
- [ ] Historical estimates are not represented as actual purchase cost.
- [ ] Adding Historical Cost later produces no Ledger or past disposal mutation.
- [ ] Reconciliation is per Opening Operation and resulting Lots.
