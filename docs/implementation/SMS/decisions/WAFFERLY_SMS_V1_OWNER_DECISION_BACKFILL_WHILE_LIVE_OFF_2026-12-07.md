# WAFFERLY — SMS V1
# Owner Decision Record — Historical Backfill While Live Reception Is OFF

**Decision date:** 2026-12-07  
**Decision authority:** Project Owner  
**Decision status:** OWNER-APPROVED product behavior  
**Related decisions:**
- `WAFFERLY_SMS_V1_OWNER_DECISION_DISABLED_MASTER_OFF_2026-12-07.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_INITIAL_EVENT_SCOPE_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_SETUP_DEFAULT_2026-12-06.md`
**Related specification:** `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`

---

## 1. Decision

The Project Owner approves that **Historical Backfill may run while Live SMS Reception is OFF**, provided all of the following conditions are met:

1. `PROCESSING_MODE` is one of the active processing modes: `CUSTOM_KEYWORD_FILTER` or `AUTOMATIC_DETECTION`.
2. The user explicitly starts the Backfill operation after the applicable disclosure.
3. The Android `READ_SMS` permission required for the Backfill operation is granted and remains available.
4. `PROCESSING_MODE` is not `DISABLED`.

Live Reception remains OFF during this Backfill operation. Starting Backfill must not enable the Android Live Receiver or silently change the user's Live Reception preference.

## 2. Required behavior

- Backfill is an optional, user-initiated historical Inbox processing capability; it is not automatically started by enabling Live Reception or selecting an active Processing Mode.
- `READ_SMS` is required for historical Inbox access. If it is denied or revoked, Backfill cannot read the Inbox and must stop or remain unavailable according to the validated permission lifecycle.
- `RECEIVE_SMS` is not required merely to run Backfill while Live Reception is OFF.
- `LIVE_SMS_RECEPTION` remains OFF and no new-message Live Receiver intake occurs while this Backfill-only configuration is active.
- Backfill applies the active Processing Mode, Financial Relevance Gate, Parser/AI eligibility, privacy, source-identity, and data-minimization rules already applicable to SMS V1. This decision does not authorize persistence of Raw SMS body or PDUs.
- Backfill remains bounded, checkpointed, cancellable, and resumable only according to the separately validated implementation policy. This decision does not set a historical date range, paging size, checkpoint algorithm, retry policy, or automatic-resume behavior.
- If `PROCESSING_MODE` changes to `DISABLED`, the master gate takes precedence: any active Backfill must stop/cancel, no new SMS processing or SMS-originated financial dispatch may begin, and the previously approved `DISABLED` retention/reconciliation rules apply.

## 3. Auto Record boundary — not expanded by this decision

This decision does **not** make Backfill-originated Candidates eligible for `AUTO_RECORD`.

- The existing owner-approved initial Auto Record eligibility gate requires Live SMS Reception/detection to be enabled.
- Therefore, when Backfill runs while Live Reception is OFF, Candidates produced by that Backfill cannot enter the initial Auto Record path. They remain in `REVIEW_BEFORE_SAVE` / Review Queue or the applicable clarification/unsupported state.
- Whether a Backfill-originated Candidate may qualify for Auto Record when Live Reception is ON remains a separate OPEN product decision. This record neither approves nor rejects that extension.
- The existing restrictions remain unchanged: initial Auto Record is limited to approved deterministic, validated, posted bank-account purchases (`purchase/posted/outflow`), with exact fields, source/account resolution, all safety guards, supported domain ingress, `FinancialOperationEngine`, stable operation identity, durable idempotency, and atomic Drift/SQLite commit. AI-dependent Candidates remain review-only.

## 4. Relationship to `DISABLED` Master OFF

This decision is subordinate to the owner-approved `DISABLED` Master OFF rule:

- `DISABLED` blocks both Live Reception and Backfill, irrespective of stored preferences or Android permissions.
- When the user re-enables an active Processing Mode, Live Reception remains OFF until separately enabled. Backfill remains stopped and requires a new explicit user Start.
- Backfill may run while Live Reception is OFF only when the Processing Mode is active, the user explicitly starts Backfill, and `READ_SMS` is granted.

## 5. Governance and implementation boundary

This is an owner-approved product behavior decision. It does not by itself:

- authorize code changes, database/schema migrations, ADR modifications/registration, Git commits, or pushes;
- establish that Backfill currently works without Live Reception;
- approve a particular Android permission-request UX or WorkManager/Receiver implementation;
- define Backfill range, pagination, overlap, checkpoint, resume, cancellation, retry, or retention mechanics;
- expand Auto Record eligibility to historical Backfill-originated Candidates when Live Reception is ON;
- waive Drift readiness, source identity, privacy, financial-domain ownership, `FinancialOperationEngine`, atomicity, or durable-idempotency requirements.

The implementation must prove the permission combinations and lifecycle through tests. In particular, test `READ_SMS` granted with `RECEIVE_SMS` denied/unused, Live Reception OFF, active Processing Mode, explicit Backfill Start; and prove that the Receiver remains disabled and no Live intake occurs.

---

**Disposition:** Historical Backfill is OWNER-APPROVED to run while Live SMS Reception is OFF, but only under an active Processing Mode, with explicit user initiation and `READ_SMS` permission. `DISABLED` still blocks Backfill. This decision does not enable Live Reception and does not expand Auto Record eligibility.
