# WAFFERLY — Technical Decisions & Execution Record
**Record date:** 2026-12-10  
**Purpose:** Technical continuity handoff for the next engineering agent.  
**Coverage:** Consolidated from the recent Wafferly technical work and owner decisions available through 2026-12-10. This is not a generic project overview.

> **Reading rule:** “Owner-approved” means an explicit owner decision. “Implemented” means code or an artifact exists. “Verified” means a test/audit result is recorded. These states must not be conflated.

---

# 1. Persistence / Drift migration

## 1.1 Architectural and scope decisions

- Wafferly is **local-first**: the local database is the Source of Truth; Supabase is optional sync. This is an owner-approved architectural direction. The canonical root `Wafferly_Project_Rules.md` on this branch was aligned on 2026-12-07 (Rules 26, 27, 37, 53 and 66): Hive remains the legacy local store until cutover; Drift/SQLite becomes the local source of truth after approved cutover; Supabase is only a possible future synchronization capability. The earlier Local-first/Supabase authority conflict is resolved at the canonical Rules level; older snapshot wording in historical reviews is superseded.
- The owner approved the **Pre-Launch Reset**: Wafferly has not launched and has no real user data to preserve, so experimental Hive data does not need to be migrated or retained for the Drift cutover.
- This reset does **not** waive financial integrity, schema correctness, future schema-upgrade support, Android/runtime validation, or release safety.
- Do not remove Hive or change the app's current Source of Truth until the cutover is explicitly approved.
- Historical Hive data migration and support for every experimental Hive version are out of scope under the owner-approved reset.
- Do not automatically defer any already-approved V1 capability as part of migration scope reduction.

## 1.2 Drift dependency target

Target dependency set used for the isolated Drift 2.31.0 validation:
- `drift 2.31.0`
- `drift_dev 2.31.0`
- `build_runner 2.15.1`
- `sqlite3 2.9.4`
- Dart constraint: `>=3.10.7 <4.0.0`

Do not mix Drift 2.31.0 with 2.35.3. Do not mix D1/D2 Restored with Prime 71/Prime 86 candidate families.

## 1.3 What has actually been implemented / prepared

- An isolated validation copy exists at:
  `D:\wafferly-cleanup-20261209\_validation\drift2310`
- The 23 package files were copied and hash-verified.
- Offline dependency resolution with `--enforce-lockfile` succeeded; pubspec and lockfile remained unchanged.
- Drift code generation completed successfully: 51 outputs.
- The isolated validation copy contains the Drift schema/runtime probes and parity tooling. Validation-only script edits were confined to this copy.
- The app itself has **not** been cut over: the local app was still using Hive; Drift schema/database and migration components were isolated probes, not wired production persistence.

## 1.4 Verification evidence completed

The following results were recorded in the isolated validation copy:

| Check | Result | Scope / limitation |
|---|---|---|
| Offline dependency resolution | PASS | Lockfile enforced; no dependency-file changes |
| Drift code generation | PASS | 51 outputs; circular-reference warning remains |
| Dart analysis | PASS | No issues found in the validated package |
| Migration probe | PASS | Synthetic/toy V1→V2 migration, not a real Hive migration |
| Basic Drift spike | PASS | Isolated probe only |
| Schema SQLite probe | PASS | Isolated schema/runtime probe |
| Structural PRAGMA audit | PASS | 19 tables; table_xinfo, foreign_key_list, index_list, index_xinfo matched |
| Schema object inventory | MATCH | 19 tables, 14 indexes, 46 triggers, 1 view |
| Circular-FK behavior probe | PASS | Valid circular insert/commit; orphan rejected at COMMIT and rolled back |
| Tokenized SQL↔Drift parity | 14 assertions PASS | DDL/token parity and seed comparisons; not business-behavior parity |
| Trigger source review | No source-definition diffs found by static normalization | Static comparison only; does not prove runtime semantics |
| AOT compile | INCONCLUSIVE | Attempt timed out at 60 seconds; do not count as pass |

Additional tokenized parity report SHA-256:
`A08DF3545498192658CC0AFB60F4B41EEED1AAFACE91DEC9575B17C230BD999D`

Structural PRAGMA audit script SHA-256:
`F2E5A60F97B910CF42CA31B12531D09AC3EA8EE2A0B41AA3A1E2AC424C68F667`

Important: the tokenized comparator's 14 assertions were observed, but an independent process exit code was not captured immediately. Do not claim an independently confirmed exit code for that run.

## 1.5 Current Gate state

- Gate A: OPEN
- Gate B: OPEN
- Gate C: PARTIALLY VALIDATED / EVIDENCE INCOMPLETE
- D5: BLOCKED
- Schema V1: NOT APPROVED

The successful probes do not close Gate C and do not establish production cutover readiness.

## 1.6 Remaining Gate C requirements

Still required:
1. Canonical candidate/schema authority decision. The owner-approved Pre-Launch Reset is now registered as a non-numbered clarification in `docs/01-architecture/Architecture Decision Log.md`; no new ADR number was assigned because the ADR Index is an audit draft.
2. Trigger and view semantic/runtime parity, not merely source-text parity.
3. Fresh database creation against the selected schema.
4. Seed-data and ledger/schema integrity checks.
5. Future versioned migration support, including:
   - initial schema version;
   - add a typed domain-owned table through a new versioned migration;
   - unrelated shared/domain tables are not rebuilt or semantically changed;
   - existing rows, stable IDs, FKs, CHECK/UNIQUE constraints, Book and financial invariants remain valid;
   - fresh DB at the newer version and upgraded prior DB converge to the same target schema and seed invariants;
   - failure injection rolls back safely to a recoverable non-operational state;
   - offline migration works.
6. Android runtime validation and release-level safety checks.
7. Backup/restore testing before release for real user data.
8. If Hive and Drift coexist in the same build, prove generator compatibility; otherwise prove Hive is removed from the app build after the approved cutover.

Do not repeat already-passing probes without a concrete reason. Do not treat tokenized DDL parity as trigger/view behavior parity.

## 1.7 Persistence next sequence

Follow the agreed order:
**Patch 2A evidence/authority → Candidate Authority decision → Patch 2B / Gate C → D2-C0 → Gate A → Gate B → D2-C1 → D2-D → domain persistence / cutover.**

D5 integration remains blocked until Gates A/B/C are closed.

---

# 2. SMS / multi-channel financial intake

## 2.1 Owner-approved product and architecture decisions

- Prefer **shared layers with explicit contracts**, not one unified financial intake engine (ARCH-DEC-01, owner-approved in principle).
- Keep seven conceptual identity entities distinct; this does not require seven separate tables/classes/schema objects (ARCH-DEC-04, owner-approved in principle).
- Minimize raw-data retention while retaining channel-specific policies. Numeric retention periods were not fixed.
- Local-first and **Suggest → Confirm → Save** is the chosen interaction path: parsing suggests; the user confirms; only then does the financial ingress save.
- Regex/rule-first bank-message parsing is preferred for V1; do not send raw bank messages to an external AI parser in V1.
- Use a bank/provider-specific Sender/Provider Registry and parser rules.
- Auto Record is allowed only when the result is deterministic.
- If purchase currency differs from the linked account currency, route the item to Review in Auto Record V1.
- If no matching Wafferly account is found, suggest creating/linking an account or do not record; do not silently invent a destination account.
- Live SMS reception is intended to operate in the background with user permission. Backfill is optional and requires independent user consent.
- Raw SMS text is memory-only under the current V1 scope; retention/fingerprinting details must follow the approved privacy policy and remain explicit.

## 2.2 Cross-channel / V1 scope decisions

- Voice Input is mandatory for V1 and highest priority.
- Voice interaction is manual recording initiated by the user; no always-on listening.
- Voice recognition should run on-device at launch. A cloud path may be prepared architecturally but remains closed at launch pending Egyptian data-protection compliance.
- CSV/Excel import is V1 scope; image/OCR and PDF import are V2.
- Quality takes priority; paid services may be considered if materially superior, but cloud processing must respect the launch privacy/legal boundary.

## 2.3 Approval provenance

- ADR-087 and ADR-088 were explicitly approved by the owner on 2026-12-05.
- That approval does not itself prove canonical registration in the repository.
- ARCH-DEC-01 and ARCH-DEC-04 were accepted in principle by the owner; do not overstate them as fully implemented.
- The broader multi-channel design discussions do not mean the SMS pipeline has been implemented end-to-end.

## 2.4 Implementation / verification state

The available record establishes architecture and product decisions, plus planning/review artifacts. It does **not** establish a completed production SMS pipeline, bank integrations, deterministic auto-record implementation, or end-to-end live SMS tests.

Known supporting artifacts discussed in the project include:
- `docs/implementation/SMS_SYNTHETIC_TEST_CORPUS_V1.md`
- `docs/implementation/implementation/SMS/` (SMS-specific records and decisions were visible in the local project screenshots; exact file inventory was not audited in this session)
- ADR-087 and ADR-088 in the project's ADR location
- Owner decision and policy review records from 2026-12-05 to 2026-12-08

## 2.5 Open SMS design items

- Resolve message fingerprinting vs source-message deduplication identity. HMAC fingerprinting using Android Keystore was discussed, but the final identity contract must be verified in the canonical decision records.
- Finalize exact sender-to-account linking and source-resolution contracts.
- Define deterministic thresholds and review routing without allowing uncertain records to auto-save.
- Confirm background SMS permission and Play policy implementation details in code.
- Confirm independent opt-in and backfill behavior.
- Register approved ADRs/decisions canonically in the repository where still pending.

---

# 3. Financial core / domain boundaries

- Ledger is the financial source of truth.
- `FinancialOperationEngine` applies financial effects.
- Position Register is not a General Ledger.
- Debt domain taxonomy includes Credit Cards, Loans, BNPL, Temporary Debt, Borrowed Money, and Rotating Savings/Saving Circle only after the user receives the amount.
- Temporary Debt is intended to be immutable and represented in liabilities.
- Scheduled Money is an owner-approved unified, derived presentation of expected future financial events/cash flows. Source financial domains retain ownership of their rules, schedules, occurrences, and execution lifecycle. It is not a new source of financial truth.
- ARCH-DEC-01 favors shared layers/contracts over a unified intake engine; domain ownership must remain clear.

Implementation status must be checked against the domain-specific records before claiming these designs are fully implemented. This record does not assert that all financial domains have completed persistence or integration.

---

# 4. Investment architecture

- Wafferly is a Personal Wealth Management product, not a brokerage or trading platform.
- Investments Domain V4 was approved as the architectural direction.
- The ledger remains the source of financial truth; `FinancialOperationEngine` applies effects; Position Register is a position projection/register, not a General Ledger.
- Local-first applies to investment data as well; Supabase sync remains optional.
- Market-data spend cap: 2,000 EGP/month; zero-cost-first; no real-time feed required for V1.
- Gold V1: Daleelak API selected as the data source; Gate A OPEN, Gate B OPEN, Gate C PARTIALLY VALIDATED, D5 BLOCKED, Schema V1 NOT APPROVED at the last recorded status.
- Silver V1 follows the Gold V1 philosophy.
- Stocks: EGX first, then selected Arab markets; no brokerage integration in V1.

These are product/architecture decisions and do not imply completed market-data or investment-domain production integration.

---

## 4.1 Current schema reconciliation continuation

The active owner-authorized schema review workstream and current stopping point are recorded in `docs/implementation/WAFFERLY_SCHEMA_V3_TO_PRIME86_RECONCILIATION_STATUS_2026-12-10.md`. Prime 86 remains a review base only, not a selected Schema V1. Schema Candidate Authority remains OPEN, and Gate C remains NOT PASS / EVIDENCE INCOMPLETE.

---

# 5. Immediate continuation instructions for an agent

1. Read the authoritative decision/ADR and implementation evidence referenced by the relevant workstream before changing code.
2. For Drift, continue from the isolated `drift2310` validation evidence. Do not rerun passing checks without cause and do not modify the protected main worktree.
3. Do not close Gate C based only on DDL/token parity. Complete semantic behavior, future migration, Android/runtime and release evidence.
4. Do not perform Hive cutover until candidate authority and the required gates are approved and closed.
5. For SMS, implement only against the approved contract: local-first, regex/rules-first, Suggest → Confirm → Save, deterministic Auto Record, review on currency mismatch, and no external raw-message AI parsing in V1.
6. Treat voice input as V1/P0, manual and on-device at launch; cloud remains closed pending compliance.
7. Update this record or the relevant existing domain record after meaningful technical work. Link evidence and distinguish owner approval, implementation, and verification.

---

# 6. Explicit limitations of this record

- This file consolidates the latest technical facts available from prior Wafferly work context; it is not a fresh audit of the local repository.
- Exact current Git status, local uncommitted changes, and the complete contents of all domain documents were not rechecked while preparing this record.
- Where canonical registration or code-level implementation was not confirmed, the record says so rather than assuming completion.
