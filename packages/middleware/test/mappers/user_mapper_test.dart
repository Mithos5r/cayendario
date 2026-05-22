import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:middleware/middleware.dart';

void main() {
  final mapper = UserMapper();

  final model = UserModel(
    id: '1',
    email: 'test@test.com',
    nombre: 'Test User',
  );

  group('UserMapper', () {
    test('toEntity converts model to entity', () {
      final entity = mapper.toEntity(model);
      expect(entity, isA<UserProfile>());
      expect(entity.id, model.id);
      expect(entity.nombre, model.nombre);
    });

    test('toModel converts entity to model', () {
      final entity = model.toEntity();
      final result = mapper.toModel(entity);
      expect(result, isA<UserModel>());
      expect(result.id, entity.id);
      expect(result.nombre, entity.nombre);
    });
  });
}
