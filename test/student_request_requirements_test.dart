import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_university_services/models/student_request.dart';
import 'package:smart_university_services/screens/student/documents_screen.dart';
import 'package:smart_university_services/screens/student/student_requests_flow.dart';

void main() {
  testWidgets('documents appeal opens the student affairs request',
      (tester) async {
    final destinations = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DocumentsScreen(onNav: destinations.add),
        ),
      ),
    );

    await tester.tap(find.text('طلب تظلم'));
    expect(destinations, ['grade-appeal-request']);
  });

  testWidgets('grade appeal shows paper steps without requiring uploads',
      (tester) async {
    final request = studentRequestTypes
        .firstWhere((request) => request.id == 'grade-appeal-request');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StudentRequestRequirementsScreen(
            request: request,
            onBack: () {},
            onSubmitted: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('طلب تظلم'), findsOneWidget);
    expect(find.text('سحب استمارة من غرفة الـ IT'), findsOneWidget);
    expect(find.text('تسليمها لشئون الطلاب'), findsOneWidget);
    expect(find.text('هذا الطلب يتم ورقيًا، اتبع الخطوات أعلاه.'),
        findsOneWidget);
    expect(find.text('رفع الملف'), findsNothing);
    expect(find.text('إرسال الطلب'), findsNothing);
  });
}
