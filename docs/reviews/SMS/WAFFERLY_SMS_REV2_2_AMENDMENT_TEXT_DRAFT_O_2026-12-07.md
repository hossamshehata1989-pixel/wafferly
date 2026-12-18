# WAFFERLY — SMS V1 / Revision 2.2
# Proposed Amendment Text — Draft O

**Date:** 2026-12-07  
**Source specification:** `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`  
**Basis:** `WAFFERLY_SMS_REV2_2_INTEGRATED_OWNER_DECISIONS_AND_CONFLICT_REVIEW_REV4_2026-12-06.md` and owner decision records dated 2026-12-06  
**Document status:** Proposed section-by-section amendment text for Project Owner review; Draft O additionally records the Owner-approved SMS notification failure, fallback, and deduplication policy alongside the prior owner-approved decisions. It updates A2, A14, A15, A17, A19–A22, Parts B/C, and closeout without changing original Rev 2.2 or authorizing implementation  
**Authority:** Product decisions explicitly confirmed by the Project Owner are identified as such. Technical architecture and schema proposals remain proposals unless separately approved and validated.

---

## 0. Purpose and change-control boundary

**Draft L owner-decision note (2026-12-07):** The Project Owner approved that every Candidate originating from Historical Backfill remains in `REVIEW_BEFORE_SAVE` / Review Queue for SMS V1, even when Live Reception is ON and the global Recording Behavior is `AUTO_RECORD`. Backfill provenance never qualifies a Candidate for automatic financial dispatch in V1. The decision does not prevent a user from reviewing and explicitly confirming a supported Candidate through the ordinary supported financial workflow. Exact source-origin and Receiver/Backfill reconciliation mechanics remain technical design/validation items; uncertain origin must not be used to bypass the Review-only rule.


**Draft O owner-decision note (2026-12-07):** The Project Owner approved the complete SMS Auto Record notification policy: notification intent is durably recorded in a Notification Outbox in the same atomic local UnitOfWork as the successful financial mutation and required idempotency receipt/result; OS notification is attempted only after commit; notification permission denial or a disabled channel never blocks or reverses the financial commit; no historical notification is replayed merely because permission is later granted; notification delivery is a separate best-effort side effect with one controlled OS-post attempt and no blind retry after an attempt has been durably marked; a crash after that mark may result in no external notification, while the committed transaction remains authoritative and visible in-app. A stable notification identity is used to prevent duplicate posting/recovery attempts, and notification recovery must never re-dispatch the financial operation. `DISABLED` suppresses pending notification attempts that have not started; `AUTO_RECORD OFF` alone does not cancel a notification for a financial command already dispatched and subsequently committed successfully. Lock-screen text remains generic, deep links resolve the current transaction only after normal app access controls, the dedicated SMS Auto Recording channel is quiet by default and may be disabled independently, and multiple notices may be grouped. Exact schema, worker coordination, Android behavior, and device validation remain unverified.

**Draft N owner-decision note (2026-12-07):** The Project Owner approved the non-destructive Rescan policy for an SMS-originated transaction the user has edited: Rescan must not silently overwrite the user's values or create a second financial transaction for the same already-linked source event. If newly parsed source data conflicts with the current edited transaction, the discrepancy is routed to explicit user review; the current transaction remains unchanged unless the user takes an explicit reconciliation action through the normal owning-domain/`FinancialOperationEngine` path. The existing no-recreation rule for a deleted exact source occurrence/event remains in force. Similarity of financial attributes alone is not source identity and must not block a distinct occurrence or a deliberate manual transaction. Exact review UX, field-level reconciliation mechanics, schema, concurrency control, and implementation tests remain unverified.

**Draft M owner-decision note (2026-12-07):** The Project Owner approved the complete `AUTO_RECORD` OFF transition rule: once OFF takes effect, no new automatic financial dispatch may begin; Candidates that have not crossed the financial dispatch boundary remain/return in Review Queue; already-dispatched or unknown-outcome commands are reconciled with the same frozen command snapshot, `operationId`, and request fingerprint; no Candidate or transaction is deleted because of the setting change; and re-enabling Auto Record does not retroactively promote old Review Candidates. Live Reception and SMS processing remain independent of this recording-behavior toggle. The implementation must serialize the OFF gate against dispatch start; this technical enforcement remains unverified.

**Draft J review note (2026-12-07):** The Project Owner explicitly approved `DISABLED` as the Master OFF state. This owner approval is product behavior only; it does not authorize repository, schema, ADR, code, or Git changes. It blocks Live Reception, stops/cancels active Backfill, blocks new Parser/AI processing and all SMS-originated financial dispatch, while retaining existing Candidates/Review Queue data, committed financial transactions, and required deletion-suppression/financial-integrity evidence. Android permissions are not revoked by this in-app setting. After re-enabling an active Processing Mode, Live Reception must be explicitly enabled again and Backfill requires a new explicit user start. Any already-started/unknown financial command is reconciled using the same frozen snapshot and `operationId`. No implementation status is upgraded.

**Draft K owner-decision note (2026-12-07):** The Project Owner separately approved Historical Backfill while Live SMS Reception is OFF, provided an active Processing Mode is selected, the user explicitly starts Backfill, and `READ_SMS` is granted. Live Reception remains OFF; this does not enable Receiver intake and does not expand Auto Record. The Backfill-origin Auto Record rule when Live Reception is ON remains OPEN. This approval is product behavior only; Backfill implementation, pagination, checkpointing, permission lifecycle, schema, and tests remain unverified.

**Draft F review note (2026-12-07):** A9–A10 were tightened to distinguish owner-approved Auto Record boundaries from the recommended Live-only launch restriction; make the operation snapshot/idempotency contract explicit for automatic dispatch; and clarify that the three-level identity model, `eventLocator`, and database constraints remain proposed pending validation. Added explicit safeguards for Candidate/operation identity, HMAC key loss, parser upgrades, and separate source occurrences.

**Draft E review note (2026-12-07):** A7–A8 were refined against the current Android Developers references. The revision explicitly distinguishes `SMS_RECEIVED_ACTION` from `SMS_DELIVER_ACTION`, bounds `onReceive()`/`goAsync()`, treats WorkManager as persistent but not immediate execution, identifies the raw-body/no-READ_SMS AI fallback gap, and adds a recoverable Drift intake/outbox requirement. These are proposed text and validation requirements, not implementation evidence.

This document provides proposed replacement/addition text for the existing SMS V1 Revision 2.2 specification. The Android and Google Play references were rechecked on 7 December 2026. It is deliberately a separate amendment draft. It does **not** replace or edit the original Rev 2.2 file, amend ADR-074, update AI Architecture, register an ADR, authorize code/schema changes, or authorize Git commits/pushes.

The aim is to remove contradictions introduced by later owner-approved product decisions while preserving the existing privacy, financial-truth, Drift, domain-boundary, atomicity, and idempotency requirements.

### Status labels

- **OWNER-APPROVED:** Product/UX/data-lifecycle behavior explicitly confirmed by the Project Owner.
- **PROPOSED TEXT:** Wording recommended for insertion into Rev 2.2; it must be reviewed before it becomes part of the canonical specification.
- **PROPOSED DESIGN:** Technical direction only; not an approved database schema or implementation.
- **OPEN:** A product decision, detailed design, platform experiment, or technical validation is still required.
- **NOT VERIFIED:** No current repository/device/Drift/SQLite/test evidence is claimed by this draft.

### Amendment map

| Rev 2.2 location | Proposed action | Reason |
|---|---|---|
| Executive summary and §0.1 | Replace/extend | Add separated Live Reception, Backfill, recording behavior, and Auto Record scope; remove absolute no-Auto-Save rule |
| §0.2 and §9–§10 | Replace selected identity wording | Resolve fingerprint/occurrence/Candidate conflation and Receiver-only intake dependency |
| §1.2 and §11.1 | Replace selected safety rules | Preserve review-by-default while allowing the narrow, explicit Auto Record path |
| §2 and §3.2–§3.3 | Add/replace | Separate intake controls and define background reception without implying a permanently running Flutter process |
| §4.5 and new §4.6 | Add/replace | Define when Auto Record can execute and when a success notification is permitted |
| §9.4 and §14.4 | Replace/add | Preserve user deletion intent with minimum source/event suppression evidence and no arbitrary fixed expiry |
| §14 | Add notification/privacy wording | Generic lock-screen content and in-app transaction detail boundary |
| §15 | Add acceptance cases | Test all new owner-approved behavior and critical identity/deletion races |
| §16–§18 and §21 | Update | Align roadmap, open decisions, do-not-implement list, and final summary |

---

# Part A — Proposed replacement/addition text

## A1. Executive summary — replace §0 opening and add control separation

**Location:** Rev 2.2 §0, opening paragraph and the text immediately following the three processing-mode list.

**PROPOSED TEXT — replace the current opening paragraph with:**

> تضيف Wafferly ميزة فهم رسائل SMS المالية محليًا، لاستخراج أحداث مالية مرشحة ومساعدة المستخدم على تسجيلها. يبدأ الفهم بقواعد حتمية وقوالب موثقة، ويُضاف AI ضمن V1 بعد اجتياز بوابات Hive → Drift وAI Readiness. يظل السجل المالي في Wafferly مصدر الحقيقة؛ لا يملك Parser أو AI أو Android Receiver أو Review UI صلاحية كتابة أثر مالي خارج حدود الدومين و`FinancialOperationEngine`.
>
> يفصل المنتج مفاهيميًا بين أربعة controls: وضع معالجة SMS، واستقبال الرسائل الجديدة Live SMS Reception، وسلوك تسجيل العملية، وقراءة الرسائل السابقة Backfill. المالك أكد أن Live Reception وBackfill قدرتان منفصلتان، وأن Backfill اختياري ويبدأه المستخدم، وأن رفضه لا يعطل Live Reception. كما اعتمد المالك `DISABLED` كـMaster OFF: فهو يوقف قدرات SMS كلها دون حذف البيانات القائمة أو إلغاء صلاحيات Android. تفعيل الاستقبال لا يعني التسجيل التلقائي، واختيار وضع اكتشاف لا يمنح AI أو Parser صلاحية مالية.

**PROPOSED TEXT — بعد قائمة أوضاع المعالجة الثلاثة، أضف:**

> **فصل إعدادات الميزة:**
>
> 1. `PROCESSING_MODE`: `DISABLED` أو `CUSTOM_KEYWORD_FILTER` أو `AUTOMATIC_DETECTION`. يحدد ما إذا كانت معالجة SMS متوقفة أو تعمل وفق فلترة الكلمات أو الاكتشاف التلقائي. في خريطة الحالة المقترحة، يعمل `DISABLED` كمفتاح إيقاف عام يمنع معالجة SMS جديدة؛ هذه الأولوية ما زالت تحتاج قبول المالك.
> 2. `LIVE_SMS_RECEPTION`: `ON/OFF`. وفق خريطة الحالة المقترحة، لا يمكن تشغيله إلا عندما يكون `PROCESSING_MODE` نشطًا (أي ليس `DISABLED`) وبعد موافقة المستخدم ومنح صلاحية Android المناسبة. عند تشغيله، يستقبل Android Receiver الرسائل الجديدة حتى عندما لا تكون واجهة Wafferly مفتوحة، مع مراعاة قيود Android والأجهزة ومتطلبات Google Play. استقبال الرسائل لا يعني الاحتفاظ بكل الرسائل أو تسجيلها ماليًا.
> 3. `RECORDING_BEHAVIOR`: `REVIEW_BEFORE_SAVE` أو `AUTO_RECORD`. يحدد هل يحتاج كل Candidate إلى مراجعة/تأكيد، أم يمكن تسجيل حدث مؤهل تلقائيًا وفق الشروط الصارمة في §4.6. القيمة الافتراضية هي `REVIEW_BEFORE_SAVE`.
> 4. `HISTORICAL_BACKFILL`: قدرة اختيارية يبدأها المستخدم بنفسه، وتتطلب `READ_SMS` عند استخدامها. رفض Backfill لا يعطل `LIVE_SMS_RECEPTION` — وهذا سلوك معتمد. أما تشغيل Backfill عند إيقاف `LIVE_SMS_RECEPTION`، وعلاقة ذلك بـ`PROCESSING_MODE` و`DISABLED`، فهما جزء من خريطة الحالة المقترحة فقط ويحتاجان قبولًا صريحًا قبل الاعتماد.
>
> هذه controls منفصلة وليست أربعة أذونات Android. صلاحية `RECEIVE_SMS` تخص Live Reception، وصلاحية `READ_SMS` تخص Backfill. لا يطلب التطبيق صلاحية لا تحتاجها القدرة التي اختارها المستخدم، ولا يجوز الادعاء أن كلمات المستخدم تضيق صلاحية Android نفسها.
>
> **خريطة أولوية مقترحة وليست قرار مالك مغلقًا:** تقترح هذه المسودة أن `PROCESSING_MODE=DISABLED` يعطل Live Reception وBackfill معًا، وأن وضع المعالجة النشط يسمح بتشغيل كل قدرة منهما بصورة مستقلة. يظل Recording Behavior إعدادًا منفصلًا ولا يغيّر أي إعداد آخر تلقائيًا. لا تُحوّل هذه الخريطة إلى State Machine نهائية أو كود قبل قبول المالك لها.

---

## A2. §0.1 Owner-confirmed decisions — replace item 8 and append owner decisions

**Location:** Rev 2.2 §0.1 item 8, and add new items after current item 16.

**PROPOSED TEXT — replace current item 8:**

> 8. **Recording behavior:** يدعم SMS V1 مسارين مستقلين يختارهما المستخدم: `REVIEW_BEFORE_SAVE` و`AUTO_RECORD`. `REVIEW_BEFORE_SAVE` هو الافتراضي في الإعداد الأولي. لا يعمل `AUTO_RECORD` إلا بعد اختيار صريح وموافقة منفصلة مستنيرة، ولا يترتب على تفعيل Live SMS أو Detection Mode أو Backfill.

**PROPOSED TEXT — append owner-confirmed items 17–23. Item 17 now records the owner-approved capability separation, `DISABLED` Master OFF, and Backfill-with-Live-OFF behavior:**

> 17. **Live reception and Backfill are separate capabilities:** Live SMS Reception قدرة مستقلة لاستقبال الرسائل الجديدة، وBackfill قدرة تاريخية اختيارية يبدأها المستخدم بنفسه وتتطلب `READ_SMS` عند استخدامها. رفض Backfill لا يعطل Live Reception. اعتمد المالك أن `DISABLED` هو Master OFF الذي يمنع القدرتين، كما اعتمد في 2026-12-07 السماح بتشغيل Backfill بينما Live Reception متوقف، بشرط أن يكون Processing Mode نشطًا، وأن يبدأ المستخدم Backfill صراحةً، وأن تكون `READ_SMS` ممنوحة. لا يؤدي Backfill إلى تشغيل Live Reception. واعتمد المالك أيضًا أن كل Candidates الناتجة عن Backfill تظل `REVIEW_BEFORE_SAVE` / Review Queue طوال V1، حتى لو كان Live Reception يعمل وكان الإعداد العام `AUTO_RECORD` مفعّلًا؛ لا يوسّع تفعيل Live Reception أهلية Candidate التي نشأت من Backfill.
> 18. **Backfill Candidates are Review-only in V1:** كل Candidate تم إنشاؤه من Backfill تاريخي يتطلب مراجعة وتأكيد المستخدم، ولا يدخل Auto Record تحت أي ظرف في V1، حتى عندما يكون Live Reception مفعّلًا وRecording Behavior العام `AUTO_RECORD`. لا يغير ربطه لاحقًا بمصدر Receiver أهليته بأثر رجعي؛ وعند غموض مصدر/أصل Candidate يظل Review-only.

> 19. **AI and Auto Record:** يظل AI جزءًا من فهم الرسائل في V1 بعد Drift، لكن أي Candidate احتاج AI لتفسير أو استخراج أو استكمال أو إصلاح أو حسم أي حقل مالي جوهري يظل للمراجعة الصريحة، ولا يدخل Auto Record في V1.
> 20. **Initial Auto Record scope:** يقتصر أول نطاق Auto Record على شراء مكتمل/منشور من حساب بنكي: `eventKind=purchase`, `eventStatus=posted`, `direction=outflow`، مستخرج بواسطة Provider Parser/Template حتمي ومعتمد ومختبر، مع اجتياز جميع بوابات السلامة والدومين وAtomicity وDurable Idempotency.
> 21. **Auto Record does not mean all SMS are saved:** الرسائل/الأحداث غير المؤهلة أو غير المكتملة أو الملتبسة أو المدعومة جزئيًا تذهب إلى Review Queue أو clarification أو حالة غير قابلة للتنفيذ. لا يجوز إجبارها على التسجيل التلقائي.
> 22. **Post-commit notification:** بعد نجاح Auto Record فقط، وبعد Commit الحركة المالية وإيصال idempotency المطلوب، يرسل Wafferly إشعارًا يوضح أن العملية سُجلت تلقائيًا، مع مسار لفتح تفاصيل العملية داخل التطبيق. يظهر على شاشة القفل نص عام فقط دون مبلغ أو عملة أو تاجر أو هوية حساب/بطاقة؛ وتظهر التفاصيل داخل Wafferly. لا يُرسل إشعار نجاح عند فشل أو غموض نتيجة التنفيذ.
> 23. **Normal transaction lifecycle:** العملية المسجلة تلقائيًا تصبح معاملة Wafferly عادية، ويمكن تعديلها أو حذفها عبر نفس قواعد ومسارات المعاملات العادية؛ ويظل مصدر SMS provenance metadata لا يقيّد التعديل أو الحذف.
> 24. **No recreation after user deletion:** إذا حذف المستخدم معاملة مصدرها SMS، فلا يعيد Wafferly إنشاء نفس الحدث من نفس `SourceOccurrence` خلال إعادة التشغيل أو إعادة المعالجة أو Backfill أو Rescan، ما دامت هوية المصدر/الحدث قابلة للإثبات ودليل المنع محفوظًا. يحتفظ التطبيق بأقل metadata لازم لهذا الغرض، بلا Raw SMS أو Full Sender أو Masked Excerpt أو نسخة مخفية من بيانات المعاملة. لا يطبق TTL اعتباطيًا على هذا الحد الأدنى إذا كان حذفه يسمح بإعادة إنشاء المعاملة؛ وتظل حدود Restore وفقد الهوية كما هي موضحة في §9 و§10.
> 25. **Auto Record OFF transition:** عندما يوقف المستخدم `AUTO_RECORD`، لا يبدأ أي Auto Record financial dispatch جديد بعد سريان الإيقاف. Candidates التي لم تبدأ عبور حدود التنفيذ المالي تبقى/تعود إلى Review Queue وتتطلب تأكيدًا صريحًا؛ والعمليات التي سبق إرسالها إلى مسار التنفيذ المالي أو أصبحت نتيجتها مجهولة تتم مصالحتها بنفس الـsnapshot المجمد و`operationId` وrequest fingerprint، من دون إنشاء عملية جديدة. لا يُحذف Candidate أو Transaction بسبب تغيير الإعداد. إعادة تشغيل `AUTO_RECORD` لا ترقي Candidates القديمة الموجودة في Review Queue تلقائيًا. يظل Live Reception ومعالجة SMS مستقلين عن مفتاح سلوك التسجيل هذا.
> 26. **Non-destructive Rescan after user edit:** إذا أعاد المستخدم فحص مصدر SMS مرتبط بمعاملة سبق أن عدّلها، فلا يجوز لـRescan أن يستبدل قيم المستخدم أو ينشئ معاملة مالية ثانية لنفس واقعة المصدر المرتبطة. إذا اختلفت البيانات المستخرجة حديثًا عن المعاملة المعدّلة، يظهر التعارض للمراجعة الصريحة، وتظل المعاملة الحالية كما هي حتى يختار المستخدم إجراء مصالحة واضحًا. أي تطبيق للتغييرات المقبولة يمر عبر مسار التعديل العادي للدومين و`FinancialOperationEngine`، ولا ينفذ Rescan أثرًا ماليًا ضمنيًا. يظل منع إعادة إنشاء نفس واقعة المصدر المحذوفة ساريًا؛ ولا تكفي مشابهة المبلغ أو التاجر أو التاريخ وحدها لمنع واقعة مستقلة أو معاملة يدوية جديدة.

**CONTROL-STATE STATUS:** The `DISABLED` Master OFF precedence over Live Reception and Backfill is OWNER-APPROVED on 2026-12-07. The Project Owner also approved on 2026-12-07 that Backfill may run while Live Reception is OFF when an active Processing Mode is selected, the user explicitly starts Backfill, and `READ_SMS` is granted. Live Reception remains OFF during that run. These are product-behavior decisions; exact state-machine persistence, Android component behavior, permission lifecycle, and background-work implementation remain technical validation items.

**Governance note:** لا تغيّر هذه الإضافات بنود قناة SMS الوحيدة، وLocal-first، وGeneric Debt Core، و`FinancialOperationEngine`، ومراحل Drift/AI readiness، وGoogle Play review. تبقى جميعها سارية.

---

## A3. §0.2 — replace the identity and deduplication bullets

**Location:** Rev 2.2 §0.2 bullets describing `ProcessedMessage`, HMAC identity, and Receiver/Backfill deduplication.

**PROPOSED TEXT — replace only those related bullets; retain all unrelated §0.2 bullets:**

> - يظل Raw SMS body في الذاكرة فقط أثناء الفحص والتحليل، ولا يُحفظ في DB أو Logs أو Analytics أو Backups أو Cloud Sync. تظل قواعد `Masked Excerpt` المسموح بها في §9.3 سارية؛ المنع هنا خاص بالنص الخام، وليس حظرًا تلقائيًا لكل metadata أو excerpt مشتق ومسموح.
> - يجب الفصل مفاهيميًا بين ثلاثة أشياء: **تحليل محتوى الرسالة**، و**ظهور مستقل للرسالة في المصدر**، و**حدث مالي مستخرج من هذا الظهور**. نموذج `MessageAnalysis / SourceOccurrence / Candidate` هو التصميم المقترح لتوضيح هذا الفصل، وليس Schema معتمدًا أو توجيهًا لإعادة تسمية كل استعمالات `ProcessedMessage` في الكود.
> - يظل HMAC fingerprint مبنيًا على `normalizedSender + canonicalTimestamp + normalizedBody`، مع اختيار `DATE_SENT` إذا كان موجبًا وصالحًا وإلا `DATE`، ولا يتضمن `sourceMessageId` أو subscription/SIM ID أو processing time. لا يُغيّر هذا التعديل مادة HMAC المعتمدة في Rev 2.2.
> - الـfingerprint هو مفتاح محتوى/تحليل ضمن إصدار المفتاح وقواعد canonicalization؛ ولا يثبت بمفرده أن ظهورين في Inbox هما نفس `SourceOccurrence`. لذلك يمكن إعادة استخدام نتيجة تحليل محتوى متطابق، مع إبقاء كل ظهور مصدر مستقلًا متى أثبت المصدر أنه صف مستقل.
> - إذا أثبتت أدلة المصدر أن Receiver claim وInbox row يمثلان نفس الظهور، يمكن ربطهما بظهور مصدر داخلي واحد. أما إذا كانا صفين مستقلين، أو لم توجد أدلة كافية للربط، فلا يجوز دمجهما لمجرد تطابق fingerprint أو تقارب الوقت أو تشابه البيانات المالية.
> - يجب أن يظل Live Receiver قادرًا على استقبال الرسائل الجديدة دون اشتراط تشغيل Backfill أو منح `READ_SMS`. لكن طريقة إنشاء واستمرار `SourceOccurrence` أو Candidate من Receiver payload قبل ظهور Inbox row، ومدى قابلية الحدث للتنفيذ في غياب source-row correlation، تظل مسائل تصميم/اختبار مفتوحة في §3 و§9 و§10؛ لا يحسمها هذا التعديل.
> - يحتفظ Wafferly بقرار المستخدم حذف معاملة SMS من خلال الحد الأدنى من source/event suppression evidence اللازم لمنع إعادة إنشاء نفس الحدث، وفق §9.4 و§14.4. أسماء الحقول والـindexes وآلية التشفير أو ربط tombstone بمفتاح HMAC تظل تفاصيل تقنية غير معتمدة.

**ملاحظة تعارض يجب حلها في نص §9.2 الأصلي:** صيغة “one ProcessedMessage and one Candidate per Event span” لا يمكن أن تظل قاعدة هوية شاملة إذا كانت الرسائل ذات fingerprint المتطابق قد تأتي من صفوف Inbox مستقلة. يجب أن تشرح المواصفة لاحقًا أن uniqueness الخاصة بالتحليل لا تفرض uniqueness على SourceOccurrence أو Candidate عبر ظهورين مستقلين.

---

## A4. §1.2 Safety principles — replace the absolute no-automatic-execution bullet

**Location:** Rev 2.2 §1.2, current bullet: “كل Event Draft قابل للمراجعة. لا يوجد تنفيذ مالي تلقائي من SMS أو AI.”

**PROPOSED TEXT — replace that bullet with:**

> - كل حدث مالي مؤهل يمر ببوابات validation وdispatch eligibility قبل أي أثر مالي. في `REVIEW_BEFORE_SAVE` لا يحدث أي أثر مالي قبل مراجعة المستخدم وتأكيده الصريح. يجوز لـ`AUTO_RECORD` تنفيذ النطاق المحدود المعتمد فقط وفق §4.6، وبعد اختيار صريح وموافقة منفصلة واجتياز جميع بوابات السلامة وحدود الدومين وDrift/SQLite Atomicity وDurable Idempotency. لا يجوز لأي Candidate احتاج AI لتفسير أو استخراج أو استكمال أو إصلاح أو حسم حقل مالي جوهري أن يستخدم Auto Record في V1.
>
> - Auto Record ليس صلاحية كتابة مستقلة للـParser أو AI أو Receiver؛ إنه مسار تنفيذ مشروط داخل Wafferly. يظل الأثر المالي حصريًا عبر owning-domain ingress و`FinancialOperationEngine`، ولا يجوز تجاوز قواعد التحقق أو هوية العملية أو الإيصال الدائم أو المعاملة الذرية.

**Retain unchanged:** Fail Closed, no silent misclassification, Ledger as source of truth, negative guards, no Raw SMS persistence, and no parallel SMS ledger.

### A3–A4 review disposition

- **Source-aligned:** preserving the existing HMAC input contract, Raw SMS prohibition, financial single-writer rule, and negative guards.
- **Required correction:** do not treat one content fingerprint as one unique source occurrence; preserve separate Inbox rows when the source proves they are distinct.
- **Still proposed:** the names and three-entity conceptual model; the exact uniqueness key may include `fingerprintSchemaVersion` in addition to `hmacKeyVersion`, but that is a schema-evolution proposal from the identity review and is not an owner-approved change to Rev 2.2 yet.
- **Not decided here:** whether an unlinked Receiver claim can produce a Candidate before Inbox-row correlation, and how that claim survives process death without persisting Raw SMS.

---

## A5. §2 — add a separate-control subsection and clarify defaults

**Location:** Add a new subsection immediately after the introductory paragraph of §2, before current §2.1.

**PROPOSED TEXT — new §2.0 “Separate SMS controls and precedence”:**

> ### 2.0 Separate SMS controls and precedence
>
> The following controls must be represented and persisted separately, with the master-gate relationship defined below:
>
> | Control | Values / initiation | What it controls | What it does not imply |
> |---|---|---|---|
> | Processing Mode | `DISABLED`, `CUSTOM_KEYWORD_FILTER`, `AUTOMATIC_DETECTION` | Master gate and selection of SMS processing rules | Does not select recording behavior |
> | Live SMS Reception | `ON/OFF` | Whether new incoming SMS is received through the Android Receiver while processing mode is active | Does not scan historical Inbox or enable Auto Record |
> | Recording Behavior | `REVIEW_BEFORE_SAVE` / `AUTO_RECORD` | Whether supported Candidates require per-operation confirmation or may pass the narrow automatic path | Does not enable Live Reception or Backfill |
> | Historical Backfill | User-initiated `START/CANCEL` action with separate permission gate | Whether eligible historical Inbox rows are scanned while processing mode is active | Does not enable Live Reception or Auto Record |
>
> `DISABLED` remains the safe initial Processing Mode default and is the Master OFF state for all SMS intake and processing. When the user selects either active mode (`CUSTOM_KEYWORD_FILTER` or `AUTOMATIC_DETECTION`), Live Reception can be separately enabled by the user; Historical Backfill remains optional and user-initiated. **OWNER-APPROVED — 2026-12-07:** Backfill may run while Live Reception is OFF, provided an active Processing Mode is selected, the user explicitly starts Backfill, and `READ_SMS` is granted. Backfill does not enable Live Reception. `REVIEW_BEFORE_SAVE` remains the default recording behavior. `LIVE_SMS_RECEPTION` remains OFF until separately enabled by the user.
>
> **STATE MAPPING — mixed status:**
> - Active Processing Mode + Live Reception ON: new incoming SMS may enter the Receiver path. Backfill may be OFF or separately started.
> - **OWNER-APPROVED — 2026-12-07:** Active Processing Mode + Live Reception OFF + explicit Backfill Start + `READ_SMS` granted: historical Inbox rows may be processed under the selected Processing Mode and Financial Relevance Gate. Live Receiver intake remains OFF; this does not enable Live Reception.
> - Active Processing Mode + both OFF: no SMS intake occurs.
> - `DISABLED`: Live Reception and Backfill are both blocked, regardless of their previously stored preferences. **This Master OFF precedence is OWNER-APPROVED — 2026-12-07.**
>
> **OWNER-APPROVED — 2026-12-07:** `DISABLED` is the Master OFF state and blocks both Live Reception and Historical Backfill, regardless of their saved ON/active preferences. This is an in-app capability gate; it does not revoke Android permissions from system settings. Backfill already running is stopped/cancelled. No new Parser/AI work or SMS-originated financial dispatch may begin while disabled. Existing Candidates/Review Queue data, committed financial transactions, and minimum suppression/financial-integrity evidence are retained. Any already-started financial command or unknown outcome is reconciled using its same frozen snapshot and `operationId`; do not create a new operation identity. After the user re-enables an active Processing Mode, Live Reception remains OFF until separately enabled again, and Backfill remains stopped until the user explicitly starts it again.

**PROPOSED TEXT — add to current §2.1 `DISABLED`:**

> - **OWNER-APPROVED — 2026-12-07:** `DISABLED` is the Master OFF state. It blocks Live Receiver intake, stops/cancels any active Backfill, blocks new Parser/AI processing, and blocks all new SMS-originated financial dispatch regardless of the separately stored Live/Backfill/Recording Behavior preferences.
> - `DISABLED` does not revoke Android `RECEIVE_SMS` or `READ_SMS` permissions in system settings. It disables Wafferly's use of the corresponding capabilities while the master gate is OFF.
> - `DISABLED` does not delete existing Candidates/Review Queue data, committed financial transactions, required financial receipts/audit records, or minimum source/event deletion-suppression evidence.
> - Any financial command already dispatched before `DISABLED` takes effect, including an unknown execution outcome, must be reconciled using the same frozen command snapshot and same `operationId`. Do not create a second command or identity to force a stop.
> - After the user selects an active Processing Mode again, Live Reception remains OFF until separately enabled by the user. A Backfill operation remains stopped and requires a new explicit user Start after reactivation; stored checkpoint/data may be used only under the separately validated Backfill resume policy.
> - Turning Live Reception OFF while an active Processing Mode remains selected disables future Receiver intake and does not automatically delete existing Candidates. **OWNER-APPROVED — 2026-12-07:** a separately user-started Backfill may still run while Live Reception is OFF, provided `READ_SMS` is granted and the Processing Mode remains active. Turning Live OFF does not itself start Backfill; explicit user Start is still required. The treatment of pending/in-flight Candidates during ordinary Live/Backfill toggles must be defined and tested before release.

**Note:** This subsection intentionally preserves the current `DISABLED` state while introducing a separate Live Reception control. It does not silently rename or remove the existing modes.

**Owner decision status:** The separation of Processing Mode, Live Reception, Recording Behavior, and Historical Backfill is the selected control model. `DISABLED` as Master OFF and Backfill operation while Live Reception is OFF (under an active Processing Mode, explicit user Start, and `READ_SMS` permission) are both OWNER-APPROVED by the Project Owner on 2026-12-07. Exact implementation mechanics, Android component lifecycle, permission revocation, cancellation/recovery behavior for background work, and target-device verification remain technical validation items. Backfill-originated Candidates are OWNER-APPROVED as Review-only throughout V1, regardless of Live Reception state or global Recording Behavior; exact provenance/reconciliation implementation remains unverified.

---

## A6. §3.2 Historical Backfill — replace the subsection

**Location:** Replace existing §3.2 in full.

**PROPOSED TEXT:**

> ### 3.2 Optional user-initiated historical Backfill
>
> Historical Backfill is a separate optional capability. It is not required for Live SMS Reception and is not started merely because the user enables Live SMS.
>
> - The user must explicitly start Backfill after a clear disclosure of its purpose, scope, and permission requirement.
> - `READ_SMS` is requested only for the Backfill capability when required and permitted. Declining or revoking `READ_SMS` must not disable new-message Live Reception when `RECEIVE_SMS` remains granted and Live Reception is ON.
> - If only `RECEIVE_SMS` is granted, Live Reception may operate while no historical Inbox query is attempted. **OWNER-APPROVED — 2026-12-07:** if only `READ_SMS` is granted, or `READ_SMS` is available while `RECEIVE_SMS` is denied/not used, the user may explicitly start Backfill while Live Reception remains OFF, provided the Processing Mode is active. Backfill does not enable the Receiver. If neither relevant permission is granted, neither capability may access SMS. If Processing Mode is `DISABLED`, neither capability operates even when permission is present.
> - Backfill applies the selected Processing Mode and Financial Relevance Gate before any permitted retention or deeper analysis. It does not retain nonmatching message bodies.
> - Backfill is bounded, paginated, checkpointed, and resumable according to the validated design. It must not rescan the entire Inbox on every application launch.
> - The range/window, paging limits, overlap/late-row strategy, checkpoint versioning, cancellation semantics, and exact Rescan scope/range/execution mechanics remain OPEN until validated. The product rule for Rescan after user edit is OWNER-APPROVED in Draft O; this does not close those technical details.
> - Backfill and Live Receiver may observe the same logical message. They must reconcile through source evidence without collapsing distinct Inbox rows that merely share the same fingerprint.
>
> **Auto Record interaction — OWNER-APPROVED V1 boundary (2026-12-07):** Every Candidate originating from Historical Backfill remains in `REVIEW_BEFORE_SAVE` / Review Queue throughout V1, regardless of whether Live Reception is OFF or ON and regardless of whether the global Recording Behavior is `AUTO_RECORD`. A Backfill-originated Candidate requires explicit user review and confirmation before any supported financial dispatch. It must not enter automatic dispatch merely because Live Reception is also enabled.
>
> If the same source message is later observed by Live Receiver, reconciliation must not create a second Candidate or retroactively promote a Backfill-originated Candidate into Auto Record. If a separately created Live Receiver-originated Candidate is proven to be the same source occurrence, preserve one source/event identity and its established provenance; if provenance cannot be established reliably, the Candidate remains Review-only. The exact source-origin persistence and reconciliation mechanism is a technical design item, not an approved schema.

---

## A7. §3.3 Receiver in background — replace the subsection

**Location:** Replace existing §3.3 in full.

**PROPOSED TEXT — replacement §3.3:**

> ### 3.3 Live SMS Receiver and background intake
>
> **Android delivery boundary**
>
> - Live Reception is an explicit ON/OFF capability. When it is ON, Processing Mode is active, and the applicable Android permission is granted, Wafferly registers/enables the approved receiver for `Telephony.Sms.Intents.SMS_RECEIVED_ACTION`.
> - `SMS_RECEIVED_ACTION` is the notification broadcast for newly received text SMS and requires `RECEIVE_SMS`. The Android API exposes the message PDUs through the broadcast intent and provides `getMessagesFromIntent()` to decode them.
> - Android documents an exception for messages containing an SMS Retriever hash: the broadcast is delivered only to the app corresponding to that hash (and listed eligible apps). Therefore, do not claim that every SMS on the device is guaranteed to reach Wafferly's Receiver. Validate the intended bank/merchant sender cases on target devices and preserve this platform limitation in product claims.
> - Wafferly is not made the default SMS application by this design. `SMS_DELIVER_ACTION` is a different path delivered only to the default SMS application; Wafferly must not claim that it owns the system SMS-delivery/write responsibility merely because it receives `SMS_RECEIVED_ACTION`.
> - The Receiver must not query historical Inbox rows unless the separate `READ_SMS` capability has been granted and the user separately starts Backfill. Live Reception must work as a distinct capability without requiring Backfill consent.
>
> **Receiver execution budget**
>
> - `BroadcastReceiver.onReceive()` is called on the process main thread by default. It must not perform long parsing, AI inference, network calls, user-interface work, or financial execution.
> - `goAsync()` may move a small amount of immediate work off the main thread, including bounded disk I/O, but it does not remove the broadcast execution deadline. Android's API reference describes a general receiver response window of about 10 seconds and warns that long work should be handed to a system background-work facility.
> - The Receiver's responsibility is therefore limited to permission/mode validation, decoding and validating the transient broadcast envelope, performing only the approved bounded local intake steps, and making a durable handoff. It must finish its `PendingResult` correctly when `goAsync()` is used.
> - Wafferly must not keep a permanent Flutter process or continuously running service merely to receive new SMS. Android invokes the registered Receiver according to its broadcast lifecycle; Wafferly must not promise uninterrupted reception under force-stop, permission revocation, device/OEM restrictions, or other platform conditions.
>
> **Durable handoff and no-Raw-SMS boundary**
>
> - Raw SMS body/PDUs are transient inputs only. They must not be placed in WorkManager `Data`, `WorkRequest` input, persistent queue payloads, logs, analytics, crash reports, backups, or Cloud Sync. A worker must receive only an opaque local intake/occurrence identifier and load permitted non-body state from Wafferly's local persistence boundary.
> - Before `onReceive()` finishes, the selected design must commit the minimum permitted non-body intake state needed to recover the work, such as an immutable internal occurrence identifier, source timestamps/evidence, HMAC/key/schema versions, controlled mode/relevance/parser outcomes, and any validated derived event fields or approved Masked Excerpt. The final field set is not approved by this clause and must follow the privacy/data-minimization rules.
> - If deterministic parsing can be completed within the proven receiver handoff budget, its validated, non-body result may be staged for later review/dispatch. AI, network calls, and financial effects remain outside the Receiver.
> - The durable row and the WorkManager request are not one shared transaction. The design must account for a crash after the local intake row commits but before the WorkManager request is enqueued. A recoverable intake/outbox state in Wafferly's database plus a reconciliation scheduler/worker must rediscover committed-but-not-scheduled work. The exact protocol and its recovery bound require a Drift/SQLite + WorkManager spike.
> - WorkManager is a candidate for continuing deferrable or immediate background work because Android documents persistence across app restarts and device reboots. This does not mean execution is immediate or guaranteed at a fixed time: constraints, quotas, system scheduling, preemption, and user/system stopping behavior still apply. Do not promise a completion SLA until measured on target devices.
> - Process death **after** the non-body intake commit must recover from that committed state without creating a second SourceOccurrence, Candidate, AI attempt, or financial effect. Process death **before** the non-body commit remains a possible loss window unless a separately approved mechanism closes it; the product must not claim lossless capture without evidence.
>
> **Important product/architecture gap — AI and unknown formats**
>
> - With the current no-Raw-SMS-persistence rule, a Receiver-only message that has no deterministic match cannot automatically be sent to AI later unless its source content remains available through another permitted route. When `READ_SMS` is not granted, or no separately authorized source-read operation is available, Wafferly must not assume it can re-read the Inbox row.
> - Therefore, AI fallback for Live Receiver-only `NO_MATCH` / `NO_ROUTE` messages is **not guaranteed** by the current requirements. Before implementation, select and document one of these outcomes: (A) process only what can be safely derived during the bounded live intake and retain no later AI source; (B) allow later AI only when the user independently granted an authorized source-read capability and the source row is available; or (C) consider a separately disclosed, explicitly approved, short-lived encrypted raw-body staging exception. Option C conflicts with the current no-Raw-SMS-persistence rule and is not approved by this draft.
> - If the chosen path cannot safely recover the source content, preserve the permitted non-body outcome and mark it for a clearly defined unavailable/unsupported/manual path; do not fabricate a complete Candidate from missing fields or promise AI review that cannot be performed.
>
> **Occurrence and dispatch rules**
>
> - A Live Receiver event may establish a provisional `SourceOccurrence` before an Inbox row is visible, using an immutable internal occurrence ID and separate receiver-claim evidence. This is a proposed design direction; it does not approve the exact schema or Candidate lifecycle.
> - Receiver and Backfill may attach locators to one occurrence only when the available evidence proves that they refer to the same source appearance. A matching fingerprint alone is insufficient. Ambiguous relationships remain visibly ambiguous and must not be guessed or silently merged.
> - A provisional/unlinked occurrence may be retained for safe review according to the approved lifecycle, but it must not enter `AUTO_RECORD` while required source identity or duplicate guards remain uncertain.
> - The exact treatment of receiver-only Candidates, unmatched claims, AI eligibility without Inbox access, and Auto Record eligibility by source path remains OPEN until the Project Owner and technical validation close it.
>
> **Validation requirements**
>
> - Test app process death before and after the durable intake commit, before and after WorkManager enqueue, during Worker execution, and during retry/recovery.
> - Test device reboot, user force-stop / system stop, revoked `RECEIVE_SMS`, revoked `READ_SMS`, active Processing Mode with Live Reception OFF, and Live Reception ON without Backfill.
> - Test Receiver/Backfill concurrency, repeated broadcasts, multiple-SIM metadata variation, sender/timestamp differences, provider-row delay/unavailability, and ambiguous source matching.
> - Tests must verify that Raw SMS body/PDUs never appear in persistent DB state, WorkManager input, logs, crash reports, backups, or cloud payloads.
> - No result is marked passed by this amendment text; all platform, persistence, and device behavior remains `NOT VERIFIED` until evidence is attached.

---

## A8. §4 architecture diagram — amend the intake, analysis, and recording branches

**Location:** Replace the current §4 high-level flow diagram with the diagram below, then append the explanatory text.

**PROPOSED DIAGRAM TEXT:**

```text
                    SMS SOURCES
           +----------------------------+
           |                            |
           v                            v
   LIVE SMS_RECEIVED             USER-STARTED BACKFILL
   RECEIVE_SMS + Live ON         READ_SMS + explicit start
           |                            |
           +-------------+--------------+
                         v
              TRANSIENT SOURCE ENVELOPE
              Raw body/PDUs in memory only
                         |
                         v
               PROCESSING MODE GATE
        DISABLED -> STOP / no SMS intake processing
        CUSTOM_KEYWORD_FILTER -> selected-term match
        AUTOMATIC_DETECTION -> system detection
                         |
                         v
              FINANCIAL RELEVANCE GATE
        NOT_RELEVANT / KEYWORD_MISS -> discard content
        eligible / relevant -> continue
                         |
                         v
             CONTENT ANALYSIS + OCCURRENCE
          MessageAnalysis (conceptual, reusable)
          SourceOccurrence (distinct source appearance)
          Schema is proposed; not approved
                         |
                         v
             DETERMINISTIC PARSER FIRST
                         |
             +-----------+-------------------+
             |                               |
             v                               v
     COMPLETE / VALIDATED            NO_MATCH / NO_ROUTE
     supported event                 + STRONG_FINANCIAL
             |                       + no negative/ambiguous guard
             |                               |
             |                               v
             |                         AI READINESS GATE
             |                         Drift state ready?
             |                         source content available?
             |                               |
             |                      +--------+--------+
             |                      |                 |
             |                      v                 v
             |                   AI proposal       Not eligible
             |                   review-only      / source unavailable
             |                      |                 |
             +----------------------+-----------------+
                                    v
                       EVENT DRAFT + VALIDATION
                       Candidate per source event
                                    |
                                    v
                        DISPATCH ELIGIBILITY GATE
              supported domain / identity / duplicate / safety
                                    |
                                    v
                         RECORDING BEHAVIOR ROUTER
                         /                       \
                        v                         v
              REVIEW_BEFORE_SAVE              AUTO_RECORD
              user review + confirm      approved deterministic scope
                        |                 explicit opt-in + all gates
                        +-----------+-------------+
                                    v
                     OWNING DOMAIN COMMAND INGRESS
                                    |
                                    v
                        FinancialOperationEngine
                                    |
                                    v
                     ATOMIC DRIFT/SQLITE COMMIT
                     financial mutation + receipt
                                    |
                                    v
                       POST-COMMIT RESULT / NOTICE
```

**PROPOSED TEXT — append after the diagram:**

> 1. The **Processing Mode Gate** and **Recording Behavior Router** are separate controls. `AUTOMATIC_DETECTION` is not Auto Record, and Live Reception does not imply financial saving.
> 2. `MessageAnalysis`, `SourceOccurrence`, and `Candidate` describe three different identity meanings. Their relationship in this diagram is conceptual only; the exact schema and constraints remain OPEN pending a focused Drift/SQLite spike.
> 3. Deterministic parsing is the first understanding path. AI is considered only after deterministic `NO_MATCH` / `NO_ROUTE`, `STRONG_FINANCIAL` evidence, no negative/ambiguous guard, Drift-backed AI readiness, and source-content availability. AI output is always review-only in SMS V1 and cannot enter Auto Record.
> 4. Both recording paths converge on the same owning-domain ingress and `FinancialOperationEngine`. Auto Record does not create a parallel writer, bypass source-domain rules, or bypass operation identity, durable idempotency, or atomicity.
> 5. **OWNER-APPROVED — 2026-12-07:** every Candidate originating from Historical Backfill remains Review-only in V1 even when Live Reception is ON and the global Recording Behavior is `AUTO_RECORD`. Later Receiver observation must not create a parallel Candidate or retroactively promote a Backfill-originated Candidate. Source-origin reconciliation must preserve one identity and must fail closed to Review-only when provenance is uncertain; exact persistence mechanics remain proposed.
> 6. A message whose content cannot be durably represented without Raw SMS body cannot be promised for later AI processing. The diagram therefore includes a source-availability gate and does not imply that every Receiver-only message will produce an AI-assisted Candidate.

### A8.1 Background execution and financial execution are separate boundaries

**PROPOSED TEXT — add after §4 diagram explanatory notes:**

> - `BroadcastReceiver` handles the delivery event and performs only bounded intake/handoff work. It is not the long-running parser, AI runtime, or financial command handler.
> - WorkManager/another validated scheduler resumes processing by an opaque local intake ID. The worker reloads only allowed local derived state; it must not receive Raw SMS body as persisted work input.
> - Durable intake state and scheduled work are reconciled separately. The system must recover committed intake rows that do not yet have a scheduled worker, without assuming cross-database atomicity between Drift and WorkManager.
> - A worker retry must resume the same logical analysis/occurrence/event identity. A financial retry must reuse the same stable `operationId` and receipt contract; it must not create a fresh financial intent merely because the worker restarted.
> - Background parsing/AI and financial execution are separate stages. A background worker may prepare a Draft, but only the owning-domain path and `FinancialOperationEngine` may commit financial truth.

### A8.2 Platform reference and validation note

The Android platform statements in A7/A8 are based on the Android Developers API reference and WorkManager documentation consulted on 7 December 2026:

- `Telephony.Sms.Intents`: `SMS_RECEIVED_ACTION`, PDUs, `getMessagesFromIntent()`, and the `RECEIVE_SMS` requirement: https://developer.android.com/reference/android/provider/Telephony.Sms.Intents
- `BroadcastReceiver`: `onReceive()` thread/response expectations and `goAsync()` limitations: https://developer.android.com/reference/android/content/BroadcastReceiver
- Android persistent background work: WorkManager persistence across app restarts/device reboots, scheduling constraints, expedited work, and retry behavior: https://developer.android.com/develop/background-work/background-tasks/persistent

These platform references do not prove Wafferly's specific implementation. Receiver delivery, WorkManager scheduling, Drift handoff, raw-body exclusion, device/OEM behavior, and recovery must be verified by project-specific tests before any implementation claim.

---

## A9. §4.5 Confirmation — replace the subsection and add §4.6

**Location:** Replace existing §4.5 with the text below; then insert new §4.6.

**PROPOSED TEXT — replacement §4.5:**

> ### 4.5 Financial dispatch and confirmation
>
> - In `REVIEW_BEFORE_SAVE`, each supported financial Candidate requires explicit user review and confirmation before financial dispatch.
> - In `AUTO_RECORD`, per-message confirmation may be omitted only for a Candidate that satisfies every requirement in §4.6. `AUTO_RECORD` is a separate, prior, informed user opt-in; it is not implied by Live Reception, Detection Mode, Backfill consent, or a parser match.
> - Both paths use the same owning-domain ingress and `FinancialOperationEngine`. `AUTO_RECORD` is a dispatch authorization path, not a second financial engine, a direct database writer, or a bypass around domain validation.
> - Before the first financial attempt, freeze the complete financially material command snapshot and establish one stable `operationId` plus its request fingerprint. Persist the intent/receipt state required by the approved Drift contract before dispatch.
> - Every retry or recovery attempt for that same frozen logical operation must reuse the same `operationId` and request fingerprint. An unknown outcome remains locked for reconciliation; it must not be retried as a new operation or assigned a new identity.
> - The financial mutation, durable idempotency receipt/result, and final execution disposition must commit atomically through the real Drift/SQLite UnitOfWork. No financial save is allowed before that atomicity and idempotency path is proven for the relevant event type.
> - No Parser, AI provider, Android adapter, Review UI, WorkManager worker, or notification component may write financial records directly. Background workers may prepare or resume an authorized command, but financial truth is written only through the owning domain and `FinancialOperationEngine`.
> - Unsupported or uncertain events do not receive financial dispatch merely because they were detected or a Candidate was created.

**PROPOSED TEXT — new §4.6:**

> ### 4.6 `AUTO_RECORD` eligibility and completion contract
>
> **User choice and consent**
>
> - Initial setup presents `REVIEW_BEFORE_SAVE` and `AUTO_RECORD` as distinct recording choices.
> - `REVIEW_BEFORE_SAVE` is the selected default.
> - `AUTO_RECORD` requires a separate informed user action and a clear disclosure that eligible transactions may be added without per-message confirmation.
> - Live Reception, Detection Mode, and Backfill consent do not enable `AUTO_RECORD`.
> - The user may switch recording behavior in SMS Settings without repeating unrelated permissions, except where Android permission state itself has changed.
>
> **Initial V1 event scope — OWNER-APPROVED**
>
> Only this event class may qualify at initial launch:
>
> ```text
> eventKind   = purchase
> eventStatus = posted
> direction   = outflow
> instrument  = supported bank-account source
> parser      = approved, deterministic, validated Provider Parser/Template
> ```
>
> This is an initial launch restriction. It does not permanently exclude other event types from later Wafferly scope; expanding Auto Record to another type requires a separate owner decision and evidence under the existing decision record.
>
> **Mandatory eligibility gates**
>
> 1. The user explicitly enabled `AUTO_RECORD` through the separate informed opt-in.
> 2. Live SMS Reception is enabled and the applicable `RECEIVE_SMS` permission is granted, with an active Processing Mode.
> 2A. The Candidate is not Backfill-originated. Every Backfill-originated Candidate is Review-only throughout V1, even if Live Reception is ON and global `AUTO_RECORD` is enabled; explicit user review/confirmation is required for a supported financial operation.
> 3. The configured Processing Mode and `FinancialRelevanceGate` admit the message. The message must not be blocked by a mode, privacy, or negative-event guard.
> 4. The event is a completed/posted bank-account purchase with `eventKind=purchase`, `eventStatus=posted`, and `direction=outflow`.
> 5. Every financially material field required by the approved event contract is extracted through the approved deterministic Parser/Template, is exact and complete, and passes deterministic and domain validation.
> 6. AI has not inferred, filled, repaired, or resolved any financially material field, including amount, currency, event kind, direction, status, material time, or source account/instrument identity. Any AI-dependent Candidate remains Review-only in V1.
> 7. Final account/source selection is performed through Wafferly's approved account-selection/domain rules; AI must not choose the final account.
> 8. There is no unresolved ambiguity, incomplete field, possible duplicate requiring review, conflicting source evidence, negative-event indication, or unsupported-action condition.
> 9. The exact owning-domain ingress and execution path for the event is implemented and tested. Detection or review support alone is insufficient.
> 10. A stable operation identity and durable idempotency behavior are enforced. The same logical event cannot create a second operation merely because the worker, app, or process restarted.
> 11. The financial mutation and required durable idempotency receipt/result commit atomically through the real Drift/SQLite UnitOfWork.
>
> If any gate fails, the event must not be automatically recorded. It is routed to Review Queue, clarification, duplicate review, or a non-executable unsupported state as appropriate. It must not be force-saved or silently discarded.
>
> **Backfill-originated Candidates — OWNER-APPROVED V1 RESTRICTION (2026-12-07)**
>
> Every Candidate created from a Historical Backfill observation remains `REVIEW_BEFORE_SAVE` / Review Queue throughout V1, regardless of whether Live Reception is OFF or ON and regardless of the global Recording Behavior setting. A supported Candidate requires explicit user review and confirmation before financial dispatch. It is not eligible for `AUTO_RECORD`.
>
> If the same source message is later observed by Live Receiver, reconciliation must not create a second Candidate or retroactively promote a Backfill-originated Candidate into Auto Record. If an independently established Live Receiver-originated Candidate is proven to be the same source occurrence/event, reconcile the source evidence without creating a duplicate Candidate and preserve the original Live provenance only when it is reliably established. If source origin or linkage is ambiguous, fail closed to Review-only. The exact provenance persistence and reconciliation mechanism remains a technical design/validation item.
>
> **Other event types outside initial Auto Record scope**
>
> Bank fees, ATM withdrawals, transfers, cash deposits, income/credits, Credit Card purchases, refunds, reversals, pending/failed/declined events, AI-dependent Candidates, ambiguous/incomplete events, and unsupported events are not eligible for initial Auto Record. They may be detected or reviewable only when their own detection and domain-review paths are supported. This does not promise that every such path is implemented in the first build.
>
> **Execution outcome and notification**
>
> - Auto Record is considered successful only after the financial mutation and required durable receipt/result have committed.
> - A success notification may be emitted only after that successful commit and must follow the separately approved generic lock-screen privacy rule.
> - Failed, rejected, or unknown outcomes must not generate a success notification.
> - An unknown outcome must be reconciled using the same frozen command snapshot, `operationId`, and request fingerprint; it must not trigger a second operation with a new identity.
>
> **Recording-behavior transition — OWNER-APPROVED (2026-12-07)**
>
> - Switching `AUTO_RECORD` OFF takes effect as a gate on new automatic financial dispatch. A Candidate that has not crossed the owning-domain / `FinancialOperationEngine` dispatch boundary must not begin automatic execution; it remains or returns to `REVIEW_BEFORE_SAVE` / Review Queue and requires explicit user confirmation through the supported path.
> - A command already submitted across the financial dispatch boundary before OFF takes effect is not assigned a new identity or blindly cancelled. It completes/reconciles according to its existing execution lifecycle using the same frozen snapshot, `operationId`, and request fingerprint. An unknown outcome remains locked until reconciliation.
> - The OFF transition does not delete Candidates, Review Queue data, committed transactions, durable receipts, or audit/integrity records.
> - Re-enabling `AUTO_RECORD` applies only to newly eligible Live Receiver-originated Candidates that independently pass every gate. Candidates already routed to Review Queue because Auto Record was OFF are not retroactively promoted; each requires explicit user review/confirmation. Backfill-originated Candidates remain Review-only throughout V1 regardless of the global setting.
> - Switching `AUTO_RECORD` OFF does not, by itself, disable Live Reception, change the Processing Mode, or cancel ordinary SMS parsing/review that remains enabled under the other controls.
> - The application must serialize the OFF-setting change against the final pre-dispatch authorization check so a queued command cannot slip into a new financial dispatch after OFF has taken effect. The exact atomic/locking mechanism is a technical implementation decision and remains `NOT VERIFIED` until tested.
---

## A10. §9–§10 — separate content analysis, source occurrence, event Candidate, and financial operation identity

**Location:** Amend Rev 2.2 §9.1–§9.2 and §10.1–§10.5. Do not perform a blind global code/data rename.

**PROPOSED TEXT — add at the beginning of §9.1:**

> ### 9.1 Content analysis and source-occurrence metadata
>
> The existing `ProcessedMessage` concept must not be treated as simultaneously representing reusable content fingerprint/analysis, one distinct source appearance, and an event-level financial intention. These are separate identity meanings.
>
> The preferred conceptual model for further design is:
>
> ```text
> MessageAnalysis   = reusable content-level analysis under a fingerprint/key/schema version
> SourceOccurrence  = one distinct appearance in the Android Receiver/Inbox source stream
> Candidate         = one event-level financial intention linked to one SourceOccurrence
> FinancialOperation = one authorized financial command with its own stable operationId
> ```
>
> This is a conceptual design direction, not an approved Drift schema or a direction to rename production code immediately. Final entity names, field sets, relations, foreign keys, indexes, migrations, locator algorithms, retention, and upgrade behavior require a focused schema/SQLite spike and separate implementation authorization.
>
> `MessageAnalysis` may be reused by distinct SourceOccurrences when the versioned canonical fingerprint is equal. SourceOccurrences and Candidates must not be reused across distinct appearances merely because their message contents, fingerprints, or financial attributes match. A financial operation is a separate identity again; neither Candidate ID nor message fingerprint substitutes for `operationId`.

**PROPOSED TEXT — replace the identity-related field bullets in §9.1 with these requirements:**

> - **MessageAnalysis (proposed):** owns content/fingerprint-level analysis state under explicit `hmacKeyVersion` and `fingerprintSchemaVersion`, plus the relevant analysis-pipeline version and permitted deterministic/AI outcomes. A proposed fingerprint uniqueness scope is `(hmacKeyVersion, fingerprintSchemaVersion, messageFingerprint)`; this is not approved SQL and must be validated against key rotation and schema migration.
> - **SourceOccurrence (proposed):** owns a non-null, immutable internal occurrence ID. Optional Inbox row IDs, Receiver claim IDs, timestamps, and source-provider evidence are locators/reconciliation evidence attached to that occurrence; they are not interchangeable primary identities and must not be concatenated into a mutable authoritative `sourceOccurrenceKey`.
> - **Candidate:** is event-specific and references the SourceOccurrence and the analysis result used to derive it. One occurrence may have multiple Candidates when one SMS contains multiple events. A Candidate from one occurrence must not be merged with the Candidate from another occurrence solely because the content fingerprint is shared.
> - **AI attempt ownership (proposed):** when one AI attempt is deliberately reused for all occurrences sharing the same fingerprint-level analysis, its attempt/recovery state belongs to MessageAnalysis. Each SourceOccurrence still receives its own event Candidate and provenance. Do not let shared analysis state merge Candidate lifecycle, user corrections, deletion suppression, or financial-operation identities across occurrences. Whether all AI results can safely be reused across source occurrences remains subject to source-availability, provider/version, and validation tests.
> - No persisted entity may contain Raw SMS body/PDUs, full sender text, unmasked account/card identifiers, or a hidden copy of message content. Only permitted non-body metadata and explicitly allowed derived fields may persist.
> - Relevant negative/informational classifications may retain only the minimum metadata allowed by the existing lifecycle policy. `NOT_RELEVANT` and `CUSTOM_KEYWORD_MISS` must continue not to create a permanent per-message row.

### 9.2 Receiver + Backfill reconciliation — replace existing subsection

**PROPOSED TEXT:**

> - Receiver and Backfill use the same frozen canonicalization/HMAC contract when the required source fields and timestamp are available. The existing HMAC material and versioned normalization rules remain unchanged by this identity-model amendment.
> - Fingerprint uniqueness belongs to the reusable content-analysis layer, not to SourceOccurrence. Two distinct Inbox rows may reference one MessageAnalysis while retaining two separate SourceOccurrences and separate Candidates.
> - If Receiver and Backfill are proven by source evidence to refer to the same Inbox row/source appearance, they converge on one SourceOccurrence and one Candidate per stable event locator.
> - If two distinct Inbox rows have identical fingerprint material, they remain separate SourceOccurrences. Similarity can produce a possible-duplicate review signal but cannot prove occurrence identity.
> - Live Receiver intake must not require the user to enable Backfill or grant historical Inbox read permission. When the Inbox row is delayed or not available, the Receiver path may need a provisional SourceOccurrence/claim. Its exact persistence and Candidate lifecycle are still subject to the no-Raw-SMS recovery gap and owner/technical review.
> - If a Receiver claim cannot be linked uniquely to a source row, preserve an explicit unresolved/ambiguous state. Do not guess a match using nearest timestamp or fingerprint alone. Controlled state names such as `UNMATCHED` and `AMBIGUOUS_LINK` are examples only, not approved enum values.
> - A random Receiver claim UUID is a recovery locator for one persisted claim; it does not deduplicate separate callback deliveries of the same apparent SMS when the Android source provides no stable delivery identifier.
> - Reprocessing a provably identified source event must not create a second Candidate, AI attempt, or financial operation. Conversely, an independent source occurrence must not be suppressed because its fingerprint matches another occurrence.
> - Raw SMS body must not be persisted to facilitate Receiver/Backfill correlation. The selected durable-handoff design must explain how restart recovery works using allowed non-body state and what cannot be recovered.

**Important:** this replaces the current statement that one fingerprint necessarily maps to one `ProcessedMessage` and one Candidate per event span. It does not change the HMAC input contract and does not authorize a blind code rename.

### 10.1 Identity table — replace the current table

**PROPOSED TEXT:**

| Identifier | Meaning | Must not be confused with |
|---|---|---|
| `sourceMessageId` | Local Inbox row ID, if available; useful for lookup/re-read and source evidence | HMAC material or a portable/global identity |
| `messageFingerprint` | HMAC of canonicalized content under a specific HMAC-key and fingerprint-schema version | Unique source appearance or financial operation |
| `MessageAnalysis.id` | Proposed internal ID for reusable content-level analysis | SourceOccurrence, Candidate, or operation |
| `SourceOccurrence.id` | Proposed immutable internal identity for one distinct source appearance | Fingerprint or Receiver claim UUID |
| `receiverClaimId` | Proposed local locator for one persisted Receiver claim | Proof that separate callbacks are identical |
| `candidateId` | Stable ID for one event Candidate | MessageAnalysis ID or operationId |
| `eventLocator` | Proposed stable locator for one event within one SourceOccurrence | Event order alone, parser version, or financial identity |
| `operationId` | Stable identity of one authorized financial command | Candidate ID, eventLocator, or fingerprint |
| `deletionSuppression` | Minimal disposition for a user-deleted source occurrence/event | Second ledger or hidden transaction copy |

### 10.2 Source fingerprint — retain HMAC contract and clarify its scope

**PROPOSED TEXT — append to existing §10.2:**

> `messageFingerprint` is a content-level analysis/deduplication key. It is not a unique key for SourceOccurrence. A match indicates equal canonical fingerprint material under the same key/schema version; it does not prove that separate Inbox rows or separate Receiver callbacks represent the same source appearance.
>
> If one fingerprint is associated with multiple distinct Inbox row IDs, retain separate SourceOccurrences. If source evidence is ambiguous, do not merge, auto-suppress, or auto-record based on fingerprint equality alone.
>
> HMAC key rotation and fingerprint-schema evolution must preserve the distinction between MessageAnalysis identity and SourceOccurrence identity. A new HMAC key version may create a new MessageAnalysis record without changing a SourceOccurrence already linked by reliable source evidence. Do not claim cross-Restore deduplication after HMAC-key loss or source-locator changes unless separately proven.

**Retain unchanged from Rev 2.2:** normalized sender + canonical timestamp + normalized body; `DATE_SENT` if valid and positive, otherwise `DATE`; versioned Arabic/Unicode normalization; unambiguous field encoding; HMAC-SHA-256 with local key/version; exclusion of `sourceMessageId`, SIM/subscription ID, and processing time; and the existing Restore/key-loss limitation.

### 10.3 Candidate ID and event identity — replace the subsection

**PROPOSED TEXT:**

> ### 10.3 Candidate ID and event identity
>
> - `candidateId` is a stable internal UUID for one Candidate throughout its lifecycle.
> - The preferred Candidate natural-key direction is `(occurrenceId, eventLocator)`, where `occurrenceId` identifies one immutable SourceOccurrence and `eventLocator` identifies one event within that occurrence. This is a proposed key, not an approved database constraint.
> - Do not use `messageFingerprint` alone as Candidate identity. Do not use a mutable `sourceOccurrenceKey` that changes from `rcv:<uuid>` to `row:<id>` as the authoritative identity.
> - `eventLocator` must be repeatable across ordinary restart/retry and support multiple events in one SMS. It must not rely on `eventIndex`/event order alone or `templateVersion`.
> - A source-span anchor may be evaluated as one implementation option. Its exact construction, normalization, versioning, and privacy characteristics remain OPEN. Do not persist Raw SMS fragments or a plain, unkeyed digest of low-entropy message fragments/financial fields as though that were anonymized data.
> - Any proposed unique index on `(occurrenceId, eventLocator)` must be tested for SQLite/Drift semantics, nullability, migration, concurrency, and multi-event behavior before approval.
> - Parser, template, or normalization upgrades must not silently create a second Candidate, mutate an already reviewed/confirmed Candidate, or change a user-corrected value. If a previous event cannot be matched to a new locator deterministically, preserve the prior Candidate and route the new result through explicit reconciliation/duplicate review.

### 10.4 Operation identity — append clarification for Auto Record

**PROPOSED TEXT — append to existing §10.4:**

> - `operationId` is created for the logical financial command, not derived as an alias of `candidateId`, `messageFingerprint`, or `eventLocator`.
> - For Auto Record, the command snapshot and `operationId` must be established and durably associated with the same Candidate/source-event before the first financial attempt. A crash/retry must resume that same command identity; it must not mint a new operation ID for the same source event because an earlier worker attempt was interrupted.
> - The operation receipt protects retries of that same command. It does not by itself identify a newly recreated Candidate after Restore if source identity/key evidence was lost; such a Candidate requires the approved possible-duplicate/reconciliation path and must not Auto Record while identity remains uncertain.
> - If the user edits a Candidate before any financial attempt, the final command snapshot must reflect the reviewed values. If a prior attempt has an unknown outcome, the snapshot remains locked until reconciliation. A genuinely new command after a conclusively no-effect outcome follows the existing operation-identity rules and must not be confused with a retry of the previous command.

### 10.5 Cross-message duplicates — append

**PROPOSED TEXT — append to existing §10.5:**

> Duplicate financial similarity is a review signal only. `eventSignature` or equivalent similarity evidence must never be the unique financial identity, never auto-delete/auto-reject/auto-merge Candidates, and never suppress a separate SourceOccurrence. A potential match is shown as `POSSIBLE_DUPLICATE` (or equivalent annotation) and reviewed under an explicit rule. `operationId` and its durable receipt protect retries of the same logical operation; they do not prove that a newly recreated Candidate after Restore is the same old operation.

### A10.6 Identity decisions and validation still OPEN

> The following are not settled by this amendment text: exact SourceOccurrence schema and indexes; unique source-locator namespaces; how duplicate Receiver broadcasts are treated where no stable delivery ID exists; exact eventLocator algorithm; whether MessageAnalysis AI results can be reused safely across all source occurrences with the same fingerprint; HMAC key-rotation overlap and cleanup; source-row reconciliation after Restore; and the exact lifecycle of unresolved provisional occurrences. These require focused Drift/SQLite tests, Android-device experiments, privacy review, and owner approval where user-visible behavior changes.

### A10.7 Required identity/idempotency acceptance tests

These are proposed acceptance targets, not test results:

| Test | Expected result | Layer / Gate |
|---|---|---|
| Same provably identified Inbox row seen by Receiver and Backfill | One SourceOccurrence; one Candidate per stable eventLocator | Source reconciliation |
| Two distinct Inbox rows with identical HMAC inputs | One reusable MessageAnalysis may be shared; two SourceOccurrences and separate Candidates remain | Identity |
| Two separate Receiver callbacks with identical payload and no stable platform delivery ID | No unsupported exact-dedup claim; ambiguity/possible duplicate is preserved | Android / Identity |
| Source-row locator becomes available after provisional Receiver intake | Attach locator to existing immutable occurrence only if evidence uniquely proves the link | Identity |
| Two compatible claims and two indistinguishable Inbox rows | Preserve ambiguous mapping; do not arbitrarily pair or merge | Identity |
| Same Candidate is reprocessed after process death | Existing Candidate/event identity resumes; no second Candidate | Candidate lifecycle |
| Parser/template version changes | Explicit reconciliation; no silent duplicate or mutation of reviewed/confirmed Candidate | Parser / Identity |
| Candidate enters Auto Record then process crashes before financial commit | Retry resumes same frozen command snapshot and same operationId | Idempotency |
| Financial commit succeeded but worker did not observe completion | Receipt lookup returns prior committed result; no second financial mutation | Atomicity / Idempotency |
| Same operationId is retried with a different request fingerprint | Conflict; no second financial mutation | Idempotency |
| HMAC key is lost after Restore and a similar Candidate is recreated | Do not claim same source identity; possible-duplicate review; no Auto Record while uncertain | Restore / Identity |
| User deletes transaction linked to a SourceOccurrence/eventLocator | Same source/event remains suppressed across retry, Backfill and Rescan when identity evidence is available | Deletion suppression |
| Separate occurrence resembles a user-deleted event | Do not suppress it solely because fingerprint/eventSignature/financial attributes match | Deletion / Identity |


---

## A11. §10 consistency audit — consolidate identity and operation amendments

**Draft F correction:** Draft F contained two proposed amendment blocks for Rev 2.2 §10: the complete identity amendment in A10, followed by a second, partially overlapping identity amendment in A11. Keeping both would create competing instructions and risk inconsistent definitions of `SourceOccurrence`, `eventLocator`, and `operationId`.

**Consolidation rule for this draft:** A10 is the sole proposed amendment source for Rev 2.2 §§9–10. Do not apply the former duplicate A11 table or its alternate wording as a second amendment. The A10 text remains the controlling proposal for:

- The `MessageAnalysis` / `SourceOccurrence` / `Candidate` / `FinancialOperation` conceptual separation.
- The identity table, HMAC fingerprint scope, source reconciliation, and immutable occurrence identity.
- Candidate event identity and the still-proposed `(occurrenceId, eventLocator)` direction.
- Cross-message similarity versus source identity and financial operation identity.
- User-deletion suppression identity and the related acceptance tests.

**Required clarification to add to A10.4 — Review confirmation versus Auto Record preparation:**

> - The existing `CONFIRMING` state and user `Confirmation Snapshot` apply to the `REVIEW_BEFORE_SAVE` path after explicit user confirmation.
> - `AUTO_RECORD` does not require or fabricate a user confirmation and must not be represented as having passed through the Review user's `CONFIRMING` action. After every §4.6 eligibility gate passes, the system prepares the immutable financial command snapshot and stable `operationId`, durably associates them with the same Candidate/source-event, and only then begins the first financial attempt.
> - The exact persisted state name and outbox/dispatch lifecycle for an automatically prepared command remain technical design items. Do not invent a production enum or schema in this amendment. Whatever state is selected must support crash recovery, unknown-outcome locking, and replay with the same command snapshot and `operationId`.
> - For either path, an unknown execution outcome locks the command against edits or a new operation identity until reconciliation has established the prior result or a conclusively no-effect outcome.

This clarification does not authorize schema or implementation changes. The technical identity model, `eventLocator`, indexes, and recovery mechanism remain proposed/open pending Drift/SQLite and Android validation.

---

## A12. §§11.1–11.6 — align financial dispatch rules with Review, Auto Record, and owning domains

**Location:** Replace Rev 2.2 §§11.1–11.6 with the following consolidated wording. This explicitly removes the old blanket per-operation Review rule only for the narrow, owner-approved Auto Record scope, and removes the old user-confirmation wording in §11.2 where it would contradict Auto Record.

### 11.1 General dispatch rule

> Every supported financial SMS event is first represented as an event-level Draft/Candidate and validated. Detection, classification, or Draft creation does not itself make an event financially executable. `dispatchEligibility` is separate from Parser outcome and Candidate existence.
>
> - Under `REVIEW_BEFORE_SAVE`, each supported financial Candidate requires explicit user review and confirmation before dispatch.
> - Under `AUTO_RECORD`, only the initial narrowly defined deterministic, validated, posted bank-account purchase (`purchase/posted/outflow`) may dispatch without per-operation user confirmation, and only when every requirement in §4.6 is satisfied.
> - AI-dependent Candidates, possible duplicates requiring review, ambiguous/incomplete events, unresolved source/account identity, unsupported event types, and any event whose owning-domain or persistence path is not proven remain review-only or non-executable. A Review Queue entry does not imply that a financial confirmation action is available.
> - Both recording behaviors converge on the same owning-domain ingress, `FinancialOperationEngine`, stable operation identity, durable idempotency, and atomic Drift/SQLite UnitOfWork. Auto Record is not a second financial engine, direct database writer, or bypass around domain rules.
> - If the correct owning-domain operation is unavailable, the event must not be dispatched. Represent it as the applicable unsupported/non-executable outcome; do not substitute an ordinary Expense or Income operation merely to save something.

### 11.2 Expense / Income / Transfer mapping

> **Purchase / Expense**
>
> - A posted purchase made using a supported bank-account source, including a Debit instrument only when Wafferly's approved source/account mapping resolves it to the correct bank account, may map to an Expense operation when the event evidence, account identity, amount, and currency are complete and the domain rules permit it.
> - `direction = outflow` does not by itself prove `transactionType = expense`; the mapping must consider `eventKind`, `eventStatus`, source instrument, account resolution, and the owning-domain contract.
> - In `REVIEW_BEFORE_SAVE`, the user must explicitly confirm the proposed Expense and its resolved account before dispatch.
> - In `AUTO_RECORD`, this purchase may bypass per-message confirmation only if it is exactly within the initial §4.6 scope and passes every mandatory deterministic, identity, duplicate, domain, operation, and atomicity/idempotency gate. A Debit-card purchase is not automatically eligible merely because it is a debit-card transaction; the supported bank-account source and approved parser/template must be established.
> - A Credit Card purchase must never be routed through this ordinary Expense path; it follows §11.3.
>
> **Income / Incoming credit**
>
> - An incoming credit may map to Income only when the event meaning and source evidence establish that it is genuine income and the corresponding Wafferly domain operation is supported.
> - A credit direction alone does not establish Income. Refunds and reversals must follow §11.4 and must not be converted into ordinary Income merely because money was credited.
> - Income/credit events are outside the initial Auto Record scope. Use Review only where the appropriate mapping and execution path are supported; otherwise keep the event non-executable.
>
> **Transfer**
>
> - A Transfer is one supported financial operation with explicit `fromAccount` and `toAccount` semantics. It must not create an SMS-specific transfer ledger or be represented as an unrelated Expense plus Income pair.
> - If the source or destination account is missing, ambiguous, or unsupported, require clarification or keep the event non-executable; do not infer the counterparty account from direction alone.
> - Transfers are outside the initial Auto Record scope and require the supported Transfer domain path and the applicable user confirmation in Review mode.
>
> **Fees and other bank events**
>
> - Bank fees, cash deposits, and other events not included in the initial Auto Record event matrix are never eligible for initial Auto Record. They may be reviewed or mapped only where a specific supported domain operation exists. Do not force them into Purchase/Expense, Income, or Transfer based only on debit/credit direction.

### 11.3 Credit Cards — mandatory Generic Debt Core path

> - SMS V1 may detect and classify a Credit Card event and create a Draft/Candidate for review where the relevant event is supported. Credit Card purchases are outside the initial Auto Record scope.
> - A debt-affecting Credit Card command must not dispatch through ordinary `ExpenseOperation` or an isolated/parallel Credit Card debt engine.
> - Once the relevant path is implemented, every debt-affecting Credit Card command must enter through the shared Generic Debt Core ingress and the registered `CreditCardDebtAdapter`. The adapter delegates to the applicable existing Credit Card specialist operation (for example, charge/payment and other explicitly supported card-specific operations), preserving card-specific lifecycle and guards such as credit limit, statement cycle, due date, charge/payment semantics, financing conversion, and refund/correction handling.
> - Generic Debt Core owns shared command identity, Book/source/idempotency context, common validation/orchestration, and adapter routing; it does not replace or duplicate Credit Card product policies.
> - `FinancialOperationEngine` remains the sole writer of authoritative financial reality. Accounts and the existing Transactions/Journal/Ledger chain remain the financial truth. No duplicate card liability balance, Generic Debt balance, shadow account, or parallel card ledger may be introduced.
> - No normal application caller may bypass the shared Generic Debt ingress for debt-affecting Credit Card actions once the adapter path is delivered.
> - The intended route is:
>
> ```text
> SMS Credit Card Event
>  -> Parser / AI Draft
>  -> Review + explicit confirmation
>  -> Generic Debt Core shared ingress
>  -> CreditCardDebtAdapter
>  -> existing Credit Card specialist operation + card-specific guards
>  -> FinancialOperationEngine
>  -> atomic Drift/SQLite persistence + durable receipt
> ```
>
> - The diagram is a target boundary, not evidence of implementation. Do not claim Credit Card dispatch is supported until the shared ingress, adapter, specialist operation, financial execution, atomicity, and idempotency are proven together. Until then, a detected event may be review/detected-only as supported; it must not expose a misleading financial-confirm action.

### 11.4 Refund and Reversal

> - `refund` and `reversal` are distinct event meanings and may be detected/classified for review. A `reversal` is not merely `eventStatus = reversed`; it is an event kind and may carry a reference hint to a prior event.
> - A refund is not ordinary Income merely because its direction is credit. A reversal/refund must not automatically delete, reverse, or mutate an original Wafferly transaction based only on matching merchant, amount, date, fingerprint, or `eventSignature`.
> - A `relatedEventHint` is evidence for investigation/reconciliation, not proof that the referenced financial operation is the correct target. Any link to an original transaction must be established through a supported, explicit reference/domain rule.
> - Financial dispatch is blocked until the appropriate Refund/Correction operation is supported by the owning domain, planner/engine, integrity checks, Drift/SQLite atomicity, and durable idempotency.
> - Where the original operation belongs to the Credit Card domain, the refund/correction must preserve the mandatory Generic Debt Core ingress and Credit Card specialist adapter/policy path; it must not bypass the shared debt boundary.
> - If no supported operation exists, use `UNSUPPORTED_FINANCIAL_ACTION` or the approved equivalent and do not expose a financial-confirm action. Refunds and reversals are outside initial Auto Record scope.

### 11.5 ATM Withdrawal

> - An ATM withdrawal must not be presumed to be an Expense. Depending on product setup and user intent, it may represent movement from a bank account into a Cash Wallet or another supported cash account.
> - In the initial scope, ATM events may be detected and presented for review only where the event and source data are supported. Do not execute an automatic mapping to Expense or Transfer.
> - A future user-selected Cash Transfer or Expense mapping requires an explicit supported domain operation, clear source/destination or expense semantics, and its own product decision/readiness gate. ATM events are outside initial Auto Record scope.

### 11.6 Pending / Failed / Declined

> - `PENDING` does not represent a completed posted movement and must not create a final financial mutation.
> - `FAILED`, `DECLINED`, or a clear “not debited/not completed” event must not create a posted Expense, Income, or Transfer.
> - Do not promote a Pending event to Posted solely because a later message looks similar. Pending-to-Posted reconciliation is outside V1 unless separately designed and approved with reliable source/event identity and idempotent domain semantics.
> - These events are never eligible for Auto Record as completed posted movements. Preserve the existing Negative Event guards; AI may not override them.

**A12 scope and implementation status:** These clauses specify intended product/domain boundaries. They do not assert that Expense, Income, Transfer, Credit Card, Refund/Correction, or ATM operations are currently implemented or enabled for SMS. Each event type remains gated by its own domain-path and persistence evidence.

---

## A13. §12.4 AI invocation policy — add explicit Auto Record exclusion

**Location:** Append to current §12.4.

**PROPOSED TEXT:**

> - AI remains part of V1 understanding after Drift/AI Readiness, within the existing eligibility rules.
> - Any Candidate for which AI was required to interpret, supply, repair, or resolve financially material data is `REVIEW_BEFORE_SAVE` only in V1, even when the user's recording behavior is `AUTO_RECORD`.
> - AI confidence score does not alter this rule and cannot promote a Candidate to Auto Record.
> - An AI proposal may be associated with a reusable content-level analysis, while each distinct SourceOccurrence retains its own Candidate. Reusing an AI analysis result must not merge separate source occurrences or Candidates.
> - AI has no direct financial write authority. An AI-dependent Candidate can proceed only through explicit user review/confirmation and the same owning-domain/`FinancialOperationEngine` controls. The no-per-message-confirmation exception applies only to the separately approved deterministic Auto Record scope; it never applies to an AI-dependent Candidate.

---

## A14. Add §4.6/§14 notification contract and lock-screen privacy

The notification timing is specified in §4.6. Add the privacy behavior to §14.1 or create a new §14.5.

**PROPOSED TEXT — new §14.5 “Automatic-record notification privacy”:**

> ### 14.5 Automatic-record notification privacy
>
> - A success notification is emitted only after the financial mutation and required durable idempotency receipt/result have committed successfully.
> - The notification must clearly state that the operation was recorded automatically and provide a route to open the transaction/details inside Wafferly.
> - Lock-screen notification text must be generic only, for example: “تم تسجيل عملية مالية تلقائياً في Wafferly.”
> - The lock screen must not expose amount, currency, merchant, account/card identity, or other sensitive transaction details. Details are shown only inside Wafferly after the user opens the app and passes applicable access controls.
> - Failed, rejected, or unknown execution outcomes must not generate a success notification.
> - **OWNER-APPROVED — 2026-12-07: Notification Outbox and financial isolation.** A durable notification intent is recorded in a Notification Outbox in the same atomic local UnitOfWork as the successful financial mutation and required durable idempotency receipt/result. The OS notification is attempted only after that commit. The notification component has no financial write authority and must never invoke or replay `FinancialOperationEngine` as part of notification delivery or recovery.
> - **OWNER-APPROVED — 2026-12-07: Permission/channel denial and in-app fallback.** Denied `POST_NOTIFICATIONS` permission or a disabled SMS Auto Recording channel does not block, roll back, or delay the financial commit. The committed transaction remains visible in the ordinary Wafferly transaction history/details with its SMS provenance. No backlog of old OS notifications is replayed merely because permission/channel access is later enabled; only future eligible events may produce notifications.
> - **OWNER-APPROVED — 2026-12-07: Attempt and deduplication semantics.** Each committed notification intent has a stable notification identity tied to the financial operation identity. Before the single controlled OS-post attempt, the system durably marks the attempt as started. If a crash occurs after that mark, the system does not blindly retry the external notification; the user may miss that external notice, but the committed financial transaction remains authoritative and visible in-app. Recovery must not create a second financial mutation or post a duplicate notification. The system must not label an attempt as `DELIVERED` or `SEEN` without evidence; `POST_ATTEMPTED` is the maximum supported claim.
> - **OWNER-APPROVED — 2026-12-07: Control interaction.** `DISABLED` suppresses pending notification attempts that have not started. `AUTO_RECORD OFF` alone does not cancel a notification for a financial command already dispatched and subsequently committed successfully. Notification state is separate from financial operation state.
> - **OWNER-APPROVED — 2026-12-07: Content, navigation, and channel.** Notification text remains generic; opening it resolves the current transaction state inside Wafferly only after normal app access controls. A dedicated `SMS Auto Recording` notification channel is quiet by default (no sound/vibration by default), can be disabled independently, and may group multiple notices. It must not carry financial details in lock-screen text, notification payloads, or unauthenticated deep-link parameters.
> - Exact Notification Outbox schema, worker coordination, atomicity implementation, Android channel configuration, OS-post behavior, grouping, deep-link/authentication implementation, and target-device validation remain `PROPOSED DESIGN` / `NOT VERIFIED` until evidenced.

---

## A15. §9.4 Pause and Delete — replace the deletion paragraph

**Location:** Rev 2.2 §9.4, especially the paragraph describing `Delete SMS Data` and tombstones.

**PROPOSED TEXT — replacement for §9.4:**

> ### 9.4 Pause, transaction deletion, and Delete SMS Data
>
> Turning `LIVE_SMS_RECEPTION` OFF stops future Live Receiver intake; it does not, by itself, delete existing SMS-derived review data or confirmed financial transactions. **OWNER-APPROVED — 2026-12-07:** a separately initiated Backfill may run while Live Reception is OFF when an active Processing Mode is selected and `READ_SMS` is granted. Backfill still requires an explicit user Start, and turning Live OFF does not start it. The separate `DISABLED` Master OFF rule blocks both Live Reception and Backfill.
>
> **Editing an SMS-originated financial transaction and later Rescan**
>
> - The financial transaction is edited using the ordinary Wafferly transaction lifecycle and owning-domain/`FinancialOperationEngine` rules. SMS provenance does not make the transaction immutable or exempt from ordinary edit behavior.
>
> **Deleting an SMS-originated financial transaction**
>
> - The financial transaction is deleted using the ordinary Wafferly transaction lifecycle and owning-domain/`FinancialOperationEngine` rules. No SMS-only financial deletion mechanism is introduced. SMS provenance does not make the transaction immutable or exempt from ordinary edit/delete behavior.
> - **OWNER-APPROVED — 2026-12-07, non-destructive Rescan after user edit:** When Rescan encounters the same source event already linked to a transaction that the user has edited, it must not silently overwrite any current user values and must not create a second financial transaction for that same linked event. If the newly parsed source data differs from the current transaction, route the discrepancy to explicit user review and leave the current transaction unchanged until the user makes an explicit reconciliation choice. If there is no material discrepancy, Rescan is a no-op for the financial record.
> - Any user-approved application of source-derived changes must use the ordinary owning-domain transaction-edit path and `FinancialOperationEngine` where financial effects require it. Rescan/Parser/AI must not write financial effects directly, and an old review result must not overwrite a transaction that the user edited again after that result was created. Revalidate the current transaction state at confirmation time.
> - Rescan must not bypass the existing suppression disposition for an exact user-deleted source occurrence/event. Uncertain source identity must not be treated as proof that a new transaction is permitted or that a legitimate separate occurrence is a duplicate; fail closed to review and do not Auto Record while identity is uncertain.
> - Similarity of amount, merchant, date, currency, or event signature alone is not proof of identical source occurrence/event. A genuinely separate source occurrence remains independently processable, and a deliberate user-created manual transaction must not be blocked solely because its financial attributes resemble a deleted or existing SMS-originated transaction.
> - The exact Review UI, field-level diff/selection UX, edit-revision tracking, schema, concurrency protocol, and recovery implementation remain technical/design items and are not approved by this product decision.
> - When the user deletes an SMS-originated transaction, Wafferly records a minimal source/event suppression disposition sufficient to prevent the same source occurrence/event from recreating the transaction through normal reprocessing, restart, Receiver/Backfill reconciliation, or user-initiated Rescan. `(SourceOccurrence, eventLocator)` is the current proposed technical representation only; the final approved event identity must preserve the same behavior without assuming that this proposed key/schema is already approved.
> - The suppression disposition is not a financial record, not a second ledger, and not a hidden copy of the deleted transaction.
> - Retain only minimum non-body metadata required to recognize the same source occurrence/event and protect financial/idempotency integrity. It must not contain Raw SMS body, full sender text, Masked Excerpt, unrelated message content, or a hidden copy of deleted financial fields.
> - Preserve the required source/fingerprint version reference only where the selected identity design depends on it. If an active suppression marker can only be resolved by recomputing a fingerprint under a specific HMAC key version, that key/version material must remain available for as long as the marker depends on it. If stable `SourceOccurrence` evidence makes the HMAC key unnecessary, do not retain the key merely by assumption. The key-retention design remains OPEN and must not weaken the approved no-recreation behavior.
> - The preferred design is to commit the financial deletion outcome and suppression disposition atomically through the owning-domain/UnitOfWork boundary. If this is not possible, a separately specified recoverable protocol must prove there is no crash/race window in which the same event can be silently recreated.
> - A separate occurrence must remain independently processable even if its content, amount, merchant, or event signature resembles the deleted event. A user-created new transaction is a separate action and must not be blocked merely because it resembles the deleted SMS-originated transaction. When source identity is uncertain after Restore/key loss, do not auto-suppress a legitimate occurrence and do not Auto Record while the duplicate/identity result is uncertain.
>
> **Retention of the deletion-suppression disposition**
>
> - Do not apply an arbitrary fixed TTL when expiry could permit the same user-deleted source/event to be recreated.
> - Retain only the minimum evidence for as long as its source/event suppression and financial-integrity purposes remain applicable across supported replay/recovery paths.
> - Remove it only under an explicit documented lifecycle rule proving that deletion cannot cause recreation through supported restart, Receiver, Backfill, Rescan, Restore, and recovery flows, and that required receipts/audit integrity remain preserved.
> - This retention rule applies only to the minimum user-deletion suppression evidence. It does not establish indefinite retention for all SMS metadata, Candidates, MessageAnalysis, Masked Excerpts, or CandidateCorrectionAudit.
>
> **Delete SMS Data**
>
> - `Delete SMS Data` is separate from turning the feature off and separate from deleting an individual financial transaction.
> - It may delete eligible SMS-derived nonfinancial data (such as pending Candidates, MessageAnalysis data no longer needed, Masked Excerpts, CandidateCorrectionAudit under its consent/deletion rules, checkpoints, and custom vocabulary) according to the approved lifecycle policy.
> - It must preserve confirmed financial transactions, required financial receipts/audit records, and any minimum deletion-suppression disposition whose removal could allow the same deleted source/event to be recreated.
> - Its confirmation/disclosure must say clearly that minimum suppression/financial-integrity metadata may remain for this purpose. Do not promise that all SMS-related technical metadata or required financial receipts are erased when this exception applies.
>
> The exact suppression table, fields, cryptographic references, atomic co-commit mechanism, and retention cleanup proof remain technical design/validation items; this section approves the required behavior, not a schema.

---

## A16. §14.4 Retention and deletion — append a specific exception

**Location:** Append to current §14.4 after existing retention bullets.

**PROPOSED TEXT:**

> - **User-deletion suppression evidence:** the minimum non-body metadata needed to prevent recreation of a user-deleted SMS source/event has no arbitrary fixed expiry while that purpose remains applicable. It may be removed only under a documented lifecycle rule proving no supported replay/recovery path can recreate the event and required financial integrity is preserved.
> - This no-arbitrary-expiry rule does not apply to all SMS metadata. Retention for ordinary Candidate/MessageAnalysis metadata, Masked Excerpt, CandidateCorrectionAudit, checkpoints, and other artifacts remains separately defined and must not be inferred from the deletion-suppression decision.
> - `Delete SMS Data` must disclose the limited retention exception for the minimum suppression/financial-integrity metadata when needed.

---

## A17. §15.2 Test matrix — add acceptance cases

**Location:** Append the following rows to current §15.2. These are acceptance targets, not test results.

| Test | Expected result | Layer / Gate |
|---|---|---|
| Active Processing Mode + Live Reception ON; `RECEIVE_SMS` granted; app UI closed; Backfill not selected | New SMS reaches the Live Receiver intake path; no `READ_SMS` dependency is imposed | Android / Intake |
| Live Reception ON; `READ_SMS` denied; `RECEIVE_SMS` granted | Live Reception remains available; no historical Inbox query is attempted | Permissions |
| Backfill declined | Live Reception remains usable and is not disabled | Permissions / UX |
| Active Processing Mode + Backfill explicitly started with `READ_SMS` granted while Live Reception OFF | **OWNER-APPROVED behavior:** Backfill can process historical Inbox rows under the active Processing Mode; Live Reception remains OFF and no Receiver intake occurs; initial Auto Record eligibility is not met | Product / Permissions / Financial |
| Backfill explicitly started with `READ_SMS` while Live Reception is ON and global recording behavior is `AUTO_RECORD` | **OWNER-APPROVED:** all Backfill-originated Candidates remain Review-only and require explicit user review/confirmation; no automatic financial dispatch | Product / Financial |
| Live Reception OFF | Receiver is disabled; no new Live intake occurs; previously persisted Candidates are not silently deleted | Android / Lifecycle |
| User selects Review Before Save | No financial effect before explicit per-operation confirmation | Financial |
| User leaves Auto Record unselected | Effective recording behavior is `REVIEW_BEFORE_SAVE` | UX / Consent |
| User explicitly selects Auto Record | Separate disclosure/consent is captured; Live Reception alone never enables it | UX / Consent |
| User switches `AUTO_RECORD` OFF while a Candidate is queued but not yet submitted to the owning-domain financial dispatch boundary | Candidate remains/returns to Review Queue; no new automatic command begins | Product / Consent / Dispatch Gate |
| User switches `AUTO_RECORD` OFF after a command has already been submitted to financial execution | Existing command is reconciled using the same frozen snapshot, `operationId`, and request fingerprint; no new identity is created | Idempotency / Recovery |
| User switches `AUTO_RECORD` OFF while command outcome is unknown | Candidate/command remains locked for reconciliation; no success claim or second command | Financial / Unknown Outcome |
| User switches `AUTO_RECORD` back ON | Previously queued Review Candidates are not retroactively auto-recorded; only newly eligible Live-originated Candidates may use Auto Record | Product / Consent |
| User switches `AUTO_RECORD` OFF | Live Reception and the selected SMS Processing Mode continue unchanged | Control Separation |
| Deterministic approved posted bank-account purchase; all gates pass | May auto-record only when Auto Record is enabled | Financial / Drift |
| AI supplies/repairs amount, currency, account, status, event kind, or other material field | Candidate remains review-only; no Auto Record | AI / Financial Safety |
| Pending/failed/declined/refund/reversal/fee/ATM/transfer/income/Credit Card event | Outside initial Auto Record; supported cases go to review/unsupported path | Domain |
| Possible duplicate or ambiguous source/account/amount | No Auto Record; route to duplicate review/clarification | Identity / Financial Safety |
| Mutation + durable receipt commit | Send success notification; provide in-app transaction route | Financial / Notification |
| Failure or unknown outcome | No success notification; reconcile using the same operation identity | Financial / Idempotency |
| Notification visible on lock screen | Generic wording only; no amount/merchant/currency/account/card data | Privacy / UX |
| User opens auto-recorded transaction | Normal Wafferly transaction behavior; SMS provenance shown without Raw SMS body | UX / Financial |
| Backfill creates a supported Candidate while Live Reception is OFF | Candidate remains in Review Queue and requires explicit user confirmation; no Auto Record | Backfill / Financial |
| Backfill creates a supported Candidate while Live Reception is ON and global `AUTO_RECORD` is enabled | Candidate remains Review-only; Live Reception/global setting do not promote it | Backfill / Auto Record |
| Backfill-originated Candidate is later observed by Live Receiver with proven same source identity | One Candidate/source-event identity remains; no duplicate Candidate and no retroactive Auto Record promotion | Source reconciliation / Identity |
| Backfill-originated Candidate and Receiver claim cannot be linked with reliable evidence | Preserve ambiguity; Candidate stays Review-only and no Auto Record occurs | Identity / Safety |
| A Live Receiver-originated Candidate is proven to be the same Inbox row later read by Backfill | Reconcile to one occurrence/Candidate; preserve established Live-origin provenance only where proven, with no duplicate Candidate | Identity / Source reconciliation |
| User edits auto-recorded transaction | Normal Wafferly edit rules apply; a later Rescan must preserve the edit and route any material difference to explicit review | Financial / Rescan |
| User deletes auto-recorded transaction | Normal Wafferly delete rules apply; same SourceOccurrence/event must not be recreated while identity evidence is available | Financial / Deletion |
| Same occurrence/event is reprocessed after user deletion | No new Candidate or financial transaction for that same event | Deletion / Intake |
| Separate occurrence resembles the deleted occurrence | It is not silently merged or suppressed | Identity |
| Delete SMS Data while suppression evidence is required | Eligible nonfinancial SMS data is deleted; minimum suppression evidence/required receipts remain and disclosure explains this | Privacy / Data Lifecycle |
| HMAC key/source locator lost after Restore | No exact identity claim from similarity; possible duplicate surfaced; Auto Record blocked while uncertain | Restore / Identity |
| Receiver occurrence later matches exactly one provable Backfill row | Attach the row locator to the same immutable SourceOccurrence; do not create a second occurrence | Intake / Identity |
| Multiple indistinguishable Receiver claims/Inbox rows | Preserve ambiguity; do not arbitrarily pair or silently merge | Intake / Identity |
| Two distinct Inbox rows share identical fingerprint material | Reusable analysis may be shared; retain two SourceOccurrences and distinct Candidates | Identity |
| Multiple events in one SMS | Separate stable event locators/Candidates; event order alone is not identity | Parser / Identity |
| Concurrent transaction deletion and Rescan/Backfill/Receiver processing | No crash/race window permits silent recreation of the deleted event | Financial / Concurrency |
| Process death between Receiver delivery and durable handoff | Behavior is explicitly measured; no claim of lossless recovery without evidence | Android / Recovery |
| Process death after Wafferly intake row commits but before WorkManager enqueue | A recovery sweep finds the committed, unscheduled intake row and schedules it without creating new source/event identity | Android / Drift / Recovery |
| Process death after Worker enqueue but before completion | Work resumes/retries from the durable body-free intake state; operation and Candidate identities remain stable | Android / WorkManager / Idempotency |
| WorkManager WorkRequest/InputData inspection | Contains only opaque local IDs and approved non-body metadata; never Raw SMS body or PDU bytes | Privacy / Background |
| Live Receiver gets `NO_MATCH` / `NO_ROUTE`, `READ_SMS` unavailable, and no raw-body persistence permitted | No later AI call is promised; apply the separately defined source-unavailable/manual/unsupported outcome | AI / Privacy / OPEN |
| Receiver processing exceeds the bounded `onReceive()` / `goAsync()` budget | No long task is kept inside the broadcast; the durable handoff/recovery contract is exercised and no ANR is accepted | Android / Background |
| WorkManager work is delayed, constrained, preempted, or stopped | Processing state remains recoverable; no fixed execution-time SLA is assumed | Android / Background |
| SMS contains an SMS Retriever hash | Do not assume Wafferly receives that broadcast; behavior matches Android's documented hash-restricted delivery | Android / Coverage |
| Receiver component is disabled through PackageManager while Live Reception is OFF (or under the proposed `DISABLED` master gate, if owner-approved) | Receiver does not receive normal SMS broadcasts; stored component state is inspected and reconciled with the accepted setting | Android / Component lifecycle |
| App process/device restarts after component state change | Effective Receiver state matches the accepted persisted setting; no assumption is made about manifest defaults overriding explicit PackageManager state | Android / Recovery |
| App update/restore after Receiver component state change | Component state and permission combination are re-read; Receiver is not enabled contrary to user setting | Android / Upgrade / Restore |
| User switches AUTO_RECORD OFF before a queued Candidate reaches financial dispatch | No new automatic financial command begins; Candidate follows the separately approved Review/paused rule | Product / Consent / OPEN |
| User switches AUTO_RECORD OFF while a command is already dispatching or its outcome is unknown | Reconcile the existing command with the same snapshot and operationId; never create a second command; exact cancellation/finish UX follows the approved transition rule | Product / Idempotency / OPEN |
| User switches back to AUTO_RECORD ON | Previously queued Review Candidates are not retroactively auto-recorded unless a separate explicit rule authorizes that behavior | Product / Consent |
| Notification permission is denied or SMS Auto Recording channel is disabled | Financial result remains committed and visible in-app; no OS notification; no historical replay when permission/channel is later enabled | UX / Notification |
| Crash after financial commit but before OS-post attempt is durably marked | Recover the committed Notification Outbox intent and make at most one controlled OS-post attempt; never replay finance | Notification / Idempotency |
| Crash after `POST_ATTEMPTED` is durably recorded | Do not blindly retry OS notification; transaction remains visible in-app; external notice may be missed | Notification / Recovery |
| Worker retries or receives duplicate work for the same notification identity | Stable notification identity and durable attempt state prevent duplicate OS-post attempts; no financial operation is replayed | Notification / Idempotency |
| `DISABLED` before a pending notification attempt starts | Suppress the pending OS notification; retain committed financial transaction and notification audit state | Control Separation / Notification |
| `AUTO_RECORD OFF` after financial command dispatch, followed by successful commit | Do not cancel the success notice solely due to Auto Record OFF; respect `DISABLED` and notification permission/channel state | Control Separation / Notification |
| Two distinct occurrences share a reusable MessageAnalysis/AI interpretation | Separate SourceOccurrences and Candidates remain separate; source/account-specific fields are revalidated per occurrence; AI-dependent Candidates remain Review-only | Identity / AI |
| User manually creates a new transaction resembling a previously deleted SMS transaction | The deliberate new user action is not blocked by SMS source/event suppression | Deletion / Financial UX |
| User edits an SMS-originated transaction then initiates Rescan | No silent overwrite and no second transaction for the same linked event; any material parse difference goes to explicit review and the current record remains unchanged pending user choice | Financial / Rescan |

---

## A18. §16 Execution Roadmap — update Phase D, F, and G

**PROPOSED TEXT — add to Phase D1:**

> - Separate `LIVE_SMS_RECEPTION` enablement and `HISTORICAL_BACKFILL` start/permission flows. Verify `RECEIVE_SMS`-only operation independently from `READ_SMS` Backfill.
> - Add Receiver-only intake and provisional source-occurrence reconciliation tests; Backfill acceptance must not be a prerequisite to Live Reception.
> - Add a body-free durable intake/outbox handoff and WorkManager reconciliation proof, including the crash gap between Drift commit and WorkManager enqueue. Do not place Raw SMS/PDUs in WorkRequest data.
> - Resolve the no-Raw-SMS persistence consequence for Receiver-only `NO_MATCH` / `NO_ROUTE` messages before promising deferred AI fallback.
> - Add the recording behavior setting independently from Detection Mode. Review Before Save remains default; Auto Record must remain unavailable until its complete financial readiness gate is met.

**PROPOSED TEXT — add to Phase F:**

> - Initial Auto Record remains limited to approved deterministic posted bank-account purchases (`purchase/posted/outflow`).
> - Enable it only after the exact Parser/Template version, source/account selection, domain ingress, operation identity, durable idempotency receipt, atomic Drift/SQLite UnitOfWork, unknown-outcome recovery, deletion suppression, and duplicate safeguards are proven together for this event type.
> - AI-derived Candidates remain review-only. Auto Record availability is an independent gate from AI availability and from general SMS detection.
> - Enforce the owner-approved V1 rule that Backfill-originated Candidates are always Review-only, including when Live Reception is ON and global `AUTO_RECORD` is enabled; test Receiver/Backfill convergence without duplicate Candidates or retroactive promotion.
> - Prove the setting-transition behavior when the user turns Auto Record OFF while Candidates are queued or a command is already in flight.

**PROPOSED TEXT — add to Phase G:**

> - Pilot must explicitly measure false-positive/false-auto-record outcomes for the narrow Auto Record scope, and verify user notification timing/privacy, normal edit/delete behavior, and no-recreation after deletion.
> - Pilot must verify Live Reception with Backfill declined and permission combinations independently; it must not require continuous app UI/process presence as an assumption.
> - Pilot must test Receiver component enable/disable persistence across process restart, reboot, app update and Restore; test SMS Retriever-hash restrictions; and verify denied/disabled notification behavior.

---

## A19. §17 Open Decisions — update list without closing unrelated items

**PROPOSED TEXT — add or amend entries:**

1. Backfill range/window, paging size, late-row overlap strategy, and exact Rescan scope/bounds remain OPEN. The product rule for Rescan after a user edit is CLOSED / OWNER-APPROVED (2026-12-07): no silent overwrite, conflict to explicit review, no second transaction for the same linked event, and explicit user reconciliation through the ordinary domain path.
2. **Backfill while Live Reception is OFF — CLOSED / OWNER-APPROVED (2026-12-07):** Backfill may run while Live Reception remains OFF when an active Processing Mode is selected, the user explicitly starts Backfill, and `READ_SMS` is granted. `DISABLED` still blocks both capabilities. All Backfill-originated Candidates remain Review-only throughout V1, including while Live Reception is ON (see item 13).
3. Pending/in-flight behavior when switching `AUTO_RECORD` OFF/ON — CLOSED / OWNER-APPROVED (2026-12-07): no new automatic dispatch starts after OFF takes effect; not-yet-dispatched Candidates remain/return to Review Queue; already-dispatched/unknown commands reconcile with the same frozen snapshot and identity; no data or transactions are deleted; re-enabling does not retroactively promote old Review Candidates. Switching this recording setting does not itself disable Live Reception or SMS processing. Exact synchronization/dispatch-gate implementation remains technical validation.
4. Define Receiver-only Candidate creation, provisional state, AI eligibility, source-link timeout, and what must be true before a Receiver-only Candidate can enter financial dispatch. Live Reception itself is approved; the exact lifecycle is not.
5. Define the mechanism that allows process-death recovery without persisting Raw SMS body, and prove it for `RECEIVE_SMS`-only operation. Include the Drift-commit/WorkManager-enqueue crash gap and recovery sweep.
6. Decide how Live Receiver-only `NO_MATCH` / `NO_ROUTE` messages are handled when no authorized Inbox source-read path exists and Raw SMS persistence remains prohibited.
7. Approve exact `MessageAnalysis`/`SourceOccurrence`/`Candidate` schema only after stable event-locator, source-correlation, SQLite/Drift index, concurrency, and migration tests.
8. Define source suppression marker fields, transaction-deletion co-commit or recoverable protocol, key/version retention, and proof-based cleanup rule. The no-arbitrary-expiry principle for minimum suppression evidence is owner-approved; the schema is not.
9. Other retention periods remain OPEN for ordinary Candidate/MessageAnalysis, Masked Excerpt, CandidateCorrectionAudit, checkpoints, and audit records.
10. Notification channel/importance, Android-specific permission/channel behavior, grouping presentation, deep-link/authentication behavior and app navigation remain UX/platform implementation and device-validation details; the product fallback and no-blind-retry semantics are owner-approved.
11. Google Play declaration eligibility/approval and actual platform permissions remain subject to current review; no approval is assumed.
12. HMAC key rotation, canonicalization vectors, AI provider, AI retry/timeout, custom vocabulary limits, and future event-type expansion remain OPEN as previously stated.
13. **Backfill-originated Auto Record — CLOSED / OWNER-APPROVED (2026-12-07):** all Backfill-originated Candidates remain Review-only in V1 regardless of Live Reception state or global `AUTO_RECORD`. The exact source-origin/persistence/reconciliation implementation remains a technical validation item, not an open product-policy decision.
14. **Auto Record setting transitions — CLOSED / OWNER-APPROVED (2026-12-07):** the OFF/ON behavior is recorded in A9 and the new owner decision record. The exact serialization/locking mechanism that closes the race between setting OFF and dispatch start remains a technical implementation/validation item.
15. **Rescan after user edit — CLOSED / OWNER-APPROVED (2026-12-07):** Rescan must not silently overwrite user-edited values or create a second transaction for the same already-linked source event. If freshly parsed data conflicts with the edited transaction, route it to explicit user review and preserve the current transaction until the user chooses a reconciliation action. Any accepted changes use the normal owning-domain transaction-edit path and `FinancialOperationEngine`; the same deleted source occurrence/event remains suppressed; similarity alone is not source identity and must not block distinct occurrences or deliberate manual transactions. Exact review UI, field-level reconciliation, schema, concurrency, and recovery mechanics remain design/technical validation items.
16. **Notification delivery failure/replay — CLOSED / OWNER-APPROVED (2026-12-07):** the Notification Outbox, in-app fallback, no historical replay after permission is granted, stable notification identity, one controlled OS-post attempt, no blind retry after `POST_ATTEMPTED`, no financial replay, and `DISABLED` suppression behavior are owner-approved. Exact Outbox schema, atomic co-commit, worker coordination, Android channel/permission behavior, and device tests remain technical validation items.
17. **Receiver component state:** define the exact persistence/reconciliation behavior of PackageManager component enablement across app update, restart, reboot, Restore, permission revocation and user force-stop. Android API support does not prove the Wafferly lifecycle implementation.

---

## A20. §18 Do Not Implement Yet — append readiness restrictions

**PROPOSED TEXT — append:**

> - Do not implement Auto Record as a general “save all detected messages” path. It is restricted to the narrow eligibility matrix in §4.6.
> - Do not enable Auto Record before the exact initial bank-account purchase path has proven domain ingress, `FinancialOperationEngine`, stable operation identity, durable receipt, atomicity, unknown-outcome recovery, source/duplicate safety, and no-recreation after deletion.
> - Do not make AI-dependent Candidates eligible for Auto Record in SMS V1.
> - Do not make historical Backfill a prerequisite for Live Reception or require `READ_SMS` merely to enable Live Reception.
> - Do not persist Raw SMS body as a background retry queue. Any alternative durability mechanism requires explicit privacy and Android lifecycle review.
> - Do not automatically expire the minimum user-deletion suppression evidence while that could permit source/event recreation.
> - Do not adopt the proposed three-level schema or partial unique indexes as approved migrations until the focused Drift/SQLite spike and acceptance tests pass.
> - Do not Auto Record any Backfill-originated Candidate in V1, regardless of Live Reception state or global `AUTO_RECORD`; explicit review/confirmation is required.
> - Do not let a queued Candidate newly enter automatic financial dispatch after Auto Record has been turned OFF; already-started/unknown operations must be reconciled without changing their operation identity.
> - Enforce the OWNER-APPROVED OFF transition atomically at the final dispatch boundary: Candidates not yet submitted to financial execution remain Review-only; commands already submitted reconcile with the same snapshot and operationId; re-enabling does not retroactively auto-record old Review Candidates; Live Reception remains independent.
> - Do not claim notification delivery when Android notification permission/channel is denied or disabled; financial success and notification delivery are separate outcomes.
> - Do not let Rescan silently replace a user-edited SMS-originated transaction, even when a newer Parser/Template version produces different values. Route a conflict to explicit review and preserve the current transaction until the user chooses a reconciliation action.
> - Do not create a second financial transaction for a source event already linked to an existing transaction; an explicit Rescan is not a new financial event.
> - Do not apply a stale Rescan review result over a transaction that has since been edited again; revalidate the current record at confirmation time.
> - Do not treat amount/merchant/date/event-signature similarity as proof of same source identity, and do not block a deliberate manual transaction solely on that basis.
> - Do not bypass owning-domain validation or `FinancialOperationEngine` when the user explicitly accepts proposed Rescan changes.

---

## A21. §21 Final summary — replace the final paragraph

**PROPOSED TEXT — replace current §21 paragraph with:**

> **Wafferly V1 تفصل بين وضع معالجة SMS، واستقبال الرسائل الجديدة Live SMS Reception، وسلوك التسجيل، وBackfill التاريخي الاختياري.** يظل `DISABLED` هو الوضع الافتراضي لمعالجة SMS، ويظل `REVIEW_BEFORE_SAVE` هو سلوك التسجيل الافتراضي. المالك أكد أن Live Reception وBackfill قدرتان منفصلتان وأن رفض Backfill لا يعطل Live Reception، واعتمد `DISABLED` كـMaster OFF يمنع القدرتين. واعتمد المالك تشغيل Backfill بينما Live Reception متوقف بشرط وجود Processing Mode نشط، وبدء المستخدم له صراحةً، ومنح `READ_SMS`؛ ولا يؤدي ذلك إلى تشغيل Live Reception، وتظل كل Backfill-originated Candidates للمراجعة فقط طوال V1. عند تفعيل Live Reception، يمكن لـAndroid Receiver استقبال الرسائل الجديدة عبر `SMS_RECEIVED_ACTION` مع `RECEIVE_SMS` دون اشتراط فتح واجهة التطبيق أو قبول Backfill، مع مراعاة استثناءات Android مثل رسائل SMS Retriever hash وقيود الأجهزة والنظام؛ ولا يعني ذلك تشغيل Flutter process بصورة مستمرة أو ضمان التسليم في كل الظروف.
>
> يدعم SMS V1 `REVIEW_BEFORE_SAVE` و`AUTO_RECORD` كخيارين منفصلين. Auto Record يتطلب اختيارًا وموافقة منفصلين، ولا يفعّله Live Reception أو Detection Mode. نطاق Auto Record الأولي محدود بمشتريات الحساب البنكي المكتملة (`purchase/posted/outflow`) المستخرجة من Parser/Template حتمي ومعتمد، وبعد اجتياز كل بوابات السلامة والدومين وDrift/SQLite Atomicity وDurable Idempotency. أي Candidate اعتمد على AI في حقل مالي جوهري، أو كان ملتبسًا/ناقصًا/مكررًا/غير مدعوم، يظل للمراجعة أو غير قابل للتنفيذ.
> عندما يوقف المستخدم `AUTO_RECORD`، يمنع الإيقاف بدء أي تنفيذ تلقائي جديد؛ وتعود Candidates التي لم تبدأ التنفيذ المالي إلى Review Queue، بينما تُصالح العمليات التي سبق إرسالها أو أصبحت مجهولة بنفس الـsnapshot و`operationId`. إعادة التفعيل لا تسجل Candidates القديمة تلقائيًا، ولا يؤثر مفتاح التسجيل على استمرار Live Reception.
>
> بعد نجاح التسجيل التلقائي وإتمام Commit الحركة المالية وإيصال idempotency، يرسل Wafferly إشعارًا يؤكد أن العملية سُجلت تلقائيًا؛ ويظل محتوى شاشة القفل عامًا دون مبلغ أو تاجر أو حساب/بطاقة. المعاملة الناتجة معاملة Wafferly عادية قابلة للتعديل والحذف بالقواعد المعتادة. عند إعادة فحص واقعة مصدر مرتبطة بمعاملة عدّلها المستخدم، لا يستبدل Rescan قيم المستخدم ولا ينشئ معاملة ثانية لنفس الواقعة؛ وأي اختلاف جوهري يذهب إلى مراجعة صريحة، وتظل المعاملة الحالية كما هي حتى يختار المستخدم إجراء مصالحة واضحًا عبر المسار العادي للدومين و`FinancialOperationEngine`. حذف المستخدم لمعاملة SMS يمنع إعادة إنشاء نفس الحدث من نفس Source Occurrence، مع الاحتفاظ بأقل دليل suppression لازم بلا Raw SMS أو نسخة مخفية من المعاملة، ودون TTL اعتباطي إذا كان انتهاء الدليل قد يسمح بإعادة الإنشاء. تشابه السمات المالية وحده لا يثبت تطابق واقعة المصدر ولا يمنع معاملة يدوية جديدة أو واقعة مستقلة.
>
> يظل AI ضمن V1 بعد Drift، لكنه لا يملك صلاحية مالية ولا يجعل Candidate معتمدًا عليه مؤهلًا لـAuto Record. واعتمد المالك أن كل Backfill-originated Candidates تظل Review-only طوال V1، حتى مع تشغيل Live Reception ووجود `AUTO_RECORD`؛ ولا يجوز ترقيتها تلقائيًا عند ربطها لاحقًا بمصدر Receiver. يظل Credit Card داخل Generic Debt Core والـCredit Card specialist path، وتظل Refund/Reversal غير قابلة للـFinancial Dispatch قبل وجود المسارات المتخصصة المثبتة. لا يوجد أي Writer مالي خارج حدود الدومين و`FinancialOperationEngine`. لا يجوز وعد المستخدم بمعالجة AI لاحقة لرسالة Live Receiver-only غير مطابقة إذا لم يبقَ محتوى المصدر متاحًا عبر مسار مصرح به، ولا يجوز تخزين Raw SMS في WorkManager أو queue لحل المشكلة بصمت. يجب تحديد نتيجة هذا المسار واختبار handoff بعد process death قبل ادعاء استمرارية كاملة. كل ادعاء بالتنفيذ يتطلب أدلة Repo/Commit/Tests حديثة؛ وإلا يصنف `NOT VERIFIED`.


## A22. §9.4 / §15.2 — non-destructive Rescan reconciliation after user edits

**Location:** Rev 2.2 §§9.4, 10, and 15.2. Read together with A10 identity rules and A15 deletion behavior.

**OWNER-APPROVED PRODUCT BEHAVIOR — 2026-12-07:**

> When an SMS source event is already linked to a Wafferly transaction and the user has edited that transaction, a later explicit Rescan is non-destructive. It must not silently replace user-maintained values and must not create a second financial transaction for the same already-linked source event.
>
> If a new parse differs materially from the current edited transaction, Wafferly routes the difference to explicit user review. The current transaction remains authoritative and unchanged unless the user deliberately chooses a reconciliation action. If there is no material difference, Rescan does not write to the financial record.
>
> Any accepted reconciliation must use the ordinary owning-domain transaction-edit workflow and `FinancialOperationEngine` wherever the selected changes create financial effects. Parser, AI, Receiver, Backfill, and Rescan do not gain independent financial write authority. A review result must be revalidated against the latest transaction state at confirmation so a stale result cannot overwrite a later user edit.
>
> The exact user-deleted source occurrence/event remains suppressed through Rescan under the existing deletion-suppression rule. A distinct occurrence is not the same event merely because its amount, merchant, date, currency, or event signature looks similar. Similarity alone must not suppress or merge a distinct occurrence and must not block a deliberate user-created manual transaction.

**Still open / not implementation-approved:**

- Exact Review UI, wording, field-level diff, and whether reconciliation supports selective field acceptance or a full proposed update.
- How the app records and detects a user edit after SMS linkage, transaction revisions, and stale review confirmation.
- Exact source/event identity representation, transaction/source linkage schema, concurrency and crash-recovery protocol, and any required Drift migration.
- Tests on the real domain services and `FinancialOperationEngine`; no implementation or test pass is claimed here.

**Required acceptance tests:**

1. Rescan of an unchanged already-linked source event is a financial no-op and does not create a duplicate transaction.
2. Rescan after a user edit with a changed parse produces a reviewable difference and leaves all current transaction values unchanged.
3. Explicit user acceptance applies only through the ordinary owning-domain path and `FinancialOperationEngine`; rejecting/ignoring the suggestion leaves the transaction unchanged.
4. A newer user edit made after the review item was generated cannot be overwritten by confirming the stale review item.
5. Rescan of an exact user-deleted source event does not recreate it while suppression identity evidence is available.
6. A separate source occurrence with similar financial attributes remains independently processable; a manual transaction with similar attributes remains allowed.
7. When source identity is uncertain after Restore/key loss, no Auto Record or silent second transaction occurs; the case remains subject to review/recovery.

---

# Part B — Conflicts that this draft intentionally does not close

The following are not silently decided by this amendment text:

1. **Exact schema:** `MessageAnalysis`, `SourceOccurrence`, and `Candidate` are a proposed conceptual model. No table/column/index/migration is approved here.
2. **Receiver-only Candidate lifecycle:** Live Reception is a confirmed product capability, but exact Candidate creation, provisional state, AI timing, source correlation, and Auto Record eligibility while unlinked remain OPEN.
3. **Process-death durability without Raw SMS persistence:** this needs Android mechanism selection and device testing. Do not state lossless recovery as fact before evidence.
4. **Backfill state mapping:** Backfill may run while Live Reception is OFF under an active Processing Mode after explicit user start and `READ_SMS` permission — OWNER-APPROVED on 2026-12-07. `DISABLED` blocks both capabilities. Permission revocation, component separation, checkpoint/cancellation behavior, and app/device lifecycle still require setup/settings/permission and target-device tests.
5. **Live Reception toggle handling:** the exact treatment of queued/provisional Candidates and background intake when Live Reception alone is switched OFF/ON remains OPEN. This does not reopen the separately owner-approved `AUTO_RECORD` OFF/ON transition or the `DISABLED` Master OFF behavior.
6. **Deletion suppression implementation:** the required outcome and no-arbitrary-expiry principle are approved; the tombstone schema, atomicity/recovery protocol, key retention and cleanup proof are not. The related product rule that Rescan must not recreate the same deleted source occurrence/event is also owner-approved.
7. **Retention for all other SMS artifacts:** remains separate and OPEN; the no-arbitrary-expiry decision is not a blanket retention mandate.
8. **Google Play approval, provider support, Android/OEM behavior, AI provider choice, retry/timeouts and Backfill range:** unchanged OPEN items.
9. **Backfill-originated Auto Record — OWNER-APPROVED:** all Backfill-originated Candidates remain Review-only throughout V1, regardless of Live Reception or global `AUTO_RECORD`; source-origin reconciliation mechanics remain technical validation.
10. **Auto Record setting transitions:** the product behavior is OWNER-APPROVED on 2026-12-07 and recorded in the dedicated decision file; only the technical synchronization/dispatch-boundary enforcement remains to be implemented and tested.
11. **Notification delivery semantics:** OS notification delivery can be denied or disabled independently from financial commit; fallback and retry/dedup behavior remain UX/technical details.
12. **Android Receiver component lifecycle:** manifest defaults and PackageManager overrides require target-device tests across app updates, reboot, Restore, and permission changes.
13. **Rescan after user edit — OWNER-APPROVED product behavior:** never silently overwrite the user's edit; send a material parse difference to explicit review; do not create a second transaction for the same linked source event; preserve the exact deleted-event suppression and do not use attribute similarity as source identity. The exact review UX, revision tracking, concurrency, schema, and execution path remain to be implemented and validated.

---

# Part C — Acceptance status and next governance step

## C1. What can be accepted as product behavior

The following are already owner-approved at the product/UX/data-lifecycle level and are reflected in this draft:

- Live SMS Reception and historical Backfill are separate user-selectable capabilities: Backfill is optional/user-initiated and its refusal does not disable Live Reception.
- Backfill may also run while Live Reception is OFF, if an active Processing Mode is selected, the user explicitly starts Backfill, and `READ_SMS` is granted. This is OWNER-APPROVED on 2026-12-07. It does not enable Live Reception and does not qualify those Candidates for initial Auto Record.
- `DISABLED` is the OWNER-APPROVED Master OFF state: it blocks both Live Reception and Backfill, stops an active Backfill, blocks new Parser/AI processing and new SMS-originated financial dispatch, preserves existing review/financial/suppression data, does not revoke Android permissions, and requires explicit Live re-enable and a new Backfill Start after reactivation. The Master OFF precedence of `DISABLED` over Live Reception and Backfill is OWNER-APPROVED on 2026-12-07; the precise schema/state-machine implementation remains a separate technical task.
- `REVIEW_BEFORE_SAVE` and opt-in `AUTO_RECORD` are distinct; Review Before Save is the default and Auto Record needs separate informed consent.
- Initial Auto Record scope is limited to approved deterministic, validated, posted bank-account purchases (`purchase/posted/outflow`) after all required gates.
- AI-dependent Candidates remain review-only in V1.
- All Backfill-originated Candidates remain review-only throughout V1, even when Live Reception is ON and global `AUTO_RECORD` is enabled; they require explicit user review/confirmation.
- Turning `AUTO_RECORD` OFF blocks new automatic dispatch immediately; not-yet-dispatched Candidates remain/return to Review Queue; already-dispatched or unknown commands reconcile with the same frozen snapshot and operation identity; no Candidate/transaction is deleted; turning it ON again does not retroactively auto-record old Review Candidates; Live Reception and SMS processing remain independent.
- Success notification only after committed financial mutation plus required durable receipt/result; generic lock-screen wording only.
- Auto-recorded transactions follow ordinary Wafferly edit/delete behavior.
- Rescan after a user edit is non-destructive: it does not silently overwrite the edited transaction or create a second transaction for the same already-linked source event; a material difference goes to explicit review, and any user-approved reconciliation follows the ordinary owning-domain/`FinancialOperationEngine` path. Similarity alone is not source identity and does not block a distinct occurrence or deliberate manual transaction.
- Same user-deleted source occurrence/event must not recreate the transaction through ordinary processing, Backfill or Rescan when identity evidence is available.
- Minimum deletion-suppression evidence has no arbitrary fixed TTL while needed; do not retain Raw SMS body, full sender text, Masked Excerpt, or a hidden copy of deleted financial fields for that purpose.

The separation of Live Reception and Backfill, `DISABLED` Master OFF, Backfill while Live Reception is OFF under the approved conditions, and Backfill-originated Candidates being Review-only throughout V1 are owner-approved. Source-origin reconciliation and technical enforcement remain to be validated.

## C2. What remains proposed/open

The three-level identity schema, exact Receiver-only behavior, `eventLocator` algorithm, partial indexes, tombstone fields, Android recovery mechanism, source-origin persistence/reconciliation mechanics enforcing the Backfill Review-only rule, the exact synchronization/locking implementation for the approved Auto Record OFF gate, Notification Outbox schema/atomic implementation and Android notification posting mechanics, exact Rescan review UI/field-level reconciliation, transaction revision tracking and stale-review concurrency control, Live Receiver-only AI/source-availability behavior, and all technical validation remain unverified implementation details. The Rescan product behavior itself is owner-approved and is not an open product-policy decision. The product behavior allowing Backfill while Live Reception is OFF under the approved active-mode/explicit-start/`READ_SMS` conditions is owner-approved; its exact implementation remains unverified. The `DISABLED` Master OFF behavior itself is owner-approved; its exact implementation remains unverified.

## C3. Recommended approval sequence

1. Review this Draft O section by section and approve/revise the proposed wording.
2. The `DISABLED` Master OFF decision and Backfill operation while Live Reception is OFF under the active-mode/explicit-start/`READ_SMS` conditions are both recorded as owner-approved. The Backfill-originated Candidate Review-only rule is now owner-approved; the non-destructive Rescan-after-edit product rule is now also owner-approved. Next resolve the Receiver-only Candidate lifecycle, no-Raw-Body crash-recovery mechanism, and detailed technical reconciliation/concurrency design; notification product semantics are owner-approved while their technical implementation remains to be validated.
3. Produce a clean Rev 2.3 (or the owner's chosen version label) only after the exact text is approved; preserve Rev 2.2 unchanged as historical baseline.
4. Separately prepare aligned ADR-074 and AI Architecture amendment text; do not silently update ADR status or index entries.
5. Decide the no-Raw-SMS/Receiver-only unknown-format gap explicitly: when Live intake has no deterministic match and the user has not authorized a permitted source-read path, later AI cannot be promised unless a separate privacy decision changes the no-body-persistence rule.
6. Obtain explicit authorization before any repository, schema, code, or Git changes.

**Final status:** This is Draft O, an amendment-text proposal for owner review only. No Rev 2.2, ADR, AI Architecture, code, schema, or Git changes have been made. All implementation claims remain `NOT VERIFIED`. The Android platform references support the general API and scheduling constraints only; Wafferly-specific reliability is not verified.

---

# Source documents used

- `WAFFERLY_SMS_V1_FINAL_SPEC_REV2.2_2026-12-06.md`
- `WAFFERLY_SMS_REV2_2_INTEGRATED_OWNER_DECISIONS_AND_CONFLICT_REVIEW_REV4_2026-12-06.md`
- `WAFFERLY_SMS_REV2_2_ADR_ALIGNMENT_AMENDMENT_PROPOSAL_REVIEW_REV2_2026-12-06.md`
- `WAFFERLY_SMS_REV2_2_SOURCE_IDENTITY_AND_OCCURRENCE_REVIEW_REV3_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OPT_IN_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AI_REVIEW_ONLY_FOR_AUTO_RECORD_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_INITIAL_EVENT_SCOPE_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_SETUP_DEFAULT_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_NOTIFICATION_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_LOCK_SCREEN_NOTIFICATION_PRIVACY_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORDED_TRANSACTION_STANDARD_EDIT_DELETE_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_NO_RECREATE_AFTER_USER_DELETE_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_SOURCE_SUPPRESSION_RETENTION_2026-12-06.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_DISABLED_MASTER_OFF_2026-12-07.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_BACKFILL_WHILE_LIVE_OFF_2026-12-07.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_BACKFILL_CANDIDATES_REVIEW_ONLY_2026-12-07.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_AUTO_RECORD_OFF_TRANSITION_2026-12-07.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_NON_DESTRUCTIVE_RESCAN_AFTER_USER_EDIT_2026-12-07.md`
- `WAFFERLY_SMS_V1_OWNER_DECISION_NOTIFICATION_FAILURE_FALLBACK_DEDUP_2026-12-07.md`
- `WAFFERLY_DEBT_DECISION_REGISTER_2026-12-05.md` (Credit Card / Generic Debt Core integration boundary)

- Google Play Console Help, **Use of SMS or Call Log permission groups** (checked 7 December 2026): https://support.google.com/googleplay/android-developer/answer/10208820 — currently lists SMS-based money management (e.g. budget-tracking apps) as a potential temporary exception for non-default handlers, with eligible permissions subject to review; eligibility requires critical core functionality and no alternative method. This does not guarantee Wafferly approval or permission for every listed permission. The page also emphasizes spyware, User Data, Prominent Disclosure and Consent requirements.
- Android Developers, **Telephony.Sms.Intents** (checked 7 December 2026): https://developer.android.com/reference/android/provider/Telephony.Sms.Intents — `SMS_RECEIVED_ACTION`, `RECEIVE_SMS`, PDUs, and the SMS Retriever-hash delivery restriction.
- Android Developers, **BroadcastReceiver** (checked 7 December 2026): https://developer.android.com/reference/android/content/BroadcastReceiver — `onReceive()` and `goAsync()` broadcast execution limits.
- Android Developers, **WorkManager persistent background work** (checked 7 December 2026): https://developer.android.com/develop/background-work/background-tasks/persistent — work persistence across app restarts/device reboots, constraints, and retries; not a fixed immediate-execution guarantee.
- Android Developers, **PackageManager** (checked 7 December 2026): https://developer.android.com/reference/android/content/pm/PackageManager — `setComponentEnabledSetting` and explicit component enabled/disabled states; target-device lifecycle behavior still requires testing.



---

## Draft O — completion audit / non-canonical closeout

This final pass records the Project Owner’s 2026-12-07 Auto Record OFF/ON transition decision, non-destructive Rescan-after-edit decision, and SMS notification failure/fallback/deduplication decision, and checks consistency across A2, A9, A15, A17–A22, Parts B/C, and the original Rev 2.2 text. The following closeout distinctions are mandatory:

1. **Owner-approved behavior:** separate Live Reception and optional user-initiated Backfill (refusal does not disable Live; Backfill may run with Live OFF under active Processing Mode + explicit Start + `READ_SMS`); `DISABLED` as Master OFF with the approved shutdown/retention/reactivation behavior; Review Before Save default plus separately opted-in Auto Record; initial deterministic posted bank-account purchase scope; AI-dependent Candidates review-only; post-commit success notification with generic lock-screen text, Notification Outbox/in-app fallback/no-blind-retry semantics and independent notification-channel controls; ordinary edit/delete for auto-recorded transactions; no recreation of the same user-deleted source/event; minimum suppression evidence without arbitrary fixed TTL while needed.
2. **Still proposed / requires owner approval:** Receiver-only Candidate lifecycle and no-Raw-Body recovery choice. Notification product behavior, Rescan after user edit, Auto Record OFF/ON lifecycle, and Backfill-originated Review-only behavior are owner-approved; detailed notification Outbox/Android implementation, Rescan reconciliation UX/concurrency and all technical enforcement remain unverified.
3. **Technical proposals / NOT VERIFIED:** MessageAnalysis/SourceOccurrence/Candidate schema and `eventLocator`; HMAC/source correlation; Android Receiver component lifecycle; body-free durable intake/outbox recovery; WorkManager scheduling/retry behavior in Wafferly; Drift/SQLite atomic co-commit for finance + suppression marker; provider/device compatibility; Google Play approval; all current implementation claims.
4. **Editorial consistency fixes:** A10 is the single source for §§9–10 identity amendments; A11 is an audit/consolidation note, not a second competing set of §10 replacement clauses. A2 item 17 and A6 record the confirmed capability separation, `DISABLED` Master OFF, Backfill-with-Live-OFF, and the owner-approved rule that Backfill-originated Candidates are always Review-only in V1. A9/A17 enforce and test the Backfill Review-only rule without duplicate Candidate creation or retroactive promotion. A13 keeps AI-dependent Candidates Review-only. A9/A17/A19 and the Auto Record OFF decision record close the Auto Record OFF/ON product lifecycle while leaving race-safe dispatch-gate implementation as a technical proof requirement. A14/A17/A19/A22 record the owner-approved Notification Outbox, in-app fallback, one-attempt/no-blind-retry, privacy, and control-interaction rules; exact schema, worker coordination, Android posting and device tests remain open. A15/A17/A19/A22 record the non-destructive Rescan-after-edit rule, with detailed UI, revision tracking, stale-review prevention and domain-execution tests still open.
5. **Release gates:** Do not treat this document as Rev 2.3, accepted ADR text, a schema migration, implementation instructions, or Git authorization. Create a clean canonical revision only after the owner accepts the exact clauses and the open decisions that affect product behavior are closed.

**Completion:** Draft O carries the review text through A1–A22 and Parts B/C, and records the Project Owner's 2026-12-07 approvals of `DISABLED` as Master OFF, Backfill operation while Live Reception is OFF under active-mode/explicit-start/`READ_SMS` conditions, and Backfill-originated Candidates remaining Review-only throughout V1; Auto Record OFF blocks new dispatch, queued Candidates return/remain in Review, in-flight/unknown operations reconcile with the same snapshot and identity, and re-enable does not retroactively Auto Record old Candidates; it also records the non-destructive Rescan-after-edit policy, explicit conflict review, preservation of the exact deleted source event, and the rule that similarity alone does not establish source identity; it also records the approved notification Outbox/in-app fallback/no-historical-replay/stable-identity/one-attempt/no-blind-retry policy and the independence of notification delivery from financial commit. “Complete” here means this review-text package has been carried through to the end; it does not mean all product decisions, architecture, schema, or implementation are approved or complete.
