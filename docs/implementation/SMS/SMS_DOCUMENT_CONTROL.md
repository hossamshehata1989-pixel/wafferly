# Wafferly SMS — Document Control

**Last updated:** 2026-12-18
**Purpose:** Records which SMS documents exist, where they live, their status, and the status of the SMS product decisions.

This file is a register only. It does not:
- close any open decision;
- accept ADR-074 or change its status;
- settle OPEN-001 or the SMS historical backfill window;
- register any decision in the owner decision log;
- resolve the documentation conflicts listed in §5;
- authorize architecture, implementation, schema or repository changes.

---

## 1. Authority and current documents

| Document | Path in repository | Date | Status |
|---|---|---|---|
| SMS V1 Final Specification, Revision 2.2 | `docs/implementation/SMS/WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.docx` | 2026-12-06 | **Canonical** SMS product specification. |
| Owner decision records (16) and their index | `docs/implementation/SMS/decisions/` (see `OWNER_DECISIONS_INDEX.md`) | 2026-12-06 to 2026-12-18 | **OWNER-APPROVED DECISION RECORDS.** Authority for product behavior; they supplement Rev 2.2. |
| ADR-074 — SMS and IFUP V1 Integration Architecture | `docs/02-ADR/ADR-074-SMS-IFUP-V1-INTEGRATION.md` | 2026-10-13 | As written in the file: "Proposed for final acceptance". |
| Synthetic SMS Semantic Test Corpus V1 | `docs/implementation/SMS_SYNTHETIC_TEST_CORPUS_V1.md` | 2026-10-18 | As written in the file: "First synthetic golden set for review and parser development; not provider-verified templates." |
| Exploratory note (RTF) | `docs/01-architecture/Wafferly's Core Domain Investgation/New Rich Text Document.rtf` | Undated | Undated exploratory note. |

## 2. Review documents (`docs/reviews/SMS/`)

These are evidence, not authority.

| Document | Path in repository | Date | Status |
|---|---|---|---|
| SMS V1 Product Decision Baseline, V1.1 Review Package | `docs/reviews/SMS/Wafferly_SMS_V1_Product_Decision_Baseline_V1.1_Review_Package_2026-12-08.docx` | 2026-12-08 | Latest review package. **Not canonical.** Does not supersede Rev 2.2 and is not a new specification version. Source of B1–B3 (§19). |
| SMS V1 Product Decision Baseline for Claude | `docs/reviews/SMS/Wafferly_SMS_V1_Product_Decision_Baseline_for_Claude_2026-12-08.docx` | 2026-12-08 | **Historical** review baseline. Superseded by the V1.1 Review Package for review purposes. Evidence for P3 (§7.1). |
| Financial Intake and SMS owner decisions brief for Claude review | `docs/reviews/SMS/WAFFERLY_Financial_Intake_SMS_Owner_Decisions_for_Claude_Review_2026-12-07.docx` | 2026-12-07 | **Historical** review brief. Non-canonical. **Not an owner decision record.** Evidence for P3 (§9). |
| Rev 2.2 Amendment Text, Draft O | `docs/reviews/SMS/WAFFERLY_SMS_REV2_2_AMENDMENT_TEXT_DRAFT_O_2026-12-07.md` | 2026-12-07 | **DRAFT, NOT APPROVED.** Not Revision 2.3. |
| Rev 2.2 Integrated Owner Decisions and Conflict Review, Rev 4 | `docs/reviews/SMS/WAFFERLY_SMS_REV2_2_INTEGRATED_OWNER_DECISIONS_AND_CONFLICT_REVIEW_REV4_2026-12-06.md` | 2026-12-06 | **REFERENCE REVIEW.** |
| Rev 2.2 Source Identity and Occurrence Review, Rev 3 | `docs/reviews/SMS/WAFFERLY_SMS_REV2_2_SOURCE_IDENTITY_AND_OCCURRENCE_REVIEW_REV3_2026-12-06.md` | 2026-12-06 | **REFERENCE REVIEW.** |
| Rev 2.2 ADR Alignment Amendment Proposal Review, Rev 2 | `docs/reviews/SMS/WAFFERLY_SMS_REV2_2_ADR_ALIGNMENT_AMENDMENT_PROPOSAL_REVIEW_REV2_2026-12-06.md` | 2026-12-06 | **REFERENCE REVIEW.** |
| SMS GitHub Source Audit | `docs/reviews/SMS/Wafferly_SMS_GitHub_Source_Audit_2026-12-06.md` | 2026-12-06 | Read-only research evidence. |
| Synthetic Corpus Review V1.1 | `docs/reviews/SMS/SMS_SYNTHETIC_CORPUS_REVIEW_2026-10-18_V1.1.md` | 2026-10-18 | **Historical.** |
| Early SMS and AI agreements (V1), in Arabic | `docs/reviews/SMS/Wafferly — اتفاقات نظام SMS و AI (V1).md` | 2026-10-12 | **Historical** early agreements. |

## 3. Documents not in Git

| Document | Status |
|---|---|
| `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.1_2026-12-06.docx` | **SUPERSEDED** by Rev 2.2. Not in Git. SHA-256 `D1BEE0448ECC4F8708FE093EB6A0BC46BB232B33E9B33A03A739729BF2A8D2FF`. |
| `WAFFERLY_SMS_CLAUDE_REVIEW_RESULT_2026-12-07.md` | Referenced by the 2026-12-07 document-control register; **not located.** |

---

## 4. Decision status

| Item | Status | Source |
|---|---|---|
| **B1:** an unproven possible duplicate gets no Auto Record. It is routed to Review, with no auto-merge, auto-delete or auto-block. | **OWNER-APPROVED** 08 Dec 2026 | V1.1 Review Package §19.1 |
| **B2:** no raw or partially parsed SMS is sent to external AI. | **OWNER-APPROVED** 08 Dec 2026 | V1.1 Review Package §19.2 |
| **B2 exact field allowlist** | **OPEN.** To be defined in the architecture design; it must be closed, minimal and reviewable. | V1.1 Review Package §19.2 |
| **B3:** messages outside the potential-financial scope | **OWNER-APPROVED** 08 Dec 2026 (details below) | V1.1 Review Package §19.3 |
| **P3 reconfirmed:** an unresolved, potentially financial raw SMS is kept encrypted on device until the user resolves it. | **OWNER-APPROVED** 18 Dec 2026 | `decisions/WAFFERLY_SMS_V1_OWNER_DECISION_RAW_SMS_UNRESOLVED_ENCRYPTED_RETENTION_2026-12-18.md` |
| SMS historical backfill maximum window | **OPEN** | — |
| SMS-related retention periods | **OPEN** where not already explicitly governed (details below) | OPEN-003 in `IFUP_VOICE_DECISION_LOG.md` |
| OPEN-001 AI strategy | **OPEN.** Separate from B2. | `IFUP_VOICE_DECISION_LOG.md` |
| OPEN-003 numeric retention periods | **OPEN** | `IFUP_VOICE_DECISION_LOG.md` |
| OPEN-006 formal ADR/documentation reconciliation | **OPEN** | `IFUP_VOICE_DECISION_LOG.md` |

**B3 in full:**
- Do not persist the message body or the sender identity.
- Process the message transiently, then discard it.
- Exception: when the user explicitly saves a sender classification or exclusion, retain only the minimum sender identifier and settings needed for that choice.
- Never retain the message body.

**SMS-related retention periods:** each must be specified separately for:
- raw input;
- drafts;
- fingerprints;
- other retained metadata.

The approved 30-day Voice Pilot raw-audio retention decision is separate and does not establish an SMS retention policy.

---

## 5. Known documentation conflicts (not resolved by this file)

**(a) Auto-save.**
- Rev 2.2 forbids auto-save.
- The 2026-12-06 owner decisions approve opt-in Auto Record with a narrow scope.
- The owner decisions govern product behavior. Rev 2.2 awaits a formal amendment.

**(b) Raw SMS retention.**
- Settled by the 2026-12-18 owner decision record (P3 reconfirmed).
- Two documents still need their wording reconciled under OPEN-006:
  - `docs/implementation/WAFFERLY_TECHNICAL_DECISIONS_AND_EXECUTION_STATUS_2026-12-10.md` §2.1 ("Raw SMS text is memory-only");
  - ADR-074 §2.10 (raw SMS text described as transient).

**(c) "Financial Intake Engine".**
- The name used in the 2026-12-07 brief is not approved.
- IFUP-DEC-001 in `IFUP_VOICE_DECISION_LOG.md` applies: shared layers with explicit contracts, not a unified financial intake engine.

---

## 6. Registration note

B1–B3 are not yet registered in the owner decision log and have no standalone decision record (see `decisions/OWNER_DECISIONS_INDEX.md`). Formal reconciliation with the ADRs remains pending under OPEN-006 in `IFUP_VOICE_DECISION_LOG.md` (repository root). This file does not register them.
