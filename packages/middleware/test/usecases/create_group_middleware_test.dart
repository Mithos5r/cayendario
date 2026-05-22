import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:middleware/middleware.dart';

class MockGroupRepository extends Mock implements GroupRepository {}

void main() {
  late MockGroupRepository mockRepo;
  late CreateGroupMiddleware middleware;

  setUpAll(() {
    registerFallbackValue(const CreateGroupParams(nombre: ''));
  });

  setUp(() {
    mockRepo = MockGroupRepository();
    middleware = CreateGroupMiddleware(groupRepository: mockRepo);
  });

  final params = CreateGroupParams(nombre: 'Test Group');
  final groupEntity = Group(
    id: '1',
    nombre: 'Test Group',
    adminId: 'user1',
    codigoInvitacion: 'ABC123',
    fechaCreacion: DateTime(2026, 5, 22),
  );

  group('CreateGroupMiddleware', () {
    test('returns Group on success', () async {
      when(() => mockRepo.createGroup(any()))
          .thenAnswer((_) async => Right(groupEntity));

      final result = await middleware.execute(params);
      expect(result.isRight(), true);
    });

    test('returns CreateGroupFailure on error', () async {
      when(() => mockRepo.createGroup(any()))
          .thenAnswer((_) async => Left(const CreateGroupFailure()));

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });
  });
}
