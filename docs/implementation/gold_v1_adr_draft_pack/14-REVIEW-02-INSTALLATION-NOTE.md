# Gold V1 ADR Pack — Review 02 Installation Note

**Prepared:** 2026-11-27  
**Purpose:** Explain how to use the second-pass reconciliation artifacts without overwriting the original authoring material.

## Files added in Review 02

- `11-ADR-CANONICAL-CROSSWALK-AND-DEPENDENCIES-REVIEW-02.md` — corrected and expanded source/authority crosswalk.
- `12-GOLD-V1-DECISION-REGISTER-REVIEW-02.md` — revised decision register with compatibility questions and return-metric directions.
- `14-REVIEW-02-INSTALLATION-NOTE.md` — this note.

## Installation

Copy these three files into:

`docs/implementation/gold_v1_adr_draft_pack/`

Keep the original files unchanged:

- `11-ADR-CANONICAL-CROSSWALK-AND-DEPENDENCIES.md`
- `12-GOLD-V1-DECISION-REGISTER.md`

Use the two `REVIEW-02` files as the working review copies. Do not delete the originals; they preserve the first-pass record.

## Do not do yet

- Do not assign official ADR numbers.
- Do not update `docs/02-ADR/ADR-INDEX.md`.
- Do not move Gold drafts into `docs/02-ADR/`.
- Do not edit accepted shared ADRs based only on this review.
- Do not create SQL, Drift tables, Dart implementation, or migrations from these drafts.
- Do not claim Gates A/B/C or D5 are closed.

## Review 02 headline blockers

1. Gold Investment User Account ↔ Ledger Account ↔ Position Register mapping and cardinality.
2. Existing Gold onboarding after an Account's zero Genesis operation, under ADR-021's exactly-one Genesis rule.
3. Correct canonical Investment Domain and Multi-Currency references; the current Project Rules file is a Review Candidate and its ADR numbers conflict with actual files.
4. Define the two lifetime/measurement return views without conflating estimated historic metal value and documented invoice cost.
5. Keep correction/WAC restatement deferred under the shared correction boundary.

## Snapshot limitation

This Review 02 was prepared against the uploaded `docs(4).zip` documentation snapshot. It does not alter the user's working tree or verify the current remote Git HEAD. Reconcile any later repository changes before canonical installation, ADR numbering, or merge.
