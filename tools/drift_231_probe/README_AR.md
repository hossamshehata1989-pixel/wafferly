# فحص توافق Drift 2.31.0 — نسخة مصححة ومعزولة

هذه الحزمة مخصصة لفحص Drift 2.31.0 وSQLite 2.9.4 فقط، وليست نسخة من تطبيق Wafferly ولا تغيّر ملفات التطبيق.

تم تصحيح استيرادين قديمين في:
- `bin/run_probe.dart`
- `bin/run_migration_probe.dart`

وتم تحديث README الإنجليزي ليطابق الإصدارات الفعلية في `pubspec.yaml` و`pubspec.lock`. كما تم تعديل مسار SQL parity ليقبل ملف SQL داخل `docs/implementation` المحلي أو في مجلد `../docs/implementation`.

شغّل الأوامر الموجودة في README.md من جذر هذه الحزمة، وسجّل Exit Code ومخرجات كل أمر.

**مهم:** نجاح هذه الحزمة منفردة لا يثبت توافقها مع `hive_generator 2.0.1` داخل تطبيق Wafferly. يجب اختبار حل الاعتماديات المجمّع في نسخة مؤقتة من التطبيق قبل تعديل `pubspec.yaml` الأصلي.
