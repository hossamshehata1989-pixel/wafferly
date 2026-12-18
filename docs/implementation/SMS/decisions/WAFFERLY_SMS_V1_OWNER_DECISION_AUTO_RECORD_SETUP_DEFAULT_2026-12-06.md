# WAFFERLY — SMS V1
# Owner Decision Record — Initial Setup Choice and Safe Default for Recording Behavior

**Decision date:** 2026-12-06  
**Decision authority:** Project Owner  
**Decision status:** Owner-confirmed product decision  
**Related decisions:**
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AI_REVIEW_ONLY_FOR_AUTO_RECORD_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_INITIAL_EVENT_SCOPE_2026-12-06.md`

---

## 1. Decision

The Project Owner confirms that both recording behaviors must be presented during the user's initial SMS setup:

- `REVIEW_BEFORE_SAVE`
- `AUTO_RECORD`

The default selected behavior must be `REVIEW_BEFORE_SAVE`.

`AUTO_RECORD` must remain off unless the user explicitly selects it and accepts a clear explanation of the automatic-recording scope and consequences.

## 2. Product behavior

1. Enabling Live SMS Reception does not enable Auto Record.
2. Enabling a detection mode does not enable Auto Record.
3. Historical Backfill consent is separate and does not enable Auto Record.
4. The user may choose `REVIEW_BEFORE_SAVE` or `AUTO_RECORD` during initial SMS setup.
5. The user may later change the recording behavior from SMS Settings without having to re-enable Live SMS or repeat unrelated permissions, unless Android permission state itself has changed.
6. If the user does not make an explicit Auto Record choice, the effective behavior remains `REVIEW_BEFORE_SAVE`.
7. The setup UI must explain that initial Auto Record eligibility is restricted to supported, completed/posted bank-account purchases extracted through an approved deterministic Parser/Template, subject to all mandatory safety and financial-readiness gates.
8. AI-derived or AI-dependent Candidates remain review-only in SMS V1, even when Auto Record is enabled.

## 3. Consent and disclosure requirements

The Auto Record choice must be a separate, informed user action. It must not be bundled ambiguously with Live SMS permission consent, Backfill permission consent, or detection-mode selection.

The disclosure must explain, in understandable language, that eligible transactions may be added to Wafferly automatically without a per-message confirmation. It must also explain the limited initial event scope and that uncertain, duplicate, incomplete, AI-dependent, or unsupported events are routed to review or a non-executable state.

## 4. Relationship to prior owner decisions

This decision complements, and does not replace, the prior owner-confirmed decisions:

- Auto Record exists only as an explicit opt-in recording behavior.
- AI-derived or AI-dependent financial Candidates require explicit user review in V1.
- The initial Auto Record event scope is limited to deterministic, approved, validated bank-account purchases with `eventKind=purchase`, `eventStatus=posted`, and `direction=outflow`.
- Live SMS Reception, detection mode, recording behavior, and historical Backfill remain separate user controls.

## 5. Governance and implementation boundary

This is an owner-confirmed product/UX decision. It does not by itself authorize code changes, migrations, Git commits, pushes, canonical ADR registration, or claim that the setup flow is implemented.

SMS Revision 2.2 and the ADR alignment proposal must be amended as part of the formal documentation update so the old absolute no-Auto-save rule is replaced by the three compatible owner decisions and this default/setup behavior.

---

**Disposition:** Present both recording options during initial SMS setup; default to `REVIEW_BEFORE_SAVE`; require separate explicit informed opt-in for `AUTO_RECORD`.
