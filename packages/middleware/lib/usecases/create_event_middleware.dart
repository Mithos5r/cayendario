import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CreateEventUseCase)
class CreateEventMiddleware extends CreateEventUseCase {
  CreateEventMiddleware({
    required this.eventRepository,
    required this.authRepository,
  });

  final EventRepository eventRepository;
  final AuthRepository authRepository;

  @override
  Future<Either<CreateEventFailure, Event>> execute(
    CreateEventParams params,
  ) async {
    final now = DateTime.now();
    final eventDate = params.fecha;
    if (eventDate.year == now.year &&
        eventDate.month == now.month &&
        eventDate.day == now.day &&
        params.hora != null &&
        params.hora!.isBefore(now)) {
      return Left(const PastEventTimeFailure());
    }

    final userResult = await authRepository.getCurrentUser();
    return userResult.fold(
      (failure) => Left(const CreateEventFailure()),
      (user) => eventRepository.createEvent(
        CreateEventParams(
          nombre: params.nombre,
          fecha: params.fecha,
          hora: params.hora,
          descripcion: params.descripcion,
          ubicacion: params.ubicacion,
          color: params.color,
          fechaFin: params.fechaFin,
          todoElDia: params.todoElDia,
          notificarAntes: params.notificarAntes,
          invitedUserIds: params.invitedUserIds,
          invitedGroupIds: params.invitedGroupIds,
          creadorId: user.id,
        ),
      ),
    );
  }
}
