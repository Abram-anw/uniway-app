import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_university_services/screens/student/home_screen.dart';

void main() {
  testWidgets('quick request actions navigate to their direct flows',
      (tester) async {
    final destinations = <String>[];
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeScreen(
            onNav: destinations.add,
          ),
        ),
      ),
    );

    await tester.tap(find.text('طلب شهادة'));
    await tester.tap(find.text('التظلم من\nالدرجة'));

    expect(destinations, ['quick-graduation', 'quick-appeal']);
  });
}
