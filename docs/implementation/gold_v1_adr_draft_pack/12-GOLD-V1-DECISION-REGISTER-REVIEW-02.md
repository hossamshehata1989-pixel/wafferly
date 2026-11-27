# Wafferly Gold V1 — Decision Register

**Review:** 02  
**Prepared:** 2026-11-27  
**Basis:** Uploaded `docs(4).zip` snapshot and owner-approved Gold V1 directions available in this conversation  
**Authority:** Consolidated design-decision tracker only; not a canonical ADR, schema approval, or implementation authorization  
**Supersedes for review purposes:** `12-GOLD-V1-DECISION-REGISTER.md` (original retained unchanged)

## 1. State vocabulary

- **Owner-approved direction:** The product/domain direction was explicitly agreed. It still requires canonical ADR reconciliation and does not override an existing accepted shared ADR.
- **Approved with conditions:** The direction is agreed, but provider, currency, accounting, legal, or Foundation dependencies remain open.
- **Open compatibility decision:** The proposed behavior conflicts with or is not fully determined by an existing shared contract; no implementation interpretation is approved.
- **Deferred:** Requirements are captured, but the mechanism or policy is intentionally not decided.
- **Rejected:** The design must not be used for Gold V1.

## 2. Owner-approved Gold V1 directions

| ID | Decision | State | Draft(s) | Review 02 note |
|---|---|---|---|---|
| G01 | Ledger carries Book Basis; Valuation carries Market Value; Net Worth substitutes Market Value for Book Basis and never adds both | Owner-approved direction | 02, 07 | Retain; no mark-to-market posting |
| G02 | Gold Position Register is a quantity/cost subledger, not a second GL | Owner-approved direction | 01 | Retain, subject to Account/Ledger mapping clarification |
| G03 | Original Lots are immutable; LotMovements are append-only | Owner-approved direction | 01, 03 | Retain; no in-place historical rewrite |
| G04 | PoolId is explicit and fixed when the Lot is created; karat alone is insufficient for pool identity | Owner-approved direction | 03 | Retain |
| G05 | WAC is default for homogeneous fungible pools; separately identified pieces use Specific ID; FIFO is deferred | Owner-approved direction | 03 | Retain |
| G06 | Deemed-basis and actual-purchase Lots may share a homogeneous WAC Pool; basis provenance remains per Lot | Owner-approved direction | 03, 04 | Retain, with evidence/basis method kept distinct |
| G07 | Book Basis components remain separately explainable; agreed purchase cost components are capitalized | Owner-approved direction | 02 | Retain subject to exact posting/fee policy |
| G08 | No mark-to-market Ledger entries | Owner-approved direction | 02, 07 | Retain |
| G09 | Existing Gold is not recorded as a fake current purchase or cash movement | Owner-approved direction | 04 | Retain, but the opening lifecycle must comply with ADR-021's single Genesis operation |
| G10 | TrackingStartDate, OriginalAcquisitionDate, and RecordedAt are distinct dates | Owner-approved direction | 04 | Retain; original-date precision must not invent a day |
| G11 | Estimated Historical Metal Value is an annotation/estimate, not actual purchase cost, and does not rewrite historic financial records | Owner-approved direction | 04, 08 | Retain; label source, coverage, confidence, method and date precision |
| G12 | DisposalCostAssignment is immutable and distinct from Planning Allocation | Owner-approved direction | 03, 05, 09 | Retain |
| G13 | One FinancialOperation may contain multiple disposal legs, one per Pool | Owner-approved direction | 05 | Retain subject to shared operation/journal contract |
| G14 | Realized gain/loss is posted at operation level; per-Pool proceeds/fee split is analytical Register attribution | Owner-approved direction | 05 | Retain subject to General Ledger/Journaling compatibility |
| G15 | Selling fees are distinct from capitalized acquisition costs and recurring operating expenses | Owner-approved direction | 02, 05 | Retain; exact account/posting mapping still required |
| G16 | Price qualification is purpose-specific; Local Dealer Buyback is the default Gold Net Worth pricing basis | Owner-approved direction | 06, 07 | Retain; provider/source terms and freshness still conditional |
| G17 | Initial purchase/opening inputs may be suggested, but Book Basis is not silently populated; explicit user acceptance is required | Owner-approved direction | 04, 05, 06 | Retain |
| G18 | Gold homepage uses centrally retrieved prices, not independent provider requests per user or Lot | Owner-approved direction | 06 | Retain; provider licence, cache and quota remain conditions |
| G19 | Shared prices and user-specific prices are separate scopes; a personal price never changes a shared price | Owner-approved direction | 06, 07 | Retain |
| G20 | PriceSnapshot records meaningful quote-value changes; PriceObservation records fetch/verification attempts and outcomes | Owner-approved direction | 06 | Retain; no daily duplicate snapshot solely as heartbeat |
| G21 | Confirmed, Personal and Extended are views over one evidence-rich ValuationSnapshot model | Owner-approved direction | 07, 08 | Retain; views are not separate financial truths |
| G22 | Closed historical valuation evidence is locally reproducible; later revisions do not mutate closed snapshots | Owner-approved direction | 08 | Retain; use explicit version/revaluation linkage |
| G23 | Custody is physical-location metadata, not automatically a financial Account | Owner-approved direction | 01, 09 | Retain; custody must not become a second balance authority |
| G24 | Return Since Tracking and Estimated Lifetime Return are distinct displayed metrics; Estimated Lifetime Return is clearly marked as an estimate when based on historical metal-price evidence | Owner-approved direction | 04, 07, 08 | Added in Review 02. Exact formulas/denominators and cash-flow treatment are not yet specified |
| G25 | Where documented invoice cost is available, invoice-based return is shown separately from any estimated historical-metal-value return | Owner-approved direction | 04, 07 | Added in Review 02. Never label estimated historical metal value as actual invoice cost |

## 3. Approved with conditions

| ID | Decision | Conditions / dependency | Draft(s) |
|---|---|---|---|
| C01 | Automatic centralized price ingestion in Gold V1 | Select provider; verify licence permits caching, display, redistribution and historical retention as needed; approve cost/quota and operational fallback | 06 |
| C02 | Shared price/cache reuse across users | Provider terms explicitly permit it; never upload user holdings, transactions or personal quote context to shared price retrieval | 06 |
| C03 | Quote freshness uses expected missed cycles N plus an absolute age cap C | Select provider and cadence first; calibrate numeric values from actual delivery/failure behavior, not invented constants | 06, 07 |
| C04 | Same-karat or pure-24K derived pricing | Price unit and weight unit must match; fine-weight and same-karat formulas cannot be mixed; derived quote is labelled and source-qualified | 06, 07 |
| C05 | Personal valuation may use latest explicitly accepted user-specific quote | Store scope, asOf, provenance and acceptance; never silently replace it with a shared quote | 06, 07 |
| C06 | Estimated Historical Metal Value | Require qualified/licensed historical series, method, coverage, confidence and date precision; year-only evidence must not imply a precise date | 04, 08 |
| C07 | Multi-Pool sale proceeds/fee attribution | Require explicit totals; estimated attribution only with qualified price evidence for every relevant Pool; all allocations reconcile to operation totals | 05 |
| C08 | Operation-level Ledger realization | Shared General Ledger/Journaling model must support both cash-fee shapes and operation-level totals without double posting | 05 |
| C09 | Read-side FX conversion of local Gold Market Value | Canonical Multi-Currency policy must define approved ExchangeRateSnapshot, source, side, timestamp, freshness and historical reproduction | 07 |
| C10 | Gold Control Account currency/cardinality | Resolve Investment User Account → Ledger Account mapping and Book/currency cardinality against ADR-082 and the canonical currency policy; do not infer one control account per Book/currency | 01, 07 |
| C11 | Display return metrics using historical market evidence | Define formula, base amount, cash-flow handling, partial disposal handling and annualization label; keep estimated/invoice-based metrics distinct | 04, 07, 08 |

## 4. Open compatibility decisions — no implementation assumption

| ID | Question | Why it is open | Required resolution | Draft(s) |
|---|---|---|---|---|
| O01 | How does a Gold Investment User Account map to its Ledger Account and Position Register? | `investments.md` says Investment Accounts are real Accounts; ADR-082 requires distinct User Account/Ledger Account identities and mapping. Draft-01 does not fully define mapping cardinality or Register ownership scope. | Define one-to-one/shared cardinality, portfolio ownership, Book/currency scope and reconciliation path before accepting Draft-01. | 01 |
| O02 | How is pre-existing Gold added after a Gold Account's zero Genesis Opening Balance has already been committed? | ADR-021 requires exactly one Genesis Opening Balance Financial Operation per Account, including a zero opening. Draft-04 currently says existing Gold enters through an Opening Operation without defining this sequence. | Resolve create-time existing Gold, later onboarding after zero Genesis, and further historical holdings without silently creating a second Genesis or fake purchase. If needed, amend the shared Opening Balance contract explicitly. | 04; possibly shared ADR amendment |
| O03 | What is the canonical Multi-Currency ADR and approved Gold currency scope? | Project Rules P0-01 is a Review Candidate; its ADR-012 label conflicts with the actual ADR-0012 file title. P0-04/P0-05/P0-06 prohibit assuming FX/cross-currency execution. | Retrieve/create/approve correct currency authority; explicitly decide initial Gold account currency scope and read-side FX display policy. | 01, 07 |
| O04 | What exactly is the authoritative ADR number/title for Investment Domain? | Approved `docs/domains/investments.md` exists, but Project Rules labels it ADR-010 while the actual ADR-0010 file is Financial Transaction Record. | Reconcile domain document and ADR namespace before adding references or amendments. | 01 and all dependent drafts |
| O05 | Which exact accepted single-writer ADR identifier should be cited? | `ADR-007 Financial Engine is the only writer...` filename has an `ADR-0012` heading; ADR-075/082 refer to ADR-007. | Canonical title/number/path reconciliation; do not rename or renumber from this review alone. | 01, 05 and all financial drafts |

## 5. Deferred

| ID | Topic | Reason | Draft(s) |
|---|---|---|---|
| D01 | Gold correction mechanics / historical WAC cascade | Shared Correction Architecture must define source correction, downstream disposals, replay and atomicity; no Gold correction mechanism is approved | 10 |
| D02 | Correction of consumed Lot basis / previously realized results | Requires shared counter-account, prior-period and restatement policy | 10 |
| D03 | Final Gold Control Ledger Account cardinality per Account / Book / currency | Depends on O01 and O03; keep open rather than choosing a per-Book or per-currency design prematurely | 01, 07 |
| D04 | Cross-currency Gold purchase/sale cash legs | Current reviewed contract is single-amount/single-currency; no approved FX operation contract | 05, 07 |
| D05 | Multiple market-price providers and automated source arbitration | V1 starts with one provider; license, cost and quality must be proven first | 06 |
| D06 | Exact provider refresh schedule, N/C thresholds and monthly budget | Provider/cadence/pricing not selected | 06 |
| D07 | Permanent personal-price haircut/offset | Separate valuation policy not approved | 06, 07 |
| D08 | FIFO costing | V1 uses WAC for homogeneous pools and Specific ID for identified pieces | 03 |
| D09 | Gemstone appraisal, making-charge recovery, collectible/numismatic premium and item-specific NRV | Beyond base-metal Gold V1 valuation | 07 |
| D10 | XIRR/TWR | Advanced performance methodologies remain outside V1 | 07 |
| D11 | Restated WAC results for historical disposals | Requires shared Correction Architecture and prior-period policy | 10 |

## 6. Explicitly rejected for Gold V1

| ID | Rejected design | Reason |
|---|---|---|
| R01 | Use Book Basis as fallback Market Value in Confirmed Net Worth | Historical cost is not current market value and would fabricate valuation certainty |
| R02 | Add Book Basis and Market Value together in Net Worth | Double-counts the same investment asset |
| R03 | Create mark-to-market Journal Entries | Price evidence changes valuation, not cash/financial operations |
| R04 | Fetch provider price independently per user or Lot | Amplifies provider cost/quota and duplicates shared market evidence |
| R05 | Let a user-specific price update a shared quote | Cross-user contamination |
| R06 | Silently overwrite a personal quote when a newer shared quote arrives | Personal quote evidence may reflect a different dealer/offer/context |
| R07 | Create daily duplicate PriceSnapshots solely as a heartbeat | PriceObservation records fetch/freshness attempts without redundant value snapshots |
| R08 | Derive Pool identity dynamically after Lots exist | Silent regrouping changes WAC history and disposal lineage |
| R09 | Treat an old receipt as a current purchase cash operation | Falsifies the current Wafferly cash history |
| R10 | Use Planning Allocation as DisposalCostAssignment | Different purpose, ownership and immutability semantics |
| R11 | Introduce a Generic Investment Engine based on Gold-only evidence | Overgeneralizes before other investment classes are reviewed |
| R12 | Create a second Gold Ledger, shadow balance, or cash-like Account per Lot | Duplicates financial truth and conflicts with Accounts/Ledger authority |
| R13 | Perform implicit FX or aggregate unlike currencies without an approved conversion | Conflicts with the reviewed currency/ledger boundary |

## 7. Foundation and implementation gate (snapshot status)

The latest dated evidence in the uploaded archive is `D1_Restored_Prime_Reconciliation_Matrix_2026-11-27_AMENDED_D8_ME_SESSION.md`:

| Item | Status in source snapshot |
|---|---|
| Gate A — atomicity | OPEN |
| Gate B — durable idempotency | OPEN |
| Gate C — target compatibility | PARTIALLY VALIDATED |
| D5 Financial Operations integration | BLOCKED |
| Schema V1 | NOT APPROVED |
| Current application store | Hive remains current until approved Drift cutover |

This register does not close a Foundation gate, approve a schema, authorize Gold financial operations, or claim implementation/test completion.

## 8. Change history for Review 02

- Corrected the ADR-015 source status: `ADR-0015-Financial Corrections.md` exists and is Accepted.
- Added O01 to make the Investment User Account ↔ Ledger Account ↔ Position Register relationship explicit.
- Added O02 to expose the ADR-021 single-Genesis conflict/compatibility question for later onboarding of existing Gold.
- Added O03/O04/O05 to isolate the unresolved ADR-010, ADR-012, and single-writer ADR identity references.
- Added G24/G25 for Return Since Tracking, Estimated Lifetime Return, and separate invoice-based return presentation. Calculation formulas remain open.
- Updated Foundation status to the latest 2026-11-27 amended D1 evidence.
- Preserved all prior owner-approved Gold directions unless a shared ADR creates an explicit compatibility issue; no draft was promoted to Accepted.
