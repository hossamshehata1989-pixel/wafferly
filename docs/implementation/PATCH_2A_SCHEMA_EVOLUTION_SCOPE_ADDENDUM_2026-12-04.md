# Patch 2A — Schema Evolution and Domain Extensibility Addendum

**Status:** Owner-approved scope addition
**Date:** 2026-12-04
**Parent scope:** Evidence & Schema Authority Reconciliation
**Related decision:** ADR-087 (owner-approved; canonical number/path still require live-repository verification)

## 1. Purpose

Add the approved schema-evolution policy to Patch 2A's review criteria. Patch 2A remains a documentation/evidence/reconciliation phase. This addendum does not authorize DDL, Code Generation, application wiring, schema promotion, or financial workflow implementation.

## 2. Critical scope distinction

The initial Drift schema is not required to anticipate every hypothetical future product domain. However, Patch 2A must not use this flexibility to silently reduce Wafferly's already-approved product scope.

The supplied `Wafferly_Project_Rules.md` snapshot marks the following as in scope before launch:

- Scheduled Financial Actions.
- Financial Projection.
- Investment Domain (gold, precious metals, stocks, holdings/positions, buy/sell, quantity/cost basis, valuation, P&L, market prices).
- Debt Domain and its listed capabilities.
- Multi-Currency.
- ADR-013+ capabilities, including imports, synchronization, categorization, budgets, analytics, reports, notifications, integrations, security/permissions, supported SMS integration, prediction/forecasting, voice-assisted input, premium foundation, authentication, cloud persistence, offline-first local persistence/synchronization, and multi-device readiness.

These capabilities must be mapped against the explicit initial cutover scope. A capability must not be reclassified as post-cutover solely because ADR-087 permits later schema additions. If sequencing one of these approved capabilities to a later schema version or release is proposed, record it as a separate Project Owner decision.

**Snapshot limitation:** This inventory is derived from the supplied 2026-11-29 repository snapshot. Re-check it against the latest live `Wafferly_Project_Rules.md` and accepted ADRs before finalizing the cutover scope.

## 3. Add to Patch 2A work scope

### 3.1 Approved capability-to-persistence mapping

Create a matrix with one row per approved capability and these columns:

- Capability / domain.
- Canonical source decision (Rule / ADR).
- Domain owner.
- Persisted entities required.
- Shared-core dependencies (Book, Account, Transaction, Ledger, Currency, Identity, Schedule, etc.).
- Financial effect: none / descriptive only / creates authoritative financial effect.
- Required at initial cutover: yes / no / owner decision required.
- If deferred: target schema phase and explicit owner approval reference.
- Evidence and unresolved questions.

Do not assume that every UI capability needs a new table. Map persisted domain concepts, not screen names.

### 3.2 Shared core versus domain-owned records

For each candidate schema, classify objects as:

- Shared core: Books, Accounts, Transactions, Journals/Ledger, monetary/currency contracts, identity/ownership, operation receipts/results, and shared schedule contracts where applicable.
- Domain-owned: typed records for investments, debt/financing, and any other domain-specific contracts or lifecycle details.

Verify that domain-owned records reference stable shared identifiers and Book/ownership scope without creating a second balance authority, duplicated posted ledger effects, or an alternate financial write path.

Reject a universal catch-all asset table or universal EAV design as a substitute for typed domain models unless a separately justified and approved shared-metadata contract exists.

### 3.3 Schema evolution readiness

For the selected candidate, document:

- Initial schema version and the canonical Drift migration mechanism.
- Ordered, deterministic upgrade path.
- Preconditions, DDL, data transformation/backfill, postconditions, and failure semantics for each migration.
- Expand → migrate → contract plan where applicable.
- Offline operation; no network dependency to open/upgrade the local database.
- Forward-migration support policy and explicitly supported prior versions.
- Fresh-create versus upgraded-database equivalence requirements.
- Data/identity/Book/currency/financial-history preservation checks.

Do not implement this migration framework during Patch 2A. Identify what exists, what is missing, and what later patch must prove.

### 3.4 Representative evolution proof required for Gate C planning

Add a Gate C test requirement for a representative, synthetic post-cutover domain addition:

1. Start from the accepted initial schema version.
2. Add one typed domain-owned table through a new versioned migration.
3. Verify existing unrelated shared-core and domain tables are not rebuilt or semantically changed.
4. Verify existing rows, stable IDs, foreign keys, CHECK/UNIQUE constraints, Book boundaries, and financial invariants remain valid.
5. Compare a fresh database created at the newer schema version with a database upgraded from the prior version; both must satisfy equivalent target-schema and seed invariants.
6. Inject migration failure and prove rollback or a recoverable non-operational state; never report a partial upgrade as success.
7. Verify the migration works offline.

This is a schema-evolution compatibility probe, not implementation of a real future product domain and not evidence that any current Gate is closed.

## 4. Non-goals remain unchanged

Patch 2A must not:

- Modify SQL or Drift schema files.
- Promote D1, D2 Restored, or D2B Prime.
- Create the final production schema version.
- Run Code Generation or change target dependencies.
- Add production repositories, UnitOfWork, or financial workflows.
- Change ADR-075, the Hive clean-start assumption, no-dual-write rule, or no-fallback rule.
- Defer any approved pre-launch capability without an explicit Owner decision.
- Resolve the separate Supabase-versus-local-first authority conflict implicitly.

## 5. Acceptance criteria added to Patch 2A

- [ ] Latest live Project Rules and accepted ADR scope have been checked; snapshot-only assumptions are labeled.
- [ ] Approved pre-launch capabilities are inventoried and mapped to persistence requirements.
- [ ] Every domain is classified as shared core or domain-owned, with reasons.
- [ ] Every domain financial effect is mapped to FinancialOperationEngine and the shared UnitOfWork boundary.
- [ ] No parallel balance authority, duplicate posted ledger, catch-all asset table, or unapproved EAV model is introduced.
- [ ] Initial cutover scope is explicit; any deferral of an already-approved capability has its own Owner decision.
- [ ] Schema versioning and migration capability gaps are documented.
- [ ] Gate C includes the representative schema-evolution migration proof described above.
- [ ] No DDL, Code Generation, runtime wiring, or production financial operation was changed as part of Patch 2A.

## 6. Repository governance and known blocker

The supplied snapshot's `docs/02-ADR/ADR-INDEX.md` labels itself an audit draft and not an authoritative canonical map. Do not update it blindly. Verify the latest live ADR register, number availability, and cross-references before installing the ADR file at its canonical path.

The supplied `Wafferly_Project_Rules.md` says Supabase is the cloud source of truth, while ADR-075 establishes a local-first SQLite/Drift direction. This authority conflict is not resolved by ADR-087. Record and escalate it separately before modifying application-level source-of-truth wiring.

## 7. Execution boundary

This addendum is ready to be carried into the Patch 2A plan. Actual repository application must begin from the latest live working tree after confirming its branch, HEAD, and cleanliness. The supplied Git bundle ends at `c3bea54` dated 2026-11-29 and is not proof of the current 2026-12-04 working tree. No commit or push is authorized by this addendum.

## 8. Subsequent authority update — 2026-12-10

The statement in §6 that the supplied Project Rules described Supabase as the cloud source of truth was based on the historical 2026-11-29 snapshot used when this Addendum was drafted. It is **superseded as a current-authority statement** by the canonical root `Wafferly_Project_Rules.md` updated on 2026-12-07.

The current canonical Rules on this branch explicitly establish:
- Hive is the legacy/current local store only until the approved cutover.
- Drift/SQLite is the sole authoritative local persistence layer after the approved cutover.
- Supabase is a possible future cloud/synchronization capability only, requiring a separate decision and never becoming a competing local financial source of truth.

Rules 26, 27, 37, 53 and 66 carry this aligned direction. The Local-first/Supabase authority conflict is therefore **RESOLVED at the canonical Rules level**. The older §6 wording remains as a historical snapshot finding, not an open architecture decision.

This clarification does not select a Schema V1 candidate, close Gate C, authorize DDL or production wiring, or alter the approved schema-evolution requirements in this Addendum.
