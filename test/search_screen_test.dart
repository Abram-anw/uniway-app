import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_university_services/models/student_request.dart';
import 'package:smart_university_services/screens/student/search_screen.dart';

void main() {
  testWidgets('search includes affairs requests and home announcements',
      (tester) async {
    StudentRequestType? selectedRequest;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchScreen(
            onSelectRequest: (request) => selectedRequest = request,
          ),
        ),
      ),
    );

    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'طلب تظلم');
    await tester.pumpAndSettle();
    await tester.tap(find.text('طلب تظلم').last);
    expect(selectedRequest?.id, 'grade-appeal-request');

    await tester.enterText(searchField, 'طلب بيان حالة');
    await tester.pumpAndSettle();
    await tester.tap(find.text('طلب بيان حالة').last);
    expect(selectedRequest?.id, 'status-certificate');

    await tester.enterText(searchField, 'آخر موعد للتظلم');
    await tester.pumpAndSettle();
    expect(find.text('آخر موعد للتظلم من درجات الاختبار النهائي'),
        findsOneWidget);

    await tester.enterText(searchField, 'ذكرني');
    await tester.pumpAndSettle();
    expect(find.text('لا توجد نتائج\nجرّب كلمات بحث مختلفة'), findsOneWidget);
  });
}
