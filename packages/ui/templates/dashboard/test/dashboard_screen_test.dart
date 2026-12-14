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
      monthEventsProvider.overrideWith(
        (ref) async => const EventList([]),
      ),
    ],
    child: const MaterialApp(
      home: DashboardScreen(),
    ),
  );
}

Widget createTestAppWithEvents(EventList upcoming, EventList monthEvents) {
  return ProviderScope(
    overrides: [
      upcomingEventsProvider.overrideWith(
        (ref) async => upcoming,
      ),
      myGroupsProvider.overrideWith(
        (ref) async => const GroupList([]),
      ),
      monthEventsProvider.overrideWith(
        (ref) async => monthEvents,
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

  testWidgets('shows upcoming event cards with event name', (tester) async {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    final upcoming = EventList([
      Event(
        id: '1',
        nombre: 'Evento próximo',
        fecha: tomorrow,
        creadorId: 'u1',
      ),
    ]);
    await tester.pumpWidget(
      createTestAppWithEvents(upcoming, const EventList([])),
    );
    await tester.pumpAndSettle();

    expect(find.text('Evento próximo'), findsOneWidget);
    expect(find.text('No tienes eventos próximos'), findsNothing);
  });

  testWidgets('shows upcoming event with multi-day span', (tester) async {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final tomorrow = now.add(const Duration(days: 2));
    final upcoming = EventList([
      Event(
        id: '1',
        nombre: 'Evento en curso',
        fecha: yesterday,
        fechaFin: tomorrow,
        creadorId: 'u1',
      ),
    ]);
    await tester.pumpWidget(
      createTestAppWithEvents(upcoming, const EventList([])),
    );
    await tester.pumpAndSettle();

    expect(find.text('Evento en curso'), findsOneWidget);
  });
}
