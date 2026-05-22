import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton()
class UpdateEventMiddleware extends UpdateEventUseCase {
  UpdateEventMiddleware({required this.eventRepository});

  final EventRepository eventRepository;

  @override
  Future<Either<UpdateEventFailure, Event>> execute(UpdateEventParams params) {
    return eventRepository.updateEvent(params);
  }
}
