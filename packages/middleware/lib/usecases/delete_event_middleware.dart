import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: DeleteEventUseCase)
class DeleteEventMiddleware extends DeleteEventUseCase {
  DeleteEventMiddleware({required this.eventRepository});

  final EventRepository eventRepository;

  @override
  Future<Either<DeleteEventFailure, Event>> execute(DeleteEventParams params) {
    return eventRepository.deleteEvent(params);
  }
}
