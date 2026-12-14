import 'package:cool_bedrock/cool_bedrock.dart';

import '../entities/event.dart';

sealed class EventFailure extends Failure {
  const EventFailure({super.message});

  @override
  List<Object?> get props => [message];
}

final class CreateEventFailure extends EventFailure {
  const CreateEventFailure({super.message});
}

final class InvalidEventDataFailure extends CreateEventFailure {
  const InvalidEventDataFailure() : super(message: 'Datos del evento inválidos');
}

final class PastEventTimeFailure extends CreateEventFailure {
  const PastEventTimeFailure();
}

final class UpdateEventFailure extends EventFailure {
  const UpdateEventFailure() : super(message: 'Error al actualizar evento');
}

final class DeleteEventFailure extends EventFailure {
  const DeleteEventFailure() : super(message: 'Error al eliminar evento');
}

final class EventNotOwnedFailure extends DeleteEventFailure {
  const EventNotOwnedFailure();
}

final class EventNotFoundFailure extends EventFailure {
  const EventNotFoundFailure() : super(message: 'Evento no encontrado');
}

class CreateEventParams extends Params {
  const CreateEventParams({
    required this.nombre,
    required this.fecha,
    this.creadorId = '',
    this.descripcion,
    this.hora,
    this.ubicacion,
    this.color,
    this.fechaFin,
    this.todoElDia = false,
    this.notificarAntes = 0,
    this.invitedUserIds = const [],
    this.invitedGroupIds = const [],
  });

  final String nombre;
  final String? descripcion;
  final DateTime fecha;
  final DateTime? hora;
  final String? ubicacion;
  final String? color;
  final DateTime? fechaFin;
  final bool todoElDia;
  final int notificarAntes;
  final List<String> invitedUserIds;
  final List<String> invitedGroupIds;
  final String creadorId;

  @override
  bool get isValid => nombre.isNotEmpty;

  @override
  List<Object?> get props => [
    nombre,
    descripcion,
    fecha,
    hora,
    ubicacion,
    color,
    fechaFin,
    todoElDia,
    notificarAntes,
    invitedUserIds,
    invitedGroupIds,
    creadorId,
  ];
}

class CreateEventUseCase
    extends UseCase<Event, CreateEventParams, CreateEventFailure> {
  const CreateEventUseCase();

  @override
  CreateEventFailure onInvalidParams() => const InvalidEventDataFailure();

  @override
  Future<Either<CreateEventFailure, Event>> execute(CreateEventParams params) {
    throw UnimplementedError();
  }
}

class GetUpcomingEventsParams extends Params {
  const GetUpcomingEventsParams();

  @override
  bool get isValid => true;

  @override
  List<Object?> get props => [];
}

final class GetUpcomingEventsFailure extends EventFailure {
  const GetUpcomingEventsFailure() : super(message: 'Error al obtener eventos');
}

class GetUpcomingEventsUseCase
    extends UseCase<EventList, GetUpcomingEventsParams, GetUpcomingEventsFailure> {
  const GetUpcomingEventsUseCase();

  @override
  GetUpcomingEventsFailure onInvalidParams() =>
      const GetUpcomingEventsFailure();

  @override
  Future<Either<GetUpcomingEventsFailure, EventList>> execute(
    GetUpcomingEventsParams params,
  ) {
    throw UnimplementedError();
  }
}

class GetCalendarEventsParams extends Params {
  const GetCalendarEventsParams({
    required this.year,
    required this.month,
  });

  final int year;
  final int month;

  @override
  bool get isValid => year > 2000 && month >= 1 && month <= 12;

  @override
  List<Object?> get props => [year, month];
}

final class GetCalendarEventsFailure extends EventFailure {
  const GetCalendarEventsFailure() : super(message: 'Error al obtener eventos');
}

class GetCalendarEventsUseCase
    extends UseCase<EventList, GetCalendarEventsParams, GetCalendarEventsFailure> {
  const GetCalendarEventsUseCase();

  @override
  GetCalendarEventsFailure onInvalidParams() =>
      const GetCalendarEventsFailure();

  @override
  Future<Either<GetCalendarEventsFailure, EventList>> execute(
    GetCalendarEventsParams params,
  ) {
    throw UnimplementedError();
  }
}

class UpdateEventParams extends Params {
  const UpdateEventParams({
    required this.event,
  });

  final Event event;

  @override
  bool get isValid => event.nombre.isNotEmpty;

  @override
  List<Object?> get props => [event];
}

class UpdateEventUseCase
    extends UseCase<Event, UpdateEventParams, UpdateEventFailure> {
  const UpdateEventUseCase();

  @override
  UpdateEventFailure onInvalidParams() => const UpdateEventFailure();

  @override
  Future<Either<UpdateEventFailure, Event>> execute(UpdateEventParams params) {
    throw UnimplementedError();
  }
}

class DeleteEventParams extends Params {
  const DeleteEventParams({
    required this.eventId,
  });

  final String eventId;

  @override
  bool get isValid => eventId.isNotEmpty;

  @override
  List<Object?> get props => [eventId];
}

class DeleteEventUseCase
    extends UseCase<Event, DeleteEventParams, DeleteEventFailure> {
  const DeleteEventUseCase();

  @override
  DeleteEventFailure onInvalidParams() => const DeleteEventFailure();

  @override
  Future<Either<DeleteEventFailure, Event>> execute(DeleteEventParams params) {
    throw UnimplementedError();
  }
}

class AcceptEventInvitationParams extends Params {
  const AcceptEventInvitationParams({
    required this.eventId,
    this.userId = '',
    required this.accept,
  });

  final String eventId;
  final String userId;
  final bool accept;

  @override
  bool get isValid => eventId.isNotEmpty;

  @override
  List<Object?> get props => [eventId, userId, accept];
}

final class AcceptEventInvitationFailure extends EventFailure {
  const AcceptEventInvitationFailure()
      : super(message: 'Error al responder invitación');
}

class AcceptEventInvitationUseCase extends UseCase<
    Event, AcceptEventInvitationParams, AcceptEventInvitationFailure> {
  const AcceptEventInvitationUseCase();

  @override
  AcceptEventInvitationFailure onInvalidParams() =>
      const AcceptEventInvitationFailure();

  @override
  Future<Either<AcceptEventInvitationFailure, Event>> execute(
    AcceptEventInvitationParams params,
  ) {
    throw UnimplementedError();
  }
}

class GetEventByIdParams extends Params {
  const GetEventByIdParams({required this.eventId});

  final String eventId;

  @override
  bool get isValid => eventId.isNotEmpty;

  @override
  List<Object?> get props => [eventId];
}

final class GetEventByIdFailure extends EventFailure {
  const GetEventByIdFailure() : super(message: 'Error al obtener evento');
}

class GetEventByIdUseCase
    extends UseCase<Event, GetEventByIdParams, GetEventByIdFailure> {
  const GetEventByIdUseCase();

  @override
  GetEventByIdFailure onInvalidParams() => const GetEventByIdFailure();

  @override
  Future<Either<GetEventByIdFailure, Event>> execute(
    GetEventByIdParams params,
  ) {
    throw UnimplementedError();
  }
}
