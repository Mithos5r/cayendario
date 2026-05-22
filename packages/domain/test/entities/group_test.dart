import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('Group', () {
    test('creates group with required fields', () {
      final group = Group(
        id: '1',
        nombre: 'Amigos',
        adminId: 'user1',
        codigoInvitacion: 'ABC123',
        fechaCreacion: DateTime(2026, 1, 1),
      );

      expect(group.id, '1');
      expect(group.nombre, 'Amigos');
      expect(group.adminId, 'user1');
      expect(group.codigoInvitacion, 'ABC123');
      expect(group.memberIds, isEmpty);
    });

    test('Equatable props are correct', () {
      final group1 = Group(
        id: '1',
        nombre: 'Amigos',
        adminId: 'user1',
        codigoInvitacion: 'ABC123',
        fechaCreacion: DateTime(2026, 1, 1),
      );
      final group2 = Group(
        id: '1',
        nombre: 'Amigos',
        adminId: 'user1',
        codigoInvitacion: 'ABC123',
        fechaCreacion: DateTime(2026, 1, 1),
      );

      expect(group1, equals(group2));
    });

    test('Equatable props differ', () {
      final group1 = Group(
        id: '1',
        nombre: 'Amigos',
        adminId: 'user1',
        codigoInvitacion: 'ABC123',
        fechaCreacion: DateTime(2026, 1, 1),
      );
      final group2 = Group(
        id: '2',
        nombre: 'Familia',
        adminId: 'user2',
        codigoInvitacion: 'XYZ789',
        fechaCreacion: DateTime(2026, 2, 1),
      );

      expect(group1, isNot(equals(group2)));
    });

    test('copyWith updates only specified fields', () {
      final group = Group(
        id: '1',
        nombre: 'Amigos',
        adminId: 'user1',
        codigoInvitacion: 'ABC123',
        fechaCreacion: DateTime(2026, 1, 1),
      );

      final updated = group.copyWith(nombre: 'Mejores amigos');

      expect(updated.id, '1');
      expect(updated.nombre, 'Mejores amigos');
      expect(updated.adminId, 'user1');
    });

    test('copyWith works with all fields', () {
      final group = Group(
        id: '1',
        nombre: 'Amigos',
        adminId: 'user1',
        codigoInvitacion: 'ABC123',
        fechaCreacion: DateTime(2026, 1, 1),
      );

      final updated = group.copyWith(
        id: '2',
        nombre: 'Familia',
        descripcion: 'Grupo familiar',
        fotoUrl: 'https://example.com/foto.jpg',
        adminId: 'user2',
        memberIds: ['u1', 'u2'],
        color: '#00ff00',
        codigoInvitacion: 'XYZ789',
        fechaCreacion: DateTime(2026, 2, 1),
      );

      expect(updated.id, '2');
      expect(updated.nombre, 'Familia');
      expect(updated.descripcion, 'Grupo familiar');
      expect(updated.fotoUrl, 'https://example.com/foto.jpg');
      expect(updated.adminId, 'user2');
      expect(updated.memberIds, ['u1', 'u2']);
      expect(updated.color, '#00ff00');
      expect(updated.codigoInvitacion, 'XYZ789');
      expect(updated.fechaCreacion, DateTime(2026, 2, 1));
    });
  });

  group('GroupList', () {
    test('creates with groups', () {
      final groups = [
        Group(
          id: '1',
          nombre: 'Amigos',
          adminId: 'user1',
          codigoInvitacion: 'ABC123',
          fechaCreacion: DateTime(2026, 1, 1),
        ),
      ];
      final list = GroupList(groups);

      expect(list.groups, hasLength(1));
      expect(list.groups.first.nombre, 'Amigos');
    });
  });
}
