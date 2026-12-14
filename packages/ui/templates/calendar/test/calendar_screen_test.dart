import 'package:calendar/calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

Widget createTestApp() {
  return ProviderScope(
    child: const MaterialApp(
      home: CalendarScreen(),
    ),
  );
}

void main() {
  testWidgets('renders current month header', (tester) async {
    await tester.pumpWidget(createTestApp());
    await tester.pump();
    final now = DateTime.now();
    final monthYear = DateFormat('MMMM yyyy').format(now);
    expect(find.text(monthYear), findsOneWidget);
  });

  testWidgets('shows weekday headers', (tester) async {
    await tester.pumpWidget(createTestApp());
    await tester.pump();
    expect(find.text('MO'), findsOneWidget);
    expect(find.text('TU'), findsOneWidget);
    expect(find.text('WE'), findsOneWidget);
    expect(find.text('TH'), findsOneWidget);
    expect(find.text('FR'), findsOneWidget);
    expect(find.text('SA'), findsOneWidget);
    expect(find.text('SU'), findsOneWidget);
  });

  testWidgets('shows today date', (tester) async {
    await tester.pumpWidget(createTestApp());
    await tester.pump();
    expect(find.text('${DateTime.now().day}'), findsOneWidget);
  });
}
