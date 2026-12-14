import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:middleware/middleware.dart';

class MockGroupRepository extends Mock implements GroupRepository {}
class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockGroupRepository mockRepo;
  late MockAuthRepository mockAuthRepo;
  late CreateGroupMiddleware middleware;

  setUpAll(() {
    registerFallbackValue(const CreateGroupParams(nombre: ''));
  });

  setUp(() {
    mockRepo = MockGroupRepository();
    mockAuthRepo = MockAuthRepository();
    middleware = CreateGroupMiddleware(
      groupRepository: mockRepo,
      authRepository: mockAuthRepo,
    );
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
      when(() => mockAuthRepo.getCurrentUser()).thenAnswer(
        (_) async => Right(
          const UserProfile(id: 'user1', email: 'test@test.com', nombre: 'Test'),
        ),
      );
      when(() => mockRepo.createGroup(any()))
          .thenAnswer((_) async => Right(groupEntity));

      final result = await middleware.execute(params);
      expect(result.isRight(), true);
    });

    test('returns CreateGroupFailure on error', () async {
      when(() => mockAuthRepo.getCurrentUser()).thenAnswer(
        (_) async => Right(
          const UserProfile(id: 'user1', email: 'test@test.com', nombre: 'Test'),
        ),
      );
      when(() => mockRepo.createGroup(any()))
          .thenAnswer((_) async => Left(const CreateGroupFailure()));

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });

    test('returns CreateGroupFailure when getCurrentUser fails', () async {
      when(() => mockAuthRepo.getCurrentUser()).thenAnswer(
        (_) async => Left(const GetCurrentUserFailure()),
      );

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });
  });
}
