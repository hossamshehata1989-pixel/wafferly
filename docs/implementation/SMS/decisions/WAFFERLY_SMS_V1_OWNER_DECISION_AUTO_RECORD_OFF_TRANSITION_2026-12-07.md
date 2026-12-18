# WAFFERLY — SMS V1
# Owner Decision Record — Immediate `AUTO_RECORD` OFF Transition

**Decision date:** 2026-12-07  
**Decision authority:** Project Owner  
**Decision status:** OWNER-APPROVED product behavior  
**Related decisions:**
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_SETUP_DEFAULT_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_INITIAL_EVENT_SCOPE_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AI_REVIEW_ONLY_FOR_AUTO_RECORD_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_BACKFILL_CANDIDATES_REVIEW_ONLY_2026-12-07.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_DISABLED_MASTER_OFF_2026-12-07.md`

---

## 1. Decision

The Project Owner approves the following behavior when the user switches the SMS Recording Behavior from `AUTO_RECORD` to `REVIEW_BEFORE_SAVE` (or otherwise turns Auto Record OFF).

1. **Immediate gate for new automatic dispatch:** once the OFF setting takes effect, Wafferly must not begin any new automatic financial dispatch.
2. **Queued / not-yet-dispatched Candidates:** a Candidate that has not crossed the owning-domain / `FinancialOperationEngine` financial dispatch boundary remains or returns to `REVIEW_BEFORE_SAVE` / Review Queue. It requires explicit user review and confirmation through the ordinary supported financial workflow.
3. **Already-dispatched commands:** a command already submitted to the financial execution path before OFF took effect is not blindly cancelled or assigned a new identity. It continues through its existing execution/reconciliation lifecycle using the same frozen command snapshot, `operationId`, and request fingerprint.
4. **Unknown outcome:** an operation whose execution result is unknown remains locked for reconciliation under the same operation identity. It must not be retried as a new command or duplicated.
5. **No data deletion:** changing the Recording Behavior does not delete Candidates, Review Queue entries, committed transactions, durable receipts, or required audit/integrity records.
6. **Re-enable behavior:** turning `AUTO_RECORD` ON again does not retroactively promote Candidates already in Review Queue because Auto Record was OFF. Those Candidates require explicit user confirmation. Newly arriving and independently eligible Live Receiver-originated Candidates may use Auto Record only after passing every existing gate. Backfill-originated Candidates remain Review-only throughout V1.
7. **Control separation:** switching Auto Record OFF does not by itself turn off Live SMS Reception, change the selected Processing Mode, cancel Backfill, or stop ordinary SMS parsing/review that remains enabled under the other controls. `DISABLED` remains the separate Master OFF state and overrides all SMS capabilities.

## 2. Dispatch boundary and implementation interpretation

For product behavior, “already-dispatched” means the logical financial command has crossed the owning-domain / `FinancialOperationEngine` dispatch boundary. A Candidate merely parsed, validated, queued, or prepared before that boundary has not yet begun financial dispatch and must not proceed automatically after OFF takes effect.

The implementation must serialize the persisted OFF transition against the final pre-dispatch authorization check. This is necessary to close a race in which a worker reads `AUTO_RECORD=ON`, the user switches it OFF, and the worker submits a new financial command afterward. The exact locking/transaction/generation mechanism is a technical design choice and is not approved by this product decision.

## 3. Relationship to existing decisions

- `REVIEW_BEFORE_SAVE` remains the default recording behavior.
- `AUTO_RECORD` remains a separate, informed opt-in.
- Initial Auto Record scope remains limited to approved deterministic, validated, posted bank-account purchases (`purchase/posted/outflow`) from eligible Live Reception-originated Candidates and after every required safety, domain, operation-identity, durable-idempotency, and atomic Drift/SQLite gate.
- AI-dependent Candidates remain Review-only in V1.
- Backfill-originated Candidates remain Review-only throughout V1, even if Live Reception is ON and global Auto Record is ON.
- `DISABLED` remains the Master OFF state. Its behavior is separate from switching only the Recording Behavior OFF.

## 4. Required acceptance tests

These are future acceptance requirements, not claims of implementation:

1. Auto Record is ON; Candidate is queued but has not crossed financial dispatch; user turns Auto Record OFF → no automatic financial command is submitted; Candidate remains/returns to Review Queue.
2. Auto Record is ON; a command crossed the financial dispatch boundary; user turns Auto Record OFF → existing command reconciles using the same snapshot, `operationId`, and request fingerprint.
3. A dispatch result is unknown when OFF takes effect → no new operation identity is created; command remains locked until reconciliation.
4. Auto Record is turned OFF and later ON → old Review Queue Candidates are not retroactively dispatched.
5. Auto Record is turned OFF → Live Reception and the active Processing Mode continue independently, unless the user separately changes them or selects `DISABLED`.
6. A Backfill-originated Candidate remains Review-only regardless of the global Auto Record setting or Live Reception state.
7. Concurrent toggle-off and dispatch-start test proves that no command can cross the dispatch boundary after the OFF transition has taken effect.
8. Restart/recovery after the OFF transition preserves the selected recording behavior and cannot resume a queued Candidate through Auto Record without a new eligible Live-originated Candidate.

## 5. Governance and implementation boundary

This is an owner-approved product behavior decision. It does not by itself:

- authorize code changes, database/schema migrations, ADR modifications/registration, Git commits, or pushes;
- prove that the current app serializes setting changes with financial dispatch;
- define a particular mutex, database transaction, generation counter, or worker-cancellation algorithm;
- authorize cancellation or mutation of a command already submitted to financial execution;
- waive `FinancialOperationEngine`, Drift/SQLite atomicity, durable idempotency, source identity, or ordinary financial recovery requirements.

**Disposition:** Auto Record OFF blocks all new automatic financial dispatch immediately. Not-yet-dispatched Candidates stay/return in Review Queue. Already-dispatched/unknown commands reconcile under the same frozen identity. Re-enabling does not retroactively Auto Record old Review Candidates. Live Reception and SMS processing remain independent. Product behavior is OWNER-APPROVED on 2026-12-07; technical synchronization and race-safety remain `NOT VERIFIED`.
