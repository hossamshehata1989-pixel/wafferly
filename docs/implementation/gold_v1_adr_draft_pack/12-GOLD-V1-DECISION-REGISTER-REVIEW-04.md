# Gold V1 Decision Register — Review 04

**Date:** 2026-11-28  
**Authority:** Owner-approved Gold design decisions, separated from proposed drafts and unresolved shared contracts.

## 1. Owner-approved decisions

| ID | Decision | Authority / note |
|---|---|---|
| G04-01 | Select alternative B: independent Investment Position Recognition operation using `balance_reconciliation_equity` as the Ledger counterpart. | Explicit owner approval on 2026-11-28. |
| G04-02 | Recognition is not generic Balance Reconciliation and does not use its type/source/reason/details model. | Included in the approved B proposal. |
| G04-03 | No cash leg, fabricated Purchase, or second Genesis is created by Recognition. | Included in Review 03 lifecycle and Review 04 approval. |
| G04-04 | Recognition Lot/Movement effects and Ledger/Journal/idempotency results must be atomic through FinancialOperationEngine. | Target architecture only; no implementation authorization. |
| G04-05 | The financial event is the actual Recognition event, not a backdated original acquisition event. | OriginalAcquisitionDate remains provenance. |
| G04-06 | Generic Balance Reconciliation is excluded from position-register-controlled Accounts and mapped control balances. | Amendment direction approved; ADR-039 text is not yet merged. |
| G04-07 | Reporting may group Genesis-with-lots and Recognition as Previously Owned Assets Recognized while preserving exact operation/equity provenance. | Analytical grouping only; no accounting reclassification. |
| G04-08 | Recognition correction/invalidation details remain deferred pending shared Correction Architecture resolution. | No correction implementation approved. |

## 2. Rejected / not selected alternatives

| Alternative | Status | Reason |
|---|---|---|
| A — use generic Balance Reconciliation as the whole Recognition operation | Rejected | Generic observed/reference/difference contract has no Gold Lot semantics and its correction/reporting behavior does not preserve Position Register invariants. |
| C — independent Recognition with a new dedicated equity Ledger Account | Not selected for Gold V1 | Existing `balance_reconciliation_equity` is selected; no extra system chart account is authorized. |
| E — use Opening Equity for a Recognition recorded after Genesis | Rejected | Confuses initial account opening with a subsequently recognized position and conflicts with the timing distinction in the reconciliation architecture. |

## 3. Pending decisions (not approved)

- Persisted Transaction type/source and FinancialOperation intent/plan/action identifiers.
- `operation_namespace`, operation identity, fingerprint version/fields and replay result cardinality.
- Recognition `LedgerPurpose`.
- Book Basis method/evidence and zero-basis behavior.
- Actor/principal attribution fields, pending canonical identity status.
- Zero Genesis compatibility between ADR-021 and ADR-082.
- ADR-038/039 correction semantics and Gold correction behavior.
- Official ADR numbering, canonical index, target schema and implementation.

## 4. Implementation gate

This register is a design-authority record only. It does not authorize DDL, migration, Dart, runtime writes, or enabling Gold FinancialOperations. Latest supplied Foundation evidence remains: Gate A OPEN; Gate B OPEN; Gate C PARTIALLY VALIDATED; D5 BLOCKED; Schema V1 NOT APPROVED; Hive current store.
