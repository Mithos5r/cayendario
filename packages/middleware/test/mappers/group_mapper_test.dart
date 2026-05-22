import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:middleware/middleware.dart';

void main() {
  final mapper = GroupMapper();

  final model = GroupModel(
    id: '1',
    nombre: 'Test Group',
    adminId: 'user1',
    codigoInvitacion: 'ABC123',
    fechaCreacion: DateTime(2026, 5, 22),
  );

  group('GroupMapper', () {
    test('toEntity converts model to entity', () {
      final entity = mapper.toEntity(model);
      expect(entity, isA<Group>());
      expect(entity.id, model.id);
      expect(entity.nombre, model.nombre);
    });

    test('toModel converts entity to model', () {
      final entity = model.toEntity();
      final result = mapper.toModel(entity);
      expect(result, isA<GroupModel>());
      expect(result.id, entity.id);
      expect(result.nombre, entity.nombre);
    });
  });
}
