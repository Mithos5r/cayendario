import 'package:cool_bedrock/cool_bedrock.dart';

import '../entities/success.dart';

sealed class NotificationFailure extends Failure {
  const NotificationFailure({super.message});

  @override
  List<Object?> get props => [message];
}

final class SaveFcmTokenFailure extends NotificationFailure {
  const SaveFcmTokenFailure()
      : super(message: 'Error al guardar token de notificaciones');
}

final class RemoveFcmTokenFailure extends NotificationFailure {
  const RemoveFcmTokenFailure()
      : super(message: 'Error al eliminar token de notificaciones');
}

class SaveFcmTokenParams extends Params {
  const SaveFcmTokenParams({
    required this.userId,
    required this.token,
    required this.platform,
  });

  final String userId;
  final String token;
  final String platform;

  @override
  bool get isValid => userId.isNotEmpty && token.isNotEmpty;

  @override
  List<Object?> get props => [userId, token, platform];
}

class SaveFcmTokenUseCase
    extends UseCase<Success, SaveFcmTokenParams, SaveFcmTokenFailure> {
  const SaveFcmTokenUseCase();

  @override
  SaveFcmTokenFailure onInvalidParams() => const SaveFcmTokenFailure();

  @override
  Future<Either<SaveFcmTokenFailure, Success>> execute(
    SaveFcmTokenParams params,
  ) {
    throw UnimplementedError();
  }
}

class RemoveFcmTokenParams extends Params {
  const RemoveFcmTokenParams({required this.token});

  final String token;

  @override
  bool get isValid => token.isNotEmpty;

  @override
  List<Object?> get props => [token];
}

class RemoveFcmTokenUseCase
    extends UseCase<Success, RemoveFcmTokenParams, RemoveFcmTokenFailure> {
  const RemoveFcmTokenUseCase();

  @override
  RemoveFcmTokenFailure onInvalidParams() => const RemoveFcmTokenFailure();

  @override
  Future<Either<RemoveFcmTokenFailure, Success>> execute(
    RemoveFcmTokenParams params,
  ) {
    throw UnimplementedError();
  }
}
