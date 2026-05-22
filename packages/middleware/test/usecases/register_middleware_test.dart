import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:middleware/middleware.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;
  late RegisterMiddleware middleware;

  setUp(() {
    mockRepo = MockAuthRepository();
    middleware = RegisterMiddleware(authRepository: mockRepo);
  });

  final params = const RegisterParams(
    nombre: 'Test',
    email: 'test@test.com',
    password: '123456',
  );
  final user = const UserProfile(id: '1', email: 'test@test.com', nombre: 'Test');

  group('RegisterMiddleware', () {
    test('returns UserProfile on success', () async {
      when(() => mockRepo.register(any(), any(), any()))
          .thenAnswer((_) async => Right(user));

      final result = await middleware.execute(params);
      expect(result.isRight(), true);
    });

    test('returns AuthFailure on error', () async {
      when(() => mockRepo.register(any(), any(), any()))
          .thenAnswer((_) async => Left(const EmailAlreadyInUseFailure()));

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });
  });
}
