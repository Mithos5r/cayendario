import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: GetCalendarEventsUseCase)
class GetCalendarEventsMiddleware extends GetCalendarEventsUseCase {
  GetCalendarEventsMiddleware({required this.eventRepository});

  final EventRepository eventRepository;

  @override
  Future<Either<GetCalendarEventsFailure, EventList>> execute(
    GetCalendarEventsParams params,
  ) {
    return eventRepository.getCalendarEvents(params);
  }
}
