# Wafferly Gold V1 — ADR Canonical Crosswalk & Dependencies

**Status:** Review artifact; not an ADR or canonical register update  
**Prepared:** 2026-11-27

## 1. Why this crosswalk exists

Gold V1 is a specialization of the approved Investment Domain, not a replacement for Waffer's Financial Foundation. It must reference the existing authority instead of duplicating it. The retrieved canonical index/register material is incomplete or stale, so this crosswalk identifies the sources that must be reconciled in the live repository before assigning final numbers.

## 2. Existing authorities to reuse or amend

| Existing authority | Retrieved status/evidence | Gold relationship | Required action |
|---|---|---|---|
| ADR-010 — Investment Domain | Project Rules baseline says Investment Domain is in scope and includes Gold, precious metals, holdings, buy/sell, cost basis, valuation and market prices; a 2026-11-26 audit references `docs/domains/investments.md` as Approved V4 but says no complete investment position/valuation model exists | Umbrella scope; Gold drafts specialize it | Verify live ADR/document and whether it needs an umbrella amendment or cross-reference only |
| ADR-012 — Multi-Currency | Project Rules baseline says multi-currency is in scope; audit evidence shows current transaction model has one amount/one currency and cross-currency transfers are unsupported | Gold valuation can read FX evidence, but multi-currency posting/account currency scope is unresolved | Retrieve and reconcile canonical ADR-012 before closing Gold Control currency cardinality or FX posting |
| ADR-021 — Financial Truth Boundary & Opening Balance Modeling | Accepted source retrieved; Opening Balance is a Financial Operation and counterpart equity is a Ledger Account | Gold Opening must be an Opening Operation, no fake cash purchase | Reference, do not duplicate or contradict |
| ADR-034 — Exact Money Representation | Accepted; Money backed by Decimal is authoritative in domain; no double arithmetic as financial truth | Basis, proceeds, fees use Money; weight/quantity precision is asset-specific | Reference; apply ADR-081 at persistence boundary |
| ADR-075 — Hive to SQLite + Drift Cutover | Retrieved accepted P0 amendment (2026-11-06): FinancialOperationEngine sole command boundary; real SQLite UoW; idempotency receipts and financial effects atomic; cutover not complete | Register and Ledger write must be atomic; price ingestion is not a financial writer | Reference; implementation blocked until gates close |
| ADR-081 — Money Persistence and Precision | Accepted 2026-11-06; integer minor units, Decimal domain arithmetic, exact conversion, limits; investment quantities/unit prices have separate precision | Gold weight and unit-price precision cannot inherit currency scale | Reference; no schema authored here |
| ADR-082 — Books, Accounts, Ledger and Balance Authority | Accepted 2026-11-06; Book/currency-scoped balances; Ledger authority after Drift cutover; append-only correction/invalidation; opening equity Ledger Account | Gold Control must reconcile within Book/currency; no fake user Account | Reference; currency-account mapping still needs live Multi-Currency check |
| ADR-015 / ADR-021 / correction sources and ADR-082 | A search found general correction language and an ADR-015 reference in ADR-082, but the exact canonical ADR-015 source was not verified in the retrieved Library set | Gold correction deferred | Retrieve the live correction ADR and shared mechanism before approving Gold correction behavior |
| ADR-004 / ADR-007 / single-writer sources | Project Rules calls ADR-004 the Financial Operation Execution Engine; older file named ADR-007 has heading ADR-0012 and is accepted as single writer in historical materials | Gold commands only through the approved single writer | Reconcile naming and canonical path; do not cite conflicting labels as if identical without verification |

## 3. Authority artifacts that must not be mistaken for live canonical truth

1. `ADR_CANONICAL_REGISTER.md` retrieved from Library says **Audit date: 2026-11-05**, and calls itself a Gate A review copy for ADR-052–066. It is stale for later register updates.
2. `ADR_CANONICAL_AUTHORITY_REGISTER_P0_REVIEW_2026-11-22.md` explicitly says it is a read-only review artifact, not an ADR, approval record, schema freeze, or implementation authorization.
3. The supplied 2026-11-22 P0 review notes that its repository snapshot excerpt could not prove all local ADR files match Library copies; it reports a Git status with 234 untracked paths and an incomplete modified-file listing.
4. The 2026-11-26 `wafferly_git_precommit_audit.txt` is a project audit snapshot, not direct access to the current live Git working tree. Its evidence should be refreshed against the actual branch/HEAD before files are installed.

## 4. Migration / Foundation status — latest retrieved evidence

The most recent relevant retrieved audit/status material reports:

| Item | Status | Meaning for Gold |
|---|---|---|
| Current app store | Hive remains source of truth | Do not claim Drift cutover |
| Gate A — Drift atomicity | OPEN | No new multi-record financial integration |
| Gate B — durable idempotency | OPEN | Gold operations cannot be safely integrated |
| Gate C — exact target compatibility | PARTIALLY VALIDATED | Target runtime/combined graph proof incomplete |
| Financial Operations integration / D5 | BLOCKED | Gold financial operations remain design-only |

Gold ADR authoring can proceed independently. Gold implementation cannot.

## 5. Recommended disposition

- Do not invent official ADR numbers in this pack.
- Do not create a new universal Investment Engine ADR that duplicates ADR-010.
- Use the Gold drafts as domain-specific proposed ADRs or amendments, based on the live index.
- Keep GOLD-DRAFT-10 Deferred and dependent on the shared Correction Architecture.
- Keep Gold Control Account currency cardinality conditional on the canonical Multi-Currency decision.
- Keep provider and pricing legal terms as a separate release gate.
- Preserve the current accepted Book/ledger and Money policies; do not redefine them in Gold documents.

## 6. Pre-installation checklist

- [ ] Exact live Git HEAD / branch obtained.
- [ ] Live ADR index and highest assigned number verified.
- [ ] ADR-010 and domain investment document reconciled.
- [ ] ADR-012 Multi-Currency source retrieved and reconciled.
- [ ] ADR-015 / correction ADR canonical source retrieved and reconciled.
- [ ] ADR-021, ADR-034, ADR-075, ADR-081 and ADR-082 cross-references verified against live paths.
- [ ] No duplicate Gold ADRs already exist.
- [ ] Final official numbering and index changes reviewed.
- [ ] Implementation gates remain separately tracked.
