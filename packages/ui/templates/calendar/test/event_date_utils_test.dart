import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

Set<DateTime> expandEventDates(Event e) {
  final start = DateTime(e.fecha.year, e.fecha.month, e.fecha.day);
  final end = e.fechaFin != null
      ? DateTime(e.fechaFin!.year, e.fechaFin!.month, e.fechaFin!.day)
      : start;
  final dates = <DateTime>{};
  for (var d = DateTime(start.year, start.month, start.day);
      !d.isAfter(end);
      d = DateTime(d.year, d.month, d.day + 1)) {
    dates.add(d);
  }
  return dates;
}

bool eventCoversDate(Event e, DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  final start = DateTime(e.fecha.year, e.fecha.month, e.fecha.day);
  final end = e.fechaFin != null
      ? DateTime(e.fechaFin!.year, e.fechaFin!.month, e.fechaFin!.day)
      : start;
  return !day.isBefore(start) && !day.isAfter(end);
}

void main() {
  group('expandEventDates', () {
    test('single-day event returns one date', () {
      final event = Event(
        id: '1',
        nombre: 'Test',
        fecha: DateTime(2026, 5, 15),
        creadorId: 'u1',
      );
      final dates = expandEventDates(event);
      expect(dates.length, 1);
      expect(dates.contains(DateTime(2026, 5, 15)), true);
    });

    test('multi-day event returns all dates in range', () {
      final event = Event(
        id: '1',
        nombre: 'Test',
        fecha: DateTime(2026, 5, 10),
        fechaFin: DateTime(2026, 5, 12),
        creadorId: 'u1',
      );
      final dates = expandEventDates(event);
      expect(dates.length, 3);
      expect(dates.contains(DateTime(2026, 5, 10)), true);
      expect(dates.contains(DateTime(2026, 5, 11)), true);
      expect(dates.contains(DateTime(2026, 5, 12)), true);
    });

    test('multi-day event spanning month boundary', () {
      final event = Event(
        id: '1',
        nombre: 'Test',
        fecha: DateTime(2026, 5, 30),
        fechaFin: DateTime(2026, 6, 2),
        creadorId: 'u1',
      );
      final dates = expandEventDates(event);
      expect(dates.length, 4);
      expect(dates.contains(DateTime(2026, 5, 30)), true);
      expect(dates.contains(DateTime(2026, 5, 31)), true);
      expect(dates.contains(DateTime(2026, 6, 1)), true);
      expect(dates.contains(DateTime(2026, 6, 2)), true);
    });
  });

  group('eventCoversDate', () {
    test('single-day event covers its date', () {
      final event = Event(
        id: '1',
        nombre: 'Test',
        fecha: DateTime(2026, 5, 15),
        creadorId: 'u1',
      );
      expect(eventCoversDate(event, DateTime(2026, 5, 15)), true);
    });

    test('single-day event does not cover other date', () {
      final event = Event(
        id: '1',
        nombre: 'Test',
        fecha: DateTime(2026, 5, 15),
        creadorId: 'u1',
      );
      expect(eventCoversDate(event, DateTime(2026, 5, 16)), false);
      expect(eventCoversDate(event, DateTime(2026, 5, 14)), false);
    });

    test('multi-day event covers all days in range', () {
      final event = Event(
        id: '1',
        nombre: 'Test',
        fecha: DateTime(2026, 5, 10),
        fechaFin: DateTime(2026, 5, 12),
        creadorId: 'u1',
      );
      expect(eventCoversDate(event, DateTime(2026, 5, 10)), true);
      expect(eventCoversDate(event, DateTime(2026, 5, 11)), true);
      expect(eventCoversDate(event, DateTime(2026, 5, 12)), true);
      expect(eventCoversDate(event, DateTime(2026, 5, 9)), false);
      expect(eventCoversDate(event, DateTime(2026, 5, 13)), false);
    });
  });
}
