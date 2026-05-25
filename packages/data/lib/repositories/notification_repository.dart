import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:injectable/injectable.dart';

import '../datasources/remote/notification_remote_datasource.dart';

@LazySingleton()
class NotificationRepository {
  NotificationRepository({required this.remoteDataSource});

  final NotificationRemoteDataSource remoteDataSource;

  Future<Either<SaveFcmTokenFailure, Success>> saveFcmToken(
    String userId,
    String token,
    String platform,
  ) async {
    try {
      await remoteDataSource.saveFcmToken(userId, token, platform);
      return const Right(Success());
    } catch (e) {
      return Left(const SaveFcmTokenFailure());
    }
  }

  Future<Either<RemoveFcmTokenFailure, Success>> removeFcmToken(
    String token,
  ) async {
    try {
      await remoteDataSource.removeFcmToken(token);
      return const Right(Success());
    } catch (e) {
      return Left(const RemoveFcmTokenFailure());
    }
  }

  Future<Either<RemoveFcmTokenFailure, Success>> removeAllFcmTokensForUser(
    String userId,
  ) async {
    try {
      await remoteDataSource.removeAllFcmTokensForUser(userId);
      return const Right(Success());
    } catch (e) {
      return Left(const RemoveFcmTokenFailure());
    }
  }
}
