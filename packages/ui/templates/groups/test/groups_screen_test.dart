import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groups/groups.dart';

Widget createTestApp() {
  return ProviderScope(
    overrides: [
      myGroupsProvider.overrideWith(
        (ref) async => const GroupList([]),
      ),
    ],
    child: const MaterialApp(
      home: GroupsScreen(),
    ),
  );
}

void main() {
  testWidgets('shows empty state', (tester) async {
    await tester.pumpWidget(createTestApp());
    await tester.pumpAndSettle();
    expect(find.text('Todavía no tienes grupos'), findsOneWidget);
    expect(find.text('Crear grupo'), findsOneWidget);
  });

  testWidgets('FAB is present', (tester) async {
    await tester.pumpWidget(createTestApp());
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNWidgets(3));
  });
}
