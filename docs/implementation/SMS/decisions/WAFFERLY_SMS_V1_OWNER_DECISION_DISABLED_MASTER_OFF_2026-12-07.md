# WAFFERLY — SMS V1
# Owner Decision Record — `DISABLED` as Master OFF

**Decision date:** 2026-12-07  
**Decision authority:** Project Owner  
**Decision status:** OWNER-APPROVED product behavior  
**Related specification:** `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`  
**Related amendment proposal:** `WAFFERLY_SMS_REV2_2_AMENDMENT_TEXT_DRAFT_I_2026-12-07.md`

---

## 1. Decision

The Project Owner approves `DISABLED` as the **Master OFF** state for Wafferly SMS processing.

When `PROCESSING_MODE = DISABLED`, Wafferly must stop all SMS feature capabilities, including Live SMS Reception, Historical Backfill, new Parser/AI processing, and all new SMS-originated financial dispatch.

This decision defines product behavior. It does not approve a specific implementation, Android component state mechanism, database schema, migration, ADR registration, or code change.

## 2. Required behavior while `DISABLED`

1. **Live Reception:** The Android SMS Receiver must be disabled for Wafferly's Live Reception capability; no new Live SMS intake may be processed.
2. **Historical Backfill:** Any currently running Backfill operation must be stopped/cancelled. No Backfill operation may continue or start while the master state is disabled.
3. **Parser and AI:** No new SMS Parser or AI processing may begin while disabled.
4. **Financial dispatch:** No new SMS-originated financial command may begin while disabled, including Auto Record dispatch.
5. **Existing review data:** Existing Candidates and Review Queue data are retained. Disabling SMS does not silently delete or discard them.
6. **Financial truth:** Already committed financial transactions, durable financial receipts, and required audit/integrity records are retained and remain subject to ordinary Wafferly domain rules.
7. **Deletion suppression:** Minimum source/event suppression evidence required to prevent recreation of a user-deleted SMS-originated transaction is retained while needed. Disabling SMS does not remove it.
8. **Android permissions:** `DISABLED` is an in-app capability gate. It does not revoke `READ_SMS` or `RECEIVE_SMS` from Android system settings. Wafferly must stop using the corresponding capabilities while disabled.
9. **Already-started financial commands:** A financial command that was already dispatched before `DISABLED` took effect, including one with an unknown outcome, must be reconciled using its existing frozen command snapshot and the same `operationId`. The system must not mint a new command identity or create a duplicate effect in an attempt to stop or restart it.

## 3. Reactivation behavior

When the user changes Processing Mode from `DISABLED` to an active mode:

- Live SMS Reception remains OFF until the user explicitly enables it again.
- A stopped Backfill remains stopped; the user must explicitly start Backfill again.
- Re-enabling Processing Mode alone must not silently reactivate either intake capability.
- Any prior Candidates/Review Queue data remain subject to their existing lifecycle; they are not silently auto-recorded merely because the master mode is re-enabled.
- Backfill checkpoint reuse/resume, if supported, must occur only after the user explicitly starts a new Backfill action and must follow the separately validated checkpoint policy.

## 4. Relationship to other approved controls

This decision preserves the separation among:

- Processing Mode (`DISABLED`, `CUSTOM_KEYWORD_FILTER`, `AUTOMATIC_DETECTION`);
- Live SMS Reception (separately enabled/disabled);
- Recording Behavior (`REVIEW_BEFORE_SAVE` by default or separately opted-in `AUTO_RECORD`);
- Historical Backfill (optional and explicitly user-started).

The existing owner-approved rule remains in force: declining or not enabling Backfill must not disable Live Reception when the user has enabled Live Reception and the Processing Mode is active.

The `DISABLED` Master OFF state overrides these separate capabilities while disabled. It does not merge their settings or make Live Reception, Backfill, and Recording Behavior the same control.

## 5. Governance and implementation boundary

This is an owner-approved product decision. It does not by itself:

- authorize repository or document-repository code changes beyond recording this decision;
- authorize schema migrations, ADR modifications/registration, implementation, Git commits, or pushes;
- establish that Receiver shutdown, WorkManager cancellation, Parser/AI stop, or financial-dispatch blocking is implemented;
- waive operation reconciliation, atomicity, durable idempotency, deletion-suppression, or data-retention requirements.

The exact implementation of Receiver component state, active Backfill cancellation, worker cancellation/recovery, and state reconciliation across app restart, reboot, update, Restore, and permission changes must be validated separately.

---

**Disposition:** `DISABLED` is OWNER-APPROVED as the Master OFF state for SMS. It blocks Live Reception, Backfill, new Parser/AI processing, and new SMS-originated financial dispatch; preserves existing review/financial/integrity data; does not revoke Android permissions; and requires explicit Live re-enable and a new Backfill Start after reactivation.
