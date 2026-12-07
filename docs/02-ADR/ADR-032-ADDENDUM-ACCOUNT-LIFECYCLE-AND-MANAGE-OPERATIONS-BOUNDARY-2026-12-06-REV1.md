# ADR-032 Addendum — Account Lifecycle and Manage Financial Operations Boundary

**Date:** 2026-12-06  
**Parent ADR:** ADR-032 — Debt Domain Architecture  
**Owner Approval:** OWNER-APPROVED — confirmed by the Project Owner on 2026-12-07  
**Implementation Status:** DEFERRED UNTIL HIVE-TO-DRIFT MIGRATION IS COMPLETED AND STABLE  
**Repository Registration:** Registered as a non-numbered ADR-032 Addendum reference in `docs/01-architecture/Architecture Decision Log.md` on documentation branch `docs/patch2a-governance-closeout-2026-12-07`; implementation remains deferred.

---

## 1. Purpose

This addendum clarifies the user-facing responsibility boundary between **Accounts** and **Manage**. It refines the existing ADR-032 principle that Accounts represents financial position while Manage owns operational debt workflows.

The clarification separates two questions that must not be conflated:

1. **Account lifecycle:** Where the user creates or manages the identity, configuration, and lifecycle of an actual Account, when the relevant domain decision permits that Account to be managed through Accounts.
2. **Domain workflow entry:** Where the user starts and carries out a domain-specific workflow, as determined by ADR-032 and any more specific approved domain ADR.

This addendum does not move every debt-creation workflow into Accounts. It does not create separate financial models, balances, ledgers, or execution engines.

## 2. Existing ADR-032 Decisions Remain in Force

This addendum must be read together with ADR-032, especially:

- **Section 1 — Accounts Responsibility:** Accounts represents real operational accounts and the user's financial position.
- **Section 2 — Manage Responsibility:** Manage owns debt workflows and operational UX.
- **Section 4 — Accounts Add Boundary:** Loans, Borrowed Money, and Temporary Debt remain workflow-owned concepts entered through their approved Manage workflows. Credit Cards and Reusable Installment Facilities may remain valid Account-creation targets.
- **Section 5 — Debt Financial Source of Truth:** There must be one authoritative financial position.
- **Section 12 — No Duplicate Financial Mutation Paths:** UI screens must not mutate balances or Ledger directly.

Nothing in this addendum silently supersedes those rules. Where a domain-specific approved ADR defines a more specific creation, lifecycle, or financial rule, that rule remains authoritative for its domain.

## 3. Decision — The Two Responsibilities

Wafferly will use the following user-facing boundary:

```text
ACCOUNTS
  → Create an Account when that Account is an approved Accounts creation target
  → Manage the Account's identity and supported configuration
  → Manage its lifecycle (for example, supported edits and archiving)

MANAGE
  → Start and perform the approved operational/domain workflows
  → Record and review activity performed through an existing Account
  → Execute payments, settlements, purchases, and other financial operations

SHARED DOMAIN / APPLICATION SERVICES
  → Enforce domain rules
  → Preserve one canonical Account identity and financial position
  → Route financial effects through the approved FinancialOperationEngine path
```

**Accounts owns the lifecycle and configuration of Accounts that belong in Accounts. Manage owns the financial and operational workflows performed through those Accounts.**

This does not mean that every domain object must be created from Accounts. The approved domain workflow remains responsible for initiating concepts that ADR-032 assigns to Manage. Such a workflow may create or maintain the required canonical Liability Account internally through approved application boundaries; that internal financial representation does not create a second user-facing creation path in Accounts.

## 4. Credit Card Boundary

Credit Cards are an explicit application of this separation.

### 4.1 Accounts — Create and Manage the Card

Accounts is the user-facing location for creating a new Credit Card Account and managing its identity, supported configuration, and lifecycle, including:

- Create a new Credit Card Account.
- Edit the card/account display name and supported card details.
- Edit the credit limit, subject to the existing Credit Limit domain guards and applicable ADRs.
- Edit the statement closing date / billing-cycle configuration, subject to the existing statement lifecycle rules.
- Edit supported payment due-date configuration only within the existing statement and due-date domain rules. This does not authorize bypassing or weakening due-date generation or statement lifecycle rules.
- Archive the card/account through the approved account lifecycle rules.

The Accounts-facing Credit Card experience is for card management and settings. It is not the primary place to record purchases, convert purchases into installments, or execute card payments.

Read-only financial summaries may be shown when useful, provided that they are derived from authoritative sources and do not introduce another balance source.

### 4.2 Manage — Perform Financial Operations Through the Card

Manage is the user-facing location for the operational use of an existing Credit Card, including:

- Record purchases / charges.
- View and follow operational transaction activity.
- Convert eligible purchases into installments through the approved Credit Card domain workflow.
- Make payments / settle outstanding card liability through the approved payment workflow.
- Review purchase and payment activity relevant to operating the card.

Manage must not provide a competing Credit Card creation flow or edit the card's identity and configuration (for example, name, supported card details, credit limit, statement closing date, or due-date configuration).

Both entry points must resolve to the same canonical Account and Credit Card profile. There must be no duplicate card balance, parallel debt ledger, or separate financial execution engine.

## 5. Application to Other Account-Backed Domains

Apply the same responsibility principle where it fits the domain, without overriding the specific domain entry points already approved in ADR-032.

### 5.1 Approved Account Creation Targets

For an actual Account or continuing financial facility that ADR-032 permits Accounts to create — explicitly including Credit Cards and Reusable Installment Facilities — the intended split is:

- **Accounts:** Create the canonical Account and manage its supported identity, configuration, and lifecycle.
- **Manage:** Perform and monitor the approved financial operations that use that existing Account, such as relevant payments, settlements, or financed activity.

For Reusable Installment Facilities, this addendum does not define new financing rules or imply that a current preview-only screen performs persisted financial operations. The facility's domain contracts and implementation status remain authoritative.

### 5.2 Workflow-Owned Debt Concepts

The following ADR-032 entry-point decisions remain unchanged:

- Loans.
- Borrowed Money.
- Temporary Debt.
- Single Installment Plans and other workflow-owned debt concepts, according to their approved workflows.
- Rotating Savings / Saving Circle liability activation only after actual receipt is confirmed, as specified by ADR-032.

These concepts continue to be initiated through their approved domain workflows (including Manage where ADR-032 assigns the workflow there). Accounts may display the resulting canonical liability position and provide navigation or read-only summaries; this addendum does not move their user-facing creation flow into Accounts.

The treatment of BNPL or any other type not explicitly resolved by ADR-032 remains governed by its own approved domain decision. This addendum does not classify it or establish a new creation route.

### 5.3 General Rule

Do not infer a universal screen placement from the word “account.” For each domain, preserve the approved distinction between:

- creating/configuring a canonical Account that is an Accounts creation target; and
- initiating a domain workflow that is explicitly owned by Manage or another approved domain experience.

The financial operation itself must continue to use the shared approved financial execution boundaries.

## 6. Financial Truth and Architecture Constraints

This separation is a UX, navigation, and responsibility boundary only. It does not authorize parallel financial implementations.

The following remain mandatory:

1. Accounts and Manage must resolve to the same canonical Account identity whenever they refer to the same Account.
2. There is one authoritative financial position; neither screen may maintain an independent balance.
3. Manage must not mutate Account balances or Ledger records directly.
4. Financial effects continue through the approved domain/application boundaries and FinancialOperationEngine.
5. Credit Card specialist rules remain in the Credit Card domain; shared debt capabilities remain subject to Generic Debt Core boundaries and the approved integration plan.
6. Existing Credit Card charge, installment-conversion, statement, credit-limit, due-date, and payment rules remain governed by their specific ADRs. This addendum does not replace or weaken them.
7. Read models and summaries must remain derived from authoritative domain/financial sources.

## 7. Implementation Timing

The responsibility boundary is established as the approved target direction, but implementation is deliberately deferred during the active Hive-to-Drift migration.

The full Credit Card screen and navigation separation must begin only after:

- the migration/cutover is completed under the project's approved migration gates;
- post-migration persistence and repository boundaries are stable; and
- the Account/profile update path can be implemented against the final persistence architecture rather than being written for Hive and rewritten for Drift.

Until then, the existing mixed Credit Card details screen may remain as a temporary implementation state. Its continued existence does not change the target responsibility boundary.

A purely visual change may be considered before migration completion only if it does not change navigation ownership, Account/profile persistence, domain contracts, or financial execution paths.

## 8. Deferred Implementation Scope

After migration completion and a separate implementation go-ahead, the expected Credit Card work includes:

1. Separate the Accounts-facing Credit Card settings/lifecycle experience from the Manage-facing operations experience.
2. Route Accounts navigation to card creation, configuration, and lifecycle management.
3. Route Manage navigation to purchases/charges, eligible installment conversion, payments/settlement, and operational activity.
4. Implement a persistence-backed card profile update path through the approved application and repository boundaries.
5. Ensure Account fields and CreditCardProfile data are updated consistently where applicable.
6. Remove competing card creation or configuration entry points from Manage.
7. Add navigation, profile-update, lifecycle, and regression tests proving that existing charge and payment operations remain intact.

This is a future implementation scope, not authorization to begin implementation during the migration.

## 9. Non-Goals and Explicit Restrictions

This addendum does not:

- Move Loans, Borrowed Money, Temporary Debt, or other workflow-owned debt concepts into the Accounts creation flow.
- Change the Accounts Add Boundary in ADR-032 Section 4.
- Authorize Hive-to-Drift schema changes, DDL, code generation, or migration changes.
- Authorize a new Credit Card balance store, ledger, or financial execution engine.
- Change Credit Card purchase, installment conversion, statement, due-date, credit-limit, or payment domain semantics.
- Change Generic Debt Core integration requirements.
- Require a broad redesign of all Manage or Accounts screens immediately.
- Authorize implementation, Git staging, commit, or push by itself.

## 10. Acceptance Criteria for Future Implementation

The future implementation will be considered aligned with this addendum when:

- A user can create and configure a Credit Card from Accounts.
- The Accounts-facing Credit Card experience provides card settings and lifecycle actions, not the operational purchase/payment workflow.
- A user can use Manage to record purchases, perform eligible installment conversion, make payments, and review operational activity.
- Manage does not provide a competing card-creation or card-profile-editing flow.
- Both entry points operate on the same canonical Account identity and Credit Card profile.
- Existing financial operations continue through the canonical financial execution path and preserve the single financial source of truth.
- Domain-specific workflow entry points for Loans, Borrowed Money, Temporary Debt, and other concepts remain consistent with ADR-032 and their specific approved ADRs.
- Tests cover both navigation boundaries and continuity of financial operations.

## 11. Relationship to Existing Decisions

This addendum clarifies the user-facing boundary established by:

- ADR-032 — Debt Domain Architecture, especially Sections 1–6 and 12.
- ADR-007 — Financial Engine is the only writer of Financial Truth.
- ADR-048 — Credit Card Charge Operation.
- ADR-049 — Credit Limit Domain Guard.
- ADR-050 — Credit Card Statement Lifecycle and Due-Date Generation.
- ADR-051 — Credit Card Payment Settlement Operation.
- ADR-069 — Credit Card Statement / Installment Relationship.
- ADR-070 — Credit Card Financing Conversion Boundary.

Where an existing domain ADR is more specific about financial or workflow behavior, that ADR remains authoritative for its subject. This addendum governs the Accounts-versus-Manage UI responsibility split without changing existing domain creation boundaries.

---

## Proposed Architecture Decision Log Registration

After this addendum receives final owner approval, register it in the Architecture Decision Log as an **ADR-032 addendum reference**, not as a newly numbered `Decision 018`. The existing log already contains **ADR-018 — Startup Financial Processing Flow**, so reusing `Decision 018` would create ambiguity.

Suggested non-numbered reference text:

```markdown
## ADR-032 Addendum — Account Lifecycle and Manage Financial Operations Boundary

Accounts owns the identity, supported configuration, and lifecycle of canonical Accounts that are approved Accounts creation targets. Manage owns the operational financial workflows performed through those Accounts.

For Credit Cards, Accounts owns creation and card settings/lifecycle; Manage owns purchases/charges, eligible installment conversion, payments/settlement, and operational activity. This clarification does not move workflow-owned debt concepts such as Loans, Borrowed Money, or Temporary Debt out of their ADR-032-approved Manage workflows.

Status:

OWNER-APPROVED — IMPLEMENTATION DEFERRED UNTIL HIVE-TO-DRIFT MIGRATION IS COMPLETED AND STABLE

Reference:

ADR-032 Addendum — Account Lifecycle and Manage Financial Operations Boundary (2026-12-06)
```

This owner-approved addendum is registered as a non-numbered reference under ADR-032. ADR numbering is not changed, and ADR-018 remains reserved for Startup Financial Processing Flow. Registration does not authorize implementation.