# Wafferly SMS V1 — Owner Decision Record
## Notification Failure, In-App Fallback, and Deduplication

**Decision date:** 2026-12-07  
**Decision status:** OWNER-APPROVED  
**Applies to:** Wafferly SMS V1 / Auto Record success notifications  
**Recorded in:** SMS Revision 2.2 Amendment Text — Draft O  
**Canonical status:** This is a product-owner decision record and amendment proposal. It does not amend the original Rev 2.2, register/update an ADR, approve a schema migration, or authorize repository/code/Git changes.

## 1. Owner decision

The Project Owner approves the complete notification policy presented on 2026-12-07, including the following linked rules.

### 1.1 Financial commit is authoritative

- Notification delivery is a separate, non-financial side effect.
- A success notification is eligible only after the financial mutation and required durable idempotency receipt/result have committed successfully.
- A notification component must never write financial records, invoke a second financial operation, or replay `FinancialOperationEngine` as a notification-recovery mechanism.
- A failed, rejected, or unknown financial outcome must not produce a success notification.

### 1.2 Durable Notification Outbox

- A durable notification intent is recorded in a Notification Outbox in the same atomic local UnitOfWork as the successful financial mutation and required durable idempotency receipt/result.
- OS posting is attempted only after that commit.
- The Outbox is a notification-delivery mechanism, not a financial ledger and not an alternate source of financial truth.
- Exact schema, atomic co-commit, worker coordination, and recovery implementation remain technical design/validation items and are not claimed as implemented.

### 1.3 Permission denial and in-app fallback

- Denial of Android `POST_NOTIFICATIONS` permission or disabling the dedicated SMS Auto Recording channel does not block, delay, or roll back the financial commit.
- The committed transaction remains visible in the ordinary Wafferly transaction history/details, with its SMS provenance and normal access controls.
- No backlog of old OS notifications is replayed merely because the user later grants notification permission or re-enables the channel. Only future eligible events may generate external notifications.
- Wafferly must not claim that Android displayed, delivered, or the user saw an OS notification when it cannot prove that outcome.

### 1.4 Single controlled attempt and deduplication

- Each committed notification intent has a stable notification identity tied to the financial operation identity.
- Before the single controlled OS-post attempt, the system durably records that the attempt has started (`POST_ATTEMPTED`).
- If a crash occurs after that marker is durable, the system must not blindly retry the external notification. The user may miss that external notice, but the committed transaction remains authoritative and visible in-app.
- Duplicate Worker execution or recovery for the same notification identity must not create another OS-post attempt or any second financial mutation.
- Do not label the notification `DELIVERED` or `SEEN` without evidence. `POST_ATTEMPTED` is the maximum supported claim under this policy.

### 1.5 Interaction with SMS controls

- If `DISABLED` takes effect before a pending notification attempt starts, suppress that pending OS notification. Do not delete or reverse the committed financial transaction.
- `AUTO_RECORD OFF` alone does not cancel a success notification for a financial command already dispatched and subsequently committed successfully. `DISABLED` remains the Master OFF control and suppresses pending attempts not yet started.
- Notification state and financial operation state remain separate.

### 1.6 Content, navigation, and channel

- Lock-screen and external notification content remains generic and must not expose amount, currency, merchant, account/card identity, or other sensitive financial details.
- Opening the notification resolves the current transaction state inside Wafferly only after normal app access controls. A stale notification must not expose stale financial details or recreate a deleted transaction.
- Use a dedicated `SMS Auto Recording` channel, quiet by default (no sound or vibration by default), independently controllable by the user, and capable of grouping multiple notices.
- Notification payloads and unauthenticated deep-link parameters must not contain sensitive financial details.

## 2. Required acceptance tests

1. Financial commit and durable receipt succeed; Outbox intent is committed in the same UnitOfWork.
2. OS notification posting occurs only after commit.
3. Notification permission denied: financial commit succeeds, transaction is visible in-app, and no OS notification is claimed.
4. Channel disabled: same financial/in-app behavior; no historical notification replay after re-enable.
5. Crash before durable `POST_ATTEMPTED`: recovery can find the committed Outbox intent and make at most one controlled post attempt.
6. Crash after durable `POST_ATTEMPTED`: no blind retry; financial transaction remains visible in-app.
7. Duplicate Worker execution for the same notification identity: no duplicate post attempt and no financial replay.
8. `DISABLED` before attempt start suppresses the pending external notification without affecting the financial transaction.
9. `AUTO_RECORD OFF` after financial dispatch does not by itself suppress the success notification after successful commit; `DISABLED` still does.
10. Generic lock-screen content, authenticated/current-state navigation, quiet independent channel, and grouping behavior are validated on supported Android versions/devices.

## 3. Explicitly not approved or not verified by this record

- No Android notification delivery guarantee is made.
- No exact Drift schema, index, Outbox state machine implementation, transaction/Outbox atomicity proof, worker lock/lease mechanism, or migration is approved by this record.
- No repository, ADR, code, schema, or Git change is authorized.
- All implementation and device-test claims remain `NOT VERIFIED` until supported by current repository, commit, and test evidence.
