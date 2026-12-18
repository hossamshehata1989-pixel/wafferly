# WAFFERLY — SMS V1
# Owner Decision Record — Retention of User-Deletion Suppression Evidence

**Decision date:** 2026-12-06  
**Decision authority:** Project Owner  
**Decision status:** Owner-confirmed product/data-lifecycle decision  
**Related decisions:**
- `WAFFERLY_SMS_V1_OWNER_DECISION_NO_RECREATE_AFTER_USER_DELETE_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORDED_TRANSACTION_STANDARD_EDIT_DELETE_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`
**Related product specification:** `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`

---

## 1. Decision

The Project Owner approves a retention policy for the minimal source/event suppression evidence created when a user deletes an SMS-originated financial transaction:

> **Do not apply an arbitrary fixed expiration period to a suppression marker whose removal could cause Wafferly to recreate the same user-deleted transaction from the same source occurrence and event. Retain only the minimum evidence needed for source/event suppression and financial-ledger/idempotency integrity, for as long as those purposes remain applicable under the supported processing and recovery paths.**

This decision does not mean retaining the deleted transaction or the original SMS content. It does not authorize indefinite retention of unnecessary SMS-derived information.

## 2. Required behavior

1. The deletion suppression marker remains effective across ordinary app restarts, repeated processing, Receiver/Backfill reconciliation, and explicit Rescan whenever the same source occurrence/event can be reliably identified.
2. Its retention is not shortened merely because an arbitrary number of days or months has elapsed.
3. The marker may be considered for removal only through an explicit, documented lifecycle rule that proves its removal cannot cause the same source occurrence/event to be recreated through any supported replay, Backfill, Rescan, restore, or recovery path, and that required financial receipts/audit integrity are preserved.
4. If that proof is unavailable, retain the minimum suppression evidence rather than silently expiring it.
5. This marker applies only to the same source occurrence and event. It must not suppress a separate occurrence solely because its fingerprint or financial attributes are similar.

## 3. Data minimization

The retained marker is a suppression disposition, not a financial record or hidden copy of a deleted transaction.

Depending on the final accepted schema, the minimum metadata may include:

- immutable internal `occurrenceId`;
- stable event locator/event identity;
- controlled disposition such as `USER_DELETED_TRANSACTION`;
- the minimum operation/receipt reference required for integrity;
- HMAC fingerprint and key/schema version only where required by the approved source-identity design.

The marker must not retain:

- Raw SMS body;
- full sender text;
- Masked Excerpt;
- a hidden copy of the deleted transaction's financial fields solely for suppression;
- unrelated message content or unnecessary personal identifiers.

The exact field set, cryptographic retention, and storage schema remain subject to technical/security validation. This decision approves the retention principle, not a specific database table or cryptographic implementation.

## 4. Relationship to `Delete SMS Data`

`Delete SMS Data` remains separate from deleting an individual financial transaction.

When the user invokes `Delete SMS Data`, Wafferly may delete eligible SMS-derived non-financial data, but it must preserve the minimum user-deletion suppression evidence when deleting it would permit an unwanted recreation of the same transaction. It must also preserve financial ledger records, durable idempotency receipts, and other integrity records that Wafferly must retain.

The confirmation and privacy disclosure for `Delete SMS Data` must explain that minimal suppression/financial-integrity metadata may remain. The product must not claim that all SMS-related technical metadata or required financial receipts are erased when this exception applies.

## 5. Restore and identity-loss limitation

This retention decision does not guarantee successful source recognition after every Restore scenario.

If the HMAC key is lost, the source-row identifier changes, or sufficient source-link evidence is unavailable, Wafferly may be unable to prove that a re-observed message is the same occurrence/event. In that situation:

- do not claim exact source identity from content similarity alone;
- do not silently suppress a potentially legitimate separate occurrence;
- do not auto-record while identity/duplicate status is uncertain;
- use the approved possible-duplicate/reconciliation path.

Retaining a marker cannot compensate for identity evidence that no longer exists.

## 6. Governance and implementation boundary

This is an owner-confirmed product/data-lifecycle decision. It does not by itself:

- authorize code changes, schema migrations, Git commits, pushes, or canonical ADR registration;
- approve indefinite retention of all SMS metadata;
- define the exact schema, TTL fields for other SMS artifacts, or HMAC key-rotation policy;
- waive Drift/SQLite atomicity, financial-domain ownership, or durable-idempotency requirements;
- claim that the current implementation already preserves this marker correctly.

The SMS product specification and ADR alignment package must incorporate this rule alongside the no-recreate-after-delete decision and the existing `Delete SMS Data` / tombstone requirements.

---

**Disposition:** No arbitrary fixed TTL for the minimum suppression evidence required to honor a user's deletion of an SMS-originated transaction. Retain only the minimum necessary metadata while its source/event suppression and financial-integrity purposes remain applicable; do not delete it if doing so could permit silent recreation of the same user-deleted transaction.
