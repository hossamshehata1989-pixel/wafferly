# ADR-087 — Drift Schema Evolution and Domain Extensibility Policy

**Status:** OWNER-APPROVED — CANONICAL ADR
**Approval date:** 2026-12-04
**Decision Authority:** Project Owner
**ADR Number:** ADR-087 (Owner-approved and final).
**Decision Type:** Local Persistence Architecture, Schema Evolution, Domain Boundaries
**Scope:** Define how Wafferly may evolve its SQLite/Drift schema after the initial Hive-to-Drift cutover without treating the initial schema as permanently frozen.
**Related Decisions:** ADR-003, ADR-007, ADR-034, ADR-075, ADR-081, ADR-082, ADR-083, subject to verification of the canonical live-repository versions.

> **Canonical registration note:** The Project Owner explicitly approved ADR-087 and its number. This file is the canonical decision document for ADR-087. The supplied repository snapshot identifies this file as untracked; this documentation update does not stage or commit it. Registration does not authorize DDL, code generation, schema changes, migrations, or implementation.

## 1. Context

Wafferly is moving from Hive to SQLite through Drift. The migration establishes a reliable local persistence foundation, including relational constraints, real database transactions, durable idempotency, and a maintainable schema.

The initial Drift schema is a versioned starting point. It is not a promise that every possible future feature has already been anticipated, and it is not a permanent schema freeze. New product capabilities may require deliberate, ordered, tested schema migrations after cutover.

Extensibility must not become an excuse to create one generic table for every possible entity, duplicate financial truth inside feature modules, bypass the FinancialOperationEngine, or weaken the accepted Books, Ledger, Money, Atomicity, and Idempotency rules.

This ADR clarifies post-cutover schema evolution. It does not replace or reopen ADR-075's initial Hive-to-Drift cutover strategy.

## 2. Decision

### 2.1 Initial schema is a baseline, not a permanent freeze

1. The first accepted Drift schema establishes the initial database baseline and version.
2. That baseline may be extended in later releases by adding tables, columns, indexes, constraints, relationships, and domain-specific persistence structures through explicit versioned migrations.
3. Wafferly must not require every hypothetical future product domain or every possible future field to be designed and implemented before the initial Hive-to-Drift cutover.
4. The initial schema must cover the persisted entities and approved capabilities required by the explicitly approved cutover scope.
5. The absence of a genuinely future domain's tables from the initial schema is not, by itself, a migration blocker.
6. A future feature may require a schema change. That is normal schema evolution, not evidence that the initial migration failed.

**Existing approved product scope is preserved:** This ADR does not move, defer, or downgrade any capability already marked in scope before launch in the canonical `Wafferly_Project_Rules.md` or another accepted product decision. In particular, the supplied 2026-11-29 Project Rules snapshot marks Scheduled Financial Actions, Financial Projection, Investments, Debt, Multi-Currency, and the listed ADR-013+ capabilities as in scope before launch. Their required persisted contracts must be mapped against the initial cutover scope. They must not be reclassified as post-cutover features merely because this ADR permits later schema evolution. Any sequencing change requires a separate explicit Project Owner decision.

### 2.2 Shared core and domain-owned persistence

1. Shared financial and application foundations remain owned by their established domains and canonical decisions. This includes Books, Accounts, Transactions, Ledger/Journals, currencies and monetary persistence, financial operation execution, identity/ownership dimensions, and shared scheduling where applicable.
2. Each product domain owns the records that describe its specialized subject matter. Examples include investment instruments/positions/lots/valuations, property/unit/ownership details, rental contracts, and financing-specific contract/schedule details.
3. A domain may add its own typed tables and repositories without requiring a redesign of unrelated domains, provided it respects shared identifiers, ownership/Book scope, referential integrity, and applicable financial operation contracts.
4. Domain-owned tables are not independent financial ledgers. They must not create a parallel balance authority, shadow account balances, duplicate posted Ledger Entries, or bypass the FinancialOperationEngine for authoritative financial effects.
5. Domain modules may coordinate through stable domain contracts and identifiers. They must not depend on another domain's private table layout as an undocumented integration contract.
6. Do not introduce a universal Entity-Attribute-Value table or a single generic catch-all asset table as a substitute for explicit domain models. Generic structures may be used only for genuinely shared metadata with a clearly defined contract; they must not obscure typed financial meaning or class-specific invariants.

### 2.3 Versioned schema migration is the standard extension mechanism

1. Every persisted schema change must increment the database schema version and provide an explicit migration path from the prior supported version.
2. Migrations must be ordered and deterministic. A supported upgrade path must not skip required intermediate migrations.
3. A migration must define its preconditions, schema changes, data transformation/backfill (if any), postconditions, and failure behavior.
4. Schema changes should follow **expand → migrate → contract** where practical:
   - **Expand:** add the new table/column/index/relationship without immediately destroying or reinterpreting existing data.
   - **Migrate:** populate or transform data explicitly where required, using deterministic rules and validation.
   - **Contract:** remove obsolete structures only in a later, separately reviewed migration after all application readers/writers have stopped using them and the data-retention impact is understood.
5. Additive changes are preferred when they meet the requirement. A destructive change, table rebuild, field removal, key reinterpretation, or data-discarding migration requires explicit impact analysis and Project Owner approval before implementation.
6. Migrations must not silently invent financial history, acquisition dates, costs, exchange rates, income, payments, valuations, or ownership facts. Unknown historical facts remain unknown or are represented through an explicitly approved tracking-start/opening state.
7. Migration code must not perform network-dependent work or rely on a remote service to open or upgrade the local database. The local schema upgrade must work offline.
8. The application must not silently treat a failed migration as success, open a partially upgraded schema, or fall back to a stale Hive store after Drift has accepted writes.

### 2.4 Preserve shared financial boundaries during domain expansion

1. The FinancialOperationEngine remains the sole command boundary for authoritative financial operations, in accordance with accepted financial-engine decisions.
2. Repositories participating in one logical financial operation must use the same transaction-scoped Drift/SQLite UnitOfWork context, as required by ADR-075. A domain repository must not open an independent database connection/transaction for part of that operation.
3. If a new domain feature creates a financial effect, it must provide a domain intent/contract to the FinancialOperationEngine. Domain-specific rules remain owned by that domain; posting and authoritative financial effects remain within the shared financial boundary.
4. Posted Ledger Entries remain the balance authority after Drift cutover, according to ADR-082. Domain records may describe quantities, contracts, schedules, valuations, and lifecycle state, but may not become a competing balance source.
5. Monetary persistence must comply with ADR-081, and domain calculations must continue to comply with ADR-034. Adding a domain does not authorize floating-point `double` as authoritative financial arithmetic or a change to currency precision rules.
6. Book, ownership, member, actor, and financial-attribution relationships must follow the accepted identity and account-authority decisions. A new domain must not invent its own incompatible ownership model.

### 2.5 Migration compatibility and data safety

1. Every migration must preserve existing user data unless an explicit, separately approved decision defines a safe disposition for the affected data.
2. A migration must not silently drop rows, change stable identifiers, detach records from their Book/Account/owner, reinterpret amounts or currencies, or alter already-posted financial history.
3. If a transformation is required, retain sufficient provenance to explain what changed and validate the transformation against prior records.
4. The supported upgrade path is forward migration from explicitly supported prior schema versions to the new version. Application downgrade compatibility is not assumed; it must be separately designed and tested before being promised or used.
5. Backup/restore, encryption, and recovery remain governed by their applicable security/release decisions and ADR-075. This ADR does not define a new backup format, encryption mechanism, or recovery protocol.
6. The Hive-to-Drift cutover remains governed by ADR-075. This ADR does not add a general-purpose Hive importer, production dual-write, Hive fallback, or a customer-data migration runner. After cutover, later schema evolution is Drift-to-Drift evolution.

### 2.6 Domain feature delivery contract

Before a new persisted feature is implemented, its change proposal must identify:

1. **Domain owner:** which domain owns the feature's business rules and records.
2. **Persistence impact:** whether it needs new tables, columns, indexes, constraints, or data transformation.
3. **Shared-core impact:** whether it genuinely needs a change to Books, Accounts, Transactions, Ledger, Money, identity, or another shared contract; if yes, explain why a domain-local extension is insufficient.
4. **Financial boundary:** whether the feature creates, changes, or merely describes a financial effect, and how it uses the FinancialOperationEngine and UnitOfWork.
5. **Migration path:** schema version increment, ordered migration, preservation/backfill rules, and rollback/failure behavior.
6. **Verification:** migration tests, domain invariant tests, financial correctness tests, and compatibility tests for existing data.

A new feature must not be rejected solely because its tables were not included in the initial Drift schema. It may proceed through this change contract, subject to normal product, architecture, and release approvals.

## 3. Consequences

### 3.1 Positive consequences

- Wafferly can add a genuinely new domain after initial Drift cutover without rebuilding unrelated domain tables.
- The initial cutover can focus on the explicitly approved cutover scope and stable shared foundations instead of speculative implementation of every hypothetical future domain.
- Each domain can evolve its own typed persistence structures while using shared financial and identity contracts.
- Schema changes become visible, reviewable, versioned, and testable rather than implicit changes hidden inside application code.
- Data preservation and financial correctness remain explicit requirements during future feature additions.

### 3.2 Costs and trade-offs

- The project must maintain migration history and test fixtures for supported prior schema versions.
- Schema changes require review and tests; they are not equivalent to adding a Hive Box without persistence migration planning.
- Some future features may legitimately require a shared-core change. This ADR does not prohibit such changes; it requires them to be explicit, justified, and versioned.
- Destructive changes may require more than one release/migration step under expand → migrate → contract.

### 3.3 Risks if this ADR is not followed

- The initial schema may be overbuilt with speculative tables and fields.
- Teams may avoid schema changes and force unrelated domains into generic tables.
- Feature modules may create duplicate financial records or independent balance calculations.
- A future migration may silently corrupt or discard user data.
- Developers may mistake an initial schema baseline for a permanent freeze and unnecessarily block product development.
- Approved pre-launch capabilities may be accidentally deferred by misreading schema extensibility as permission to reduce product scope.

## 4. Required Implementation Policy

For every schema-changing feature after the initial Drift cutover:

1. Create/update the domain design and identify the schema impact before writing DDL.
2. Increment the schema version and add the migration in the project's canonical Drift migration mechanism.
3. Keep migration logic separate from UI flows and domain business logic.
4. Ensure foreign-key enforcement and relevant SQLite constraints are enabled and verified on every database connection, in line with accepted persistence rules.
5. Test migration from the immediately prior supported version and from the oldest version the app explicitly continues to support.
6. Verify both a fresh database created directly at the latest schema and an upgraded database arrive at equivalent valid structures and required seed state.
7. Verify record counts, stable IDs, relationships, monetary values, Book scoping, and applicable financial invariants before accepting the migration.
8. Test migration failure behavior. A failed migration must not leave the app operating on a partially upgraded database or claim success.
9. Do not mark a migration complete, a domain implemented, or a release gate closed merely because DDL/code generation succeeds.
10. Record the migration, evidence, and schema-version change in the project's canonical technical and ADR registers.

## 5. Acceptance Criteria

This policy is considered implemented only when the project demonstrates all of the following:

- [ ] A documented initial Drift schema version exists and its scope is explicit.
- [ ] A representative post-cutover domain addition can add domain-owned typed tables through a new schema version without rebuilding unrelated domain tables.
- [ ] Existing rows and stable identifiers survive the migration unchanged unless a documented transformation is explicitly required.
- [ ] Foreign keys, uniqueness constraints, CHECK constraints, and Book/ownership boundaries remain enforced after migration.
- [ ] A failed migration is safely rolled back or leaves the database in a clearly recoverable, non-operational state; it is never treated as a successful upgrade.
- [ ] A fresh database and an upgraded database both satisfy the same target schema and required seed invariants.
- [ ] Financial operations involving the new domain still pass shared UnitOfWork atomicity and idempotency tests where applicable.
- [ ] Posted Ledger Entries remain the sole balance authority; no domain creates a parallel financial truth source.
- [ ] The migration path works offline and does not depend on Hive fallback or cloud availability.
- [ ] The initial cutover-scope matrix accounts for the existing approved pre-launch capabilities and records any proposed sequencing change as a separate Owner decision.

These are acceptance criteria for policy/implementation evidence. They are not claims that the current project has already passed them.

## 6. Explicitly Out of Scope

- Implementing Investments, Real Estate, Rental, or any other new product domain as part of this ADR.
- Designing the complete future schema for every current or hypothetical asset class.
- Replacing domain-owned typed tables with a universal generic entity/attribute schema.
- Changing the accepted FinancialOperationEngine, Ledger, Books, Money, identity, idempotency, or atomicity authorities.
- Reopening or replacing ADR-075's pre-release clean-start Hive-to-Drift cutover strategy.
- Creating a general-purpose Hive-to-Drift customer migration, runtime dual-write, or automatic Hive fallback.
- Defining cloud sync schema, multi-device conflict resolution, encryption, backup format, or downgrade support.
- Authorizing any DDL, code, migration, repository, or release change by itself.

## 7. Relationship to ADR-075

This ADR is a focused clarification and extension of the post-cutover schema-evolution policy. It must be read together with ADR-075, not as a replacement for it.

- ADR-075 governs the initial Hive-to-Drift cutover, clean-start assumption, single authoritative local store, no dual-write/no silent Hive fallback, real Drift UnitOfWork, and accepted financial persistence boundaries.
- This ADR governs how the Drift schema may evolve after that cutover as new product domains and features are added.
- The initial Drift schema is a baseline. Later Drift schema versions are expected and permitted under the controls in this ADR.
- This ADR does not amend or resolve the separate conflict between the supplied `Wafferly_Project_Rules.md` Supabase-source-of-truth wording and ADR-075's local-first direction. That conflict remains an explicit Owner-level blocker and must be resolved under the project's rules governance before affected application architecture is changed.
- If this ADR appears to conflict with ADR-075 or another accepted authority, do not silently change the older decision. Record the exact conflict and obtain explicit Project Owner approval for an amendment or a separate superseding decision.

## 8. Approval and Status

**Decision content:** Approved by the Project Owner on 2026-12-04.
**Canonical ADR:** ADR-087.
**Canonical path:** `docs/02-ADR/ADR-087-DRIFT-SCHEMA-EVOLUTION-AND-DOMAIN-EXTENSIBILITY.md`.
**Owner approval:** Confirmed.
**Documentation registration:** Recorded in the central Architecture Decision Log.
**Implementation authorization:** Not granted by this ADR alone. No DDL, code generation, schema change, migration, or financial workflow implementation is authorized by this registration.
