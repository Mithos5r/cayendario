import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: GetCalendarEventsUseCase)
class GetCalendarEventsMiddleware extends GetCalendarEventsUseCase {
  GetCalendarEventsMiddleware({
    required this.eventRepository,
    required this.authRepository,
  });

  final EventRepository eventRepository;
  final AuthRepository authRepository;

  @override
  Future<Either<GetCalendarEventsFailure, EventList>> execute(
    GetCalendarEventsParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();
    return userResult.fold(
      (failure) => Left(const GetCalendarEventsFailure()),
      (user) => eventRepository.getCalendarEvents(user.id, params),
    );
  }
}
