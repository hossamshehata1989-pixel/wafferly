# WAFFERLY — SMS V1
# Owner Decision Record — Optional Automatic Financial Recording

**Decision date:** 2026-12-06  
**Decision authority:** Project Owner  
**Decision status:** Owner-confirmed product decision  
**Related product specification:** `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`  
**Related review supplement:** `WAFFERLY_SMS_REV2_2_SOURCE_IDENTITY_AND_OCCURRENCE_REVIEW_REV3_2026-12-06.md`

---

## 1. Decision

The Project Owner confirms that Wafferly SMS V1 must support **two distinct user-controlled behaviors**:

1. **Review Before Save** — Wafferly receives and processes eligible new SMS messages, prepares financial Candidates, and requires the user to review and explicitly confirm each supported financial operation before it is recorded.
2. **Auto Record** — the user may explicitly opt in to automatic recording. Once enabled, Wafferly may record eligible, supported financial operations without requiring a separate confirmation for each message, subject to all mandatory validation, safety, domain-support, atomicity, and durable-idempotency gates.

Auto Record is an explicit user-selected behavior. It is not enabled silently and is not implied by enabling SMS reception.

## 2. Separate user controls

The product must keep these controls conceptually and operationally separate:

- **Live SMS Reception:** ON/OFF. When enabled and the applicable Android permission is granted, Wafferly can receive new SMS messages through the Android receiver while the app UI is not open, subject to Android/platform execution constraints.
- **Detection Mode:** `AUTOMATIC_DETECTION` or `CUSTOM_KEYWORD_FILTER`, subject to the existing SMS V1 phase sequencing and Financial Relevance Gate.
- **Recording Behavior:** `REVIEW_BEFORE_SAVE` or `AUTO_RECORD`. The user explicitly chooses the behavior. Enabling Live SMS does not automatically enable Auto Record.
- **Historical Backfill:** a separate optional capability, initiated by the user and requiring the applicable `READ_SMS` permission. Declining Backfill must not disable Live SMS reception.

## 3. Auto Record safety boundary

Auto Record is not permission to record every received message or every parser/AI output.

An event may be automatically recorded only when all required conditions are met, including:

- It passed the configured SMS mode and Financial Relevance Gate.
- It is a financial event type explicitly supported for financial dispatch in the implemented V1 scope.
- Required financial fields are complete, unambiguous, and pass deterministic/domain validation.
- Negative-event, pending/failed/declined, ambiguity, duplicate, unsupported-action, and other applicable safety guards do not block dispatch.
- The correct domain ingress is available; Credit Card, Refund, Reversal, and any other specialized event must not be routed through an ordinary unsupported operation path.
- Financial effects are executed only through `FinancialOperationEngine` and the owning domain boundary.
- The operation is protected by the approved stable operation identity and durable idempotency behavior.
- The complete financial mutation and its required durable idempotency receipt/result are committed atomically through the real Drift/SQLite UnitOfWork.

If any required condition is not met, Wafferly must not auto-record the event. It must route the event to Review Queue, clarification, or a non-executable unsupported state as appropriate.

## 4. AI-originated event handling — explicit remaining gate

This decision does not, by itself, approve blind automatic recording of AI-only interpretations.

The acceptance criteria for AI-derived values to qualify for Auto Record remain to be specified and validated separately. Until those criteria are explicitly approved and supported by tests, AI-dependent, ambiguous, incomplete, or otherwise insufficiently validated events must remain in Review Before Save.

No AI provider or response gains direct financial write authority. AI output remains subject to the same domain validation, FinancialOperationEngine, atomicity, and idempotency requirements.

## 5. User experience and control

- Auto Record requires a clear, separate opt-in with an understandable explanation of what may be recorded automatically.
- The user can switch back to Review Before Save or disable Live SMS.
- Disabling Live SMS stops future SMS intake/processing through the receiver and cancels applicable SMS background work according to the approved Android lifecycle design.
- Existing Android permissions are not represented as revoked merely because the in-app feature is disabled; the app must stop using the capability and explain any system-level permission management separately.
- Auto-recorded operations must be identifiable as SMS-originated in the relevant transaction provenance/audit presentation, without retaining Raw SMS body.
- A possible duplicate, unsupported action, ambiguous amount/account/currency, or unknown financial execution outcome must not be silently auto-recorded or silently discarded.

Exact copy, notifications, review UX, undo/correction behavior, and retention details remain design items unless separately approved.

## 6. Conflict with SMS Revision 2.2

SMS Revision 2.2 currently states that there is no Auto-confirm or Auto-save and that every financial command requires explicit per-operation user review and confirmation.

This owner decision changes that product rule by introducing an explicitly opted-in `AUTO_RECORD` mode alongside `REVIEW_BEFORE_SAVE`.

The specification and ADR alignment documents must be amended to remove the contradiction. Do not leave the old absolute no-auto-save statement in place beside this decision.

## 7. Implementation and governance boundary

This is an owner-confirmed **product decision**. It does not by itself:

- authorize code changes, migrations, Git commits, or pushes;
- mark Auto Record as implemented;
- waive the Hive-to-Drift migration or financial-save readiness gates;
- approve any event type whose domain execution path is not implemented and verified;
- approve AI-only auto-recording criteria, Google Play permission eligibility, or cloud AI processing.

Implementation may begin only through the normal project authorization and readiness process.

---

## 8. Remaining product/architecture decisions

1. Whether AI-derived values can ever qualify for Auto Record in V1, and the exact validation/evidence criteria.
2. Which event types are eligible for Auto Record at launch, independently of those merely detectable/reviewable.
3. Whether Auto Record is offered during initial SMS setup or only after the user has experienced Review Before Save.
4. User-facing notification, transaction provenance, correction, and undo/reversal experience.
5. The default recording behavior for a newly enabled SMS feature should be Review Before Save unless the Project Owner explicitly selects a different default.

**Disposition:** The opt-in Auto Record product capability is approved by the Project Owner. Its eligibility rules, rollout, UI details, and implementation remain subject to the gates above.
