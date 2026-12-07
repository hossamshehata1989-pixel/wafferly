# Wafferly Debt Domain — Documentation Correction Pack

**Revision date:** 5 December 2026
**Purpose:** Align the Generic Debt Core design documents with the owner's explicit direction that Credit Card is integrated into the shared Debt Core, and that the Debt Domain contains six product types.

## Corrected documents

1. `GENERIC_DEBT_DOMAIN_BOUNDARIES.md` — D1 v1.1. Establishes one mandatory command ingress/router for all six Debt types; defines the six specialized modules; makes Credit Card routing mandatory while preserving its specialist policies; removes the obsolete absolute ROSCA Post-MVP classification.
2. `GENERIC_DEBT_CORE_CONTRACTS_V1.md` — D2 v1.1. Replaces the old additive/compatibility-only Credit Card relationship with mandatory adapter routing, typed card-specific command variants, and a prohibition on direct UI/service bypasses.
3. `GENERIC_DEBT_D5_FINANCIAL_OPERATION_INTEGRATION.md` — D5 v1.1. Adds Credit Card Core routing to the required integration sequence and exit criteria, while keeping Personal Debt as the first new command family specified by D5.
4. `GENERIC_DEBT_ENGINE_AUDIT_D0_20261109.md` — historical audit with a dated owner-direction addendum. Historical source findings are preserved; the forward-looking recommendation that Credit Card run alongside the Core is superseded, and the prior ROSCA Post-MVP recommendation is explicitly superseded by the current six-type taxonomy and Product Scope Baseline.

## Canonical target rule

Every debt-affecting command from Credit Card, Loans, BNPL, Temporary Debt, Borrowed Money, and Rotating Savings / Saving Circle must enter through the Generic Debt Core's single command ingress and registered product adapter. The adapter keeps product semantics and prepares the correct specialist FinancialOperation. The Generic Debt Core does not own balances or post financial records. `FinancialOperationEngine` remains the only financial writer; Accounts/Ledger remain the authoritative position source.

Credit Card purchase/charge and payment/settlement remain distinct specialist commands and operations. They are not coerced into generic cash-borrowing or generic repayment postings. Credit-limit/exposure, statements, billing cycle, due dates, and card-linked financing remain specialist-owned.

Rotating Savings is a Debt Domain type. Its post-payout liability is recognized only after actual payout receipt is confirmed. The product release phase remains governed by the approved Product Scope Baseline.

## What this pack does not claim

- It does not convert D1/D2/D5 into Accepted ADRs.
- It does not claim that the Generic Debt Core, Credit Card adapter, or mandatory routing has been implemented or tested.
- It does not authorize code, schema, DDL, migration, or production financial-write changes.
- It does not close Drift/SQLite compatibility, atomicity, or durable-idempotency gates.
- It does not change Credit Card's accepted business rules or its protected regression baseline.

## Implementation consequence

After the required persistence/execution gates are formally closed, implementation must establish the Generic Debt Core ingress and adapter registry, migrate every debt-affecting Credit Card entry path behind its adapter, and prove that existing Credit Card specialist behavior and regression tests remain intact. Direct UI/service-to-card-operation bypasses must not remain.