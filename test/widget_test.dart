// This is a basic Flutter widget test for the Screen Time Manager app.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:screen_time_manager/main.dart';

void main() {
  testWidgets('Screen Time App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ScreenTimeApp());

    // Verify that the app loads with the home screen by default
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // Verify that the bottom navigation bar is present
    expect(find.byType(BottomNavigationBar), findsOneWidget);

    // Test navigation to Stats screen
    await tester.tap(find.text('Stats'));
    await tester.pump();

    // Verify that we can navigate to the stats screen
    expect(find.text('Usage Statistics'), findsOneWidget);
  });
}
