import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:injectable/injectable.dart';

import '../datasources/remote/user_remote_datasource.dart';

@LazySingleton()
class UserRepository {
  UserRepository({required this.remoteDataSource});

  final UserRemoteDataSource remoteDataSource;

  Future<Either<GetUsersByIdsFailure, UserProfileList>> getUsersByIds(
    List<String> userIds,
  ) async {
    try {
      final usersMap = await remoteDataSource.getUsersByIds(userIds);
      final users = usersMap.values.map((m) => m.toEntity()).toList();
      return Right(UserProfileList(users));
    } catch (e) {
      return Left(const GetUsersByIdsFailure());
    }
  }

  Future<Either<SearchUsersFailure, UserProfileList>> searchUsers(
    String query,
  ) async {
    try {
      final users = await remoteDataSource.searchUsers(query);
      return Right(UserProfileList(users.map((m) => m.toEntity()).toList()));
    } catch (e) {
      return Left(const SearchUsersFailure());
    }
  }
}
