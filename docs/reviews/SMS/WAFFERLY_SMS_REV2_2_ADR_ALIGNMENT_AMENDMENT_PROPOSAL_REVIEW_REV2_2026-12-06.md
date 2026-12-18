# WAFFERLY — SMS V1 / Revision 2.2
# ADR Alignment Amendment Proposal — Review Revision 2

**Date:** 2026-12-06  
**Scope:** Proposed alignment amendments for `ADR-074-SMS-IFUP-V1-INTEGRATION.md` and `docs/01-architecture/AI Architecture.md`  
**Source product specification:** `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`  
**Repository reviewed:** `hossamshehata1989-pixel/wafferly`  
**Branch reviewed:** `feature/drift-cutover`  
**Branch HEAD at review:** `2f4d50e9595b572851d1e4e4dfa41a5f25e5ed34`

---

## 0. Governance and scope of this proposal

This document is an **amendment proposal**, not a committed ADR update and not an implementation authorization.

**Review revision 2:** incorporates the detailed review of the current ADR-074, the current AI Architecture reference, and the exact SMS Revision 2.2 specification. It distinguishes source-confirmed product requirements from unresolved schema/design conflicts and recommendations that still require approval.

Revision 2.2 records owner-confirmed product decisions for SMS V1. Those product decisions should be reflected in the technical references without silently treating the specification as proof that an ADR has been accepted or that any code has been implemented.

The current repository status remains unchanged until the owner separately accepts the proposed ADR text:

- ADR-074 remains `Proposed for final acceptance`.
- ADR-075 remains `Accepted` with its accepted Gate D P0 amendment.
- ADR-067 remains `Proposed → Implementation`.
- The AI Architecture file remains an architecture reference; it is not an implementation status report.

No ADR number is assigned to a new decision here. The Credit Card / Generic Debt Core integration contract is identified as a separate architecture gap and is not designed or approved by this proposal.

### Files in scope

1. `docs/02-ADR/ADR-074-SMS-IFUP-V1-INTEGRATION.md`
2. `docs/01-architecture/AI Architecture.md`

### Files deliberately not changed by this proposal

- `ADR-075`: its Drift, UnitOfWork, atomicity and durable-idempotency requirements remain the governing persistence gate.
- `ADR-067`: its stable logical-operation identity and retry guarantees remain applicable; implementation details must reconcile with ADR-075.
- `ADR-032`: it continues to govern Accounts/Manage ownership and the single debt source of truth. Generic Debt Core ingress and Credit Card specialist routing need a separate explicit design/decision.
- `docs/domains/ai_architecture.md`: the broader AI V4 domain reference is not the SMS/IFUP-specific integration architecture being amended here.
- `ADR-INDEX.md` and the Architecture Decision Log: do not update their status or registration entries until the owner accepts the final ADR amendment and the canonical registration path is agreed.

---

# Part A — ADR-074 Amendment Proposal

## A1. Status and decision note

**Keep the existing ADR status unchanged** until the proposed complete amendment is reviewed and accepted.

Add the following note immediately below the current status/date metadata:

> **Revision 2.2 alignment amendment:** This ADR is being reconciled with `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06`. The specification records owner-confirmed product decisions for SMS V1; this alignment note does not, by itself, change the ADR's acceptance status or prove implementation. Where an older paragraph in this ADR conflicts with the owner-confirmed SMS V1 decisions listed below, the older paragraph is proposed for replacement. Technical details explicitly left open in Revision 2.2 remain open and must not be inferred as approved.

## A2. Replace §2.1 — Mandatory financial workflow

### Proposed replacement text

```text
### 2.1 Mandatory financial workflow

The SMS V1 workflow is:

Android Inbox / SMS Receiver or explicitly enabled Inbox Backfill
    -> acquire minimal source envelope and normalize locally in memory
    -> SMS privacy-mode router
       DISABLED -> stop without Inbox processing
       CUSTOM_KEYWORD_FILTER -> selected-keyword match required
       AUTOMATIC_DETECTION -> system financial-signal screening
    -> Financial Relevance Gate
    -> for eligible/relevant outcomes, derive canonical HMAC source identity
       and perform durable, idempotent ProcessedMessage intake in Drift
    -> deterministic Provider Registry / Parser and per-event validation
    -> AI eligibility check only after Drift-backed AI-attempt persistence is
       ready, and only for NO_MATCH / NO_ROUTE with STRONG_FINANCIAL evidence
    -> Event Draft(s) and durable Review Queue state in Drift
    -> explicit user review and confirmation
    -> event-specific supported domain ingress
    -> FinancialOperationEngine
    -> one atomic Drift/SQLite financial transaction, including the required
       durable idempotency receipt/result

The stages have separate responsibilities:

- Ingress normalization is transient and local. It precedes the mode-specific
  screening and Financial Relevance Gate; it does not authorize persistence.
- `CUSTOM_KEYWORD_FILTER` requires a local match against the user's selected
  terms before the message proceeds to the Financial Relevance Gate. A
  `CUSTOM_KEYWORD_MISS` is discarded after local screening without Parser,
  AI, or a per-message persistent row. In `AUTOMATIC_DETECTION`, the internal
  sender/provider signals, vocabulary and structural patterns feed the
  Financial Relevance Gate without a user-keyword prerequisite.
- The Financial Relevance Gate runs before retention for deeper processing or
  AI. `NOT_RELEVANT` messages are not retained as one row per message.
  Relevant negative/informational outcomes may retain metadata only, without
  body, to prevent repeat processing; they are not AI-eligible financial drafts.
- HMAC calculation may use the transient normalized envelope, but a durable
  `ProcessedMessage` row is created only after the required relevance/mode
  screening (or after deterministic classification as a relevant negative or
  informational financial event). Raw SMS body is never persisted.
- The deterministic parser is the first understanding path for known,
  validated provider formats. It operates per event; message-level aggregate
  outcomes do not override event-level outcomes.
- AI is part of V1, but its executable Provider/Runtime integration is deferred
  until after Hive-to-Drift migration and until Drift-backed ProcessedMessage,
  AI-attempt, Draft and Review persistence/recovery gates are ready. Before
  Drift, only versioned contracts, pure Dart parsing, fixtures, evaluation
  work and privacy disclosures may be prepared. No AI SDK, executable
  Provider/Runtime, Cloud call, executable Backend/Proxy, or persistent SMS
  Draft/AI state on Hive is permitted before Drift.
- AI is eligible only for `NO_MATCH` or `NO_ROUTE` with `STRONG_FINANCIAL`
  evidence and no negative/ambiguous guard. `INFORMATIONAL`, `NEGATIVE_EVENT`,
  `AMBIGUOUS` and `INCOMPLETE` are not AI override paths; `INCOMPLETE` remains
  Manual Clarification in the initial V1 scope.
- A parser or AI result is a proposal, never financial truth. No confidence
  score, provider identity, keyword match or AI response can authorize a save.
- Every supported financial command requires user review and explicit
  confirmation. There is no auto-confirm or auto-save.
- Only the FinancialOperationEngine may create authoritative financial
  effects. Adapters, parsers, AI providers, review screens and UI must not
  write Transactions, Ledger Entries, balances or financial domain records.
- Unsupported event types remain review-only and must not expose a Financial
  Confirm action.
```

### Rationale

The existing workflow is directionally correct, but it does not show the Revision 2.2 intake gate, durable ProcessedMessage identity, or the stricter AI-before/after-Drift boundary. This replacement makes those gates explicit without changing the existing single-writer financial principle.

## A3. Amend §2.2 — Canonical draft boundary and source provenance

Retain the existing event meaning fields, but append the following clarification:

```text
Source provenance is limited to the input adapter actually used. For the
SMS V1 path, the only source channel is Android Inbox/SMS permission-based
intake (Receiver and, if approved, Inbox Backfill). Paste SMS, Share-to-
Wafferly, Manual SMS Import, Notification Listener and Bank API are not
SMS V1 input channels and must not be implemented as fallbacks.

Voice remains a separate input adapter where separately supported by the
product. Ordinary manual transaction entry remains part of Wafferly's normal
financial-entry flow; it is not an SMS ingestion adapter.

The provenance value `manual_paste` must not be used to represent SMS input
in V1. Any future non-SMS paste capability requires its own scope and
architecture decision. `originChannel` must remain provenance and must not
replace or repurpose the financial operation's `source` semantics.
```

**Implementation note:** This amendment does not direct removal of the existing `manualPaste` enum value by itself. That symbol must be inventoried and its actual callers checked before any code change. The required product boundary is that it cannot be used as an SMS fallback in V1.


## A3A. Replace stale event semantics in §2.2–§2.3 with the Revision 2.2 contract

The current ADR and AI Architecture use `reversed` as an `eventStatus` value.
That is incompatible with the owner-confirmed Rev 2.2 contract. Replace the
old event examples/field definitions with the following contract (keeping the
full event-kind list versioned as described below):

```text
`eventKind` describes the event:
purchase | atm_withdrawal | fee | transfer | refund | reversal |
installment | credit_card_payment | cash_deposit | unknown

`eventStatus` describes state:
pending | posted | failed | declined | unknown

`direction` describes the event from the user's perspective:
outflow | inflow | unknown

`instrumentKind`:
bank_account | debit_card | credit_card | prepaid_card | wallet | cash | unknown

`amounts[]` contains typed amount items, each with:
value (Exact Money; not double as financial authority), currency, role and
extraction evidence. Roles include transaction_amount, fee_amount,
available_balance, ledger_balance, available_limit, credit_limit,
installment_amount, cashback_amount and unknown.
```

Rules:

- Do not use `reversed` as an `eventStatus`; `reversal` is an `eventKind` and
  may carry a `relatedEventHint` without asserting a proven financial link.
- Do not use `debit`/`credit` as `direction`; those are ledger/accounting
  concepts. `direction` is not itself a `transactionType` or a Credit Card
  accounting instruction.
- A financial command requires one clear `transaction_amount` item. Balance,
  limit, fee or installment values are not substitutes for the transaction
  amount. Multiple competing transaction amounts require clarification.
- Keep field provenance (`deterministic`, `ai`, `user_corrected`) and
  `requiresClarification` separate from financial meaning.
- Each event in a multi-event message gets its own Event Draft/Candidate and
  stable clause/span/evidence locator; event order alone is not its identity.
- The event-kind list is an initial controlled list, not permission to invent
  new executable operation types. New kinds require semantics, fixtures,
  supported domain mapping and the relevant save gate.

## A4. Amend §2.3 — Event semantics and supported financial mapping

Append the following event-specific restrictions:

````text
Credit Card:
- A Credit Card purchase/message may be detected, classified and presented
  for review in V1.
- It must not be dispatched as an ordinary ExpenseOperation.
- Financial dispatch is blocked until the following route is implemented and
  verified by source and tests:

  ```text
  SMS Credit Card Event
      -> Event Draft + explicit user confirmation
      -> GenericDebtCommandService
      -> CreditCardDebtAdapter
      -> Credit Card specialist operation + card-specific guards
      -> FinancialOperationEngine
      -> Drift atomic persistence
  ```

- Do not dispatch a Credit Card purchase through an ordinary `ExpenseOperation`.
  The presence of a UI flow, generic debt workflow or card profile alone does
  not prove that the shared ingress and specialist financial path exist.

Refund and Reversal:
- Refund and Reversal may be detected, classified and presented for review.
- Refund is not ordinary Income solely because its direction is inflow.
- Reversal is an event kind and is not equivalent to an event status value.
- Neither event may be converted into an ordinary Income/Expense or dispatched
  until supported Refund/Correction domain operations are implemented and
  verified through the planner, engine, atomicity and idempotency gates.
- Unsupported events are marked `UNSUPPORTED_FINANCIAL_ACTION` in dispatch
  eligibility and do not receive a Financial Confirm action.

ATM withdrawal:
- It may be detected and shown, but it is not automatically mapped to Expense
  or Cash Transfer in V1. The mapping remains an open product decision.

Pending / Failed / Declined:
- Pending does not create a final posted financial mutation.
- Failed, declined or not-debited messages do not create a posted movement.
- No Pending-to-Posted automatic reconciliation is enabled in V1.
````

## A5. Add §2.4A — SMS modes, Android component and intake boundary

```text
### 2.4A SMS processing modes and Android intake boundary

SMS V1 has three user-selectable processing modes:

- `DISABLED`
- `CUSTOM_KEYWORD_FILTER`
- `AUTOMATIC_DETECTION`

These are Wafferly processing modes; they are not different Android permission
levels. `DISABLED` is the default.

In `DISABLED`:
- Do not request `READ_SMS` or `RECEIVE_SMS` merely on first use.
- The declared SMS Receiver component is disabled by default in the Android
  Manifest (`android:enabled="false"`).
- Do not read the Inbox, process live SMS, run the Financial Relevance Gate,
  or schedule SMS background work.
- When the user changes from an active mode to `DISABLED`, disable the actual
  Android component, cancel SMS-related work and apply an internal read guard.
- Do not silently re-enable the component after restart, update or restore.
- Disabling SMS does not revoke Android permissions already granted by the
  user and does not automatically delete already stored SMS metadata.

Permission separation:
- `READ_SMS` may support historical Inbox Backfill only when Backfill is an
  approved part of the product's core functionality and its window is decided.
- `RECEIVE_SMS` may support live intake of new messages.
- With only `READ_SMS`, do not claim live reception. With only `RECEIVE_SMS`,
  do not query or backfill the historical Inbox. Use only permissions actually
  granted by Android.
- The need for each permission must be justified by the implemented V1
  functionality. Do not request MMS or WAP Push for the current scope.

Mode-specific order:
- `AUTOMATIC_DETECTION` is the first active mode implemented after
  `DISABLED` (Phase D1).
- `CUSTOM_KEYWORD_FILTER` is implemented only after D1 has passed (Phase D2);
  it is part of V1 scope but is not parallel with the first Receiver rollout.
- Both active modes require local normalization and the Financial Relevance
  Gate. In Custom mode, a selected-keyword match is an additional admission
  condition before the Relevance Gate; it is not a parser rule or AI permission.
- User keywords are eligibility filters only; they cannot define amount,
  currency, direction, event status, or override negative/ambiguous guards.

Checkpoint/configuration rules:
- Every change that affects eligibility increments `configurationVersion` or
  `processingProfileVersion`; checkpoints are bound to the version that created
  them.
- A new mode/keyword version must not silently reuse an old checkpoint or
  remap prior Candidates. Historical processing under the new profile requires
  an explicit user-started `Rescan from date` action.
- A rescan uses the same resolved source/event identity and must not create a
  duplicate Candidate or financial operation merely because configuration
  changed.

Receiver constraints:
- `onReceive()` only validates/enqueues a minimal source envelope. It must not
  run lengthy parsing, AI, network calls, or financial logic.
- Processing must survive process death and be recoverable through durable
  Drift state; do not rely on a live Flutter process.
- Receiver and Backfill must converge on the same canonical source occurrence
  before they can create a ProcessedMessage/Event Draft. A Receiver timestamp
  that cannot be reconciled to the Inbox canonical timestamp is not a second
  identity; defer intake and reconcile first.
- The exact uniqueness key is BLOCKED pending resolution of the
  fingerprint/occurrence conflict in A6 below; do not implement the currently
  contradictory constraints as written without a schema decision.

`Delete SMS Data` is separate from `DISABLED`. It removes eligible SMS drafts,
metadata, excerpts, audits, checkpoints, fingerprints and user keywords under
the approved retention rules, while preserving confirmed financial records
and receipts required for Ledger/idempotency integrity. Any necessary minimal
tombstone retention must be disclosed and must not contain raw SMS.
```

## A6. Amend §2.6 and §2.7 — Separate identities, HMAC fingerprint and unresolved uniqueness conflict

Keep the existing identities in ADR-074, but distinguish source-message
fingerprint, individual source occurrence, event Candidate and financial
operation:

```text
sourceMessageId       = local Inbox row identifier when available; lookup only
messageFingerprint    = HMAC of canonicalized source material
hmacKeyVersion        = version of the local HMAC key
sourceOccurrenceKey   = local identity for a specific Inbox source occurrence
candidateId           = UUID for one event Draft
candidateNaturalKey   = event/source key for reprocessing the same event span
operationId           = stable identity of the confirmed financial command
idempotencyKey        = stable execution identity enforced by the financial engine
```

HMAC material:

```text
normalizedSender
+ canonicalTimestamp
+ normalizedBody
```

Rules confirmed by Rev 2.2:

- `canonicalTimestamp` is valid positive `DATE_SENT`; otherwise use `DATE`.
- Sender and body normalization must be versioned and identical for Receiver
  and Backfill, including Arabic/Unicode normalization.
- Use unambiguous length-prefix encoding or equivalent before HMAC.
- Use HMAC-SHA-256 (or an approved equivalent) with a local key protected by
  Android Keystore and a stored `hmacKeyVersion`.
- Do not include `sourceMessageId`, `subscriptionId`, SIM ID or processing time
  in the HMAC material. These are source metadata, not fingerprint material.
- If Receiver and Inbox timestamps cannot be canonicalized consistently,
  correlate/reconcile with the Inbox row before creating durable intake state.
- Do not use a plain unkeyed hash of low-entropy SMS material.
- HMAC-key loss after Restore may cause reprocessing; do not promise global,
  cross-device or post-key-loss deduplication. Financial operation identity
  and durable idempotency receipts remain the final protection against a
  duplicate financial effect.

### BLOCKER A6-01 — Rev 2.2 source-occurrence and ProcessedMessage uniqueness conflict

The current Rev 2.2 text contains two requirements that cannot both be
implemented by the same `ProcessedMessage` unique key as presently stated:

1. §9.2 specifies a unique constraint on
   `(hmacKeyVersion, messageFingerprint)` and says duplicate intake must be
   ignored so Receiver + Backfill produce one ProcessedMessage.
2. §10.2 also requires distinct source occurrences to be preserved when the
   same HMAC fingerprint appears on separate independent Inbox rows. It
   expressly says `sourceOccurrenceKey` distinguishes such rows, but the
   ProcessedMessage unique key in §9.2 does not include that occurrence key.

The fallback `sourceOccurrenceKey = messageFingerprint` cannot distinguish
independent Inbox rows that have identical fingerprint material when no stable
provider row identifier has been correlated. Conversely, adding a source row
ID to the HMAC would violate the explicit HMAC-material decision.

**Do not silently claim this is solved.** ADR-074 and AI Architecture must mark
the intake uniqueness key as unresolved until the data model and receiver
correlation behavior are validated.

**Candidate engineering resolution for a focused schema spike (NOT APPROVED):**

- Separate a fingerprint identity/group from one or more source occurrences.
- Keep a fingerprint identity keyed by `(hmacKeyVersion, messageFingerprint)`.
- Represent each independently established Inbox occurrence separately, with
  a uniqueness key such as `(fingerprintIdentity, sourceOccurrenceKey)`.
- Make Receiver and Backfill converge on the same occurrence record; if the
  Receiver cannot yet be correlated to the Inbox row, defer durable Candidate
  creation/AI processing until reconciliation rather than inventing a second
  occurrence or dropping a possible real event.
- Build `candidateNaturalKey` from the resolved occurrence plus stable event
  span locator (`normalizedSpanStart`, `normalizedSpanEnd`, and/or
  `eventSpanDigest`); never use `eventIndex` alone or `templateVersion`.
- Test both cases: same Inbox row seen through Receiver and Backfill produces
  one occurrence; distinct Inbox rows with the same HMAC remain distinct
  occurrences and are marked/reviewed as possible financial duplicates where
  appropriate, never silently merged or discarded.

This is an engineering option for review only. It does not amend or override
the owner-confirmed product specification until its conflicting uniqueness
requirements are reconciled and the resulting design is explicitly accepted.

## A7. Replace the personal-template learning paragraph in §2.9

Remove the existing `Personal Template Candidate` learning/promotion text and
replace it with:

```text
### CandidateCorrectionAudit — local correction and quality record

`CandidateCorrectionAudit` is an optional, explicit-consent, local-only record
of corrections made by the user to a specific Event Draft. It is an audit and
quality-inspection facility, not a learning system.

- The user's correction remains valid for the current Candidate even if the
  user declines to save an Audit record.
- Saving the Audit requires a separate, explicit user choice.
- Store it in Drift only after the Hive-to-Drift migration is complete; do not
  use Hive as a temporary persistent store for it.
- Minimum fields may include candidateId, field key, extracted value,
  user-approved corrected value when necessary, extraction method,
  parser/template version, correction category, timestamp and consent
  state/version.
- Do not store Raw SMS, sender/body, Masked Excerpt, full account/card numbers
  or unnecessary personal identifiers in the Audit.
- Its V1 consumers are Candidate detail comparison, local aggregate quality
  summaries and a user-initiated, previewed, sanitized Pilot diagnostic export.
- It is not synced to cloud, sent to an AI provider, used for model training,
  shared with other users or converted into a Parser Template.
- It is excluded from Android Auto Backup and any default/external backup.
  A sanitized copy may leave the device only through the user-initiated,
  previewed and explicitly approved Diagnostic/Pilot export.
- The user may decline consent or revoke it and delete Audit records. Deleting
  an Audit does not alter a Candidate or a confirmed financial transaction.
- No user-taught Parser Template UX or cross-user template learning/sharing is
  included in SMS V1.
```

## A8. Add §2.9A — ProcessedMessage and raw-message lifecycle

```text
### ProcessedMessage and raw-message lifecycle

Persist metadata only for messages that pass the Financial Relevance Gate or
are classified as relevant negative/informational financial events requiring
deduplication. `NOT_RELEVANT` and `CUSTOM_KEYWORD_MISS` messages must not create
one persistent row per message; scan checkpoints are used instead.

Raw SMS body is transient in memory for processing. It must not be stored as a
normal application record and must not appear in logs, analytics, crash
reports, cloud sync or backups.

ProcessedMessage metadata may include the fingerprint/key version, resolved
source occurrence and source row identifier when available, canonical
timestamp and its source (`DATE_SENT` or `DATE`), relevance/parser/aggregate
outcomes, parser/normalization/configuration versions, processing state,
AI outcome/attempt metadata where applicable, timestamps and Candidate
references. It must not contain Raw SMS body or excerpt.

Create metadata rows only for messages that passed the Financial Relevance
Gate or were deterministically classified as relevant negative/informational
financial events that need deduplication. `NOT_RELEVANT` and
`CUSTOM_KEYWORD_MISS` must not create one persistent row per message; use the
Backfill checkpoint/profile state instead.

`Masked Excerpt` is derived sensitive data, not raw text:
- Mask card/account numbers, IBAN, phone numbers, personal identifiers, OTP,
  long references and any number that is not needed for the review field.
- If a token cannot be classified or safely masked with sufficient confidence,
  omit the excerpt and show only structured fields.
- Store it locally only, encrypted at field level with a key separate from the
  HMAC key and protected by Android Keystore (or an equivalently proven
  mechanism). Exclude it from Cloud Sync, Android Auto Backup, logs, analytics,
  crash reports and automatic Pilot exports.
- Keep it only until Review completion/rejection or the separately approved
  short TTL; exact length and TTL remain OPEN until UX/security acceptance.
```

## A9. Add §2.10A — AI timing and invocation constraints

```text
### AI timing and invocation constraints

AI is included in SMS V1, but executable AI integration is sequenced after the
Drift migration.

Before Drift, permitted work is limited to versioned contracts, pure Dart
parsing, synthetic/sanitized fixtures, evaluation methodology, tests that do
not require persistent AI state, and privacy disclosures. Do not add AI SDKs,
executable Providers, Local Model Runtime, Cloud calls, executable Backend or
Proxy components, or Hive-persisted SMS Drafts.

After Drift, AI implementation may begin only after Drift-backed persistence
for ProcessedMessage, AI attempt state, Draft and Review Queue is ready and
restart/recovery behavior is demonstrated. Persist the AI attempt state before
invocation and persist the result afterward. Do not invoke AI where the
attempt state cannot be recovered after interruption.

AI is eligible only after the Drift gate, for a message/event that passes the
active Privacy Mode and Financial Relevance Gate, has `STRONG_FINANCIAL`
evidence, and has deterministic Parser outcome `NO_MATCH` or `NO_ROUTE`, with
no negative guard. AI is not eligible for `INFORMATIONAL`, `NEGATIVE_EVENT`,
`AMBIGUOUS` or `INCOMPLETE`; `INCOMPLETE` remains Manual Clarification in the
initial V1 scope. AI cannot turn a negative event into a financial operation
or bypass a user-selected keyword requirement in Custom mode.

The AI Provider choice remains OPEN. Evaluate local/on-device feasibility
first. No Cloud AI provider, data transfer or API access is pre-approved.
Cloud AI requires a separate decision and explicit revocable consent,
independent from SMS permission consent and Cloud Sync consent, plus data
minimization, secure server-side mediation, and review of retention, training,
human access, processing location and Data Safety implications.

A semantic AI response does not receive an automatic retry. Any bounded
transport retry must have its counter/backoff persisted in Drift and be
governed by a separately accepted retry policy; its final bounds remain OPEN.
AI has no database or financial write authority.
```

## A10. Replace §2.11 — Google Play release boundary

```text
### 2.11 Google Play and Android release boundary

- Android Inbox/SMS permission-based intake is the only SMS ingestion channel
  in V1. Paste, Share, manual SMS import, Notification Listener and Bank API
  are not fallback channels.
- Prepare and submit the appropriate SMS-based money-management Permissions
  Declaration with the first Closed Testing build that actually contains the
  SMS Receiver and the relevant SMS permissions, before expanding testing or
  release. The declaration must accurately match the binary, runtime behavior,
  privacy disclosure and Data Safety answers.
- Request only the permissions justified by the implemented V1 capabilities.
  Do not assume that a permission is allowed merely because it is listed as
  potentially eligible.
- Google Play approval is not guaranteed. If the declaration is denied or
  permission eligibility is not established, stop expansion and escalate the
  launch risk to the Project Owner. Do not route around the decision using
  Paste/Share, Notification Listener, Bank API or another substitute channel.
- If the user declines or revokes SMS permission, ordinary Wafferly functions
  and normal manual transaction entry remain available; SMS intake is not.
- Confirm the actual policy and declaration outcome at submission time.
  No policy exception or approval may be claimed before it is received.
```

## A11. Replace §2.8 lifecycle statuses with the Revision 2.2 lifecycle model

Use the following as the Candidate Review Lifecycle:

```text
PENDING_REVIEW
CONFIRMING
EXECUTED
DOMAIN_REJECTED
EXECUTION_FAILED_NO_EFFECT
EXECUTION_OUTCOME_UNKNOWN
REJECTED
EXPIRED
```

Definitions:

- `DOMAIN_REJECTED`: domain validation rejected the command before any financial effect; no committed financial result exists.
- `EXECUTION_FAILED_NO_EFFECT`: evidence proves the attempt left no financial effect, such as a confirmed transaction abort. A retry is allowed only under the same valid identity/snapshot, or after a new intent is created according to the identity rules.
- `EXECUTION_OUTCOME_UNKNOWN`: commit outcome cannot be established after interruption. Keep the snapshot and `operationId` locked; do not edit the financial command or create a second operation until reconciliation completes using the same `operationId`.
- `REJECTED`: user declined/ignored the Candidate and a controlled
  `rejectionReason` is stored. Minimum reasons are `INCORRECT_EXTRACTION`,
  `UNSUPPORTED_ACTION`, `IGNORED_BY_USER`, `DUPLICATE_CONFIRMED` and
  `ALREADY_HANDLED_EXTERNALLY`; preserve these distinctions in quality metrics.
- `USER_CORRECTED` is correction/audit metadata, not a required lifecycle state.
- `POSSIBLE_DUPLICATE` is an annotation, not a terminal lifecycle state.
- `UNSUPPORTED_FINANCIAL_ACTION` is `dispatchEligibility`, not a parser outcome or lifecycle status.

A Candidate with an unsupported action must not show a Financial Confirm action. User correction does not mean rejection; it is a separate correction event.

**Legacy-state migration is OPEN and must be specified before migrating persisted data.** The old ADR lifecycle includes `pending_review`, `needs_clarification`, `confirmed_saved`, `rejected`, `matched_existing` and `expired`; Rev 2.2 does not provide a complete one-to-one migration table. At minimum:

- `confirmed_saved` may map to `EXECUTED` only when the committed financial transaction/receipt is verified; otherwise it requires reconciliation and must not be assumed executed.
- `expired` maps to `EXPIRED`.
- Old `rejected` records map to `REJECTED` only while preserving a known reason; do not invent a reason for legacy rows that did not store one.
- `pending_review` and `needs_clarification` require a defined mapping using the old payload/clarification metadata; do not assume that a distinct `NEEDS_CLARIFICATION` lifecycle state remains in the new model.
- `matched_existing` requires explicit handling against the new `POSSIBLE_DUPLICATE` annotation and `DUPLICATE_CONFIRMED` rejection reason; do not silently reinterpret an unverified match as a confirmed duplicate.

No persisted-state migration is authorized by this proposal. The migration table, handling of missing legacy metadata and tests remain a pre-implementation OPEN item.

## A12. Update required validation tests

Add or replace tests so ADR-074 includes, at minimum:

1. `DISABLED` is default; the Manifest Receiver is actually disabled before
   opt-in and after disabling the feature.
2. Receiver is re-enabled only after active-mode opt-in and the relevant
   permission is granted, including after restart/update/restore.
3. `READ_SMS`-only enables eligible Backfill only; `RECEIVE_SMS`-only enables
   live intake only; a missing permission blocks its corresponding capability.
4. No Paste/Share/Manual SMS Import/Notification Listener/Bank API fallback
   exists in SMS V1.
5. Ingress normalization occurs locally before mode routing; Custom mode
   requires selected-keyword match before the Financial Relevance Gate;
   Automatic mode uses the system gate without a user-keyword prerequisite.
6. Financial Relevance Gate runs before retention or AI; `NOT_RELEVANT` and
   `CUSTOM_KEYWORD_MISS` do not create one persistent row per message.
7. Only relevant outcomes and relevant negative/informational financial
   classifications create ProcessedMessage metadata; no Raw body/excerpt is
   stored in that row.
8. Receiver `onReceive()` does not run lengthy parsing, AI, network calls or
   financial logic; processing is durable/recoverable after process death.
9. Receiver and Backfill processing the same resolved source occurrence
   concurrently create one occurrence and one Candidate per Event span.
10. Sender/body/time canonicalization is identical across Receiver and
    Backfill; HMAC does not include sourceMessageId, SIM/subscription ID or
    processing time.
11. Same sender/body with a different canonical timestamp does not get
    collapsed automatically.
12. Two independent Inbox rows with the same fingerprint remain distinct
    occurrences when source evidence establishes separate rows. This test is
    BLOCKED until the uniqueness-key conflict in A6-01 is resolved.
13. HMAC-key loss after Restore may cause reprocessing but cannot create a
    duplicate financial effect.
14. `CandidateCorrectionAudit` requires explicit consent, contains no Raw SMS
    or Masked Excerpt, does not create/update templates, is excluded from
    Android Auto Backup, and can be revoked/deleted without changing confirmed
    finance.
15. Masked Excerpt uses a key separate from HMAC, is field-encrypted, excluded
    from backups/sync/logs/analytics/crash reports, and is omitted when
    reliable redaction is not possible.
16. Local/Cloud AI is not invoked before Drift-backed attempt persistence;
    Cloud AI is not invoked without a separate approved decision and consent.
17. AI timeout, transport failure, malformed response and validation
    rejection cannot create a financial write; `INCOMPLETE` goes to Manual
    Clarification and is not AI-eligible.
18. Credit Card, Refund and Reversal are review-only until their specialized
    financial domain paths are proven.
19. Pending/Failed/Declined messages cannot create a Posted financial
    mutation; `reversal` is eventKind, not eventStatus.
20. Event contract validates `eventKind`, `eventStatus`, `direction`,
    `instrumentKind` and `amounts[]`; a financial command requires one
    unambiguous `transaction_amount`.
21. Crash during confirmation reconciles by the same `operationId`; no second
    operation is created while outcome is unknown.
22. `Delete SMS Data` removes eligible SMS artifacts but preserves confirmed
    transactions and necessary idempotency receipts/tombstones.
23. Pilot diagnostics are initiated by the user, previewed and sanitized;
    there is no silent upload or automatic SMS-content analytics.
24. A `configurationVersion` change invalidates checkpoint reuse for the new
    profile; historical rescan occurs only after explicit `Rescan from date`
    user action.
25. Phase ordering is tested: `AUTOMATIC_DETECTION` before
    `CUSTOM_KEYWORD_FILTER`.
26. Large Inbox, bounded paging, memory/battery, process death, OEM background
    restrictions, settings-version changes and explicit rescan are tested.

## A13. Preserve explicit Open Decisions

Do not close the following questions by wording alone:

- AI Provider: Local-only or optional Cloud AI; evaluate local feasibility first.
- ATM mapping: detected-only or a later explicit user choice between supported Cash Transfer/Expense.
- Historical Backfill window and whether Backfill is required for core functionality.
- Candidate, ProcessedMessage, Masked Excerpt and CandidateCorrectionAudit retention periods/TTL.
- Transport retry count, timeout and backoff.
- Custom vocabulary count/length and duplicate handling limits.
- Google Play eligibility evidence and actual Permissions Declaration decision.
- HMAC key rotation and same-device key-version overlap.
- Financial event types allowed to dispatch after their domain paths and tests are proven.

---

# Part B — AI Architecture Amendment Proposal

Target file: `docs/01-architecture/AI Architecture.md`

## B1. Update the header and normative references

Keep the file as an architecture reference, not a claim of completed implementation. Add Revision 2.2 as the product-level SMS V1 scope reference, while keeping ADRs as the technical decision references.

### Proposed header text

```text
# Wafferly — AI Architecture (Canonical Reference)

Status: Architecture reference; implementation is not yet complete
Date: 2026-12-06
Canonical project path: docs/01-architecture/AI Architecture.md
Product scope reference: WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06
Normative SMS/persistence references: ADR-074 and ADR-075
Related operation-idempotency reference: ADR-067 (retain its current status)

ADR-067 remains `Proposed → Implementation`; listing it here records a
cross-reference and does not change its acceptance or implementation status.

Revision 2.2 defines the owner-confirmed SMS V1 product boundaries and
sequencing. This architecture reference summarizes those boundaries; it does
not itself authorize implementation or replace the ADR acceptance process.
If an older paragraph conflicts with an owner-confirmed SMS V1 product
boundary, update it through the ADR/document alignment process before treating
that older paragraph as current.
```

## B2. Replace §1 — Goals and boundaries / required workflow

```text
Wafferly uses AI to help understand financial inputs; AI does not establish
financial truth. SMS and Voice are separate input adapters. The SMS V1
adapter reads only through Android Inbox/Receiver permissions and, if
approved, Inbox Backfill. Paste SMS, Share-to-Wafferly, Manual SMS Import,
Notification Listener and Bank API are not SMS V1 channels or fallbacks.

SMS workflow:

Android Inbox / Receiver or approved Backfill
    -> acquire minimal source envelope and normalize locally in memory
    -> privacy-mode router
       DISABLED -> stop
       CUSTOM_KEYWORD_FILTER -> selected-keyword match required
       AUTOMATIC_DETECTION -> system financial screening
    -> Financial Relevance Gate
    -> eligible/relevant source HMAC + durable ProcessedMessage occurrence intake
    -> deterministic Parser / Provider Registry (per Event)
    -> event validation and negative guards
    -> AI only for NO_MATCH / NO_ROUTE + STRONG_FINANCIAL, after Drift-backed
       AI-attempt persistence is ready
    -> Event Draft(s) / Drift Review Queue
    -> explicit user review and confirmation
    -> event-specific supported domain ingress
    -> FinancialOperationEngine
    -> atomic Drift/SQLite persistence

For `CUSTOM_KEYWORD_FILTER`, the selected-keyword match is required before
Financial Relevance Gate; `CUSTOM_KEYWORD_MISS` is not sent to the parser/AI
and does not create a per-message persistent row. For `AUTOMATIC_DETECTION`,
there is no user-keyword prerequisite. `NOT_RELEVANT` content is discarded
after local screening; relevant negative/informational classifications may
persist metadata without body and are never AI override candidates.

Voice remains a separate adapter using its own source/intent handling. It may
share suitable understanding contracts and financial boundaries, but this
SMS V1 reference does not authorize Paste/Share SMS ingestion.

Only FinancialOperationEngine may create authoritative financial effects.
Adapters, deterministic parsers, AI providers, review UI and controllers do
not write Transactions, Ledger Entries, balances or other financial truth.
```

## B3. Replace §2 — Hybrid understanding strategy

```text
- Deterministic, validated Provider Templates/Regex are the first path for
  known provider formats.
- AI is included in SMS V1, but executable AI integration is deferred until
  after the Hive-to-Drift migration and the required Draft/Review/ProcessedMessage
  persistence is ready.
- Before Drift, allowed work is limited to versioned contracts, Pure Dart
  parsing, fixtures, evaluation methodology, non-persistent tests and privacy
  disclosures. No AI SDK, executable Provider, Runtime, Cloud call or
  executable Backend/Proxy is permitted before Drift.
- After Drift and only after durable ProcessedMessage, AI-attempt, Draft and
  Review persistence/recovery are ready, AI may propose Event Drafts.
- AI eligibility is limited to `NO_MATCH` or `NO_ROUTE` with `STRONG_FINANCIAL`
  evidence and no negative guard. `INFORMATIONAL`, `NEGATIVE_EVENT`,
  `AMBIGUOUS` and `INCOMPLETE` are not AI-eligible; `INCOMPLETE` remains
  Manual Clarification in the initial V1 scope.
- AI output remains subject to deterministic validation, event semantics,
  negative guards and explicit user review.
- Local/on-device feasibility is evaluated first on supported Android devices
  and Egyptian Arabic/English test cases. Do not assume a local model exists
  or meets quality/performance requirements on every device.
- The AI Provider choice is OPEN. Cloud AI is not pre-approved; it requires a
  separate decision, explicit revocable consent, minimization, secure
  server-side mediation and review of retention/training/human-access/
  processing-location/Data Safety terms. Bounded transport retries must be
  persisted; semantic model responses are not automatically retried.
- AI cannot read or write financial persistence, invoke FinancialOperationEngine
  directly, select the final account by itself, bypass validation or create
  financial effects.
- Persist AI attempt state before invocation and outcome afterward in Drift.
  Do not execute a persistent AI call that cannot be recovered after process
  interruption. A semantic response is not retried; bounded transport retry
  remains subject to a separately accepted policy.
```

## B4. Amend §3 — Canonical Financial Draft and provenance

Add:

```text
For SMS V1, `originChannel` represents the Inbox/Receiver SMS source only.
Voice is a separate adapter. `manual_paste` must not be used as an SMS V1
source or as a fallback to rejected/denied SMS permissions. Ordinary manual
transaction entry is a separate Wafferly financial-entry workflow.

The source identity, Candidate identity and financial operation identity are
separate:
- sourceMessageId: local Inbox lookup identifier when available;
- messageFingerprint: HMAC of normalized sender, canonical timestamp and
  normalized body;
- sourceOccurrenceKey: local occurrence identity for distinct source rows;
- candidateId/candidateNaturalKey: one event Draft and its stable source key;
- operationId/idempotency identity: the confirmed financial command and its
  retry-safe execution identity.

The SMS Event Contract uses:
- `eventKind` (initial list: purchase, atm_withdrawal, fee, transfer, refund,
  reversal, installment, credit_card_payment, cash_deposit, unknown);
- `eventStatus` (`pending`, `posted`, `failed`, `declined`, `unknown`);
- `direction` (`outflow`, `inflow`, `unknown`);
- `instrumentKind` (bank_account, debit_card, credit_card, prepaid_card,
  wallet, cash, unknown);
- `amounts[]` with Exact Money `value`, currency, role and evidence.

`reversal` is an `eventKind`, never an `eventStatus`; do not retain the old
`reversed` status. One clear `transaction_amount` is required for a financial
command. Direction does not by itself determine `transactionType` or ledger
accounting effect.
```

Do not allow parser confidence, model output or source provenance to become
financial operation semantics.

## B5. Replace §4 — Draft lifecycle

Use the Revision 2.2 lifecycle:

```text
PENDING_REVIEW
CONFIRMING
EXECUTED
DOMAIN_REJECTED
EXECUTION_FAILED_NO_EFFECT
EXECUTION_OUTCOME_UNKNOWN
REJECTED
EXPIRED
```

Document the distinct meanings of the three execution outcomes. In particular,
`EXECUTION_OUTCOME_UNKNOWN` locks the financial snapshot and `operationId`
until reconciliation. Do not permit editing or creating a new operation while
commit outcome is unknown.

Also document:

- `USER_CORRECTED` is correction metadata, not a Candidate lifecycle state.
- `POSSIBLE_DUPLICATE` is an annotation.
- `UNSUPPORTED_FINANCIAL_ACTION` is dispatch eligibility.
- `REJECTED` stores a controlled reason: `INCORRECT_EXTRACTION`,
  `UNSUPPORTED_ACTION`, `IGNORED_BY_USER`, `DUPLICATE_CONFIRMED` or
  `ALREADY_HANDLED_EXTERNALLY`; quality metrics must keep these distinct.
- Unsupported actions do not show a Financial Confirm action.

If old `confirmed_saved` or other legacy state names exist in code or stored
data, do not silently rename them. The old ADR states (`pending_review`,
`needs_clarification`, `confirmed_saved`, `rejected`, `matched_existing`,
`expired`) have no complete one-to-one migration table in Rev 2.2. Define and
test the mapping before any persisted-state migration: `confirmed_saved` may
map to `EXECUTED` only after transaction/receipt verification; `expired` maps
to `EXPIRED`; and other states/reasons require metadata-aware reconciliation.
Do not invent a rejection reason or silently convert `matched_existing` to a
confirmed duplicate. This migration mapping remains OPEN.

## B6. Replace §5 — Provider Registry and learning

Retain deterministic, validated team-authored Provider Templates. Remove the
V1 personal-template learning/promotion path and insert:

```text
CandidateCorrectionAudit is an optional explicit-consent, local-only
correction record, persisted in Drift after migration. It may support
Candidate detail comparison, local aggregate quality summaries and a
user-initiated, previewed, sanitized Pilot export. It contains no Raw SMS,
sender/body, Masked Excerpt or full account/card numbers. It is excluded from
Cloud Sync and Android Auto Backup/default external backups. It is not a
learning system, does not train a model, does not create/update/promote Parser
Templates, and is not synced or shared automatically. Consent may be declined
or revoked; deletion of the Audit does not alter the Candidate or confirmed
financial transaction.

User-taught Parser Template UX and cross-user template learning/sharing are
out of scope for SMS V1.
```

## B7. Replace §6 and §7 — Privacy, excerpt protection and fingerprint rules

Align the architecture reference with ADR-074 A5–A8 and preserve these exact
rules:

- Raw SMS body is memory-only. Never persist it in ProcessedMessage, Draft,
  logs, analytics, crash reports, Cloud Sync or backups.
- Persist ProcessedMessage metadata only after mode/relevance screening, or
  after deterministic classification as a relevant negative/informational
  financial event. `NOT_RELEVANT` and `CUSTOM_KEYWORD_MISS` do not create one
  persistent row per message.
- `CandidateCorrectionAudit` is explicit-consent, local-only, stored in Drift
  after migration, excludes Raw SMS/Masked Excerpt, and is excluded from
  Android Auto Backup/default external backups.
- `Masked Excerpt` is derived sensitive data: redact card/account numbers,
  IBAN, phone numbers, identifiers, OTP and unnecessary numeric references.
  If reliable masking is not possible, omit the excerpt. Encrypt at field level
  with a key separate from HMAC, protected by Android Keystore. Keep it local,
  short-lived and excluded from Cloud Sync, Auto Backup, logs, analytics,
  crash reports and automatic Pilot export. Exact TTL remains OPEN.
- HMAC material is normalized sender + canonical timestamp (`DATE_SENT` when
  valid, otherwise `DATE`) + normalized body; use HMAC-SHA-256 and a local
  Keystore key with `hmacKeyVersion`.
- `sourceMessageId`, SIM/subscription ID and processing time are not HMAC
  material. Source row identity is separate from cryptographic fingerprint.
- Receiver and Backfill must resolve to the same source occurrence before
  duplicate intake is ignored. Timestamp mismatch requires source correlation.
- HMAC-key loss after Restore may cause reprocessing; financial operation
  identity and durable receipts remain the final no-duplicate-effect boundary.
- `Delete SMS Data` is separate from `DISABLED` and must preserve confirmed
  financial truth and required receipts/tombstones.

**Open specification conflict:** Rev 2.2 §9.2 specifies ProcessedMessage
uniqueness on `(hmacKeyVersion, messageFingerprint)`, while §10.2 requires
separate occurrences for independent Inbox rows with the same fingerprint.
Those requirements need a two-level identity model or another explicitly
validated schema resolution. Do not copy the conflicting unique key into this
architecture reference as if the occurrence requirement were already met.
See ADR-074 A6-01; the schema option there is a proposal, not an approved
implementation decision.

## B8. Replace §8 — Platform/release constraints

```text
- SMS V1 uses Android Inbox/Receiver permissions as its sole SMS ingestion
  channel. No Paste/Share/Manual SMS Import or alternate SMS-ingestion
  mechanism is available as a fallback.
- DISABLED is the default; the Manifest Receiver is actually disabled until
  explicit opt-in to an active mode and the relevant Android permission is
  granted. Disabling also cancels SMS work and blocks reads through an internal
  guard; the receiver must not silently reactivate after restart/update/restore.
- Implementation sequence is D1 `AUTOMATIC_DETECTION` after DISABLED, then
  D2 `CUSTOM_KEYWORD_FILTER`; do not present the latter as concurrent with the
  first Receiver rollout.
- `configurationVersion`/`processingProfileVersion` is incremented when mode
  or keyword rules affecting eligibility change. Checkpoints are profile-bound;
  a historical reprocess requires an explicit `Rescan from date` action.
- READ_SMS and RECEIVE_SMS have separate capability boundaries. Do not use an
  ungranted permission and do not claim Backfill/live intake when its required
  permission is absent.
- Submit the applicable SMS-based money-management Permissions Declaration
  with the first Closed Testing build that includes the actual Receiver and
  permissions. Approval is not guaranteed.
- Denial or unresolved permission eligibility is a launch risk to escalate to
  the Project Owner, not permission to create a Paste/Share/Notification
  Listener/Bank API workaround.
- The build, declaration, prominent disclosure, consent and Data Safety
  responses must describe the actual implementation accurately.
```

## B9. Replace §9 — Required implementation gates

Separate the gates explicitly:

**A. Drift Cutover**
- Drift is the authoritative local store for the migrated SMS/draft paths.
- No SMS Draft, ProcessedMessage or AI-attempt persistence uses Hive.
- Inventory identifies which app domains have and have not migrated; do not
  claim a complete app cutover if only selected paths migrated.
- Migration, read/write, recovery and relevant database tests pass.

**B. AI Readiness**
- Drift-backed ProcessedMessage, Draft/Review and AI-attempt persistence is
  recoverable.
- AI output contract is versioned and field-level validated.
- Provider, consent, privacy, retention and transport retry boundaries are
  documented.
- Timeout, transport failure, malformed response, unsupported model and
  validation rejection tests pass.
- AI has no database or financial write authority.

**C. Financial Save Readiness**
- Real Drift/SQLite UnitOfWork transaction is used.
- Required financial mutations and durable idempotency receipt/result commit
  in the same transaction.
- Stable operation identity, request fingerprint, replay and conflict
  semantics are enforced.
- Restart, crash, retry, concurrency, process interruption and restore tests
  pass.
- No financial writer bypasses FinancialOperationEngine.
- Each Event Type is opened separately only after its domain mapping and
  specialized operation are proven.

**D. SMS Intake/Android Readiness**
- Permissions, prominent disclosure, consent and mode transitions are tested.
- Disabled Receiver behavior, partial permission grant, Receiver/Backfill race,
  checkpoint/rescan, process death, OEM background restrictions and large
  Inbox behavior are tested.
- `onReceive()` performs only minimal validation/enqueue; no long parsing, AI,
  network access or financial execution occurs in the receiver callback.
- Fingerprint identity versus source-occurrence uniqueness is resolved and
  tested before intake implementation; the Rev 2.2 §9.2/§10.2 conflict is an
  explicit blocker until then.
- CandidateCorrectionAudit/Masked Excerpt backup exclusion, key separation,
  masking failure behavior and deletion/retention are tested.
- Legacy Draft lifecycle status migration is defined and tested before any
  persisted status conversion.
- Google Play declaration and outcome are handled as an independent release
  gate.

## B10. Replace §10 — Implementation status

Use an evidence-based status note:

```text
This file defines architecture only. It does not prove that the Android SMS
Receiver, Backfill, ProcessedMessage persistence, Draft/Review persistence,
AI Provider/Runtime, encrypted excerpt storage, Drift-backed UnitOfWork,
durable idempotency or event-specific financial dispatch has been implemented.
Implementation status must be verified against the current repository HEAD,
source paths, symbols and tests. Where evidence is absent, status is
NOT VERIFIED; design documents and abstract interfaces are not proof of
runtime capability.
```

---

# Part C — Consistency checks after the amendments

The following disposition reflects the review of the exact current ADR-074,
AI Architecture reference and Revision 2.2 source text. It is a review status,
not an ADR acceptance:

| Area | Review disposition | Basis |
|---|---|---|
| SMS V1 channel / no Paste-Share fallback | ACCEPT | Owner-confirmed Rev 2.2 boundary; old ADR fallback text must be removed |
| AI belongs to V1, executable integration after Drift | ACCEPT | Owner-confirmed Rev 2.2 sequencing; implementation remains gated |
| SMS modes and initial rollout order | ACCEPT | DISABLED default; D1 Automatic Detection, then D2 Custom Keyword Filter |
| Event contract (`eventKind`, `eventStatus`, `direction`, `instrumentKind`, `amounts[]`) | ACCEPT WITH CHANGE | Current ADR/AI reference contain stale `reversed` status and underspecified fields |
| CandidateCorrectionAudit / no personal or cross-user template learning | ACCEPT WITH CHANGE | Add explicit-consent details and backup exclusion |
| Masked Excerpt privacy | ACCEPT WITH CHANGE | Add separate key, field encryption, strict masking and omit-on-uncertainty |
| HMAC material | ACCEPT | Sender + canonical timestamp + normalized body; source IDs/SIM not included |
| ProcessedMessage unique key vs duplicate source occurrences | OPEN — BLOCKER | Rev 2.2 §9.2 and §10.2 requirements conflict as currently keyed |
| Legacy Candidate status migration | OPEN | Rev 2.2 defines new states/reasons but no complete migration table from old ADR states |
| Credit Card SMS dispatch | ACCEPT WITH CHANGE / IMPLEMENTATION BLOCKED | Requires Generic Debt Core and specialist path; separate design gap remains |
| ADR status / Git registration | OPEN until owner acceptance | This proposal does not authorize canonical file replacement or registration |

The following checks should be performed before the amended ADR/reference is
presented for acceptance:

| Check | Required result |
|---|---|
| ADR-074 vs Revision 2.2 | No Paste/Share fallback; AI is V1 but executable integration after Drift; CandidateCorrectionAudit only; no personal/cross-user learning |
| AI Architecture vs ADR-074 | Same source-channel rules, lifecycle, AI timing, privacy and release gates |
| ADR-074 vs ADR-075 | No production persistence/save before Drift-backed atomic UnitOfWork and durable idempotency |
| ADR-074 vs ADR-067 | Stable logical operation identity and request fingerprint; replay/conflict/recovery semantics preserved |
| ADR-074 vs ADR-032 | Single debt position/financial truth; Credit Card dispatch requires Generic Debt Core and specialist path |
| Project Rules vs ADR-075 | Rule 66 must not continue to describe Supabase as current source of financial truth if Local-first remains the approved decision |
| Android Manifest/source | Actual Receiver and permissions remain unimplemented until the relevant implementation phase; no claim of completion |
| ADR registration | Do not mark ADR-074 accepted or update the canonical index until formal acceptance and registration |

## Blocking decisions and technical clarifications

### BLOCKER-01 — Fingerprint-group uniqueness versus distinct source occurrences

This is the principal specification inconsistency identified in this review.
The current Rev 2.2 §9.2 makes `(hmacKeyVersion, messageFingerprint)` unique
for each `ProcessedMessage`, while §10.2 requires separate independent Inbox
rows with the same fingerprint to remain separate occurrences. The proposal
therefore does not label the identity design ACCEPTED until a schema/correlation
resolution is chosen and tested. The two-level fingerprint-group / occurrence
option in A6 is recommended for a focused engineering spike only; it is not
an owner-approved new ADR decision.

### OPEN-02 — Legacy Candidate-state migration

ADR-074 currently uses `pending_review`, `needs_clarification`,
`confirmed_saved`, `rejected`, `matched_existing` and `expired`. Rev 2.2 uses
`PENDING_REVIEW`, `CONFIRMING`, `EXECUTED`, `DOMAIN_REJECTED`,
`EXECUTION_FAILED_NO_EFFECT`, `EXECUTION_OUTCOME_UNKNOWN`, `REJECTED` and
`EXPIRED`. No persisted-state migration should occur until an explicit mapping
exists, particularly for `needs_clarification`, `matched_existing` and old
`rejected` rows without a controlled reason.

### OPEN-03 — Candidate/ProcessedMessage/Audit/Excerpt retention

Rev 2.2 intentionally leaves exact retention windows/TTL open. Neither ADR-074
nor AI Architecture should invent a final duration. Preserve the requirement
for a short-lived Masked Excerpt, and block release/implementation freeze on
its TTL and the remaining metadata/audit retention decisions.

## Remaining items outside this amendment

These are not silently solved by updating ADR-074 or AI Architecture:

1. **Generic Debt Core contract:** define the shared command ingress, domain adapter contract, ownership of validations and specialist operation boundary; then show the Credit Card specialist path and tests.
2. **Rule 66 Local-first conflict:** update `Wafferly_Project_Rules.md` through its governance/change process; ADR-087 explicitly does not settle the Supabase-vs-Local-first authority conflict.
3. **ADR-067/ADR-075 implementation reconciliation:** confirm durable idempotency receipts and the financial effect are persisted in one Drift transaction, rather than sequential post-operation writes.
4. **Open product/operational decisions:** AI Provider, Backfill window, retention/TTL, HMAC key rotation, retry policy, vocabulary limits, ATM mapping and Google Play eligibility evidence.

## Proposed acceptance sequence

1. Resolve BLOCKER-01 (fingerprint/occurrence uniqueness) through a schema spike and an explicit decision; do not pretend the current two clauses are simultaneously implemented.
2. Define OPEN-02 legacy Candidate-state migration and preserve rejection reasons/metrics.
3. Review and accept/revise Part A (ADR-074 amendment text), retaining any open operational decisions as open.
4. Review and accept/revise Part B (AI Architecture alignment).
5. Resolve the separate Generic Debt Core design gap before any Credit Card SMS financial dispatch.
6. Resolve Rule 66 through the project-rules governance process.
7. Only then update canonical ADR files, Architecture Decision Log and ADR index. Preserve existing decision history and current acceptance statuses until the required approvals are explicit.
8. Implementation remains separately gated by Drift, AI Readiness, Android/SMS Intake and per-event Financial Save Readiness.

---

**Review conclusion (Review Revision 2):** ADR-074 and the AI Architecture reference are directionally alignable with Revision 2.2 through targeted amendments, but neither Part A nor Part B is ready for unqualified acceptance. The amendment text must correct the processing order, event contract, AI eligibility (including `INCOMPLETE`), privacy/backup/key requirements, checkpoint versioning, Candidate lifecycle/rejection reasons and legacy-state migration. Most importantly, the source specification itself has a blocking conflict between the ProcessedMessage unique key and the requirement to preserve distinct source occurrences with the same HMAC. That conflict is explicitly OPEN and must be resolved before final architecture acceptance or intake implementation. No implementation, ADR acceptance, Git change or registration is implied by this proposal.
