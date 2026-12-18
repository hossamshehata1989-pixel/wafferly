# Wafferly — Investments V1 Owner Decision Package (Gold + Certificates/Deposits)

**Date:** 2026-12-18 · **Rev:** 1 · **Status:** PROPOSED — for Owner decision. Design only. No schema, DDL, migration or Dart change is authorised by this document.

**Prepared for:** Hossam (owner). **Next consumer after approval:** the Hive → Drift migration thread, as schema requirements for the next baseline change (§10).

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
| Phase 3 initial baseline | `schema_v4_phase3_initial_baseline.drift` + `wafferly_database.dart` @ phase3/uow-gates-20261217 | Current Drift baseline (Option C) |

**Already decided — not reopened here:**

- V1 investment scope = **Gold** and **Certificates/Deposits** only; Stocks, ETFs, Funds, Bonds/T-bills, Silver, REITs, real estate deferred (addendum §5.4, owner 2026-12-17).
- Gold live price = launch blocker; Daleelak is a former candidate only, not production-approved.
- Basic FX, Net Worth single figure, Zakat/Hawl/Hijri = launch blockers. Net Worth Bridge = V1-if-ready but must be designed now.
- **Option C (hybrid) was chosen by the owner on 2026-12-17.** ChatGPT's 12-18 inventory calls A/B/C "unselected"; that is stale (it read addendum Rev 1, written before the choice). Consequence here: account types and operation namespaces are catalog rows; `transaction_type` stays a small fixed list of money-movement shapes. Nothing below adds a `transaction_type`.
- Gold owner-approved directions (Review 04): Position Register ≠ GL; lots immutable + append-only movements; no mark-to-market in Ledger; Book Basis ≠ Market Value and never a fallback for it; Recognition alt. B (`Dr Gold Control / Cr balance_reconciliation_equity`), no backdating, generic reconciliation excluded from Gold.
- Core rule (owner, 2026-12-18): books always match financial reality; every balance change has a reason. Opening balance only at account creation (D4); any later change = a reasoned operation.
- Currencies seeded today: EGP, USD, EUR, SAR, AED (input enabled), KWD (disabled) — matches Q29.

**Known gap:** the 12-04 scope review cites investment questions **Q111–Q190** (e.g. Q185, Q186, Q188, Q190). The Review Pack stops at Q110. Items marked **[Q-gap]** may already have an owner answer; a ChatGPT request for the originals was sent on 2026-12-18.

---

## 1. Account types (Option C catalog)

Current catalog (16 rows) includes `investment`, `gold`, `stocks`, `certificates` under group `investments`, nature `asset`.

| ID | Decision | Recommendation |
|---|---|---|
| **INV-1** | Which investment type codes ship in V1? | Keep **`gold`** and **`certificates`**. **Remove `stocks` and `investment`** from the V1 catalog. They name deferred asset classes with no rules behind them; catalogs only change by approved migration, so adding them back when Stocks/Other Investments are designed is cheap, while shipping them invites accounts nobody can operate correctly. Pre-Launch Reset means no data depends on them. |
| **INV-2** | What does one `certificates` account represent? | **One Account per certificate/deposit contract.** Its Ledger balance = outstanding principal. Maturity/break closes the Account (lifecycle `closed`, history kept). The UI groups by bank/currency. Covers both certificates (شهادات) and time deposits (ودائع لأجل); the difference is a terms field, not a type code. Bank savings accounts stay `bank`/`realSaving`, not investments. |
| **INV-3** | What does one `gold` account represent? | **A Gold portfolio** (e.g. "My gold", "Wife's gold") holding many lots. Multiple gold accounts per Book allowed. Physical place (home, bank safe) is custody, not a separate account. |
| **INV-4** | Gold account currency | **EGP only in V1.** Local dealer buyback quotes are EGP; this avoids the open multi-currency Gold Control question in Draft 07 §7. A user in another country is out of V1 gold scope. |
| **INV-5** | Certificate currency | Any enabled currency (EGP/USD/EUR/SAR/AED). The Account currency = contract currency; principal and interest stay in that currency. |

---

## 2. Gold — Position Register

Adopt Gold Drafts 01, 02, 03, 05 (Review 04 revised) and 09 (revised) as the V1 design, with the V1 simplifications below.

| ID | Decision | Recommendation |
|---|---|---|
| **INV-6** | Accept the drafts' model | Instruments → Pools (fixed at lot creation) → Lots (immutable) → append-only Lot Movements → immutable Disposal Cost Assignments. Gold Control Ledger account = the gold Account's mapped ledger account; invariant **Gold Control balance = Σ remaining lot Book Basis**, checked after every operation. |
| **INV-7** | Gold forms in V1 | Bars, coins (incl. Egyptian gold pound — جنيه ذهب), jewelry. Jewelry = one piece per lot (singleton pool, Specific ID). Bars/coins of the same instrument may pool (WAC). |
| **INV-8** | Quantity and purity storage | Weight as integer **milligrams**. Purity as karat class (24/22/21/18) plus fineness in parts per 10,000. Jewelry keeps gross weight and net gold weight separately; stones never count as gold. Coins keep unit count + weight per unit. |
| **INV-9** | Costing | WAC for pools, Specific ID for singletons. No FIFO, no manual lot pick in V1 (Draft 03). |
| **INV-10** | Purchase cost | Invoice total = Book Basis, with components kept where known (metal value, making charge/مصنعية, stamp/دمغة, tax). Capitalised once, never also booked as fees. |
| **INV-11** | Custody | Each lot has a custody location (home safe / bank safe / jeweller / other / unknown). Moves are append-only, non-financial, and do not pass through the Engine. |

### 2.1 Gold operations (each = one Engine operation, one Unit of Work)

| Operation | Ledger effect (EGP) | Register effect |
|---|---|---|
| **Genesis with existing gold** (account creation) | Opening balance: Dr Gold Control / Cr opening equity, amount = accepted basis of the lots | Lots created in the same txn. Account with no gold = `zero_confirmed` opening (already Step 4b behaviour; closes Review 04 R04-05) |
| **Purchase** | Dr Gold Control / Cr paying cash/bank account, invoice total | New lot |
| **Position Recognition** (pre-existing gold found after creation) | Dr Gold Control / Cr `balance_reconciliation_equity` (owner-approved alt. B) | Lots with provenance; never backdated |
| **Sale** (one or more pieces) | Dr cash (proceeds) [+ Dr selling fees] / Cr Gold Control (basis relieved) / Cr realised gain or Dr realised loss | Disposal legs + cost assignments; proceeds attribution per leg (actual or Estimated) |
| **Exchange at jeweller (تبديل)** — NEW | One operation = sale legs of old pieces + purchase of new piece + net cash paid or received | Old lots consumed, new lot created |
| **Gift received** — NEW | Dr Gold Control / Cr income (category "Gifts received") at the user-confirmed buyback value on the day | New lot, basis method = deemed |
| **Gift given / lost / stolen** — NEW | Cr Gold Control (basis) / Dr expense (category "Gifts given" or "Gold loss"), reason required | Lot consumed, no proceeds |

| ID | Decision | Recommendation |
|---|---|---|
| **INV-12** | Add the three NEW operations | **Yes.** Exchange and gifts (شبكة, wedding gifts) are very common in Egypt; without them the user has to fake a cash sale and purchase, or lose the gold silently. Both break the core rule. |
| **INV-13** | Book Basis when the original cost is unknown (Genesis / Recognition / gift received) | User picks: **documented** (old invoice), **declared** (user's number), or **deemed** (net gold weight × buyback price on the recognition day; suggested by default). Every lot keeps the method, evidence and confidence. Estimated historical metal value stays an annotation, never basis (Draft 04 §5). Deemed basis is used only when the user selects it; it is never set silently (Q/P0-1). |
| **INV-14** | Zero basis | **Rejected.** A basis > 0 is required; zero would show the whole value as a fake gain. |
| **INV-15** | Generic balance reconciliation on gold accounts | **Blocked** (Review 04 G04-06). More gold found → Recognition. Less gold → Loss operation. Each has a reason, as the core rule requires. |
| **INV-16** | Realised gain/loss and selling-fee accounts | Use the existing income/expense chart accounts with system categories: "Realised gold gain" (income), "Realised gold loss", "Investment selling fees" (expense). No new chart account. |

---

## 3. Gold live price

| ID | Decision | Recommendation |
|---|---|---|
| **INV-17** | Price used for Net Worth | **Local dealer buyback** (سعر البيع للتاجر) per gram, per karat, in EGP. This is the earlier owner-approved default. The retail selling price and global spot are shown for information only. |
| **INV-18** | Architecture | **One small central price relay** (e.g. a Supabase Edge Function with a cache table): it fetches from the provider on a schedule, stores price snapshots and serves them to all apps. The app never calls the provider and holds no keys. No user data goes up. Supabase is already in scope (Project Rules, Rule 26) and live gold/FX prices are listed in scope; this relay would be its first production use, so it needs your OK. Prices are stored as exact decimals, never floats (Project Rules, money precision rules). |
| **INV-19** | Provider | **Not chosen yet.** Run a provider evaluation before naming one: local EGP buyback by karat, update frequency, uptime, licence (caching, redistribution to app users, history), cost within the **2,000 EGP/month** cap. Candidates to evaluate: Daleelak, goldpricez.com, iSagha, and a global spot API (goldapi.io / metals-api) as a fallback for spot only. Global spot × FX is not a local buyback price, so it cannot be the Net Worth source. |
| **INV-20** | Refresh and freshness (initial values, final after 2 weeks of measuring the chosen provider) | Relay fetches every 30 min, 09:00–23:00 Cairo. Each price keeps three times: `asOf` (market), `fetchedAt` (relay), `recordedAt` (device). Freshness uses `asOf` only. **Fresh ≤ 12 h** → included in Confirmed Net Worth. **12 h – 72 h** → "Last known", shown with its age, excluded from Confirmed but shown in Extended. **> 72 h or none** → Unvalued. |
| **INV-21** | Outage behaviour | The app keeps working. It shows the last known price with an age badge and never falls back to Book Basis. The user may enter a personal price (e.g. a dealer's offer); it is shown in the Personal view only and never overwrites the shared price. |
| **INV-22** | Snapshot vs observation | Adopt Draft 06: a new immutable PriceSnapshot only when the price changes; every fetch attempt is an append-only PriceObservation (changed / unchanged / stale / failed / rejected). |
| **INV-23** | If no provider passes the gate by launch | Launch blocker stands (owner 12-17): gold does not ship without a qualified live price. **Your call:** keep this as a hard blocker, or allow launch with manual prices only. Recommendation: keep it hard, as you decided. |

---

## 4. Certificates / Deposits

| ID | Decision | Recommendation |
|---|---|---|
| **INV-24** | Contract terms kept | Bank, product name, kind (certificate / time deposit), principal, currency, start date, maturity date, rate type, payout frequency (monthly / quarterly / semi-annual / annual / at maturity / **upfront**), payout account, early-break rule (free text + penalty if known), auto-renew flag. Terms are versioned, never edited in place. |
| **INV-25** | Rate types | All five approved types are representable through a **rate schedule** (rows of effective date → rate). Fixed = one row. Step-up = several rows known in advance. Variable / tiered / index-linked = the user (or a later feed) adds rows as the rate changes. No automatic index feed in V1. |
| **INV-26** | Interest | Booked **only when actually received**, as income into the payout account (category "Certificate interest"). Expected interest feeds Scheduled Money / Safe to Spend as an expected inflow. It is never posted. Gross/tax/net are recorded only if known; nothing is guessed. |
| **INV-27** | Net Worth value **[Q-gap: Q186]** | **Outstanding principal** (= Ledger balance), labelled "Contractual principal". Accrued-but-unpaid interest is shown as information only and is not added to Net Worth. This is not "Book Basis as market value": a certificate is not traded, and its principal is its contractual claim. |
| **INV-28** | Opening an existing certificate | At account creation: opening balance = principal still held. Terms are recorded and only future interest is expected. Past interest is not invented. |
| **INV-29** | Purchase | Transfer from the funding account to the certificate account (principal). |
| **INV-30** | Maturity **[Q-gap: Q185]** | Transfer certificate → payout account when the principal is actually received, then the account closes. Matured but not yet received → state **"Matured – awaiting settlement"**, still in Net Worth at principal, flagged late. |
| **INV-31** | Early break | One operation: Dr payout account (actual proceeds) / Dr expense "Early break penalty" (if proceeds < principal) / Cr certificate (principal). Final interest received in the same event = a separate income line. For upfront-interest certificates, the clawback is the penalty. |
| **INV-32** | Renewal | Manual in V1: maturity + new contract linked to the old one (history kept). Auto-renew flag only creates a reminder, not an automatic posting. |

---

## 5. FX

| ID | Decision | Recommendation |
|---|---|---|
| **INV-33** | Currencies | EGP, USD, EUR, SAR, AED (already seeded). KWD stays disabled. |
| **INV-34** | Real currency exchange (e.g. sell USD cash, receive EGP) | One logical operation with two same-currency legs (USD out, EGP in), balanced per currency through a system **FX conversion clearing** ledger account per (Book, currency). This keeps the existing rule that one transaction has one currency. The actual rate and both amounts are stored on an FX conversion record. Fees are a separate expense line. No "FX gain" is posted. |
| **INV-35** | Rate snapshots (for Net Worth totals, budget equivalents, reservations) | Immutable snapshots: pair, rate kind (buy / sell / mid), rate as an exact scaled integer (never double), source, `asOf`, `fetchedAt`. Fetched by the same central relay as gold. Historical figures reuse the pinned snapshot, never today's rate. |
| **INV-36** | Rate source | **Central Bank of Egypt official rates** (published buy/sell) for EGP pairs; mid = (buy+sell)/2 for Net Worth consolidation. Same licence/cost gate as gold. Manual rate entry if the source is down. |
| **INV-37** | Stale FX | Same pattern as gold: fresh ≤ 24 h (bank days), older → "last known" label. A currency with no rate at all is shown separately in Net Worth, never converted at 0 or 1. |

---

## 6. Net Worth (single figure)

| ID | Decision | Recommendation |
|---|---|---|
| **INV-38** | Formula | Σ asset accounts (cash/bank/wallet/savings/receivables at Ledger balance; gold at Confirmed market value; certificates at principal) − Σ liabilities, each converted to the Book base currency with the pinned snapshot. A projection, never stored as truth. |
| **INV-39** | Incomplete valuation | Unvalued gold lots and unconvertible currencies are listed under the figure with a "complete / incomplete" label and coverage %. Never shown as zero, never filled with Book Basis. |
| **INV-40** | History | Optional monthly frozen snapshot (with the prices and FX used) so last month's figure never changes when a price is corrected (Draft 08). |

---

## 7. Net Worth Bridge — definitions for the 8 fixed names

A Bridge explains **Start Net Worth → End Net Worth** over a period, for a chosen **scope**: whole Book (default) or the Investments portfolio. Identity: **End = Start + Σ(categories 1–7) + Unexplained.** Only the like-for-like valued set is bridged; assets that become or stop being valued are disclosed below the Bridge, not shown as gains or losses.

| # | Category | Whole-Book scope | Investments scope |
|---|---|---|---|
| 1 | **New Contributions** | Money earned from outside: salary, other income, gifts received in cash or in kind | Cash moved into investments (gold purchases, certificate purchases), valued at the market value on the day of acquisition |
| 2 | **Opening Recognition** | Opening balances of accounts created in the period, Gold Position Recognition, existing debts onboarded (negative) | Same, limited to investment accounts |
| 3 | **Market Gains/Losses** | Change in gold market value not explained by flows. Realised gain is not added again (it is already inside the value change) | Same |
| 4 | **Investment Income** | Certificate/deposit interest actually received; savings interest | Same |
| 5 | **FX Differences** | Revaluation of non-base-currency balances from rate changes (balance × Δrate) | Same, for foreign-currency certificates |
| 6 | **Fees & Taxes** | Fees, penalties and taxes actually paid, including the purchase-day gap between price paid and buyback value (making charge, stamp, dealer spread), so it never shows as a "market loss" (P0-2 / Q33) | Same |
| 7 | **Withdrawals** | Money spent or given away: expenses, gifts given, zakat paid | Sale/maturity proceeds moved out to cash accounts |
| 8 | **Unexplained** | Residual, plus reasoned balance reconciliations (each shown with its reason). Target = 0 | Residual |

| ID | Decision | Recommendation |
|---|---|---|
| **INV-41** | Accept the definitions above | Yes. Category names unchanged. Bridge categories never become `transaction_type`, account types or ledger roles. |
| **INV-42** | Debt interest and card fees | Under **Fees & Taxes** (cost of money), not Withdrawals. |
| **INV-43** | Persistence | **Derived** from Ledger + Position Register + valuation + FX snapshots. No `net_worth_bridge_movements` source table. An optional frozen bridge per closed month is kept for reproducibility. |

---

## 8. Zakat / Hawl / Hijri (launch blocker)

Wafferly calculates and explains; it does not issue fatwas. Every choice below is shown to the user as the method used.

| ID | Decision | Options | Recommendation |
|---|---|---|---|
| **INV-44** | Nisab | (a) 85 g of 24K gold (b) 595 g of silver (c) user chooses | **(c), default (a).** Valued at the 24K buyback price on the zakat date. Silver needs a silver price, which is deferred, so (b) uses a manually entered price. |
| **INV-45** | Hawl model | (a) User picks one fixed annual zakat date (e.g. 1 Ramadan); the app checks nisab on that date (b) Full hawl tracking with reset when wealth drops below nisab | **(a) for V1.** It is the common practice and avoids encoding contested hawl-continuity rules. Hawl records still keep start date, end date and the method used, so (b) can be added later. |
| **INV-46** | Rate and year | 2.5% per Hijri year | Fixed. |
| **INV-47** | Eligible assets | Cash, bank, wallet, savings, certificate principal, gold bars/coins at buyback value, receivables the user marks "expected to be repaid" | As listed. |
| **INV-48** | Jewelry for personal wear | (a) Always zakatable (b) Never (c) User marks each piece | **(c),** default "ask the user" when a jewelry lot is created. Scholars differ; the user decides. |
| **INV-49** | Deductible debts | (a) Only amounts due on or before the zakat date (b) Plus the next 12 months of installments (c) Full outstanding debt | **(a)** default, (b) as a user option. (c) wipes zakat for anyone with a long loan. |
| **INV-50** | Hijri calendar | Algorithmic Umm al-Qura conversion, with a user ±1/±2 day adjustment for local sighting | As stated. Needs a Hijri date dependency → separate dependency decision (OD-08: no new deps today). |
| **INV-51** | Output and payment | A frozen **calculation snapshot** (every asset value, price, FX rate, nisab price, debt deducted, method). Paying zakat is a separate, user-confirmed expense (category "Zakat"), optionally linked to the snapshot. Nothing is posted automatically. |

---

## 9. Still open after this package

1. Provider evaluation for gold price and FX (INV-19, INV-36): licence, cost, measured freshness. Output = a provider decision record.
2. Q111–Q190 originals **[Q-gap]**: may confirm or change INV-27, INV-30.
3. Exact catalog strings for new operation namespaces, LedgerPurpose for Recognition (R04-01/02): to be fixed by the migration thread when writing the baseline change, following §10.
4. Correction/invalidation for gold operations: deferred to the shared correction architecture (G04-08).
5. Hijri dependency (INV-50) and IANA tz dependency are both blocked by OD-08; worth deciding together.
6. Implementation stays gated by Phase 3 Gates A/B (UoW) and Schema V1 approval.

---

## 10. Schema requirements for the next baseline change (after approval)

All names are proposals; the migration thread fixes final DDL. Constraint style follows Option C.

**Catalog rows**
- `account_types`: keep `gold`, `certificates`; remove `stocks`, `investment` (INV-1).
- `operation_namespaces` (D-13): gold_purchase, gold_recognition, gold_sale, gold_exchange, gold_gift_in, gold_disposal_no_proceeds (gift given/loss), certificate_purchase, certificate_interest, certificate_maturity, certificate_break, fx_conversion. Gold/certificate Genesis stays in `opening_balance` with typed detail rows.
- `transaction_type`: **no change.** Every operation above maps to expense / income / transfer shapes or multi-line journals (already required by the debt schema).
- Chart: system ledger account per (Book, currency) for **FX conversion clearing** (INV-34). System categories: Realised gold gain, Realised gold loss, Investment selling fees, Gifts received, Gifts given, Gold loss, Certificate interest, Early break penalty, Zakat.

**Gold (Position Register)**
- `gold_instruments` (form, karat class, fineness ppm/10k, unit weight for coins; frozen after first lot)
- `gold_pools` (instrument, singleton flag, costing method WAC/SPECIFIC)
- `gold_lots` (account, pool, operation ref, gross mg, net gold mg, unit count, basis components in minor units, basis method, evidence, confidence, original acquisition date + precision, zakat-wear flag)
- `gold_lot_movements` (append-only; operation ref; Δqty, Δbasis per component)
- `gold_disposal_legs` + `gold_disposal_cost_assignments` (immutable)
- `gold_proceeds_attributions`, `gold_fee_attributions` (append-only versions; actual/estimated)
- `gold_custody_locations`, `gold_custody_assignments` (append-only)
- Guard: a generic `balance_reconciliation` can never target a gold account (INV-15).
- Invariant tests: Gold Control balance = Σ remaining basis; no negative remainders; zero quantity ⇒ zero basis.

**Market data (local copies of relay data)**
- `market_price_snapshots` (price key: metal, karat, market, currency, basis; value; scope shared/personal; asOf, fetchedAt, recordedAt; supersedes)
- `market_price_observations` (append-only outcome log)
- `valuation_snapshots` (+ per-lot lines with every input used; immutable; approval pointer)

**Certificates**
- `certificate_contracts` (account 1:1, bank, product, kind, principal, start, maturity, payout frequency, payout account, auto-renew flag, state incl. matured_awaiting_settlement, renewed_from)
- `certificate_rate_schedule` (contract, effective date, rate as scaled integer; versioned)
- Expected interest = Scheduled Money projection (no table); actual interest = income transaction linked to the contract.

**FX**
- `fx_rate_snapshots` (base, quote, kind, rate scaled integer + scale, source, asOf, fetchedAt)
- `fx_conversions` (operation ref, from amount/currency, to amount/currency, effective rate, fee ref)

**Net Worth / Bridge** — no source tables; optional `net_worth_period_snapshots` (frozen monthly figure + bridge + inputs).

**Zakat**
- `zakat_settings` (Book: nisab basis, annual date, Hijri offset, debt-deduction rule)
- `zakat_hawl_records` (start, end, method)
- `zakat_calculation_snapshots` (+ lines: asset/debt, value, price/FX used, included flag, reason)
- Payment links to snapshot via an optional reference on the expense operation.
