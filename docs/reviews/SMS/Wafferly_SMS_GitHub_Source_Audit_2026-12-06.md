# Wafferly SMS / Financial Message Parsing — GitHub Source Audit

**Audit date:** 2026-12-06  
**Scope:** Source code, parser flow, templates, tests, data persistence, and repository license.  
**Important:** This is a code-reading audit of the listed `main` commits. I fetched and inspected source files through the GitHub connector. I did **not** clone/build these repositories or execute their test suites. Existing tests are therefore reported as present in source, not as independently passing in this audit. No external code was copied into Wafferly.

## Snapshot identifiers

| Repository | Branch / inspected commit | License from repository `LICENSE` |
|---|---|---|
| [peteretelej/sms-transaction-parser](https://github.com/peteretelej/sms-transaction-parser) | `main` — `3145d9e936966747865d0f2252664344af099cff` | Apache-2.0 |
| [ahmedalaishat/hisabak](https://github.com/ahmedalaishat/hisabak) | `main` — `765ca9b859812a1f01493371a5ccaf1b3cac1f14` | MIT |
| [allwin-antony/Expense_tracker](https://github.com/allwin-antony/Expense_tracker) | `main` — `5ee9df2318cf26bc04e1a4dd9a3bafe184b818a0` | Apache-2.0 |
| [ritesh-kanwar/Cashiro](https://github.com/ritesh-kanwar/Cashiro) | `main` — `40a387fd0bb87bdc51c80124e0fbf084e8a2b2ce` | AGPL-3.0 |

---

## 1. `sms-transaction-parser` — strongest parser-engine reference

### Files inspected

- [`ParserTemplate.kt`](https://github.com/peteretelej/sms-transaction-parser/blob/main/src/commonMain/kotlin/io/github/peteretelej/smstransactionparser/ParserTemplate.kt)
- [`TemplateRegistry.kt`](https://github.com/peteretelej/sms-transaction-parser/blob/main/src/commonMain/kotlin/io/github/peteretelej/smstransactionparser/TemplateRegistry.kt)
- [`TemplateParser.kt`](https://github.com/peteretelej/sms-transaction-parser/blob/main/src/commonMain/kotlin/io/github/peteretelej/smstransactionparser/TemplateParser.kt)
- [`ParseResult.kt`](https://github.com/peteretelej/sms-transaction-parser/blob/main/src/commonMain/kotlin/io/github/peteretelej/smstransactionparser/ParseResult.kt)
- [`ParsedTransaction.kt`](https://github.com/peteretelej/sms-transaction-parser/blob/main/src/commonMain/kotlin/io/github/peteretelej/smstransactionparser/ParsedTransaction.kt)
- [`TransactionGate.kt`](https://github.com/peteretelej/sms-transaction-parser/blob/main/src/commonMain/kotlin/io/github/peteretelej/smstransactionparser/TransactionGate.kt)
- [`FallbackMatcher.kt`](https://github.com/peteretelej/sms-transaction-parser/blob/main/src/commonMain/kotlin/io/github/peteretelej/smstransactionparser/FallbackMatcher.kt)
- [`BuiltinTemplates.kt`](https://github.com/peteretelej/sms-transaction-parser/blob/main/src/jvmMain/kotlin/io/github/peteretelej/smstransactionparser/BuiltinTemplates.kt)
- [`KenyaRegistryRoutingTest.kt`](https://github.com/peteretelej/sms-transaction-parser/blob/main/src/jvmTest/kotlin/io/github/peteretelej/smstransactionparser/KenyaRegistryRoutingTest.kt)
- [`FallbackMatcherTest.kt`](https://github.com/peteretelej/sms-transaction-parser/blob/main/src/jvmTest/kotlin/io/github/peteretelej/smstransactionparser/FallbackMatcherTest.kt)

### What the code actually does

- Templates are data (`ParserTemplate`), with sender ID, anchors, named fields, direction, revision, and active flag.
- `TemplateRegistry` normalizes sender IDs, routes by sender, keeps the highest revision per template ID, and drops inactive revisions.
- `TemplateParser` confirms literal anchors and extracts amount, merchant, reference, balance, fee, and date.
- It returns a sealed `ParseResult`: either a parsed object or an explicit failure (`NO_ROUTE`, `NO_MATCH`, `INCOMPLETE`). It does not return null to mean several different things.
- Its fallback matcher looks for transaction-shaped messages. It blocks OTP/marketing/failure wording and refuses to treat refunds/reversals as new ordinary transactions. It marks ambiguous direction/currency cases as `LOW` confidence with a review reason.
- Money is represented as `Long` minor units with ISO 4217 currency exponent handling, rather than binary floating point.
- README states 27 built-in templates are Kenya-specific and exercised by golden fixtures; other regions use a less reliable fallback without provider-specific templates.

### Fit for Wafferly

**Adapt the architecture, do not add this JVM library directly.** The most useful pieces are the template registry/revision model, sender routing, explicit parse outcomes, and confidence/review distinction. They map well to a Dart `ProviderRegistry` and Wafferly's `FinancialUnderstandingProvider` boundary.

Do not copy its financial result type as-is: `ParsedTransaction` contains the raw SMS body and a SHA-256 hash derived from sender plus body, whereas Wafferly's privacy/idempotency decisions distinguish HMAC `messageFingerprint`, `candidateId`, and `idempotencyKey`. It also lacks Wafferly's separate event-status semantics and rejects reversals/refunds rather than linking them to original events. The engine has no review queue or financial persistence, which is good separation, but it is not the full Wafferly pipeline.

**Classification:** `Adapt` registry/routing/result-state concepts; `Rewrite` Wafferly domain types, normalization, HMAC/idempotency, event status and refund/reversal semantics.

---

## 2. `Hisabak` — strongest user-taught template / review UX reference

### Files inspected

- [`RegexSmsTemplateDetector.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/data/parser/RegexSmsTemplateDetector.kt)
- [`TemplateSmsParser.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/data/parser/TemplateSmsParser.kt)
- [`ObservingSmsTemplateDetector.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/data/parser/ObservingSmsTemplateDetector.kt)
- [`SmsTemplateRanking.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/domain/SmsTemplateRanking.kt)
- [`TemplateSample.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/domain/template/TemplateSample.kt)
- [`SmsTemplateUseCases.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/domain/template/SmsTemplateUseCases.kt)
- [`SynthesizeTemplateUseCase.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/domain/template/SynthesizeTemplateUseCase.kt)
- [`SmsTransactionProcessor.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/domain/SmsTransactionProcessor.kt)
- [`ConfirmAiSuggestionUseCase.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/domain/ai/ConfirmAiSuggestionUseCase.kt)
- [`IngestSmsUseCase.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/domain/usecase/IngestSmsUseCase.kt)
- [`AutoConfirm.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/domain/ai/AutoConfirm.kt)
- [`SmsMessageEntity.kt`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonMain/kotlin/com/hisabak/feature/sms/data/local/SmsMessageEntity.kt)
- Tests: [`RegexSmsTemplateDetectorTest`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonTest/kotlin/com/hisabak/feature/sms/data/parser/RegexSmsTemplateDetectorTest.kt), [`SmsTemplateRankingTest`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonTest/kotlin/com/hisabak/feature/sms/domain/SmsTemplateRankingTest.kt), [`SmsTemplateUseCasesTest`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonTest/kotlin/com/hisabak/feature/sms/domain/template/SmsTemplateUseCasesTest.kt), [`SmsTransactionProcessorTest`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonTest/kotlin/com/hisabak/feature/sms/domain/SmsTransactionProcessorTest.kt), [`AutoConfirmTest`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonTest/kotlin/com/hisabak/feature/sms/domain/ai/AutoConfirmTest.kt), [`ConfirmAiSuggestionUseCaseTest`](https://github.com/ahmedalaishat/hisabak/blob/main/shared/src/commonTest/kotlin/com/hisabak/feature/sms/domain/ai/ConfirmAiSuggestionUseCaseTest.kt).

### What the code actually does

- The template editor is define-by-sample: the user tags amount, merchant/brand, date, time, and ignored spans in a sample SMS; the system derives a literal-anchored pattern.
- Template saving requires a numeric positive amount and at least 10 literal non-whitespace anchor characters.
- It previews a proposed template against stored messages and reports matches/conflicts before saving.
- Templates are ranked by literal-anchor specificity; user templates win ties against defaults. The detector updates from the repository stream.
- The AI suggestion is stored separately from the parsed/linked transaction. The explicit confirm use case commits the suggestion and then synthesizes a reusable template.
- Amounts use `Money` with integer minor units and decimal-string parsing.

### Wafferly incompatibilities found in the actual code

1. **Auto-confirm exists.** `shouldAutoConfirm` permits unattended background confirmation when enabled, a verified pattern exists, the brand is known, and amount is below a ceiling. `IngestSmsUseCase` can invoke this path. Wafferly's current decision requires Suggest → Review → User Confirm for each SMS-derived financial candidate, so this policy must not be carried over.
2. **The financial write path bypasses Wafferly's engine.** `SmsTransactionProcessor.commit` calls `transactionRepository.upsert(tx)` and then `smsRepository.upsert(...)`; those are separate repository/DAO writes. The inspected implementation does not wrap transaction creation plus SMS linking in one shared database transaction. It also writes straight to a `TransactionRepository`, not through Waff's `FinancialOperationEngine`.
3. **The parsed domain is too small.** `ParsedSmsData` holds brand, amount, and timestamp only. It does not model Waff's transaction type, event status, account/card, fees, reference, transfer pairing, reversal linkage, or canonical draft lifecycle.
4. **Raw SMS is retained.** `SmsMessageEntity` stores the full `body` column and template rows retain `sampleBody`. The optional remote parser sends `request.text` and `knownBrands` to its service when online parsing is enabled. Waff would need its own stricter minimization, retention and consent boundary.
5. **Currency behavior is app-default based.** `TemplateSmsParser` parses the amount using a configured default currency; it does not produce an explicit currency-detected/undeclared state equivalent to Waff's multi-currency truth requirements.

### Fit for Wafferly

**Adapt the template authoring and validation UX.** This is the best reference for a future Waff local template editor: tag sample → derive pattern → preview impact → save with validation → rank specificity. The corresponding tests are concrete and useful as acceptance-test inspiration.

Do not adopt `SmsTransactionProcessor`, `AutoConfirm`, raw-message persistence, or the remote parser path as-is.

**Classification:** `Adapt` sample editor, specificity ranking, conflict preview, and template tests; `Rewrite` persistence, event domain, consent, privacy and confirmation-to-financial-engine integration.

---

## 3. `Expense_tracker` — useful clause-scoping idea, not a Wafferly parser base

### Files inspected

- [`financial_regex_patterns.dart`](https://github.com/allwin-antony/Expense_tracker/blob/main/lib/parser/financial_regex_patterns.dart)
- [`message_parser_pipeline.dart`](https://github.com/allwin-antony/Expense_tracker/blob/main/lib/parser/message_parser_pipeline.dart)
- [`clause_semantic_scoper.dart`](https://github.com/allwin-antony/Expense_tracker/blob/main/lib/parser/ml/clause_semantic_scoper.dart)
- [`authenticity_validator.dart`](https://github.com/allwin-antony/Expense_tracker/blob/main/lib/parser/ml/authenticity_validator.dart)
- [`fasttext_engine.dart`](https://github.com/allwin-antony/Expense_tracker/blob/main/lib/parser/ml/fasttext_engine.dart)
- [`sms_sync_service.dart`](https://github.com/allwin-antony/Expense_tracker/blob/main/lib/services/sms_sync_service.dart)
- [`SmsReceiver.kt`](https://github.com/allwin-antony/Expense_tracker/blob/main/android/app/src/main/kotlin/com/allwin/expensetracker/SmsReceiver.kt)
- Tests: [`clause_semantic_scoper_test.dart`](https://github.com/allwin-antony/Expense_tracker/blob/main/test/clause_semantic_scoper_test.dart), [`message_parser_test.dart`](https://github.com/allwin-antony/Expense_tracker/blob/main/test/message_parser_test.dart), [`synthetic_banking_sms_test.dart`](https://github.com/allwin-antony/Expense_tracker/blob/main/test/synthetic_banking_sms_test.dart), [`fasttext_classifier_test.dart`](https://github.com/allwin-antony/Expense_tracker/blob/main/test/fasttext_classifier_test.dart).

### What the code actually does

- The pipeline filters OTP/security, marketing, scam and selected failed/pending wording, then scopes the text to a likely transaction clause.
- `ClauseSemanticScoper` separates balance statements from transaction clauses. Its tests include a two-amount EPFO message and verify that the contribution amount, not the account balance, is selected.
- Regex extraction and a pure-Dart FastText classifier are used. The FastText tokenizer normalizes only `[a-z0-9]` text, so it is not an Arabic-capable model pipeline in the inspected code.
- The parser returns a `Payment` built with a `double` amount and a `DateTime.now()` timestamp before the SMS timestamp is restored by the sync service.
- The repository README describes an Indian SMS focus, INR/₹ and USD/GBP/EUR examples, and 202 tests. The synthetic SMS test file explicitly identifies itself as a 40-case synthetic banking suite, with examples such as HDFC, SBI, ICICI, UPI and EPFO.
- `SmsSyncService` automatically inserts parsed payments via `addPaymentsBatch`; its live listener inserts via `addPayment`. The Android receiver keeps the raw body in a SharedPreferences queue and can include the SMS body in a notification.
- Deduplication includes raw-body equality and amount/type/time-window checks; this is not equivalent to Waff's stable, separately keyed `messageFingerprint` and `idempotencyKey` model.

### Fit for Wafferly

**Use only the clause-scoping concept as a design reference.** The idea of isolating the event sentence before amount extraction is valuable for messages that also contain balances, available limits, and fees. Waff must extend it to multiple distinct event clauses, Arabic/Egyptian text, and its canonical event semantics.

Do not reuse its current pipeline, ML model, direct-write service, or dedup logic as-is. The current parser is India-oriented, English-token oriented, uses floating-point values, returns one `Payment`, and its automatic persistence violates Waff's confirm-first and single-writer rules.

**Classification:** `Adapt` clause-scoping tests/idea; `Rewrite` parser, locale normalization, exact money model, event extraction and persistence boundary.

---

## 4. `Cashiro` — actual CIB Egypt parser found, but not the Arabic debit-card format

### Files inspected

- [`CIBEgyptParser.kt`](https://github.com/ritesh-kanwar/Cashiro/blob/main/parser-core/src/main/kotlin/com/ritesh/parser/core/bank/CIBEgyptParser.kt)
- [`CIBEgyptParserTest.kt`](https://github.com/ritesh-kanwar/Cashiro/blob/main/parser-core/src/test/kotlin/com/ritesh/parser/core/bank/CIBEgyptParserTest.kt)
- [`BankParser.kt`](https://github.com/ritesh-kanwar/Cashiro/blob/main/parser-core/src/main/kotlin/com/ritesh/parser/core/bank/BankParser.kt)
- [`BankParserFactory.kt`](https://github.com/ritesh-kanwar/Cashiro/blob/main/parser-core/src/main/kotlin/com/ritesh/parser/core/bank/BankParserFactory.kt)
- [`ParsedTransaction.kt`](https://github.com/ritesh-kanwar/Cashiro/blob/main/parser-core/src/main/kotlin/com/ritesh/parser/core/ParsedTransaction.kt)
- [`SmsTransactionProcessor.kt`](https://github.com/ritesh-kanwar/Cashiro/blob/main/app/src/main/java/com/ritesh/cashiro/data/manager/SmsTransactionProcessor.kt)
- [CIB Egypt issue #145](https://github.com/ritesh-kanwar/Cashiro/issues/145)
- Repository [`LICENSE`](https://github.com/ritesh-kanwar/Cashiro/blob/main/LICENSE)

### What the code actually does

- Correction to the earlier summary: Cashiro **does contain** a real `CIBEgyptParser.kt`, and `BankParserFactory` registers it. It is not merely a CIB feature request.
- Its parser supports English CIB credit-card charges and refunds, including EGP and foreign-currency amounts, merchant extraction, card last four digits, available credit limit, and card detection.
- Its CIB test suite has English charge/refund examples and negative OTP/promo/balance examples. The test file does not include Arabic debit-card purchase examples.
- CIB issue #145 is still open in the inspected repository snapshot. It includes three Arabic debit-card purchase examples using wording equivalent to “amount debited from direct debit card … at merchant … available balance …” and explicitly requests Arabic recognition; the issue author says debit-card purchases are not currently being identified.
- The inspected `CIBEgyptParser.isTransactionMessage` only accepts English cue strings such as `was charged`, `was debited`, `was spent`, `has been refunded`, and `credited`. The Arabic examples in issue #145 do not contain those cues, so they are rejected before amount extraction. Its custom amount/merchant/account patterns are also designed around English phrases such as `for/with`, `at`, `credit card ending`.
- Cashiro's app-level `SmsTransactionProcessor.processAndSaveTransaction` parses and immediately enters `saveParsedTransaction`; that path inserts the transaction and runs balance updates. It is not a review-only parser adapter.

### Fit for Wafferly

The CIB examples in issue #145 are useful as **publicly supplied test-shape references** (with masking and synthetic amounts), but they do not establish a working Arabic parser. This is an important Egyptian SMS fixture source, not a parser we should import.

**License blocker:** The repository's actual `LICENSE` is AGPL-3.0. Do not copy or adapt its parser code into Wafferly without a deliberate legal decision about copyleft/source-disclosure obligations. Apache/MIT alternatives above are much safer operationally for a proprietary app, subject to preserving their notices.

**Classification:** `Use as test-shape reference only`; `Do not copy code` under the current Waff licensing posture.

---

## 5. Reuse / Adapt / Rewrite decision matrix

| Candidate component | Decision | Why |
|---|---|---|
| Provider template registry + revision/disable semantics (`sms-transaction-parser`) | **Adapt** | Strong separation of template data from parser code; sender routing and explicit outcomes fit Waff's provider registry concept. |
| Minor-unit exact parsing / currency metadata (`sms-transaction-parser`, `Hisabak`) | **Adapt concept** | Compatible with Waff's exact money approach; implementation must align to Waff's currency model and EGP/Arabic normalization. |
| Define-by-sample template editor (`Hisabak`) | **Adapt** | Best tested design for user-created templates, sample tagging, minimum anchors, specificity ranking and conflict preview. |
| AI suggestion to confirmed-template synthesis (`Hisabak`) | **Adapt with strict gates** | Reuse the idea only after user confirmation; do not reuse any background auto-confirm route. |
| Clause semantic scoping (`Expense_tracker`) | **Rewrite** | Valuable idea, but current logic is India/English oriented and returns a single payment; Waff needs Arabic and multi-event handling. |
| FastText model (`Expense_tracker`) | **Do not reuse for V1** | Current tokenization is English alphanumeric; no evidence it is trained/evaluated on Egyptian Arabic bank messages. |
| CIB parser code (`Cashiro`) | **Do not copy** | AGPL-3.0 plus English-only parser cues that reject the Arabic debit examples in issue #145. |
| Any direct financial insert from third-party SMS pipeline | **Reject** | Violates Waff's one financial writer (`FinancialOperationEngine`) and mandatory user confirmation. |

## 6. What this means for Waff's implementation

The strongest architecture to implement in Dart is a **Waff-owned combination** of:

1. `ProviderRegistry` inspired by `sms-transaction-parser`: provider/sender routing, versioned templates, explicit parse result and `INCOMPLETE` handling.
2. `Clause/Event Scoper` informed by `Expense_tracker`: isolate each event clause separately from balance/limit/fee text; do not collapse multiple events into one amount.
3. Local `Define-by-Sample Template Manager` inspired by Hisabak: tagged sample, strong-anchor validation, conflict preview, specificity ranking, user template ownership and immediate registry refresh.
4. Waff-specific `Canonical Financial Draft` and review lifecycle: pending review / clarification / matched / rejected / saved, with event status separate from event type.
5. User confirmation only, then map to a command and execute through `FinancialOperationEngine` with one stable idempotency key and atomic local persistence.
6. HMAC fingerprinting using Waff's own key-management decision. Never adopt the third-party raw SHA-256 body hash as a substitute.

### First Egyptian parser slice recommended

Use the three CIB Arabic debit-card examples from issue #145 as masked/synthetic test shapes only. Build Waff-owned fixtures for:

- Arabic debit-card purchase: `تم خصم مبلغ EGP ... من بطاقة الخصم المباشر ... عند ...`
- extraction of merchant, card last four, event amount/currency, timestamp, and separately labelled available balance;
- exact rule that balance is never selected instead of transaction amount;
- Arabic and Latin digits / decimal separators;
- unknown/unverified provider label remains `unknown` unless independently verified;
- parser produces a draft only and never inserts a financial transaction.

Do not claim CIB coverage from three public examples. Real provider coverage requires anonymized user-provided examples for each event format and a passing Waff-owned golden fixture suite.

---

## 7. Audit limits and factual status

- Source files and test files listed above were opened and read from GitHub at the specified commits.
- License files were fetched directly: Apache-2.0 (`sms-transaction-parser`, `Expense_tracker`), MIT (`Hisabak`), AGPL-3.0 (`Cashiro`).
- The tests were **not executed** in this audit. README badges / documented counts (e.g. Expense Tracker's 202) are claims from those projects, not independent test results from this session.
- The current Waff repository was not modified. No third-party source code was copied, adapted, or committed by this audit.

---

## 8. Additional repositories from the earlier shortlist

### 8.1 `TU-Expense-Manager` — strongest pure-Dart parser pattern design, GPL-3.0

**Inspected files:**

- [`parser.dart`](https://github.com/Jayachandran-jayy/TU-Expense-Manager/blob/main/lib/src/core/parser.dart)
- [`sms_source.dart`](https://github.com/Jayachandran-jayy/TU-Expense-Manager/blob/main/lib/src/mobile/sms_source.dart)
- [`home_shell.dart`](https://github.com/Jayachandran-jayy/TU-Expense-Manager/blob/main/lib/src/mobile/home_shell.dart)
- [`scan_review_screen.dart`](https://github.com/Jayachandran-jayy/TU-Expense-Manager/blob/main/lib/src/mobile/screens/scan_review_screen.dart)
- [`unadded_sms_screen.dart`](https://github.com/Jayachandran-jayy/TU-Expense-Manager/blob/main/lib/src/mobile/screens/unadded_sms_screen.dart)
- [`database.dart`](https://github.com/Jayachandran-jayy/TU-Expense-Manager/blob/main/lib/src/mobile/database.dart)
- [`sms_deduplication_test.dart`](https://github.com/Jayachandran-jayy/TU-Expense-Manager/blob/main/test/sms_deduplication_test.dart)
- [`foreground_sms_test.dart`](https://github.com/Jayachandran-jayy/TU-Expense-Manager/blob/main/test/foreground_sms_test.dart)
- Repository [`LICENSE`](https://github.com/Jayachandran-jayy/TU-Expense-Manager/blob/main/LICENSE)

**Code findings:**

- Pure Dart parser; an ordered list of anchored regular-expression `SmsTemplate`s uses named groups for amount, instrument, merchant, date, and optional reference.
- Direction is part of the matched template (`debit` / `credit`), not guessed from keywords in the entire message. The source comments give a real-world false-positive example where a merchant name containing `CREDIT` would otherwise be misclassified.
- Several patterns explicitly stop before trailing available-limit/balance values. It handles multiple date formats and records whether a clock time was explicitly present; for date-only SMS, it borrows arrival time only when the received date matches.
- It uses a `double` amount and persists transaction amounts as SQLite `REAL`; patterns and sample messages are India/English oriented.
- Review does exist for unparsed inbox SMS and for a deliberate scan-review operation. However, the normal successful foreground path in `home_shell.dart` calls `SmsParser.parse(...)` followed by `_db.insertParsed(parsed)` immediately. The existing scan catches up and also inserts successfully parsed messages directly. Therefore routine recognized messages are not forced through user confirmation.
- `unadded_sms` stores full raw SMS body text. The README describes an optional on-device Qwen fallback and voluntary masked SMS-format sharing; the local AI is not needed for the deterministic parser itself.

**License and decision:** The actual `LICENSE` file is GPL-3.0. The parser's template direction, named-group extraction, exact anchor boundaries, explicit-time flag, and edge-case tests are excellent design references. Do **not** copy its code into Wafferly under the current licensing posture. `Adapt concept / Rewrite implementation`.

### 8.2 `PennyWise AI` — richest Egyptian/Arabic CIB reference, AGPL-3.0

**Inspected files:**

- [`CIBEgyptParser.kt`](https://github.com/sarim2000/pennywiseai-tracker/blob/main/parser-core/src/main/kotlin/com/pennywiseai/parser/core/bank/CIBEgyptParser.kt)
- [`TestCIBEgyptParser.kt`](https://github.com/sarim2000/pennywiseai-tracker/blob/main/parser-core/src/test/kotlin/TestCIBEgyptParser.kt)
- [`MessageTemplate.kt`](https://github.com/sarim2000/pennywiseai-tracker/blob/main/parser-core/src/main/kotlin/com/pennywiseai/parser/core/MessageTemplate.kt)
- [`MessageTemplateTest.kt`](https://github.com/sarim2000/pennywiseai-tracker/blob/main/parser-core/src/test/kotlin/com/pennywiseai/parser/core/MessageTemplateTest.kt)
- [`TaughtTemplatesStore.kt`](https://github.com/sarim2000/pennywiseai-tracker/blob/main/app/src/main/java/com/pennywiseai/tracker/data/preferences/TaughtTemplatesStore.kt)
- [`TaughtMessageBooker.kt`](https://github.com/sarim2000/pennywiseai-tracker/blob/main/app/src/main/java/com/pennywiseai/tracker/data/manager/TaughtMessageBooker.kt)
- [`TaughtMessageBookerTest.kt`](https://github.com/sarim2000/pennywiseai-tracker/blob/main/app/src/test/java/com/pennywiseai/tracker/data/manager/TaughtMessageBookerTest.kt)
- [`SmsTransactionProcessor.kt`](https://github.com/sarim2000/pennywiseai-tracker/blob/main/app/src/main/java/com/pennywiseai/tracker/data/manager/SmsTransactionProcessor.kt)
- Repository [`LICENSE`](https://github.com/sarim2000/pennywiseai-tracker/blob/main/LICENSE)

**Egyptian CIB code findings:**

- This is a newer/more developed CIB parser than the English-only CIB parser in Cashiro. It contains Arabic shape rules for account debits, incoming/outgoing instant transfers, instant purchases, credit-card refunds, and debit-card ATM withdrawals.
- It strips Unicode direction marks (including U+061C, U+200E and U+200F), includes negation guards for wording such as `لم يتم خصم`, and has negative fixtures for OTP messages quoting a transaction, declined operations, promotions and Arabic negations.
- It separates an available balance from the amount and has tests for an Arabic ATM withdrawal and for different currencies.
- **Important limitation:** its debit-card Arabic shape is for `تم سحب مبلغ ... من بطاقة الخصم المباشر ... من <place> في <date>` (ATM/withdrawal phrasing). The publicly posted CIB debit-card purchase examples in issue #145 use `تم خصم مبلغ ... من بطاقة الخصم المباشر ... عند <merchant> في <date>`. The inspected shape list does not include that exact debit-card POS-purchase structure. The CIB test suite includes account-debit, transfer, instant-purchase, refund and ATM-withdrawal examples; it does not add a fixture matching the issue #145 POS phrasing.
- `MessageTemplate`/`MessageTemplates` also provide user-taught templates and amount parsing tests for Arabic-Indic digits and Arabic decimal/thousands separators. `TaughtMessageBooker` has an explicit user-confirmed booking path through the shared SMS transaction processor. It also contains an opt-in automatic-add path for senders the user enabled after teaching/confirming; that path must not be carried into Waff while the rule is confirm-every-candidate.
- The app saves financial transactions through its own transaction processor and includes account/balance handling; it is not a drop-in IFUP/draft adapter for Waff.

**License and decision:** The actual `LICENSE` file is AGPL-3.0. This is the most valuable **research-only source** for CIB Arabic test shapes and difficult Arabic edge cases, but do not copy or port its source code to Waff without a legal decision. `Use as test-shape / behavior reference only`.

### 8.3 `Moneyprism` — Dart country registry, India-only implementation, no license file

**Inspected files:**

- [`base_parser.dart`](https://github.com/qtw4c7phzx-alt/Moneyprism/blob/main/lib/core/parser/base_parser.dart)
- [`india_parser.dart`](https://github.com/qtw4c7phzx-alt/Moneyprism/blob/main/lib/core/parser/india/india_parser.dart)
- [`parser_registry.dart`](https://github.com/qtw4c7phzx-alt/Moneyprism/blob/main/lib/core/parser/parser_registry.dart)
- [`parsed_transaction.dart`](https://github.com/qtw4c7phzx-alt/Moneyprism/blob/main/lib/core/parser/india/models/parsed_transaction.dart)
- [`README.md`](https://github.com/qtw4c7phzx-alt/Moneyprism/blob/main/README.md)

Its `CountryParser` → `IndiaParser` → `ParserRegistry` structure is a simple cross-country extension point, but the only implemented parser is Indian. It uses `double` for amounts/balances, SHA-256 of raw SMS as the transaction ID, keyword-first debit/credit classification and stores `rawSms` in `ParsedTransaction`. The app description says parsed transactions are stored into SQLite from the SMS inbox. GitHub reports no recognized license and there is no root `LICENSE` file at the inspected path; therefore **do not reuse its code** without a license grant. `Architecture idea only`.

### 8.4 `finance-sms-parser` — server-side Python/ML, license not established

**Inspected files:**

- [`base_parser.py`](https://github.com/arsallanShahab/finance-sms-parser/blob/main/app/ml/parsers/base_parser.py)
- [`bank_parser.py`](https://github.com/arsallanShahab/finance-sms-parser/blob/main/app/ml/parsers/bank_parser.py)
- [`ml_powered_sms_parser.py`](https://github.com/arsallanShahab/finance-sms-parser/blob/main/app/services/v3/ml_powered_sms_parser.py)
- [`test_v3_parser.py`](https://github.com/arsallanShahab/finance-sms-parser/blob/main/tests/test_v3_parser.py)
- [`README.md`](https://github.com/arsallanShahab/finance-sms-parser/blob/main/README.md)

This is a FastAPI backend with multi-pass parsing, confidence scoring, feedback learning and ML-specialized parsers. The README says clients paste SMS into an API (it does not require inbox-reading permission) and declares MIT, but the inspected repository has no root `LICENSE` file and GitHub reports no recognized license. Its example test fixtures are mainly Indian bank/card/UPI formats. It also returns/stores raw SMS fields in the service model, so it is not a local-first component. `Research algorithm ideas only; no code reuse until a full license is supplied`.

### 8.5 `EveryPaisa`

The previously listed path `ikppramesh/EveryPaisa` returned GitHub API `404 Not Found` for the repository/tree lookup during this audit. I could not verify its current existence, source or license, so it is excluded rather than guessed.

---

## 9. Updated final ranking

| Waff objective | Best source to study | What we should take | What we must not take |
|---|---|---|---|
| Parser engine boundary / versioned provider templates | `sms-transaction-parser` | Template registry, sender routing, explicit parse outcomes, low-confidence review state | Kotlin runtime, raw body hash, its limited reversal behavior |
| Pure-Dart parsing patterns | `TU-Expense-Manager` | Direction encoded by matched template, named groups, anchored patterns, explicit-time distinction | GPL code, double-money type, direct auto-save flow |
| Egyptian CIB / Arabic edge cases | `PennyWise AI` | Arabic phrase taxonomy, direction-mark normalization, negation/OTP fixtures, available-balance separation | AGPL source, automatic-add behavior, app-specific financial processor |
| User-trained local templates | `Hisabak` + `PennyWise AI` | Sample tagging, strong anchors, amount disambiguation, conflict preview, user-confirmed template promotion | Auto-confirm / auto-add paths, raw SMS persistence model |
| Clause-vs-balance separation | `Expense_tracker` | Event clause isolation and its regression-test approach | English FastText pipeline, `double`, one-payment direct write |

**Updated recommendation:** Waff should write its own Dart parser/registry and canonical event adapter. Use PennyWise's Arabic CIB tests as a *reference when constructing Waff-owned synthetic fixtures* (not as proof of real CIB coverage), TU's matched-template direction idea, `sms-transaction-parser`'s result/registry design, and Hisabak/PennyWise's user-taught-template UX. Do not copy code from Cashiro/PennyWise/TU; their AGPL/GPL licenses are not aligned with the current Waff reuse posture. Do not copy Moneyprism or finance-sms-parser because no license file/recognized license is present.

### Additional repository snapshot identifiers

| Repository | Inspected `main` commit | License status |
|---|---|---|
| [TU-Expense-Manager](https://github.com/Jayachandran-jayy/TU-Expense-Manager) | `fddd6da95a57cf92f35d7794d9b78b5608c54284` | GPL-3.0 (actual `LICENSE` fetched) |
| [PennyWise AI](https://github.com/sarim2000/pennywiseai-tracker) | `2dc17359b9b645c13a395fc899835f1f83a219c4` | AGPL-3.0 (actual `LICENSE` fetched) |
| [Moneyprism](https://github.com/qtw4c7phzx-alt/Moneyprism) | `d7b8ae7e88aa4f65f13f3fec5ea815dfc6ed1dc2` | No root `LICENSE` file found |
| [finance-sms-parser](https://github.com/arsallanShahab/finance-sms-parser) | `98f4b71c269f536cfa04548e19bbc07ea6520e19` | README declares MIT, but no root `LICENSE` file found |
