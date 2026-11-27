# GOLD-DRAFT-02 — Book Basis & Cost Components

**Status:** Proposed — owner-directed ADR draft  
**Date:** 2026-11-27  
**Official ADR number:** TBD  
**Implementation status:** Not authorized

## 1. Context

Gold V1 needs one authoritative accounting carrying amount and a detailed per-Lot explanation of how that amount was formed. Book Basis must not be confused with market value, estimated lifetime acquisition value, or the physical quantity of gold.

## 2. Decision

**Book Basis** is the remaining capitalized carrying amount for Gold Lots. It is owned financially by the Ledger Gold Control Account and explained operationally by the Position Register.

- The Ledger carries Book Basis only; it does not carry current market value.
- The Position Register stores the initial cost components per Lot and derives remaining components from append-only movements.
- Book Basis is not remeasured by price changes.
- No mark-to-market postings are permitted.
- Net Worth valuation replaces Book Basis with the applicable Market Value; it never adds both.

## 3. Basis composition

For a new purchase, the source of truth is the actual accepted invoice total. The Register retains the components separately where known:
- Metal purchase value.
- Making charge or premium.
- Stamp, tax, or duty actually charged.
- Other explicit purchase charges eligible for capitalization under the approved Gold policy.

Gold V1 treats the agreed direct purchase components as capitalized in Book Basis. The Ledger sees their sum. A component is not posted again to Investment Transaction Costs if it has already been capitalized.

For jewelry, Gross Weight, non-gold component weight, Net Gold Weight, and the Book Basis components remain distinct. A gemstone or non-gold component must not be treated as gold quantity.

## 4. Basis movement and consumption

A Lot's remaining Book Basis changes only through an accepted LotMovement associated with a financial operation or an approved correction mechanism.

- Partial WAC consumption allocates each cost component proportionally across the Lots in the Pool.
- Rounding is explicit and deterministic. Use Largest Remainder across the amounts being allocated; final depletion consumes each remaining component exactly, leaving no residual basis on a zero-quantity Lot.
- No negative quantity or negative remaining component is permitted.
- A zero-quantity Lot must have zero remaining Book Basis.
- A later market-price movement never changes Book Basis.

## 5. Distinct concepts that must never be conflated

| Concept | Meaning | Financial effect |
|---|---|---|
| Book Basis | Capitalized carrying amount of remaining gold | Ledger/Position Register reconciliation |
| Market Value | Current qualified valuation from quantity and price evidence | Projection only; no Ledger journal |
| Historical Cost Basis | Information about original historical acquisition cost, actual/declared/estimated | Analytical Annotation unless explicitly selected at Opening |
| Deemed Opening Basis | Value assigned when tracking starts because original cost is unknown | Opening financial operation against Opening Equity; no cash movement |
| Selling Fees | Direct costs of disposal | Separate Investment Transaction Costs expense |
| Storage/Insurance | Recurring holding costs | Ordinary operating expenses, not disposal transaction costs |

## 6. No double counting

- Making, stamp, taxes, and eligible purchase charges capitalized in Book Basis do not also enter Investment Transaction Costs.
- Selling fees are not added to Book Basis.
- Storage and insurance are not automatically capitalized in Gold V1; they are operating expenses.
- Unrealized P/L compares Market Value against remaining Book Basis and is a projection.
- Realized Gain/Loss uses the Book Basis actually assigned to the disposed quantity.

## 7. Rationale

The separation provides a stable carrying amount for accounting, permits market valuation to change independently, and prevents price updates from rewriting accounting history. Per-component preservation supports proportional WAC consumption and auditability.

## 8. Dependencies

- ADR-034 exact Money/Decimal arithmetic.
- ADR-081 currency minor-unit persistence and separate asset-quantity precision.
- ADR-082 Book/currency-scoped Ledger balance authority.
- General Journal posting and rounding policy.
- Multi-Currency rules for account currency and transaction currency.

## 9. Acceptance criteria

- [ ] Purchase invoice total reconciles to capitalized basis components.
- [ ] Component allocation survives partial and final depletion.
- [ ] No capitalized purchase component is double-posted to Investment Transaction Costs.
- [ ] Market valuation changes cannot alter Book Basis or posted journals.
- [ ] Every currency conversion/rounding used in a posting is explicit and domain-authorized.
