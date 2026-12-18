# WAFFERLY — SMS V1
# Owner Decision Record — Notification After Automatic Recording

**Decision date:** 2026-12-06  
**Decision authority:** Project Owner  
**Decision status:** Owner-confirmed product/UX decision  
**Related decisions:**
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AI_REVIEW_ONLY_FOR_AUTO_RECORD_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_INITIAL_EVENT_SCOPE_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_SETUP_DEFAULT_2026-12-06.md`

---

## 1. Decision

The Project Owner approves a user notification after an eligible SMS-originated financial operation has been successfully recorded automatically in Wafferly.

The notification must make it clear that the operation was recorded automatically, without requiring the user to open the app for per-message confirmation.

Illustrative notification:

> تم تسجيل عملية شراء بقيمة 850 جنيه تلقائياً.

The notification should provide a route to open the recorded transaction/details in Wafferly so the user can inspect it and use the supported correction flow when needed.

## 2. Success boundary

- Notify only after the financial mutation and its required durable idempotency receipt/result have been successfully committed under the approved financial execution boundary.
- Do not send a success notification merely because an SMS was received, parsed, converted into a Candidate, or submitted for execution.
- Do not claim success when execution failed or its outcome is unknown. Unknown outcomes must follow the existing reconciliation process before any success notification is considered.
- Do not send an automatic-record success notification for AI-derived Candidates, because those remain review-only under the separate owner decision.
- This notification decision applies only to transactions that actually qualify for and complete the approved Auto Record path.

## 3. User experience intent

- The user remains aware that Wafferly recorded an operation automatically.
- The notification offers a clear way to open transaction details.
- The transaction must retain SMS-origin provenance in Wafferly's relevant details/audit presentation without retaining the Raw SMS body.
- Exact notification copy, channel/category, grouping, delivery timing, lock-screen privacy behavior, and correction/undo experience remain UX/platform design details unless separately approved.

## 4. Governance and implementation boundary

This is an owner-confirmed product/UX decision. It does not by itself:

- authorize code changes, migrations, Git commits, pushes, or canonical ADR registration;
- mark notification delivery or Auto Record as implemented;
- waive Drift/SQLite atomicity, stable operation identity, durable idempotency, or domain readiness gates;
- authorize showing sensitive transaction details on a lock screen without a separate privacy-conscious UX decision.

The formal SMS specification and ADR alignment proposal should incorporate this notification behavior alongside the previously approved Auto Record decisions.

---

**Disposition:** Send a user-facing notification after successful automatic recording, clearly identify it as automatic, and allow the user to open the recorded transaction/details. Do not issue a success notification for uncommitted, failed, or unknown execution outcomes.
