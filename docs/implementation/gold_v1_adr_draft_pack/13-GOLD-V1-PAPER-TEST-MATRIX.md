# Wafferly Gold V1 — Paper Test Matrix

**Status:** Test-design artifact; tests not executed  
**Prepared:** 2026-11-27  
**Purpose:** Deterministic paper scenarios to validate domain arithmetic and expected outcomes before implementation. These examples use illustrative amounts, not live market prices.

## Test rules

- Every scenario states its assumed currency and scope.
- Money uses exact decimal/minor-unit arithmetic; no double-based financial calculations.
- Quantities use approved asset-specific precision, independent from currency minor units.
- A passing paper calculation is not runtime evidence or Foundation Gate closure.

## A. Basis, pooling, WAC and disposal

### T01 — Mixed Deemed and Actual Lots in one homogeneous Pool

- Lot A: 30g, Deemed Book Basis 60,000.
- Lot B: 10g, actual new purchase Book Basis 30,000.
- Same Pool identity, same purity/form/unit/fungibility/price key.
- Expected: Pool quantity 40g; total Book Basis 90,000; derived WAC 2,250/g.
- Sell 10g under WAC: consume 25% of each Lot: A 7.5g/15,000; B 2.5g/7,500; total assigned basis 22,500.
- Remaining: A 22.5g/45,000; B 7.5g/22,500; total 30g/67,500.

### T02 — Same karat but different instrument form

- 24K bar and 24K coin.
- Expected: separate Instrument/Pool unless explicit equivalence proves sale/pricing/fungibility equivalence. Karat alone does not merge them.

### T03 — Identified serialized bar

- One bar with a serial number.
- Expected: singleton Pool; Specific ID. No WAC mixing with anonymous homogeneous bars.

### T04 — Jewelry is singleton

- Two 21K rings with distinct physical identities.
- Expected: separate singleton Pools, even if same karat and similar weights.

### T05 — Fractional vs whole-unit sale

- One gram-tradable bar and one coin sold only as whole pieces.
- Expected: separate pools because unit/fractional sale semantics differ.

### T06 — Partial WAC sale with component basis

- One Pool has several Lots with metal, making, tax/stamp components.
- Expected: each component consumed proportionally; per-Lot component rounding uses the approved Largest Remainder rule; all sums reconcile to total basis relief.

### T07 — Final depletion

- Dispose all remaining quantity from a Lot with fractional component remainders.
- Expected: final disposal consumes every remaining basis component exactly; quantity and basis both become zero.

### T08 — Attempt negative quantity or basis

- Request sale quantity greater than remaining pool quantity, or correction that creates negative basis.
- Expected: rejected before commit; no partial Ledger/Register effects.

## B. Purchase, opening and historical basis

### T09 — New purchase from current cash Account

- Invoice total 100,000 comprising metal 96,000, making/premium 2,000, stamp/tax 1,000, other capitalized purchase charges 1,000.
- Expected: Book Basis 100,000; Dr Gold 100,000 / Cr selected cash 100,000; components retained separately; no duplicate Investment Transaction Costs.

### T10 — Existing gold with documented old receipt

- Old purchase receipt is 70,000; current user adds gold to Wafferly today.
- Expected: Opening Operation, no cash debit, historical evidence documented; do not create a current purchase cash leg.

### T11 — Existing gold with declared cost but no document

- User states historical basis 70,000, no receipt.
- Expected: Opening Operation; basis is user-declared with corresponding confidence; not labeled documented/actual.

### T12 — Deemed Opening with qualified Buyback

- 100g net gold; qualified Local Dealer Buyback at TrackingStart = 4,000/g.
- Expected: Deemed Book Basis = 400,000; exact PriceSnapshot evidence linked; Dr Gold 400,000 / Cr Opening Balance Equity 400,000; no cash leg.

### T13 — Missing historical acquisition date

- User does not know the purchase date or cost.
- Expected: no fabricated Historical Cost Estimate; Deemed Opening remains available if tracking-date Buyback is qualified.

### T14 — Year-only acquisition date in volatile market

- User knows acquisition year only.
- Expected: preserve year precision/range; show estimated metal value as a range when source coverage supports it; no default January 1 or unsupported annual-average point estimate.

### T15 — Historical cost annotation added later

- Lot already opened and partially sold; user later finds invoice.
- Expected: append annotation with evidence; no Book Basis change, no Ledger entry, no mutation of historical DisposalCostAssignments.

### T16 — Estimated historical value explicitly selected as opening basis

- User explicitly chooses estimated value as basis at Opening.
- Expected: accepted value becomes opening Book Basis under estimated confidence/source; never converted to actual documented purchase cost.

## C. Price data, freshness and views

### T17 — Price changes

- Provider returns new qualified quote value with a newer source asOf.
- Expected: create new PriceSnapshot; append PriceObservation Changed; future valuation may use it.

### T18 — Price unchanged but source asOf advances

- Provider confirms same value, but the quote's market asOf has advanced.
- Expected: no duplicate PriceSnapshot; append ConfirmedUnchanged observation referencing current snapshot; freshness advances from new source asOf.

### T19 — Successful fetch returns stale source quote

- fetchedAt is current, but provider asOf did not advance and violates expected quote cadence.
- Expected: SourceStale; no new PriceSnapshot; no freshness advancement.

### T20 — Provider request failed

- Last qualified price exists, request fails.
- Expected: Failed observation; Last Known remains visible; Confirmed status determined by asOf/calendar thresholds, not fetch time.

### T21 — Friday / market holiday

- Last quote was published Thursday; no scheduled quote session Friday under provider cadence.
- Expected: Friday does not count as a missed expected quote cycle; calendar cap still applies.

### T22 — Personal quote vs shared quote

- User enters personal dealer quote 4,100; later shared quote 4,050 is published.
- Expected: shared price updates shared scope; personal quote remains in Personal until user decides; Confirmed remains shared; no silent overwrite.

### T23 — Derived 21K from 24K

- Source price is pure 24K and provider terms/qualification permit derivation.
- Expected: price derived by 21/24; labeled Derived; source key freshness inherited; formula and source preserved.

### T24 — Formula unit mismatch

- Attempt to multiply FineGoldWeight by 21K price.
- Expected: rejected as invalid valuation pairing; no double counting of purity.

### T25 — Unvalued asset in Net Worth

- Cash 100,000; Gold A confirmed 65,000; Gold B unvalued; liabilities 20,000.
- Expected: Confirmed Net Worth = 145,000 with Incomplete status and Gold B shown separately. No Book Basis fallback. Extended may show Last Known marked stale.

### T26 — Personal and Extended completeness

- Several Lots, some shared fresh, some personal quote, some stale, one with no historical price.
- Expected: Confirmed excludes stale/no-price lots; Personal includes accepted user-scoped prices and labels each Lot; Extended adds last-known stale values; completeness ratios by Lots, FineGoldWeight, and value only when denominator is knowable; never falsely 100%.

## D. Disposal attribution, fees and accounting

### T27 — Sale with fees withheld at source

- Gross proceeds 60,000; assigned basis 50,000; fee 500 withheld; net cash 59,500.
- Expected journal: Dr Cash 59,500; Dr Investment Transaction Costs 500; Cr Gold 50,000; Cr Realized Investment Gain 10,000. Balanced 60,000. Net realized projection 9,500.

### T28 — Sale fee paid from another Account

- Same proceeds/basis/fee; Cash A receives 60,000; Cash B pays 500.
- Expected journal: Dr Cash A 60,000; Dr Investment Transaction Costs 500; Cr Gold 50,000; Cr Realized Investment Gain 10,000; Cr Cash B 500. Balanced 60,500. Net realized projection 9,500.

### T29 — Multi-Pool sale with estimated proceeds attribution

- User enters operation proceeds total only; every Pool has a qualified Buyback reference.
- Expected: estimated attribution proportional to reference values; per-Pool label Estimated; sum equals operation gross proceeds; Ledger carries operation-level realized result.

### T30 — Multi-Pool sale with no qualified reference for one Pool

- User enters only total proceeds; one Pool lacks qualified valuation reference.
- Expected: no automatic distribution; user must provide per-Pool split or another approved basis.

### T31 — Later actual per-Pool split, same operation total

- Operation gross proceeds unchanged; user later provides actual leg-level split.
- Expected: append new ProceedsAttribution version; old attribution preserved; no Ledger change.

### T32 — Operation total proceeds changes

- Gross proceeds itself was recorded incorrectly.
- Expected: not an attribution-only edit; route through shared Correction Architecture; no direct Register rewrite.

### T33 — Shared fee allocation

- Shared fee 500 for two legs with actual/estimated proceeds weights.
- Expected: FeeAttribution sum equals 500 exactly; Largest Remainder resolves minor-unit residual; selected version frozen/append-only.

## E. Correction, currency, local-first

### T34 — Correction after partial WAC disposal

- Correct old Lot quantity/basis after a sale while quantity remains.
- Expected: Gold correction remains blocked until shared Correction ADR approves forward-only/catch-up; prior DisposalCostAssignments remain unchanged; impacted operations are flagged by a derived view.

### T35 — Correction after full depletion

- Lot fully consumed before quantity/basis correction.
- Expected: deferred; no automatic creation of zero-basis quantity or silent restatement of realized P/L.

### T36 — Correction makes sold quantity exceed corrected quantity

- Correct acquisition quantity below historical quantity already disposed.
- Expected: reject/defer compound correction; no negative position and no rewritten sale.

### T37 — Gold local currency and Book/display currency differ

- Local gold quote is EGP and Book display currency is USD.
- Expected: read-side conversion only if general Multi-Currency supports it; preserve Gold PriceSnapshot and ExchangeRateSnapshot; no cross-currency cash/ledger operation until approved currency posting exists.

### T38 — Provider correction after report export

- Shared PriceSnapshot revision supersedes a prior historical quote after a monthly report was exported.
- Expected: old ValuationSnapshot and exported artifact remain as known then; Restated view requires explicit Revaluation Run.

### T39 — Offline restore

- Device restored with closed valuation snapshots and later receives a new shared price revision.
- Expected: old snapshots stay unchanged; latest quote is available for a future explicit valuation; user sees offline/current freshness accurately.

### T40 — Provider switch

- Provider is replaced after Gold V1 history exists.
- Expected: old snapshots retain normalized source values and provider identity; new price key/rule versions preserve lineage; no historical silent rewrite.

## Paper-test completion rule

No scenario is marked PASS until it is executed against the accepted domain rules and target storage/Unit-of-Work implementation. This matrix is a design test specification only.
