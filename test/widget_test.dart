// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:video1/main.dart';

void main() {
  testWidgets('Module list screen shows empty state', (
    WidgetTester tester,
  ) async {
    // Build the app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    // The luxury app bar title is shown on the module list screen.
    expect(find.text('Module Library'), findsOneWidget);
  });

  testWidgets('Carousel slider shows featured slides on home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    // The carousel sits above the empty state, even with no modules.
    expect(find.text('Featured Lessons'), findsOneWidget);
    expect(find.text('Learn anywhere, anytime'), findsOneWidget);
    expect(find.text('No modules yet'), findsOneWidget);
  });
}
