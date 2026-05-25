import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AcceptEventInvitationUseCase)
class AcceptEventInvitationMiddleware extends AcceptEventInvitationUseCase {
  AcceptEventInvitationMiddleware({required this.eventRepository});

  final EventRepository eventRepository;

  @override
  Future<Either<AcceptEventInvitationFailure, Event>> execute(
    AcceptEventInvitationParams params,
  ) {
    return eventRepository.acceptInvitation(params);
  }
}
