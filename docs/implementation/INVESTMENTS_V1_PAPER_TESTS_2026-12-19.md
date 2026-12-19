# Investments V1 — Paper test run against the approved package

**Status:** PAPER RUN (design check only). Per the matrix's completion rule, no scenario is marked PASS until executed against the accepted domain rules **and** the target storage/Unit-of-Work implementation. Labels used here: **CONSISTENT** (the approved design gives exactly the expected result), **UPDATED** (expected result rewritten to the approved design), **GAP** (the design does not decide the outcome; see §4), **DEFERRED** (depends on an open architecture item).
**Date:** 2026-12-19
**Against:** `INVESTMENTS_V1_OWNER_DECISION_PACKAGE_2026-12-18.md` Rev 2.5.1 (ab9392b) + `INVESTMENTS_V1_MARKET_DATA_PROVIDER_EVALUATION_2026-12-18.md`.
**Source matrix:** `13-GOLD-V1-PAPER-TEST-MATRIX.md` (2026-11-27, 40 scenarios, written for WAC; project files `decisions-originals/investments-2026-12-18/LibraryOriginals/`).
**Rules:** EGP unless stated; money exact decimal, rounded half-up to the minor unit only where a stored or shown amount is produced; weights in mg. Not code, not runtime evidence, closes no gate.

---

## 1. Summary

| Result | Old T01–T40 | New N01–N22 |
|---|---|---|
| CONSISTENT | 30 | 13 |
| UPDATED | 5 | — |
| GAP | 1 | 9 |
| DEFERRED | 4 | — |
| **Total** | **40** | **22** |

The 14 design gaps found (F1–F14) are in §4. None of them changes an approved decision. They fill in rules the package does not yet state. Four need an owner choice: F2, F7, F12 and F14.

---

## 2. Old matrix T01–T40

| # | Scenario | Result | Note against the approved design |
|---|---|---|---|
| T01 | Mixed deemed + actual lots, WAC sale | **UPDATED** | INV-9 Specific ID. Lot A (30 g, 60,000) and Lot B (10 g, 30,000) stay separate. Selling 10 g means the user picks the piece. Pick B → relieve 30,000, A untouched. Pick 10 g out of A → only possible if A is a multi-unit lot (F1): relieve 60,000 × 10/30 = 20,000; A left 20 g / 40,000. No 2,250/g average anywhere. |
| T02 | Same karat, different form | CONSISTENT | Lot-specific pools; never merged. |
| T03 | Serialized bar | CONSISTENT | Singleton lot, Specific ID (now the rule for all gold). |
| T04 | Jewelry singleton | CONSISTENT | INV-7. |
| T05 | Fractional vs whole-unit sale | **GAP → F1** | The package doesn't say in what units a lot can be partly sold. |
| T06 | Partial sale, component basis | CONSISTENT (with F1) | Components relieved in the same proportion as units; largest-remainder for the cents. |
| T07 | Final depletion | CONSISTENT | The last unit takes the exact remainder of every component; quantity and basis reach 0 together (INV-6 invariant). |
| T08 | Negative quantity/basis | CONSISTENT | Rejected before commit (INV-6, one UoW). |
| T09 | New purchase 100,000 | CONSISTENT | Dr Gold Control 100,000 / Cr cash 100,000; components kept (INV-10). Bridge: acquisition gap → Fees & Taxes sub-line. (A multi-piece invoice is a separate gap: N07 / F2.) |
| T10 | Old documented receipt | CONSISTENT | Genesis (account creation) = opening balance, method documented; existing account = Recognition (Cr `balance_reconciliation_equity`). No cash leg either way. |
| T11 | Declared, no document | CONSISTENT | Method declared (INV-13). |
| T12 | Deemed opening at buyback 4,000/g | CONSISTENT | 100 g × 4,000 = 400,000. "Buyback" now = dealer median (INV-17). Genesis Cr opening equity; Recognition Cr reconciliation equity. |
| T13 | Unknown date and cost | CONSISTENT | Deemed on the event date; nothing invented. |
| T14 | Year-only date, show estimated range | **UPDATED** | V1 keeps the year precision only. **No estimated range**: INV-13 says historical estimates need a licensed historical series, which V1 does not have. |
| T15 | Invoice found later | CONSISTENT | Annotation only; basis, Ledger and past cost assignments untouched. |
| T16 | Estimated value chosen as basis | **UPDATED** | Entered as **declared** with confidence "estimated" (INV-13: no fourth method). |
| T17 | Price changes | CONSISTENT (with F3) | New snapshot when the **median** changes. Each dealer quote = observation. |
| T18 | Same price, asOf advances | CONSISTENT (with F4) | ConfirmedUnchanged advances freshness (INV-22). The provider's per-quote **instant** must be used, not a date-only asOf (F4). |
| T19 | Fresh fetch, old quote | CONSISTENT | SourceStale; no freshness advance. |
| T20 | Request failed | CONSISTENT | Failed observation; Last known shown (INV-21). |
| T21 | Friday/holiday | CONSISTENT | Quote calendar from the 14-day measurement; closures aren't missed cycles. |
| T22 | Personal vs shared quote | CONSISTENT | INV-21 / INV-39. |
| T23 | Derived 21K from 24K | **UPDATED → F5** | Daleelak quotes 21K directly. Derivation is only for 22K/14K/half-quarter pound, and only if the licence allows it (P2). Factor = karat/24 (F5). |
| T24 | Fine weight × 21K price | CONSISTENT | Rejected. Value = net gold weight × the karat-class price. |
| T25 | Unvalued lot in Net Worth | CONSISTENT | 100,000 + 65,000 − 20,000 = **145,000**, Incomplete; Gold B listed apart; no basis fallback (INV-38/39). |
| T26 | Views and completeness | CONSISTENT | INV-39 coverage %. |
| T27 | Sale, fee withheld | CONSISTENT | Dr cash 59,500 + Dr fees 500 / Cr Gold 50,000 + Cr gain 10,000 = 60,000 both sides ✔. Bridge if sold below the valuation → **F7**. |
| T28 | Fee paid from another account | CONSISTENT | Dr cash A 60,000 + Dr fees 500 / Cr Gold 50,000 + Cr gain 10,000 + Cr cash B 500 = 60,500 both sides ✔. Multi-line journal (INV-16a). |
| T29 | Multi-lot sale, total only, estimated split | CONSISTENT | Split in proportion to each lot's median-buyback value; labelled Estimated; Ledger carries one realised line. |
| T30 | One lot has no reference price | CONSISTENT | No automatic split; the user enters it. |
| T31 | Actual split later, same total | CONSISTENT | New attribution version; no Ledger change. |
| T32 | Total proceeds wrong | DEFERRED | Shared correction architecture (open item 3). |
| T33 | Shared fee 500 | CONSISTENT | Largest remainder; sum = 500. |
| T34 | Correction after partial sale | DEFERRED | Wording updated "WAC" → Specific ID; still blocked on the correction architecture. |
| T35 | Correction after depletion | DEFERRED | Same. |
| T36 | Correction below sold quantity | DEFERRED | Same; reject meanwhile. |
| T37 | Book currency USD, gold EGP | **UPDATED** | Now decided: Ledger stays EGP; Net Worth converts with the pinned FX snapshot (INV-4c, INV-35..38). Final check waits for the multi-currency ADR. |
| T38 | Provider correction after export | CONSISTENT | Old valuation snapshots stay as known then (INV-40). |
| T39 | Offline restore | CONSISTENT | Same. |
| T40 | Provider switch | CONSISTENT | The aggregation rule (median, min 2 dealers) is part of the price rule version, so a switch keeps lineage. |

Each row has one primary label; notes that point to a gap (T09, T27) are counted under the new scenario that tests the gap (N07, N05).

---

## 3. New scenarios N01–N22

### Gold valuation with the median rule

**N01 — Median of four dealers, even count.** 24K buyback quotes (Daleelak feed, 2026-12-18 night): 6,588.50 / 6,590.65 / 6,591.98 / 6,608.20. Median = (6,590.65 + 6,591.98) / 2 = **6,591.315**. Expected: the snapshot keeps the exact value (one decimal more than the currency). Rounding happens only on each lot's value. 30 g bar (30,000 mg) → 30,000 × 6,591.315 / 1,000 = **197,739.45** (exact). → CONSISTENT with F6.

**N02 — Odd rounding case.** 21K lot 3,333 mg at a median of 5,767.755 → 19,223.927415 → **19,223.93** (half-up, per lot). → CONSISTENT with F6.

**N03 — Only one fresh dealer.** Three of four dealers have stale quotes. Expected: no Confirmed price; the lot shows Last known (Extended view only). → **GAP F3** (which quotes count).

**N04 — 22K/14K not in the feed.** Market check: Goldady 24K buyback 6,608.20 × 21/24 = 5,782.175 → the feed's 21K best buyback 5,782.18. Dealers derive by karat/24, not by assay purity (treating 24K as 999.9 would give 5,782.75, which does not match). Expected: 22K = 24K median × 22/24, 14K = × 14/24, labelled Derived, only if the licence allows it (P2). → **GAP F5**.

**N05 — Sold below the valuation.** Lot basis 50,000; valued at 61,000 (median); sold to one dealer for 60,000 gross, no fee. Ledger: Dr cash 60,000 / Cr Gold 50,000 + Cr gain 10,000 ✔. Net Worth −1,000. Bridge: the package doesn't say where the −1,000 goes, so it falls into Unexplained. → **GAP F7**. Selling to the best dealer above the median gives the opposite (+).

**N06 — Gift given at median.** Basis 50,000, median value 65,000. Ledger Dr Gifts given 50,000 / Cr Gold 50,000. Bridge Withdrawals −65,000 = Net Worth change ✔. → CONSISTENT.

**N07 — Multi-piece purchase, one invoice total.** Ring 21K 8 g + two 1 g 24K coins, invoice total 52,000 with no per-piece prices. Specific ID needs a basis per lot. → **GAP F2**.

### Certificates

**N08 — Purchase.** 100,000 EGP bank → certificate account (transfer). Whole-Book Net Worth 0 ✔; Investments scope New Contributions +100,000 ✔. → CONSISTENT.

**N09 — Monthly interest at Principal valuation.** 1,500 received into the bank, withholding unknown: Dr bank 1,500 / Cr interest income 1,500 (gross = net). Whole-Book: Investment Income +1,500 ✔. **Investments scope:** start = end = 100,000 but Income +1,500 → Unexplained −1,500, because the package's Investments Withdrawals don't list income paid out to a non-investment account. → **GAP F8**.

**N10 — Contractual Value mid-month.** 100,000 at 18 %, 15 days since the last payout. Actual/365 → 739.73; Actual/360 → 750.00. The package doesn't say which. → **GAP F9**.

**N11 — Receipt vs accrual.** Same certificate, contractual-valued, 30 days: accrued 1,479.45 (Actual/365), bank pays 1,500.00 (rate/12). On receipt, cash +1,500 and accrual −1,479.45, so Net Worth +20.55. The package says receipt adds nothing, so +20.55 lands in Unexplained. → **GAP F10**.

**N12 — Upfront-interest certificate.** 100,000, 3 years, 30,000 upfront into the bank: Dr bank 30,000 / Cr interest income 30,000. Contractual Value = "principal + accrued since the last payout". If accrual restarts after the upfront payout, the value would include interest already received → double count. → resolved by **F11**.

**N13 — Breaking an upfront certificate.** After 1 year the bank pays 82,000 (18,000 clawback). Gross < principal → Dr cash 82,000 + Dr Early break penalty 18,000 / Cr certificate 100,000 ✔ (100,000 both sides). Bridge Fees & Taxes −18,000; earlier income +30,000 stays. → CONSISTENT (INV-24/31).

**N14 — Break with tax (package example).** Dr cash 108,000 + Dr tax 2,000 / Cr certificate 100,000 + Cr interest 10,000 = 110,000 ✔. → CONSISTENT.

**N15 — Renewal principal + interest.** Old 100,000 + interest 1,500 → new contract account: Dr new certificate 101,500 / Cr old certificate 100,000 + Cr interest income 1,500 ✔; old account closes; `renewed_from` set. → CONSISTENT (INV-2/32).

**N16 — Matured, not collected, on the zakat date.** Principal 100,000, final interest due 1,500 unpaid. Zakat claim = 101,500, replacing the certificate position (counted once). Q187 = matured-uncollected, not available cash. → CONSISTENT (INV-30/47).

### FX

**N17 — Completed conversion vs valuation.** USD 100 → EGP 5,000; CBE mid that day 49.80. Before 4,980, after 5,000 → Net Worth +20 = Bridge FX Differences +20 ✔. → CONSISTENT (INV-34/36).

**N18 — One-sided then partial refund.** USD 100 left; refund 95: Dr USD cash 95 + Dr FX failed-transfer loss 5 / Cr `fx_in_transit:USD` 100 ✔. → CONSISTENT.

**N19 — Saturday Net Worth.** The last CBE rate was published Thursday. Under "≤ 24 h of bank days" the reading is unclear. With P5 of the provider evaluation (fresh until the next scheduled publication) → Confirmed. → CONSISTENT **once P5 is adopted**.

### Bridge (whole Book, one month)

**N20 — Full period.** Start: cash 200,000 + gold 100,000 (basis 90,000) = 300,000. Flows: salary +30,000; expenses −20,000; new gold bought 50,000 (buyback that day 47,000). End: cash 160,000; old gold 110,000; new gold 48,000 → **318,000** (+18,000). Bridge: Contributions +30,000; Withdrawals −20,000; Fees & Taxes (acquisition gap) −3,000; Market Gains +10,000 (old) +1,000 (new, 48,000 vs 47,000) = +11,000. Sum = +18,000 ✔; Unexplained 0. → CONSISTENT.

### Zakat

**N21 — Above nisab.** Zakat date; 24K median 6,591.315. Cash 50,000; bank 250,000; active certificate principal 100,000 (accrual excluded); 30 g 24K bars = 197,739.45; receivable expected to be repaid 10,000; personal-wear jewelry excluded; card statement due before the date 5,000 (later installments not deducted, INV-49). Total = 607,739.45 − 5,000 = **602,739.45**. Nisab = 85 × 6,591.315 = 560,261.775 → above. Zakat = 2.5 % = 15,068.48625 → **15,068.49**. → CONSISTENT. With bank 80,000 instead → 432,739.45, below nisab, nothing due ✔.

**N22 — No fresh gold price on the zakat date.** The relay was down for 4 days. The package doesn't say what price the calculation uses. → **GAP F14**.

---

## 4. Design gaps found

| ID | Gap | Proposed rule | Needs |
|---|---|---|---|
| **F1** | Partial sale of a lot | A lot can be partly disposed only in **whole units** of a multi-unit lot (a batch of identical bars/coins). Basis relieved = remaining basis × units sold / units remaining, per component, largest remainder for cents; the last unit takes the exact remainder. Single bars and jewelry: whole only. Cutting a bar/piece = exchange (INV-12). | Package rev |
| **F2** | One invoice for several pieces | Each piece is its own lot and needs its own basis. Use per-piece invoice amounts when given (Egyptian invoices usually list weight and price per piece). If only a total: allocate in proportion to each piece's buyback value that day (fallback: net gold weight × karat/24), largest remainder, labelled "allocated" in evidence; the user can edit before confirming. | **Owner choice** |
| **F3** | Which dealer quotes form the median | Only quotes that are themselves fresh (INV-20 N/C) at evaluation time; at least 2, else Last known. Snapshot time = the newest quote instant used; each quote's own time kept. | Package rev |
| **F4** | Date-only `asOf` | Freshness uses the provider's per-quote **instant** (Daleelak `observedAt`); a date-only `asOf` can't support a 12-hour cap. | Package rev |
| **F5** | Derived karats | Price for a missing karat = 24K median × karat/24, exact ratio, labelled Derived, source and formula kept. Verified on the feed: 6,608.20 × 21/24 = 5,782.175 ≈ quoted 5,782.18. Only if the licence allows it (P2). | Package rev + licence |
| **F6** | Even-count median rounding | Median kept exact (one extra decimal); only each lot's value is rounded half-up. Totals = sum of rounded lot values. | Package rev |
| **F7** | Sale price ≠ valuation | Difference between actual gross proceeds and the lot's median value at the sale moment → **Market Gains/Losses** (the sale is market evidence). Fees stay in Fees & Taxes. | **Owner choice** (alternative: its own sub-line "disposal price vs median" under Market Gains) |
| **F8** | Investments-scope Bridge, income paid out | Investments Withdrawals also include investment income paid directly into non-investment accounts (and the accrual reset on receipt). | Package rev |
| **F9** | Day count | Day-count basis (Actual/365, Actual/360, or "rate ÷ payouts per year") becomes a terms field. If unknown → Contractual Value "not verifiable" (falls back to Principal, INV-39). | Package rev + §10 column |
| **F10** | Receipt ≠ accrual | The difference between the actual receipt and the accrued amount at receipt → Investment Income (true-up), so Unexplained stays 0. | Package rev |
| **F11** | Upfront certificates | Contractual Value for upfront payout = Principal; accrual is always 0 (interest already received). | Package rev |
| **F12** | Pledged certificate and zakat | INV-47 doesn't say whether a pledged (collateral) certificate counts. Proposal: counted by default and shown as a method choice the user can change, like INV-48. | **Owner choice** (method, not fatwa) |
| **F13** | FX "24 h of bank days" | Adopt P5 of the provider evaluation: the latest CBE business-day rate is fresh until the next scheduled publication. | Package rev |
| **F14** | Zakat on a day without a fresh gold price | Use the latest Confirmed snapshot at or before the zakat date if it is within the Last-known window (72 h), showing its date; otherwise the user enters a personal price with confirmation, saved in the frozen snapshot. Never a silent zero or Book Basis. | **Owner choice** |

**Note (2026-12-19, later):** ChatGPT reviewed this run and adjusted F1 (no cutting in V1 instead of "exchange"), F2 (coordination with F1 batches), F3 (freshness = oldest quote time used), F5 (per-dealer derivation, conditional on licence), F7 (measured against the median, never Book Basis), F12 (no automatic loan deduction) and F14 (wording; manual price never leaks). The authoritative wording is in the package **Rev 2.6**; the table above keeps the first-run proposals.

## 5. Next

1. Owner choices F2, F7, F12, F14.
2. Then one package revision (Rev 2.6) carrying F1–F14 + P5, and the §10 additions (F9 day-count column; F3/F5 fields on price snapshots: rule version, derived_from).
3. ChatGPT review of this run and Rev 2.6.
4. Then the ADR crosswalk (step 2 of the agreed order).

---

## 6. Closure re-test against Rev 2.6a (2026-12-19)

ChatGPT's review of Rev 2.6 asked for a re-test of the changed rules. Same labels; still a paper run only.

| # | Re-test against Rev 2.6a | Result |
|---|---|---|
| T05 | Fractional sale only in whole units of a batch; one bar can't be part-sold; cutting not supported in V1 | CONSISTENT |
| T06 | Each component relieved in proportion to units, largest remainder | CONSISTENT |
| T07 | Batch basis 11,555.01 / 2 units: first unit sold relieves 5,777.50, the last relieves the exact remainder 5,777.51 | CONSISTENT |
| T17 | New snapshot when the cohort median changes; inputs referenced | CONSISTENT |
| T18 | Unchanged median with newer quote times advances freshness | CONSISTENT |
| T19 | Stale quote leaves the cohort; fewer than 2 left → Last known | CONSISTENT |
| T23 | 21K is quoted directly; derivation only for nominal-karat fineness and only with licence | CONSISTENT (conditional) |
| N01 | Inputs have 2 decimals → median scale 3: 6,591.315. Daleelak gives one `observedAt` per asset (not per dealer), so all 4 quotes share it; cohort satisfied. Evidence note: per-dealer times are not available from this source. | CONSISTENT |
| N02 | 19,223.93 per lot | CONSISTENT |
| N03 | One fresh dealer → Last known | CONSISTENT |
| N04 | Each dealer's 22K = its 24K × 22/24, then median; labelled Derived; conditional | CONSISTENT (conditional) |
| N05 | Median 61,000 existed → sub-line "Disposal price vs market median" −1,000; Ledger gain 10,000 is a separate measure | CONSISTENT |
| N07 | See N07a below | CONSISTENT |
| N09 | Principal basis: whole-Book Income +1,500; Investments scope Income +1,500 and Withdrawals −1,500 (F8) | CONSISTENT |
| N10 | Stored basis decides: per-period → 1,500 × 15/30 = 750.00; Actual/365 → 739.73; unknown → not verifiable | CONSISTENT |
| N11 | Contractual, withholding unknown: accrued 1,479.45, receipt 1,500 → true-up +20.55. **Principal:** Income +1,500 on receipt (the Rev 2.6 conflict is gone) | CONSISTENT |
| N12 | Upfront: Contractual Value = Principal, accrual 0 | CONSISTENT |
| N16 | Matured claim 101,500 counted once | CONSISTENT |
| N19 | Thursday 14:00 CBE rate is fresh until Sunday 14:00 | CONSISTENT |
| N22 | Latest qualified shared price ≤ zakat date; Last known within 72 h → user confirms; older → manual, frozen with value, karat, unit, confirmation time | CONSISTENT |

### New cases

**N07a — Allocation with components.** Invoice 52,000 = metal 48,000 + making 3,000 + stamp 1,000; ring 21K 8 g (one lot) + two identical 1 g 24K coins (one batch). Reference weights: ring 8 × 5,767.75 = 46,142.00; coins 2 × 6,591.315 = 13,182.63. Per component, largest remainder: metal 37,333.84 / 10,666.16; making 2,333.36 / 666.64; stamp 777.79 / 222.21. Ring 40,444.99 + coins 11,555.01 = 52,000.00 ✔; each component sums ✔. Marked allocated (estimated). → CONSISTENT.

**N23 — Identical bars, different prices on one invoice.** Two 10 g 24K bars at 65,000 and 66,000. They are **two singleton lots**, not one batch (no averaging to 65,500). If both were 65,500, they would form one batch of 2 units, basis 131,000. → CONSISTENT.

**N24 — Known withholding, both bases.** 100,000 at 18 %, Actual/365, 30 days; withholding known at 20 % (illustrative). Accrued gross 1,479.45, accrued withholding 295.89. Receipt: gross 1,500.00, withholding 300.00, net 1,200.00.
- Contractual: before receipt the value includes +1,183.56 (Income +1,479.45, Fees & Taxes −295.89). At receipt: income true-up +20.55, tax true-up −4.11; cash +1,200.00 and accrual −1,183.56 → Net Worth +16.44 = 20.55 − 4.11 ✔.
- Principal: at receipt Income +1,500.00, Fees & Taxes −300.00 → Net Worth +1,200.00 ✔.
→ CONSISTENT.

**N25 — Sale with no qualified median.** The relay was down 4 days; the lot (basis 50,000) is Last known only; sold for 60,000. Ledger: Dr cash 60,000 / Cr Gold 50,000 + Cr gain 10,000 ✔. The Bridge sub-line is unavailable; the lot was already outside the Confirmed set, so +60,000 cash entering the valued set is disclosed below the Bridge as a coverage change, reason "no qualified median at sale"; Unexplained not used. The disposal leg stores the no-qualified-benchmark marker. → CONSISTENT.

**Result:** 20 re-tests + 4 new cases, all CONSISTENT against Rev 2.6a (T23, N04 conditional on licence). Still design-only: no runtime evidence, no gate closed.
