# Wafferly Architecture Decision Log

Status: ACTIVE

Version: V1

---

# Purpose

This document records every approved architecture decision.

It is the official reference for architectural decisions made throughout the Wafferly project.

Architecture documents explain the system.

This document explains the decisions.

---

## Decision 001

Financial Truth owns money.

Status:

APPROVED

Reference:

Financial Architecture V4

---

## Decision 002

Accounts are the only owners of money.

Status:

APPROVED

Reference:

Financial Architecture V4

---

## Decision 003

Transactions move money.

Status:

APPROVED

Reference:

Financial Architecture V4

---

## Decision 004

Projection is derived.

Projection never becomes Financial Truth.

Status:

APPROVED

Reference:

Projection Architecture

---

## Decision 005

Forecasting reads source domains directly.

Forecasting never depends on Projection.

Status:

APPROVED

Reference:

Forecasting Architecture

---

## Decision 006

Analytics reads source domains directly.

Analytics never depends on Projection.

Status:

APPROVED

Reference:

Analytics Architecture

---

## Decision 007

Debt payments are not expenses.

Debt payments must use:

CommitmentType.liabilityPayment

Status:

APPROVED

Reference:

Financial Architecture V4

---

## Decision 008

Scheduled Actions are derived domain objects.

They never become Financial Truth.

Status:

APPROVED

Reference:

Scheduled Actions Architecture

---

## Decision 009

Scheduled Actions are reproducible.

Deleting all Scheduled Actions must never lose financial information.

Status:

APPROVED

Reference:

Scheduled Actions Architecture

---

## Decision 010

Scheduled Actions are immutable.

Execution never modifies Scheduled Actions.

Status:

APPROVED

Reference:

Scheduled Actions Architecture

---

## Decision 011

Financial Action Engine discovers actions only.

Execution belongs to the Scheduled Action Executor.

Status:

APPROVED

Reference:

Scheduled Actions Architecture

---

## Decision 012

Every derived computation layer reads directly from source domains.

Derived layers never become source of truth.

Status:

APPROVED

Reference:

Financial Architecture V4

---

## Decision 013

Scheduling is evaluated by a dedicated Schedule Evaluator.

Scheduling logic must never be duplicated across providers.

Status:

APPROVED

Reference:

Scheduled Actions Architecture

---

## Decision 014

Every domain exposes Financial Actions through a Provider.

The Financial Action Engine never contains domain-specific business rules.

Status:

APPROVED

Reference:

Scheduled Actions Architecture

---

Status:

ACTIVE


---

## Decision 015

Evidence is not Financial Truth.

Evidence is an ingress into Financial Truth.

Status:

APPROVED

Reference:

Financial Architecture V4

---

## Decision 016

Financial Truth must never be created from time alone.

Status:

APPROVED

Reference:

Financial Architecture V4

---

## Decision 017

Financial Truth may only be created or modified through authorized application domain operations.

Status:

APPROVED

Reference:

Financial Rules

# ADR-018 — Startup Financial Processing Flow

## Status

Accepted

---

## Context

Wafferly supports multiple execution policies for financial actions.

Some actions can be executed automatically without user interaction
(e.g. bank SMS confirms a successful payment).

Other actions require explicit user confirmation
(e.g. recurring payment waiting for approval).

Showing both types inside Financial Action Center creates UX confusion.

The application must distinguish between:

- Actions already executed automatically.
- Actions waiting for user confirmation.

---

## Decision 

Application startup will follow this sequence:

```
App Launch
      │
      ▼
Load Financial Action Engine
      │
      ▼
Check Auto Executed Actions
      │
      ├── Any?
      │      │
      │      ▼
      │ Auto Processing Screen
      │
      ▼
Check Pending Actions
      │
      ├── Any?
      │      │
      │      ▼
      │ Financial Action Center
      │
      ▼
Home Screen
```

---

### Auto Processing Screen

This screen is transient.

Its responsibility is only to inform the user about actions that have already
been executed automatically.

Examples:

- Salary received
- Electricity bill paid
- Netflix payment detected
- Transfer completed

The screen automatically dismisses after processing.

It is skipped completely when there are no auto-executed actions.

---

### Financial Action Center

This screen contains ONLY actions requiring user interaction.

Examples:

- Pending payment
- Goal contribution
- Manual transfer
- Investment confirmation

Already executed actions MUST NEVER appear here.

---

### Home Screen

The Home screen is shown only after:

- Auto Processing Screen (if needed)
- Financial Action Center (if needed)

Otherwise it opens immediately.

---

## Consequences

Advantages

- Clear separation between automatic and manual workflows.
- Financial Action Center remains focused only on pending actions.
- Users always understand what happened automatically.
- Startup flow remains deterministic.
- Easy to extend with future execution policies.

Trade-offs

- One additional startup screen.
- Startup coordinator becomes responsible for navigation order.

---

## Future Work

Future versions may include:

- Undo for selected automatic executions.
- Auto Processing history.
- User-configurable execution policies.
- Smart batching for large numbers of automatic actions.

This ADR defines navigation only. It does not define the execution engine itself.
---

# Newly Registered Approved ADRs

## ADR-087 — Drift Schema Evolution and Domain Extensibility Policy

**Status:** OWNER-APPROVED

The initial Drift schema is a versioned baseline, not a permanent schema freeze. Post-cutover schema evolution must follow explicit, versioned, deterministic migrations while preserving domain ownership, financial truth, data integrity, and the accepted ADR-075 cutover boundaries.

This ADR does not resolve the separate Supabase versus Local-First authority conflict and does not authorize DDL, code generation, schema changes, migrations, or implementation.

**Reference:** `docs/02-ADR/ADR-087-DRIFT-SCHEMA-EVOLUTION-AND-DOMAIN-EXTENSIBILITY.md`

---

## ADR-088 — Product Scope Baseline V1/V2

**Status:** OWNER-APPROVED

Wafferly Product Scope Baseline V1/V2, Version 1.0 dated 2026-12-04, is the governing reference for product scope, including V1, V2, deferred, and excluded capabilities.

Product-scope approval does not automatically approve technical architecture, Schema, DDL, migrations, code, tests, or financial workflows.

**Reference:** `docs/02-ADR/ADR-088 — Product Scope Baseline V1V2 .md`

---
# Owner-Approved Clarifications and Supporting Contract Registrations
These entries register approved clarifications and supporting contracts without allocating new ADR numbers. They do not replace the referenced ADRs and do not authorize implementation.

## ADR-032 Addendum — Account Lifecycle and Manage Financial Operations Boundary

**Status:** OWNER-APPROVED — IMPLEMENTATION DEFERRED UNTIL HIVE-TO-DRIFT MIGRATION IS COMPLETED AND STABLE  
**Owner approval confirmed:** 7 December 2026  
**Reference:** `docs/02-ADR/ADR-032-ADDENDUM-ACCOUNT-LIFECYCLE-AND-MANAGE-OPERATIONS-BOUNDARY-2026-12-06-REV1.md`

Accounts owns creation, supported configuration, and lifecycle of canonical Account targets. Manage owns operational financial workflows performed through those Accounts. For Credit Cards, Accounts owns card creation/configuration/lifecycle; Manage owns purchases/charges, eligible installment conversion, payments/settlement, and operational activity. Workflow-owned concepts such as Loans, Borrowed Money, and Temporary Debt remain within their approved Manage workflows. The addendum does not create a second balance, ledger, or debt engine. Implementation remains deferred until the Hive-to-Drift cutover is completed and stable.

## Owner Clarification — Local-First Now; Possible Future Supabase Transition

**Status:** OWNER-CONFIRMED — 7 December 2026  
**Related decision:** ADR-075 — Hive to SQLite + Drift Cutover  
**Interpretation:** Wafferly is Local-first now. SQLite/Drift is intended to become the sole authoritative local store after the approved clean-start cutover. Supabase is a possible future transition/cloud-synchronization option, not the current source of truth and not a required part of the current cutover. Any future adoption requires a separate owner-approved architecture, scope, security, synchronization, conflict, backup, and sequencing decision.

This clarification supersedes older Project Rules wording that described Supabase as the current cloud source of truth. It does not change the accepted ADR-075 no-dual-write/no-fallback boundary.

## Owner Clarification — Scheduled Money Presentation and Ownership

**Status:** OWNER-APPROVED — 2 December 2026  
**Related documents:** `docs/ARCHITECTURE_FREEZE_SCHEDULED_MONEY_V4.md`, `docs/05-SCHEDULED-MONEY-CONTRACT_V2.md`

Scheduled Money is a unified derived view of expected future financial events and cash flows. It appears as a main section on Dashboard and contextually within every relevant Manage sub-screen. Both presentations use the same underlying source/projection data; contextual views apply filters only and do not create duplicate obligations or separate persistence.

Source financial domains retain ownership of their financial rules, schedules/instructions, occurrences, eligibility, and execution lifecycle. Scheduled Money remains presentation/projection only and does not own financial truth, a ledger, or an execution engine.

## P0-09 — Supporting Approved Atomic Execution and Durable Idempotency Contract

**Status:** OWNER-APPROVED AT DESIGN-CONTRACT LEVEL — CORROBORATED BY SUBSEQUENT PROJECT RECORDS  
**Date of corroborating project records:** 23 November 2026  
**Related clarification:** D-13 / P0-10A.1 §8

Subsequent project records P0-10, P0-10 Stage 0/1, P0-10A, P0-10A.1, and P0-12 identify P0-09 as the owner-approved atomic-execution and durable-idempotency contract. The exact direct owner approval message was not present in the inspected source files; no quotation or more precise approval time is invented.

The original `P0-09_ATOMIC_EXECUTION_AND_IDEMPOTENCY_CONTRACT_2026-11-23.md` was not present in the current `feature/drift-cutover` GitHub branch or the supplied `docs(8).zip`. Therefore its original header and §11 could not be edited; this register is the current status reconciliation, not a reconstructed replacement for the missing original artifact.

For the First Drift Slice, the owner-accepted D-13 fingerprint clarification in P0-10A.1 §8 governs: Book is operation identity/authorization scope; Principal Initiator is immutable provenance and is excluded from the fingerprint; Actor is included only when explicitly selected and semantically relevant. Authorization must occur before execution and replay disclosure.

P0-09 approval is a design-contract approval only. It does not close Gate A, Gate B, or Gate C and does not authorize DDL, code generation, runtime wiring, schema promotion, production financial writes, or Hive-to-Drift cutover.

---


## Owner Clarification — Pre-Launch Reset for Hive-to-Drift Cutover

**Status:** OWNER-APPROVED — 10 December 2026  
**Related decision:** ADR-075 — Hive to SQLite + Drift Cutover  
**Related scope requirement:** ADR-087 — Drift Schema Evolution and Domain Extensibility

Wafferly has not launched and has no real users or production user data requiring preservation. The Hive-to-Drift transition may therefore use a **Pre-Launch Reset**: create a fresh Drift database from the separately approved target schema rather than importing historical experimental Hive development/test records.

This clarification removes the requirement to migrate historical experimental Hive records, map every historical Hive box/schema version, or preserve those test records as part of the cutover.

It does **not** remove the engineering requirements to:
- create the selected Drift schema cleanly with deterministic seed data;
- preserve financial truth, ledger integrity, identity, Book, currency, FK, CHECK and UNIQUE invariants;
- implement and prove safe versioned Drift schema evolution, including the representative typed-domain addition required by ADR-087;
- prove fresh-create versus supported-upgrade equivalence, failure recovery/rollback, and offline migration;
- validate the selected dependency graph on Android and complete release safety, backup and restore requirements.

This clarification does not authorize deletion of Hive source, databases, backups, fixtures, or working copies; removal of Hive from the app; dual-write; fallback; Drift production wiring; schema candidate selection or promotion; Gate A/B/C closure; D5; or Hive-to-Drift cutover. Hive remains the current app Source of Truth until a separately approved cutover.

No already-approved V1 product capability is deferred by implication.

**Registration note:** This is recorded as a non-numbered owner-approved clarification, following the existing Local-First clarification entry. No new ADR number is allocated because the repository's ADR Index explicitly identifies itself as an audit draft rather than an authoritative numbering register. This entry does not replace ADR-075 or ADR-087.
