/// ثوابت التطبيق الموحّدة — مصدر الحقيقة الوحيد للإصدار والإعدادات.
class AppConstants {
  AppConstants._();

  static const String appName = 'UNIWAY';
  static const String appSubtitle = 'دليل الخدمات الجامعية الذكي';
  static const String appVersion = '1.0.0';
  static const String buildNumber = '1';

  /// عنوان الـ API الأساسي عند ربط الخادم الحقيقي لاحقًا.
  static const String apiBaseUrl = String.fromEnvironment(
    'UNIWAY_API_BASE_URL',
    defaultValue: 'https://api.uniway.university.edu/v1',
  );

  static const String supportEmail = 'uniway.eg@gmail.com';
  static const String supportPhone = '15264';

  static const int maxRegistrationCredits = 18;
  static const int maxUploadBytes = 5 * 1024 * 1024; // 5 MB
  static const List<String> allowedUploadExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png',
  ];

  // مفاتيح SharedPreferences
  static const String prefOnboardingComplete = 'uniway_onboarding_complete';
  static const String prefNotificationsEnabled = 'uniway_notifications_enabled';
  static const String prefDarkModeEnabled = 'uniway_dark_mode_enabled';
  static const String prefRememberedStudentId = 'uniway_remembered_student_id';
  static const String prefSubscribedReminders = 'uniway_subscribed_reminders';
}
