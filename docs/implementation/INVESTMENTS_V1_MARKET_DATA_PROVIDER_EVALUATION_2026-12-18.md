# Investments V1 — Gold price and FX rate provider evaluation

**Status:** PROPOSED (design only; no code, no provider activated)
**Date:** 2026-12-18
**Scope:** INV-17, INV-18, INV-19, INV-20, INV-36, INV-37 of `INVESTMENTS_V1_OWNER_DECISION_PACKAGE_2026-12-18.md` (Rev 2.5, owner-approved at design level).
**Inputs:** ChatGPT provider research pasted by the owner 2026-12-18 21:17 Cairo; Gold Decision Register (C01–C03, D05–D06, R04, R07); Gold Paper Test Matrix (T17–T23, T38–T40); Investment Review Pack §6.2 (Market Data Readiness Gate); Tech decisions 12-10 (Daleelak "selected"); Scope Addendum 12-17 Rev 1 (Daleelak only an earlier candidate; live price = launch blocker).

## 1. What was checked directly (not taken from the summary)

The public Daleelak feed `https://getdaleelak.com/api/v1/feed.json` and its terms page were read on 2026-12-18 (~23:00 Cairo).

| Point | Finding |
|---|---|
| Nature | **Aggregator**, not a dealer. Each asset has a `sellers` array (24K: BTC, Gold Net Trading, Goldady, iSagha) plus a "best" seller per direction. |
| Gold assets seen | `GOLD24K-EGP`, `GOLD21K-EGP`, `GOLD18K-EGP`, `GOLDPOUND-EGP` (+ `SILVER999-EGP`). **22K and 14K not seen** (the feed was only partly readable; must be confirmed). Half/quarter pound not seen. |
| Direction labels | `directions.buy` best (21K: iSagha 5,815) is **higher** than `directions.sell` best (21K: Goldady 5,782.18). So `directions` are from the **user's** side (buy = what the user pays), while the `sellers[].buy` column is the **dealer's** buy (what the user receives). ChatGPT's "buy = dealer pays you" holds only for the sellers array. Must be confirmed in writing before any mapping is coded. |
| Timestamps | `generatedAt` (feed), `observedAt` (per asset, instant), `asOf` (per asset, **date only**). Last observation seen: 22:57 Cairo, so quotes move late in the evening. |
| Licence (`_license` in feed) | "Free to use, including commercially." Visible link to Daleelak near the prices. "Do not resell the data or serve it as your own API." |
| Terms page | Rates indicative, may be delayed or inaccurate; no warranty of accuracy/availability; terms may change without notice; automated access must use the API and its rate limits. **Nothing** on storing history, caching, relaying or deriving prices. |
| FX | The feed also has USD, EUR, GBP, SAR, AED, KWD and others against EGP. |

Not verified by me (ChatGPT-reported): Daleelak rate limits (~1,000/day per IP, 240/min), ETag, `/readyz`, 30-day free history, the 27 Nov 2026 changelog; CBE publication time (once per business day ~14:00 Cairo, none Fri/Sat/holidays) and CBE usage rights; all other providers' facts.

## 2. Evaluation against the Readiness Gate (Review Pack §6.2)

| Provider | Local EGP buyback by karat | Licence for Wafferly's use | Cost | Verdict |
|---|---|---|---|---|
| **Daleelak** | Yes (24/21/18/pound; 22/14 open) | Commercial use allowed; relay and history **unclear** | Free | **Primary candidate**, conditional on §4 answers |
| iSagha | Yes (own dealer prices) | No API, no licence yet | Unknown | **Fallback**: ask for a data agreement |
| eDahab / GoldGram / Dahabak | Partly | No public API | Unknown | Reserve |
| GoldPriceZ | Mixed | Commercial use needs a licence | Unknown | Excluded for now |
| Metals-API / GoldAPI.io | Spot only | Paid | Over 2,000 EGP cap or spot only | Excluded as Net Worth source (spot reference at most) |
| **CBE** (FX) | n/a | Attribution allowed; relay/storage unclear | Free | **FX valuation source** (INV-36), rights check open |

No provider has passed the gate yet: licence questions open, no cadence measurement, paper tests not run.

## 3. Design points this raises

**P1 — Which buyback number feeds Net Worth (INV-17).** The feed offers a "best" (highest dealer buyback) and the individual dealers' quotes. "Best" is the most optimistic quote and overstates what a typical holder gets. **Recommendation:** Confirmed value = **median of the dealers' buyback quotes** for that karat at the same observation, with at least 2 dealers; with fewer, the price is "Last known". Every dealer quote is stored as a PriceObservation so the figure can always be explained. **OWNER DECISION 2026-12-18 (card): median of dealers.**

**P2 — Karats the feed lacks (22K, 14K, half/quarter pound).** Recommendation: derive from the 24K buyback median by fineness (and coins from the per-gram price by unit weight and purity), labelled **Derived** with formula and source kept (Paper Test T22 pattern), only if Daleelak confirms derivation is allowed. Otherwise those lots show as Unvalued or Personal price.

**P3 — Relay vs "serve it as your own API".** The approved design (INV-18, register G18/R04) is one central Supabase relay that serves only Wafferly apps, authenticated, never public, with Daleelak's link shown in the app. That must be confirmed in writing. If Daleelak refuses, the fallback (each app fetching the public feed itself) would change an approved direction and goes back to the owner then, not now.

**P4 — History.** Wafferly keeps immutable price snapshots forever (valuation history, Bridge, zakat). Needs written permission.

**P5 — FX calendar (INV-37).** If CBE publishes once per Egyptian business day, "fresh ≤ 24 h of bank days" becomes: **the latest CBE business-day rate is fresh until the next scheduled publication**; Thursday's rate stays Confirmed over Friday/Saturday and announced holidays; a missed scheduled publication makes it "Last known". Mid = (buy + sell) / 2 kept as an exact decimal, rounded only for display. Daleelak's FX quotes = information only, never the valuation rate.

## 4. Questions to send to Daleelak (owner sends; draft only)

1. May Wafferly fetch the feed from one private server and pass it to Wafferly's own apps only (authenticated, not public, not resold), with a visible Daleelak link next to every price?
2. May Wafferly store the prices it fetched indefinitely, for each user's valuation history?
3. May Wafferly derive 22K, 14K and half/quarter pound values from your 24K/21K quotes, labelled as derived? Or do you plan to add them?
4. Please confirm what `directions.buy` / `directions.sell` and `sellers[].buy` / `sellers[].sell` mean from the customer's side.
5. How often are dealer quotes updated, at what hours, and on Fridays/holidays?
6. Is there advance notice of feed or licence changes, and is a written commercial agreement possible?

## 5. Cadence measurement (sets INV-20 N and C)

14 days of polling every 10 minutes (respecting ETag and limits), logging per asset: `observedAt`, `asOf`, dealer count, each dealer's buy/sell. Output: update times per hour and weekday, longest gap, holiday behaviour, spread, how often dealers drop out. Needs a host that runs for 2 weeks: the Supabase project (first production use, owner OK needed per INV-18) or the owner's PC. Not this cloud container (Daleelak's host is not on its network allowlist and the container is short-lived). Same run can log CBE publication times.

## 6. Proposed package changes after owner approval (Rev 2.6)

- INV-17: Confirmed buyback = median of dealers (P1, owner-decided 2026-12-18), with the min-2 rule. Recorded in the package.
- INV-19: Daleelak = primary candidate, conditional on §4 answers 1, 2, 4; iSagha = fallback inquiry.
- INV-20: values stay provisional until §5 is done.
- INV-37: CBE business-day calendar rule (P5).
- §10 schema: `market_price_snapshots` key adds aggregation rule (median) and `derived_from`; observations keep source dealer id.
