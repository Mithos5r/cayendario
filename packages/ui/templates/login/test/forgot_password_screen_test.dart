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
      home: ForgotPasswordScreen(),
    ),
  );
}

void main() {
  group('ForgotPasswordScreen', () {
    testWidgets('renders Forgot Password title and description',
        (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Forgot Password'), findsOneWidget);
      expect(
        find.text("Enter your email and we'll send you a reset link"),
        findsOneWidget,
      );
    });

    testWidgets('shows email field', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Email'), findsOneWidget);
    });

    testWidgets('has Send Reset Link button', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Send Reset Link'), findsOneWidget);
    });

    testWidgets('has Back to Sign In link', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Back to Sign In'), findsOneWidget);
    });

    testWidgets('empty email shows validation error', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.widgetWithText(FilledButton, 'Send Reset Link'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your email'), findsOneWidget);
    });
  });
}
