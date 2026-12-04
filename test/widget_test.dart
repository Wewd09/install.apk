import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:needlefull/main.dart';
import 'package:needlefull/screens/login_screen.dart';
import 'package:needlefull/screens/set_password_screen.dart';

void main() {
  testWidgets('Login screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const NeedlefullApp());

    expect(find.text('Needlefull'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('LoginScreen renders standalone', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Needlefull'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('Register opens the email-only registration page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Register with your email'), findsOneWidget);
    expect(find.text('Send verification code'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('Password setup rejects a mismatched confirmation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SetPasswordScreen(
          email: 'person@example.com',
          registrationToken: 'registration-token',
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), 'Secret123');
    await tester.enterText(find.byType(TextField).at(1), 'Different123');
    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('Passwords do not match'), findsOneWidget);
  });
}
