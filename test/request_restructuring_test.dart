import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_university_services/core/validators.dart';
import 'package:smart_university_services/data/mock_seed_data.dart';
import 'package:smart_university_services/models/graduation_request.dart';
import 'package:smart_university_services/models/it_request.dart';
import 'package:smart_university_services/models/student_request.dart';
import 'package:smart_university_services/screens/student/student_requests_flow.dart';
import 'package:smart_university_services/state/app_state_controller.dart';

void main() {
  group('AppValidators', () {
    test('validates Egyptian national ID format and extracts DOB', () {
      expect(AppValidators.validateEgyptianNationalId('30305121234567'), isNull);
      expect(AppValidators.validateEgyptianNationalId('12345'), isNotNull);
      expect(AppValidators.validateEgyptianNationalId('10305121234567'), isNotNull);
      expect(AppValidators.validateEgyptianNationalId('30313121234567'), isNotNull);
      final dob = AppValidators.extractDobFromNationalId('30305121234567');
      expect(dob, DateTime(2003, 5, 12));
    });

    test('validates Egyptian mobile number format', () {
      expect(AppValidators.validateEgyptianMobile('01012345678'), isNull);
      expect(AppValidators.validateEgyptianMobile('+201112345678'), isNull);
      expect(AppValidators.validateEgyptianMobile('01598765432'), isNull);
      expect(AppValidators.validateEgyptianMobile('0501234567'), isNotNull);
      expect(AppValidators.validateEgyptianMobile('01312345678'), isNotNull);
    });

    test('validates positive integer count', () {
      expect(AppValidators.validatePositiveInt('1'), isNull);
      expect(AppValidators.validatePositiveInt('3'), isNull);
      expect(AppValidators.validatePositiveInt('0'), isNotNull);
      expect(AppValidators.validatePositiveInt('-2'), isNotNull);
    });
  });

  group('Three separate request flows in AppStateController', () {
    test('keeps IT requests separate from Student Affairs & Graduation requests',
        () async {
      SharedPreferences.setMockInitialValues({});
      final state = AppStateController();
      await state.loadPreferences();

      final initialAffairs = state.studentRequests.length;
      final initialIT = state.itRequests.length;

      final itReq = await state.submitITRequest(
        studentName: state.profile.fullName,
        universityId: state.profile.studentId,
        nationalId: state.profile.nationalId ?? '',
        mobileNumber: state.profile.phone,
        universityEmail: state.profile.email,
        problemCategory: 'مشكلة تسجيل الدخول',
        affectedSystem: 'UNIWAY',
        problemTitle: 'تعذر تسجيل الدخول',
        problemDescription: 'تظهر رسالة خطأ عند الدخول بالكود الجامعي.',
        priority: 'عالية',
        preferredContactMethod: 'الهاتف',
      );

      expect(state.itRequests.length, initialIT + 1);
      expect(state.studentRequests.length, initialAffairs);
      expect(itReq.id, startsWith('IT-'));
      expect(itReq.status, ITRequestStatus.newRequest);

      final gradSubmission = await state.submitGraduationRequest(
        const GraduationCertificateRequest(
          certificateType: 'شهادة تخرج نهائية',
          certificateLanguage: 'العربية',
          certificateCount: 2,
          fullName: 'أبرام أنور ناجي',
          specialization: 'علوم الحاسب',
          graduationYear: 2026,
          graduationRound: 'الدور الأول',
          mobileNumber: '01012345678',
          nationalId: '30305121234567',
          dateOfBirth: '2003-05-12',
          cumulativeGpa: 3.74,
          overallGrade: 'ممتاز',
          paymentReceiptFile: 'receipt.pdf',
        ),
      );

      expect(state.studentRequests.length, initialAffairs + 1);
      expect(gradSubmission.id, startsWith('GRAD-'));
      expect(gradSubmission.requestKind, 'graduation');
      expect(gradSubmission.formData['certificateCount'], 2);
      state.dispose();
    });
  });

  group('Widget tests for the 3 request forms', () {
    testWidgets('Student Affairs unified form renders common fields & dynamic docs',
        (tester) async {
      final statusReq = studentRequestTypes
          .firstWhere((r) => r.id == 'status-certificate');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StudentRequestRequirementsScreen(
              request: statusReq,
              profile: MockSeedData.studentProfile,
              onBack: () {},
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('البيانات الأساسية للطلب'), findsOneWidget);
      expect(find.text('نوع الطلب'), findsOneWidget);
      expect(find.text('اسم الطالب'), findsOneWidget);
      expect(find.text('الرقم القومي'), findsOneWidget);
      expect(find.text('تاريخ الميلاد'), findsOneWidget);
      expect(find.text('رقم الموبايل'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('صورة من شهادة الثانوية العامة'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('صورة من شهادة الثانوية العامة'), findsOneWidget);
    });

    testWidgets('IT Request form renders required fields and enables submit when filled',
        (tester) async {
      ITSupportRequest? created;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ITRequestFormScreen(
              profile: MockSeedData.studentProfile,
              onBack: () {},
              onSubmit: ({
                required studentName,
                required universityId,
                required nationalId,
                required mobileNumber,
                required universityEmail,
                required problemCategory,
                required affectedSystem,
                required problemTitle,
                required problemDescription,
                required priority,
                required preferredContactMethod,
                attachmentFileName,
              }) async {
                created = ITSupportRequest(
                  id: 'IT-TEST-1',
                  studentName: studentName,
                  universityId: universityId,
                  nationalId: nationalId,
                  mobileNumber: mobileNumber,
                  universityEmail: universityEmail,
                  problemCategory: problemCategory,
                  affectedSystem: affectedSystem,
                  problemTitle: problemTitle,
                  problemDescription: problemDescription,
                  priority: priority,
                  preferredContactMethod: preferredContactMethod,
                  createdAt: '29/12/2026',
                );
                return created!;
              },
            ),
          ),
        ),
      );

      expect(find.text('طلب دعم فني (IT)'), findsOneWidget);
      final submitFinder =
          find.widgetWithText(ElevatedButton, 'إرسال طلب IT');
      expect(tester.widget<ElevatedButton>(submitFinder).onPressed, isNull);

      await tester.scrollUntilVisible(
        find.text('عنوان المشكلة'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'مثال: عدم القدرة على تسجيل الدخول'),
        'مشكلة في البريد',
      );
      await tester.enterText(
        find.widgetWithText(
          TextField,
          'اشرح المشكلة بالتفصيل ومتى ظهرت ورسالة الخطأ إن وجدت...',
        ),
        'لا أستطيع استقبال رسائل الجامعة على البريد الجامعي.',
      );
      await tester.pump();
      expect(tester.widget<ElevatedButton>(submitFinder).onPressed, isNotNull);
    });

    testWidgets('Graduation screen gates ineligible students and shows 12 fields when eligible',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GraduationScreen(
              creditHoursEligible: false,
              profile: MockSeedData.studentProfile,
              onBack: () {},
            ),
          ),
        ),
      );

      expect(
        find.textContaining('غير مؤهل لاستخراج شهادة التخرج حاليًا'),
        findsOneWidget,
      );
      expect(find.text('إرسال الطلب'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GraduationScreen(
              creditHoursEligible: true,
              profile: MockSeedData.studentProfile,
              onBack: () {},
            ),
          ),
        ),
      );

      expect(find.text('مؤهل لاستخراج شهادة التخرج'), findsOneWidget);
      expect(find.text('نوع الشهادة'), findsOneWidget);
      expect(find.text('لغة الشهادة'), findsOneWidget);
      expect(find.text('عدد الشهادات'), findsOneWidget);
      expect(find.text('التخصص'), findsOneWidget);
    });

    testWidgets('Portal separates Affairs/Graduation and IT tabs cleanly',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StudentAffairsPortalScreen(
              onNav: (_) {},
              submissions: MockSeedData.studentSubmissions,
              itRequests: MockSeedData.itSupportRequests,
            ),
          ),
        ),
      );

      expect(find.text('طلب بيان حالة'), findsOneWidget);
      await tester.tap(find.textContaining('طلبات IT'));
      await tester.pumpAndSettle();
      expect(find.text('عدم ظهور درجة مقرر الشبكات'), findsOneWidget);
    });
  });
}
