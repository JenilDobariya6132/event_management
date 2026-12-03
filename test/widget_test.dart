// test/widget_test.dart
// Smoke test - verifies the app widget tree can be built.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:event/main.dart';

void main() {
  testWidgets('RoyalWeddingApp smoke test', (WidgetTester tester) async {
    // The widget tree builds AuthProvider, which reads SharedPreferences.
    SharedPreferences.setMockInitialValues({});

    // Once the splash timer fires the app shows OnboardingScreen, whose
    // Image.network widgets cannot load because the test binding stubs every
    // HTTP request to status 400. That is unrelated to what this smoke test
    // verifies (that the widget tree builds), so ignore image-load errors only.
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exception is NetworkImageLoadException) return;
      originalOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = originalOnError);

    await tester.pumpWidget(const RoyalWeddingApp());
    expect(find.byType(RoyalWeddingApp), findsOneWidget);

    // Let the splash screen's delayed navigation timer fire, otherwise the
    // test reports a timer still pending after the widget tree is disposed.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
