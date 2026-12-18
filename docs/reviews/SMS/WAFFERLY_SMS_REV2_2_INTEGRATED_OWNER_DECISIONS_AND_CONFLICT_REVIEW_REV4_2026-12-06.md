# WAFFERLY — SMS V1 / Revision 2.2
# Integrated Owner Decisions & Conflict Review — Revision 4

**Date:** 2026-12-06  
**Document type:** Consolidated product/architecture review supplement  
**Source specification:** `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`  
**Related review:** `WAFFERLY_SMS_REV2_2_ADR_ALIGNMENT_AMENDMENT_PROPOSAL_REVIEW_REV2_2026-12-06.md`  
**Focused identity review:** `WAFFERLY_SMS_REV2_2_SOURCE_IDENTITY_AND_OCCURRENCE_REVIEW_REV3_2026-12-06.md`  
**Coverage:** Owner-confirmed decisions made on 2026-12-06 and their effect on Rev 2.2, the Rev 2 ADR-alignment proposal, and the Rev 3 identity supplement.

---

## 0. Governance, authority and evidence boundary

This is a **consolidated review supplement**, not a replacement product specification, not a canonical ADR, not an approved database schema, and not implementation authorization.

It consolidates the Project Owner's separately confirmed product/UX/data-lifecycle decisions from 2026-12-06 and identifies the amendments needed in the SMS V1 documentation set.

### 0.1 Authority rules

1. Explicit owner-confirmed decisions listed in this document are treated as approved at the **product/UX/data-lifecycle level**.
2. A product decision does not approve a specific Drift table, index, migration, cryptographic format, Android implementation, or code path unless that specific technical item was separately approved.
3. A recommendation in Review Revision 2 or the Rev 3 identity supplement does not become an owner decision merely because it is repeated here.
4. No current repository state, branch HEAD, test result, or implementation status is re-verified by this document. Review Revision 2 recorded branch `feature/drift-cutover` at `2f4d50e9595b572851d1e4e1dfa41a5f25e5ed34`; that historical reference is **not re-verified here**.
5. No code, product specification, ADR, ADR index, architecture log, migration, Git commit, or push was changed as part of this review.

### 0.2 Status labels

- **OWNER-APPROVED:** explicit owner-confirmed product/UX/data-lifecycle decision.
- **SOURCE REQUIREMENT:** requirement already recorded in SMS Rev 2.2.
- **REVIEW CONCLUSION:** contradiction or consequence identified by comparing the available documents.
- **PROPOSED DESIGN:** technical direction recommended for further design; not approved schema or code.
- **OPEN:** requires an additional owner decision, detailed design, or validation evidence.
- **NOT VERIFIED:** requires repository, device, Drift/SQLite, or test evidence not inspected in this review.

---

# Part A — Consolidated owner-approved product baseline

## 1. User controls must remain separate

The SMS experience must not collapse reception, detection, recording behavior, and historical reading into one consent or one implicit switch.

| Control | Approved behavior | Boundary |
|---|---|---|
| `LIVE_SMS_RECEPTION` | ON/OFF; when ON and the applicable Android permission is granted, new SMS can be received through the Android Receiver while the app UI is not open | Does not imply Auto Record; works independently of historical Backfill consent |
| Detection mode | `AUTOMATIC_DETECTION` or `CUSTOM_KEYWORD_FILTER`, respecting the existing V1 phase sequence and `FinancialRelevanceGate` | Detection does not imply financial execution |
| Recording behavior | `REVIEW_BEFORE_SAVE` or explicit opt-in `AUTO_RECORD` | Separate from Live Reception, detection, and Backfill |
| Historical `BACKFILL` | Optional, user-initiated, and separately permissioned with `READ_SMS` | Declining Backfill must not disable Live SMS Reception |

**OWNER-APPROVED:** Live SMS Reception and historical Backfill are independent capabilities. The app is intended to receive new incoming SMS in the background when Live Reception is enabled and permission is granted. Historical Backfill is a separate optional action; refusing it does not disable Live Reception.

**Important platform boundary:** “Background reception” means using Android's SMS Receiver mechanism and a short, durable handoff. It does not authorize an always-running Flutter service, long work inside `onReceive()`, or a guarantee against every OS/OEM/force-stop/battery restriction. The exact device/platform behavior remains subject to Android validation.

### 1.1 `DISABLED` mode requires a clean mapping

Rev 2.2 currently treats `DISABLED` as the global SMS-off state and requires the Receiver component to be disabled. The later owner-approved controls separately define `LIVE_SMS_RECEPTION` ON/OFF and optional Backfill.

**REVIEW CONCLUSION:** The final UX/state model must define whether `DISABLED` is:
- the persisted/global equivalent of Live Reception OFF and no SMS processing; or
- a broader global SMS shutdown that also blocks user-initiated Backfill; or
- a legacy mode to be replaced by explicit capability states.

Do not implement two overlapping switches with contradictory effects. In particular, do not silently make Backfill depend on Live Reception or make optional Backfill a prerequisite for live intake.

**Status:** OPEN — state mapping and UX semantics must be finalized before implementation.

## 2. Recording behavior: Review Before Save and Auto Record

**OWNER-APPROVED:** SMS V1 supports two distinct recording behaviors:

- `REVIEW_BEFORE_SAVE`: Wafferly prepares a Candidate and the user explicitly reviews/confirms each supported financial operation.
- `AUTO_RECORD`: the user may explicitly opt in to automatically record only operations that satisfy the complete approved eligibility and readiness gates.

Auto Record is never enabled by enabling Live SMS, enabling a detection mode, or accepting Backfill.

### 2.1 Initial setup and default

**OWNER-APPROVED:** Both options are presented during initial SMS setup. `REVIEW_BEFORE_SAVE` is the default. `AUTO_RECORD` requires a separate, informed user action and a clear disclosure explaining the limited launch scope and that eligible operations may be recorded without per-message confirmation.

The user may later change recording behavior from SMS Settings without repeating unrelated permissions, unless Android permission state itself has changed.

### 2.2 Initial Auto Record event scope

**OWNER-APPROVED:** Initial Auto Record eligibility is limited to:

```text
eventKind   = purchase
eventStatus = posted
direction   = outflow
instrument  = supported bank-account source
parser      = explicitly approved deterministic Provider Parser/Template
```

All of the following are mandatory:

1. `AUTO_RECORD` was explicitly enabled by the user.
2. Live SMS Reception and the applicable detection flow are enabled and authorized.
3. The configured mode and `FinancialRelevanceGate` admit the message.
4. The event is a completed/posted bank-account purchase and not a pending, failed, declined, refund, reversal, or other unsupported event.
5. Every financially material field is extracted by the approved deterministic Parser/Template and is exact, complete, unambiguous, and validated.
6. AI does not infer, fill, repair, or resolve any financially material field, including amount, currency, event kind, direction, status, material date/time, or source instrument/account identity.
7. Account/source selection follows Wafferly's domain rules; AI does not select the final account.
8. No ambiguity, incomplete data, possible duplicate requiring review, negative-event guard, or unsupported action blocks execution.
9. The owning-domain ingress and event-specific operation path are implemented and tested.
10. Financial effects execute only through the owning domain boundary and `FinancialOperationEngine`.
11. Stable operation identity and durable idempotency are enforced.
12. The financial mutation and required durable idempotency receipt/result commit atomically through the real Drift/SQLite UnitOfWork.

If any condition is not met, the Candidate is routed to Review Queue, clarification, duplicate review, or a non-executable unsupported state as applicable. No safety/readiness gate may be bypassed to satisfy Auto Record.

### 2.3 Event types outside initial Auto Record

| Event type | Initial Auto Record | Review/detection treatment |
|---|---|---|
| Bank-account posted purchase, outflow, approved deterministic parser | Eligible only if every mandatory gate passes | Otherwise review/clarification |
| Bank fees | Not eligible | Review only if detection/review path is supported |
| ATM withdrawal | Not eligible | Review/detected-only according to approved mapping |
| Bank transfer | Not eligible | Review until transfer mapping/path is separately enabled |
| Cash deposit | Not eligible | Review until supported path is enabled |
| Incoming income/credit | Not eligible | Review until supported path is enabled |
| Credit Card purchase | Not eligible | Review-only until Generic Debt Core and Credit Card specialist route is proven |
| Refund / Reversal | Not eligible | Review-only until supported Refund/Correction path is proven |
| Pending / failed / declined | Never eligible as a posted movement | Negative/informational handling; no posted financial mutation |
| AI-derived or AI-dependent Candidate | Not eligible | Explicit user review and confirmation required |
| Ambiguous / incomplete / possible duplicate / unsupported | Not eligible | Review, clarification, or non-executable state |

This is an Auto Record eligibility matrix. It does not promise that all listed event types are fully detectable or reviewable in the first release.

## 3. AI remains in V1 but never auto-records AI-dependent Candidates

**OWNER-APPROVED:** AI remains part of SMS V1 understanding within the existing Hive-to-Drift readiness boundary. However, any Candidate for which AI was required to interpret, supply, repair, or resolve financially material data remains `REVIEW_BEFORE_SAVE`, even when Auto Record is enabled.

The following always require explicit user review in V1:

- AI invoked after deterministic `NO_MATCH` / `NO_ROUTE`;
- AI supplied or repaired any financially material field;
- AI disagrees with deterministic extraction or source evidence;
- Candidate is incomplete, ambiguous, informational, negative, unsupported, or blocked by another guard.

AI confidence score cannot promote such a Candidate to Auto Record. AI has no direct financial write authority.

## 4. Notifications after successful Auto Record

**OWNER-APPROVED:** Wafferly sends a user-facing notification after an eligible financial operation has actually been recorded automatically. The notification must state that it was recorded automatically and provide a route to open the transaction/details in Wafferly.

The success boundary is strict:

- Notify only after the financial mutation and the required durable idempotency receipt/result are committed.
- Receiving or parsing an SMS, creating a Candidate, or merely submitting an operation does not constitute success.
- Do not issue a success notification when execution failed or the outcome is unknown.
- Do not issue an Auto Record success notification for AI-derived Candidates because they remain review-only.

### 4.1 Lock-screen privacy

**OWNER-APPROVED:** Lock-screen text is generic only, for example:

> تم تسجيل عملية مالية تلقائياً في Wafferly.

Do not show amount, currency, merchant, account/card identity, or other transaction details on the lock screen, notification preview, expanded layout, or notification history. Detailed information is available only inside Wafferly after the user opens the app and accesses the transaction.

Notification channel/category, visibility flags, grouping, permission-denied behavior, authentication/deep-link routing, and exact copy remain OPEN implementation/UX details.

## 5. Auto-recorded transactions are ordinary Wafferly transactions

**OWNER-APPROVED:** Once committed, an Auto-Recorded transaction behaves like an equivalent ordinary Wafferly financial transaction. The user may edit or delete it through standard transaction flows and rules.

- Apply ordinary validation, confirmation/authorization, recalculation, history/audit, referential-integrity, and financial-engine rules.
- Do not create an SMS-only immutable transaction type or a separate SMS-only undo/delete path.
- SMS-origin provenance may remain in appropriate source/audit metadata, without retaining Raw SMS body.
- The standard edit/delete flow remains authoritative; no direct database deletion or bypass of the owning domain / `FinancialOperationEngine` is allowed.

## 6. Do not recreate a transaction the user deleted

**OWNER-APPROVED:** If a user deletes an SMS-originated financial transaction through the normal Wafferly deletion flow, Wafferly must not recreate that same transaction from the same `SourceOccurrence` and event during ordinary processing/recovery.

The suppression applies to the same occurrence and same event locator/identity. It does not suppress a separate occurrence solely because the fingerprint, amount, merchant, currency, or event signature is similar.

Required behavior:

1. Persist a minimal source/event disposition such as `USER_DELETED_TRANSACTION` sufficient to prevent recreation of that same event.
2. Receiver/Backfill reconciliation, ordinary restart/retry, and user-initiated Rescan must consult the disposition before creating or dispatching an equivalent Candidate/operation.
3. Close the race between transaction deletion and concurrent Receiver/Backfill/Rescan processing.
4. Prefer atomic co-commit of financial deletion and suppression disposition where supported by the owning domain and UnitOfWork. If not feasible, design a recoverable protocol that proves there is no crash window permitting silent recreation.
5. Preserve required financial receipts/audit history and use the normal transaction deletion path.
6. A later explicit user-created transaction remains a separate user action and must not be blocked merely because it resembles the deleted SMS transaction.

### 6.1 Suppression marker retention

**OWNER-APPROVED:** Do not apply an arbitrary fixed expiry to the minimum suppression evidence if expiring it could allow the same user-deleted event to be recreated. Retain only the minimum data needed for source/event suppression and financial/idempotency integrity, for as long as those purposes remain applicable across supported replay/recovery paths.

The marker is not a financial record or hidden transaction copy. It must not retain Raw SMS body, full sender text, Masked Excerpt, or a copy of deleted financial fields solely for suppression.

Removal is permitted only through a documented lifecycle rule proving that removal cannot re-enable the same source/event through supported replay, Backfill, Rescan, restore, or recovery, and that receipt/audit integrity remains intact. If that proof is not available, retain the minimum necessary marker.

`Delete SMS Data` must preserve such a marker when deleting it would permit unwanted recreation. Its confirmation/disclosure must explain that minimal suppression/financial-integrity metadata may remain. Do not claim that all SMS-derived technical metadata or required financial receipts are erased in this case.

### 6.2 Restore and loss of identity evidence

The owner-approved no-recreate rule is bounded by the system's ability to identify the same occurrence/event. It does not create a guarantee after loss of HMAC keys, source-row identifiers, or other source-link evidence.

When identity is uncertain after Restore:

- do not infer exact identity from content/financial similarity alone;
- do not silently suppress a potentially legitimate separate occurrence;
- surface the approved possible-duplicate/reconciliation path;
- do not Auto Record while identity/duplicate status is uncertain.

---

# Part B — Conflict and amendment register

## 7. Direct conflicts in SMS Rev 2.2

| ID | Existing Rev 2.2 / prior review statement | New approved decision or finding | Required disposition |
|---|---|---|---|
| C-01 | Rev 2.2 §0.1 says “There is no Auto-confirm or Auto-save”; §1.2 says every Event Draft is reviewable and no automatic execution; final summary repeats confirm-before-save | Explicit opt-in `AUTO_RECORD` is approved | **REPLACE** absolute ban with the two recording behaviors and the strict initial eligibility gates in Part A |
| C-02 | Prior review workflow routes every supported command through per-operation user review/confirmation | Auto Record may execute without per-message confirmation only when all approved deterministic/safety/domain/persistence gates pass | **SPLIT** into review path and auto-record path; preserve per-operation confirmation for Review Before Save and all AI-dependent/blocked Candidates |
| C-03 | Rev 2.2 and Review Rev 2 describe Receiver + Backfill dedup through one unique `(hmacKeyVersion, messageFingerprint)` row | Rev 2.2 §10.2 also requires distinct Inbox rows with equal fingerprints to remain distinct occurrences | **REWORK IDENTITY MODEL**: fingerprint-level analysis uniqueness cannot be the unique identity of a source occurrence |
| C-04 | Rev 3 proposed strict source-row linking as the conservative default before Candidate/AI processing | Owner-approved Live SMS reception must work independently from optional historical Backfill/`READ_SMS` | **RECONCILE**: a source-row link cannot be a universal prerequisite for live Receiver intake; support a receiver-originated occurrence. Exact provisional Candidate/AI rules remain subject to validation |
| C-05 | Rev 2.2 uses `sourceOccurrenceKey` with source row ID or fingerprint fallback | Rev 3 recommends immutable internal occurrence UUID and separate source locators | **ADOPT AS PROPOSED DESIGN DIRECTION**, not final schema: never treat fingerprint as fallback occurrence identity; never mutate an authoritative key from Receiver UUID to row ID |
| C-06 | Rev 2.2 permits deleting SMS metadata/drafts/checkpoints/keywords through `Delete SMS Data`, preserving financial ledger and receipts | User deletion requires minimum source/event suppression evidence to remain where necessary; no arbitrary expiry | **AMEND DELETE SMS DATA** disclosure and retention exception; preserve tombstone/disposition if required to stop recreation |
| C-07 | Rev 2.2 auto-save is forbidden; no success notification path is defined | Auto Record success notification is owner-approved, after committed mutation + receipt; generic lock-screen content | **ADD NOTIFICATION CONTRACT** with strict post-commit success boundary and lock-screen privacy |
| C-08 | Transactions can be edited/deleted normally, but reprocessing behavior after deletion is not specifically controlled | SMS-origin transaction is ordinary/editable/deletable; same source/event must not recreate after user deletion | **ADD SOURCE/EVENT DELETION DISPOSITION** to the ordinary deletion lifecycle; no SMS-only transaction behavior |
| C-09 | Review Rev 3's D1 “strict link first” was proposed as conservative default | Live Reception separate from Backfill is owner-approved | **DO NOT APPLY STRICT LINKING AS A GLOBAL LIVE-INTAKE GATE**. Source-row reconciliation remains valuable but cannot block the live-only path. Candidate lifecycle and safe processing before row link require explicit technical design/tests |
| C-10 | Rev 2.2's `DISABLED` is the global SMS feature-off state; later control model separately names Live SMS ON/OFF | Potential duplicate/overlapping enablement controls | **OPEN**: define one coherent settings/state model; do not create contradictory switches |

## 8. Identity architecture — integrated review conclusion

The Rev 3 three-level conceptual model remains the preferred direction, with the live-intake consequence added:

```text
MessageAnalysis
  - reusable content/fingerprint-level analysis
  - may be shared by equal fingerprints under the same key/schema version
  - owns AI attempt/recovery state because AI runs against content analysis

SourceOccurrence
  - one distinct source appearance
  - immutable internal occurrence identity
  - can originate from Live Receiver or Backfill
  - may later acquire source-row locator evidence

Candidate
  - one extracted financial event from one specific occurrence
  - never shared across distinct occurrences
  - linked to an occurrence and the analysis used to derive it
```

Controlling rule:

> **Analysis may be shared. Source occurrences and financial intentions must not be silently merged.**

### 8.1 MessageAnalysis

Proposed uniqueness:

```text
(hmacKeyVersion, fingerprintSchemaVersion, messageFingerprint)
```

This identifies reusable content analysis only. It must not uniquely identify an Inbox row, a receiver delivery, a `SourceOccurrence`, a Candidate, or a financial operation.

Keep `hmacKeyVersion`, `fingerprintSchemaVersion`, and `analysisPipelineVersion` separate. Parser/AI pipeline changes must not silently alter fingerprint identity.

### 8.2 SourceOccurrence

Preferred conceptual requirements:

- Immutable internal `occurrenceId` (UUID or equivalent stable local primary key).
- Separate nullable source locators/evidence: e.g. provider scope + source row ID, receiver claim ID.
- No fingerprint fallback as occurrence identity.
- A row ID appearing later attaches evidence to the same internal occurrence; it does not replace the occurrence identity.
- Do not use a mutable `sourceOccurrenceKey` that changes from `rcv:<uuid>` to `row:<id>` as the primary identity.
- A random receiver claim UUID is a recovery handle, not proof that separate callbacks are the same delivery.
- Exact source namespace and partial unique-index mechanics require a Drift/SQLite schema spike.

### 8.3 Candidate

Preferred proposed natural key:

```text
(occurrenceId, eventLocator)
```

`eventLocator` must be stable across retries and multiple events per SMS; it must not rely only on event order, `eventIndex`, or parser/template version. The exact locator derivation and migration/reanalysis behavior remain OPEN pending Arabic/Unicode/multi-event fixtures and tests.

`eventSignature` is only a possible-duplicate review signal. It is not unique, not an auto-merge key, not a tombstone key, and not proof that two separate occurrences are one event.

### 8.4 Live Receiver and Backfill convergence

The system must support Live Receiver intake without requiring the user to grant `READ_SMS` or start historical Backfill. Backfill can later add provider-row evidence and reconcile with an existing Receiver occurrence only when the evidence proves a match.

If a row and a receiver claim are uniquely and validly linkable, attach the row locator to the same `SourceOccurrence`. If multiple candidates/rows are indistinguishable, preserve `AMBIGUOUS_LINK`; do not arbitrarily pair them. Two distinct Inbox rows with equal fingerprints remain separate occurrences and separate Candidates even when they share one `MessageAnalysis`.

**OPEN / validation required:**
- exact receiver-only Candidate materialization and review lifecycle;
- whether and under what persistence/source-evidence conditions AI may run before Inbox-row linking;
- behavior when no Inbox row ever appears;
- handling of duplicate broadcast delivery with no stable delivery identity;
- receiver-to-provider correlation predicate and timeout;
- Backfill reconciliation races and late rows.

A universal rule that requires historical Inbox access before a Live SMS can become reviewable would contradict the approved independence of Live Reception and Backfill. A technical design must solve the source-evidence issue without silently merging occurrences or persisting Raw SMS body.

---

# Part C — Required updates to the existing documentation set

## 9. SMS Rev 2.2 — required content amendments

The formal spec amendment should update, at minimum:

1. **§0.1 owner decisions:** replace no-Auto-save statement with separate Review Before Save and explicit Auto Record behavior; add initial Auto Record eligibility and AI review-only boundary.
2. **§0.2 design summary:** update the claim that every event remains a review-only draft; distinguish Auto Record eligible deterministic purchases from all other review paths.
3. **§1.2 safety principles:** preserve fail-closed/no-guessing and no direct writes, while clarifying that explicit Auto Record is a bounded owner-approved exception to per-message confirmation—not an exception to validation, domain ownership, atomicity, or idempotency.
4. **§2 mode and permission model:** add a separate Live SMS Reception control and independent optional Backfill control; clarify the `DISABLED` state mapping and avoid conflating it with `READ_SMS`/Backfill.
5. **Workflow / recording section:** document both `REVIEW_BEFORE_SAVE` and `AUTO_RECORD`; setup default and separate opt-in disclosure.
6. **Financial event mapping section:** add the initial Auto Record event matrix and all 12 eligibility gates; retain Credit Card, Refund, Reversal, ATM and other unsupported paths as non-auto-recordable.
7. **AI section:** state that AI is still V1 but all AI-dependent financially material Candidates are review-only in V1, even when Auto Record is on.
8. **Notifications section:** add post-commit notification contract and generic lock-screen privacy rule; list notification permission/deep-link details as open UX work.
9. **Transaction edit/delete lifecycle:** make SMS-origin transactions ordinary Wafferly transactions; add same-occurrence/event no-recreate behavior and race-safety requirement.
10. **`Delete SMS Data` section:** preserve minimum suppression evidence when necessary; update user disclosure so it does not falsely claim full deletion of all SMS-derived technical metadata or required receipts.
11. **§9 identity model / §9.2:** replace one-row-per-fingerprint-as-source-identity model with the proposed MessageAnalysis / SourceOccurrence / Candidate separation; define Receiver-only occurrence intake and later Backfill reconciliation.
12. **§17 Open Decisions:** remove items now closed by owner decisions (Auto Record presence, AI review-only boundary, initial Auto Record event scope, setup default, notification behavior, transaction edit/delete behavior, deletion suppression principle/retention principle, Live vs Backfill independence). Keep technical details listed in Part D open.
13. **§18 Do Not Implement Yet:** retain AI/Drift/Financial Save readiness gates and unsupported domain limits; update only after separate implementation authorization and validated readiness.
14. **Final summary:** restate the new two-path recording model accurately; do not repeat the old blanket prohibition on Auto Record.

## 10. ADR-074 and AI Architecture alignment

Review Revision 2 already proposes amendments to ADR-074 and `docs/01-architecture/AI Architecture.md`. The new owner decisions require those proposals to be revised before any acceptance request.

### ADR-074 should reflect

- Separate Live Receiver intake vs optional user-initiated Backfill.
- Separate Review Before Save vs explicit Auto Record.
- Strict deterministic-only initial Auto Record scope.
- AI-dependent Candidate review-only boundary.
- Owner-domain / `FinancialOperationEngine` single-writer rule unchanged.
- Drift/SQLite atomicity + durable receipt/idempotency unchanged.
- Source occurrence identity distinct from reusable fingerprint analysis.
- Normal transaction deletion plus source/event suppression disposition.
- Post-commit notifications and generic lock-screen privacy.

### AI Architecture should reflect

- AI is a proposal/understanding subsystem, not financial truth or write authority.
- AI-derived or AI-dependent financial Candidates are review-only in SMS V1.
- Auto Record qualification depends on deterministic approved Parser output, not AI confidence.
- AI attempt/recovery state belongs conceptually to reusable content analysis, subject to approved schema.
- AI provider choice remains open; no Cloud AI permission is implied.

### ADR governance must not be skipped

- Keep ADR-074 status unchanged until the complete amended text is separately accepted through the project's canonical process.
- Do not update ADR Index / Architecture Decision Log merely because product decisions are now approved.
- ADR-075 remains the governing persistence/Drift/UnitOfWork/atomicity gate; do not weaken it.
- ADR-067 stable operation identity/idempotency requirements remain applicable; candidate/occurrence identity is not a substitute.
- Credit Card SMS execution remains blocked until Generic Debt Core + Credit Card specialist ingress is implemented and verified; it must not route through ordinary ExpenseOperation.

---

# Part D — Items still open / not approved

The following are **not** closed by the owner decisions consolidated here.

## 11. High-priority product/architecture open items

| ID | Open item | Why it remains open / required outcome |
|---|---|---|
| O-01 | `DISABLED` vs Live Reception ON/OFF vs Backfill ON-DEMAND state model | Avoid overlapping settings and define whether Backfill can be used while Live Reception is OFF |
| O-02 | Receiver-only SourceOccurrence and Candidate lifecycle | Ensure live-only reception remains useful without READ_SMS while retaining privacy and source evidence |
| O-03 | AI eligibility before Inbox-row link | Rev 3's defer-until-linked suggestion must be reconciled with live-only intake; define safe evidence/persistence gate |
| O-04 | Receiver delivery duplication without stable delivery ID | Define ambiguity/review behavior; do not claim exact dedup from random claim UUID or fingerprint alone |
| O-05 | Receiver-to-Inbox row correlation predicate and deadline | Requires Android/provider timing experiments; preserve ambiguous/unmatched state |
| O-06 | `eventLocator` derivation and parser-upgrade mapping | Must support multi-event messages, Arabic/Unicode normalization, stable retries, and no Candidate recreation |
| O-07 | Auto Record mode changes while Candidates/work are pending | Define whether existing pending Candidates keep their original mode snapshot or use current mode; define in-flight behavior |
| O-08 | `Delete SMS Data` vs suppression marker lifecycle | Exact tombstone schema and cleanup proof; user-facing disclosure must reflect retained minimum evidence |
| O-09 | Atomic co-commit of transaction deletion + suppression disposition | Validate owning-domain boundaries and UnitOfWork; otherwise design recoverable no-recreate protocol |
| O-10 | Lock-screen/app notification permissions, private visibility, grouping, deep link, authentication | Owner-approved privacy/result behavior exists; exact Android UX mechanics are open |

## 12. Technical, privacy and platform open items

1. AI provider: Local-only feasibility first; Cloud remains unapproved without a separate decision/consent/provider review.
2. HMAC key rotation: same-device key-version overlap, old-key retention, and cleanup policy.
3. Fingerprint canonicalization: exact Unicode/Arabic/bidi/whitespace/sender/timestamp/byte encoding test vectors.
4. Backfill range/window, paging size, overlap strategy, late-row detection, and user-visible Rescan bounds.
5. Retention/TTL for other SMS metadata, Candidates, MessageAnalysis, Masked Excerpt, CandidateCorrectionAudit, checkpoints, and audit records. The no-arbitrary-expiry decision applies only to minimum deletion-suppression evidence; it does not define TTLs for all other artifacts.
6. AI transport timeout/retry/backoff and process-death recovery; no retry of completed semantic response as if transport failed.
7. Custom keyword count/length/duplicate limits and UX behavior.
8. Google Play declaration eligibility/evidence and approval outcome. Submission does not guarantee approval.
9. Android receiver lifecycle, process death, OEM restrictions, force-stop behavior, permission revocation, app update, restore, and receiver re-enable tests.
10. Exact SQLite/Drift support for partial unique indexes, insert/upsert semantics, compare-and-set, foreign keys, and multi-isolate concurrency.
11. Domain readiness by event type. Initial Auto Record approval is product scope only; it does not prove any parser or financial operation path is implemented.
12. Restore/source-row identity loss: possible-duplicate behavior and safe non-auto-record path.

---

# Part E — Required acceptance tests

## 13. Owner-decision acceptance matrix

| # | Scenario | Expected acceptance result |
|---:|---|---|
| 1 | Live Reception ON, RECEIVE_SMS granted, app UI closed, Backfill not selected | New SMS reaches the live receiver intake path; no READ_SMS dependency is imposed |
| 2 | Live Reception ON, RECEIVE_SMS granted, READ_SMS denied | Live intake still works; no Inbox history query is attempted |
| 3 | Live Reception OFF | Receiver disabled and no new Live SMS processing occurs; Backfill behavior follows its separately defined control |
| 4 | Backfill declined | Live Reception remains usable and is not disabled as a side effect |
| 5 | User selects Review Before Save during setup | Default behavior; no financial effect before explicit per-operation confirmation |
| 6 | User leaves Auto Record unselected | Effective mode is `REVIEW_BEFORE_SAVE` |
| 7 | User explicitly selects Auto Record | Separate disclosure/consent captured; enabling Live SMS alone never enables it |
| 8 | Deterministic approved posted bank-account purchase, every gate passes | May auto-record only when Auto Record is enabled |
| 9 | AI supplies or repairs amount/currency/account/status/event type | Candidate remains review-only; no auto-record |
| 10 | Pending/failed/declined/refund/reversal/fee/ATM/transfer/income/credit-card event | Not eligible for initial Auto Record; supported events route to review/unsupported path |
| 11 | Possible duplicate or ambiguous source/account/amount | No Auto Record; route to duplicate review/clarification |
| 12 | Financial mutation commits but receipt fails, or outcome is unknown | No success notification; follow reconciliation/unknown-outcome state machine |
| 13 | Mutation and durable receipt both commit | Send success notification and provide in-app transaction route |
| 14 | Notification visible on lock screen | Generic wording only; no amount, merchant, currency, or account/card data |
| 15 | User opens auto-recorded transaction | Normal Wafferly transaction behavior; provenance shown without Raw SMS body |
| 16 | User edits/deletes auto-recorded transaction | Standard existing Wafferly lifecycle and domain rules apply |
| 17 | Same occurrence/event is rescanned after user deletion | No new Candidate/financial transaction is created for that event |
| 18 | Separate source occurrence has similar fingerprint/amount/eventSignature | It is not silently suppressed or merged with the deleted occurrence |
| 19 | Delete SMS Data is invoked while suppression evidence is still needed | Eligible nonfinancial data is deleted; minimum suppression evidence/required receipts remain and disclosure explains it |
| 20 | HMAC key/source locator is lost after Restore | No claim of exact identity from similarity; possible duplicate surfaced and Auto Record blocked while uncertain |
| 21 | Receiver occurrence later matches exactly one provable Backfill row | Attach row locator to same immutable SourceOccurrence; do not create a second occurrence |
| 22 | Multiple indistinguishable Receiver claims and Inbox rows | Preserve ambiguity; do not arbitrarily pair or silently merge |
| 23 | Two distinct Inbox rows have identical fingerprint material | One reusable MessageAnalysis may be shared; two SourceOccurrences and distinct Candidates are retained |
| 24 | Multiple events in one SMS | Separate stable Candidate locators per event; event order alone is not identity |
| 25 | Concurrent deletion and Rescan/Backfill | No crash/race window can silently recreate the deleted source event |

These are acceptance targets, not test results. All execution evidence remains **NOT VERIFIED** until tests run against the selected Android, Drift, and SQLite versions.

---

# Part F — Recommended documentation and implementation sequence

## 14. Sequence

1. **Documentation reconciliation only:** amend Rev 2.2 and the ADR-074/AI Architecture proposal with the owner-approved controls, Auto Record scope, AI boundary, notification contract, normal transaction lifecycle, no-recreate rule, and suppression-retention exception.
2. **Identity design closure:** resolve MessageAnalysis/SourceOccurrence/Candidate semantics, receiver-only intake, source-row correlation, eventLocator, and AI-before-row-link behavior.
3. **Focused Drift/SQLite schema spike:** verify actual constraints, partial indexes, transaction boundaries, process restart, multi-isolate concurrency, and deletion/suppression co-commit or recovery protocol.
4. **Android validation:** test `RECEIVE_SMS` live reception independently of `READ_SMS` Backfill, disabled Receiver behavior, process death, OEM restrictions, restore, and permission revocation.
5. **Financial readiness proof:** test stable operation identity, durable idempotency, unknown outcome recovery, and atomic mutation + receipt for the exact initial bank-account purchase operation.
6. **UX/privacy validation:** setup disclosures, mode switching with pending items, notifications, lock-screen privacy, permission-denied behavior, Delete SMS Data disclosure.
7. **Separate owner acceptance and implementation authorization:** present canonical ADR/spec amendments and exact implementation scope for approval. Only then proceed through project change control.

## 15. Final disposition

### Accepted at product level

- Separate Live SMS Reception and optional user-initiated Backfill; declining Backfill does not disable Live SMS.
- `REVIEW_BEFORE_SAVE` and explicit opt-in `AUTO_RECORD`; Review Before Save is the setup default.
- Initial Auto Record restricted to approved deterministic posted bank-account purchases (`purchase/posted/outflow`) subject to every safety/domain/atomicity/idempotency gate.
- AI-dependent Candidates remain review-only in SMS V1.
- Success notification only after committed financial mutation + required receipt/result; lock-screen presentation remains generic.
- Auto-recorded transactions are ordinary editable/deletable Wafferly transactions.
- Same user-deleted SMS source occurrence/event must not recreate the transaction through ordinary replay/restart/Backfill/Rescan.
- Minimum deletion-suppression evidence has no arbitrary fixed TTL while needed for source/event suppression and financial integrity; retain no Raw SMS body/full sender/Masked Excerpt/hidden financial copy.

### Recommended design direction, not approved schema

- Three-level `MessageAnalysis` / `SourceOccurrence` / `Candidate` model.
- Immutable internal `occurrenceId`; external Inbox row and Receiver claim remain separate locators/evidence.
- Fingerprint uniqueness belongs to `MessageAnalysis`, not `SourceOccurrence`.
- Candidate identity based on `(occurrenceId, eventLocator)` only after validation.
- `eventSignature` only as duplicate-review evidence.

### Still open

- `DISABLED` versus Live Reception state mapping and Backfill behavior while Live is OFF.
- Exact Receiver-only Candidate/AI lifecycle and no-row reconciliation.
- Exact schema, locator algorithm, tombstone fields, key rotation and retention of other artifacts.
- Android/Drift/SQLite behavior and all implementation/test evidence.
- Google Play eligibility/approval, AI provider choice, Backfill range, retry/timeouts, and future event-type expansion.

**Governance conclusion:** Owner-approved product decisions must now be reflected consistently in Rev 2.2 and the ADR alignment proposal. This review does not itself modify those documents or authorize code, schema, ADR registration, Git, commits, pushes, or implementation. All implementation claims remain `NOT VERIFIED` until supported by current repository evidence and passing tests.

---

## 16. Input documents consolidated

1. `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`
2. `WAFFERLY_SMS_REV2_2_ADR_ALIGNMENT_AMENDMENT_PROPOSAL_REVIEW_REV2_2026-12-06.md`
3. `WAFFERLY_SMS_REV2_2_SOURCE_IDENTITY_AND_OCCURRENCE_REVIEW_REV3_2026-12-06.md`
4. `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`
5. `WAFFERLY_SMS_V1_OWNER_DECISION_AI_REVIEW_ONLY_FOR_AUTO_RECORD_2026-12-06.md`
6. `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_INITIAL_EVENT_SCOPE_2026-12-06.md`
7. `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_SETUP_DEFAULT_2026-12-06.md`
8. `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_NOTIFICATION_2026-12-06.md`
9. `WAFFERLY_SMS_V1_OWNER_DECISION_LOCK_SCREEN_NOTIFICATION_PRIVACY_2026-12-06.md`
10. `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORDED_TRANSACTION_STANDARD_EDIT_DELETE_2026-12-06.md`
11. `WAFFERLY_SMS_V1_OWNER_DECISION_NO_RECREATE_AFTER_USER_DELETE_2026-12-06.md`
12. `WAFFERLY_SMS_V1_OWNER_DECISION_SOURCE_SUPPRESSION_RETENTION_2026-12-06.md`

**End of Review Revision 4.**
