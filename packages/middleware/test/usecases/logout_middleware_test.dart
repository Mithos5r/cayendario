import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:middleware/middleware.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockNotificationRepository extends Mock
    implements NotificationRepository {}

void main() {
  late MockAuthRepository mockAuthRepo;
  late MockNotificationRepository mockNotificationRepo;
  late LogoutMiddleware middleware;

  setUp(() {
    mockAuthRepo = MockAuthRepository();
    mockNotificationRepo = MockNotificationRepository();
    middleware = LogoutMiddleware(
      authRepository: mockAuthRepo,
      notificationRepository: mockNotificationRepo,
      reminderScheduler: const NoopReminderScheduler(),
    );
  });

  final params = const LogoutParams();

  group('LogoutMiddleware', () {
    test('returns UserProfile on success', () async {
      when(() => mockAuthRepo.getCurrentUser()).thenAnswer(
        (_) async => Right(
          const UserProfile(id: 'user1', email: 'test@test.com', nombre: 'Test'),
        ),
      );
      when(() => mockNotificationRepo.removeAllFcmTokensForUser(any()))
          .thenAnswer((_) async => const Right(Success()));
      when(() => mockAuthRepo.logout())
          .thenAnswer((_) async => Right(const UserProfile(id: '', email: '', nombre: '')));

      final result = await middleware.execute(params);
      expect(result.isRight(), true);
    });

    test('returns LogoutFailure on error', () async {
      when(() => mockAuthRepo.getCurrentUser()).thenAnswer(
        (_) async => Right(
          const UserProfile(id: 'user1', email: 'test@test.com', nombre: 'Test'),
        ),
      );
      when(() => mockNotificationRepo.removeAllFcmTokensForUser(any()))
          .thenAnswer((_) async => const Right(Success()));
      when(() => mockAuthRepo.logout())
          .thenAnswer((_) async => Left(const LogoutFailure()));

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });
  });
}