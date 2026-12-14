import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: DeleteEventUseCase)
class DeleteEventMiddleware extends DeleteEventUseCase {
  DeleteEventMiddleware({
    required this.eventRepository,
    required this.authRepository,
  });

  final EventRepository eventRepository;
  final AuthRepository authRepository;

  @override
  Future<Either<DeleteEventFailure, Event>> execute(
    DeleteEventParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();
    return userResult.fold(
      (failure) => Left(const DeleteEventFailure()),
      (user) async {
        final eventResult = await eventRepository.getEvent(params.eventId);
        return eventResult.fold(
          (failure) => Left(const DeleteEventFailure()),
          (event) {
            if (event.creadorId != user.id) {
              return Left(const EventNotOwnedFailure());
            }
            return eventRepository.deleteEvent(params);
          },
        );
      },
    );
  }
}
