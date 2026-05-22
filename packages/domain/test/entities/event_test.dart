import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('Event', () {
    test('creates event with required fields', () {
      final event = Event(
        id: '1',
        nombre: 'Fiesta',
        fecha: DateTime(2026, 6, 15),
        creadorId: 'user1',
      );

      expect(event.id, '1');
      expect(event.nombre, 'Fiesta');
      expect(event.fecha, DateTime(2026, 6, 15));
      expect(event.creadorId, 'user1');
      expect(event.descripcion, isNull);
      expect(event.invitedUserIds, isEmpty);
      expect(event.todoElDia, false);
      expect(event.notificarAntes, 0);
    });

    test('Equatable props are correct', () {
      final event1 = Event(
        id: '1',
        nombre: 'Fiesta',
        fecha: DateTime(2026, 6, 15),
        creadorId: 'user1',
      );
      final event2 = Event(
        id: '1',
        nombre: 'Fiesta',
        fecha: DateTime(2026, 6, 15),
        creadorId: 'user1',
      );

      expect(event1, equals(event2));
    });

    test('Equatable props differ', () {
      final event1 = Event(
        id: '1',
        nombre: 'Fiesta',
        fecha: DateTime(2026, 6, 15),
        creadorId: 'user1',
      );
      final event2 = Event(
        id: '2',
        nombre: 'Reunión',
        fecha: DateTime(2026, 6, 20),
        creadorId: 'user2',
      );

      expect(event1, isNot(equals(event2)));
    });

    test('copyWith updates only specified fields', () {
      final event = Event(
        id: '1',
        nombre: 'Fiesta',
        fecha: DateTime(2026, 6, 15),
        creadorId: 'user1',
      );

      final updated = event.copyWith(nombre: 'Fiesta actualizada');

      expect(updated.id, '1');
      expect(updated.nombre, 'Fiesta actualizada');
      expect(updated.fecha, DateTime(2026, 6, 15));
      expect(updated.creadorId, 'user1');
    });

    test('copyWith works with all fields', () {
      final event = Event(
        id: '1',
        nombre: 'Fiesta',
        fecha: DateTime(2026, 6, 15),
        creadorId: 'user1',
      );

      final updated = event.copyWith(
        id: '2',
        nombre: 'Nuevo',
        descripcion: 'Desc',
        fecha: DateTime(2026, 7, 1),
        hora: DateTime(2026, 7, 1, 18, 0),
        creadorId: 'user2',
        invitedUserIds: ['u1', 'u2'],
        invitedGroupIds: ['g1'],
        ubicacion: 'Casa',
        color: '#ff0000',
        fechaFin: DateTime(2026, 7, 2),
        todoElDia: true,
        notificarAntes: 30,
      );

      expect(updated.id, '2');
      expect(updated.nombre, 'Nuevo');
      expect(updated.descripcion, 'Desc');
      expect(updated.hora, DateTime(2026, 7, 1, 18, 0));
      expect(updated.invitedUserIds, ['u1', 'u2']);
      expect(updated.invitedGroupIds, ['g1']);
      expect(updated.ubicacion, 'Casa');
      expect(updated.color, '#ff0000');
      expect(updated.fechaFin, DateTime(2026, 7, 2));
      expect(updated.todoElDia, true);
      expect(updated.notificarAntes, 30);
    });
  });

  group('EventList', () {
    test('creates with events', () {
      final events = [
        Event(
          id: '1',
          nombre: 'Fiesta',
          fecha: DateTime(2026, 6, 15),
          creadorId: 'user1',
        ),
      ];
      final list = EventList(events);

      expect(list.events, hasLength(1));
      expect(list.events.first.nombre, 'Fiesta');
    });
  });
}
