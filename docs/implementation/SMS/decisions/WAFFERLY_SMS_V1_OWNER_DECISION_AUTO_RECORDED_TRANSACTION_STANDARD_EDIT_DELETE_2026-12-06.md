# WAFFERLY — SMS V1
# Owner Decision Record — Standard Editing and Deletion of Auto-Recorded Transactions

**Decision date:** 2026-12-06  
**Decision authority:** Project Owner  
**Decision status:** Owner-confirmed product decision  
**Related decisions:**
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AI_REVIEW_ONLY_FOR_AUTO_RECORD_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_INITIAL_EVENT_SCOPE_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_NOTIFICATION_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_LOCK_SCREEN_NOTIFICATION_PRIVACY_2026-12-06.md`

---

## 1. Decision

The Project Owner confirms that a transaction successfully created through SMS `AUTO_RECORD` is a normal Wafferly financial transaction after it has been committed.

The user may edit or delete that transaction through the same standard Wafferly transaction capabilities and rules that apply to an equivalent transaction created through another supported entry path.

SMS origin and automatic creation do not make the resulting financial transaction immutable, special, or exempt from the ordinary edit/delete experience.

## 2. Required product behavior

- Auto-recorded transactions appear and behave like equivalent ordinary transactions in the relevant Wafferly financial screens.
- The user can open the transaction and use the normal supported edit flow.
- The user can delete the transaction using the normal supported delete flow.
- The same validation, confirmation, authorization, recalculation, and financial-engine rules that apply to equivalent transactions continue to apply.
- No separate SMS-only undo, correction, or deletion mechanism is required merely because the transaction originated from SMS.
- The transaction may retain SMS-origin provenance in its source/audit metadata and details presentation, consistent with the previously approved notification/provenance decision. This provenance must not make the transaction less editable or deletable.
- Editing or deleting the financial transaction must not cause the SMS system to silently recreate it from the same old message. Reprocessing and idempotency behavior must respect the user's confirmed edit/delete outcome and the existing source/operation identity rules.

## 3. Financial integrity boundary

This decision adopts the standard Wafferly transaction lifecycle; it does not authorize direct database deletion or bypass the owning financial domain and `FinancialOperationEngine`.

The normal transaction edit/delete implementation remains authoritative for:
- ledger/account balance effects and recalculation;
- transaction history and any required audit trail;
- referential integrity and dependent records;
- operation identity/idempotency and recovery semantics;
- any confirmation or authorization required by the existing product rules.

This decision does not introduce a new SMS-specific retention rule for `MessageAnalysis`, `SourceOccurrence`, `Candidate`, or other SMS intake metadata. Their retention/deletion lifecycle remains governed by the separate SMS data lifecycle policy.

## 4. Relationship to prior decisions

This decision complements the owner-approved SMS Auto Record behavior:

- `AUTO_RECORD` remains an explicit opt-in; `REVIEW_BEFORE_SAVE` remains the default.
- Only the initial approved deterministic, validated, posted bank-account purchase scope may enter Auto Record, subject to every financial readiness and safety gate.
- AI-derived or AI-dependent Candidates remain review-only in SMS V1.
- A success notification is emitted only after the financial transaction and required durable idempotency receipt/result are committed.
- Lock-screen notifications remain generic and do not expose transaction details.
- Once committed, the transaction is managed like an equivalent ordinary Wafferly transaction, including normal editing and deletion.

## 5. Governance and implementation boundary

This is an owner-confirmed product decision. It does not by itself:
- authorize code changes, schema migrations, Git commits, pushes, or canonical ADR registration;
- mark SMS Auto Record or transaction editing/deletion as implemented;
- authorize bypassing financial-domain ownership, `FinancialOperationEngine`, atomicity, or idempotency;
- define or replace the general Wafferly transaction edit/delete policy.

The formal SMS specification and ADR alignment package should incorporate this decision so that SMS-originated transactions are explicitly treated as ordinary editable/deletable financial transactions after successful commit.

---

**Disposition:** An SMS auto-recorded transaction is an ordinary Wafferly transaction after commit and may be edited or deleted through the same standard supported flows and rules as an equivalent transaction from any other supported source.
