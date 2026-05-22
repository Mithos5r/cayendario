import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:middleware/middleware.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;
  late LoginMiddleware middleware;

  setUp(() {
    mockRepo = MockAuthRepository();
    middleware = LoginMiddleware(authRepository: mockRepo);
  });

  final params = const LoginParams(email: 'test@test.com', password: '123456');
  final user = const UserProfile(id: '1', email: 'test@test.com', nombre: 'Test');

  group('LoginMiddleware', () {
    test('returns UserProfile on success', () async {
      when(() => mockRepo.login(any(), any()))
          .thenAnswer((_) async => Right(user));

      final result = await middleware.execute(params);
      expect(result.isRight(), true);
      result.fold((_) {}, (u) => expect(u.email, 'test@test.com'));
    });

    test('returns AuthFailure on error', () async {
      when(() => mockRepo.login(any(), any()))
          .thenAnswer((_) async => Left(const InvalidCredentialsFailure()));

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });
  });
}
