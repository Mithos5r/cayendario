import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: GetEventByIdUseCase)
class GetEventByIdMiddleware extends GetEventByIdUseCase {
  GetEventByIdMiddleware({required this.eventRepository});

  final EventRepository eventRepository;

  @override
  Future<Either<GetEventByIdFailure, Event>> execute(
    GetEventByIdParams params,
  ) async {
    final result = await eventRepository.getEvent(params.eventId);
    return result.fold(
      (_) => Left(const GetEventByIdFailure()),
      (event) => Right(event),
    );
  }
}
