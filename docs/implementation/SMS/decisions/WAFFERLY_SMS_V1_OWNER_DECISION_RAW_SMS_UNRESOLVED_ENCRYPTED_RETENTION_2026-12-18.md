# WAFFERLY — SMS V1
# Owner Decision Record — Unresolved raw SMS kept encrypted on device until review (P3 reconfirmed)

**Decision date:** 2026-12-18
**Decision status:** OWNER-APPROVED
**Authority:** Explicit Project Owner choice in the project thread on 2026-12-18. It reconfirms decision P3 as recorded in:
- `docs/reviews/SMS/Wafferly_SMS_V1_Product_Decision_Baseline_for_Claude_2026-12-08.docx`, §7.1;
- `docs/reviews/SMS/WAFFERLY_Financial_Intake_SMS_Owner_Decisions_for_Claude_Review_2026-12-07.docx`, §9.

## Decision

For an SMS that is **potentially financial and not yet resolved** by the user:

1. **Kept on device, encrypted.** The raw message body stays on the device, encrypted, until the user resolves it.
2. **No silent loss.** While it is unresolved, there is no arbitrary timeout and no silent deletion.
3. **Never sent externally in V1.** The raw body is never sent to a server or to external AI.
4. **Deleted after resolution.** Once the user resolves it, the raw body is deleted. Only the minimum evidence needed for provenance, integrity and duplicate suppression is kept.
5. **Never in secondary channels.** The raw body never appears in logs, analytics, crash reports, backups or cloud sync.

**Non-financial messages:** clarification B3 applies (V1.1 Review Package §19.3). Messages outside the potential-financial scope are not persisted.

## Supersedes, on this point only

- `docs/implementation/WAFFERLY_TECHNICAL_DECISIONS_AND_EXECUTION_STATUS_2026-12-10.md` §2.1: "Raw SMS text is memory-only".
- `docs/02-ADR/ADR-074-SMS-IFUP-V1-INTEGRATION.md` §2.10: the wording that raw SMS text is transient.

Neither document is edited by this record. Formal reconciliation of their wording is pending under OPEN-006 in `IFUP_VOICE_DECISION_LOG.md`.

## Not approved by this record

This record does not approve:
- any schema;
- any encryption mechanism or key-management design;
- any implementation or repository change.
