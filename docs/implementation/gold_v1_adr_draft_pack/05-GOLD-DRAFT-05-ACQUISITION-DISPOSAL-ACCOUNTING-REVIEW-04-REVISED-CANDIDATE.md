# GOLD-DRAFT-05 — Acquisition, Recognition, Disposal & Accounting

**Status:** Proposed — revised candidate after owner-approved Review 04 direction  
**Date:** 2026-11-28  
**Official ADR number:** TBD  
**Implementation status:** Not authorized; financial operation integration blocked by Foundation gates

## 1. Context

Gold purchase, Genesis opening, later recognition of pre-existing holdings, and sale affect cash and the carrying amount differently. Every executed financial effect must be represented through FinancialOperationEngine and the shared Ledger boundary.

## 2. New Purchase — actual acquisition

A new purchase is a real acquisition operation with an actual cash/bank funding leg. The accepted invoice total is the source of Book Basis. The UI may suggest reference prices or detect arithmetic inconsistencies, but a suggestion must not silently populate Book Basis. The user explicitly accepts the draft before execution.

For a fully capitalized purchase amount:

- Debit Gold Control Account for total Book Basis.
- Credit the selected cash/bank Account for actual payment.
- Create the corresponding Lot and Lot Movement in the Position Register within the same Unit of Work.

Purchase costs capitalized into basis are not also posted as Investment Transaction Costs.

## 3. Pre-existing Gold — Genesis versus later Recognition

### 3.1 Existing Gold entered during Account creation — Genesis

Existing Gold entered while the Gold Investment User Account is created is included in the Account's sole Genesis Opening Balance operation, with its opening Lot details attached. The corresponding positive asset opening posts Gold Control debit / Opening Equity credit under the shared Opening Balance contract. No cash Purchase or cash movement is fabricated.

If the Account has no holdings at creation, ADR-021 still requires a single zero Genesis. The representation conflict with ADR-082's positive amount/currency detail remains open and must be resolved before implementation.

### 3.2 Existing Gold added after Genesis — Investment Position Recognition

After Genesis has been committed, pre-existing Gold is added through a distinct Gold-domain FinancialOperation named **Investment Position Recognition**. No second Genesis and no fabricated Purchase are permitted.

For positive accepted Book Basis, the approved target posting direction is:

- Debit Gold Control Ledger Account.
- Credit the existing system Ledger Account `balance_reconciliation_equity`.
- Create the recognized historical Lot(s) and append-only Lot Movement(s) in the same Position Register.

The recognition operation creates no cash/payment leg. It is independent of generic Balance Reconciliation and must not use the generic `balance_reconciliation` Transaction type/source, `ReconciliationReason`, or `reconciliation_details`.

Transaction/result record(s), Journal, Ledger Entries, Position Register effects and durable idempotency result must commit atomically through FinancialOperationEngine. Exact persisted type/source, namespace, LedgerPurpose, basis rules and operation result cardinality remain for the new Recognition ADR.

### 3.3 Date and provenance

The Recognition financial event is recorded at the actual time the user recognizes the position in Wafferly. `OriginalAcquisitionDate` is preserved separately as lot provenance; `TrackingStartDate` is a tracking fact; `occurred_at_utc`, `local_date`, `time_zone_id` and RecordedAt follow the actual event semantics. Do not backdate the Recognition event to the old purchase date.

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

FinancialOperationEngine is the only financial writer. For each Genesis/opening, Investment Position Recognition, Purchase, and Disposal operation, the applicable Transaction/result record(s), Journal/Entries, Ledger posting, Lot/LotMovement, DisposalCostAssignment where applicable, required attribution version, and durable idempotency result must commit atomically under the approved operation contract.

No generic Balance Reconciliation may target the Gold Investment User Account / mapped Gold Control balance while it is controlled by the Position Register. Recognition remains its own domain operation. All writes share the same approved Unit of Work; no independent repository transaction or direct Ledger/Account mutation is allowed.

Recognition correction/invalidation remains deferred pending reconciliation of shared ADR-038/ADR-039 correction semantics and the Gold-specific correction design.

## 9. Acceptance criteria

- [ ] Purchase journals match the actual cash path and accepted invoice amount.
- [ ] Genesis for existing Gold is one Opening Balance operation; no cash movement is invented.
- [ ] Later pre-existing Gold uses Recognition, not a second Genesis or fabricated Purchase.
- [ ] Recognition posts Gold Control debit / `balance_reconciliation_equity` credit for accepted Book Basis with Lot effects in the same Unit of Work.
- [ ] Generic Balance Reconciliation is blocked for Position Register-controlled Gold balances.
- [ ] Book Basis movement equals Gold Control Ledger movement.
- [ ] DisposalCostAssignments reconcile to total Book Basis relief.
- [ ] Proceeds and fee attribution totals equal operation totals.
- [ ] Estimated attribution cannot be presented as actual.
- [ ] Attribution-only changes do not alter the Ledger.
- [ ] Changes to actual operation totals route through the approved Correction Architecture.
- [ ] No financial write bypasses FinancialOperationEngine.
