# Review 04 — Proposed Narrow Amendment to ADR-039 §2 (Eligible Accounts)

**Date:** 2026-11-28  
**Status:** Owner-approved amendment direction; proposed text only. Not merged into ADR-039 and not a canonical ADR revision.  
**Scope:** Prevent generic Balance Reconciliation from bypassing specialized position-register accounting.

## 1. Problem

ADR-039 §2 currently describes eligibility using `AccountNature` (Asset / Liability). GOLD V1 introduces a Gold Investment User Account whose derived value is controlled by a specialized Position Register and an explicitly mapped Gold Control Ledger Account.

Allowing generic Balance Reconciliation to target that account would permit a balance adjustment without corresponding quantity/Lot movements. This can break the Gold invariant:

```text
Gold Control Book Basis Balance
    = Sum(Remaining Book Basis across Gold Lots)
```

## 2. Proposed replacement text for ADR-039 §2

> ## 2. Eligible accounts
>
> Generic Balance Reconciliation is eligible only for User Accounts whose financial balance is not controlled by a specialized domain position register or quantity subledger, and whose `AccountNature` is supported by this contract:
>
> - Asset
> - Liability
>
> The account nature is part of the reconciliation intent. The operation does not infer accounting nature from the numeric sign of the balance.
>
> A User Account backed by a specialized position register/subledger is not eligible for generic Balance Reconciliation. The restriction applies to the User Account and to any direct generic reconciliation path that could alter its mapped control Ledger Account without the domain-specific position effects in the same approved Unit of Work.
>
> For Gold V1, a Gold Investment User Account with a Gold Position Register and its mapped Gold Control Ledger Account are excluded from generic Balance Reconciliation. Gold-specific events, including Investment Position Recognition, must use their own domain FinancialOperation and preserve the quantity/Lot-to-Ledger invariants. Such a domain operation is not a `balance_reconciliation` transaction and does not use `ReconciliationReason` or `reconciliation_details`.

## 3. What this amendment does not change

- It does not change generic Balance Reconciliation accounting for otherwise eligible Asset/Liability User Accounts.
- It does not remove or rename `balance_reconciliation_equity`.
- It does not change ADR-039's signed-balance rules, zero-difference rejection, reason ownership, correction/invalidation semantics, or idempotency boundary for generic Balance Reconciliation.
- It does not authorize direct postings to Gold Control outside FinancialOperationEngine.
- It does not define the Recognition operation's `LedgerPurpose`, persisted type/source, idempotency namespace, or correction contract.

## 4. Required review checks before merging

- Confirm the canonical ADR-039 file identity and repository path; the supplied archive has ADR numbering/index inconsistencies elsewhere.
- Check all generic Balance Reconciliation planners/guards, not only UI visibility.
- Prove the restriction applies to every Account mapped to a specialized position register, not only Gold by a hard-coded label.
- Prove no direct Ledger posting path can bypass the restriction.
- Add paper/runtime tests only after the target financial store and Foundation gates are authorized.

## 5. Authority

This document records an approved Gold design requirement and a proposed shared-contract amendment. It is not permission to edit the Accepted ADR-039 file. The amendment must be reviewed against the live canonical repository and separately merged/approved under the project's ADR process.
