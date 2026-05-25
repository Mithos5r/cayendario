import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CreateEventUseCase)
class CreateEventMiddleware extends CreateEventUseCase {
  CreateEventMiddleware({required this.eventRepository});

  final EventRepository eventRepository;

  @override
  Future<Either<CreateEventFailure, Event>> execute(CreateEventParams params) {
    return eventRepository.createEvent(params);
  }
}
