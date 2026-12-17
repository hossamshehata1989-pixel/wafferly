# Phase 3.1 — Baseline Fingerprint Record

**Date:** 17 Dec 2026
**Branch:** `phase3/uow-gates-20261217`
**Source commit:** `62d3191` ("feat: Phase 3 initial Drift baseline with governed catalogs (Phase 3.1a)")

## New baseline (current)

**File:** `lib/infrastructure/database/schema/schema_v4_phase3_initial_baseline.drift`

| Identity | Value |
|---|---|
| Git blob SHA-1 | `af3bf641f42e93afe57a564bbaa1df65d739bfa5` |
| Raw SHA-256 (committed blob bytes, 62,237 bytes) | `0a71627d3b1be44fe508bc2ae0bb2eb676fa0ec16403d0f5f346bbc022516d4b` |
| Canonical SHA-256 | `70297ac560cb207b7b6bd06db07ecb5058dc32bf26c659b4a9e4b6dec0cdc15f` |
| Inventory | 22 tables, 18 indexes, 59 triggers, 1 view |
| `user_version` | 1 |
| Seeds | 6 currencies, 7 chart accounts, 16 account types, 2 operation namespaces |

## Superseded (retained unchanged in the repository as history)

**File:** OD-02 baseline `lib/infrastructure/database/schema/schema_v4_prime86_successor.drift`

| Identity | Value |
|---|---|
| Git blob SHA-1 | `f80e67a7537ecff45ab0af1f36bb610f0c0e7179` |
| Raw SHA-256 | `d0187fee2e703bba610f506638d37f25a40cb1c33c3b3b4b16a01ac9efac7899` |
| Canonical SHA-256 | `0eec1a2da110a6ad9c4688fc8a6b13f05e39680f2049efa9669ee226aeb56b94` |
| Inventory | 20 tables, 18 indexes, 54 triggers, 1 view |

## Method

All values are computed from the committed Git blob, not from the working-tree file. (On Windows with `core.autocrlf=true`, the working-tree copy has CRLF line endings and gives a different raw hash.)

- **Blob SHA-1:** `git rev-parse <commit>:<path>`
- **Raw SHA-256:** SHA-256 of `git cat-file blob <commit>:<path>`
- **Canonical SHA-256:** the OD-02 method, applied to the same blob bytes:
  1. Convert CRLF and lone CR to LF.
  2. Strip trailing LFs.
  3. Hash with SHA-256.

**Check:** the same commands, run on the OD-02 blob at this commit, reproduce all three recorded OD-02 values above.
