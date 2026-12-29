import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_university_services/data/mock_seed_data.dart';
import 'package:smart_university_services/main.dart';
import 'package:smart_university_services/models/admission_application.dart';
import 'package:smart_university_services/models/student_request.dart';
import 'package:smart_university_services/screens/auth/login_screen.dart';
import 'package:smart_university_services/screens/auth/onboarding_screen.dart';
import 'package:smart_university_services/screens/high_school/hs_flow.dart';
import 'package:smart_university_services/screens/student/campus_map_screen.dart';
import 'package:smart_university_services/screens/student/documents_screen.dart';
import 'package:smart_university_services/screens/student/grades_screen.dart';
import 'package:smart_university_services/screens/student/notifications_screen.dart';
import 'package:smart_university_services/screens/student/student_requests_flow.dart';
import 'package:smart_university_services/models/procedure.dart';

void main() {
  testWidgets('onboarding back button moves to the previous slide',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: OnboardingScreen(onDone: () {})),
      ),
    );

    expect(find.text('مرحباً بك'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('تنبيهات ذكية'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('مرحباً بك'), findsOneWidget);
  });

  testWidgets('login forgot password dialog validates and confirms locally',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LoginScreen(onLogin: () {}, onHighSchool: () {}),
        ),
      ),
    );

    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();
    expect(find.text('استعادة كلمة المرور'), findsOneWidget);

    await tester.tap(find.text('إرسال الطلب'));
    await tester.pump();
    expect(find.text('أدخل الكود الجامعي أولًا لإرسال طلب الاستعادة.'),
        findsOneWidget);
  });

  testWidgets('documents screen wires every request item', (tester) async {
    final selected = <StudentRequestType>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DocumentsScreen(onSelectRequest: selected.add),
        ),
      ),
    );

    await tester.tap(find.text('طلب تجنيد'));
    await tester.tap(find.text('طلب بيان حالة'));
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('طلب عمل كارنيه مترو'));

    expect(
      selected.map((e) => e.id).toList(),
      ['military-enrollment', 'status-certificate', 'metro-card'],
    );
  });

  testWidgets('student affairs portal passes selected submission (no blank screen)',
      (tester) async {
    StudentRequestSubmission? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StudentAffairsPortalScreen(
            onNav: (_) {},
            submissions: MockSeedData.studentSubmissions,
            onSelectSubmission: (s) => tapped = s,
          ),
        ),
      ),
    );

    await tester.tap(find.text('طلب بيان حالة'));
    expect(tapped, isNotNull);
    expect(tapped!.id, 'REQ-2025-1048');
  });

  testWidgets('grades screen opens details for the tapped course',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GradesScreen(
            onNav: (_) {},
            onSelectCourse: (course) {
              expect(course.code, 'CS415');
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('شبكات الحاسب المتقدمة'));

    final cs415 = MockSeedData.enrolledCourses
        .firstWhere((c) => c.code == 'CS415');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GradeDetailScreen(
            course: cs415,
            onNav: (_) {},
            onBack: () {},
          ),
        ),
      ),
    );
    expect(find.text('شبكات الحاسب المتقدمة · CS415'), findsOneWidget);
    expect(find.text('B+'), findsOneWidget);
  });

  testWidgets('high school status shows submitted applicant name and date',
      (tester) async {
    const app = AdmissionApplication(
      applicationNumber: 'APP-2026-55555',
      nationalId: '30201011234567',
      fullName: 'يوسف كريم',
      nominationCardFile: 'card.pdf',
      submittedAt: '28/12/2026',
      status: AdmissionStatus.underReview,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HSStatusScreen(
            applicationNumber: app.applicationNumber,
            application: app,
            onBack: () {},
          ),
        ),
      ),
    );

    expect(find.text('يوسف كريم'), findsOneWidget);
    expect(find.text('رقم الطلب: APP-2026-55555'), findsOneWidget);
    expect(find.text('تاريخ التقديم: 28/12/2026'), findsOneWidget);
  });

  testWidgets('campus map navigation button toggles route directions',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CampusMapScreen(
            proc: allProcedures.first,
            onBack: () {},
          ),
        ),
      ),
    );

    expect(find.text('إرشادات الوصول'), findsNothing);
    await tester.tap(find.text('ابدأ الملاحة داخل المبنى'));
    await tester.pumpAndSettle();
    expect(find.text('إرشادات الوصول'), findsOneWidget);
    expect(find.text('إخفاء إرشادات الوصول'), findsOneWidget);
  });

  testWidgets('notifications screen supports marking all read', (tester) async {
    var markedAll = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NotificationsScreen(
            onBack: () {},
            onMarkAllRead: () => markedAll = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('قراءة الكل'));
    expect(markedAll, isTrue);
  });

  testWidgets('end-to-end login to home and affairs portal detail view',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'uniway_onboarding_complete': true,
    });
    await tester.pumpWidget(const UniwayApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '20210145');
    await tester.enterText(find.byType(TextField).at(1), '123456');
    await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('استكشف الخدمات'), findsOneWidget);
    await tester.tap(find.text('شئون\nالطلاب'));
    await tester.pumpAndSettle();
    expect(find.text('طلبات شئون الطلاب'), findsOneWidget);

    await tester.tap(find.text('طلب بيان حالة'));
    await tester.pumpAndSettle();
    expect(find.text('تفاصيل الطلب'), findsOneWidget);
    expect(find.text('تواصل مع شئون الطلاب حول الطلب'), findsOneWidget);
  });
}
