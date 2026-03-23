import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amigo_pet/splash/presentation/splash_screen.dart';

void main() {
  testWidgets('Smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
