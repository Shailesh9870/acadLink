// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:college_management_system/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the login page title is shown.
    expect(find.text('AcadLink Login'), findsOneWidget);
    expect(find.text('AcadLink - College Management System'), findsOneWidget);

    // Verify buttons are present
    expect(find.text('Admin Login'), findsOneWidget);
    expect(find.text('Student Login'), findsOneWidget);
  });
}
