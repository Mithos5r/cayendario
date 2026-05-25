import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: RemoveFcmTokenUseCase)
class RemoveFcmTokenMiddleware extends RemoveFcmTokenUseCase {
  RemoveFcmTokenMiddleware({required this.notificationRepository});

  final NotificationRepository notificationRepository;

  @override
  Future<Either<RemoveFcmTokenFailure, Success>> execute(
    RemoveFcmTokenParams params,
  ) {
    return notificationRepository.removeFcmToken(params.token);
  }
}
