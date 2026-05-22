import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:middleware/middleware.dart';

void main() {
  final mapper = EventMapper();

  final model = EventModel(
    id: '1',
    nombre: 'Test Event',
    fecha: DateTime(2026, 6, 15),
    creadorId: 'user1',
  );

  group('EventMapper', () {
    test('toEntity converts model to entity', () {
      final entity = mapper.toEntity(model);
      expect(entity, isA<Event>());
      expect(entity.id, model.id);
      expect(entity.nombre, model.nombre);
    });

    test('toModel converts entity to model', () {
      final entity = model.toEntity();
      final result = mapper.toModel(entity);
      expect(result, isA<EventModel>());
      expect(result.id, entity.id);
      expect(result.nombre, entity.nombre);
    });
  });
}
