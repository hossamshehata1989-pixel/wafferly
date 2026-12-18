# Wafferly SMS V1 — Owner Decisions Index

**Last updated:** 2026-12-18
**Folder:** `docs/implementation/SMS/decisions/`
**Status of the folder:** OWNER-APPROVED DECISION RECORDS. These are the authority for SMS product behavior and supplement the canonical specification `docs/implementation/SMS/WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.docx`.

- The status column quotes each record's own "Decision status" line exactly.
- Each summary is a one-line pointer; the record itself governs.
- This index approves no schema, architecture or implementation.

| # | File | Date | Status (as written) | Summary |
|---|---|---|---|---|
| 1 | `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md` | 2026-12-06 | Owner-confirmed product decision | V1 supports two user-controlled behaviors: Review Before Save and Auto Record, which is an explicit opt-in and never implied by enabling SMS reception. |
| 2 | `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_SETUP_DEFAULT_2026-12-06.md` | 2026-12-06 | Owner-confirmed product decision | Initial setup presents both behaviors; the default is `REVIEW_BEFORE_SAVE`, and `AUTO_RECORD` stays off unless explicitly chosen. |
| 3 | `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_INITIAL_EVENT_SCOPE_2026-12-06.md` | 2026-12-06 | Owner-confirmed product decision | Only posted bank-account purchases (`purchase`, `posted`, `outflow`) from an approved deterministic validated parser/template may be auto-recorded at launch. |
| 4 | `WAFFERLY_SMS_V1_OWNER_DECISION_AI_REVIEW_ONLY_FOR_AUTO_RECORD_2026-12-06.md` | 2026-12-06 | Owner-confirmed product decision | Candidates whose material data needed AI stay in Review Before Save, even with Auto Record on. |
| 5 | `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_NOTIFICATION_2026-12-06.md` | 2026-12-06 | Owner-confirmed product/UX decision | Notify the user after an eligible operation has been successfully auto-recorded. |
| 6 | `WAFFERLY_SMS_V1_OWNER_DECISION_LOCK_SCREEN_NOTIFICATION_PRIVACY_2026-12-06.md` | 2026-12-06 | Owner-confirmed product/UX privacy decision | Lock-screen notifications use generic wording only, with no amount, merchant or account details. |
| 7 | `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORDED_TRANSACTION_STANDARD_EDIT_DELETE_2026-12-06.md` | 2026-12-06 | Owner-confirmed product decision | Once committed, an auto-recorded transaction is a normal transaction with standard edit and delete. |
| 8 | `WAFFERLY_SMS_V1_OWNER_DECISION_NO_RECREATE_AFTER_USER_DELETE_2026-12-06.md` | 2026-12-06 | Owner-confirmed product decision | A user-deleted SMS transaction must not be recreated from the same source event (Backfill, reconciliation, restart or Rescan). |
| 9 | `WAFFERLY_SMS_V1_OWNER_DECISION_SOURCE_SUPPRESSION_RETENTION_2026-12-06.md` | 2026-12-06 | Owner-confirmed product/data-lifecycle decision | Minimal deletion-suppression evidence has no arbitrary fixed expiry where expiry could cause recreation. |
| 10 | `WAFFERLY_SMS_V1_OWNER_DECISION_DISABLED_MASTER_OFF_2026-12-07.md` | 2026-12-07 | OWNER-APPROVED product behavior | `DISABLED` is the master OFF; existing Candidates and Review Queue data are retained, not silently deleted. |
| 11 | `WAFFERLY_SMS_V1_OWNER_DECISION_BACKFILL_WHILE_LIVE_OFF_2026-12-07.md` | 2026-12-07 | OWNER-APPROVED product behavior | Historical Backfill may run while live reception is OFF, subject to `READ_SMS`; no date range is set. |
| 12 | `WAFFERLY_SMS_V1_OWNER_DECISION_BACKFILL_CANDIDATES_REVIEW_ONLY_2026-12-07.md` | 2026-12-07 | OWNER-APPROVED product behavior | All Backfill-originated Candidates are review-only throughout V1 and never auto-recorded. |
| 13 | `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OFF_TRANSITION_2026-12-07.md` | 2026-12-07 | OWNER-APPROVED product behavior | Turning Auto Record OFF takes effect immediately; Candidates not yet dispatched return to Review. |
| 14 | `WAFFERLY_SMS_V1_OWNER_DECISION_NON_DESTRUCTIVE_RESCAN_AFTER_USER_EDIT_2026-12-07.md` | 2026-12-07 | OWNER-APPROVED | Rescan after a user edit never silently overwrites the edit or creates a second transaction; differences go to review. |
| 15 | `WAFFERLY_SMS_V1_OWNER_DECISION_NOTIFICATION_FAILURE_FALLBACK_DEDUP_2026-12-07.md` | 2026-12-07 | OWNER-APPROVED | The financial commit is authoritative; notifications are a separate side effect with in-app fallback and deduplication. |
| 16 | `WAFFERLY_SMS_V1_OWNER_DECISION_RAW_SMS_UNRESOLVED_ENCRYPTED_RETENTION_2026-12-18.md` | 2026-12-18 | OWNER-APPROVED | P3 reconfirmed: an unresolved potentially financial raw SMS stays encrypted on device until resolved, is never sent externally, and is deleted after resolution. |

## Owner-approved clarifications without a standalone record

B1, B2 and B3 (V1.1 Review Package §19, approved 08 Dec 2026) are owner-approved but have **no standalone decision record yet**. Their source is `docs/reviews/SMS/Wafferly_SMS_V1_Product_Decision_Baseline_V1.1_Review_Package_2026-12-08.docx`. See `docs/implementation/SMS/SMS_DOCUMENT_CONTROL.md` §6.
