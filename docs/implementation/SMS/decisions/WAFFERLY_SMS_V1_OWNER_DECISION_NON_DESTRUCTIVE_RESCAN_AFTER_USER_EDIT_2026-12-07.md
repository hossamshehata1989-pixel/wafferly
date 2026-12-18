# WAFFERLY — SMS V1 Owner Decision Record
# Non-Destructive Rescan After User Edit

**Decision date:** 2026-12-07  
**Decision status:** OWNER-APPROVED  
**Scope:** SMS-originated transaction behavior when the user has edited the linked Wafferly transaction and later initiates Rescan/reparse.  
**Authority:** Explicit Project Owner approval in the conversation dated 2026-12-07.

## 1. Approved product decision

When an SMS source event is already linked to a Wafferly transaction and the user has edited that transaction, a later explicit Rescan is **non-destructive**.

1. **Never silently overwrite the user's edit.** Newly parsed values do not replace current transaction values automatically, regardless of parser/template version or source reprocessing.
2. **Conflict goes to explicit review.** If newly parsed source data materially differs from the current edited transaction, Wafferly presents the discrepancy for user review. The current transaction remains unchanged until the user deliberately chooses a reconciliation action.
3. **No second transaction for the same linked event.** Rescan is not a new financial event. It must not create a duplicate financial transaction for a source event already linked to an existing transaction. If no material difference exists, Rescan is a financial no-op.
4. **Explicit reconciliation uses normal financial boundaries.** Any user-accepted changes must go through the ordinary owning-domain transaction-edit path and `FinancialOperationEngine` wherever financial effects require it. Parser, AI, Receiver, Backfill, and Rescan do not gain independent financial write authority.
5. **Prevent stale review overwrite.** A review result generated before a later user edit must not overwrite that newer edit when confirmed. The current transaction state must be revalidated at confirmation time.
6. **Deletion suppression remains authoritative.** Rescan must not recreate the exact source occurrence/event whose SMS-originated transaction the user deleted, while the required identity/suppression evidence is available.
7. **Similarity is not identity.** Similar amount, merchant, date, currency, or event signature alone does not prove the same source occurrence/event. A genuinely distinct source occurrence remains independently processable, and a deliberate manual transaction is not blocked solely because its attributes resemble an SMS-originated transaction.
8. **Uncertain identity fails closed.** If source identity is uncertain after Restore, key loss, or source-correlation failure, do not Auto Record or silently create another financial transaction; keep the case in review/recovery.

## 2. What this decision does not approve

This is a product-behavior decision. It does **not** approve or validate:

- A database schema, table/column/index, event-locator algorithm, edit-revision field, or Drift migration.
- The exact Review UI, field-level diff, selective application, or full-update interaction.
- A concurrency/locking/optimistic-revision implementation or crash-recovery protocol.
- Direct Parser/AI writes, a second ledger, or any financial writer outside the owning domain and `FinancialOperationEngine`.
- Repository, ADR, code, schema, migration, Git commit, or push changes.

## 3. Required acceptance tests

1. Rescan of an unchanged already-linked event causes no financial write and creates no duplicate transaction.
2. Rescan after a user edit with changed parsed values creates a reviewable difference while leaving the transaction unchanged.
3. Rejecting/ignoring a reconciliation suggestion leaves the current transaction unchanged.
4. Accepting a suggestion uses the ordinary owning-domain edit path and `FinancialOperationEngine`, with no direct Parser/AI write.
5. A user edit made after a review item was generated cannot be overwritten by confirming that stale item.
6. Rescan of an exact user-deleted source event does not recreate it while suppression evidence remains applicable.
7. A distinct occurrence with similar financial attributes remains independently processable.
8. A manually created transaction with similar attributes remains allowed.
9. Uncertain source identity does not trigger Auto Record or a silent second transaction.

## 4. Governance and status

The product rule is **CLOSED / OWNER-APPROVED** as of 2026-12-07. Exact reconciliation UX, source/transaction linkage, edit-revision tracking, concurrency, schema, recovery, and all implementation evidence remain **OPEN / NOT VERIFIED**.

The decision is reflected in `WAFFERLY_SMS_REV2_2_AMENDMENT_TEXT_DRAFT_N_2026-12-07.md` as proposed amendment text. The original `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md` remains unchanged. This record does not canonically register or amend an ADR and does not authorize repository, implementation, or Git changes.
