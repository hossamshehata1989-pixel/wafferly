# SMS Synthetic Corpus Semantic Review — V1.1

Date: 2026-10-18

## Result

The prior corpus was re-reviewed and revised before the reader patch is accepted. The central correction is that its invented texts must not look like verified bank examples: all cases now use neutral identifiers (`syn_001` onward), all `provider_id` values are `unknown`, and all provider-format verification flags remain false.

- Case count: 80
- Unique IDs: 80
- Arabic-Egyptian: 40
- English: 40
- Dispositions: {'propose': 30, 'clarify': 29, 'ignore': 19, 'match_existing': 2}
- Event counts: {1: 57, 0: 19, 2: 4}
- All messages synthetic: True
- All direct financial writes blocked: True

## Material findings and corrections

1. **False provider association risk:** IDs such as `cib_001` and `nbe_001` could read as real provider-specific samples. Replaced them with neutral IDs and changed all issuer labels to `unknown`.
2. **Message lifecycle vs exact replay:** the contract now separates `replay_of` (identical message text) from `related_case_id` (different message that might describe the same pending-to-posted event). The latter remains `clarify` until a multi-field match supports the relationship.
3. **Compound messages:** added `event_count`; compound purchase/fee and transfer/fee cases cannot be flattened to a single amount or event type.
4. **OTP with money-like fields:** added Arabic and English OTP cases mentioning an amount; expected outcome remains ignore with no financial amount retained.
5. **Localized numeric forms:** added a synthetic Arabic-Indic digits/separators case and a malformed English grouping case that must not be guessed.
6. **Negation:** added a rejected transaction that explicitly says no funds were debited.
7. **Existing-match safety:** a non-replay `match_existing` fixture must include payee and event date in addition to event type/amount/currency. Amount-only matching is insufficient.

## Counts by expected disposition

| Outcome | Count |
|---|---:|
| `propose` | 30 |
| `clarify` | 29 |
| `ignore` | 19 |
| `match_existing` | 2 |

## Limits

This is a fixture-data and source review only. The expected outcomes are reasoned synthetic targets, not measurements from a running parser and not validated against real SMS from CIB or any other provider. This environment has no `dart` or `flutter` executable, so Flutter tests and `flutter analyze` were not executed. They must be run in the full Wafferly repository before integrating the patch.
