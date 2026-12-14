import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:injectable/injectable.dart';

import '../datasources/local/event_local_datasource.dart';
import '../datasources/remote/event_remote_datasource.dart';
import '../models/event_model.dart';

@LazySingleton()
class EventRepository {
  EventRepository({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final EventRemoteDataSource remoteDataSource;
  final EventLocalDataSource localDataSource;

  Future<Either<CreateEventFailure, Event>> createEvent(
    CreateEventParams params,
  ) async {
    try {
      final event = EventModel(
        id: '',
        nombre: params.nombre,
        descripcion: params.descripcion,
        fecha: params.fecha,
        hora: params.hora,
        creadorId: params.creadorId,
        invitedUserIds: params.invitedUserIds,
        invitedGroupIds: params.invitedGroupIds,
        ubicacion: params.ubicacion,
        color: params.color,
        fechaFin: params.fechaFin,
        todoElDia: params.todoElDia,
        notificarAntes: params.notificarAntes,
      );
      final created = await remoteDataSource.createEvent(event);
      return Right(created.toEntity());
    } catch (e) {
      return Left(const CreateEventFailure());
    }
  }

  Future<Either<GetUpcomingEventsFailure, EventList>>
      getUpcomingEvents(String userId) async {
    try {
      final events = await remoteDataSource.getUpcomingEvents(userId);
      return Right(EventList(events.map((e) => e.toEntity()).toList()));
    } catch (e) {
      return Left(const GetUpcomingEventsFailure());
    }
  }

  Future<Either<GetCalendarEventsFailure, EventList>> getCalendarEvents(
    String userId,
    GetCalendarEventsParams params,
  ) async {
    try {
      final events = await remoteDataSource.getEventsByMonth(
        userId,
        params.year,
        params.month,
      );
      return Right(EventList(events.map((e) => e.toEntity()).toList()));
    } catch (e) {
      return Left(const GetCalendarEventsFailure());
    }
  }

  Future<Either<UpdateEventFailure, Event>> updateEvent(
    UpdateEventParams params,
  ) async {
    try {
      final model = EventModel.fromEntity(params.event);
      final updated = await remoteDataSource.updateEvent(model);
      return Right(updated.toEntity());
    } catch (e) {
      return Left(const UpdateEventFailure());
    }
  }

  Future<Either<DeleteEventFailure, Event>> deleteEvent(
    DeleteEventParams params,
  ) async {
    try {
      await remoteDataSource.deleteEvent(params.eventId);
      return Right(
        Event(
          id: params.eventId,
          nombre: '',
          fecha: DateTime.now(),
          creadorId: '',
        ),
      );
    } catch (e) {
      return Left(const DeleteEventFailure());
    }
  }

  Future<Either<EventNotFoundFailure, Event>> getEvent(String id) async {
    try {
      final event = await remoteDataSource.getEvent(id);
      return Right(event.toEntity());
    } catch (e) {
      return Left(const EventNotFoundFailure());
    }
  }

  Future<Either<AcceptEventInvitationFailure, Event>> acceptInvitation(
    AcceptEventInvitationParams params,
  ) async {
    try {
      final status = params.accept ? 'accepted' : 'rejected';
      await remoteDataSource.updateInvitationStatus(
        params.eventId,
        params.userId,
        status,
      );
      final event = await remoteDataSource.getEvent(params.eventId);
      return Right(event.toEntity());
    } catch (e) {
      return Left(const AcceptEventInvitationFailure());
    }
  }
}
