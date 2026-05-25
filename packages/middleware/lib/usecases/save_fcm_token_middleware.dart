import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SaveFcmTokenUseCase)
class SaveFcmTokenMiddleware extends SaveFcmTokenUseCase {
  SaveFcmTokenMiddleware({required this.notificationRepository});

  final NotificationRepository notificationRepository;

  @override
  Future<Either<SaveFcmTokenFailure, Success>> execute(
    SaveFcmTokenParams params,
  ) {
    return notificationRepository.saveFcmToken(
      params.userId,
      params.token,
      params.platform,
    );
  }
}
