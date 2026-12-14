import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('EventUseCase Params', () {
    group('CreateEventParams', () {
      test('isValid when nombre is not empty', () {
        final params = CreateEventParams(
          nombre: 'Fiesta',
          fecha: DateTime(2026, 6, 15),
        );
        expect(params.isValid, true);
      });

      test('isNotValid when nombre is empty', () {
        final params = CreateEventParams(
          nombre: '',
          fecha: DateTime(2026, 6, 15),
        );
        expect(params.isNotValid, true);
      });

      test('creadorId defaults to empty', () {
        final params = CreateEventParams(
          nombre: 'Fiesta',
          fecha: DateTime(2026, 6, 15),
        );
        expect(params.creadorId, '');
      });

      test('default values', () {
        final params = CreateEventParams(
          nombre: 'Fiesta',
          fecha: DateTime(2026, 6, 15),
        );
        expect(params.todoElDia, false);
        expect(params.notificarAntes, 0);
        expect(params.invitedUserIds, isEmpty);
        expect(params.invitedGroupIds, isEmpty);
      });
    });

    group('GetUpcomingEventsParams', () {
      test('isValid is always true', () {
        final params = GetUpcomingEventsParams();
        expect(params.isValid, true);
      });
    });

    group('GetCalendarEventsParams', () {
      test('isValid with valid year and month', () {
        final params = GetCalendarEventsParams(
          year: 2026,
          month: 6,
        );
        expect(params.isValid, true);
      });

      test('isNotValid when year < 2000', () {
        final params = GetCalendarEventsParams(
          year: 1999,
          month: 6,
        );
        expect(params.isNotValid, true);
      });

      test('isNotValid when month < 1', () {
        final params = GetCalendarEventsParams(
          year: 2026,
          month: 0,
        );
        expect(params.isNotValid, true);
      });

      test('isNotValid when month > 12', () {
        final params = GetCalendarEventsParams(
          year: 2026,
          month: 13,
        );
        expect(params.isNotValid, true);
      });
    });

    group('UpdateEventParams', () {
      test('isValid when event nombre is not empty', () {
        final event = Event(
          id: '1',
          nombre: 'Fiesta',
          fecha: DateTime(2026, 6, 15),
          creadorId: 'user1',
        );
        final params = UpdateEventParams(event: event);
        expect(params.isValid, true);
      });

      test('isNotValid when event nombre is empty', () {
        final event = Event(
          id: '1',
          nombre: '',
          fecha: DateTime(2026, 6, 15),
          creadorId: 'user1',
        );
        final params = UpdateEventParams(event: event);
        expect(params.isNotValid, true);
      });
    });

    group('DeleteEventParams', () {
      test('isValid when eventId is not empty', () {
        final params = DeleteEventParams(eventId: '1');
        expect(params.isValid, true);
      });

      test('isNotValid when eventId is empty', () {
        final params = DeleteEventParams(eventId: '');
        expect(params.isNotValid, true);
      });
    });

    group('AcceptEventInvitationParams', () {
      test('isValid when eventId is not empty', () {
        final params = AcceptEventInvitationParams(
          eventId: '1',
          accept: true,
        );
        expect(params.isValid, true);
      });

      test('isNotValid when eventId is empty', () {
        final params = AcceptEventInvitationParams(
          eventId: '',
          accept: false,
        );
        expect(params.isNotValid, true);
      });

      test('userId defaults to empty', () {
        final params = AcceptEventInvitationParams(
          eventId: '1',
          accept: false,
        );
        expect(params.userId, '');
      });
    });
  });
}
