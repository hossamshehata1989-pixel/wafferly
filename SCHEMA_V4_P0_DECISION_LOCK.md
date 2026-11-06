# Schema v4 P0 Decision Lock

**Review record:** Gate D, 2026-11-06
**Decision source:** Explicit Gate D approval. See accepted [ADR-081](docs/02-ADR/ADR-081-MONEY-PERSISTENCE-AND-PRECISION.md), [ADR-082](docs/02-ADR/ADR-082-BOOKS-ACCOUNTS-LEDGER-AND-BALANCE-AUTHORITY.md), and the P0 amendment in [ADR-075](docs/02-ADR/ADR-075-HIVE-TO-SQLITE-DRIFT-MIGRATION.md).
**Artifact:** [schema_v4_core.sql](docs/implementation/schema_v4_core.sql)

This is a locked P0 decision record and executable core schema, not a claim that the full application has migrated or that every product workflow is settled. Gate A conflicts in ADR-052–066 remain nonbinding. Existing financial records stay on Hive until a separately approved Drift cutover.

## Accepted P0 contracts

- `Transaction` records event meaning and provenance. A `Journal` groups its accounting effect. Posted `Ledger Entries`, joined through the account-to-ledger mapping and filtered by Book and currency, become the balance authority after cutover.
- Debit-normal balance is debits minus credits; credit-normal balance is credits minus debits. The schema persists the normal side in shared chart definitions. Repository balance aggregation must use checked `BigInt`/Decimal and fail if the supported range is exceeded.
- Currency amounts persist as signed SQLite INTEGER minor units, bounded to ±9,000,000,000,000,000. `Money` remains Decimal. Conversion rejects inexact precision and overflow. Launch scales are EGP/USD/EUR/SAR/AED=2; KWD=3 is seeded but input-disabled. Named calculations may use HALF_AWAY_FROM_ZERO only where their operation authorizes rounding.
- Shared `chart_accounts` identify accounting roles across Books. `ledger_accounts`, Account mappings, Transactions, Journals, Ledger Entries and balances are Book-scoped. Group, type and nature are stable textual codes, independently constrained.
- One system Account with `system_key='temp_debt_account'` is allowed per Book. It is created lazily with its ledger mapping in the future operation's SQLite transaction. Temporary Debt expense/settlement semantics remain unresolved and are not implemented here.
- UTC instant, immutable canonical local date and IANA timezone are stored on transaction, journal and ledger-entry rows. Application code computes timezone-aware local dates; SQLite machine-local time is not authoritative.
- The Drift `FinancialUnitOfWork` must own one real SQLite transaction shared by all participating repositories. Writes, postings, correction/invalidation history and durable replay records commit together or roll back together. No cross-Hive compensation or Hive/Drift dual-write is accepted after cutover.
- Budgets do not currently have an authoritative currency. Budget actuals must be reported by currency and excluded from limit comparison until a budget-currency decision exists.

## Table inventory and role

| Table | Purpose and truth role | Identity / scope | Lifecycle and deletion |
|---|---|---|---|
| `currencies` | Reference scale and input policy | `code`, global | Seed/reference data; FK restricts deletion |
| `books` | Book owner, name, base currency and IANA timezone | `book_id`, global identity | Root owner record; referenced deletes restricted |
| `members` | Book-scoped attribution identity | `(book_id, member_id)` | Active/archive state; referenced deletion restricted |
| `chart_accounts` | Shared accounting classification and normal side; not a balance | `chart_account_id`, global | Seeded shared definitions; referenced deletion restricted |
| `accounts` | Book-owned financial positions, type/group/nature/currency and ledger link | `(book_id, account_id)`; one link per Book | Active/archive; key and identity updates need repository policy |
| `ledger_accounts` | Book-scoped posting identities mapped to shared chart role and optionally a user Account | `(book_id, ledger_account_id)` | FK restricts deletion after use; mapping mutation must be prevented once posted history references it |
| `transactions` | Financial event, meaning, amount and provenance | `(book_id, transaction_id)` plus operation identity unique per Book | Draft→posted; posted update/delete blocked; correction/invalidation is append-only intent |
| `opening_balance_details` | Opening event details; not an equity Account | `(book_id, transaction_id)` | Insert validation ties it to the matching initial-balance event; repository must prohibit mutation/deletion |
| `reconciliation_details` | Observed/reference/difference data for a reconciliation event | `(book_id, transaction_id)` | Difference and currency validated; repository must prohibit mutation/deletion |
| `financial_corrections` | Links original and replacement Transactions with reason/actor/time/operation identity | `(book_id, correction_id)` | Append-only; source terminality is mutually exclusive with invalidation |
| `financial_invalidations` | Preserves invalidation intent and provenance for an original Transaction | `(book_id, invalidation_id)` | Append-only; source terminality is mutually exclusive with correction |
| `journals` | Accounting effect lifecycle for a Transaction | `(book_id, journal_id)`; one primary per Transaction | Draft→posted; posting trigger validates balance and selected operation invariants; posted update/delete blocked |
| `ledger_entries` | Accounting lines used for balance derivation | `(book_id, entry_id)` and unique line per journal | Draft journal only for insert; posted lines immutable; entries are financial truth |
| `financial_idempotency_receipts` | Durable operation fingerprint and completed result marker | `(book_id, operation_namespace, idempotency_key)` | Durable; result children preserve replay references; do not delete |
| `idempotency_transactions` | Ordered Transaction IDs in a replay result | Receipt scope + ordinal | Only posted Transactions may be attached; receipt FK restricts deletion |
| `idempotency_mutations` | Ordered non-Transaction mutation references in a replay result | Receipt scope + ordinal | Durable result data; operation-specific interpretation belongs to repository |
| `idempotency_balance_changes` | Optional signed per-account/currency result summary, never balance authority | Receipt scope + ordinal | Durable result data; not a writable balance projection |
| `schedule_occurrence_keys` | Deterministic recurrence slot identity | `(book_id, occurrence_id)` and unique rule/slot | Future-facing identity foundation; occurrence execution is out of first slice |

### Writer and atomicity contract

The SQL artifact supplies constraints and a journal finalization trigger. It does not define or provide the production writer. `FinancialOperationEngine` is the command boundary; Drift repositories receive one `FinancialUnitOfWork` transaction-scoped executor. The repository must insert and validate the whole draft event/journal/lines, finalize the journal, mark the transaction posted, write the receipt/results, and commit within that one database transaction. Any exception rolls back every write.

The schema permits separate status transitions because SQLite cannot require a caller to commit a multi-table operation in one transaction. Therefore a direct client can commit a posted journal while leaving its Transaction draft. Production correctness depends on the Engine/UnitOfWork boundary, which is not implemented in Gate D.

## First slice, MVP foundations and later workflows

**First Drift cash expense slice:** Book and currency references; member identity; mapped cash Account/Ledger Account; Transaction metadata; primary Journal and Ledger Entries; per-currency balance validation; receipt and replay results; real SQLite transaction; checked balance query. No legacy store dual-write.

**MVP schema foundations:** account groups/types, debit/credit normal side, opening/reconciliation details, append-only correction/invalidation links, account ownership/actor attribution, occurrence identity, currency scale, durable receipts, and investment Account classification. UI can arrive later without removing these structural requirements.

**Later workflow entities:** Temporary Debt expense/settlement operation design; financing schedules/contracts and disputed policy; Saving Circle/Money Cycle; budget currency and envelope semantics; commitment currency/category; investment instruments, quantity precision, cost basis and valuation; IFUP/provider watermark and matching; FX execution. Do not create generic tables without an approved domain contract.

## Clarifications and known schema limits

1. `accounts.owner_id` is stored as a required text identity but has no FK or constraint tying it to `books.owner_id` or a member identity. Current Hive `Account` requires `memberId` and has no equivalent `ownerId`. Clarify the owner-versus-member mapping before production persistence; this is a first-slice implementation blocker if ownership isolation depends on it.
2. The DDL guarantees a single idempotency receipt identity and stores replay result rows. Same-key/same-fingerprint replay and same-key/different-fingerprint rejection before financial writes require repository logic. This schema-only artifact cannot prove deterministic replay after reopen.
3. Correction/invalidation and detail rows have restrictive FKs and posting relationships, but the schema does not yet enforce every multi-table completion shape (for example both reversal and replacement posting for every correction). That invariant belongs in an operation-specific finalization contract and is not claimed as complete here.
4. The DDL blocks shared Chart Account edits and Account/Ledger Account ownership, classification, currency or mapping changes after posted history. Account display-name and archive/lifecycle policy remains repository-owned.
5. The artifact intentionally has no Budget, Commitment, Investment instrument/lot, FX, Temporary Debt operation, Financing, Money Cycle, or IFUP workflow tables. Their product semantics are unresolved or later-scope; do not infer that the core model completes those workflows.
6. Reconciliation signed differences are preserved, but the posted example covers a positive difference. Negative-difference direction needs its own repository/schema regression before workflow release.
7. `SUM(INTEGER)` in journal finalization fails explicitly on SQLite integer overflow; it is not an unbounded balance strategy. Balance reads must fetch rows and accumulate with checked arbitrary precision unless a safe aggregate bound is proven.

These are explicit open implementation clarifications; none changes the Accepted ADRs or resolves disputed Gate A decisions.
