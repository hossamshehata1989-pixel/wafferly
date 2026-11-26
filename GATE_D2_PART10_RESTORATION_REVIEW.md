# Gate D2 — Part 10 Candidate Restoration Review

**Status: restoration candidate prepared; project acceptance still pending user-side Drift codegen and parity.**

## Scope

This candidate is based on the Gate D2 SQL candidate that passed the previous Part 9 SQL ↔ Drift parity run. It keeps the approved identity/provenance amendments and restores Gate D1 financial safeguards that were removed from the candidate without a documented replacement. It does not modify the official `schema_v4_core.sql` file and does not perform a migration or application cutover.

## Restorations

### Eight triggers restored

1. `currencies_identity_scale_immutable` — Currency code and minor-unit scale remain immutable; `input_enabled` remains adjustable.
2. `account_system_identity_immutable` — Account origin/system key cannot be changed after creation.
3. `system_account_classification_immutable` — System Account classification and Ledger mapping cannot change. Adapted to the D2 Account schema by removing references to the retired `owner_id` and `member_id` columns.
4. `transaction_insert_must_be_draft` — Transactions must enter through the Draft state.
5. `transaction_account_currency_and_semantics_update` — Draft Transaction updates preserve account currency and transaction-type/account semantics.
6. `transaction_frozen_after_journal_post` — Event data is frozen after a Journal is posted and before the Transaction's final Posted transition. The restored trigger also freezes the new `initiated_by_principal_id`, while retaining `actor_member_id` as Selected Member Actor.
7. `journal_insert_must_be_draft` — Journals cannot be inserted directly as Posted.
8. `ledger_entry_draft_only_update_validation` — Ledger Entry updates require a Draft Journal, matching Ledger Account currency, and matching Transaction/Journal date snapshots.

### Existing guard repaired

`ledger_account_mapping_update_guard` was retained but had lost its Chart Account compatibility check. That check is restored: a linked Ledger Account must use a non-system Chart Account whose class matches `linked_account_nature`.

### Structural safeguards restored

- Restored `UNIQUE (book_id, account_id, currency_code)` on `accounts`, which is the parent key required by the Balance Change composite foreign key.
- Restored the composite FK from `idempotency_balance_changes(book_id, account_id, currency_code)` to the matching Account tuple.
- Restored `ledger_entries.line_number BETWEEN 0 AND 999`, consistent with the retained 1000-line arithmetic bound.
- Restored `posted_ledger_entries`, which exposes rows only when both the Journal and its Transaction are Posted.

## D2 identity decisions preserved

- `books.owner_principal_id` references `principals`.
- `accounts.owner_id` and `accounts.member_id` remain absent from the target schema.
- `transactions.initiated_by_principal_id` remains separate from `transactions.actor_member_id` (Selected Member Actor).
- Corrections, Invalidations, and Idempotency Receipts retain Principal initiator provenance.
- Reconciliation details do not duplicate parent Transaction provenance.

No Principal was invented for system/scheduled flows; their provenance representation remains an open decision outside this restoration scope.

## Static SQLite validation performed in the preparation environment

Using SQLite 3.46.1, the restored SQL candidate and the raw DDL statements from the restored `.drift` file both executed successfully and produced the same 80 object names/types. The SQL candidate contained:

| Object | Count |
|---|---:|
| Tables | 19 |
| Explicit indexes | 14 |
| Triggers | 46 |
| Views | 1 |
| **Total objects** | **80** |

A separate SQLite fixture exercised and passed the restored safeguards: Currency immutability, adjustable `input_enabled`, System Account identity/classification immutability, Chart Account mapping compatibility, Balance Change composite currency FK, Draft-only Transaction/Journal insertion, Draft Transaction account/currency update validation, Ledger Entry update validation, line 999 acceptance / line 1000 rejection, Journal-posted/Transaction-draft balance-view exclusion, Transaction initiator/event freeze, and a clean `PRAGMA foreign_key_check`.

**Environment limitation:** Dart/Drift code generation could not be run in this preparation environment. The supplied Dart codegen probe and SQL ↔ generated-Drift parity probe must still pass on the user's Windows project before this candidate is accepted.

## Required user-side acceptance sequence

1. Place the restored SQL candidate at `docs/implementation/schema_v4_core_d2_restored_candidate.sql`.
2. Replace both staged copies of `schema_v4_core.drift` with the supplied restored `.drift` file: `lib/schema_v4_core.drift` and `drift_probe/lib/schema_v4_core.drift`. These staged files should have identical SHA256 hashes.
3. Copy the three supplied Dart probes into `drift_probe/bin/`.
4. From `D:\wafferly\drift_probe`, run `dart --suppress-analytics run build_runner build`.
5. Run `dart --suppress-analytics run bin/run_schema_v4_codegen_probe_restored.dart`.
6. Run `dart --suppress-analytics run bin/run_schema_v4_restoration_probe.dart`.
7. Run `dart --suppress-analytics run bin/compare_schema_v4_parity_restored.dart`.

Expected codegen/parity counts: 19 tables, 46 triggers, 14 explicit indexes, 1 view, 80 total named schema objects; six Currency seeds; seven Chart Account seeds; clean foreign-key checks; no DDL mismatches.

Do not overwrite `docs/implementation/schema_v4_core.sql`, do not wire the generated database into the application, and do not start the persistence boundary until all user-side tests pass and this restored candidate is reviewed.
