# ADR-055 — Multi-Installment Financing Payment Allocation

**Status:** Accepted — Allocation Boundary; implementation deferred
**Decision date:** 2026-11-18
**Supersedes:** Earlier Accepted/implementation-stage copies whose automatic future-allocation rule conflicts with ADR-084
**Related:** ADR-052, ADR-053, ADR-054, ADR-062, ADR-063, ADR-084, ADR-075

## 1. Context

Earlier ADR-055 copies allowed automatic allocation to future installments. ADR-084 establishes the approved narrower default: ordinary automatic allocation stops after overdue and due-today obligations. Future installments require explicit user selection and confirmation.

This ADR is the canonical allocation boundary. It preserves ADR-054 component priority and ADR-062 strict overpayment rejection.

## 2. Ordinary automatic allocation

For an ordinary financing payment, consider only eligible installments with an outstanding obligation, in this order:

1. overdue installments, ordered by `dueDate ASC`;
2. installments due on the explicit allocation date;
3. stop — future-due installments are not automatically included.

When due dates are equal, order by stable `installmentId ASC`.

The allocation date is an explicit input. Domain logic must not read the machine clock implicitly.

## 3. Explicit future installment payment

A future-due installment may receive payment only when the user explicitly selects the target installment(s) and confirms the selection before submitting the financial operation.

- The confirmed installment IDs form part of the operation's explicit eligible scope.
- The allocator must not infer future targets from excess amount, chronological continuation, or a generic “pay extra” action.
- The operation must preserve which future installment(s) the user selected.
- A displayed suggestion is not a selection or confirmation.
- The operation must not silently widen its scope to another future installment.
- Any overdue or due-today installments are included only when the operation contract explicitly includes them in the confirmed eligible scope.

Without an explicit future target, an ordinary payment that exceeds overdue plus due-today obligations is rejected before financial mutation under ADR-062.

## 4. Installment eligibility and ordering

An installment is ineligible when it is fully settled, cancelled, superseded, or otherwise not payable under the applicable contract state. Only positive outstanding obligations may receive allocation.

Installment seniority and component priority are separate deterministic steps: select/order installments first, then allocate within each selected installment.

## 5. Componentized allocation

For an installment with a confirmed component breakdown, ADR-054 applies:

`Fees → Interest → Principal`

Partial allocation is allowed. A partial payment may settle only part of the current component; remaining component amounts stay outstanding.

## 6. Total-only allocation

For a schedule whose provider-confirmed installment amount has no reliable Principal / Interest / Fee breakdown:

- preserve the total-only amount;
- do not invent component values;
- allocate a payment against the installment's aggregate outstanding total;
- retain allocation provenance and aggregate paid/remaining amounts;
- do not report a component-level fee/interest/principal payment breakdown that the source does not support.

ADR-054 component priority applies only to componentized schedules. The schema must distinguish componentized allocation rows from aggregate total-only allocation rows.

## 7. Strict overpayment boundary

ADR-062 remains authoritative:

- a pure calculator may return `unallocatedAmount`;
- a financial payment operation must reject any non-zero unallocated remainder against its explicitly confirmed eligible scope;
- rejection occurs before financial mutation;
- no credit balance, refund, future principal reduction, or persisted unallocated shadow balance is inferred.

For an ordinary payment, eligible scope is overdue plus due-today installments only. For an explicitly confirmed future-payment operation, scope contains only the confirmed targets and any other obligations explicitly included by the operation contract. The allocator must never silently widen that scope.

## 8. Allocation effectiveness and correction safety

An allocation contributes to effective installment settlement progress only while its originating Financial Operation remains effective.

- Allocation records reference the existing Financial Operation / Transaction identity.
- Do not create a duplicate Payment entity or duplicate financial transaction.
- Preserve allocation history when an originating operation is corrected or reversed.
- Financial corrections/reversals use the Financial Operation Engine's supported mechanism.
- Financing code must not directly edit/delete posted financial truth.

This is an effectiveness invariant; it does not activate the full reversal/refund workflow in ADR-063.

## 9. Fees

A fee participates in allocation only when it is an actual applicable obligation linked to the financing contract/installment and supported by an explicit contractual or assessment basis.

Manual entry, SMS, or import channel alone does not prove a contractual fee. A scheduled fee must not be duplicated by a separate FeeRecord for the same charge. Overdue status alone does not assess a late fee; ADR-057 remains separate.

## 10. Persistence and atomicity boundary

This ADR defines allocation semantics only. It does not authorize a new persistence model or direct financial writer.

When implementation is authorized, the financial operation, all installment/component or aggregate allocation records, and the durable idempotency receipt/result must commit or roll back atomically in the same database transaction.

No committed payment may exist without its corresponding allocations, and no committed allocation may exist without its originating effective payment operation.

## 11. Non-goals

This ADR does not authorize:

- Hive model/adapter/type ID changes or Drift DDL before migration gates close;
- Financial Operation integration before Gates A, B, and C close;
- automatic future allocation;
- early principal prepayment or future-interest recalculation;
- late-fee assessment;
- refund/credit-balance/persisted unallocated paths;
- rescheduling, restructuring, or contract replacement;
- FX conversion;
- deletion or rewriting of historical allocation records.

## 12. Required verification

- overdue ordered by due date then stable ID;
- due-today after overdue;
- ordinary allocation never includes future installments;
- future installment requires explicit selected ID and confirmation;
- operation cannot allocate to an unselected future installment;
- eligible scope is not silently widened;
- component order is Fees → Interest → Principal for componentized schedules;
- total-only schedules allocate only against aggregate totals and never fabricate components;
- partial allocation preserves exact remaining component/aggregate amounts;
- settled/cancelled/superseded installments receive no allocation;
- strict overpayment rejection occurs before mutation;
- allocation effectiveness follows originating Financial Operation state;
- history remains preserved after correction/reversal;
- fee is not duplicated and unverified fee does not increase obligation;
- payment, allocations, and durable receipt/result are atomic and idempotent after migration gates close.

**Verification status:** This ADR records the approved design boundary. No implementation or tests are claimed by this documentation review.
