import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: GetUpcomingEventsUseCase)
class GetUpcomingEventsMiddleware extends GetUpcomingEventsUseCase {
  GetUpcomingEventsMiddleware({required this.eventRepository});

  final EventRepository eventRepository;

  @override
  Future<Either<GetUpcomingEventsFailure, EventList>> execute(
    GetUpcomingEventsParams params,
  ) {
    return eventRepository.getUpcomingEvents();
  }
}
