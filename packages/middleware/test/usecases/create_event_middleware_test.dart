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
  late MockAuthRepository mockAuthRepo;
  late CreateEventMiddleware middleware;

  setUpAll(() {
    registerFallbackValue(
      CreateEventParams(nombre: '', fecha: DateTime(2026)),
    );
  });

  setUp(() {
    mockRepo = MockEventRepository();
    mockAuthRepo = MockAuthRepository();
    middleware = CreateEventMiddleware(
      eventRepository: mockRepo,
      authRepository: mockAuthRepo,
    );
  });

  final params = CreateEventParams(
    nombre: 'Test Event',
    fecha: DateTime(2026, 6, 15),
  );
  final event = Event(
    id: '1',
    nombre: 'Test Event',
    fecha: DateTime(2026, 6, 15),
    creadorId: 'user1',
  );

  group('CreateEventMiddleware', () {
    test('returns Event on success', () async {
      when(() => mockAuthRepo.getCurrentUser()).thenAnswer(
        (_) async => Right(
          const UserProfile(id: 'user1', email: 'test@test.com', nombre: 'Test'),
        ),
      );
      when(() => mockRepo.createEvent(any()))
          .thenAnswer((_) async => Right(event));

      final result = await middleware.execute(params);
      expect(result.isRight(), true);
    });

    test('returns CreateEventFailure on error', () async {
      when(() => mockAuthRepo.getCurrentUser()).thenAnswer(
        (_) async => Right(
          const UserProfile(id: 'user1', email: 'test@test.com', nombre: 'Test'),
        ),
      );
      when(() => mockRepo.createEvent(any()))
          .thenAnswer((_) async => Left(const CreateEventFailure()));

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });

    test('returns CreateEventFailure when getCurrentUser fails', () async {
      when(() => mockAuthRepo.getCurrentUser()).thenAnswer(
        (_) async => Left(const GetCurrentUserFailure()),
      );

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });
  });
}
