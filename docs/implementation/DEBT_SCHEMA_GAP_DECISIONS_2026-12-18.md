# Debt Engine — Schema Gap Decisions before the Phase 3 Baseline

**Status:** Proposed (rev 1.1: migration-thread notes on OD-06, exact-key lookup, G8 columns), awaiting owner approval. Items marked **[Waiting for source]** stay open until the original files are uploaded and checked.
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

**[Waiting for source]** ChatGPT reports owner-approved directions (2026-11-20): one logical settlement can be funded by several accounts, including a credit card; card-to-card allowed (no self-settlement); no second purchase expense; transfer shape with its own classification; funding fees separate and linked; whole-operation correction. Requirement for the schema (to be checked against the originals): settlement identity, one beneficiary liability, one or more funding legs (account, amount to beneficiary, amount charged to source, linked fee), deterministic leg identity, durable receipt, same Book and currency, beneficiary ≠ funding account, atomic whole correction.
- Credit-limit check on card-funded settlement: **warning, not a block**. If the bank actually charged the card, the movement happened and must be recordable.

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

## G9. Historical financing settlements (ADR-084)

**[Waiting for source]** for ADR-085 (provisional) and the existing-debt onboarding gate status. From ADR-084 (accepted, in project files): installments paid before onboarding are recorded as history with their own provenance (external historical), never as new transactions or ledger effects, and are kept distinct from in-app payment allocations. Due/overdue is derived from an as-of date, never stored. The ADR-055 future-installment allocation conflict must be reconciled with the originals before the schema locks.

## G10. Status hygiene for the schema requirements file

Rev 5 of the schema requirements file cites the accepted versions: ADR-080 Add. 01, Financed Purchase Refund Policy, ADR-058 Add. 01, FIN-MVP Am. 02 and 03 (all accepted 2026-12-18), Safe to Spend rev 3 (accepted 2026-12-18), loan schedule input contract rev 4 (accepted 2026-12-18), and adds G1–G9.

## Files still needed (upload to the project)

- `WAFFERLY_SCHEMA_V3_TO_PRIME86_DEBT_DOMAIN_CROSSWALK_REV9_2026-12-09.md`
- `SCHEMA_V4_RECONCILED_TARGET_SPEC_PROPOSAL.md`
- `ADR-086_Owner_Decision_Record_2026-11-20.md` and `ADR-086_R2_Proposed.md`
- ADR-085 (provisional), under its real file name
- `MIGRATION_GATE_STATUS(6)_existing_debt_onboarding.md` (or its .diff)
- `GENERIC_DEBT_D2_RESOLUTIONS_AND_D3_SCOPE.md`, `GENERIC_DEBT_D4_PERSONAL_DEBT_MODULE.md`, `GENERIC_DEBT_D5_POSTING_MATRIX.md` (the code archive already in project files has only the 20 code and test files, not these documents)
