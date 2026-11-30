import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_university_services/models/student_request.dart';
import 'package:smart_university_services/screens/student/profile_screen.dart';
import 'package:smart_university_services/screens/student/student_requests_flow.dart';
import 'package:smart_university_services/screens/student/settings_support_screens.dart';

void main() {
  testWidgets('account data validates and saves contact details',
      (tester) async {
    String? savedEmail;
    String? savedPhone;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AccountDataScreen(
            onBack: () {},
            email: 'student@university.edu',
            phone: '0501234567',
            onSave: (email, phone) {
              savedEmail = email;
              savedPhone = phone;
            },
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'invalid-email');
    await tester.tap(find.text('حفظ التغييرات'));
    await tester.pump();
    expect(find.text('أدخل بريدًا إلكترونيًا صحيحًا'), findsOneWidget);
    expect(savedEmail, isNull);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'new.student@university.edu',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '0551234567');
    await tester.tap(find.text('حفظ التغييرات'));
    await tester.pump();

    expect(savedEmail, 'new.student@university.edu');
    expect(savedPhone, '0551234567');
    expect(
      find.text('تم تحديث بيانات التواصل في الجلسة الحالية.'),
      findsOneWidget,
    );
  });

  testWidgets('password screen validates entries and explains backend status',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ChangePasswordScreen(onBack: () {})),
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'CurrentPass1');
    await tester.enterText(fields.at(1), 'short');
    await tester.enterText(fields.at(2), 'short');
    await tester.tap(find.text('تأكيد التغيير'));
    await tester.pump();
    expect(find.text('يجب أن تتكون من 8 أحرف على الأقل'), findsOneWidget);

    await tester.enterText(fields.at(1), 'NewPassword123');
    await tester.enterText(fields.at(2), 'NewPassword123');
    await tester.tap(find.text('تأكيد التغيير'));
    await tester.pump();
    expect(
      find.text(
          'البيانات مكتملة. يلزم ربط التطبيق بخدمة الجامعة لتحديث كلمة المرور فعليًا.'),
      findsOneWidget,
    );
  });

  testWidgets('about page opens privacy policy', (tester) async {
    var openedPrivacy = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AboutAppScreen(
            onBack: () {},
            onPrivacy: () => openedPrivacy = true,
            onSupport: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('سياسة الخصوصية'));
    expect(openedPrivacy, isTrue);
  });

  testWidgets('privacy page displays its sections', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: PrivacyPolicyScreen(onBack: () {}))),
    );

    expect(find.text('البيانات التي نستخدمها'), findsOneWidget);
    expect(find.text('استخدام البيانات'), findsOneWidget);
    expect(find.text('حماية البيانات'), findsOneWidget);
    expect(find.text('التحكم ببياناتك'), findsOneWidget);
  });

  testWidgets('data update page shows account actions instead of notifications',
      (tester) async {
    String? destination;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StudentSettingsScreen(
            onBack: () {},
            onNavigate: (screen) => destination = screen,
          ),
        ),
      ),
    );

    expect(find.text('تحديث بيانات'), findsOneWidget);
    expect(find.text('التنبيهات الأكاديمية'), findsNothing);
    expect(find.text('بيانات الحساب'), findsOneWidget);
    expect(find.text('تغيير كلمة المرور'), findsOneWidget);
    expect(find.text('عن UNIWAY'), findsOneWidget);
    await tester.tap(find.text('بيانات الحساب'));
    expect(destination, 'account-data');
  });

  testWidgets('profile opens the data update and rating entries',
      (tester) async {
    String? destination;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileScreen(
            onNav: (screen) => destination = screen,
            onLogout: () {},
          ),
        ),
      ),
    );

    expect(find.text('إعدادات الإشعارات'), findsNothing);
    expect(find.text('تحديث بيانات'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    await tester.tap(find.text('تحديث بيانات'));
    expect(destination, 'student-settings');

    await tester.tap(find.text('الإعدادات'));
    expect(destination, 'app-settings');

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تقييم التطبيق'));
    expect(destination, 'student-rating');
  });

  testWidgets('app settings updates notification and theme preferences',
      (tester) async {
    bool? notificationsEnabled;
    bool? darkModeEnabled;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppSettingsScreen(
            onBack: () {},
            notificationsEnabled: true,
            darkModeEnabled: false,
            onNotificationsChanged: (enabled) async {
              notificationsEnabled = enabled;
            },
            onDarkModeChanged: (enabled) async {
              darkModeEnabled = enabled;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('إشعارات التطبيق'));
    await tester.pumpAndSettle();
    expect(notificationsEnabled, isFalse);

    await tester.tap(find.text('الوضع الداكن'));
    await tester.pumpAndSettle();
    expect(darkModeEnabled, isTrue);
  });

  testWidgets('app rating accepts stars and an optional comment',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AppRatingScreen(onBack: () {})),
      ),
    );

    expect(find.text('نوع المشكلة'), findsNothing);
    expect(find.text('تعليق (اختياري)'), findsOneWidget);
    final submitButton = tester.widget<ElevatedButton>(find.widgetWithText(
      ElevatedButton,
      'إرسال التقييم',
    ));
    expect(submitButton.onPressed, isNull);

    await tester.tap(find.byTooltip('التقييم 4 من 5'));
    await tester.enterText(find.byType(TextField), 'التطبيق سهل الاستخدام');
    await tester.tap(find.text('إرسال التقييم'));
    await tester.pump();

    expect(find.text('تقييمك: 4 من 5'), findsNothing);
    expect(find.text('شكرًا على تقييمك للتطبيق'), findsOneWidget);
  });

  testWidgets('support page shows email and phone instead of complaint form',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SupportScreen(onBack: () {})),
      ),
    );

    expect(find.text('uniway.eg@gmail.com'), findsOneWidget);
    expect(find.text('15264'), findsOneWidget);
    expect(find.text('إرسال بريد إلكتروني'), findsOneWidget);
    expect(find.text('اتصال'), findsOneWidget);
    expect(find.text('نوع المشكلة'), findsNothing);
    expect(find.text('إرسال البلاغ'), findsNothing);
  });

  testWidgets('selecting a past request returns its own details',
      (tester) async {
    final request = studentRequestTypes
        .firstWhere((request) => request.id == 'status-certificate');
    final submission = StudentRequestSubmission(
      request: request,
      id: 'REQ-2026-123456',
      submittedAt: '25/11/2026',
      status: 'قيد المراجعة',
      progressSteps: 1,
      uploadedFiles: const {
        'status-high-school-certificate': ['certificate.pdf'],
      },
    );
    StudentRequestSubmission? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StudentRequestsScreen(
            onBack: () {},
            submissions: [submission],
            onSelect: (value) => selected = value,
          ),
        ),
      ),
    );

    await tester.tap(find.text('طلب بيان حالة'));
    expect(selected, same(submission));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StudentRequestDetailScreen(
            submission: selected!,
            onBack: () {},
          ),
        ),
      ),
    );

    expect(find.text('REQ-2026-123456'), findsOneWidget);
    expect(
      find.text('رقم الطلب: REQ-2026-123456 · 25/11/2026'),
      findsOneWidget,
    );
    expect(find.text('المرفقات: certificate.pdf'), findsOneWidget);
    expect(find.text('طلب بيان حالة'), findsOneWidget);
  });
}
