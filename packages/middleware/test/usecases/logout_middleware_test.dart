import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:middleware/middleware.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;
  late LogoutMiddleware middleware;

  setUp(() {
    mockRepo = MockAuthRepository();
    middleware = LogoutMiddleware(authRepository: mockRepo);
  });

  final params = const LogoutParams();

  group('LogoutMiddleware', () {
    test('returns UserProfile on success', () async {
      when(() => mockRepo.logout())
          .thenAnswer((_) async => Right(const UserProfile(id: '', email: '', nombre: '')));

      final result = await middleware.execute(params);
      expect(result.isRight(), true);
    });

    test('returns LogoutFailure on error', () async {
      when(() => mockRepo.logout())
          .thenAnswer((_) async => Left(const LogoutFailure()));

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });
  });
}
