# GOLD-DRAFT-05 — Acquisition, Disposal & Accounting

**Status:** Proposed — owner-directed ADR draft  
**Date:** 2026-11-27  
**Official ADR number:** TBD  
**Implementation status:** Not authorized; financial operation integration blocked by Foundation gates

## 1. Context

Gold purchase, opening, and sale affect cash and the carrying amount differently. Their user flows may be simple, but every executed financial effect must be represented through the shared FinancialOperationEngine and Ledger.

## 2. Purchase

A new purchase is a real acquisition operation with a cash funding leg. The accepted invoice total is the source of Book Basis. The UI may suggest reference prices or detect arithmetic inconsistencies, but a suggestion must not silently populate Book Basis. The user explicitly accepts the draft before execution.

For a fully capitalized purchase amount:
- Debit Gold Control Account for total Book Basis.
- Credit the selected cash/bank Account for the actual payment.
- Create the corresponding Lot and LotMovement in the Position Register within the same Unit of Work.

Purchase costs capitalized into basis are not also posted as Investment Transaction Costs.

## 3. Opening

Opening is governed by GOLD-DRAFT-04. It creates the Gold asset carrying amount against Opening Balance Equity without cash movement.

## 4. Disposal operation

One FinancialOperation may contain multiple Disposal Legs, one per Pool. Each leg identifies the Pool, quantity disposed, costing result, and its own Register-level attribution. The FinancialOperation remains the accounting aggregation boundary.

The Ledger records operation-level total proceeds, total Book Basis relieved, total realized gain/loss, and total disposal costs. Per-Pool detail is preserved in the Position Register and must sum exactly to the operation totals.

### Example A — Selling fees withheld from source proceeds

Gross Proceeds = 60,000; Book Basis consumed = 50,000; Selling Fees = 500; net cash received = 59,500.

- Dr Cash 59,500
- Dr Investment Transaction Costs 500
- Cr Gold Control Account 50,000
- Cr Realized Investment Gain 10,000

The entry balances at 60,000. Net Realized Profit projection = 10,000 − 500 = 9,500.

### Example B — Selling fees paid from a different cash Account

Gross Proceeds = 60,000; Book Basis consumed = 50,000; Selling Fees = 500; Cash A receives proceeds; Cash B pays the fee.

- Dr Cash A 60,000
- Dr Investment Transaction Costs 500
- Cr Gold Control Account 50,000
- Cr Realized Investment Gain 10,000
- Cr Cash B 500

The entry balances at 60,500. Net Realized Profit projection remains 9,500.

Both journal shapes are valid, depending on actual payment mechanics. Do not record only net proceeds and also separately debit the fee if that would double count the cash movement.

## 5. Investment Transaction Costs scope

For Gold V1, this account is limited to direct disposal costs such as selling fees or direct sale execution charges. Broker/trading commissions should be handled in the relevant specialized asset domain when Stocks/ETFs are designed; do not assume all investment products share one fee lifecycle.

- Capitalized purchase charges remain in Book Basis.
- Storage and insurance are ordinary recurring operating expenses.
- Costs must be recorded exactly once.

## 6. Proceeds Attribution and Fee Attribution

These are different from DisposalCostAssignment:

| Record | Nature | Rule |
|---|---|---|
| DisposalCostAssignment | Financial history | Immutable quantity and Book Basis assignment from Lot(s) to a Disposal Leg |
| ProceedsAttribution | Analytical attribution | Append-only versions; split of operation gross proceeds across Pool legs |
| FeeAttribution | Analytical attribution | Append-only versions; split of operation fees across Pool legs |
| Planning Allocation | Planning intent | Owned by Planning Engine; never reused as Gold disposal assignment |

If the user knows proceeds by Pool, record them directly. If the user enters only one operation-level total, the application may create an Estimated Proceeds Attribution proportional to each Pool's qualified Local Dealer Buyback reference value at the disposal time. Each leg is marked Estimated. If a required Pool has no qualified reference price, do not distribute automatically; ask the user to enter the split.

Shared fees may be attributed directly when tied to a leg; otherwise allocate by the agreed proportional basis and use deterministic Largest Remainder. The original attribution version is retained.

If actual per-Pool proceeds/fees become known later but the operation-level totals are unchanged, create a new analytical attribution version and do not change Ledger. If operation-level gross proceeds or fees change, it is a financial correction and must use the shared Correction Architecture.

## 7. Realized and net realized reporting

- Realized Investment Gain/Loss in Ledger is calculated at FinancialOperation level: total gross proceeds minus total Book Basis relieved.
- Investment Transaction Costs is a separate expense line.
- Net Realized Profit is a projection: operation-level Realized Gain/Loss less attributed disposal costs.
- Per-Pool realized analytics depend on ProceedsAttribution/FeeAttribution and must identify whether each attribution is actual or estimated.
- Correcting analytical attribution without changing totals must not alter posted Ledger entries.

## 8. Atomicity and ownership

FinancialOperationEngine is the only financial writer. For each purchase/opening/disposal, Journal/entries, Transaction/effect records, Lot/LotMovement, DisposalCostAssignment, required attribution version, and durable idempotency result must commit atomically as required by the operation contract. This is a target requirement; current Foundation gates remain open.

## 9. Acceptance criteria

- [ ] Both journal examples balance and match the real cash path.
- [ ] Book Basis movement equals Gold Control Ledger movement.
- [ ] DisposalCostAssignments reconcile to total Book Basis relief.
- [ ] Proceeds and fee attribution totals equal operation totals.
- [ ] Estimated attribution cannot be presented as actual.
- [ ] Attribution-only changes do not alter the Ledger.
- [ ] Changes to actual operation totals route through general Correction.
- [ ] No financial write bypasses FinancialOperationEngine.
