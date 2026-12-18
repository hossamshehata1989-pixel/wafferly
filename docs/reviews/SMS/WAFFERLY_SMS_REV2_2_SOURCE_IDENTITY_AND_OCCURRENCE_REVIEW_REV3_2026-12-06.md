# WAFFERLY — SMS V1 / Revision 2.2
# Source Identity & Occurrence Conflict — Focused Review Revision 3

**Date:** 2026-12-06  
**Document type:** Focused architecture review supplement to `WAFFERLY_SMS_REV2_2_ADR_ALIGNMENT_AMENDMENT_PROPOSAL_REVIEW_REV2_2026-12-06.md`  
**Scope:** Rev 2.2 §9.2 / §10.2 identity conflict; `MessageAnalysis`, `SourceOccurrence`, `Candidate`, Receiver/Backfill reconciliation, AI attempt ownership, HMAC rotation, Restore and duplicate review.  
**Review inputs:** Existing ADR Alignment Amendment Proposal — Review Revision 2, plus the Claude review text supplied by the Project Owner in the conversation on 2026-12-06.  
**Repository status:** No new repository inspection was performed for this focused supplement. The repository reference and HEAD recorded in Review Revision 2 are not re-verified here.

---

## 0. Governance and interpretation

This document is a **proposed review supplement only**. It is not an owner-approved ADR, not a replacement for SMS Rev 2.2, not a canonical schema decision, and not implementation authorization.

It refines the source-identity section of Review Revision 2 after the second-opinion review. It does not supersede unrelated sections of Review Revision 2.

### Status vocabulary

- **Source requirement:** a requirement recorded in SMS Rev 2.2 as represented in Review Revision 2.
- **Review conclusion:** an architectural conclusion from this review.
- **Proposed design:** a recommended resolution that still requires explicit owner acceptance and validation.
- **Open owner decision:** a product/scope choice that must not be silently closed by technical wording.
- **Validation required:** behavior that cannot be guaranteed from the document alone and needs a focused Android/SQLite/Drift test or device experiment.

### Main recommendation

Adopt the three-level conceptual model:

```text
MessageAnalysis  (content-level analysis, shared by equal fingerprints)
       1
       |
       +----< SourceOccurrence  (one distinct source appearance)
                        1
                        |
                        +----< Candidate  (one event from one occurrence)
```

The controlling rule is:

> **Analysis may be shared. Source occurrences and financial intentions must not be silently merged.**

No extra fingerprint-registry table is recommended at this stage: `MessageAnalysis` itself is the fingerprint-level record. A separate registry would add another join without adding a distinct identity, provided `MessageAnalysis` remains strictly content/fingerprint scoped.

---

# 1. Architectural verdict

**Approve the three-level direction, with changes to the proposed schema and reconciliation rules.**

| Layer | Identity represents | May be shared? | Must not be confused with |
|---|---|---:|---|
| `MessageAnalysis` | A normalized content fingerprint under a specific HMAC/fingerprint schema | Yes, by multiple occurrences | Inbox row or financial operation |
| `SourceOccurrence` | One distinct appearance in the source stream | No, not merely because content is equal | Fingerprint or receiver callback attempt |
| `Candidate` | One extracted event associated with one occurrence | No, not across distinct occurrences | AI analysis result or confirmed financial operation |

The three-level model resolves the conceptual conflict in Rev 2.2, but the exact source-linking guarantees remain conditional on Android source evidence. A fingerprint match alone is not proof that a Receiver callback and an Inbox row are the same occurrence.

## 1.1 Naming

Replace `ProcessedMessage` with `MessageAnalysis` in the proposed data model and in future architecture text where the entity actually represents fingerprint-level analysis state.

Do not perform a blind global rename in code or persisted data. Existing symbols, records and migrations must be inventoried separately before implementation is authorized.

## 1.2 No third fingerprint registry by default

`MessageAnalysis` owns the fingerprint uniqueness constraint and reusable analysis result. `SourceOccurrence` points to that analysis. A third `FingerprintIdentity`/registry table is unnecessary unless a later schema spike identifies a distinct lifecycle or retention requirement that cannot be represented safely by `MessageAnalysis`.

---

# 2. Proposed logical schema

The schema below is a review target for a Drift/SQLite spike, not approved SQL or migration code. Types and indexes must be verified against the actual Drift version and SQLite runtime used by Wafferly.

## 2.1 MessageAnalysis — fingerprint-level record

```text
MessageAnalysis
  id                         PK
  hmacKeyVersion             NOT NULL
  fingerprintSchemaVersion   NOT NULL
  messageFingerprint         NOT NULL
  analysisPipelineVersion    NOT NULL
  relevanceOutcome           NOT NULL
  deterministicOutcome       NULL
  aiOutcome                  NULL
  aiAttemptCount             NOT NULL DEFAULT 0
  aiAttemptState              NOT NULL
  needsReanalysis            NOT NULL DEFAULT false
  firstSeenAt                NOT NULL
  lastAnalyzedAt             NULL
  analysisPayloadVersion     NOT NULL

  UNIQUE(
    hmacKeyVersion,
    fingerprintSchemaVersion,
    messageFingerprint
  )
```

Responsibilities:

- Own the reusable content-level analysis result.
- Own the AI attempt counter and AI attempt/recovery state, because AI runs against the analysis before occurrence-specific Candidates are materialized.
- Store only permitted normalized/derived metadata. It must never store Raw SMS body, sender text, unmasked account/card numbers or a hidden copy of the message.
- Allow multiple `SourceOccurrence` records to reference the same analysis.
- Treat `hmacKeyVersion` and `fingerprintSchemaVersion` as separate version dimensions.

`MessageAnalysis` is not a financial ledger record and does not prove that a source occurrence has been resolved.

## 2.2 SourceOccurrence — source-appearance record

```text
SourceOccurrence
  id                         UUID PK   -- immutable internal occurrence identity
  currentAnalysisId          FK -> MessageAnalysis.id
  sourceProviderScope        NOT NULL
  sourceRowId                NULL
  receiverClaimId            NULL
  sourceDateMs               NULL
  sourceDateSentMs           NULL
  intakePath                 NOT NULL  -- RECEIVER | BACKFILL | RECONCILED
  linkState                  NOT NULL
  firstObservedAt            NOT NULL
  lastObservedAt             NOT NULL
  sourceLocatorEvidence      NOT NULL
  reconciliationState        NOT NULL

  INDEX(currentAnalysisId)
  INDEX(sourceRowId)
  UNIQUE(sourceProviderScope, sourceRowId)
    WHERE sourceRowId IS NOT NULL
  UNIQUE(receiverClaimId)
    WHERE receiverClaimId IS NOT NULL
```

The two partial unique indexes above are **illustrative constraints**. Their exact SQLite/Drift expression, namespace and migration behavior require a schema probe.

Key rules:

1. `SourceOccurrence.id` is the immutable internal identity. It is not changed when an external locator becomes available.
2. `sourceRowId` is a local source locator for lookup/reconciliation. It is not HMAC material and is not treated as a portable identity across provider restore/rebuild.
3. `receiverClaimId` is a local handle for one persisted receiver claim. A random UUID does not, by itself, deduplicate two separate deliveries of the same broadcast.
4. Do not use one mutable string field that changes from `rcv:<uuid>` to `row:<id>` as the authoritative occurrence identity.
5. Do not depend on a nullable member inside one ordinary composite UNIQUE key to enforce “one unlinked occurrence.” SQLite permits multiple NULL values in UNIQUE constraints. Use a non-null internal PK and explicit partial unique indexes for locators that are present.
6. `sourceProviderScope` must be defined narrowly enough to prevent accidental collisions between source namespaces, while avoiding unnecessary personal/device identifiers. Its exact composition remains a schema/security decision.
7. If the provider row ID is absent, the occurrence still has a non-null internal UUID. It remains unresolved; it is not silently equated to another occurrence because its content fingerprint matches.

### Link states (proposed controlled values)

```text
RECEIVER_CLAIMED
LINKED_TO_SOURCE_ROW
UNMATCHED
AMBIGUOUS_LINK
STALE
LOCATOR_CONTENT_CONFLICT
```

These are occurrence/link states, not Candidate lifecycle states. Final names and transition rules require approval.

## 2.3 Candidate — event-level record

```text
Candidate
  id                         UUID PK
  occurrenceId               FK -> SourceOccurrence.id
  analysisId                 FK -> MessageAnalysis.id
  eventLocator               NOT NULL
  eventSignature             NULL
  reviewState                NOT NULL
  dispatchEligibility        NOT NULL
  duplicateAnnotation        NULL
  operationId                NULL UNIQUE
  createdAt                  NOT NULL
  updatedAt                  NOT NULL

  UNIQUE(occurrenceId, eventLocator)
```

Responsibilities and constraints:

- One Candidate represents one event extracted from one specific occurrence.
- `eventLocator` must be stable across retries and must not be based on `eventIndex`, event ordering alone, or `templateVersion`.
- The locator should use a deterministic source-span anchor, such as normalized span boundaries plus a stable span digest, subject to validation for multi-event and Arabic/Unicode cases.
- If a parser upgrade cannot map an old locator to a new one deterministically, it must not silently create a second Candidate or mutate a confirmed Candidate. It must enter an explicit reanalysis/reconciliation path.
- `eventSignature` is only a similarity signal for duplicate review. It is not an operation identity, a unique key, an authorization to suppress a Candidate, or proof of financial equivalence.
- `operationId` belongs to the confirmed financial command lifecycle. Once confirmation begins, its snapshot and identity follow the existing operation-idempotency and unknown-outcome rules.

The `UNIQUE(occurrenceId, eventLocator)` constraint is the recommended Candidate natural key, subject to stable-locator tests. It avoids repeating the fingerprint in the Candidate key because the occurrence already references its analysis/fingerprint.

---

# 3. Identity and uniqueness rules

## 3.1 Fingerprint identity

The fingerprint key is:

```text
(hmacKeyVersion, fingerprintSchemaVersion, messageFingerprint)
```

This key prevents duplicate content analysis within the same key/schema version. It does **not** identify a unique Inbox row and must not be used as the unique key of `SourceOccurrence`.

## 3.2 Occurrence identity

The authoritative local identity is `SourceOccurrence.id`.

External source locators are evidence used to link an occurrence:

- Inbox row locator: `sourceProviderScope + sourceRowId`.
- Receiver claim locator: `receiverClaimId`.

The appearance of a row ID after initial receiver intake updates the occurrence's locator evidence; it does not replace the occurrence ID.

## 3.3 Candidate identity

The proposed natural key is:

```text
(occurrenceId, eventLocator)
```

The key must remain stable for the same event span across ordinary retries and repeated intake. Changes in parser/normalizer version must not silently create a new candidate identity.

## 3.4 Financial operation identity

`operationId` and the durable idempotency receipt protect retries of the same confirmed operation. They do not prevent a newly recreated Candidate after Restore from representing a financial event already saved under a different Candidate/operation identity.

Therefore the system needs a separate financial duplicate-review process. Do not claim that idempotency alone solves post-Restore re-ingestion.

---

# 4. Receiver and Backfill reconciliation

## 4.1 Desired outcome

When Receiver and Backfill refer to the same provably identified Inbox row, they must converge on one `SourceOccurrence` and one Candidate per stable event locator.

When distinct Inbox rows contain identical fingerprint material, the system must preserve distinct `SourceOccurrence` records and distinct Candidates. They may be annotated as possible financial duplicates, but must not be silently merged.

## 4.2 Proposed reconciliation sequence

1. Receiver intake creates or resumes a durable local `SourceOccurrence` using an immutable internal `occurrenceId` and a persisted `receiverClaimId`.
2. Eligible content is normalized in memory and mapped to a reusable `MessageAnalysis` fingerprint record. Raw SMS body remains memory-only.
3. If Backfill later finds an Inbox row and source evidence establishes that it is the same occurrence, it attaches the source-row locator to the existing occurrence in one transaction using compare-and-set/unique-constraint protection.
4. If exactly one compatible unresolved claim and one compatible row exist within the approved matching scope, linking may be considered only after the matching predicate is validated. The predicate must use more than “nearest timestamp” and must handle timezone, `DATE_SENT` fallback, sender normalization and provider-specific behavior.
5. If more than one claim or row is compatible, mark the set `AMBIGUOUS_LINK`; do not arbitrarily pair records.
6. If no compatible row appears within the approved reconciliation period, the claim becomes visible `UNMATCHED` rather than being silently deleted.
7. Distinct rows with equal fingerprints create separate occurrences, even though they share one `MessageAnalysis`.

### Critical limitation

If the Android Receiver supplies no stable source-row identifier and the provider exposes multiple indistinguishable rows with the same canonical sender, timestamp and body, content matching cannot prove which Receiver claim corresponds to which row. No schema can manufacture identity evidence that the platform does not provide.

The system must preserve ambiguity or use an explicitly approved provisional-intake behavior. It must not advertise guaranteed one-to-one Receiver/Backfill correlation in cases where the available source evidence cannot establish it.

## 4.3 Receiver claim UUID is not a duplicate detector

A random `receiverClaimId` is useful to recover and update a persisted claim. It does not deduplicate separate `onReceive()` invocations for the same message. If the platform redelivers a semantically identical broadcast and supplies no stable delivery identity, Wafferly must not claim exact deduplication at this layer.

Possible duplicates should remain reviewable. A later Backfill may add stronger row evidence, but a deterministic content match is not automatically a proof of source identity when multiple matches exist.

---

# 5. Candidate creation before source-row linking — open owner decision

Claude proposed allowing a deterministic Candidate to be created from the in-memory Receiver payload before a provider row is linked, while delaying AI until linking. This may prevent loss where a received SMS never appears in the Inbox provider, but it changes the trust and reconciliation boundary.

Two options remain:

| Option | Behavior | Benefit | Risk / consequence |
|---|---|---|---|
| **A — Strict linking first** | Do not persist Candidate or invoke AI until the occurrence is linked to an Inbox row. Keep only the minimal allowed claim/metadata. | Stronger source traceability; simpler same-row reconciliation. | A message absent from the provider may never become a Candidate. Requires a clear expiry/visibility policy and may constrain a RECEIVE_SMS-only path. |
| **B — Provisional deterministic Candidate** | Allow a deterministic, explicitly provisional Candidate under an immutable `SourceOccurrence.id`; defer AI until the source-link decision is resolved. | Can retain a supported event when provider row creation is delayed or absent. | Creates provisional Candidates that may later prove duplicated/ambiguous; requires non-silent reconciliation and UI lifecycle semantics. |

**Recommendation for this review:** keep Option A as the conservative default for the first implementation design, but do not close Option B as rejected. The owner must decide after the Android Receiver/Inbox timing experiment and after the Backfill/permission scope is settled.

If Option B is selected, the Candidate must visibly retain provisional provenance and must not become financially executable until its source/duplicate safeguards are defined. The design must also prove that no Raw SMS body is persisted merely to support delayed processing.

---

# 6. AI attempt ownership and analysis reuse

Move `aiAttemptCount` and AI attempt/recovery state to `MessageAnalysis`.

Rationale:

- AI eligibility is evaluated against message content and deterministic parser outcome before Candidate materialization.
- Multiple occurrences sharing one fingerprint may reuse the same content analysis and AI result.
- A Candidate is occurrence-specific; an AI attempt is not.

Required constraints:

1. Persist the AI attempt state in Drift before invoking AI, after the approved AI/Drift readiness gate.
2. A process restart must be able to distinguish not-started, in-flight/unknown, completed, transport-failed and validation-rejected outcomes according to the accepted AI state machine.
3. Do not retry a completed semantic response as if it were a transport failure.
4. Reusing an analysis result must not merge the Candidates of separate source occurrences.
5. AI output may produce event data/locators, but each occurrence gets its own Candidate linked to its own `SourceOccurrence.id`.
6. Candidate correction remains per Candidate. An edit to one occurrence's Candidate must not mutate the shared `MessageAnalysis` or another occurrence's Candidate.

The exact AI state enum, retry policy, timeout and transport semantics remain governed by the existing open decisions and must not be newly approved by this supplement.

---

# 7. Event locator stability and parser changes

`eventLocator` is the most sensitive part of the proposed Candidate natural key. A locator that changes with parser version or list order will create duplicate Candidates or prevent safe reconciliation.

Proposed requirements:

- It must be derived from stable source-span evidence, not `eventIndex` alone.
- It must support multiple events in one message.
- It must be deterministic across process restart and repeated parsing of the same normalized source.
- It must not contain Raw SMS text in persistent form.
- It must not use `templateVersion` as part of identity.
- A parser/normalization update must not silently remap an already reviewed or confirmed Candidate.
- If a locator mapping cannot be proven, preserve the old Candidate and create an explicit reanalysis/reconciliation item rather than silently creating or replacing a financial intention.

Candidate lifecycle/legacy-state migration remains a separate migration design. This supplement does not redefine the lifecycle states in Rev 2.2.

---

# 8. EventSignature and post-Restore financial duplicate review

## 8.1 Correct role of eventSignature

`eventSignature` is a candidate similarity signal derived from normalized financial attributes that are available and reliable, potentially including:

- instrument/account/card context;
- exact amount and currency;
- event kind and status;
- transaction time within a justified tolerance;
- external reference when present and validated.

Its exact canonical fields, cryptographic construction and matching thresholds remain open. Avoid using a plain hash of low-entropy sensitive fields as if hashing alone anonymizes them.

## 8.2 It is not a unique identity

Two legitimate transactions may share amount, currency, type and close timestamps. A reference may be absent. Therefore:

- `eventSignature` must not be a unique financial key.
- It must not automatically delete or suppress a Candidate.
- It must not automatically merge two confirmed transactions.
- It must not replace `operationId`, a ledger transaction ID or a durable receipt.
- A match produces `POSSIBLE_DUPLICATE` or an equivalent review annotation, not a financial mutation.

## 8.3 Restore behavior

After restore/key loss, a newly computed HMAC may not match the old `MessageAnalysis`. A newly created Candidate may also receive a new Candidate ID and a new operation ID if the user later confirms it.

The correct safeguards are layered:

1. Reconcile by a still-valid source-row locator where source evidence proves continuity.
2. Reuse a prior occurrence/analysis link only when the evidence supports it.
3. Compare a newly detected Candidate against confirmed financial records using the approved duplicate-review process.
4. Flag plausible matches for user review; do not claim that `operationId` alone protects against a newly generated intent.
5. Do not suppress a genuine second transaction merely because its financial attributes resemble a prior transaction.

A missing HMAC key may cause reprocessing. The system must disclose this limitation in its internal architecture guarantees and test the duplicate-review path.

---

# 9. HMAC key rotation and fingerprint schema evolution

## 9.1 Separate version dimensions

Keep these independent:

- `hmacKeyVersion`: identifies the local cryptographic key used for HMAC.
- `fingerprintSchemaVersion`: identifies the frozen canonicalization/encoding contract used to create HMAC input.
- `analysisPipelineVersion`: identifies parser/analysis behavior that may evolve without changing source fingerprint identity.

Do not increment the fingerprint schema version just because the Parser or AI pipeline changes.

## 9.2 Frozen fingerprint canonicalization

Freeze a versioned canonicalization contract for the HMAC input. It should specify, test and document at least:

- Unicode normalization form and Arabic/combining-mark behavior;
- whitespace normalization;
- treatment of directional marks/bidi controls;
- sender normalization;
- timestamp selection: valid positive `DATE_SENT`, otherwise `DATE`;
- unambiguous length-prefix encoding or equivalent;
- exact byte encoding before HMAC.

The exact normalization rules must be validated against Arabic and English fixtures and Receiver/Backfill source values. Parser normalization may evolve independently; it must not silently change the frozen fingerprint canonicalization.

## 9.3 Rotation behavior

- A new HMAC key version may create a new `MessageAnalysis` for the same content.
- A known, linked source occurrence must not become a new `SourceOccurrence` merely because the HMAC key changed.
- Reconciliation should locate the existing occurrence through validated source-row evidence before treating the new fingerprint as a new source appearance.
- A Candidate already reviewed or confirmed must not be silently rewritten because a new analysis row exists.
- Same-device key-version overlap/retention and cleanup policy remain open.
- If the key is lost after Restore, the old HMAC cannot necessarily be recomputed. Do not pretend a new HMAC can be matched to the old one without another retained source link or user-visible reconciliation path.

---

# 10. Backfill, checkpoint and late-arriving rows

`_id` may be a useful local scan cursor when the provider supports it, but it must not be treated as a portable occurrence identity or guaranteed stable across Restore/provider rebuild.

The Backfill design should separate:

- **scan progress:** where the next provider query resumes;
- **source identity:** which provider row is represented by a `SourceOccurrence`;
- **processing profile:** which mode/keyword/configuration version allowed the row to be processed;
- **event identity:** which Candidate locator represents each event span.

Proposed behavior for validation:

1. Persist scan progress separately from occurrence identity.
2. Use bounded paging and an overlap/rescan strategy to catch provider rows inserted late or returned out of expected order.
3. Bind checkpoints to the relevant `configurationVersion`/`processingProfileVersion`.
4. A configuration change must not silently rewrite existing Candidates; historical reprocessing requires the explicit user-started `Rescan from date` flow specified by the product design.
5. A rescan reuses validated source occurrence/event identity; it must not create duplicates only because the profile version changed.
6. If a row appears outside the overlap range or provider ordering changes, the recovery behavior must be explicit. Do not claim no-miss guarantees until tested on target Android devices and provider implementations.
7. After Restore or provider database rebuild, assume row IDs may need re-correlation; do not treat prior `_id` values as globally immutable.

The exact cursor, overlap duration, backfill range, READ_SMS requirement and restore behavior remain open decisions.

---

# 11. Concurrency and SQLite/Drift constraints

The proposed runtime flow should route intake writes through a single `IntakeCoordinator` boundary. This is an architectural coordination point, not proof that multiple Android callbacks/isolates are automatically serialized.

Required safeguards:

- Use Drift/SQLite transactions for the create/find/link operations that must be atomic.
- Use unique indexes/constraints as final race barriers, not in-memory checks alone.
- Use insert-or-ignore/upsert/compare-and-set semantics only where the conflict behavior is explicitly defined.
- Define what happens when two workers create the same fingerprint analysis concurrently.
- Define what happens when Receiver and Backfill attempt to attach the same source row concurrently.
- Do not assume Drift isolates serialize all relevant operations without a dedicated test.
- Test multi-isolate and process-restart behavior on the exact Drift/SQLite setup selected by the project.

**Validation status:** multi-isolate serialization and the exact source provider correlation behavior are NOT VERIFIED by this supplement.

---

# 12. Duplicate review and no-silent-merge policy

The following conditions should lead to a duplicate review annotation or reconciliation state, not automatic merging:

1. Two distinct Inbox rows share one `MessageAnalysis` fingerprint.
2. Two different fingerprints produce similar `eventSignature` values.
3. A post-Restore Candidate resembles a confirmed transaction.
4. Claim count and compatible Inbox row count do not match.
5. A source row ID appears to have been reused or its content no longer agrees with prior locator evidence.
6. A parser update finds an event span that cannot be mapped to an existing Candidate with confidence.
7. The same source content arrives through separate receiver claims without a stable provider identity.

The only safe occurrence convergence is when source evidence establishes that two intake paths refer to the **same source row occurrence**. Similar content is insufficient.

Any final “already handled” or `DUPLICATE_CONFIRMED` outcome must follow explicit user review or a separately approved authoritative matching rule. A `POSSIBLE_DUPLICATE` annotation is not itself a financial action.

---

# 13. Required test matrix for the focused schema spike

| # | Scenario | Expected result |
|---:|---|---|
| 1 | Same provably identified Inbox row processed by Receiver then Backfill | One SourceOccurrence; one Candidate per stable event locator; one reusable MessageAnalysis |
| 2 | Same row processed concurrently by Receiver and Backfill | Same result as #1; database constraints prevent duplicate occurrence/candidate rows |
| 3 | Two distinct Inbox rows with identical HMAC inputs | One MessageAnalysis; two SourceOccurrences; separate Candidates; duplicate review only where financially plausible |
| 4 | Two separate Receiver callbacks with identical payload and no stable delivery ID | No false claim of exact deduplication; ambiguous/duplicate handling is visible and tested |
| 5 | One receiver claim and one compatible Inbox row | Link only if the matching predicate proves a unique compatible mapping |
| 6 | Multiple claims and multiple indistinguishable rows | AMBIGUOUS_LINK; no arbitrary pairwise mapping or silent deletion |
| 7 | Claim receives no matching row by the configured deadline | Visible UNMATCHED state; no silent disappearance |
| 8 | Same local `_id` after Restore but content differs | Locator conflict/reconciliation; never overwrite prior occurrence evidence silently |
| 9 | `_id` changes after Restore but content is similar | No automatic identity claim based only on similarity; duplicate review/reconciliation path |
| 10 | HMAC key rotation with a still-linked row | New analysis version may be created; existing SourceOccurrence and reviewed Candidate identities are preserved |
| 11 | HMAC key lost after Restore | Reprocessing may occur; candidate-to-financial duplicate review flags plausible matches without auto-merging |
| 12 | Parser/AI pipeline version changes | No silent Candidate duplication or mutation; explicit reanalysis path |
| 13 | Fingerprint canonicalization version changes | Explicit schema-version behavior; no silent assumption that old/new fingerprints are equal |
| 14 | Same Candidate locator parsed repeatedly | One Candidate due to `(occurrenceId, eventLocator)` uniqueness |
| 15 | Two real purchases with same amount/currency/type and close times | Both remain distinct unless authoritative evidence confirms one is already handled |
| 16 | Multi-event SMS | Separate stable event locators and Candidates; event ordering alone is not identity |
| 17 | Multi-SIM/source namespace behavior | No accidental merging; source namespace semantics verified; SIM ID remains excluded from HMAC |
| 18 | Late-arriving old-dated Inbox row | Overlap/cursor strategy discovers it or exposes a documented gap; no unverified no-miss claim |
| 19 | Configuration version changes and explicit Rescan | Existing Candidates are not duplicated solely due to config version; explicit rescan is auditable |
| 20 | Two isolates create the same analysis/occurrence/candidate concurrently | Constraints and transactions produce the intended single/shared result or explicit conflict state |
| 21 | Crash during Receiver claim persistence/linking | Restart recovers a consistent claim/occurrence state without losing raw-body privacy |
| 22 | AI attempt shared by two occurrences with same analysis | AI attempt count belongs to MessageAnalysis; each occurrence still gets its own Candidate |

Tests involving provider row IDs, Receiver timing, provider row creation, `_id` stability, dual-SIM behavior and post-Restore provider behavior must run on physical Android devices or a sufficiently representative provider test environment. They cannot be marked passed from schema-level unit tests alone.

---

# 14. Decisions still required from the Project Owner

These are not closed by Claude's review or by this supplement.

| Decision | Recommended default for review | Why it remains open |
|---|---|---|
| D1 — Candidate before Inbox-row link | Strict linking first for initial design; keep provisional deterministic Candidate as an alternative | Affects message loss, source traceability and RECEIVE_SMS-only capability |
| D2 — UNMATCHED deadline | Define only after receiver/provider timing experiment; make unresolved state visible | Arbitrary timeout may expire a delayed provider row or retain claims indefinitely |
| D3 — Backfill scope | Do not assume Backfill is either required or removed | Determines READ_SMS requirement, historical coverage and reconciliation capability |
| D4 — Restore identity | Require source evidence; otherwise use visible duplicate review, not automatic content matching | `_id`, provider contents and HMAC key may change independently |
| D5 — HMAC key-version overlap | Retain/reconcile old key version only under an explicit security/retention policy | Affects whether the same content can reuse old analysis during rotation |
| D6 — Fingerprint canonicalization specification | Freeze only after fixtures and exact byte-level test vectors are approved | Arabic/Unicode/bidi/whitespace behavior affects deduplication correctness |
| D7 — Source provider namespace | Define the minimum scope needed for unique row locators | Must avoid false collisions without introducing unnecessary identifiers |
| D8 — Ambiguous link UX | Show a non-destructive review/diagnostic state; do not silently merge | Needed when claims and Inbox rows cannot be paired one-to-one |

No answer is inferred from the fact that SMS Rev 2.2 records the product-level intake scope. In particular, Backfill/READ_SMS and provisional Candidate behavior remain explicit owner decisions until the source specification or a separate owner decision closes them.

---

# 15. Proposed amendment instructions for Review Revision 2

For the focused identity section only, use this supplement as the proposed replacement for the earlier A6-01 schema option in Review Revision 2:

1. Replace `ProcessedMessage` with `MessageAnalysis` where the entity is fingerprint-level analysis state.
2. Keep `MessageAnalysis` unique on `(hmacKeyVersion, fingerprintSchemaVersion, messageFingerprint)`.
3. Add `SourceOccurrence` as a distinct entity with immutable internal UUID identity and separately tracked source locators.
4. Do not use a mutable `sourceOccurrenceKey` string that changes from receiver UUID to Inbox row ID as the primary identity.
5. Link `Candidate` to `SourceOccurrence` and the specific `MessageAnalysis` used to derive it.
6. Use `(occurrenceId, eventLocator)` as the proposed Candidate natural key, only after stable-locator tests.
7. Move AI attempt count/state to `MessageAnalysis`.
8. Treat `eventSignature` as duplicate-review evidence only, never as a financial identity or auto-merge key.
9. Replace the old post-Restore idempotency claim with layered source reconciliation plus financial duplicate review.
10. Preserve all unresolved owner decisions in Section 14; do not silently close them in ADR-074 or AI Architecture.

The above are proposed document amendments, not changes already made to ADR-074, AI Architecture or the product specification.

---

# 16. Final review conclusion

The three-level model is the recommended architecture:

```text
MessageAnalysis  -> reusable content analysis and AI attempt state
SourceOccurrence -> immutable identity for each source appearance
Candidate        -> event-level financial intention for one occurrence
```

The key correction over the earlier proposal is that **the occurrence identity must remain stable while source locators are attached or reconciled**. An Inbox row ID and a Receiver claim are evidence/locators, not interchangeable primary identities.

The key correction to Claude's Restore point is that `eventSignature` can help discover possible duplicates, but it cannot guarantee that a newly detected Candidate is the same financial operation as a prior one. The user must not lose a legitimate second transaction due to an over-aggressive duplicate matcher.

The key unresolved platform limitation is that exact Receiver-to-Inbox correlation cannot be guaranteed when Android provides no stable shared identifier and multiple source rows are indistinguishable by the available fields. The architecture must preserve this uncertainty rather than inventing identity.

**Disposition:** Approve the three-level direction as the preferred design for further review; do not approve the exact schema, provisional Candidate behavior, Backfill/READ_SMS scope, retention/timeout, key-rotation policy or implementation until the open decisions and validation tests are closed.

**No repository, ADR, product-specification or code change is authorized by this document.**
