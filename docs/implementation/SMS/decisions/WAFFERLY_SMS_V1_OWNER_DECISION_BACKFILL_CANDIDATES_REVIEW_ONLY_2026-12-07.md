# WAFFERLY — SMS V1
# Owner Decision Record — Backfill-Originated Candidates Are Review-Only

**Decision date:** 2026-12-07  
**Decision authority:** Project Owner  
**Decision status:** OWNER-APPROVED product behavior  
**Related decisions:**
- `WAFFERLY_SMS_V1_OWNER_DECISION_BACKFILL_WHILE_LIVE_OFF_2026-12-07.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_INITIAL_EVENT_SCOPE_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_SETUP_DEFAULT_2026-12-06.md`
**Related specification:** `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`

---

## 1. Decision

The Project Owner approves that **all financial Candidates originating from Historical Backfill remain `REVIEW_BEFORE_SAVE` / Review Queue throughout SMS V1**. They are never eligible for `AUTO_RECORD` in V1, even when:

- Live SMS Reception is ON;
- the global Recording Behavior setting is `AUTO_RECORD`;
- the active Processing Mode is `CUSTOM_KEYWORD_FILTER` or `AUTOMATIC_DETECTION`; or
- the Candidate otherwise matches the deterministic posted bank-account purchase event class used by the initial Auto Record scope.

Every supported Backfill-originated Candidate requires explicit user review and confirmation before financial dispatch through its supported owning-domain path. This does not mean every detected Candidate is necessarily executable; existing incomplete, ambiguous, unsupported, negative-event, domain-readiness, and financial-safety guards remain in force.

## 2. Scope and interpretation

This rule applies to Candidates created from historical Inbox processing initiated through Backfill. It applies whether Backfill is run while Live Reception is OFF or ON. It does not disable Auto Record for otherwise eligible Live Receiver-originated Candidates that satisfy every independently approved Auto Record gate.

Enabling Live Reception does not change the origin or recording eligibility of an already Backfill-originated Candidate. A Candidate must not be promoted from Review-only to Auto Record merely because Live Reception is later enabled or because the global recording preference is `AUTO_RECORD`.

## 3. Receiver / Backfill convergence safeguard

The same source message may be observed by both Live Receiver and Backfill. The implementation must prevent either duplicate financial execution or an eligibility bypass:

- If a Candidate was created from a Backfill observation, a later matching Receiver observation must not create a second Candidate or retroactively promote the existing Backfill-originated Candidate to Auto Record.
- If a Live Receiver-originated Candidate already exists and Backfill later proves that it is the same source occurrence/event, reconcile source evidence without creating a second Candidate. Preserve Live-origin provenance only where the source identity and original intake path are reliably established.
- If source identity, candidate origin, or Receiver/Backfill linkage is ambiguous, fail closed to Review-only; do not infer Live origin from fingerprint equality, a nearby timestamp, or financial similarity.
- The exact provenance fields, occurrence-linking algorithm, unique indexes, and persistence schema remain technical design/validation items. This decision approves the user-visible eligibility rule, not a particular database schema.

## 4. Relationship to existing Auto Record decisions

This decision narrows the source-path eligibility for V1 and does not change the existing Auto Record contract:

- `REVIEW_BEFORE_SAVE` remains the default.
- `AUTO_RECORD` remains a separate, informed opt-in.
- Initial Auto Record scope remains limited to approved deterministic, validated, posted bank-account purchases (`purchase/posted/outflow`) from an eligible Live Reception path and only after every required financial gate passes.
- AI-dependent Candidates remain Review-only, regardless of source.
- No Auto Record path may bypass owning-domain ingress, `FinancialOperationEngine`, stable operation identity, durable idempotency, or atomic Drift/SQLite commit.
- Backfill remains optional and user-initiated; it may run while Live Reception is OFF under an active Processing Mode with explicit user Start and `READ_SMS`, but its Candidates remain Review-only.

## 5. Acceptance tests required

These are required future tests, not claims of current implementation:

1. Backfill with Live OFF creates a supported deterministic Candidate → Review Queue only; no automatic financial dispatch.
2. Backfill with Live ON and global `AUTO_RECORD` creates a supported deterministic Candidate → Review Queue only; explicit user confirmation is required.
3. A Backfill-originated Candidate later matched to a Live Receiver claim remains one Candidate and remains Review-only.
4. A Live Receiver-originated Candidate later matched to the same Backfill Inbox row remains one Candidate; preserve its Live origin only when reliably proven.
5. Ambiguous source-origin or Receiver/Backfill correlation → no auto-record and no silent merge.
6. App restart, worker retry, Rescan, Backfill overlap, or Restore/reconciliation must not create a second Candidate or bypass the Review-only rule.
7. Turning global `AUTO_RECORD` ON must not promote Candidates already created by Backfill.

## 6. Governance and implementation boundary

This is an owner-approved product behavior decision. It does not by itself:

- authorize code changes, schema migrations, ADR modifications/registration, Git commits, or pushes;
- establish that Backfill provenance is currently persisted or that the Review-only gate is implemented;
- approve a particular source-occurrence schema, `eventLocator`, unique index, or Receiver/Backfill matching algorithm;
- expand or otherwise alter the approved initial Live Auto Record event scope;
- waive Drift readiness, domain ownership, `FinancialOperationEngine`, atomicity, or durable-idempotency requirements.

**Disposition:** All Backfill-originated Candidates are `REVIEW_BEFORE_SAVE` / Review Queue throughout SMS V1, even when Live Reception is ON and global `AUTO_RECORD` is selected. This rule is OWNER-APPROVED on 2026-12-07. Exact implementation and source-provenance enforcement remain `NOT VERIFIED`.
