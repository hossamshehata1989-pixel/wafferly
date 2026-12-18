# WAFFERLY — SMS V1
# Owner Decision Record — Do Not Recreate a User-Deleted SMS Transaction

**Decision date:** 2026-12-06  
**Decision authority:** Project Owner  
**Decision status:** Owner-confirmed product decision  
**Related decisions:**
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AI_REVIEW_ONLY_FOR_AUTO_RECORD_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_INITIAL_EVENT_SCOPE_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_SETUP_DEFAULT_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_NOTIFICATION_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_LOCK_SCREEN_NOTIFICATION_PRIVACY_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORDED_TRANSACTION_STANDARD_EDIT_DELETE_2026-12-06.md`
- `WAFFERLY_SMS_REV2_2_SOURCE_IDENTITY_AND_OCCURRENCE_REVIEW_REV3_2026-12-06.md`

---

## 1. Decision

The Project Owner confirms the following behavior:

> When a user deletes a financial transaction that originated from an SMS event, Wafferly must not recreate that same transaction from the same source occurrence and event during later processing.

This suppression must remain effective across ordinary app restarts, repeated SMS processing, Backfill, and user-initiated Rescan, as long as the system can identify the same source occurrence/event and the required suppression evidence is retained.

The deletion applies to the financial transaction through the normal Wafferly transaction deletion flow. It does not mean the SMS system should forget that the user deliberately deleted the transaction.

## 2. Scope and identity boundary

The suppression applies to the same:

- `SourceOccurrence` (the specific source appearance); and
- `eventLocator` / event identity within that occurrence.

It does **not** automatically suppress a separate source occurrence merely because its message fingerprint, amount, merchant, currency, or event signature resembles the deleted event.

Distinct occurrences remain distinct. A possible financial duplicate may be surfaced for review, but content similarity alone must not silently merge or suppress a separate occurrence.

## 3. Required product behavior

1. If the user deletes an SMS-originated transaction through the normal transaction deletion flow, Wafferly records a minimal source/event disposition sufficient to prevent that same event from being recreated.
2. Re-reading the same Inbox row through Backfill, Receiver/Inbox reconciliation, app restart, or an explicit Rescan must not recreate the deleted transaction or silently generate a fresh equivalent Candidate for the same source event.
3. A legitimate, separate source occurrence must still be processed independently, even when its content or financial attributes are similar.
4. The marker is a suppression/audit disposition, not a financial transaction, not a hidden copy of the deleted transaction, and not a second ledger.
5. The SMS origin may remain represented through the minimum source/provenance metadata required for correct deduplication and audit, subject to the applicable retention and privacy policy.
6. The same principle applies whether the original transaction was created through `AUTO_RECORD` or through user confirmation of an SMS-derived Candidate, unless a later owner decision explicitly defines a narrower scope.

## 4. Minimum retained data and privacy

The system should retain only the minimum non-body metadata required to recognize the same source occurrence/event as already handled. Depending on the final accepted schema, this may include:

- stable internal `occurrenceId`;
- stable event locator or event-level identity;
- a controlled disposition such as `USER_DELETED_TRANSACTION`;
- the relevant financial transaction/operation reference or a non-reversible reference needed to preserve the relationship;
- HMAC key/schema version and source fingerprint material only where required by the approved identity/retention design.

The suppression record must not retain Raw SMS body, full sender text, Masked Excerpt, or a hidden copy of the financial transaction solely for this purpose.

The exact schema, retention duration, cryptographic material, and deletion behavior remain technical/privacy design items. The owner decision is the behavior (do not recreate), not approval of a particular table or indefinite retention period.

## 5. Financial integrity and race-safety requirements

- The financial transaction must be deleted using the ordinary owning-domain / `FinancialOperationEngine` path and the established Wafferly transaction deletion rules.
- SMS re-ingestion must consult the user-deletion disposition before creating or dispatching a new Candidate/financial operation for the same source occurrence/event.
- The implementation must close the race in which a Rescan/Backfill/Receiver worker processes the message while the user is deleting the associated transaction.
- The preferred implementation should persist the financial deletion outcome and the source/event suppression disposition atomically where the existing domain boundaries and UnitOfWork permit. If atomic co-commit is not feasible, a separately designed recoverable protocol must prove that no crash window permits silent recreation.
- Existing operation identity/idempotency receipts and financial audit/history requirements remain authoritative. This decision does not authorize direct SQL deletion, bypassing domain rules, or erasing required financial receipts.
- A later explicit user-created new transaction is a separate action and must not be blocked merely because it resembles the deleted SMS transaction.

## 6. Restore and identity-loss limitation

This decision does not create a guarantee that Wafferly can always recognize the same source after every Restore scenario.

If Restore changes source-row identifiers, loses the HMAC key, changes fingerprint schema, or removes the evidence needed to link the source occurrence, the system may be unable to prove that a newly observed message is the same old occurrence. In such cases:

- do not claim exact identity from content similarity alone;
- do not silently suppress a potentially legitimate separate transaction;
- apply the approved possible-duplicate/reconciliation path;
- do not auto-record while the identity/duplicate outcome is uncertain.

A stronger post-Restore guarantee requires a separately validated identity and retention design; it is not implied by this owner decision.

## 7. Difference from `Delete SMS Data`

This decision concerns deletion of an individual financial transaction by the user.

It is distinct from the broader `Delete SMS Data` action:

- Deleting a transaction removes its financial effect through normal Wafferly financial deletion behavior and retains the minimum source/event suppression disposition needed to honor the user's deletion choice.
- `Delete SMS Data` removes eligible SMS-derived non-financial data under its own confirmation and retention policy, while preserving confirmed financial records, required receipts, and any minimal tombstones necessary for financial integrity and prevention of unwanted replay.

Neither action may be described as deleting financial receipts or ledger history that Wafferly must retain for correctness.

## 8. Relationship to prior owner decisions

This decision complements the previously approved rules:

- SMS Auto Record is an explicit opt-in; Review Before Save remains the default.
- Initial Auto Record is restricted to approved deterministic, validated, posted bank-account purchases, subject to all safety and financial-readiness gates.
- AI-derived or AI-dependent Candidates remain review-only in SMS V1.
- Auto-recorded transactions are ordinary Wafferly transactions and may be edited/deleted through normal supported flows.
- Successful Auto Record notifications are sent only after financial commit and required durable idempotency receipt/result.
- Lock-screen notifications remain generic and do not expose transaction details.

## 9. Governance and implementation boundary

This is an owner-confirmed product behavior decision. It does not by itself:

- authorize code changes, schema migrations, Git commits, pushes, or canonical ADR registration;
- approve an exact tombstone table, schema, TTL, or cryptographic retention policy;
- waive Drift/SQLite atomicity, financial-domain ownership, or durable-idempotency requirements;
- claim that current implementation already prevents recreation after deletion.

The formal SMS specification and ADR alignment package must incorporate this rule and reconcile it with the source-occurrence, Restore, `Delete SMS Data`, and transaction deletion lifecycle designs.

---

**Disposition:** A user-deleted SMS-originated financial transaction must not be recreated from the same source occurrence/event during ordinary retries, restarts, Backfill, or Rescan. Separate source occurrences must remain independently processable. Exact restore/key-loss guarantees and technical retention details remain open for validated design.
