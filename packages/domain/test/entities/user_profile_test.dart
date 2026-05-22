import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('UserProfile', () {
    test('creates user profile with required fields', () {
      final user = UserProfile(
        id: '1',
        email: 'test@example.com',
        nombre: 'Juan',
      );

      expect(user.id, '1');
      expect(user.email, 'test@example.com');
      expect(user.nombre, 'Juan');
      expect(user.fotoUrl, isNull);
    });

    test('creates user profile with all fields', () {
      final user = UserProfile(
        id: '1',
        email: 'test@example.com',
        nombre: 'Juan',
        fotoUrl: 'https://example.com/photo.jpg',
      );

      expect(user.fotoUrl, 'https://example.com/photo.jpg');
    });

    test('Equatable props are correct', () {
      final user1 = UserProfile(
        id: '1',
        email: 'test@example.com',
        nombre: 'Juan',
      );
      final user2 = UserProfile(
        id: '1',
        email: 'test@example.com',
        nombre: 'Juan',
      );

      expect(user1, equals(user2));
    });

    test('Equatable props differ', () {
      final user1 = UserProfile(
        id: '1',
        email: 'test@example.com',
        nombre: 'Juan',
      );
      final user2 = UserProfile(
        id: '2',
        email: 'other@example.com',
        nombre: 'Pedro',
      );

      expect(user1, isNot(equals(user2)));
    });

    test('copyWith updates only specified fields', () {
      final user = UserProfile(
        id: '1',
        email: 'test@example.com',
        nombre: 'Juan',
      );

      final updated = user.copyWith(nombre: 'Juan Carlos');

      expect(updated.id, '1');
      expect(updated.email, 'test@example.com');
      expect(updated.nombre, 'Juan Carlos');
    });
  });
}
