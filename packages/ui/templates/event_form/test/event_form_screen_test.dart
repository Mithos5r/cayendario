import 'package:event_form/event_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders create event form', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: EventFormScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Crear evento'), findsAtLeastNWidgets(1));
    expect(find.text('Nombre del evento'), findsOneWidget);
    expect(find.text('Fecha'), findsOneWidget);
    expect(find.text('Hora'), findsOneWidget);
    expect(find.text('Todo el día'), findsOneWidget);
    expect(find.text('Invitar personas'), findsOneWidget);
    expect(find.text('Invitar grupos'), findsOneWidget);
    expect(find.text('Más opciones'), findsOneWidget);
  });

  testWidgets('expands more options and shows fields', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: EventFormScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Más opciones'));
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump();
    expect(find.text('Descripción'), findsOneWidget);
    expect(find.text('Ubicación'), findsOneWidget);
    expect(find.text('Color'), findsOneWidget);
    expect(find.text('Notificar antes'), findsOneWidget);
  });

  testWidgets('shows Crear evento button', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: EventFormScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Crear evento'), findsAtLeastNWidgets(1));
  });
}
