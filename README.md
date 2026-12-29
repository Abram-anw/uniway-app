# UNIWAY — دليل الخدمات الجامعية الذكي (Flutter)

تطبيق **Flutter/Dart** للطلاب المسجلين وطلاب الثانوية العامة، لتسهيل اكتشاف الإجراءات الجامعية، إدارة المقررات والدرجات، تقديم وتتبع طلبات شؤون الطلاب، والتقديم لطلبات الالتحاق.

> **الحالة الحالية:** واجهة كاملة وتدفقات محلية/تجريبية (Mock Data + Local State + SharedPreferences). التطبيق جاهز لربط Backend حقيقي عبر طبقة `lib/repositories/` و`lib/core/api_contracts.dart`، راجع [docs/api-contracts.md](docs/api-contracts.md).

## التشغيل والاختبار

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

يتطلب Flutter SDK متوافقًا مع Dart `>=3.3.0 <4.0.0`.

## هيكل المشروع

```text
lib/
  main.dart                    نقطة البداية (MaterialApp + RTL + Theme)
  app_root.dart                التنقل المركزي + PopScope لزر الرجوع
  core/
    app_constants.dart         ثوابت التطبيق والإصدار ومفاتيح التخزين
    api_contracts.dart         ApiResult / ApiError / ApiEndpoints
  data/
    mock_seed_data.dart        مصدر الحقيقة الوحيد للبيانات التجريبية
  models/                      نماذج البيانات الموحّدة مع JSON serialization
  repositories/                واجهات Repositories + تنفيذات Mock
  services/                    PreferencesService, FileUploadService, AssistantService
  state/
    app_state_controller.dart  إدارة الحالة الموحّدة (ChangeNotifier)
  theme/                       الألوان (فاتح/داكن) ورسم أيقونات SVG
  widgets/                     مكونات مشتركة (BackHeader, ConfirmDialogOverlay, BottomNav)
  screens/
    auth/                      Onboarding + Login
    student/
      requests/                بوابة وطلبات شؤون الطلاب (مقسّمة إلى ملفات صغيرة)
      settings/                الإعدادات، الحساب، الدعم، التقييم (مقسّمة إلى ملفات صغيرة)
      ...                      الرئيسية، البحث، المقررات، الدرجات، المستندات، المحاضرات، المحادثات، الخريطة
    high_school/               مسار تقديم وتتبع طلاب الثانوية (مقسّم)
docs/
  brief                        ملخص المشروع المعتمد
  api-contracts.md             عقود الـ API المستقبلية
```

## ملاحظة حول المستندات القديمة

الملفات `docs/documentation.md` و`docs/api-notes.md` و`docs/project-progress.md` تخص نسخة/فكرة قديمة (AI Study App / Firebase) ولا تعكس كود UNIWAY الحالي. اعتمد على `docs/brief` و`docs/api-contracts.md` وهذا الملف كمراجع دقيقة.
