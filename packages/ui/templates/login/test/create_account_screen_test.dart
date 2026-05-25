import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login/login.dart';

Widget createTestWidget() {
  return ProviderScope(
    overrides: [
      authNotifierProvider.overrideWith((ref) => AuthNotifier()),
    ],
    child: MaterialApp(
      home: CreateAccountScreen(),
    ),
  );
}

void main() {
  group('CreateAccountScreen', () {
    testWidgets('renders Create Account title and subtitle', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Fill in the form to create your account'),
          findsOneWidget);
    });

    testWidgets('shows all form fields', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Nombre'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm Password'), findsOneWidget);
    });

    testWidgets('has Sign Up button', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Sign Up'), findsOneWidget);
    });

    testWidgets('has Already have an account Sign In link', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Already have an account? '), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('empty name shows validation error', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.widgetWithText(FilledButton, 'Sign Up'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your name'), findsOneWidget);
    });

    testWidgets('empty email shows validation error', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.widgetWithText(FilledButton, 'Sign Up'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your email'), findsOneWidget);
    });

    testWidgets('empty password shows validation error', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.widgetWithText(FilledButton, 'Sign Up'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a password'), findsOneWidget);
    });
  });
}
