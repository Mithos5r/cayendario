import 'package:dashboard/dashboard.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget createTestApp() {
  return ProviderScope(
    overrides: [
      upcomingEventsProvider.overrideWith(
        (ref) async => const EventList([]),
      ),
      myGroupsProvider.overrideWith(
        (ref) async => const GroupList([]),
      ),
    ],
    child: const MaterialApp(
      home: DashboardScreen(),
    ),
  );
}

void main() {
  testWidgets('renders section titles', (tester) async {
    await tester.pumpWidget(createTestApp());
    await tester.pumpAndSettle();
    expect(find.text('Próximos eventos'), findsOneWidget);
    expect(find.text('Tus grupos'), findsOneWidget);
    expect(find.text('Calendario'), findsOneWidget);
  });

  testWidgets('shows empty state for events', (tester) async {
    await tester.pumpWidget(createTestApp());
    await tester.pumpAndSettle();
    expect(find.text('No tienes eventos próximos'), findsOneWidget);
  });

  testWidgets('shows empty state for groups', (tester) async {
    await tester.pumpWidget(createTestApp());
    await tester.pumpAndSettle();
    expect(find.text('Todavía no tienes grupos'), findsOneWidget);
  });

  testWidgets('FAB is present', (tester) async {
    await tester.pumpWidget(createTestApp());
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
