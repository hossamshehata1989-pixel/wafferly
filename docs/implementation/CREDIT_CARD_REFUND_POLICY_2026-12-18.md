# Financed Purchase Refund Policy — V1 (Credit Card and BNPL)

**Status:** Proposed (rev 5)
**Date:** 2026-12-18
**Revision history:**
- rev 1 (b467bf6): card refunds.
- rev 2 (ee1a24a): ChatGPT review of rev 1 applied (partial item refunds, ADR-058 reference, cancellation vs termination, credit balance, item cap, posting period, FX, cash refunds, links).
- rev 3 (9b8c2d2): owner decision: provider plan changes after a refund are entered manually; BNPL refunds in V1.
- rev 5: ChatGPT final review of dc6ea1a: common underlying refund reference; ADR-063 / ADR-061 paths marked as V1 only with FIN-MVP Amendment 03 (owner decision pending).
- rev 4: ChatGPT review of rev 3 applied (12 required changes): product-neutral definition and links, BNPL split posting, lifecycle conditional on liability extinguishment, ADR-063 separation for BNPL, revision rules moved to ADR-058 Addendum 01 and FIN-MVP Amendment 02.
**File name:** kept from rev 1 for traceability. The scope is now card and BNPL.
**Related:** ADR-035, ADR-050, ADR-052, ADR-053 + Add. 01, ADR-058 + **Addendum 01**, ADR-061, ADR-063, ADR-069, ADR-070, ADR-080 + Addendum 01, FIN-MVP V1.4 + **Amendment 02** + Amendment 03 (Proposed), Decision Package B9, `CREDIT_CARD_DEBT_COMMAND_INVENTORY_2026-12-18.md` (gap 4)
**Migration alignment (enum Option C):** two operation namespaces, each added by an approved baseline change with D-13 allow-list parity and its own posting-validation branch:
- `card_refund`: Generic Debt Core → `CreditCardDebtAdapter` (`CardRefund`).
- `bnpl_refund`: Generic Debt Core → `BnplDebtAdapter` (`BnplRefund`).
Plus a non-financial schedule-revision command (ADR-058 Addendum 01). No new `transaction_type`.

## 1. What a refund is

A **merchant refund** is real money given back by a merchant for a purchase financed by a credit card (`card_refund`) or by BNPL (`bnpl_refund`): a return or a cancelled order. The two products use separate specialist paths.

Three separate truths, never mixed:
1. **Merchant refund:** a financial event, posted through the product adapter (this policy).
2. **Schedule revision:** the provider's new future installments, entered manually; no journal (ADR-058 Addendum 01).
3. **Financing-payment refund:** money returned for installments already paid; a separate compensating event (ADR-063).

A refund is **not** a correction (B8). It is a new event on its own date and never rewrites the original purchase.

## 2. Posting

Let R = merchant refund amount, split by where the money actually went:
- R_L = part credited against the financing liability (card liability or BNPL liability);
- R_C = part actually received in an asset account (cash/bank);
- R = R_L + R_C.

| Leg | Debit | Credit |
|---|---|---|
| Liability reduction | Card or BNPL liability: R_L | |
| Money received | Receiving asset account: R_C | |
| Spending reversal | | Expense (original category of the charge or item line): R |

- One logical operation; either leg may be zero, but R > 0.
- One underlying merchant/provider refund may be posted as **several** refund operations (for example when part of it can only be applied after an ADR-063 payment refund restores the liability). Each has its own operation id and idempotency; all carry the same **underlying refund reference**, and together they are one refund, not separate payouts.
- R_C is posted **only when the user confirms the money actually arrived** in that account. Wafferly never assumes excess over the liability is cash.
- The original category's spending is reduced. A refund is never income.
- If the item lines of one refund have different categories, there is one credit per item line.

## 3. Links

Each refund links to, as applicable:
- the original card charge (single-line card purchase), or the original item line and its `PurchaseGroup` (card or BNPL itemized purchase, ADR-080 Addendum 01 §2.7);
- the financing contract (card conversion under ADR-070, or BNPL contract).

Refunded amounts, destinations and categories are read from the refund's own transactions. No refunded totals or balances are stored on the purchase, item, group or contract.

## 4. Rules

1. R > 0; R_L ≥ 0; R_C ≥ 0.
2. **Item / charge cap:** cumulative refunds linked to a charge or item line, across **all destinations**, cannot exceed its original amount. Checked **inside the same database transaction**, so concurrent attempts cannot exceed it.
3. Partial and multiple refunds are allowed within the cap.
4. **Card:** R_L may exceed the card's current balance (§5). The cap is never compared with the card balance.
5. **BNPL:** R_L ≤ the contract's current effective outstanding liability. No BNPL credit balance in V1. Any excess the provider pays back is R_C, only once received.
6. **Currency:** the original purchase, the refund and the receiving account must all be in the currency of the card liability account (card) or of the BNPL contract (BNPL). Otherwise the refund is **rejected as unsupported in V1**. No silent conversion and no reuse of an original converted equivalent.
7. Book, Principal Initiator and idempotency as for every operation (B6/B7).
8. The Core routes the typed command; the adapter prepares the FinancialOperation; the engine writes it in one UnitOfWork.

## 5. Card credit balance

A valid card refund can exceed what the card owes. Example: the card owes EGP 500 and a valid EGP 1,000 refund posts. The card now has a **EGP 500 credit balance**.
- Allowed; shown as "you have EGP 500 credit", not a negative amount due.
- Storage (negative liability or explicit credit presentation) is fixed at the Phase 3 schema gate, with no second account or shadow balance.

## 6. Statement period and reporting

- The refund date is when the bank or provider posted it. On a card it is a credit in **the cycle where it is posted**.
- Closed statements are never rewritten (ADR-050). Closed reporting periods are not silently restated.
- Period reports show the refund in its posting period; lifetime and category net spend include it.

## 7. Financed purchases: what happens to the plan

| Case | V1 behaviour (card and BNPL) |
|---|---|
| **A. Partial refund, plan unchanged.** | Post the refund (§2). Contract and schedule **unchanged**. |
| **B. Partial refund, provider changes the plan.** | Post the refund (§2). Then the user records the provider's new installments by a **refund-caused, provider-entered schedule revision** (ADR-058 Addendum 01; FIN-MVP Amendment 02). Wafferly calculates nothing. A revision never reduces the liability; a real waiver is a separate financial operation. |
| **C. Full refund.** | Post the refund. The contract changes under ADR-061 **only when the provider has actually extinguished the financing obligation**, meaning the liability for this contract is fully cleared by the recorded financial events: **cancellation** if not yet activated, **termination** with an explicit effective date if active. Future rows after that date are superseded or cancelled; settled rows stay. |
| **C′. Full refund received only in cash while the liability remains.** | The contract stays **active**. The user still owes the provider. The remaining obligation stays on the liability and its schedule. |

**V1 scope note.** FIN-MVP V1.4 defers the ADR-063 financing-payment refund workflow and ADR-061 closure transitions. Case C and the ADR-063 path below are V1 behaviour **only if FIN-MVP Amendment 03 is approved**; otherwise they are future scope, and in V1 a full refund that clears the liability is followed by a refund-caused revision with no remaining rows, leaving formal closure for later.

**Payments already made (ADR-063).** If the provider also returns installments the user had already paid, that return is a **separate financing-payment refund under ADR-063**, recorded on its own. The merchant refund does not reverse those payments, and the purchase expense is reversed exactly once (by the merchant refund).

### Worked examples (BNPL; card is the same with the card liability)

**Full refund, nothing paid yet, down payment returned.** P = 12,000, D = 2,000 cash, F = 10,000. Provider cancels the plan and returns D to cash.

| Account | Debit | Credit |
|---|---|---|
| BNPL liability | 10,000 | |
| Cash/bank | 2,000 | |
| Item expense categories | | 12,000 |

Liability 0, cash +2,000, all item categories reversed, net worth back to pre-purchase. Contract: ADR-061 cancellation or termination.

**Full refund after 2,000 of installments paid.** Same purchase. The user paid 2,000 of installments (Dr BNPL liability / Cr bank), so the liability is 8,000. The provider cancels the plan, returns the 2,000 of installments to the bank and the 2,000 down payment to cash.

1. **Financing-payment refund (ADR-063)** for the 2,000 of installments: a compensating transaction, Dr bank 2,000 / Cr BNPL liability 2,000. The original payments stay unchanged as history; allocations get compensating events (ADR-063). Liability is back to 10,000. No category effect.
2. **Merchant refund (`bnpl_refund`)**, R = 12,000:

| Account | Debit | Credit |
|---|---|---|
| BNPL liability (R_L) | 10,000 | |
| Cash (down payment, R_C) | 2,000 | |
| Item expense categories | | 12,000 |

Result: liability 0; bank and cash each back by 2,000; payment history intact; purchase expense reversed exactly once (12,000, only by the merchant refund); contract cancelled or terminated under ADR-061 only after both events are recorded.

If the user records the merchant refund **first**, R_L is capped at the then-outstanding 8,000, so that refund is R = 10,000 (8,000 + 2,000 cash). When the ADR-063 payment refund later restores 2,000 to the liability, a second `bnpl_refund` of 2,000 clears it. That second operation is the **remaining portion of the same merchant refund** (same underlying refund reference), not a new payout. Total merchant refunds = 12,000, within the cap. The result is the same.

## 8. Out of scope in V1

Chargebacks and disputes; cashback or rewards; merchant store credit; foreign-currency refunds (§4 rule 6); BNPL credit balances; automatic plan recalculation; schedule revisions not caused by a refund; restructuring (ADR-058 §3B).

## 9. Tests

1. Card full refund to the card: liability and category spend decrease; refund in the current cycle.
2. Partial then second partial refund; a third exceeding the original is rejected.
3. Card purchase refunded in cash: card unchanged; receiving account and category updated.
4. Itemized group: one-item refund affects only that item's category; card + cash refunds together cannot exceed the item amount.
5. Case A (card and BNPL): contract and schedule unchanged.
6. Case B: refund, then revision 778 × 9 per ADR-058 Addendum 01 tests; no journal from the revision.
7. *(V1 only with Amendment 03)* Case C card: full refund clears the liability for the plan → cancellation before activation, termination after; settled rows unchanged.
8. Case C′: full refund received only in cash while the liability remains → contract stays active.
9. Card credit balance: owes 500, refund 1,000 → credit 500, accepted.
10. Refund after statement close: closed statement unchanged; refund in a later cycle.
11. FX: USD purchase on an EGP card, or currency mismatch with the BNPL contract → rejected.
12. Concurrent refunds cannot exceed the cap; idempotent retry gives one effect.
13. BNPL split: R_L up to the outstanding liability plus R_C confirmed as received; R_L above the liability rejected; unconfirmed R_C not posted.
14. *(V1 only with Amendment 03)* BNPL full refund with cash down payment returned (worked example 1).
15. *(V1 only with Amendment 03)* BNPL full refund after paid installments (worked example 2), in both orders: payment history intact, ADR-063 refund separate (Dr bank / Cr liability), purchase expense reversed exactly once, liability zero only after both events, contract terminated only then.
16. Routing: `CardRefund` → card adapter, `BnplRefund` → BNPL adapter; the Core writes nothing itself.
17. An ADR-063 financing-payment refund is not accepted as `card_refund` or `bnpl_refund`.
