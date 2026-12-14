import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: GetUpcomingEventsUseCase)
class GetUpcomingEventsMiddleware extends GetUpcomingEventsUseCase {
  GetUpcomingEventsMiddleware({
    required this.eventRepository,
    required this.authRepository,
  });

  final EventRepository eventRepository;
  final AuthRepository authRepository;

  @override
  Future<Either<GetUpcomingEventsFailure, EventList>> execute(
    GetUpcomingEventsParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();
    return userResult.fold(
      (failure) => Left(const GetUpcomingEventsFailure()),
      (user) => eventRepository.getUpcomingEvents(user.id),
    );
  }
}
