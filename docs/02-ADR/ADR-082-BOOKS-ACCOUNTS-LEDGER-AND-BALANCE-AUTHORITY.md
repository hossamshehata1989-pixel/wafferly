# ADR-082 — Books, Accounts, Ledger and Balance Authority

**Status:** Accepted
**Date:** 2026-11-06
**Decision authority:** Explicit user approval in Gate D — Approved Decisions, Executable Schema & SQLite Proof (submitted 2026-11-06).
**Scope:** Local financial identity, ledger-based account balances, posting integrity, dates, system accounts, and relevant schema boundaries.
**Related:** ADR-007 (Financial Engine is the only writer of Financial Truth), ADR-015 (Financial Corrections), ADR-021 (Financial Truth Boundary & Opening Balance Modeling), ADR-034, ADR-075, ADR-081.

## Context

The accepted conceptual financial architecture identifies Accounts, Transactions and Ledger as financial truth, but current Hive `BalanceService` derives balances from effective Transactions and current bootstrap uses `MemoryFinancialUnitOfWork`. Gate D explicitly approves posted Ledger Entries as the balance calculation authority after Drift cutover. Transaction remains the immutable event/provenance source and is not removed.

## Decision

### Books and ownership

- Financial records and ledger postings are scoped to a Book. Book ownership is explicit; member/actor attribution is separate from owner identity.
- A shared Chart-of-Accounts definition has one stable identity across Books. Actual ledger account instances, journal groups, entries, and resulting balances are Book-scoped. A globally shared chart definition must never imply globally shared user balances.
- User Accounts retain independent Group, Type, Nature, Book, Member/Owner, Currency, System/User and Archive/Lifecycle dimensions. Persist stable textual codes, never Hive enum ordinals.
- Group codes are `liquidity`, `investments`, `liabilities`, `receivable`, `savings`. Group, Type and Nature are separate attributes. Real Savings accounts remain asset Accounts; virtual goal reserves/allocations are not Accounts or shadow balances.
- User Account identifiers and Ledger Account identifiers are distinct. System chart accounts (Expense, Opening Equity, Reconciliation Equity) are Ledger Accounts and never fake user Accounts.

### Transactions, journals and balance authority

- Transaction records the event, semantics and provenance. A Journal groups its accounting result. Posted Ledger Entries are authoritative for calculating Book Account balances after the Drift cutover.
- After cutover, `BalanceService` must derive balances from posted Ledger Entries, joined through the Account-to-Ledger mapping and filtered by Book and currency. Transaction-derived balance must not remain a competing source.
- For a debit-normal ledger account, balance is total debits minus total credits. For a credit-normal account, balance is total credits minus total debits. Assets (including cash, bank, savings, investments and receivables) are normally debit balance; liabilities (including Temporary Debt) normally credit balance; chart accounts carry explicit normal side.
- Never aggregate unlike currencies without an explicit conversion operation. No independently writable balance source is permitted. Any later performance projection is derived/rebuildable and not authoritative.
- Every posted financial event requiring accounting effect has a posted Journal and Entries. Validate event↔journal↔entry links, Account↔Ledger mapping, same Book, currency, balanced debit/credit totals per currency and correction/invalidation effects. No posted event may exist without its required accounting effect.

### Posting boundary and system accounts

- FinancialOperationEngine is the sole command boundary for financial operations. A future Drift UnitOfWork owns one real SQLite transaction; repositories for an operation share the same transaction-scoped executor/context and do not open independent connections/transactions.
- A Temporary Debt liability Account is one fixed system Account per Book with `system_key = 'temp_debt_account'`, unique within Book. Create it lazily at first genuine need, not for every Book. Account and mapped ledger identity are created in the same transaction as its first operation; failure rolls all back. Its expense/settlement transaction representation remains unresolved; this ADR does not implement that workflow.
- Ordinary expenses may use liquidity Accounts and real Savings Accounts if available funds after active reservations suffice. Savings may not be rejected only due to Group. Investment positions and receivables are not silently added as ordinary expense sources; sale/collection have dedicated semantics. Spending from Savings should show a user-facing warning; warning does not replace financial validation.

### Opening Balance and reconciliation

- Opening Balance details identify one affected user Account, positive amount/currency, effective instant/local date and stable operation identity. The corresponding equity side is the Opening Equity Ledger Account, never a user Account FK. Positive asset opening: debit asset, credit opening equity. Positive liability opening: credit liability, debit opening equity.
- Reconciliation details separately identify target user Account, observed amount, reference/recorded balance, signed difference, reason, actor, event time/local date and stable identity. The reconciliation equity counterpart is a Ledger Account ID. Never put a Ledger Account ID in an Account foreign key.
- Correction/invalidation is append-only. Posted Transaction rows are not hard-deleted. Corrections link original and replacement; invalidations preserve the original; journal reversals/replacements append. All affected links and entries commit atomically. Preserve reason, actor, time/local date and operation identity.

### Dates and time zones

- Financial Transactions and Ledger Entries preserve UTC event instant (`occurred_at_utc`), immutable canonical local date (`local_date`, `YYYY-MM-DD`) and IANA `time_zone_id` used to derive it.
- Local date is a historical snapshot and does not change with device travel, later Book timezone changes or DST database updates. Book timezone itself is an IANA identifier. Default Egyptian Book timezone is `Africa/Cairo` unless configured otherwise; use IANA timezone data at event instant, never hardcoded permanent UTC+02:00 or SQLite machine-local `localtime`.
- Lines of one financial event inherit matching transaction/journal local-date/timezone metadata unless an explicitly approved multi-timezone operation applies. Index common Book/local-date lookups.

### Schedule occurrence identity

- Occurrences are keyed uniquely by `(schedule_rule_id, canonical_slot_key)`; an opaque formatted ID alone is not the semantic uniqueness contract.
- Slot key is derived from recurrence frequency, rule timezone and actual recurrence semantics: a local date for date-based recurrence, or a local date/time/instant for time-specific recurrence. Preserve the existing full ISO `ScheduleOccurrence.idFor` behavior until a compatible, explicit identity migration is accepted; do not silently coerce it to date-only.
- Schedule timezone and daylight-saving ambiguity/nonexistent local-time handling must be documented before schedule execution schema/workflow is enabled. Occurrence identity is not part of the first cash expense slice, but the core schema must not freeze an incompatible identity.

## Rationale

The posted ledger is the accounting record of effects. Using it for balances keeps balance calculation consistent with the approved double-entry accounting contract, corrections and reversals, and preserves Transaction as the source event. Separating globally shared chart definitions from Book-scoped postings prevents cross-Book balance leakage. Dedicated detail records prevent chart IDs from being misused as user Accounts. Immutable local-date snapshots preserve the historical meaning of financial reports.

## Consequences and constraints

- This is an explicit architectural change from current Hive `BalanceService`; it takes effect for balance authority only after the Drift cutover. Before cutover, accurately describe current implementation as transaction-derived.
- Ledger posting becomes mandatory and must be atomic with event records, correction/invalidation effects and durable idempotency receipt as required.
- Account balance reads use each mapped ledger account’s normal side, Book and currency. Aggregate overflow follows ADR-081 and must fail explicitly; no approximate fallback is permitted.
- Transactions and their important metadata remain stored. A Ledger-only model without transaction event/provenance is rejected.
- The unique shared chart definition does not permit global ledger balances; postings are Book-scoped.
- Group/Type/Nature consistency constraints must preserve the current mapping and explicitly handle legacy `rosca`, `savingCircle`, and `moneyBorrowed` values without silent defaulting. This ADR does not relabel historical circle accounts.
- Temporary Debt account cardinality and lazy creation are accepted; the transaction/settlement semantic remains a separate open approval.
- Existing `representative_schema.sql` does not implement this complete contract and remains a representative M3.3 subset.

## Rejected alternatives

- Continue deriving authoritative balances from Transaction records after cutover: this leaves the newly approved ledger authority unimplemented and duplicates effect interpretation.
- Delete Transaction and retain only ledger: loses event meaning, category, source/provenance, operation links and user-entered detail.
- Store equity chart accounts as user Accounts: confuses chart identity with user-owned financial positions and breaks Account semantics.
- Store a single Book-independent user balance: risks cross-Book leakage.
- Use one universal debit-minus-credit formula: produces wrong signs for credit-normal liability accounts.
- Recompute historical local dates from current device timezone: changes prior reports after travel/settings/DST updates.
- Force schedule identity to the current SQL date-only key without reconciling full ISO identity: may collapse distinct recurrence slots.

## Validation implications

Tests must verify Book isolation, shared chart identity with Book-scoped postings, Account group/type/nature constraints, one temp system key per Book and same key in another Book, normal-side asset/liability balances, posted-only balance reads, balanced journals per currency, opening balance asset/liability directions, reconciliation equity direction, immutable date/timezone metadata including Africa/Cairo DST and Book timezone changes, occurrence slot uniqueness, append-only correction/invalidation and all-or-nothing financial transactions. Real SQLite transaction tests are required; compensation callbacks alone are insufficient evidence.
