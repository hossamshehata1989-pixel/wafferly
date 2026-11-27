# GOLD-DRAFT-07 — Valuation, Net Worth & FX Boundary

**Status:** Proposed — owner-directed ADR draft; Multi-Currency dependency unresolved  
**Date:** 2026-11-27  
**Official ADR number:** TBD  
**Implementation status:** Not authorized

## 1. Context

Gold V1 must present the user's current valuation without confusing market value with accounting Book Basis. It must also represent incomplete pricing honestly and avoid silently changing historical results.

## 2. Valuation formula

Gold valuation must use a matched quantity/price unit:

**Same-karat method:**

`Market Value = NetGoldWeight × Qualified Price per gram for the same Karat`

**Pure-gold method:**

`FineGoldWeight = NetGoldWeight × Fineness`

`Market Value = FineGoldWeight × Qualified Pure 24K Price per gram`

Fineness is represented as a ratio/decimal, with KaratClass retained as the commercial category. Do not mix fine weight with same-karat price. Jewelry value in Gold V1 uses net gold weight; making charges, gemstones, and collectible premiums are excluded from base gold-metal valuation unless a later asset-specific appraisal policy is approved.

## 3. Book Basis and Market Value in Net Worth

For each investment position:
- Ledger carries Book Basis.
- Valuation produces Market Value using qualified price evidence.
- Net Worth substitutes Market Value for the investment's Book Basis contribution; it never adds both.
- Price movement creates no Ledger journal.

Example:
- Cash = 100,000
- Gold Book Basis = 50,000
- Gold qualified Market Value = 65,000
- Liabilities = 20,000
- Confirmed Net Worth = 100,000 + 65,000 − 20,000 = 145,000.

## 4. Three valuation views

These views are not three separate financial truth systems. They are read views over one frozen ValuationSnapshot carrying per-Lot values and statuses.

### Confirmed (default)

- Uses shared qualified prices inside the freshness window.
- Excludes unvalued/stale Lots from the confirmed asset-value total and displays them separately.
- It is complete only when no applicable Lot is unvalued.

### Personal

- Uses the latest user-specific price for a quote key where the user has explicitly accepted one; otherwise uses a shared qualified price where eligible.
- Each Lot is labeled by price scope/source. A mixed Personal portfolio must disclose how many Lots use user-specific prices.
- It is not the default confirmed Net Worth. The user may select it as a preferred personal valuation view, but it must remain clearly labeled Personal.
- A newer shared quote does not automatically delete a personal quote.

### Extended (Last Known)

- Adds last-known historical values for Lots excluded from Confirmed due to freshness/missing-price status, with explicit dates and stale labels.
- It must not call those stale values current or show the difference caused by missing data as an investment loss.

No view may use Book Basis as a market-value fallback.

## 5. Missing/stale price behavior

- Qualified price within freshness rules: included in Confirmed.
- Price beyond configured freshness: shown as Last Known, excluded from Confirmed.
- No known qualified price: Lot is Unvalued; show quantity and status separately.
- Manual/user price: Personal view only, unless a later independently approved policy says otherwise.

Confirmed Net Worth is explicitly a partial/confirmed figure when any relevant asset is unvalued. Do not describe it as the user's complete net worth without a completeness disclosure.

## 6. Completeness

Completeness is binary for the main label: `Complete` means every applicable Lot has an eligible value under the selected view; otherwise `Incomplete`.

Supplemental indicators should include:
- Percentage of Lots valued.
- Percentage of total FineGoldWeight valued.
- Percentage of known/estimated value represented, where the denominator is computable from eligible Last Known values; if it is not computable, show unavailable rather than 100%.

Never show 100% if any Lot is unvalued. For mixed quote keys, each Lot uses its own freshness threshold. A derived price inherits the source key's freshness and the stricter applicable qualification condition. Valuation's `as of` label should disclose the oldest source `asOf` among included Lots (and optionally the range), not merely the latest ingestion time.

## 7. FX boundary and unresolved currency scope

FX is a general Multi-Currency responsibility, not a Gold-only engine.

For read-side valuation where supported:
- Value Gold in the local quote currency first (e.g. EGP from Local Dealer Buyback).
- Convert to the Book/display currency only with an explicit ExchangeRateSnapshot.
- Preserve the FX quote direction, source, effective time, rate precision, rounding policy, original amount/currency, converted amount/currency, and reference used.
- Historical valuations must reuse the exact stored exchange evidence, not today's rate.
- Performance decomposition between gold-price movement and FX movement is deferred, but preserving both evidence inputs now is required.

**Unresolved implementation boundary:** the available ADR-082/schema review says balances are Book- and currency-scoped and unlike currencies must not be summed, while the reviewed current transaction model has one amount and one currency and cross-currency transfer execution is rejected. The live Multi-Currency ADR and account/book currency mapping must be checked before deciding whether a Book can host a separate EGP Gold Control Account and EGP cash leg.

Therefore this draft does not approve a Gold Control Account per (Book, currency), nor does it approve cross-currency cash legs. Before implementation, Multi-Currency review must determine one of:
- supported currency-specific user/ledger accounts within a Book, allowing Gold Control and cash legs in the quote currency; or
- a restricted Gold V1 scope for EGP-currency Books until multi-currency posting is supported.

No silent FX/cross-currency Journal is allowed.

## 8. Deferred valuation subjects

- Exact freshness thresholds N and C.
- FX provider, mid/bid/ask semantics, and quote date convention under general Multi-Currency ADR.
- Gold/FX contribution decomposition.
- Gemstones, making-charge recovery, collectible premium, and item-specific NRV.
- XIRR/TWR; V1 can show simple, explicitly non-annualized returns.

## 9. Acceptance criteria

- [ ] Confirmed never uses Book Basis as a market fallback.
- [ ] Personal prices are isolated from shared/confirmed data.
- [ ] Extended identifies stale/last-known data.
- [ ] Completeness indicators are meaningful and never falsely 100%.
- [ ] Per-Lot key freshness is applied.
- [ ] Same-karat and fine-weight formulas are never mixed.
- [ ] FX evidence is versioned and retained for historical reproduction.
- [ ] Gold Control currency scope is decided only after Multi-Currency reconciliation.
