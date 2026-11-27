# Wafferly Gold V1 — Decision Register

**Review:** 03  
**Prepared:** 2026-11-27  
**Basis:** Uploaded `docs(5).zip`, accepted ADR source texts, Reviews 01/02, and explicit owner approval in this conversation.  
**Authority:** Owner-approved Gold V1 design-decision tracker; not a canonical ADR, schema approval, or implementation authorization.  
**Supersedes for review purposes:** `12-GOLD-V1-DECISION-REGISTER-REVIEW-02.md` (Review 02 retained unchanged).

## 1. State vocabulary

- **Owner-approved direction:** Explicitly approved Gold product/domain behavior.
- **Owner-approved architecture resolution — Review 03:** Explicitly approved by the owner on 2026-11-27 for Gold V1. It does not amend accepted shared ADRs and is not implementation authorization.
- **Approved with conditions:** Direction agreed, with accounting, currency, provider, schema or Foundation dependencies still open.
- **Open compatibility decision:** Shared contracts do not fully define the behavior; no implementation assumption is allowed.
- **Deferred:** Requirements captured, mechanism/policy intentionally not decided.
- **Rejected:** Must not be used for Gold V1.

## 2. Owner-approved Gold V1 directions

| ID | Decision | State | Draft(s) | Review 03 note |
|---|---|---|---|---|
| G01 | Ledger carries Book Basis; Valuation carries Market Value; Net Worth substitutes Market Value for Book Basis and never adds both | Owner-approved direction | 02, 07 | No mark-to-market posting |
| G02 | Gold Position Register is a quantity/cost subledger, not a second GL | Owner-approved direction | 01 | Register is now explicitly per Gold Investment User Account |
| G03 | Original Lots are immutable; LotMovements are append-only | Owner-approved direction | 01, 03 | No in-place historical rewrite |
| G04 | PoolId is explicit and fixed when the Lot is created; karat alone is insufficient for pool identity | Owner-approved direction | 03 | Retain |
| G05 | WAC is default for homogeneous fungible pools; separately identified pieces use Specific ID; FIFO is deferred | Owner-approved direction | 03 | Retain |
| G06 | Deemed-basis and actual-purchase Lots may share a homogeneous WAC Pool; basis provenance remains per Lot | Owner-approved direction | 03, 04 | Keep evidence/basis method distinct |
| G07 | Book Basis components remain separately explainable; agreed purchase cost components are capitalized | Owner-approved direction | 02 | Final posting/fee policy remains conditional |
| G08 | No mark-to-market Ledger entries | Owner-approved direction | 02, 07 | Market price changes are valuation inputs only |
| G09 | Existing Gold is not recorded as a fake current purchase or cash movement | Owner-approved direction | 04 | Lifecycle is now split between Genesis-at-creation and later Investment Position Recognition |
| G10 | TrackingStartDate, OriginalAcquisitionDate, and RecordedAt are distinct dates | Owner-approved direction | 04 | Do not invent day precision from year-only evidence |
| G11 | Estimated Historical Metal Value is an annotation/estimate, not actual purchase cost, and does not rewrite historic financial records | Owner-approved direction | 04, 08 | Label source, coverage, confidence, method and date precision |
| G12 | DisposalCostAssignment is immutable and distinct from Planning Allocation | Owner-approved direction | 03, 05, 09 | Retain |
| G13 | One FinancialOperation may contain multiple disposal legs, one per Pool | Owner-approved direction | 05 | Subject to shared operation/journal contract |
| G14 | Realized gain/loss is posted at operation level; per-Pool proceeds/fee split is analytical Register attribution | Owner-approved direction | 05 | Subject to shared GL/Journaling compatibility |
| G15 | Selling fees are distinct from capitalized acquisition costs and recurring operating expenses | Owner-approved direction | 02, 05 | Exact account/posting mapping open |
| G16 | Gold valuation does not silently fall back to Book Basis when Market Value is unavailable | Owner-approved direction | 07 | Confirmed valuation must expose unavailable/stale status |
| G17 | Initial purchase/opening inputs may be suggested, but Book Basis is not silently populated; explicit user acceptance is required | Owner-approved direction | 04, 05, 06 | Retain |
| G18 | PriceSnapshot is recorded when the qualified value changes; PriceObservation separately records fetch attempts/freshness | Owner-approved direction | 06, 08 | No heartbeat duplicate snapshots |
| G19 | Separate shared price evidence from user-specific price evidence | Owner-approved direction | 06 | No cross-user contamination |
| G20 | Confirmed, Personal and Extended valuation views remain distinguishable | Owner-approved direction | 07 | Do not collapse evidence tiers |
| G21 | Gold valuation snapshots are derived outputs and do not create Ledger entries | Owner-approved direction | 06, 07, 08 | Revaluation is not a financial operation |
| G22 | Default resale-oriented valuation uses Local Dealer Buyback, distinct from Spot Bid and Actual NRV | Owner-approved direction | 06, 07 | Preserve quote-side semantics |
| G23 | Custody/location metadata is separate from Gold financial Account identity | Owner-approved direction | 01, 09 | Custody does not create financial balances |
| G24 | Return Since Tracking and Estimated Lifetime Return are separate metrics | Owner-approved direction | 04, 07, 08 | Formulas remain open |
| G25 | Where documented invoice cost exists, invoice-based return is shown separately from estimated historical-metal-value return | Owner-approved direction | 04, 07 | Never present historical estimate as actual invoice cost |
| G26 | Each Gold Investment User Account maps to exactly one dedicated Gold Control Ledger Account | Owner-approved architecture resolution — Review 03 | 01 | Same Book and account currency; Account and Ledger IDs remain distinct; Gold-specific specialization, not a universal ADR-082 cardinality rule |
| G27 | Each Gold Investment User Account owns exactly one Gold Position Register | Owner-approved architecture resolution — Review 03 | 01 | No Book-wide shared Register; all Pools/Lots remain attributable to that Account |
| G28 | Existing Gold entered during Account creation is included in that Account's sole Genesis Opening Balance operation | Owner-approved architecture resolution — Review 03 | 04 | Opening Lots and their accepted aggregate Book Basis attach to the one Genesis event; no fake cash leg |
| G29 | Pre-existing Gold added after a zero Genesis uses a distinct conceptual operation named Investment Position Recognition | Owner-approved architecture resolution — Review 03 | 04, 05 | Not a second Genesis, not a purchase, and no cash movement; exact journal/counter-account/command contract still open |
| G30 | New Gold acquired after tracking begins uses the normal Acquisition/Purchase operation and actual funding source | Owner-approved architecture resolution — Review 03 | 05 | Do not use Recognition for a genuine new purchase |
| G31 | All financial holdings/Book Basis changes go through FinancialOperationEngine | Owner-approved architecture resolution — Review 03 | 01, 04, 05 | No direct financial Register mutation; actual implementation remains gated |

## 3. Approved with conditions

| ID | Decision | Conditions / dependency | Draft(s) |
|---|---|---|---|
| C01 | Automatic centralized price ingestion in Gold V1 | Select provider; verify licence permits required caching/display/retention; approve cost/quota and fallback | 06 |
| C02 | Shared price/cache reuse across users | Provider terms permit it; never upload user holdings/transactions/personal quote context to shared price retrieval | 06 |
| C03 | Quote freshness uses expected missed cycles N plus absolute age cap C | Select provider and cadence; calibrate values from real delivery behavior | 06, 07 |
| C04 | Same-karat or pure-24K derived pricing | Match price and weight units; label derived quote and source qualification | 06, 07 |
| C05 | Personal valuation may use latest explicitly accepted user-specific quote | Store scope, asOf, provenance and acceptance; never silently replace with shared quote | 06, 07 |
| C06 | Estimated Historical Metal Value | Qualified historical series, method, coverage, confidence and date precision required | 04, 08 |
| C07 | Multi-Pool sale proceeds/fee attribution | Explicit totals; any estimate requires qualified price evidence for every relevant Pool | 05 |
| C08 | Operation-level Ledger realization | Shared General Ledger/Journaling model must support cash-fee shapes without double posting | 05 |
| C09 | Read-side FX conversion of local Gold Market Value | Canonical currency authority and ExchangeRateSnapshot semantics required; no FX financial operation implied | 07 |
| C10 | Gold Account ↔ Gold Control Ledger mapping and currency scope | Gold-specific 1:1 mapping and per-Account Register are approved; confirm target schema, same-Book/currency constraints, uniqueness and reconciliation implementation | 01, 07 |
| C11 | Return metrics using historical market evidence | Complete formula, base amount, cash-flow/partial disposal handling and annualization labels | 04, 07, 08 |
| C12 | Create-time opening Lots included with Genesis | Define exact detail-linkage and aggregated Book Basis representation consistent with ADR-021/082 | 04 |
| C13 | Later Investment Position Recognition | Operation existence/role approved; command details, equity counterpart, basis evidence and journal semantics require a separate decision | 04, 05 |

## 4. Open compatibility decisions — no implementation assumption

| ID | Question | Why it remains open | Required resolution | Draft(s) |
|---|---|---|---|---|
| O01 | How should zero-value Genesis be represented under the shared Opening Balance contract? | ADR-021 explicitly requires exactly one Genesis even at zero; ADR-082's detailed field contract says positive amount/currency. | Amend or clarify the shared contract without losing exactly-one-Genesis identity; define zero journal/entry behavior and tests. | 04; shared ADR-021/082 |
| O02 | Which Ledger Account is the counterpart for Investment Position Recognition? | Owner approved a later recognition operation, but no counterpart account was chosen. | Decide whether an existing Opening/Reconciliation Equity account is semantically valid or a dedicated recognized-position equity account is required; define debit/credit and Book scoping. | 04, 05 |
| O03 | What is the exact FinancialOperation contract for Investment Position Recognition? | Conceptual operation name approved, but no command/intent/plan/schema or idempotency contract exists in the accepted sources. | Define operation identity, affected Account, Lot details, dates, basis evidence, Journal/Entries, replay and atomicity. | 04, 05 |
| O04 | How is mixed basis provenance aggregated in a single Genesis posting? | Per-Lot basis may differ (actual/declared/deemed), while Genesis affects one mapped Gold Account. | Specify the sum, rounding/precision and audit breakdown without losing Lot-level provenance. | 02, 04 |
| O05 | What is the canonical Multi-Currency authority and V1 Gold currency scope? | Project Rules is a Review Candidate; ADR-012 is mislabelled; P0 evidence does not approve FX. | Retrieve/approve currency authority or explicitly restrict V1; never infer FX from currency scales. | 01, 07 |
| O06 | What are the final formulas for Return Since Tracking and Estimated Lifetime Return? | Two display concepts are approved, but cash-flow, partial-sale and denominator rules are not specified. | Define formulas and labels before implementation; keep invoice-based return separate. | 04, 07, 08 |
| O07 | How should Gold correction interact with consumed Lots and realized results? | ADR-015 provides generic correction boundaries, not Gold WAC cascade/restatement. | Keep correction mechanism deferred until shared correction, WAC cascade and prior-period policy are approved. | 10 |
| O08 | What is the canonical ADR number/title mapping for Investment Domain, Multi-Currency and single-writer boundary? | Project Rules and actual filenames/headings conflict. | Reconcile live canonical register/reference graph; do not infer or renumber from this snapshot. | Crosswalk |

## 5. Deferred

| ID | Topic | Reason | Draft(s) |
|---|---|---|---|
| D01 | Gold correction mechanics / historical WAC cascade | Shared Correction Architecture must define source correction, downstream disposals, replay and atomicity | 10 |
| D02 | Correction of consumed Lot basis / previously realized results | Requires counter-account, prior-period and restatement policy | 10 |
| D03 | Cross-currency Gold purchase/sale cash legs | No approved FX operation contract | 05, 07 |
| D04 | Multiple market-price providers and automated source arbitration | V1 starts with one provider | 06 |
| D05 | Exact provider refresh schedule, freshness thresholds and monthly budget | Provider/cadence/pricing not selected | 06 |
| D06 | FIFO costing | V1 uses WAC and Specific ID as defined | 03 |
| D07 | Gemstone appraisal, premium recovery and item-specific NRV | Beyond base-metal Gold V1 valuation | 07 |
| D08 | XIRR/TWR | Advanced performance methodologies remain outside V1 | 07 |

## 6. Explicitly rejected for Gold V1

| ID | Rejected design | Reason |
|---|---|---|
| R01 | Use Book Basis as fallback Market Value in Confirmed Net Worth | Historical cost is not current market value |
| R02 | Add Book Basis and Market Value together in Net Worth | Double-counts the same asset |
| R03 | Create mark-to-market Journal Entries | Price evidence changes valuation, not financial operations |
| R04 | Fetch provider price independently per user or Lot | Unnecessary provider cost/quota and duplicated market evidence |
| R05 | Let a user-specific price update a shared quote | Cross-user contamination |
| R06 | Silently overwrite a personal quote when a shared quote arrives | Different quote context/provenance |
| R07 | Create daily duplicate PriceSnapshots solely as heartbeat | PriceObservation records fetch/freshness attempts |
| R08 | Derive Pool identity dynamically after Lots exist | Silently changes WAC history and disposal lineage |
| R09 | Treat an old receipt as a current purchase cash operation | Falsifies current cash history |
| R10 | Use Planning Allocation as DisposalCostAssignment | Different purpose and immutability semantics |
| R11 | Introduce a Generic Investment Engine based on Gold-only evidence | Overgeneralizes before other asset classes are reviewed |
| R12 | Create a second Gold Ledger, shadow balance, or cash-like Account per Lot | Duplicates financial truth |
| R13 | Perform implicit FX or aggregate unlike currencies without approved conversion | Conflicts with currency/ledger boundary |
| R14 | Create a second Genesis Opening Balance for a Gold Account | Violates ADR-021's exactly-one-Genesis rule |
| R15 | Record later pre-existing Gold as a fictitious purchase or cash flow | Falsifies acquisition and cash history |

## 7. Foundation and implementation gate (uploaded snapshot)

Latest dated evidence: `D1_Restored_Prime_Reconciliation_Matrix_2026-11-27_AMENDED_D8_ME_SESSION.md`.

| Item | Status in source snapshot |
|---|---|
| Gate A — atomicity | OPEN |
| Gate B — durable idempotency | OPEN |
| Gate C — target compatibility | PARTIALLY VALIDATED |
| D5 Financial Operations integration | BLOCKED |
| Schema V1 | NOT APPROVED |
| Current application store | Hive remains current until approved Drift cutover |

This register does not close Foundation gates, approve a schema, authorize Gold financial operations, or claim runtime tests/implementation.

## 8. Review 03 change history

- Owner approved Gold-specific one-to-one mapping from each Gold Investment User Account to its dedicated Gold Control Ledger Account.
- Owner approved one Position Register per Gold Investment User Account.
- Owner approved create-time existing Gold as part of the Account's sole Genesis operation.
- Owner approved later pre-existing Gold after a zero Genesis through a distinct conceptual Investment Position Recognition operation, not a second Genesis or fake purchase/cash movement.
- Owner confirmed that new post-tracking purchases use normal acquisition semantics and all financial changes pass through FinancialOperationEngine.
- Review 02's two high-level open questions are therefore resolved at the Gold product/architecture level; shared zero-opening wording and later recognition accounting details remain open.
- No accepted shared ADR was edited or superseded; no official ADR number was assigned; no schema or implementation was authorized.
