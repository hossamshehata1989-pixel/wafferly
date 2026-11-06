# ADR-081 — Money Persistence and Precision

**Status:** Accepted
**Date:** 2026-11-06
**Decision authority:** Explicit user approval in Gate D — Approved Decisions, Executable Schema & SQLite Proof (submitted 2026-11-06).
**Scope:** Exact currency-amount persistence and arithmetic boundaries for local SQLite/Drift financial records.
**Related:** ADR-034 (Exact Money Representation), ADR-075 (Hive to SQLite + Drift Cutover), ADR-082 (Books, Accounts, Ledger and Balance Authority).

## Context

Wafferly domain money is `Money` backed by `Decimal` (`lib/core/money/money.dart`), while current Hive transaction, ledger-entry and budget models include `double` storage. SQLite `REAL` is approximate and cannot be the authoritative representation for currency amounts. Currency amounts have different minor-unit scales; investment quantities/unit prices have their own precision and are not currency amounts.

## Decision

1. Persist a currency amount as a signed SQLite 64-bit `INTEGER` count of minor units, tagged with the applicable currency code/scale. The supported absolute monetary maximum is `9,000,000,000,000,000` minor units.
2. Every non-null money column must enforce integer storage and this inclusive range using a CHECK equivalent to:

   `typeof(amount_minor) = 'integer' AND amount_minor BETWEEN -9000000000000000 AND 9000000000000000`

   Nullable money fields may be NULL explicitly. Positive-only operation/journal amounts additionally require `amount_minor > 0`. Integer/range checks apply on INSERT and UPDATE through SQLite CHECK behavior; do not duplicate them with redundant triggers.
3. Domain arithmetic remains `Decimal` through `Money`. One dedicated persistence adapter converts Decimal ↔ integer minor units. Conversion to storage succeeds only when the value is exactly representable at that currency scale and within the supported bound. The adapter rejects excess precision and overflow; it never rounds.
4. Launch currency scales are EGP=2, USD=2, EUR=2, SAR=2, AED=2. KWD=3 is optional at launch, but the precision/conversion test suite must cover scale 3. Adding a currency row is not by itself proof the complete product supports that currency: input, formatting, conversion, display and arithmetic behavior must be validated.
5. The named rounding rule for operations that explicitly authorize rounding is `HALF_AWAY_FROM_ZERO`: +1.5→+2, -1.5→-2, +1.4→+1, -1.4→-1 when rounding to an integer. It may be used only by named domain operations that authorize it (for example approved percentage, interest or FX calculations). There is no universal rounding pass. The persistence adapter rejects inexact values.
6. Gold weights, share quantities, unit prices and other asset quantities use exact Decimal or an approved asset-specific scaled representation. Currency minor-unit scale must not determine quantity or unit-price precision.
7. Check every resulting account balance and financial aggregate against the supported range. Never use SQLite `total()` or cast money to `REAL`; never aggregate money in Dart `double`. SQLite `SUM(INTEGER)` is allowed only when the aggregate input bound is proven safe. If it is not proven safe, retrieve rows and accumulate with checked `BigInt`/Decimal, then validate the final value before returning. SQLite integer overflow must fail explicitly and must never be converted to an approximation. Avoid `abs()`-based range checks where signed-minimum overflow could matter.

## Rationale

Integer minor units give SQLite exact storage and enforceable type/range checks for ordinary currency amounts. Decimal remains the domain representation and avoids making database scale policy leak into business arithmetic. Rejecting excess precision at the adapter prevents persistence from changing user intent. Explicit half-away rounding is deterministic for the few operations that authorize rounding, but is not appropriate as a general storage behavior.

## Consequences and constraints

- Existing Hive doubles are a legacy boundary. Any future import must detect values that cannot be represented exactly and surface them; it must not silently round or reinterpret currency scale.
- Aggregate size depends on history, so a single row maximum does not prove that an account balance sum fits a SQLite integer. Repository accumulation must use a proven bound or checked arbitrary precision.
- Every monetary field, including contract principal, installment components, correction snapshots, reconciliation values, budget amounts and FX amounts, must state nullability and currency context and use the same persisted range.
- Investment unit precision is modeled separately from currency scale.
- ADR-034 remains authoritative for exact domain money. This ADR specifies the approved local persistence encoding and limits for the Gate D scope.

## Rejected alternatives

- SQLite `REAL`/Dart `double`: approximate binary representation can corrupt exact monetary results.
- Silently rounding inside the adapter: loses source precision and hides policy decisions.
- Persisting currency amounts as unconstrained decimal text: lacks the approved integer/range contract and consistent database validation.
- Applying one rounding rule globally: domain operations have different exactness and rounding requirements.
- Using currency scale for gold/share/unit price precision: those quantities have independent measurement precision.

## Validation implications

Tests must cover scale conversion for EGP/USD/EUR/SAR/AED and KWD, exact conversion and rejection of excess precision, signed range boundaries, integer storage checks on INSERT and UPDATE, REAL rejection, half-away examples in both signs, intermediate/final aggregate overflow and large positive/negative movement. Tests must prove no approximate `total()`/REAL aggregation path is used. Currency catalog inclusion alone is not a support test.
