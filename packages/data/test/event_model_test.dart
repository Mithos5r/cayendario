import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EventModel', () {
    group('== and hashCode', () {
      test('two models with same id are equal', () {
        final a = EventModel(id: '1', nombre: 'A', fecha: DateTime(2026, 1, 1), creadorId: 'u1');
        final b = EventModel(id: '1', nombre: 'B', fecha: DateTime(2026, 6, 15), creadorId: 'u2');
        expect(a == b, true);
        expect(a.hashCode, b.hashCode);
      });

      test('two models with different id are not equal', () {
        final a = EventModel(id: '1', nombre: 'A', fecha: DateTime(2026, 1, 1), creadorId: 'u1');
        final b = EventModel(id: '2', nombre: 'A', fecha: DateTime(2026, 1, 1), creadorId: 'u1');
        expect(a == b, false);
      });

      test('Set deduplicates by id', () {
        final events = <EventModel>{
          EventModel(id: '1', nombre: 'A', fecha: DateTime(2026, 1, 1), creadorId: 'u1'),
          EventModel(id: '1', nombre: 'B', fecha: DateTime(2026, 6, 15), creadorId: 'u2'),
          EventModel(id: '2', nombre: 'C', fecha: DateTime(2026, 3, 10), creadorId: 'u1'),
        };
        expect(events.length, 2);
      });
    });

    group('fromEntity / toEntity', () {
      test('toEntity produces Event with same fields', () {
        final model = EventModel(
          id: '1',
          nombre: 'Test',
          descripcion: 'Desc',
          fecha: DateTime(2026, 6, 15),
          hora: DateTime(2026, 6, 15, 10, 30),
          creadorId: 'u1',
          invitedUserIds: ['u2', 'u3'],
          invitedGroupIds: ['g1'],
          ubicacion: 'Madrid',
          color: 'FF5733',
          fechaFin: DateTime(2026, 6, 16),
          todoElDia: false,
          notificarAntes: 30,
        );
        final entity = model.toEntity();
        expect(entity.id, model.id);
        expect(entity.nombre, model.nombre);
        expect(entity.descripcion, model.descripcion);
        expect(entity.fecha, model.fecha);
        expect(entity.hora, model.hora);
        expect(entity.creadorId, model.creadorId);
        expect(entity.invitedUserIds, model.invitedUserIds);
        expect(entity.invitedGroupIds, model.invitedGroupIds);
        expect(entity.ubicacion, model.ubicacion);
        expect(entity.color, model.color);
        expect(entity.fechaFin, model.fechaFin);
        expect(entity.todoElDia, model.todoElDia);
        expect(entity.notificarAntes, model.notificarAntes);
      });

      test('fromEntity produces model with same fields', () {
        final entity = Event(
          id: '1',
          nombre: 'Test',
          descripcion: 'Desc',
          fecha: DateTime(2026, 6, 15),
          hora: DateTime(2026, 6, 15, 10, 30),
          creadorId: 'u1',
          invitedUserIds: ['u2'],
          invitedGroupIds: ['g1'],
          ubicacion: 'Madrid',
          color: 'FF5733',
          fechaFin: DateTime(2026, 6, 16),
          todoElDia: false,
          notificarAntes: 30,
        );
        final model = EventModel.fromEntity(entity);
        expect(model.id, entity.id);
        expect(model.nombre, entity.nombre);
        expect(model.descripcion, entity.descripcion);
        expect(model.fecha, entity.fecha);
        expect(model.hora, entity.hora);
        expect(model.creadorId, entity.creadorId);
        expect(model.invitedUserIds, entity.invitedUserIds);
        expect(model.invitedGroupIds, entity.invitedGroupIds);
        expect(model.ubicacion, entity.ubicacion);
        expect(model.color, entity.color);
        expect(model.fechaFin, entity.fechaFin);
        expect(model.todoElDia, entity.todoElDia);
        expect(model.notificarAntes, entity.notificarAntes);
      });
    });
  });
}
