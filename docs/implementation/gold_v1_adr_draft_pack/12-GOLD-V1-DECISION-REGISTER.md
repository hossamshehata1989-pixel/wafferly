# Wafferly Gold V1 — Decision Register

**Prepared:** 2026-11-27  
**Purpose:** Single consolidated register for the Gold V1 design conversation and ADR drafts.  
**Authority:** Records owner-approved directions and conditional/deferred items; it is not itself a canonical ADR or implementation approval.

## 1. Approved / owner-agreed direction

| ID | Decision | State | Draft |
|---|---|---|---|
| G01 | Ledger holds Book Basis; Valuation holds Market Value; Net Worth replaces one with the other, never adds both | Owner-approved direction | 02, 07 |
| G02 | Gold Position Register stores Lots, quantity, component basis and movements; it is not a second GL | Owner-approved direction | 01 |
| G03 | Lots immutable; LotMovements append-only | Owner-approved direction | 01, 03 |
| G04 | PoolId explicit and fixed at Lot creation; karat alone is insufficient | Owner-approved direction | 03 |
| G05 | WAC for homogeneous fungible pools; singleton/identified pieces use Specific ID; FIFO deferred | Owner-approved direction | 03 |
| G06 | Deemed and actual purchase Lots can share one homogeneous WAC Pool; basis method remains per Lot | Owner-approved direction | 03 |
| G07 | Book Basis components retained separately; purchase components are capitalized as agreed | Owner-approved direction | 02 |
| G08 | No mark-to-market Ledger entries | Owner-approved direction | 02, 07 |
| G09 | Opening Existing Gold is an Opening Operation, not a fake purchase/cash movement | Owner-approved direction | 04 |
| G10 | TrackingStartDate differs from OriginalAcquisitionDate and RecordedAt | Owner-approved direction | 04 |
| G11 | Historical Metal Value estimate is an Annotation; not actual purchase cost and does not change past financial records | Owner-approved direction | 04 |
| G12 | DisposalCostAssignment is immutable and distinct from Planning Allocation | Owner-approved direction | 03, 05, 09 |
| G13 | One FinancialOperation may contain multiple Disposal Legs, one per Pool | Owner-approved direction | 05 |
| G14 | Ledger Realized Gain/Loss is operation-level; Pool proceeds/fee split is Register-level attribution | Owner-approved direction | 05 |
| G15 | Selling fees are distinct from capitalized purchase costs and recurring operating expenses | Owner-approved direction | 02, 05 |
| G16 | Market price qualification is purpose-specific; Local Dealer Buyback is default Gold Net Worth basis | Owner-approved direction | 06, 07 |
| G17 | Initial Purchase/Opening input is manual with suggestions; suggestions require explicit user acceptance and do not silently write Book Basis | Owner-approved direction | 04, 05, 06 |
| G18 | Gold homepage requests automatic centralized prices; not per-user/per-Lot provider requests | Owner-approved direction | 06 |
| G19 | Shared and user-specific prices are separate scopes; personal price never changes shared price | Owner-approved direction | 06, 07 |
| G20 | PriceSnapshot on meaningful quote value change; PriceObservation records fetch/verification results | Owner-approved direction | 06 |
| G21 | Confirmed, Personal, Extended views over a single evidence-rich ValuationSnapshot model | Owner-approved direction | 07, 08 |
| G22 | Closed historical valuation evidence remains locally reproducible; revisions do not mutate closed snapshots | Owner-approved direction | 08 |
| G23 | Custody is physical metadata, not automatically a financial Account | Owner-approved direction | 09 |

## 2. Approved with conditions

| ID | Decision | Conditions / dependency | Draft |
|---|---|---|---|
| C01 | Automatic central price ingestion in Gold V1 | One provider; licence must permit caching/redistribution/history; cost/quota gate | 06 |
| C02 | Shared cache/data reuse across users | Explicit provider terms permit it; never send user holdings/transactions | 06 |
| C03 | Quote freshness uses provider cadence, expected missed cycles N and absolute cap C | Provider and quote cadence selected; numeric values calibrated, not invented | 06, 07 |
| C04 | Same-karat or pure-24K price formula | Price unit/weight pair must match; derived pricing labelled and source-qualified | 06, 07 |
| C05 | Personal view may use latest explicitly accepted user-specific price | User price scope, asOf and provenance stored; never silently replaced by shared quote | 06, 07 |
| C06 | Estimated Historical Metal Value | Licensed historical price series and method/coverage/confidence; year-only gives range | 04 |
| C07 | Multi-Pool sale proceeds/fee attribution | Explicit totals; estimated attribution only with qualified price for every Pool; sum must reconcile | 05 |
| C08 | Operation-level Ledger realization | General Ledger/Journaling model supports the two cash-fee shapes and operation-level totals | 05 |
| C09 | Read-side FX conversion of local gold market value | Multi-Currency ADR provides approved ExchangeRateSnapshot semantics | 07 |
| C10 | Gold Control Account currency cardinality | Verify whether Book supports separate currency accounts; otherwise restrict to EGP Books until supported | 01, 07 |

## 3. Deferred

| ID | Topic | Reason | Draft |
|---|---|---|---|
| D01 | Gold correction mechanics / WAC historical cascade | Shared Correction Architecture must decide; Gold draft states requirements only | 10 |
| D02 | Correction of consumed Lot basis / prior-period realized results | Needs shared prior-period/counter-account/restatement policy | 10 |
| D03 | Gold Control Account per Book vs per Book+currency | Multi-Currency ADR/current account-currency mapping not reconciled | 07 |
| D04 | Cross-currency Gold purchase/sale cash legs | Current reviewed transaction contract is single-amount/single-currency; no hidden FX postings | 07 |
| D05 | Multiple price providers and automated source arbitration | V1 one provider; licensing and cost first | 06 |
| D06 | Exact provider refresh schedule, N/C thresholds and monthly budget | Provider not selected; requires real cadence and pricing | 06 |
| D07 | Permanent personal price haircut/offset | Separate policy not yet approved | 06, 07 |
| D08 | FIFO | V1 WAC / singleton Specific ID only | 03 |
| D09 | Gemstone appraisal, making recovery, collectible/numismatic premium, item-specific NRV | Beyond base-metal Gold V1 valuation | 07 |
| D10 | XIRR / TWR | Advanced investment performance deferred; V1 simple non-annualized views only | 07 |
| D11 | Restated WAC result for historical disposals | Requires shared Correction Architecture and explicit prior-period policy | 10 |

## 4. Explicitly rejected

| ID | Rejected design | Reason |
|---|---|---|
| R01 | Use Book Basis as fallback Market Value in Confirmed Net Worth | Historical cost is not current market value; creates false valuation |
| R02 | Add Book Basis and Market Value together in Net Worth | Double-counts the same investment asset |
| R03 | Create mark-to-market Journal Entries | Market prices are valuation inputs, not cash/financial operations |
| R04 | Fetch provider price independently per user or Lot | Unnecessary cost and quota amplification |
| R05 | Let user-specific price update shared quote | Cross-user contamination |
| R06 | Silently overwrite personal quote when newer shared price arrives | User-specific evidence may differ by dealer/offer/context |
| R07 | Create daily duplicate PriceSnapshots solely as heartbeat | Observation records freshness checks without redundant price snapshots |
| R08 | Derive Pool identity dynamically after Lots exist | Silent regrouping changes WAC/history |
| R09 | Treat old receipt as a current purchase cash operation | Falsifies current Wafferly cash history |
| R10 | Use Planning Allocation as DisposalCostAssignment | Different ownership and immutability semantics |
| R11 | Implement Generic Investment Engine from Gold-only evidence | Overgeneralization before cross-type review |

## 5. Decision changes explicitly recorded

- Automatic prices in V1 replace the earlier Manual-only suggestion.
- PriceObservation replaces the proposed daily heartbeat PriceSnapshot.
- Confirmed/Personal/Extended are views over one evidence-rich snapshot model, not separate financial truths.
- Book Basis fallback for missing market value is withdrawn.
- Ledger realized result is operation-level; per-Pool attribution is analytical.
- Gold Control currency count is not fixed until Multi-Currency review.
- Old documented invoice does not make an Opening into an in-app actual purchase cash event.
