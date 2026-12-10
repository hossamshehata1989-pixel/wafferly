# Wafferly — Gate C Schema V4 Structural PRAGMA Audit

**Evidence date:** 9 December 2026
**Repository:** `hossamshehata1989-pixel/wafferly`
**Reviewed branch:** `feature/drift-cutover`
**Reviewed remote branch tip:** `a60cdf33e545a8a0b77fc1e0bbd8705765501ead`
**Validation mode:** Isolated local Validation Copy; no production/source-package mutation
**Evidence disposition:** Structural PRAGMA comparison PASS; overall Schema Parity and Gate C remain open.

---

## 1. Executive result

A Structural PRAGMA Audit was completed against the D2 Candidate SQL artifact and the Drift 2.31.0-generated SQLite schema in the isolated Validation Copy.

**Result: `STRUCTURAL PRAGMA AUDIT COMPLETED` — Exit Code `0`.**

The audit iterated over **19 unique tables**. For every table, the following comparisons reported `MATCH`:

- `PRAGMA table_xinfo`
- `PRAGMA foreign_key_list`
- `PRAGMA index_list`
- `PRAGMA index_xinfo` for each index enumerated by the audit, including SQLite auto-indexes

No `MISMATCH` or `FAIL` appeared in the supplied terminal transcript.

This establishes structural metadata parity for the PRAGMA surfaces actually compared by this audit. It does not establish complete SQL semantic parity or close Gate C.

## 2. Exact validation scope and provenance

### 2.1 Candidate artifact

The audit resolved the candidate SQL to:

`D:\wafferly-cleanup-20261209\docs\implementation\schema_v4_core_d2_candidate.sql`

The candidate remained a candidate artifact. This audit does not select, promote, or approve it as the canonical schema.

### 2.2 Isolated Drift package

The audit was run from:

`D:\wafferly-cleanup-20261209\_validation\drift2310`

The diagnostic script used was:

`bin/diagnose_schema_v4_structure.dart`

The script's table inventory was corrected in the Validation Copy only: a duplicated `books` entry was removed after checking that the resulting list contained exactly 19 unique table names.

Post-correction script SHA-256:

`F2E5A60F97B910CF42CA31B12531D09AC3EA8EE2A0B41AA3A1E2AC424C68F667`

Static analysis was run with the direct Dart SDK executable:

```powershell
& 'C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe' --suppress-analytics analyze 'D:\wafferly-cleanup-20261209\_validation\drift2310\bin\diagnose_schema_v4_structure.dart'
```

Result:

```text
Analyzing diagnose_schema_v4_structure.dart...
No issues found!
```

The structural audit was then run from the Validation Copy and its output was captured using `Tee-Object`.

Log path:

`D:\wafferly-cleanup-20261209\_validation\drift2310\_audit\schema_v4_full_structural_audit.log`

Terminal completion:

```text
STRUCTURAL PRAGMA AUDIT COMPLETED

AUDIT EXIT CODE: 0
```

The terminal transcript supplied for this evidence record showed all 19 table sections and only `MATCH` outcomes.

## 3. Table coverage

The audit covered these 19 tables:

1. `accounts`
2. `books`
3. `chart_accounts`
4. `currencies`
5. `financial_corrections`
6. `financial_idempotency_receipts`
7. `financial_invalidations`
8. `idempotency_balance_changes`
9. `idempotency_mutations`
10. `idempotency_transactions`
11. `journals`
12. `ledger_accounts`
13. `ledger_entries`
14. `members`
15. `opening_balance_details`
16. `principals`
17. `reconciliation_details`
18. `schedule_occurrence_keys`
19. `transactions`

For each listed table, `table_xinfo`, `foreign_key_list`, and `index_list` returned `MATCH`. Every index detail emitted by `index_xinfo` also returned `MATCH`.

## 4. What this evidence proves

Within the exact comparison implemented by `diagnose_schema_v4_structure.dart`, the Candidate SQL database and Drift-created database agree on:

- table column metadata exposed by `table_xinfo`;
- declared foreign-key metadata exposed by `foreign_key_list`;
- index inventory metadata exposed by `index_list`;
- index-column metadata exposed by `index_xinfo`, including the SQLite auto-index entries shown in the transcript.

This is a meaningful structural parity result across all 19 tables, extending the earlier two-table structural audit of `accounts` and `ledger_accounts`.

## 5. What this evidence does not prove

This audit is not a complete Schema V4 semantic-parity or acceptance test. It does not, by itself, prove:

- semantic equivalence of all 46 triggers;
- semantic equivalence of the `posted_ledger_entries` view;
- seed-data equality or seed-data invariants;
- successful execution of `PRAGMA foreign_key_check` against populated representative data;
- all CHECK-constraint behavior and all constraint failure paths;
- full transaction, posting, correction, invalidation, or idempotency behavior;
- fresh-create versus versioned-upgrade equivalence;
- Android runtime compatibility;
- root-application Hive + Drift dependency/generator compatibility;
- production `FinancialOperationEngine` / `FinancialUnitOfWork` integration;
- Hive data migration or cutover readiness.

In particular, matching `foreign_key_list` metadata is not the same as running `PRAGMA foreign_key_check` on representative data.

## 6. Related evidence — keep classifications separate

The following earlier results remain separate evidence items and must not be silently upgraded by this audit:

| Evidence item | Result | Boundary |
|---|---|---|
| Drift 2.31.0 isolated package `pub get --enforce-lockfile --offline` | PASS | Isolated package only |
| Drift 2.31.0 Codegen | PASS | 51 outputs; circular-reference warning was reported and remains a review item |
| Drift 2.31.0 Analyze | PASS | Isolated package only |
| Migration probe | PASS | Synthetic migration mechanics only |
| Basic spike / schema SQLite probe | PASS | Probe-specific runtime coverage |
| Circular deferred-FK behavior probe | PASS | Tested pair-insert and orphan-at-commit scenarios only |
| Schema object inventory | PASS for names/counts | 19 tables, 14 indexes, 46 triggers, 1 view names matched |
| Candidate parity comparator | NOT PASS | Textual comparison produced false-positive-prone DDL mismatches and did not complete seed comparison |
| Structural PRAGMA audit — earlier two-table scope | PASS | `accounts` and `ledger_accounts` only |
| Structural PRAGMA audit — current 19-table scope | **PASS** | PRAGMA metadata surfaces listed in this report only |

The earlier object inventory's matching trigger/view names are inventory evidence, not proof that trigger/view definitions are semantically equivalent.

## 7. Next validation step

Proceed to a dedicated **Trigger & View Semantic Parity Audit** comparing the Candidate SQL and Drift-created database definitions and behavior.

That audit should:

1. Compare all 46 trigger definitions using a normalization strategy that handles SQLite identifier quoting and formatting without erasing meaningful semantics.
2. Compare the `posted_ledger_entries` view definition and representative query results.
3. Exercise representative trigger behavior, including both accepted and rejected operations where applicable.
4. Keep seed-data comparison and `PRAGMA foreign_key_check` as explicit, separately reported checks.
5. Preserve raw logs and exact commands in the Validation Copy.

Do not rerun successful probes without a specific new evidence need.

## 8. Gate and authority disposition

This report records one successful validation layer. It does not change any owner decision or gate authority.

| Item | Status after this audit |
|---|---|
| Current 19-table Structural PRAGMA Audit | **PASS** |
| Overall Schema V4 SQL↔Drift semantic parity | NOT YET PROVEN |
| Gate C | `PARTIALLY VALIDATED / EVIDENCE INCOMPLETE` |
| Gate A | `OPEN` |
| Gate B | `OPEN` |
| D5 | `BLOCKED` |
| Schema V1 approval | `NOT APPROVED` |
| Schema candidate promotion | NOT AUTHORIZED |
| Hive-to-Drift cutover | NOT AUTHORIZED |

Hive remains the current Source of Truth until a separately approved cutover. No schema selection, schema promotion, production wiring, dependency change, generated-code replacement, or application-code change is authorized by this evidence.

## 9. Repository change boundary

This document is an additive evidence note only. It must not be interpreted as a retrospective edit to the Patch 2A closeout record or the earlier Gate C Migration Probe Source Review.

The audit script correction and generated audit log remain in the isolated local Validation Copy. This report does not add those temporary diagnostic artifacts to the repository.

No source SQL, `.drift` file, generated `.g.dart`, package manifest, lockfile, ADR, or application code is changed by this report.

**Final disposition: 19-table Structural PRAGMA Audit PASS; Trigger/View, seed, live FK-check, and broader semantic parity evidence remain outstanding. Gate C remains PARTIALLY VALIDATED / EVIDENCE INCOMPLETE.**


---

## 10. Subsequent tokenized parity update — 2026-12-10

After the legacy textual comparator recorded a NOT PASS result with quote/format-sensitive false positives, a tokenized comparator was run in the isolated Drift 2.31.0 validation copy. Its tokenizer tests reported **7/7 PASS**, and the comparator reported **14 PASS assertions**, including normalized DDL token parity, schema-object inventory and currency / chart-account seed comparisons.

Evidence limits:
- An independent process exit code was not captured immediately for the comparator run.
- The detailed tokenized parity report was present in the local validation audit folder, but its dedicated Git path was not verified as registered at this update.
- This is lexical/structural and seed evidence, not runtime behavior evidence for all Triggers, the View, or financial workflows.

Accordingly, the legacy comparator's quote/format false positives should not be treated as the current DDL parity conclusion. The later tokenized assertions are the stronger recorded comparison, but they do not close the outstanding Trigger/View semantic, migration, Android/runtime, or Gate C acceptance requirements.

**Gate status is unchanged:** Gate C remains PARTIALLY VALIDATED / EVIDENCE INCOMPLETE; Gate A and Gate B remain OPEN; D5 remains BLOCKED; Schema V1 remains NOT APPROVED.
