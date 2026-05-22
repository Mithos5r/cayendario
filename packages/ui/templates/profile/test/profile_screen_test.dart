import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/profile.dart';

final _testUser = UserProfile(
  id: '1',
  email: 'test@test.com',
  nombre: 'Test User',
);

Widget createTestApp() {
  return ProviderScope(
    overrides: [
      currentUserProvider.overrideWith(
        (ref) async => _testUser,
      ),
    ],
    child: const MaterialApp(
      home: ProfileScreen(),
    ),
  );
}

void main() {
  testWidgets('renders menu items and user info', (tester) async {
    await tester.pumpWidget(createTestApp());
    await tester.pumpAndSettle();
    expect(find.text('Editar perfil'), findsOneWidget);
    expect(find.text('Tema'), findsOneWidget);
    expect(find.text('Acerca de'), findsOneWidget);
    expect(find.text('Cerrar sesión'), findsOneWidget);
    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('v1.0.0'), findsOneWidget);
  });
}
