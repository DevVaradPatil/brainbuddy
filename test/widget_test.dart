// Basic Flutter widget test for BrainBuddy
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:brainbuddy/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BrainBuddyApp());

    // Verify that the app loads (shows loading or login screen)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
