# GOLD-DRAFT-06 — Market Data, PriceObservation & Qualification

**Status:** Proposed — owner-directed ADR draft; provider/licensing conditions remain  
**Date:** 2026-11-27  
**Official ADR number:** TBD  
**Implementation status:** Not authorized

## 1. Context

Gold V1 must retrieve current prices automatically for the Gold Portfolio homepage while keeping initial data entry manual and cost-aware. External prices are inputs to valuation, never financial truth. Price retrieval must be separated from investment execution and accounting.

## 2. Product decision

### Initial entry flows

New Purchase and Add Existing Gold are manual-entry flows with intelligent suggestions. Suggestions may propose a reference price, estimate, or derived field, but must not populate Book Basis silently. User acceptance is required and the accepted evidence is retained.

### Gold Portfolio homepage

The Gold homepage is the surface that requests refreshed market pricing and displays the latest qualified market data. Entering a purchase/opening form does not trigger a separate provider request per operation or per Lot.

V1 includes automatic retrieval through one centrally integrated provider/service, subject to provider terms allowing caching and redistribution. This central market-data service is a distinct delivery gate; it does not replace or bypass FinancialOperationEngine.

## 3. Cost-aware provider-independent boundary

- Fetch centrally; do not make one provider API request per user or per Lot.
- Use shared cache/data reuse across users only where provider licence permits storage and redistribution.
- Use controlled refresh/coalescing; opening the homepage should not fan out repeated provider calls for every user.
- Monitor quota, availability, latency, and operating cost.
- Keep provider-specific details behind an adapter/boundary so the provider can be replaced without changing Gold Domain or Ledger.
- V1 targets one provider; automatic multi-provider arbitration and advanced routing are deferred.
- Do not send user holdings, quantities, transactions, accounts, or private financial data to price providers.
- Provider credentials and secrets remain server-side/secure; never embed provider secrets in Flutter.
- Retain last qualified data during provider outages with explicit age/status; failure does not refresh the quote's market as-of time.

Provider selection must verify that terms permit the intended use: caching, redistribution to app users, historical retention, derived prices, and commercial/product valuation. This is a release gate, not a later legal detail.

## 4. Price key and scope

A price key identifies at least:
- Metal.
- Karat class or pure-metal unit basis.
- Market/market locality.
- Currency.
- Price basis (e.g. Local Dealer Buyback, Spot Bid, retail sell quote).

Price scope is either:
- Shared qualified price, sourced centrally under an approved provider licence.
- User-specific price, entered by one user for that user's own valuation context.

The two scopes never overwrite or contaminate each other.

## 5. PriceSnapshot and PriceObservation

Create a new immutable PriceSnapshot when a new qualified price value is accepted (or when an explicitly governed source/basis/key revision requires a distinct snapshot). Do not create daily duplicate snapshots solely because a scheduled check occurred.

Create a separate append-only PriceObservation for each fetch/verification attempt. It records the outcome and refers to the relevant snapshot where applicable.

| Observation outcome | New PriceSnapshot? | Advances freshness? |
|---|---:|---:|
| Changed + qualified | Yes | Yes, from source `asOf` |
| ConfirmedUnchanged + source `asOf` advanced | No; observation points to existing snapshot | Yes, from new `asOf` |
| SourceStale | No | No |
| Failed | No | No |
| Rejected by qualification | No | No |

A successful HTTP/request at a recent `fetchedAt` does not make an old source quote fresh.

Time meanings:
- `asOf`: time the price was valid in the market/provider's quote semantics; freshness basis.
- `fetchedAt`: time the central service retrieved/verified the provider response.
- `recordedAt`: time the local device persisted the evidence.

`fetchedAt` and `recordedAt` are audit metadata; neither can substitute for `asOf`.

## 6. Purpose-specific qualification

A price is not simply “good” or “bad” in absolute terms. Qualification is evaluated for a specific intended use.

- Local Dealer Buyback is the default candidate for Gold Net Worth valuation if it meets source, locality, time, currency, instrument, and quote-quality requirements.
- Spot/global wholesale references may be displayed as market information but are not automatically a realizable local resale value.
- Retail price at which a jeweller sells gold to customers is not automatically the amount the user can receive when selling.
- Actual user sale proceeds are recorded from the actual sale, never replaced by a fetched quote.
- Historical price series used for Estimated Metal Value at Acquisition must be source-qualified, licensed, and explicitly labeled estimated.

Price Qualification must retain the rule/version and intended use. The same provider may deliver distinct price bases, each with separate use eligibility.

## 7. Derived karat prices and weight basis

Gold valuation uses one coherent pair:

- Same-karat price per gram × NetGoldWeight for the same karat; or
- Pure 24K price per gram × FineGoldWeight.

Fineness = Karat / 24 (or an explicitly approved purity ratio for non-standard fineness). Do not multiply FineGoldWeight by a same-karat price; that double-counts purity.

A derived karat quote from 24K is permitted only under a declared derivation formula and only when the source price basis, market key, currency, and intended use remain equivalent. The derived quote must be labeled Derived and inherit freshness/qualification from its source; it cannot be presented as a direct observation.

## 8. User-specific manual price

A user-entered price is a User-Specific PriceSnapshot/Manual Valuation, not a change to the shared quote. It must record user scope, price basis, instrument/price key, currency, effective date/time, source/context (e.g. dealer offer), and acceptance.

A newer shared quote must not silently overwrite or delete the user's personal price. The app may notify the user that a newer shared quote exists and let the user keep, replace, or remove the personal valuation.

Personal values never enter Confirmed Net Worth. They are shown in the Personal view with per-Lot/source labeling. Permanent haircut/offset rules are deferred.

## 9. Quote Calendar and freshness parameters

Gold local pricing may not follow an official exchange session calendar. The expected quote calendar is therefore derived from the configured publication cadence of the selected provider and each quote key.

Freshness uses two bounds:
- Maximum missed expected quote cycles `N`.
- Absolute calendar-age cap `C` as a safety bound if the schedule is wrong or the source is silent.

Exact values are deferred until a provider is selected and observed publication cadence, outages, and market holidays are measured. The system must distinguish holidays/announced closure from missed quote cycles, and the cap prevents indefinite freshness extension.

## 10. Conditions and deferred decisions

Approved direction with conditions:
- Centralized automatic price retrieval in V1.
- Shared cache/data reuse only if licensed.
- One provider in V1.
- PriceSnapshot + PriceObservation separation.
- Purpose-specific qualification and scoped manual prices.

Deferred:
- Provider name and contract.
- Actual refresh cadence and N/C numeric values.
- Monthly cost cap and scale projections.
- Multi-provider arbitration.
- Permanent personal haircut/override.

## 11. Acceptance criteria

- [ ] No per-user/per-Lot provider request pattern.
- [ ] Provider licence explicitly permits intended caching/redistribution/history/derived use.
- [ ] Price scope and quote key prevent shared/personal contamination.
- [ ] Observation outcome semantics are implemented/tested.
- [ ] Freshness uses source `asOf` and quote calendar, not fetch/record time.
- [ ] Old provider quotes do not become fresh due to recent fetch.
- [ ] Manual personal price does not alter the shared feed or Confirmed Net Worth.
- [ ] Derived karat pricing preserves a valid price basis and source lineage.
