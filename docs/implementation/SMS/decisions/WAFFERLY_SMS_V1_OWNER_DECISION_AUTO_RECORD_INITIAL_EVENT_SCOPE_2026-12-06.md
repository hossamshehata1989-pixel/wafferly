# WAFFERLY — SMS V1
# Owner Decision Record — Initial Auto Record Event Scope

**Decision date:** 2026-12-06  
**Decision authority:** Project Owner  
**Decision status:** Owner-confirmed product decision  
**Related decisions:**
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AI_REVIEW_ONLY_FOR_AUTO_RECORD_2026-12-06.md`
**Related product specification:** `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`

---

## 1. Decision

The Project Owner approves a narrow initial event scope for `AUTO_RECORD` in SMS V1:

> **Only completed/posted bank-account purchases (`purchase`, `posted`, `outflow`) extracted through an approved, deterministic, validated Provider Parser/Template may qualify for automatic financial recording at the initial launch.**

This is an initial launch gate, not a statement that other event types are permanently excluded from Wafferly SMS V1. Other event types may be detected and presented for review when their detection and review paths are supported, but they are not eligible for `AUTO_RECORD` under this initial scope.

## 2. Mandatory eligibility conditions

An event may enter the initial `AUTO_RECORD` path only when all conditions below are satisfied:

1. The user explicitly enabled `AUTO_RECORD`; enabling Live SMS alone does not enable automatic recording.
2. Live SMS reception/detection is enabled and the applicable Android permission is granted.
3. The configured detection mode and `FinancialRelevanceGate` admit the message.
4. The event is a bank-account purchase with `eventKind = purchase`, `eventStatus = posted`, and `direction = outflow`.
5. Financially material fields are extracted by an approved deterministic Provider Parser/Template. AI must not infer, fill, repair, or resolve any financially material field for this path.
6. The transaction amount and currency are present, exact, unambiguous, and validated.
7. The source instrument/account is resolved using Wafferly's approved account-selection/domain rules; AI is not permitted to choose the final account.
8. The event has no ambiguity, incomplete data, negative-event indication, possible duplicate requiring review, unsupported-action condition, or other applicable safety guard.
9. The relevant event/domain dispatch path is explicitly enabled and implemented/tested for V1.
10. Financial execution occurs only through the owning domain boundary and `FinancialOperationEngine`.
11. Stable operation identity and durable idempotency are enforced.
12. The financial mutation and required durable idempotency receipt/result commit atomically through the real Drift/SQLite UnitOfWork.

If any condition is not met, the event must not be automatically recorded. It goes to the appropriate Review Queue, clarification, duplicate-review, or non-executable unsupported state.

## 3. Initial event handling matrix

| Event type | Initial Auto Record eligibility | Other handling |
|---|---|---|
| Bank-account purchase, posted, outflow, deterministic approved parser | Eligible only when every mandatory gate in §2 passes | Otherwise Review/clarification |
| Bank fees | Not eligible | Review if detected and supported |
| ATM withdrawals | Not eligible | Review/detected-only according to supported mapping |
| Bank transfers | Not eligible | Review until transfer mapping/path is separately enabled |
| Cash deposits | Not eligible | Review until supported mapping/path is separately enabled |
| Incoming income/credits | Not eligible | Review until supported mapping/path is separately enabled |
| Credit Card purchases | Not eligible | Review-only until Generic Debt Core and Credit Card specialist path are proven |
| Refunds and reversals | Not eligible | Review-only until supported Refund/Correction operations are proven |
| Pending, failed, declined, or not-posted events | Never eligible as completed posted movements | Negative/informational handling; no posted financial mutation |
| AI-derived or AI-dependent candidate, any event type | Not eligible | Explicit user review and confirmation required |
| Ambiguous, incomplete, possible duplicate, or unsupported event | Not eligible | Review, clarification, or non-executable state |

This table describes automatic-record eligibility, not a promise that every listed event type is fully detectable or reviewable in the first build.

## 4. Relationship to the other owner decisions

This decision is read together with the previous Auto Record decisions:

- `REVIEW_BEFORE_SAVE` and opt-in `AUTO_RECORD` remain separate user-selectable recording behaviors.
- `AUTO_RECORD` is never enabled merely because Live SMS reception is enabled.
- AI remains part of SMS V1 understanding, but any Candidate that required AI to extract, supply, repair, or resolve financially material data is review-only in V1.
- The initial `AUTO_RECORD` scope is limited further to the posted bank-account purchase event defined in §1.
- Live SMS reception and optional user-initiated historical Backfill remain separate controls; declining Backfill does not disable Live SMS.

## 5. Future expansion

Adding another event type to `AUTO_RECORD` requires a separate explicit Project Owner decision for that event type, supported by:

- a defined financial/domain mapping;
- approved deterministic parsing and field-level evidence rules;
- representative fixtures and negative/adversarial tests;
- measured precision and false-positive results for the relevant provider/event type;
- duplicate, concurrency, retry, Restore, and idempotency tests;
- verified domain-specific execution and Drift/SQLite atomicity.

An event being detectable, reviewable, or supported by a UI does not automatically make it eligible for automatic recording.

## 6. Governance and implementation boundary

This is an owner-confirmed product-scope decision. It does not by itself:

- authorize code changes, schema migrations, Git commits, or pushes;
- mark any parser, event path, or Auto Record capability as implemented;
- waive Hive-to-Drift migration, financial-save readiness, atomicity, or durable-idempotency gates;
- approve Credit Card, Refund, Reversal, ATM, transfer, fee, or income automatic execution;
- approve AI-derived automatic recording or any Cloud AI provider.

The existing Rev 2.2 absolute no-Auto-save statement must be amended in the formal specification/ADR alignment package to reflect all three owner-confirmed Auto Record decisions without contradiction. This decision record does not edit Rev 2.2 or ADR-074 by itself.

---

**Disposition:** `AUTO_RECORD` initial launch eligibility is approved for deterministic, approved, validated bank-account purchases with `eventKind=purchase`, `eventStatus=posted`, and `direction=outflow`, subject to every mandatory financial and persistence gate. All other event types remain outside the initial Auto Record scope.
