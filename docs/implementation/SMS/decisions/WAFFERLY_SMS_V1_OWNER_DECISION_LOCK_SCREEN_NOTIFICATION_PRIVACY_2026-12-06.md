# WAFFERLY — SMS V1
# Owner Decision Record — Lock-Screen Notification Privacy

**Decision date:** 2026-12-06  
**Decision authority:** Project Owner  
**Decision status:** Owner-confirmed product/UX privacy decision  
**Related decision:** `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_NOTIFICATION_2026-12-06.md`

---

## 1. Decision

The Project Owner approves a privacy-preserving notification presentation for SMS-originated automatic financial recordings:

- On the device lock screen, the notification must use generic wording only.
- The lock-screen notification must not expose the transaction amount, currency, merchant name, account/card identity, or other sensitive transaction details.
- Detailed transaction information is available only after the user opens Wafferly and accesses the recorded transaction.

Illustrative lock-screen notification:

> تم تسجيل عملية مالية تلقائياً في Wafferly.

## 2. In-app details

Inside Wafferly, the user may open the notification destination and inspect the recorded transaction details, including the supported information retained by the financial record and its SMS-origin provenance. Raw SMS body must not be retained merely to support notification display.

## 3. Relationship to the automatic-record notification decision

This decision complements the owner-approved requirement to notify the user after a successful automatic recording:

- A success notification is sent only after the financial mutation and required durable idempotency receipt/result are committed successfully.
- The lock-screen presentation is generic and privacy-preserving.
- Opening Wafferly may reveal the transaction details after the applicable app/device access controls.
- Failed or unknown execution outcomes must not produce a success notification.

## 4. Remaining UX/platform details

The following remain design/implementation details and are not decided by this record:

- Android notification channel/category and importance.
- Whether notification content visibility is configured as private/secret at the platform level in addition to generic copy.
- Notification grouping, duplicate suppression and delivery timing.
- Deep-link behavior, authentication/biometric requirements, and navigation destination.
- What happens if notification permission is denied or notifications are disabled by the user.

The implementation should use the safest platform-supported visibility behavior consistent with the generic lock-screen content, and must not reveal sensitive details through notification previews, expanded layouts, or notification history.

## 5. Governance and implementation boundary

This is an owner-confirmed product/UX privacy decision. It does not by itself:

- authorize code changes, migrations, Git commits, pushes, or canonical ADR registration;
- mark notification delivery or Auto Record as implemented;
- waive financial execution, atomicity, idempotency, or domain-readiness gates;
- authorize retaining Raw SMS body or exposing sensitive transaction details on the lock screen.

The formal SMS specification and ADR alignment proposal should incorporate this decision alongside the previously approved Auto Record notification behavior.

---

**Disposition:** Use a generic lock-screen notification after successful automatic recording; show transaction amount, merchant and other details only inside Wafferly.
