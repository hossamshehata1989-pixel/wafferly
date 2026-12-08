# IFUP & Voice Input — Owner Decision Log

**Record ID:** WAF-IFUP-VOICE-DECISIONS  
**Document type:** Supplemental owner decision register  
**Status:** Living log — not a replacement for an ADR  
**Created:** 2026-12-09  
**Last updated:** 2026-12-09  
**Recorded branch:** `feature/drift-cutover`  
**Baseline reviewed before this document commit:** `a9516df0971c88dd520317c49546f973e5e531fb`

---

## 1. Purpose and authority

This file records the owner decisions, working agreements, implementation boundaries, and unresolved questions discussed for the Input Financial Understanding Pipeline (IFUP) and Voice Input V1.

It is a supplemental decision log. It does **not** replace, amend, or silently promote:

- `Wafferly_Project_Rules.md`
- `docs/01-architecture/AI Architecture.md`
- `docs/02-ADR/ADR-074-SMS-IFUP-V1-INTEGRATION.md`
- `docs/02-ADR/ADR-075-HIVE-TO-SQLITE-DRIFT-MIGRATION.md`
- `docs/02-ADR/ADR-087-DRIFT-SCHEMA-EVOLUTION-AND-DOMAIN-EXTENSIBILITY.md`

The canonical project rules and ADRs remain authoritative according to their own status. If this log appears to conflict with an existing rule or ADR, do not silently choose one: stop, identify the conflict, and reconcile it through the project's decision process.

An owner agreement recorded here does not by itself prove that an ADR has been canonically updated, that source code exists, or that a production capability is enabled.

## 2. Decision status vocabulary

| Status | Meaning |
|---|---|
| **OWNER-AGREED** | The owner explicitly accepted the direction in the project discussion. This does not imply implementation. |
| **OWNER-AGREED IN PRINCIPLE** | The owner agreed with the architectural direction, while detailed contracts or formal ADR registration may still be pending. |
| **WORKING EXECUTION AGREEMENT** | A safe sequencing or implementation boundary agreed for the current work. |
| **OPEN** | No final owner decision has been made. Do not infer one. |
| **AS-BUILT FACT** | A statement about the repository snapshot inspected; it is not an architectural approval. |

## 3. Recorded owner decisions and working agreements

### IFUP-DEC-001 — Shared layers with contracts, not a unified financial intake engine

**Status:** OWNER-AGREED IN PRINCIPLE  
**Date recorded:** 2026-12-08

The owner agreed in principle to use shared layers with explicit contracts rather than creating one unified financial intake engine.

The intended boundary is:

- Each input channel owns its channel-specific adapter and source handling.
- Shared layers may provide common contracts and reusable financial-understanding capabilities.
- Shared understanding must not become a second financial engine or a competing source of financial truth.
- Existing domain ownership and the FinancialOperationEngine execution boundary remain intact.

This direction does not authorize a parallel financial writer, duplicate ledger, duplicate balance model, or replacement for domain-specific financial rules.

### IFUP-DEC-002 — Separate conceptual identities without forcing a one-table-per-identity schema

**Status:** OWNER-AGREED IN PRINCIPLE  
**Date recorded:** 2026-12-08

The owner agreed in principle that the design should preserve seven distinct conceptual identity entities.

This is a conceptual separation requirement. It does **not** require seven database tables, seven classes, or seven independent persistence schemas. The actual representation must follow the approved contracts, ownership boundaries, and persistence design.

Do not invent or freeze the detailed schema representation from this agreement alone.

### IFUP-DEC-003 — Minimize raw-data retention and preserve channel-specific privacy policies

**Status:** OWNER-AGREED DIRECTION  
**Date recorded:** 2026-12-08

The agreed direction is to minimize retention of raw input data while preserving channel-specific handling and privacy policies.

- SMS and Voice may have different source evidence, permissions, processing paths, and retention needs.
- Shared contracts must not erase channel-specific privacy requirements.
- No new numeric retention period was selected in this discussion.
- Do not treat a proposed duration in an ADR or architecture reference as owner-approved merely because it appears in that document.

Any numeric retention period, lifecycle timer, or deletion exception remains subject to the governing ADR and explicit owner decision.

### IFUP-DEC-004 — Voice Input is a non-negotiable V1 capability

**Status:** OWNER-AGREED  
**Date recorded:** 2026-12-08

Voice Input is a required V1 feature and is the highest-priority input-channel capability in this workstream.

This is a product-priority decision. It does not mean that speech capture, Speech-to-Text (STT), IFUP understanding, review, persistence, or financial execution have already been implemented.

### IFUP-DEC-005 — Keep channel adapters separate and reuse shared financial understanding contracts

**Status:** ARCHITECTURE DIRECTION — consistent with the canonical AI Architecture reference and ADR-074

SMS and Voice have independent adapters because their source evidence and user intent differ. They may share financial-understanding contracts, canonical draft representation, review concepts, validation boundaries, and the existing financial execution boundary.

Do not merge channel-specific intake into one adapter that loses provenance, permissions, or channel policy.

### IFUP-DEC-006 — Understanding produces a proposal, not financial truth

**Status:** ARCHITECTURE GUARDRAIL — governed by ADR-074 and project financial rules

An input adapter, normalizer, parser, AI provider, or review UI must not create financial truth directly.

The intended production sequence remains:

```text
Input Adapter
  -> Channel-specific privacy handling / normalization
  -> Financial understanding
  -> Canonical Financial Draft or Clarification
  -> User Review
  -> User Confirmation
  -> Draft-to-Command Mapping
  -> FinancialOperationEngine
  -> Atomic local persistence
```

A recognized amount or a high confidence score is not authorization to save. Unsupported, ambiguous, contradictory, pending, reversed, or future-intent cases must not be guessed into a posted transaction.

The FinancialOperationEngine and the existing canonical financial persistence model remain authoritative. No parallel transaction table, ledger, or balance source may be introduced for IFUP or Voice.

### IFUP-DEC-007 — Test the 50 Voice pilot cases in separate lanes

**Status:** WORKING EXECUTION AGREEMENT  
**Date recorded:** 2026-12-09

The 50-case Voice pilot can be tested before the complete Voice feature is designed or integrated. Testing must be separated so a result in one layer is not misreported as proof of another layer.

| Lane | Scope | What a result proves | Current readiness |
|---|---|---|---|
| **A — STT** | Spoken audio to recognized text | Speech recognition quality for the tested audio and conditions | Can be conducted independently of IFUP implementation |
| **B — IFUP text understanding** | A known text utterance to a typed financial interpretation, draft, or clarification | Understanding behavior of the actual parser/provider implementation under test | Requires a concrete parser/provider or an executable test harness; models and interfaces alone are insufficient |
| **C — Voice end-to-end** | Voice capture through STT and IFUP to a reviewable draft or clarification | Integration behavior across the voice input path | Defer until the required components and safe test wiring exist |

Rules for reporting the 50-case results:

1. STT success does not prove that IFUP understood the financial meaning.
2. A manually supplied expected transcript can be used to test Lane B separately from STT.
3. Lane B must execute real understanding logic. A fixture reader, model-only test, or manually written expected answer is not a parser test.
4. Lane C must not be represented as complete while any required stage is absent.
5. Do not invent pass thresholds or claim acceptance criteria that have not been agreed and recorded in the Pilot Specification.
6. Use the existing Voice Input V1 Pilot Specification (50 cases) as the test-case source. This log defines the separation of test lanes; it does not replace the case definitions.

All three lanes are draft/understanding tests only unless a separate, explicitly approved test design says otherwise. They must not create production financial effects.

### IFUP-DEC-008 — Develop pure understanding work in parallel with the Hive-to-Drift migration

**Status:** WORKING EXECUTION AGREEMENT  
**Date recorded:** 2026-12-09

The Drift migration remains an independent priority. IFUP work may proceed in parallel only where it is isolated from the migration's production persistence and execution boundaries.

The work is divided into three phases:

#### Phase A — Pure Financial Understanding (may proceed in parallel)

Permitted scope:

- Egyptian Arabic number-word recognition and normalization.
- Financial intent recognition.
- Amount and currency extraction.
- Merchant/payee and account-hint extraction, where supported by the agreed contracts.
- Deterministic parsing and negative guards.
- Provider Registry contracts and versioned rule definitions as testable, non-production artifacts.
- Unit tests, positive/negative fixtures, synthetic corpus tests, and draft-only/in-memory harnesses.
- Lane A STT benchmarking independently of IFUP.

Phase A must not add persistent financial writes or alter the Drift cutover.

#### Phase B — Draft and Review Persistence (deferred)

This includes durable Canonical Financial Draft storage, Draft Repository, Review Queue persistence, and reload/recovery of draft lifecycle after app restart.

Defer this phase until the initial Drift schema and the approved migration/persistence mechanism are ready for the relevant draft lifecycle. Do not create IFUP tables, DAOs, schema migrations, or generated database code as part of Phase A.

#### Phase C — Financial Execution Integration (gated)

This includes Draft-to-Command Mapping, confirmed ingress into the FinancialOperationEngine, stable idempotency, and atomic local persistence.

Do not enable production financial execution from SMS or Voice until the applicable ADR-074 and ADR-075 gates have been implemented and verified.

### IFUP-DEC-009 — No changes to the Drift cutover or financial execution foundation during Phase A

**Status:** WORKING EXECUTION AGREEMENT  
**Date recorded:** 2026-12-09

During Phase A, keep IFUP work out of the following migration and financial-truth surfaces unless a separate owner-approved plan explicitly authorizes a change:

- Application `pubspec.yaml` and migration dependencies.
- Drift schema, schema version, migration files, generated database/codegen files, DAOs, and production repositories.
- `FinancialUnitOfWork` and its production implementation.
- Bootstrap and Hive/Drift application wiring.
- Ledger, canonical financial transaction persistence, and account-balance writers.
- Stable idempotency implementation and atomic financial execution.
- Production Draft persistence and production save/confirm wiring.

Do not add a second financial ledger, transaction store, balance model, or parallel domain engine.

Test-only packages, fixtures, and in-memory harnesses must remain clearly isolated from production wiring.

### IFUP-DEC-010 — Repository implementation status must be reported honestly

**Status:** AS-BUILT FACT  
**Repository baseline:** `feature/drift-cutover` at `a9516df0971c88dd520317c49546f973e5e531fb`

The read-only As-Built review found a partial IFUP foundation, not a complete understanding runtime.

Present in the reviewed snapshot:

- `FinancialUnderstandingRequest` and result contracts.
- `FinancialUnderstandingProvider` abstract contract.
- `CanonicalFinancialDraft` model and provenance/status concepts.
- `FinancialEventProposal` model.
- `FinancialInputChannel` enum.
- `FinancialTextNormalizer` for deterministic character/digit/separator/whitespace normalization.
- Focused tests for the draft model and text normalizer.
- A synthetic SMS corpus reader/validator test path.

Not established as implemented in that snapshot:

- A concrete `FinancialUnderstandingProvider`.
- An executable deterministic financial parser/rule engine.
- Egyptian Arabic number-word parsing into monetary values.
- Runtime financial intent recognition and entity extraction/resolution.
- A functioning Provider Registry and IFUP orchestration/decision runtime.
- Voice capture adapter and STT integration.
- Production SMS inbox integration.
- Durable draft/review persistence.
- Draft-to-Command Mapper and production integration with FinancialOperationEngine.

The synthetic SMS corpus reader is not a parser and does not prove that IFUP can interpret messages. The presence of models, interfaces, fixtures, or tests does not prove an end-to-end feature exists.

This was a source inspection. Do not claim that Flutter/Dart tests or a runtime Voice/IFUP flow were executed as part of this review unless they are run and reported separately.

### IFUP-DEC-011 — Drift migration gates remain authoritative for production saving

**Status:** ARCHITECTURE GUARDRAIL — governed by ADR-074 and ADR-075

ADR-075 is accepted and defines the Drift/SQLite cutover and atomicity requirements. ADR-074 is currently marked **Proposed for final acceptance** in the reviewed repository content.

The production-save gate remains closed until the actual implementation provides, and tests demonstrate:

- Drift/SQLite as the authoritative local persistence layer after cutover.
- A real database-transaction `UnitOfWork`.
- Atomic coordination of the financial mutation and durable idempotency outcome.
- Stable operation identity across retries.
- Safe restart, failure, retry, concurrency, and restore behavior.
- User confirmation before financial execution.

A memory-only or fixture-only test path is not proof of production persistence or atomicity.

## 4. Open decisions — do not infer

The following matters remain open or require explicit reconciliation:

| ID | Open question | Current constraint |
|---|---|---|
| OPEN-001 | How should the AI strategy be reconciled for V1? | ADR-074 describes deterministic templates for known validated formats and AI for unknown/changed/ambiguous formats when an allowed provider is available. The Voice pilot discussion has emphasized deterministic-first/no-LLM for the Voice V1 test path. Do not silently remove or reinterpret ADR-074's AI requirement. |
| OPEN-002 | Which STT provider/implementation will be selected? | Voice is required for V1, but this log does not select a vendor, SDK, local model, or cloud provider. |
| OPEN-003 | What numeric retention periods apply to raw inputs, drafts, and fingerprints? | The owner agreed to minimize raw retention and keep channel-specific policy. No numeric period was approved in this discussion. Draft, raw-source, and fingerprint retention are separate concerns. |
| OPEN-004 | What are the exact pass/fail thresholds for the 50-case pilot? | Use the existing Pilot Specification. Any new threshold or acceptance rule requires explicit agreement. |
| OPEN-005 | What are the detailed contracts and representations for the seven conceptual identities? | Conceptual separation is agreed in principle; do not force or freeze tables/classes from that agreement alone. |
| OPEN-006 | What is the formal ADR/documentation reconciliation required to register these owner decisions canonically? | This log records the discussion but does not amend ADR-074, ADR-075, or the canonical AI Architecture reference. |

### Important note on the proposed 30-day draft period

The reviewed AI Architecture reference and ADR-074 contain a **proposed** 30-day unresolved-draft default, while also stating that the exact timer rule and interval must be accepted before implementation freeze. The owner discussion recorded here did not approve a numeric period. Therefore, this log does not promote 30 days to an owner-approved retention decision.

## 5. Test execution and evidence recording

When a pilot lane is actually run, record its results separately:

| Evidence field | Required record |
|---|---|
| Lane | A, B, or C |
| Case ID | ID from the 50-case Pilot Specification |
| Input artifact | Audio file or exact text fixture, as applicable |
| Expected result | Expected transcript or expected financial meaning |
| Actual result | Actual STT transcript, parser output, draft, or clarification |
| Outcome | Pass / Fail / Not Run |
| Failure class | STT / normalization / intent / amount / currency / entity / event-time / event-status / integration / other |
| Build and commit | Exact tested build/commit |
| Notes | Reproduction details and limitations |

Do not combine Lane A, B, and C into one overall success percentage unless the report also shows each lane independently. A case that was not executed must remain **Not Run**, not Pass.

## 6. Change-control rules for this log

1. Append new decision entries rather than silently rewriting the history of an earlier owner decision.
2. Every new entry should include a stable ID, date, status, decision/rationale, affected references, and implementation state.
3. When an owner reopens or changes a decision, preserve the prior entry and add a superseding entry that identifies it.
4. Update canonical ADRs and architecture references through their own governance process; this log is not a substitute.
5. Keep decision status separate from implementation status and test evidence.
6. A decision to test a draft or understanding path does not authorize production financial writes.
7. This document commit authorizes only this documentation file. It does not authorize code, dependency, schema, migration, bootstrap, ledger, idempotency, or production execution changes.

## 7. Canonical references

- `Wafferly_Project_Rules.md` — project-wide architecture, financial truth, and implementation governance.
- `docs/01-architecture/AI Architecture.md` — high-level IFUP/SMS/Voice architecture reference.
- `docs/02-ADR/ADR-074-SMS-IFUP-V1-INTEGRATION.md` — SMS/IFUP workflow, review boundary, privacy, and production-save gate.
- `docs/02-ADR/ADR-075-HIVE-TO-SQLITE-DRIFT-MIGRATION.md` — Drift cutover, real UnitOfWork, atomicity, and durable idempotency gate.
- `docs/02-ADR/ADR-087-DRIFT-SCHEMA-EVOLUTION-AND-DOMAIN-EXTENSIBILITY.md` — post-cutover schema evolution governance.
- `Wafferly_Voice_Input_V1_Pilot_Spec_50_Cases_2026-12-08.docx` — 50-case Voice pilot specification (companion test artifact; this filename does not imply that it is stored in the repository).

---

**End of current decision log.**  
**Next documentation update:** after the owner resolves one or more OPEN items or a pilot lane produces real test evidence.
