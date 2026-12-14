import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:middleware/middleware.dart';

class MockEventRepository extends Mock implements EventRepository {}
class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockEventRepository mockRepo;
  late MockAuthRepository mockAuth;
  late DeleteEventMiddleware middleware;

  setUpAll(() {
    registerFallbackValue(const DeleteEventParams(eventId: ''));
  });

  setUp(() {
    mockRepo = MockEventRepository();
    mockAuth = MockAuthRepository();
    middleware = DeleteEventMiddleware(
      eventRepository: mockRepo,
      authRepository: mockAuth,
    );
  });

  final params = DeleteEventParams(eventId: '1');
  final authUser = UserProfile(
    id: 'user1',
    email: 'test@test.com',
    nombre: 'Test',
  );
  final event = Event(
    id: '1',
    nombre: '',
    fecha: DateTime.now(),
    creadorId: 'user1',
  );

  group('DeleteEventMiddleware', () {
    test('returns Event on success when user is creator', () async {
      when(() => mockAuth.getCurrentUser())
          .thenAnswer((_) async => Right(authUser));
      when(() => mockRepo.getEvent(any()))
          .thenAnswer((_) async => Right(event));
      when(() => mockRepo.deleteEvent(any()))
          .thenAnswer((_) async => Right(event));

      final result = await middleware.execute(params);
      expect(result.isRight(), true);
    });

    test('returns DeleteEventFailure when getCurrentUser fails', () async {
      when(() => mockAuth.getCurrentUser())
          .thenAnswer((_) async => Left(const GetCurrentUserFailure()));

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });

    test('returns EventNotOwnedFailure when user is not creator', () async {
      final otherEvent = Event(
        id: '1',
        nombre: '',
        fecha: DateTime.now(),
        creadorId: 'otherUser',
      );
      when(() => mockAuth.getCurrentUser())
          .thenAnswer((_) async => Right(authUser));
      when(() => mockRepo.getEvent(any()))
          .thenAnswer((_) async => Right(otherEvent));

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
      expect(result.fold((l) => l, (r) => null), isA<EventNotOwnedFailure>());
    });

    test('returns DeleteEventFailure on repository error', () async {
      when(() => mockAuth.getCurrentUser())
          .thenAnswer((_) async => Right(authUser));
      when(() => mockRepo.getEvent(any()))
          .thenAnswer((_) async => Right(event));
      when(() => mockRepo.deleteEvent(any()))
          .thenAnswer((_) async => Left(const DeleteEventFailure()));

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });
  });
}
