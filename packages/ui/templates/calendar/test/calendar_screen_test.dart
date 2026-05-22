import 'package:calendar/calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders current month header', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: const MaterialApp(
          home: CalendarScreen(),
        ),
      ),
    );
    await tester.pump();
    final now = DateTime.now();
    const months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
    ];
    expect(find.text('${months[now.month - 1]} ${now.year}'), findsOneWidget);
  });

  testWidgets('shows weekday headers', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: const MaterialApp(
          home: CalendarScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('DO'), findsOneWidget);
    expect(find.text('LU'), findsOneWidget);
    expect(find.text('MA'), findsOneWidget);
    expect(find.text('MI'), findsOneWidget);
    expect(find.text('JU'), findsOneWidget);
    expect(find.text('VI'), findsOneWidget);
    expect(find.text('SA'), findsOneWidget);
  });

  testWidgets('shows today date', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: const MaterialApp(
          home: CalendarScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('${DateTime.now().day}'), findsOneWidget);
  });
}
