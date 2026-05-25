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
      home: LoginScreen(),
    ),
  );
}

void main() {
  group('LoginScreen', () {
    testWidgets('renders welcome screen with Cayendario text and subtitle',
        (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Cayendario'), findsOneWidget);
      expect(find.text('Comparte eventos con tus amigos'), findsOneWidget);
    });

    testWidgets('shows GoogleSignInButton', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Continuar con Google'), findsOneWidget);
    });

    testWidgets('has O usa email y contraseña link', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('O usa email y contraseña'), findsOneWidget);
    });

    testWidgets('clicking email link shows email form', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.text('O usa email y contraseña'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byKey(const ValueKey('email_form')), findsOneWidget);
      expect(find.text('Iniciar sesión'), findsAtLeastNWidgets(1));
      expect(find.text('Ingresa tu email y contraseña'), findsOneWidget);
    });

    testWidgets('has Regístrate link', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Regístrate'), findsOneWidget);
    });

    testWidgets('has ¿Olvidaste tu contraseña? link', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('¿Olvidaste tu contraseña?'), findsOneWidget);
    });

    testWidgets('empty email and password show validation errors',
        (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.text('O usa email y contraseña'));
      await tester.pump();

      await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
      await tester.pump();

      expect(find.text('Ingresa tu email'), findsOneWidget);
      expect(find.text('Ingresa tu contraseña'), findsOneWidget);
    });

    testWidgets('Volver button returns to welcome screen', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.text('O usa email y contraseña'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('email_form')), findsOneWidget);

      await tester.tap(find.text('Volver'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byKey(const ValueKey('welcome')), findsOneWidget);
    });
  });
}
