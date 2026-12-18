# Debt Engine — Schema Gap Decisions before the Phase 3 Baseline

**Status:** ACCEPTED (rev 2 + G14) — owner approval by Hossam ("موافق"), 2026-12-18 17:07 Cairo, covering G1–G14, including the ADR-082 per-currency Temporary Debt amendment (G1), the ADR-086 D-08 amendment (G12) and the wider payment-refund scope (G11). Design only: no schema, Hive, Drift or code change is authorised; physical names and keys are decided at the schema gate.
**Date:** 2026-12-18
**Why:** The owner asked (2026-12-18) that every debt decision that affects the schema is closed before the Phase 3 baseline, so the schema is not reworked later. ChatGPT's library review (2026-12-18) and the advisor's check of `DEBT_ENGINE_SCHEMA_REQUIREMENTS_FOR_PHASE3_2026-12-18.md` rev 4 found the gaps below.
**Rule applied:** Wafferly is the financial truth: the ledger must always match reality, and every real money movement must be recordable (standing owner rule, 2026-12-18). Where one option would leave real money unrecordable, it is closed here, not offered.
**Sources checked:** ADR-082 (Accepted, project files `decisions-originals/`), ADR-050 and ADR-050-REVISED, ADR-051, ADR-069, ADR-070, ADR-073, `docs/domains/liabilities.md`, `commitments.md`, Generic Debt D1/D2/D5 docs (`feature/drift-cutover`), Debt Decision Package rev 2 (B5–B8, C5–C7, E1–E5), Saving Circle V1 Policy rev 2, Safe to Spend V1 Policy rev 3, ADR-084 updated and FIN-MVP V1.4 (project files `debt-engine/chatgpt-library-2026-12-18/`).

Nothing here authorises a schema, Hive, Drift or code change. Physical names and keys are decided at the schema gate.

## G1. Temporary Debt and currency

**Problem:** ADR-082 says one Temporary Debt account per Book. Every Account has one currency, and unlike currencies are never aggregated without an explicit conversion (ADR-082; Generic Debt Core: every account in one posting uses the operation currency). A Book that records a Temporary Debt expense in EGP and another in USD cannot do it with one account.

**Decision:** one Temporary Debt system account **per (Book, currency)**, created lazily the first time Temporary Debt is needed in that currency, together with its ledger identity, in the same transaction as the first operation (ADR-082 lazy rule unchanged). Unique key: (book_id, system_key `temp_debt_account`, currency_code). The same pattern is already used for the purchase clearing account (ADR-080 Add. 01).
- **What the user sees (owner direction, 2026-12-18 16:52 Cairo):** **one** Temporary Debt per Book, showing the amount owed in each currency (e.g. "EGP 3,000 · USD 50"). The per-currency system accounts are internal and never shown as separate accounts. Each currency is repaid from an account in that currency. Totals are never summed across currencies without an explicit FX snapshot (display-only conversion may be shown, labelled).
- "One balance per Book" (E4) becomes "one balance per Book per currency"; the read-only origin list is per account.
- Settlement uses an account in the same currency. If the user really paid a USD Temporary Debt from an EGP account, it is recorded as an explicit currency exchange into a USD account followed by the settlement, never as one mixed-currency posting. If V1 has no currency exchange operation, that is an operation gap for the engine, not a schema change here.
- Base-currency-only is rejected: a foreign-currency shortfall would either be unrecordable or need an invented conversion.

- Lazy creation uses an **exact-key lookup** on (Book, currency) inside the operation's transaction, the same rule Step 4b uses for the Opening Balance Equity ledger account: find exactly one or create exactly one, never guess or reuse another currency's account. Needs an `account_types` catalog row and D-13 namespace rows for Temporary Debt origination and settlement, added only through the approved baseline change (migration thread, 2026-12-18).
- **History-only imports (OD-06, owner decision 2026-12-18 16:24 Cairo):** imported rows dated before an account's Tracking Start are history only (no Transaction, Journal, Ledger or balance effect) and can **never** originate Temporary Debt. An import-time shortfall never creates Temporary Debt automatically; the user resolves it or explicitly confirms the borrowing (E1).

**Needs:** ADR-082 Addendum (cardinality per Book and currency). The rest of ADR-082 is unchanged.

## G2. Temporary Debt planned repayment (for Safe to Spend)

**Decision:** a planned repayment is a **Commitment** (one-off or recurring) of kind *Temporary Debt repayment*, linked through a DebtSourceRef to the Temporary Debt account of its Book and currency. Priority is locked **Must**. No new table, no stored amount anywhere else.
- Safe to Spend deducts the smaller of the planned amount and the current outstanding balance, re-read from the ledger.
- The occurrence never posts money. It is completed only by a real settlement operation (E3); a partial settlement leaves the remainder open.
- Creating the Commitment never creates Temporary Debt (commitments.md).

## G3. Older Temporary Debt text in liabilities.md

`docs/domains/liabilities.md` says "only one Temporary Debt account exists, fixed ID temp_debt_account" and describes a "Debt Cycle" configuration that is archived at zero. Both are superseded: the account is per Book (ADR-082) and per currency (G1); there is no separate Debt Cycle record. Open/settled is derived from the ledger balance. liabilities.md gets a superseded note when the docs branches are reconciled.

## G4. Credit card statement record

**Problem:** A1 and Safe to Spend use the statement balance, preferring the amount the user enters from the real bank statement. ADR-073 says no closed statement is persisted yet; ADR-050 describes a statement with stable identity but no fields.

**Decision:** a **card statement** product record (non-financial period record, ADR-050), one per card and billing cycle:
- Identity: Book, card account, stable cycle key (card + period), unique.
- Dates: cycle start, closing date, payment due date (derived per ADR-050/ADR-046 at close).
- **Calculated statement amount** at close (ADR-050/ADR-069, installment contributions included once) and calculated minimum due (ADR-073 estimate), currency.
- **Bank-entered figures** kept separately and append-only: statement amount and minimum due typed by the user from the real statement, with who/when. A correction adds a new entry; the latest one is effective. Nothing is overwritten.
- Effective amount = bank-entered if present, otherwise calculated and labelled "estimate". Same for minimum due.
- Closed statement fields never change after close (ADR-070: a later conversion does not rewrite a closed statement).
- **No stored paid amount or remaining balance.** Payments are matched to statements oldest first (ADR-073) and the unpaid remainder is derived. The card liability account stays the only balance source.
- If the bank figure differs from the calculated one, the app shows the difference and suggests checking for missing transactions. It never posts an automatic adjustment; if the user decides the books are wrong, a reconciliation with a reason is used (owner rule: no balance change without a reason).
- ADR-050 canonical text: the **-REVISED** file (it includes the ADR-069 relationship); the other copy gets a superseded note.

## G5. Paying a debt from another debt or from several sources (ADR-086)

**Sources (uploaded 2026-12-18, project files `debt-engine/originals-2026-12-18b/`):** ADR-086 Owner Decision Record 2026-11-20 (D-01…D-14 owner-approved directions) and ADR-086 R2 (Proposed). Kept as approved: one thin Liability Settlement capability, separate from ADR-051 card bill payment; beneficiaries = BNPL/installment, loan, credit card; funding = cash/liquid, bank, debit-card account (as its own asset), credit card; card-to-card allowed, never the same account; several funding legs per settlement; one logical operation identity plus deterministic leg and fee identities; `transfer` shape with its own classification (never `credit_card_charge`); no second purchase expense; funding-source fee recorded separately only when the user confirms it; later card interest is its own card event; same Book and currency, no FX; whole-operation correction only.

**Schema requirement:** settlement operation identity; one beneficiary liability with the confirmed settled amount and allocation scope/date; one or more funding legs (funding account, amount settled to beneficiary, amount charged to the funding account, linked fee transaction, external reference); deterministic leg and fee identities linked from the durable receipt; beneficiary ≠ funding account; same Book and currency on every leg; installment allocation done by the financing module against the total settled amount (ADR-055); no shadow sub-balance inside a card.

**Closed here (ADR-086 open item O-04):** the credit-limit check on a card-funded or card-to-card settlement is a **warning, not a block**. If the bank actually charged the card, the movement happened and must be recordable.

ADR-086 itself stays Proposed until its remaining technical items (exact classification value, posting directions per account pair, fee category) are fixed with the engine work; none of them changes the tables above.

## G6. Personal Debt position account lifecycle and expected date

**Decision:**
- The position account and the agreement are **never deleted**. Settled = balance zero, derived from the ledger; no stored status (B4).
- The position account never appears in the main Accounts list; the user sees agreements by person (C5), in **Open** and **Settled** sections.
- System name: "Personal debt — {person}" plus the agreement start date. The user edits the agreement label, not the account.
- While an agreement is open, new money with the same person can be added to it (a new recognition operation on the same position) or opened as a new agreement; the user chooses. A settled agreement is not reopened: new money starts a new agreement.
- Agreement, position account, ledger identity and the first operation are created in one transaction (B7, C5).
- **Expected repayment date (C6):** an optional one-off Commitment occurrence (single-occurrence rule, same as "Want to do") linked to the agreement through a DebtSourceRef, with an optional expected amount (default: the outstanding balance).
  - Money I owe: an outflow, priority locked Must; Safe to Spend deducts the smaller of the expected amount and the outstanding balance when the date is inside the cycle.
  - Money owed to me: an inflow reminder only; never added to Safe to Spend.
  - Changing the date reschedules the occurrence. A missed date is shown as late, with no financial effect. Only a real repayment or collection operation completes it; a partial one leaves it open.
- **C7 (converting old "Borrowed Money" accounts) is void:** the owner's Pre-Launch Reset means no Hive data is migrated. `moneyBorrowed` stays excluded as already decided in the migration thread.

## G7. Saving Circle account mapping

**Decision:** the receivable per share uses the existing `savingCircle` account type (asset, receivable). The liability side uses the new `savingCircleLiability` type (Saving Circle policy §12). Legacy `rosca` stays as is and is not reused for new circles.

## G8. DebtSourceRef storage (B5)

**Recommendation to the schema gate:** structured columns (module code from a governed list, source id, optional source version) plus book_id, in the link tables that need them; NOT NULL where required, with FKs wherever the target table exists in the same baseline; no serialized strings. Migration thread agrees (2026-12-18); final shape at the schema gate.

## G9. Historical financing settlements (ADR-084) — closed

- The uploaded "ADR-085 Existing Financing Onboarding" file is an **earlier draft of the same decision**; the owner later assigned it the number ADR-084 and replaced Quick/Detailed Setup with one consecutive-prefix selection (2026-11-17). Canonical: `ADR-084-…-UPDATED.md` (project files `debt-engine/chatgpt-library-2026-12-18/`). The ADR-085 file is superseded and must not be cited.
- The ADR-055 conflict is **already resolved**: ADR-055 on `feature/drift-cutover` is Accepted 2026-11-18 with the ADR-084 boundary (automatic allocation stops after overdue and due-today; future installments only by explicit selection; overpayment rejected).
- **Schema requirement (ADR-084 §2.12):** installment rows with stable identity, original due date, currency and component amounts; allocation entries per installment **per component** with provenance (`external_historical` for onboarding history, in-app for real payments), each in-app allocation linked to its payment operation; history entries create no transaction, journal or ledger effect; persisted progress state OPEN / PARTIALLY_SETTLED / SETTLED kept consistent with the allocation rows in the same transaction; due/overdue derived from an explicit as-of date, never stored; uniqueness, referential integrity and over-allocation constraints; payment + allocations + receipt in one transaction. Total-only rows allocate against the installment total (ADR-055 §6).
- Partial historical installments: balance-only fallback (ADR-084 §2.7), never marked fully paid.

## G11. Refund of a debt payment by the provider (any cause) [New]

ADR-086 D-14 and FIN-MVP V1.4 defer economic refunds of payments; FIN-MVP Amendment 03 brought in only refund-caused ones. A provider can also return a payment for other reasons (duplicate charge, payment applied by mistake). The money really comes back, so it must be recordable (standing owner rule).
**Decision:** the ADR-063 financing-payment refund (Dr receiving account / Cr liability, linked to the original payment, cumulative cap = original payment, own identity) is allowed in V1 for **any confirmed provider refund of a payment**, not only refund-caused ones. A merchant refund link is required only when the cause is a merchant refund.
**Schema effect:** the link from a payment refund to a merchant refund becomes **optional**; the link to the original payment stays required.

## G12. Settlement where only one side is confirmed [New]

ADR-086 D-08 posts nothing until both sides are confirmed and records a one-sided outcome only as an exception. If the funding card was really charged and the provider has not credited the debt yet, money has moved and the books would be wrong.
**Decision:** a confirmed one-sided outcome is recorded as what it is: the funding side is posted (e.g. card liability up), and the amount sits as **money the provider owes you** (a receivable on that provider, not a hidden clearing balance). When the provider confirms, the receivable is applied to the debt; if the provider returns the money, the receivable is collected. Nothing is posted while neither side is confirmed. This amends ADR-086 D-08.
**Schema effect:** a settlement may be in a "funding confirmed, beneficiary pending" state that links the funding leg to the provider receivable.

## G13. Commitment currency [New]

Commitments get an **explicit currency** (validated against any linked account), as SCHEMA_V4_RECONCILED_TARGET_SPEC_PROPOSAL §8 recommends. Safe to Spend, Temporary Debt repayment (per currency, G1/G2) and personal-debt expected dates (G6) all need it.

## G14. Financing contract must not be card-only (from the Rev 9 crosswalk)

The crosswalk (2026-12-09) found that the Schema v3 `financing_contracts` requires an origin credit-card charge, so it only fits card installment conversion. **Requirement:** one shared financing contract/schedule/installment capability whose origin depends on the product: card conversion (origin card charge, ADR-070), BNPL (PurchaseGroup or provider plan, ADR-080 Add. 01), loan (disbursement, no purchase origin), existing financing onboarding (ADR-084, no origin transaction). Product identity (loan vs BNPL vs card plan) stays explicit; BNPL is never stored as a loan. The card specialist tables from v3 that the baseline must keep: card profile (limit, cycle closing day, due-date rule, reminder days), statement–installment contribution link (ADR-069), conversion receipt; the card statement record of G4 joins them. No generic debt table or debt balance (crosswalk §6: excluded).

## G10. Status hygiene for the schema requirements file

Rev 5 of the schema requirements file cites the accepted versions: ADR-080 Add. 01, Financed Purchase Refund Policy, ADR-058 Add. 01, FIN-MVP Am. 02 and 03 (all accepted 2026-12-18), Safe to Spend rev 3 (accepted 2026-12-18), loan schedule input contract rev 4 (accepted 2026-12-18), and adds G1–G9.

## Source files

Uploaded and checked 2026-12-18 (`debt-engine/originals-2026-12-18b/`, SHA256SUMS.txt): ADR-086 Owner Decision Record and R2, ADR-085 draft (superseded by ADR-084), MIGRATION_GATE_STATUS(6) .diff (the .md does not exist), SCHEMA_V4_RECONCILED_TARGET_SPEC_PROPOSAL, GENERIC_DEBT D2-R, D4, D5 posting matrix. D4 and the D5 matrix match C1–C6 and G6. The reconciled target spec §5 matches G3 (no separate Temporary Debt cycle record).

Crosswalk Rev 9 received later the same day and checked: it confirms the six-product taxonomy, one debt command entry, no generic debt table or balance, and adds G14.
