# Review 04 Patch — Installation Note

**Date:** 2026-11-28

## Destination

Extract this ZIP from the repository root. All files are under:

`docs/implementation/gold_v1_adr_draft_pack/`

## Included

- Review 04 owner-approved decision record for alternative B.
- Proposed narrow amendment text for ADR-039 §2.
- Conceptual Recognition contract boundaries.
- Updated crosswalk and decision register.
- Open issue/dependency register.
- Revised candidate versions of GOLD-DRAFT-04, GOLD-DRAFT-05 and GOLD-DRAFT-09.
- SHA-256 manifest.

## Safe installation

This patch is additive. It does not overwrite the existing GOLD-DRAFT-04/05/09 files. The revised candidate files use a `REVIEW-04-REVISED-CANDIDATE` suffix. Compare them with the originals and replace the originals deliberately only after your repository review.

Do **not** copy any Review 04 file into `docs/02-ADR/` yet. Do not edit `ADR-039`, `ADR-021`, `ADR-082`, `ADR-083`, or `ADR-INDEX.md` from this patch. No official ADR number has been assigned.

## Implementation status

Documentation only. No SQL/Drift schema, migrations, Dart code, tests claiming runtime execution, or financial write authorization are included. Foundation gates remain open/blocked as recorded in Review 03 evidence.
