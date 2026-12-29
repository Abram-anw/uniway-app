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

  testWidgets('grade appeal uses the digital student affairs form',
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

    expect(find.text('طلب تظلم'), findsWidgets);
    expect(find.text('نموذج طلبات شئون الطلاب الموحّد'), findsOneWidget);
    expect(find.text('إرسال الطلب'), findsOneWidget);
  });
}
