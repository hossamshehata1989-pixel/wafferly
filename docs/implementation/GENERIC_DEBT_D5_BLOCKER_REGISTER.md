# Wafferly — Generic Debt D5 Blocker Register

**Version:** 1.0  
**Date:** 10 November 2026  
**Status:** Source-audit findings against `ZIP(20261109-212723).zip`; re-check against the live working tree before implementation.  
**Decision:** Do not enable Personal Debt production financial writes until all P0 blockers are closed.

## P0 — execution and durability blockers

### D5-P0-01 — No Drift-backed FinancialUnitOfWork exists in the reviewed application source

**Evidence**

- The only class found implementing `FinancialUnitOfWork` is `MemoryFinancialUnitOfWork`.
- `FinancialEngineBootstrap` wires `const MemoryFinancialUnitOfWork()` into `DefaultFinancialExecutor`.
- The Drift material in the ZIP is a probe/candidate/restoration package; it is not an application `DriftFinancialUnitOfWork` wired to production repositories.

**Risk**

Compensation callbacks and memory rollback are not a real SQLite transaction. A partial write across Transaction, Journal, Ledger and agreement state cannot be proven all-or-nothing.

**Required closure**

Implement a real Drift-backed UnitOfWork using one transaction-scoped executor/context shared by every repository participating in the operation. Add injected-failure tests after each write participant.

### D5-P0-02 — Idempotency outcome is persisted outside the financial UnitOfWork

**Evidence**

- `FinancialOperationEngine.execute` calls `IdempotencyGuard.run` around `_executeOnce`.
- `_executeOnce` reaches `DefaultFinancialExecutor.execute`, whose UnitOfWork covers mutation handlers.
- After the action succeeds, `IdempotencyGuard._completeReservation` calls `store.saveRecord(...)`.
- The supplied bootstrap uses `HiveIdempotencyStore`.

**Risk**

The financial effects may commit before the durable idempotency result. A crash in between can leave a committed financial movement without its durable replay receipt. That conflicts with ADR-075 and the candidate receipt schema.

**Required closure**

Move the scoped idempotency lookup/conflict check and durable successful receipt/result inserts into the same SQLite transaction as Transaction + Journal + Ledger effects. In-memory in-flight coalescing may remain only as an optimization.

### D5-P0-03 — Financial command context has no Book or Principal Initiator fields

**Evidence**

- `ExecutionContext` currently has idempotency/schedule/actor/source fields only.
- It has no `bookId` or `initiatedByPrincipalId`.
- D2 `DebtCommandContext` already requires Book and Principal, and ADR-083 distinguishes Principal Initiator from Member Actor.

**Risk**

Debt may be validated in one Book but posted without durable Book/Principal provenance, or a caller may fall back to Book Owner/Member Actor incorrectly.

**Required closure**

Add an explicitly approved additive context contract, propagate it into FinancialOperation, PlanningContext, FinancialTransactionRecord and transaction persistence. No implicit owner fallback. Keep `actorMemberId` separate.

### D5-P0-04 — FinancialTransactionRecord cannot persist new Book/Principal/source provenance

**Evidence**

The current record has `actorMemberId`, schedule IDs, transaction source and account IDs, but no `bookId`, `initiatedByPrincipalId` or typed source reference/origin encoding.

**Risk**

The posted transaction cannot durably prove the Book, human initiator or originating Personal Debt agreement required by ADR-082/083 and the D2/D4 contracts.

**Required closure**

Approve the event/provenance fields and mapping to the Drift schema. Add round-trip and same-Book tests. Preserve current Credit Card semantics as a compatibility baseline.

## P1 — operation and source contract blockers

### D5-P1-01 — Personal Debt operation has no Financial Engine interpreter/planner/fingerprint branch

**Evidence**

- `FinancialActionType` has no Personal Debt action variants.
- `DefaultFinancialInterpreter` has no Personal Debt `FinancialOperation` case.
- `DefaultFinancialPlanner` has no borrowing/lending/repayment/collection plan branches.
- `FinancialOperationFingerprint` exhaustive switches have no Personal Debt operation discriminators/context/data.

**Required closure**

Add stable authored operation discriminators and exhaustive interpreter/planner/fingerprint/test support. Never use `runtimeType.toString()` as the persisted discriminator.

### D5-P1-02 — DebtSourceRef has no approved durable serialization

**Evidence**

D4 creates a typed in-memory `DebtSourceRef`; D4 explicitly does not persist it. The D2 candidate transaction table includes `origin_reference`, but no approved canonical versioned encoding or reader contract is present in the current source.

**Required closure**

Approve a versioned source reference contract and persist the source/agreement relationship with Book scope. Test retry, correction, invalidation and history queries.

### D5-P1-03 — Personal Debt agreement persistence is not defined in the Drift schema

**Evidence**

`PersonalDebtAgreement` exists as a pure domain type; no Personal Debt repository/table/schema integration is included in the reviewed Drift candidate.

**Risk**

An operation could post a liability/receivable with no durable agreement/counterparty/source record, or store agreement state separately and orphan it on failure.

**Required closure**

Approve a product-owned durable agreement record and include its initial creation/linkage in the same UOW as recognition. Do not persist an independent outstanding balance or settlement status.

### D5-P1-04 — Counterparty persistence semantics remain open

**Evidence**

D4 supports Financial Member and external party references; ADR-083 separates Principal, Book Membership, Financial Member and actor. The candidate schema does not yet define a final Personal Debt counterparty persistence model.

**Required closure**

Approve the member/external-party reference shape and Book validation. Do not use `actor_member_id` as the counterparty field.

### D5-P1-05 — One agreement per position Account remains a recommendation, not an accepted decision

**Risk**

If multiple agreements share one Account, the whole Account balance cannot be treated as each agreement's outstanding amount. That would overstate/understate agreement-level balances and make overpayment validation incorrect.

**Required closure**

Choose dedicated position Account per agreement (D4 recommendation) or approve a durable agreement-specific posting allocation/read model. Do not start settlement writes until selected.

### D5-P1-06 — Settlement snapshot can become stale before posting

**Evidence**

D4's snapshot validation is pure and occurs before Financial Engine execution. Current Domain Guards and Planner are run before `DefaultFinancialExecutor` opens its UnitOfWork.

**Risk**

Two concurrent partial repayments can both validate against the same previous outstanding and over-settle the agreement.

**Required closure**

Add a transaction-scoped precondition/revalidation after the SQLite write transaction has been acquired and before posting. The current pre-UOW guard remains a user-feedback check only.

## P2 — test and compatibility gates

- Add four operation fingerprint canonicalization tests and key-conflict tests.
- Add Borrow/Lend/Repay/Collect posting matrix tests for Book/currency/Account Nature/normal side.
- Add no-expense/no-income/no-double-counting tests.
- Add rollback injection after each participant: agreement, transaction, journal, ledger entries, receipt/result.
- Add restart/retry and concurrent same-key/different-key tests against a real SQLite file.
- Add concurrent settlement tests proving no overpayment.
- Re-run all D3 and D4 tests.
- Re-run the full Credit Card regression suite without changing its expected results.
- Re-audit all direct financial writers and prove that only FinancialOperationEngine writes release financial truth.

## Release rule

Until all P0 items are closed, D5 may produce design documents and non-writing pure tests only. No production Personal Debt FinancialOperation may be exposed through UI or persisted through the Hive/memory path.