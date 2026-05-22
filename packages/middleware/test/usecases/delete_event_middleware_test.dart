import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:middleware/middleware.dart';

class MockEventRepository extends Mock implements EventRepository {}

void main() {
  late MockEventRepository mockRepo;
  late DeleteEventMiddleware middleware;

  setUpAll(() {
    registerFallbackValue(const DeleteEventParams(eventId: ''));
  });

  setUp(() {
    mockRepo = MockEventRepository();
    middleware = DeleteEventMiddleware(eventRepository: mockRepo);
  });

  final params = DeleteEventParams(eventId: '1');
  final event = Event(
    id: '1',
    nombre: '',
    fecha: DateTime.now(),
    creadorId: '',
  );

  group('DeleteEventMiddleware', () {
    test('returns Event on success', () async {
      when(() => mockRepo.deleteEvent(any()))
          .thenAnswer((_) async => Right(event));

      final result = await middleware.execute(params);
      expect(result.isRight(), true);
    });

    test('returns DeleteEventFailure on error', () async {
      when(() => mockRepo.deleteEvent(any()))
          .thenAnswer((_) async => Left(const DeleteEventFailure()));

      final result = await middleware.execute(params);
      expect(result.isLeft(), true);
    });
  });
}
