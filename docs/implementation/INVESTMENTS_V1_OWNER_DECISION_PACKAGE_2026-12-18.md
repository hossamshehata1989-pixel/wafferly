# Wafferly — Investments V1 Owner Decision Package (Gold + Certificates/Deposits)

**Rev 2.6 (2026-12-19) — PROPOSED amendments on top of the approved Rev 2.5.1:** gaps F1–F14 from the paper test run (`INVESTMENTS_V1_PAPER_TESTS_2026-12-19.md`) with ChatGPT's review adjustments (F1 no cutting in V1, F3 oldest quote time, F5 per-dealer derivation and conditional, F7 vs median not basis, F12 no automatic loan deduction, F14 wording and no shared-price leak). Owner choices F2, F7, F12, F14 **approved by the owner 2026-12-19 22:53 Cairo** (ChatGPT's adjusted wording). Rev 2.6 as a whole awaits ChatGPT's review. Approved Rev 2.5.1 decisions are unchanged.

**Date:** 2026-12-18 · **Rev:** 2.5 · **Status:** OWNER-APPROVED AT DESIGN LEVEL (Hossam, 2026-12-18 22:47 Cairo, after ChatGPT verification of Rev 2.4a). Design only. No schema, DDL, migration or Dart change is authorised by this document.

**Prepared for:** Hossam (owner). **Next consumer after approval:** the Hive → Drift migration thread, as schema requirements for the next baseline change (§10).

**Rev 2 (2026-12-18):** targeted amendment after ChatGPT independent review of Rev 1 (5419b3b), verdict "return for targeted revision". Applied: Q185–Q188 reconciliation (Q187 added), Bridge double-count fix, FX clearing contract, early-break completion, Q188 zero Reported Value, FX freshness/Net Worth, Egyptian gold/certificate cases, rate-schedule shapes. INV-23 owner question removed (settled). No change to frozen scope, Option C, Bridge names or Review 04. See §11 change log.

**Rev 2.1 (2026-12-18):** ChatGPT verification of Rev 2 (ba58ba6): "substantially ready, small Rev 2.1". Fixed INV-31 gross vs net, INV-47 zakat double count, INV-34 partial execution / cardinality / technical equity / rate precision, Bridge category 1 wording; added certificate valuation-basis history, gold disposal transaction-shape note, INV-39 zero-value scope, INV-9 hybrid option.

---

## 0. Sources and what is already decided

Read directly (not from summaries):

| Source | Where | Status inside the file |
|---|---|---|
| Investments Domain V4 | `docs/domains/investments.md` @ main 31712e6 | APPROVED |
| Gold V1 draft pack 00–25 | `docs/implementation/gold_v1_adr_draft_pack/` @ feature/gold-v1-adr 37cdd51 | Drafts 01–09 Proposed; Review 04 register = owner-approved directions |
| Gold Recognition decision (alt. B) | pack file 19 | Owner-approved 2026-11-28 |
| Schema Coverage Review, Owner V1 Scope Addendum Rev 1 | project files `decisions-originals/investments-2026-12-18/` | Review; §5.4 scope = owner decision 2026-12-17 |
| Technical Decisions 2026-12-10 | same folder | Owner record (Daleelak line superseded 12-17) |
| Investment Domain Claude Review Pack (AR), Q1–Q110 | same folder | Approved product decisions per its §7 |
| V1/V2 Scope Review 2026-12-04 | same folder (docx) | Review (CONDITIONAL GO) |
| Product Scope Baseline V1/V2 AR v1.0 (2026-12-04, consolidated through Q190) | project files `decisions-originals/investments-2026-12-18/` (uploaded by owner 2026-12-18) | "Approved at product-scope level"; §9 closes Q181–Q190 |
| Phase 3 initial baseline | `schema_v4_phase3_initial_baseline.drift` + `wafferly_database.dart` @ phase3/uow-gates-20261217 | Current Drift baseline (Option C) |

**Already decided — not reopened here (fixed constraints):**

- V1 investment scope = **Gold** and **Certificates/Deposits** only; Stocks, ETFs, Funds, Bonds/T-bills, Silver, REITs, real estate deferred (addendum §5.4, owner 2026-12-17).
- **Gold live price is a launch blocker** (owner 2026-12-17). Gold does not ship without a qualified live price. Manual personal valuation exists only inside the Personal view; it is not a route around the gate. Daleelak is a former candidate only.
- Basic FX, Net Worth single figure, Zakat/Hawl/Hijri = launch blockers. Net Worth Bridge = V1-if-ready, designed now. The 8 Bridge names are fixed.
- **Option C (hybrid), owner 2026-12-17.** Account types and operation namespaces are catalog rows; `transaction_type` stays a small fixed list of money-movement shapes. Nothing below adds a `transaction_type`.
- Gold Review 04 owner-approved directions: Position Register ≠ GL; immutable lots + append-only movements; no mark-to-market in Ledger; Book Basis ≠ Market Value and never a fallback; Recognition alt. B (`Dr Gold Control / Cr balance_reconciliation_equity`), no backdating; generic reconciliation excluded from Gold.
- Core rule (owner 2026-12-18): books always match financial reality; every balance change has a reason. Opening balance only at account creation (D4).
- Product Scope Baseline v1.0 §9 decisions (verified against the original):
  - **Q185** — a certificate is not closed before actual receipt; "matured – awaiting settlement" is its own state; automatic renewal is V2.
  - **Q186** — Contractual Value is calculated when verifiable under the contract; including it in Net Worth is the user's choice; labelled "Contractual Value", never presented as a guaranteed sale price.
  - **Q187** — available cash, restricted cash, matured-but-uncollected and expected amounts are kept apart; expected money is never shown as available cash.
  - **Q188** — a Reported Value of 0 needs explicit confirmation and a reason; cost, dates and history are kept; zero never deletes the asset.
- Baseline §5.1 says automatic gold price fetching is a conditional V1 goal with manual entry as a valid fallback; the owner's 2026-12-17 decision (live price = launch blocker) supersedes that line.
- Currencies seeded today: EGP, USD, EUR, SAR, AED (input enabled), KWD (disabled) — matches Q29.

---

## 1. Account types (Option C catalog)

| ID | Decision | Recommendation |
|---|---|---|
| **INV-1** | Investment type codes in V1 | Keep **`gold`** and **`certificates`**. **Remove `stocks` and `investment`** (deferred classes, no rules; re-add by approved migration when designed). Pre-Launch Reset: no data depends on them. |
| **INV-2** | One `certificates` account = | **One Account per certificate/deposit contract.** Ledger balance = outstanding principal. Closes only after actual receipt (Q185). UI groups by bank/currency. Kind (certificate / time deposit) is a terms field. |
| **INV-3** | One `gold` account = | **A gold portfolio** holding many lots. Several gold accounts per Book allowed. Physical place is custody, not an account. |
| **INV-4** | Gold account currency | **EGP only in V1.** Compatibility with the multi-currency posting contract, checked against the current baseline: an Account's currency is independent of the Book base currency (accounts carry their own `currency_code`; ledger accounts are (Book, currency)-scoped; a transaction's accounts must share its currency). So an EGP gold account and its EGP Gold Control can exist in any Book. Consequences: (a) a gold purchase must be funded from an **EGP** account; paying from a USD account = an FX conversion (INV-34) first, then the purchase; (b) sale proceeds land in an EGP account; (c) in a Book whose base currency is not EGP, gold is converted for Net Worth through FX snapshots (INV-35..38). This must be re-checked when the multi-currency ADR is finalised; INV-34 does not by itself settle that ADR. |
| **INV-5** | Certificate currency | Any enabled currency. Account currency = contract currency. |

---

## 2. Gold — Position Register

Adopt Gold Drafts 01, 02, 03, 05 (Review 04 revised) and 09 (revised) as the V1 design, with the points below.

| ID | Decision | Recommendation |
|---|---|---|
| **INV-6** | Accept the drafts' model | Instruments → Pools (fixed at lot creation) → immutable Lots → append-only Lot Movements → immutable Disposal Cost Assignments. Invariant **Gold Control balance = Σ remaining lot Book Basis**, checked after every operation. **Rev 2.6 (F1, N/T05):** a lot is either a **singleton** (one piece: jewelry, one bar, one coin) or a **batch of identical units** (same instrument, same unit weight, bought in the same operation). Partial disposal only in **whole units** of a batch: each basis component relieved × units sold / units remaining, largest remainder for minor units; the last unit takes the exact remainder. No per-unit cost is stored inside a batch; the batch keeps total components and unit count. **Cutting or remelting a piece without a dealer is not supported in V1** (a non-financial physical transformation that keeps total weight and cost is a later candidate). Exchange (INV-12) stays only for a real transaction with a dealer. |
| **INV-7** | Gold forms and karats | Bars, coins, jewelry. **Karat is an extensible instrument attribute**, V1 list: 24, 22, 21, 18, **14**; any other fineness via an approved instrument definition. **Egyptian gold pound — full, half, quarter** — are three distinct coin instruments (own unit weight and purity), never pooled with each other or with other coins. Jewelry = singleton lot. |
| **INV-8** | Quantity and purity units | Weight: integer **milligrams**. Fineness: integer **parts per 10,000** everywhere (e.g. 21K = 8750, 18K = 7500, 24K by the instrument's stated purity). Jewelry keeps gross weight, stone/non-gold weight and net gold weight separately. Coins keep unit count + unit weight. |
| **INV-9** | Costing — **owner decision (source conflict)** | Two separate facts: **(A) physical identity** — which piece/lot left — is **mandatory on every disposal** (Product Scope Baseline v1.0 §5.1, 2026-12-04: the user identifies the actual piece/lot sold; no fabricated sale method). **(B) cost relieved** — Gold Draft 03 (2026-11-27, Proposed) says WAC for homogeneous pools. Options: **1. Specific ID everywhere** — the chosen lot's own basis is relieved (proportional within one purchase batch of identical coins/bars). **2. WAC + physical identity** — piece recorded, cost = pool average. **3. Hybrid by instrument** — Specific ID for jewelry and individually identified bars; WAC only for explicitly homogeneous pools (e.g. identical coins across batches), with the physical piece always recorded and WAC disclosed to the user (ChatGPT's recommendation). **OWNER DECISION 2026-12-18: option 1 — Specific ID everywhere.** The chosen lot's own basis is relieved (proportional within one purchase batch). Pools remain in the model but every V1 pool is lot-specific; WAC not used in V1. No FIFO. |
| **INV-10** | Purchase cost | Invoice total = Book Basis; components kept where known (metal value, making charge/مصنعية, stamp/دمغة, tax). Capitalised once. A purchase may be **funded from more than one account** (split payment) through the multi-line journal already required by the debt schema. Receipt reference optional. **Rev 2.6 (F2, N07)** *(OWNER DECISION 2026-12-19 22:53 Cairo, ChatGPT wording.)* One invoice for several lots: (1) per-lot invoice amounts used when the invoice gives them; (2) else the total is allocated in proportion to each lot's reference buyback value (dealer median) on the operation day; (3) if no reference value exists, by net gold weight × karat/24; exact decimal + largest remainder so lot bases sum exactly to the invoice total. The user can edit the split before confirming. Allocated bases are marked **allocated (estimated)**, never shown as invoice prices. Allocation is per lot; identical units in one batch share the batch basis (F1). |
| **INV-11** | Custody | Location per lot; moves append-only, non-financial, outside the Engine. |

### 2.1 Gold operations (each = one Engine operation, one Unit of Work)

| Operation | Ledger effect (EGP) | Register effect | Bridge (whole-Book) |
|---|---|---|---|
| **Genesis with existing gold** | Opening balance: Dr Gold Control / Cr opening equity, accepted basis | Lots in same txn. No gold → `zero_confirmed` opening (Step 4b; closes R04-05) | Opening Recognition, at market value on the day |
| **Purchase** | Dr Gold Control (invoice total) / Cr funding account(s) | New lot | Internal; acquisition gap (paid − buyback value) → Fees & Taxes |
| **Position Recognition** | Dr Gold Control / Cr `balance_reconciliation_equity` (alt. B) | Lots with provenance; event dated now | Opening Recognition |
| **Sale** (one or more pieces) | Dr cash (gross proceeds − withheld fees/deductions) + Dr selling fees & dealer deductions / Cr Gold Control (basis relieved) / Cr realised gain or Dr realised loss | Disposal legs + cost assignments; proceeds attribution (actual or Estimated) | Internal; fees/deductions → Fees & Taxes |
| **Exchange at jeweller (تبديل)** | One operation: sale legs of old pieces at **gross exchange value** (Cr Gold Control basis relieved, realised gain/loss, dealer deductions as fees) + purchase of new piece at **full invoice value** (Dr Gold Control, components) + **net cash** paid or received against the funding account. All lines reconcile in one journal | Old lots consumed (with gross weight, stone weight, net gold weight, actual exchange value, deductions); new lot created | Internal; deductions + acquisition gap → Fees & Taxes |
| **Gift received** | Dr Gold Control / Cr income "Gifts received (non-cash)" at user-confirmed buyback value on the day, with price evidence | New lot, basis method = deemed | **New Contributions** (in-kind). Never Investment Income |
| **Gift given** | Dr expense "Gifts given" / Cr Gold Control (remaining basis) | Lot consumed | **Withdrawals, at the market value removed** (not the basis) |
| **Lost** / **Stolen** (separate reasons) | Dr expense "Gold loss" / Cr Gold Control (remaining basis); reason + date required | Lot consumed | Withdrawals at market value removed. A later insurance recovery = a separate real income operation |

| ID | Decision | Recommendation |
|---|---|---|
| **INV-12** | Add exchange, gift received, gift given, lost, stolen | **Yes**, as above. Without them the user must fake cash sales/purchases or let gold vanish, which breaks the core rule. |
| **INV-13** | Book Basis when original cost is unknown (Genesis / Recognition / gift received) | Methods: **documented**, **declared**, **deemed** (net gold weight × buyback price **on the Genesis or Recognition event date**; default suggestion, never silent). **Owner choice:** is "user-approved estimated historical basis" (Draft 04 §4D) a fourth method? **Recommendation: no separate method in V1.** A user who wants to use their own estimate enters it as *declared* with confidence = "estimated"; an estimate computed from a historical price series stays an annotation (it needs a licensed historical series, which V1 does not have). Either way the lot keeps method, evidence and confidence and is never relabelled as documented cost. |
| **INV-14** | Zero Book Basis | **Rejected** for gold onboarding/recognition (a zero basis would show the whole value as a fake gain). Separate from INV-39 (Q188 zero *Reported Value*). |
| **INV-15** | Generic balance reconciliation on gold accounts | **Blocked** (G04-06). More gold found → Recognition; less gold → Lost/Stolen/Gift given. Each has a reason. |
| **INV-16** | Gain/loss and fee lines | Use the existing system chart accounts `income` / `expense` (seeded in the baseline) with system categories: Realised gold gain, Realised gold loss, Investment selling fees & dealer deductions, Gifts received (non-cash), Gifts given, Gold loss. The realised gain/loss line is the journal's balancing line, **not a cash movement**; income reports label it non-cash. No new chart account. |
| **INV-16a** | Transaction shapes for gold disposals | The current baseline guard allows an ordinary `expense` transaction only from a liquidity/savings account. **Gift given, Lost and Stolen must not be an ordinary expense sourced from the gold account.** The migration thread maps them (and sale/exchange) to a valid existing shape: a multi-line journal under the gold operation (Cr Gold Control / Dr the expense category ledger account), with no new `transaction_type`. |

---

## 3. Gold live price

| ID | Decision | Recommendation |
|---|---|---|
| **INV-17** | Price for Net Worth | **Local dealer buyback** per gram per karat, EGP. Retail sell price and global spot = information only. **OWNER DECISION 2026-12-18:** when the source quotes several dealers, the Confirmed buyback = **median of the dealers' buyback quotes** for that karat at the same observation (at least 2 dealers, else "Last known"); never the single best quote. Each dealer quote is kept as a PriceObservation. See the provider evaluation doc. **Rev 2.6 (F3, F6, N01–N03):** each dealer quote keeps its own quote time. The median uses only quotes that are themselves fresh (INV-20) at evaluation time; at least 2. The median's freshness is governed by the **oldest** quote time used (the snapshot stores oldest and newest), never the newest. The median is stored exact (one decimal beyond the currency minor unit when the count is even); only each lot's value (net gold mg × price ÷ 1,000) is rounded half-up; totals = sum of rounded lot values. |
| **INV-17a** | Derived karats (F5, N04) — **conditional design** | Only if a provider's licence allows derived figures (provider evaluation P2; topic postponed by owner). For a karat the source does not quote: derive **each dealer's** price first, P_K = P_24 × K/24 (exact ratio), then take the median; labelled **Derived** with source quote, formula and rule version; never mixed silently with direct quotes. Observed once (2026-12-18: 6,608.20 × 21/24 = 5,782.175 vs quoted 5,782.18); this is evidence for that dealer, not proof for all sources. Not a licence to use derived data. |
| **INV-18** | Architecture | **Central Supabase price relay** (Edge Function + cache table): fetches on schedule, stores snapshots, serves all apps. Keys server-side only; no user data sent. Supabase and live prices are already in scope (Project Rules, Rule 26); this is its first production use and needs the owner's OK. Exact decimals only. |
| **INV-19** | Provider | **Not chosen.** Evaluation gate: local EGP buyback by karat, cadence, uptime, licence (cache, redistribute, history), cost ≤ **2,000 EGP/month**. Candidates: Daleelak, goldpricez.com, iSagha; global spot API (goldapi.io / metals-api) only as a spot reference, never the Net Worth source. |
| **INV-20** | Freshness (Draft 06 §9 rules; values provisional until 2 weeks of measuring the chosen provider) | Three times per price: `asOf` (market), `fetchedAt`, `recordedAt`; freshness uses `asOf` only. A price is **fresh** while it has missed fewer than **N** expected quote cycles of the provider's quote calendar **and** is younger than the absolute cap **C**. Holidays/announced closures are not missed cycles. Provisional: N = 2 cycles, C = 12 h → Confirmed. Beyond that up to 72 h → "Last known" (Extended view only). Beyond 72 h or none → Unvalued. Relay fetches every 30 min, 09:00–23:00 Cairo. **Rev 2.6 (F4, T18):** freshness uses the provider's **per-quote instant** (e.g. Daleelak `observedAt`). A date-only `asOf` cannot satisfy the cap C and alone never makes a quote fresh. |
| **INV-21** | Outage | App keeps working; last known price with age badge; never Book Basis. Personal price only in Personal view, never overwrites shared price. |
| **INV-22** | Snapshot vs observation | Draft 06: new immutable PriceSnapshot only when the price changes; every fetch = append-only PriceObservation. **ConfirmedUnchanged with an advanced source `asOf` advances freshness without a new snapshot.** A recent fetch of an old quote never makes it fresh. |
| **INV-23** | *(Rev 1 owner question removed.)* | Settled: live price is a hard launch blocker (see §0). |

---

## 4. Certificates / Deposits

| ID | Decision | Recommendation |
|---|---|---|
| **INV-24** | Contract terms (versioned, never edited in place) | Bank, product, kind (certificate / time deposit), principal, currency, start date, maturity date, rate schedule (INV-25), payout frequency (**daily** / monthly / quarterly / semi-annual / annual / at maturity), default payout account, early-break terms (text + formula/penalty if known), renewal choice, **pledged/restricted flag** (e.g. a certificate held as loan collateral), partial-redemption allowed (Y/N). The early-break terms version in force on the break date is kept even when the user types final proceeds manually. **Owner choice:** add **upfront** payout (العائد المقدم certificates) to V1 — it is not in the earlier approved frequency list. Recommendation: **add it** (common in Egypt; interest received at purchase = income on receipt; a break claws it back). **Rev 2.6 (F9, N10):** terms also carry the **interest calculation basis**: Actual/365, Actual/360, or fixed per-period (annual rate ÷ payouts per year). Unknown → Contractual Value "not verifiable" (Principal shown, INV-39). |
| **INV-25** | Rate schedule shapes | Rows keyed by effective date. **Fixed** = one row. **Step-up** = several dated rows known up front. **Variable** = rows added as the rate changes. **Tiered** = rate rows with **amount bands** (from/to principal). **Index-linked** = reference index name + **spread/adjustment** + optional floor/cap; the applied rate per period is entered (no index feed in V1). |
| **INV-26** | Interest | Booked **only on actual receipt**, as income into **the account that actually received it** (recorded per receipt, not assumed). Gross, withholding tax and net stored **only when known**; tax is never inferred from the rate. Expected interest feeds Scheduled Money as an expected inflow, never posted, never shown as available cash (Q187). |
| **INV-27** | Net Worth value (Q186) | **Principal** always shown (= Ledger balance). **Contractual Value** (principal + interest accrued under the contract since the last payout, after known withholding) is calculated **when verifiable** from the stored terms; otherwise "not verifiable". **The user chooses per certificate** whether Net Worth uses Principal (default) or Contractual Value. Labelled "Contractual Value — not a guaranteed sale or break price". No market value in V1. **No double count:** when included, accrued interest is part of the certificate's value; on receipt, cash rises and the accrual resets to zero by the same amount, so Net Worth does not rise again (Bridge INV-41). **Rev 2.6 (F10, F11, N11–N12):** accrual follows the stored calculation basis. On each receipt, the difference between the actual gross receipt and the accrued amount at that moment is an **Investment Income true-up**, so Unexplained stays 0. **Upfront-payout certificates:** Contractual Value = Principal; accrual is always 0 (interest already received). |
| **INV-27a** | Valuation-basis history | The per-certificate Principal / Contractual Value choice is stored with its **effective date and history**. A change inside a Bridge period is disclosed as a **valuation-method change** below the Bridge, never shown as investment income or market gain. |
| **INV-28** | Opening an existing certificate | Opening balance = principal still held. Terms recorded. Contractual Value (Q186) applies from the stored terms. Past interest already received is never re-created as income. |
| **INV-29** | Purchase | Transfer funding account → certificate account (principal). |
| **INV-30** | Maturity (Q185) | Three dates kept: contractual maturity, expected settlement, actual receipt. Matured but not received → **"Matured – awaiting settlement"**: still in Net Worth at its selected value, flagged late, counted as matured-uncollected (Q187), never as available cash. On actual receipt: transfer certificate → receiving account; final interest = separate income line; account closes. |
| **INV-31** | Early break (complete posting) | One operation. Three amounts kept: **gross settlement entitlement**, **known withholding**, **net cash received** (gross − withholding). The gain/penalty is decided on **gross vs principal**: **gross < principal** → Dr expense "Early break penalty" for the gap; **gross > principal** → Cr income "Certificate interest/return" for the excess (gross interest); **equal** → no line. Journal: Dr receiving account (net cash) + Dr expense "Tax withheld" (withholding) [+ Dr penalty] / Cr certificate (principal) [+ Cr gross interest]. Example: principal 100,000, gross 110,000, tax 2,000 → Dr cash 108,000, Dr tax 2,000 / Cr certificate 100,000, Cr interest 10,000 (balances at 110,000). If withholding is unknown, gross = net and no tax line. **The same gross/withholding/net convention applies to every interest receipt and to maturity (INV-26, INV-30).** Separately paid fees → Dr fee expense / Cr paying account. Upfront-interest clawback = penalty case. Expected interest never invented. |
| **INV-32** | Renewal | Manual in V1 (automatic renewal = V2, Q185). Two cases: **principal only** (interest paid out, new contract = same principal) and **principal + interest** (accrued interest is first received as income into the certificate account's renewal, then the new contract's principal = old principal + that interest). Old contract closes; new contract links `renewed_from`; history kept. Auto-renew flag = reminder only. |
| **INV-32a** | Partial redemption | Supported **only if the contract allows it** (INV-24 flag): break operation on part of the principal (INV-31 rules), principal reduced, new terms version. Otherwise not offered. |

---

## 5. FX

| ID | Decision | Recommendation |
|---|---|---|
| **INV-33** | Currencies | EGP, USD, EUR, SAR, AED; KWD disabled. |
| **INV-34** | Real currency exchange — accounting contract | **Shape:** one logical FX operation (one D-13 receipt, one Unit of Work) produces **two currency-specific transaction/journal results** (one per currency), both linked to one `fx_conversions` record; both commit or neither. **Counterpart:** system chart account **`fx_conversion_equity`** (ledger account per Book × currency). It is **technical balancing equity**: not owner equity, not income/expense, never an asset/liability, never in Net Worth, reconciled to `fx_conversions` records only. Its per-currency balances **do not wash to zero** after a conversion (the USD side and EGP side are separate ledgers); "clearing" must not be read as "nets to zero". Example USD 100 → EGP 5,000: USD journal Dr `fx_conversion_equity:USD` 100 / Cr USD cash 100; EGP journal Dr EGP cash 5,000 / Cr `fx_conversion_equity:EGP` 5,000. **Matching invariant:** every posting to it belongs to exactly one conversion record; per record USD side = from-amount, EGP side = to-amount; **only the `fx_conversion` and `fx_conversion_settlement` namespaces may post to it** (posting rules below). **Execution states:** nothing executed → no posting; both legs executed → complete conversion; **one leg actually executed** (e.g. USD debited, EGP not yet credited) → the real movement is posted against an **in-transit FX settlement claim** (receivable-class system account per Book × currency, shown as matured-uncollected/restricted under Q187), then settled when the second leg arrives or refunded if the transfer is refunded. A real debit never stays off the books. **One-sided example** (USD 100 debited, EGP not yet arrived): USD journal Dr `fx_in_transit:USD` 100 / Cr USD cash 100 — the claim is held **in the currency that actually left, at the amount that actually left**; no EGP journal yet. The expected EGP 5,000 is stored on the conversion record as **expected, information only, never posted and never shown as cash** (Q187: matured-uncollected/restricted). No executed rate is recorded yet. **Arrival** (actual EGP 4,990): USD journal Dr `fx_conversion_equity:USD` 100 / Cr `fx_in_transit:USD` 100; EGP journal Dr EGP cash 4,990 / Cr `fx_conversion_equity:EGP` 4,990; the executed rate is now fixed from the two actual amounts. **Refund instead:** USD journal Dr USD cash (actual refund) / Cr `fx_in_transit:USD`; any shortfall = Dr expense (fee/loss, with reason) in USD. While pending, Net Worth counts the USD claim at the USD valuation rate (it is the user's money). **Operation identity (D-13):** a conversion completed in one event = **one** `fx_conversion` operation (one receipt, both currency results). A one-sided conversion has **two separate D-13 operations**, each with its own idempotency key and request fingerprint and its own Unit of Work, both referencing the same `fx_conversions` record: (1) `fx_conversion` posting only the leg that actually happened against `fx_in_transit`; (2) `fx_conversion_settlement` posting, atomically, the in-transit release plus the arriving leg (USD and EGP results), or the refund. The settlement is never an extension of the first receipt. **Posting rules per namespace:** `fx_conversion` completed in one event → both currency results against `fx_conversion_equity`; `fx_conversion` one-sided → only the executed leg against `fx_in_transit` (no `fx_conversion_equity` posting). `fx_conversion_settlement` **successful** → two currency-specific results: release `fx_in_transit` into `fx_conversion_equity` in the departed currency, and the arriving leg against `fx_conversion_equity` in the arriving currency; **refund** → only the refund-currency result(s) (cash refunded + any reasoned loss / Cr `fx_in_transit`), no `fx_conversion_equity` posting. **State model** (on `fx_conversions`): `completed` (one event, terminal) · `in_transit` → `settled` (terminal) or `refunded` (terminal, distinct from reversal). Each state moves forward once; only `fx_conversion_settlement` moves `in_transit` on. A later reversal/correction of a `completed` or `settled` conversion is not a state: it is a correction operation of the shared correction architecture linked to the record. **Q187 classes:** the actual USD 100 claim shows as **in-transit receivable (matured-uncollected)**; the expected EGP 5,000 shows only under **Expected**; the two are never mixed. **Partial refund example:** USD 95 refunded of 100 → Dr USD cash 95 + Dr USD expense "FX failed-transfer loss" 5 (reason required) / Cr `fx_in_transit:USD` 100, closing the claim to zero. **Amounts and rate:** the actual from/to amounts are authoritative and never rounded to fit a rate; the executed rate is informational, stored as the exact ratio of the two amounts with their scales (or a declared rate scale ≥ 10 decimal places). **Fees:** separate expense in the currency charged. **Replay:** D-2 returns the original result. **Reversal/correction:** shared correction architecture, both legs together. **Economics:** no FX gain line posted; executed-vs-valuation difference goes once to Bridge FX Differences. |
| **INV-35** | Valuation rate snapshots | Immutable: pair, kind (buy/sell/mid), rate as exact scaled integer + scale, source, `asOf`, `fetchedAt`. Fetched by the same relay. History reuses pinned snapshots. |
| **INV-36** | Two kinds of rate | **Valuation rates** (CBE official buy/sell; mid for Net Worth) are used only for reporting/consolidation. **Executed rates** are the rates the user actually got, stored on `fx_conversions` (and on any foreign-currency spend per the budget rule). A valuation rate never replaces an executed rate in a posting. |
| **INV-37** | Stale FX | Same pattern as gold: fresh ≤ 24 h of bank days → used in Confirmed Net Worth. Older → "Last known": amounts in that currency move to the Extended view (with the rate date) and are **listed outside** the Confirmed total. No rate at all → listed in their own currency, never converted at 0 or 1. **Rev 2.6 (F13, N19):** with a once-per-business-day official source (CBE, ChatGPT-reported, not yet verified), the latest business-day rate is fresh **until the next scheduled publication**; weekends and announced holidays are not missed publications; a missed scheduled publication → Last known. |

---

## 6. Net Worth (single figure)

| ID | Decision | Recommendation |
|---|---|---|
| **INV-38** | Formula | Σ asset accounts at Ledger balance (cash/bank/wallet/savings/receivables) + gold at Confirmed market value + certificates at the user-selected value (Principal or Contractual Value, INV-27) − Σ liabilities; each converted with the pinned valuation snapshot. Equity-class system accounts (opening, reconciliation, `fx_conversion_equity`) are never included. A projection, never stored as truth. |
| **INV-39** | Incomplete values and zero Reported Value | Unvalued gold lots, unverifiable Contractual Values (fall back to showing **Principal**, a contractual fact, not a market substitute) and stale/unconvertible currencies are listed with a complete/incomplete label and coverage %. **Q188:** a user may set a **Reported Value of 0** only with explicit confirmation and a reason; cost, dates and history are kept; the asset is not deleted. A Reported Value is a **user valuation**: for gold it lives in the Personal view and **never silently overrides the shared buyback valuation** in Confirmed; the view and source in use are always shown. If gold is physically gone, the user records Lost/Stolen (INV-12), not a zero value. |
| **INV-40** | History | Optional monthly frozen snapshot with the prices and FX used (Draft 08). |
| **INV-40a** | Cash classes (Q187) | Liquidity views keep apart: **available cash**, **restricted** (pledged certificates, blocked balances), **matured-but-uncollected** (INV-30), and **expected** (scheduled interest, expected maturities). Expected amounts are never added to available cash. |

---

## 7. Net Worth Bridge — definitions for the 8 fixed names

A Bridge explains **Start → End** for a period and a **scope**: whole Book (default) or the Investments portfolio. Identity: **End = Start + Σ(1–7) + Unexplained.** Only the like-for-like valued set is bridged; assets entering or leaving valuation coverage are disclosed below the Bridge.

| # | Category | Whole-Book scope | Investments scope |
|---|---|---|---|
| 1 | **New Contributions** | External money/value coming in: salary and **other non-investment income** (excluding anything classified as Investment Income); **in-kind gifts received** (at accepted value). Internal moves (cash → gold/certificate) are **not** contributions | **Actual cash paid** into investments (purchase invoice totals, certificate principal) + **in-kind contributions** at accepted value (gold gifts received) |
| 2 | **Opening Recognition** | Openings of accounts created in the period, Gold Recognition, onboarded debts (negative); at value on the event day | Same, for investment accounts |
| 3 | **Market Gains/Losses** | Change in gold market value not explained by flows. Realised gain is not added again (already inside the value change). **Rev 2.6 (F7, N05)** *(OWNER DECISION 2026-12-19 22:53 Cairo, ChatGPT wording.)* Sub-line **"Disposal price vs market median"** = actual gross disposal proceeds − the lot's qualified median value at the sale moment. Measured against the median, **never against Book Basis**: the Ledger's realised gain (proceeds − basis) is a different measure and is not counted again. Fees and dealer deductions stay in Fees & Taxes | Same |
| 4 | **Investment Income** | Certificate/savings interest. If a certificate is valued at **Contractual Value**, income is counted **as it accrues** in that valuation and its later receipt adds nothing; if valued at **Principal**, income is counted **on receipt**. Never both | Same |
| 5 | **FX Differences** | Per foreign currency: opening exposure × (end rate − start rate) + for each dated flow, flow × (end rate − flow-date pinned rate), plus executed-vs-valuation rate differences on conversions (INV-34). Not closing balance × total Δrate | Same, for foreign-currency certificates |
| 6 | **Fees & Taxes** | Actual fees, penalties, taxes, debt interest and card fees (INV-42), plus a separate sub-line **"acquisition valuation gap"** = price paid − buyback value on the purchase day (making charge, stamp, dealer spread). The sub-line is labelled as not money paid to a third party | Same |
| 7 | **Withdrawals** | Money/value leaving: expenses, gifts given and lost/stolen gold **at the market value removed**, zakat paid | Cash taken out of investments (sale/maturity/break proceeds moved to non-investment accounts) + gifts given / lost / stolen at market value removed + **(Rev 2.6, F8, N09)** investment income paid directly into non-investment accounts (and the accrual reset on receipt) |
| 8 | **Unexplained** | Residual, plus reasoned balance reconciliations (each with its reason). Shown as an exception; **never auto-posted** as a balancing entry. Target 0 | Residual |

Check (Investments scope, purchase): cash paid 100,000 (Contributions) − acquisition gap 5,000 (Fees & Taxes) = 95,000 end value. ✔ Whole-Book: cash −100,000 and gold +95,000 net to −5,000 = the Fees & Taxes sub-line; no contribution. ✔ Gift given worth 65,000 (basis 50,000): Withdrawals −65,000 = Net Worth change. ✔

| ID | Decision | Recommendation |
|---|---|---|
| **INV-41** | Accept the definitions above | Yes. Names unchanged; categories never become `transaction_type`, account types or ledger roles. |
| **INV-42** | Debt interest and card fees | Fees & Taxes. |
| **INV-43** | Persistence | Derived from Ledger + Register + valuations + FX snapshots; no source table; optional frozen bridge per closed month. |

---

## 8. Zakat / Hawl / Hijri (launch blocker)

Wafferly calculates and explains; it does not issue fatwas. Each choice is shown as the **calculation method selected by the user**, not a universal ruling.

| ID | Decision | Recommendation |
|---|---|---|
| **INV-44** | Nisab | User choice; default **85 g of 24K** at buyback on the zakat date. Silver option uses a manual silver price (silver deferred). |
| **INV-45** | Hawl model | **Fixed annual zakat date** chosen by the user (e.g. 1 Ramadan); nisab checked on that date. Hawl records keep start, end and method, so full hawl tracking can come later. |
| **INV-46** | Rate | 2.5% per Hijri year; exact decimal arithmetic, result rounded half-up to the currency minor unit. |
| **INV-47** | Eligible assets | Cash, bank, wallet, savings at **current balance** (interest already received is counted only here, where it actually sits; interest received and spent is gone); **active certificates at outstanding principal only**; accrued-unpaid interest excluded; a **matured-but-uncollected** certificate counts **once** as a claim = outstanding principal + **only the unpaid interest actually due**, net of known withholding, replacing — not added to — its certificate position; interest already received is excluded from the claim (it is counted only in the account where it still sits); gold bars/coins at buyback; receivables marked "expected to be repaid". Expected interest never counted. **Rev 2.6 (F12, N16)** *(OWNER DECISION 2026-12-19 22:53 Cairo, ChatGPT wording.)* A **pledged** certificate's principal is counted by default; the user can choose to exclude pledged principal as a **calculation-method choice** (shown as such, not a ruling). The secured loan is **never deducted automatically** because of the pledge; debt deduction stays under INV-49 (amounts due on or before the zakat date only). |
| **INV-48** | Personal-wear jewelry | User marks each piece; asked at lot creation. |
| **INV-49** | Deductible debts | **Only amounts due on or before the zakat date.** No 12-month-installments option in V1 (owner 2026-12-18, per ChatGPT review). |
| **INV-50** | Hijri calendar | Umm al-Qura with user ±1/±2 day adjustment; needs a dependency decision (OD-08). |
| **INV-51** | Output and payment | Frozen calculation snapshot (all values, prices, FX, nisab price, debts, method). Payment = separate confirmed expense "Zakat", optionally linked. Nothing auto-posted. **Rev 2.6 (F14, N22)** *(OWNER DECISION 2026-12-19 22:53 Cairo, ChatGPT wording.)* Gold price on the zakat date: use the **latest qualified shared price dated on or before the zakat date**. Still fresh → shown as Confirmed. Last known within 72 h → its status and date shown and the user must confirm its use. Older than 72 h or none → the user enters a manual price and confirms it. Price, source, status and date are frozen in the zakat snapshot. A manual zakat price **never becomes a shared price, never replaces the Net Worth price and never changes Book Basis**, and is not a route around the live-price launch blocker. |
| **INV-51a** | Tithe (العشور) | **OWNER DECISION 2026-12-18 (card): V2.** V1 ships only a system expense category "Tithe (العشور)" so giving is recorded correctly from day one. V2 design direction: % of income actually received (user picks rate, gross/net, income categories), due vs paid as a projection, payment = user-confirmed expense; no nisab/hawl, nothing auto-posted. |

---

## 9. Owner choices in this Rev and what stays open

**Owner choices — ALL APPROVED 2026-12-18 as recommended (INV-49 without the 12-month option; INV-9 Specific ID; INV-51a tithe V2). Previously listed:** ~~INV-9~~ (decided: Specific ID), INV-1 (remove codes), INV-12 (new gold operations), INV-13 (fourth "estimated" basis method: recommend no), INV-18 (Supabase relay), INV-24 (add upfront payout: recommend yes), INV-27 (Principal default, Contractual Value per-certificate choice), Zakat INV-44..49.

**Still open:**
1. Provider evaluation for gold and FX (INV-19, INV-36): licence, cost, measured cadence → final N/C values.
2. Exact namespace strings and Recognition LedgerPurpose (R04-01/02) — fixed by the migration thread from §10.
3. Gold/certificate/FX correction behaviour — shared correction architecture (G04-08).
4. Hijri and IANA tz dependencies (OD-08).
5. Multi-currency ADR finalisation (INV-4 re-check).
6. Implementation gated by Phase 3 Gates A/B and Schema V1 approval.

---

## 10. Schema requirements for the next baseline change (after approval)

Names are proposals; the migration thread fixes DDL. Option C style.

**Catalog rows**
- `account_types`: keep `gold`, `certificates`; remove `stocks`, `investment`.
- `operation_namespaces` (D-13): gold_purchase, gold_recognition, gold_sale, gold_exchange, gold_gift_in, gold_gift_out, gold_loss (lost/stolen reason), certificate_purchase, certificate_interest, certificate_maturity, certificate_break (incl. partial), certificate_renewal, fx_conversion, fx_conversion_settlement. Gold/certificate Genesis stays in `opening_balance` with typed detail rows.
- `transaction_type`: **no change**; multi-line journals (already required by debt schema) carry split payments, sale, exchange, break and conversion lines.
- Chart: system equity chart account **`fx_conversion_equity`** (ledger account per Book × currency), postable only by the `fx_conversion` and `fx_conversion_settlement` namespaces, under INV-34 posting rules. System categories: Realised gold gain, Realised gold loss, Investment selling fees & dealer deductions, Gifts received (non-cash), Gifts given, Gold loss, Certificate interest/return, Early break penalty, Tax withheld, Zakat, Tithe (العشور).

**Gold (Position Register)**
- `gold_instruments` (form, karat class — extensible, fineness parts per 10,000, coin identity e.g. EG pound full/half/quarter, unit weight mg; frozen after first lot)
- `gold_pools` (instrument; V1: lot-specific only, costing = SPECIFIC; WAC reserved for later)
- `gold_lots` (lot kind singleton/batch (F1), account, pool, operation ref, basis allocation source invoice/allocated (F2), gross mg, stone/non-gold mg, net gold mg, unit count, basis components in minor units, basis method documented/declared/deemed, evidence, confidence, original acquisition date + precision, zakat personal-wear flag, receipt ref)
- `gold_lot_movements` (append-only; operation ref; Δqty, Δbasis per component)
- `gold_disposal_legs` (kind sale/exchange/gift_out/lost/stolen, gross value, dealer deductions, physical piece ref) + `gold_disposal_cost_assignments` (immutable)
- `gold_proceeds_attributions`, `gold_fee_attributions` (append-only versions; actual/estimated)
- `gold_custody_locations`, `gold_custody_assignments` (append-only)
- Guards: no generic `balance_reconciliation` on gold accounts; invariant tests (Gold Control = Σ remaining basis; no negative remainders; zero qty ⇒ zero basis).

**Market data**
- `market_price_snapshots` (key: metal, karat, market, currency, basis; aggregation rule version (median, min 2) (F3); derived flag + derived_from + formula (F5); oldest/newest quote time used (F3); value exact; scope shared/personal; asOf, fetchedAt, recordedAt; supersedes)
- `market_price_observations` (append-only outcome: changed / confirmed_unchanged / stale / failed / rejected; may advance freshness)
- `valuation_snapshots` (+ per-lot/per-asset lines with every input; immutable; approval pointer)
- `reported_values` (asset ref, value incl. 0, reason, confirmed_at; append-only) — Q188

**Certificates**
- `certificate_contracts` (account 1:1, bank, product, kind, start, maturity, expected settlement, actual receipt, payout frequency incl. daily/upfront, default payout account, pledged flag, partial-redemption flag, renewal kind, NW basis principal/contractual, state incl. matured_awaiting_settlement, renewed_from)
- `certificate_terms_versions` (contract, effective date, early-break terms, interest calculation basis Actual/365 / Actual/360 / per-period (F9), rate type)
- `certificate_rate_schedule` (terms version, effective date, band from/to, rate scaled integer, index name, spread, floor, cap)
- `certificate_receipts` (operation ref, receiving account, gross, withholding, net; gross = net when withholding unknown)
- `certificate_valuation_basis_history` (contract, principal/contractual, effective from)

**FX**
- `fx_rate_snapshots` (valuation rates)
- `fx_conversions` (**initiating_operation_ref** NOT NULL → the `fx_conversion` operation; **settlement_operation_ref** NULL → the `fx_conversion_settlement` operation, set once; state `completed` / `in_transit` / `settled` / `refunded`; from amount/currency; to amount/currency (actual, NULL while in transit); expected to-amount (information only); executed rate as exact ratio (NULL until both amounts known); fee ref; correction link optional) — every `fx_conversion_equity` and `fx_in_transit` posting must trace to one of its two operation refs
- system receivable-class ledger account per Book × currency for **in-transit FX settlement** (`fx_in_transit`), postable only by the two FX namespaces

**Net Worth / Bridge** — no source tables; optional `net_worth_period_snapshots`.

**Zakat** — `zakat_settings` (incl. pledged-certificate method, F12), `zakat_hawl_records`, `zakat_calculation_snapshots` (+ lines; gold price used with source, status, date, manual flag, F14); payment links via optional reference.

---

## 11. Change log

| Rev | Date | Change |
|---|---|---|
| 1 | 2026-12-18 | Initial proposal (5419b3b). |
| 2.5.1 | 2026-12-18 | Owner decision on INV-17: Net Worth buyback = median of dealers' buyback quotes (min 2). Source: provider evaluation `INVESTMENTS_V1_MARKET_DATA_PROVIDER_EVALUATION_2026-12-18.md`. |
| 2.6 | 2026-12-19 | PROPOSED. Paper test gaps F1–F14 applied with ChatGPT adjustments: INV-6 (F1), INV-10 (F2*), INV-17 (F3, F6), INV-17a new (F5, conditional), INV-20 (F4), INV-24 (F9), INV-27 (F10, F11), INV-37 (F13), INV-47 (F12*), INV-51 (F14*), Bridge cat. 3 (F7*) and cat. 7 (F8), §10 columns. *= owner choice, approved 2026-12-19 22:53 Cairo. Scenario links: T05, N01–N05, N07, N09–N12, N16, N19, N22. |
| 2.5 | 2026-12-18 | OWNER APPROVAL (design level): INV-1, INV-12, INV-13 (no 4th method), INV-18 (relay architecture only; provider still gated by licence/cost ≤2,000 EGP/month/reliability; no user financial data sent), INV-24 (upfront), INV-27, INV-44..49 (nisab default 85 g 24K at dealer buyback on zakat date, other method selectable; INV-49 due-by-zakat-date only). Schema/DDL/migration/implementation NOT authorised; still gated. |
| 2.4b | 2026-12-18 | INV-51a tithe: V2 by owner; V1 adds expense category only. |
| 2.4a | 2026-12-18 | Stale phrase in INV-34 execution states fixed: "refunded if the transfer is refunded" (was "reversed if refunded"). |
| 2.4 | 2026-12-18 | ChatGPT Rev 2.3 verification: §5↔§10 aligned — both FX namespaces may post to fx_conversion_equity with per-namespace posting rules; fx_conversions holds initiating + settlement operation refs; one state model completed / in_transit → settled / refunded (reversal = correction link, not a state); refund produces refund-currency results only. |
| 2.3 | 2026-12-18 | ChatGPT Rev 2.2 verification: INV-34 one-sided conversion = two D-13 operations (fx_conversion + fx_conversion_settlement) with own keys/UoW on one fx_conversions record; Q187 in-transit receivable vs Expected kept apart; partial refund example; namespace added in §10. |
| 2.2 | 2026-12-18 | ChatGPT Rev 2.1 verification: INV-47 matured claim = principal + unpaid due interest net of known withholding only; INV-34 one-sided FX worked example (claim in the currency that left, expected amount info-only, executed rate fixed only on arrival, refund path). |
| 2.1a | 2026-12-18 | INV-9 decided by owner (card): Specific ID everywhere. |
| 2.1 | 2026-12-18 | ChatGPT Rev 2 verification applied: INV-31 gross vs net (balanced journal, same convention for all receipts); INV-47 zakat counts received interest only in its current account and matured claims once; INV-34 two currency-specific results under one operation, technical equity (not owner equity, no wash-to-zero), in-transit FX settlement claim for one-sided execution, rate as exact ratio; Bridge cat. 1 "non-investment income"; INV-27a valuation-basis history; INV-16a gold disposal transaction shape vs expense guard; INV-39 reported value never overrides shared buyback in Confirmed; INV-9 hybrid option added. |
| 2 | 2026-12-18 | Product Scope Baseline v1.0 original verified (Q185–Q188 wording; §5.1 lot selection → INV-9 owner decision; §5.1 manual-price line superseded by 12-17). ChatGPT review applied: §0 adds Q185–Q188 + fixed live-price blocker; INV-4 currency compatibility; INV-7 14K + EG pound coins; INV-8 units fixed; INV-9 Specific ID vs WAC owner decision; INV-10 split payment; INV-12 exchange/gift/loss detail + Bridge valuation; INV-13 owner choice (4th method) + event date; INV-14 vs Q188; INV-16 non-cash gain; INV-20 quote calendar N/C; INV-22 unchanged-asOf rule; INV-23 removed; INV-24..32a certificate gaps (daily, upfront choice, tax, per-receipt destination, pledged, bands, index, renewal cases, partial); INV-27 Q186; INV-31 complete posting; INV-34 FX equity clearing contract; INV-36 valuation vs executed; INV-37..40a FX staleness, Q188, Q187; §7 Bridge double-count fix, in-kind, disposal at value, dated FX, accrual once; INV-47 zakat claims. |
