import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AcceptEventInvitationUseCase)
class AcceptEventInvitationMiddleware extends AcceptEventInvitationUseCase {
  AcceptEventInvitationMiddleware({
    required this.eventRepository,
    required this.authRepository,
  });

  final EventRepository eventRepository;
  final AuthRepository authRepository;

  @override
  Future<Either<AcceptEventInvitationFailure, Event>> execute(
    AcceptEventInvitationParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();
    return userResult.fold(
      (failure) => Left(const AcceptEventInvitationFailure()),
      (user) => eventRepository.acceptInvitation(
        AcceptEventInvitationParams(
          eventId: params.eventId,
          accept: params.accept,
          userId: user.id,
        ),
      ),
    );
  }
}
