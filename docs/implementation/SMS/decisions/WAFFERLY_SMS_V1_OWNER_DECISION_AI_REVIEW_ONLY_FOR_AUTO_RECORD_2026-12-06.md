# WAFFERLY — SMS V1
# Owner Decision Record — AI-Derived Candidates Require Review Under Auto Record

**Decision date:** 2026-12-06  
**Decision authority:** Project Owner  
**Decision status:** Owner-confirmed product decision  
**Related decision:** `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`  
**Related product specification:** `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`

---

## 1. Decision

The Project Owner confirms the following V1 boundary for `AUTO_RECORD`:

- A financial event may be eligible for automatic recording only when its financially material data is extracted by a deterministic, validated, approved Provider Parser/Template path.
- If AI was required to interpret or supply any financially material event data, the resulting Candidate must remain in `REVIEW_BEFORE_SAVE`, even when the user has enabled `AUTO_RECORD`.
- AI-derived Candidates remain available for user review and explicit confirmation through the ordinary supported financial workflow.

This decision applies to SMS V1. It does not exclude AI from SMS V1 understanding; it limits AI's authority to trigger automatic financial recording.

## 2. Meaning of deterministic eligibility

For this V1 policy, “deterministic, validated, approved Parser” means a known Provider Parser/Template whose version is explicitly approved for the relevant event type and whose extraction/validation behavior has passed the required fixtures and tests.

The automatic-record path must not rely on AI to infer, fill, repair, or resolve financially material fields, including (as applicable):

- transaction amount and currency;
- event kind and financial direction;
- event status and whether the movement is actually posted;
- transaction date/time where material to the event;
- the source instrument/account/card identity where required for safe dispatch;
- any reference or relation required to establish the supported operation.

Account allocation or final target selection remains governed by Wafferly's existing domain rules and must not be delegated to AI.

The exact field contract for each event type remains subject to its approved domain mapping and validation rules. A field not present or not reliably extracted must not be guessed to make a Candidate eligible for Auto Record.

## 3. Required behavior by understanding outcome

| Understanding path | Auto Record behavior in V1 |
|---|---|
| Approved deterministic Parser/Template; all required fields complete and validated; supported event type; all safety/readiness gates pass | May auto-record if the user explicitly enabled `AUTO_RECORD` |
| AI invoked because deterministic Parser returned eligible `NO_MATCH` / `NO_ROUTE` | Review Queue; explicit user confirmation required |
| AI supplies or repairs any financially material field | Review Queue; explicit user confirmation required |
| AI output conflicts with deterministic extraction or source evidence | Review/clarification; never auto-record |
| Parser result is `INCOMPLETE`, `AMBIGUOUS`, `INFORMATIONAL`, `NEGATIVE_EVENT` or otherwise blocked | No auto-record; use the applicable review/ignore/unsupported outcome |
| Event type is unsupported or its domain execution path is not implemented and verified | No financial dispatch, regardless of `AUTO_RECORD` |

An AI confidence score does not change these rules and cannot promote an AI-derived Candidate into the automatic-record path.

## 4. Auto Record does not bypass existing financial controls

Every automatically recorded event must still pass all applicable controls:

- configured SMS reception/detection mode and Financial Relevance Gate;
- an event type explicitly enabled for financial dispatch in the implemented V1 scope;
- complete, unambiguous, validated required fields;
- pending/failed/declined, reversal/refund, ambiguity, duplicate and unsupported-action guards as applicable;
- the correct owning-domain ingress and specialist operation path;
- `FinancialOperationEngine` as the only authoritative financial execution boundary;
- stable operation identity and durable idempotency;
- real Drift/SQLite UnitOfWork atomicity for the financial mutation and required durable receipt/result.

If a guard blocks automatic recording, the event must be routed to the appropriate Review Queue, clarification or non-executable unsupported state. A blocked event must not be silently discarded or force-saved.

## 5. User controls remain separate

This decision is subordinate to the previously owner-confirmed separation of controls:

- `LIVE_SMS_RECEPTION`: ON/OFF;
- detection mode: `AUTOMATIC_DETECTION` or `CUSTOM_KEYWORD_FILTER`, subject to V1 phase order;
- recording behavior: `REVIEW_BEFORE_SAVE` or explicit opt-in `AUTO_RECORD`;
- historical `BACKFILL`: separate optional user-initiated capability with its applicable permission.

Enabling Live SMS does not enable Auto Record. Enabling Auto Record does not authorize AI-derived automatic recording. Declining Backfill does not disable Live SMS.

## 6. Future expansion

Allowing AI-derived Candidates to qualify for Auto Record in a later release or a later V1 amendment requires a separate explicit Project Owner decision supported by:

- a defined per-field evidence and validation contract;
- representative Egyptian Arabic/English provider fixtures;
- measured false-positive and false-negative results by provider/event type;
- tests for conflicting, incomplete, adversarial and malformed messages;
- a documented rollback/disable strategy and audit/provenance behavior.

No confidence threshold alone is sufficient evidence for that expansion.

## 7. Conflict with SMS Revision 2.2 and governance

SMS Revision 2.2 currently contains an absolute no-Auto-confirm/no-Auto-save rule. The prior owner decision introduced explicit opt-in `AUTO_RECORD`; this decision now further limits its V1 eligibility to deterministic, approved Parser/Template outputs.

The product specification and ADR alignment proposal must be amended so that they express both rules without contradiction:

1. Auto Record is available only by explicit user opt-in.
2. Only eligible deterministic Parser-derived events may enter Auto Record in V1.
3. AI-derived or AI-dependent Candidates always require explicit user review in V1.
4. All existing domain, safety, atomicity and idempotency gates remain mandatory.

This is an owner-confirmed product decision. It does not by itself authorize code changes, migrations, Git commits, pushes, canonical ADR registration, or claim implementation readiness. The Hive-to-Drift and financial-save readiness gates remain mandatory.

---

**Disposition:** `AUTO_RECORD` is owner-approved as an opt-in V1 capability for supported deterministic Parser/Template-derived events only. AI remains part of V1 understanding but AI-derived Candidates are review-only. No AI-only interpretation may auto-create a financial effect under this decision.
