import 'package:cool_bedrock/cool_bedrock.dart';

import '../entities/user_profile_list.dart';

sealed class UserFailure extends Failure {
  const UserFailure({super.message});

  @override
  List<Object?> get props => [message];
}

final class GetUsersByIdsFailure extends UserFailure {
  const GetUsersByIdsFailure() : super(message: 'Error al obtener usuarios');
}

final class SearchUsersFailure extends UserFailure {
  const SearchUsersFailure() : super(message: 'Error al buscar usuarios');
}

class GetUsersByIdsParams extends Params {
  const GetUsersByIdsParams({required this.userIds});

  final List<String> userIds;

  @override
  bool get isValid => userIds.isNotEmpty;

  @override
  List<Object?> get props => [userIds];
}

class GetUsersByIdsUseCase
    extends UseCase<UserProfileList, GetUsersByIdsParams, GetUsersByIdsFailure> {
  const GetUsersByIdsUseCase();

  @override
  GetUsersByIdsFailure onInvalidParams() => const GetUsersByIdsFailure();

  @override
  Future<Either<GetUsersByIdsFailure, UserProfileList>> execute(
    GetUsersByIdsParams params,
  ) {
    throw UnimplementedError();
  }
}

class SearchUsersParams extends Params {
  const SearchUsersParams({required this.query});

  final String query;

  @override
  bool get isValid => query.length >= 2;

  @override
  List<Object?> get props => [query];
}

class SearchUsersUseCase
    extends UseCase<UserProfileList, SearchUsersParams, SearchUsersFailure> {
  const SearchUsersUseCase();

  @override
  SearchUsersFailure onInvalidParams() => const SearchUsersFailure();

  @override
  Future<Either<SearchUsersFailure, UserProfileList>> execute(
    SearchUsersParams params,
  ) {
    throw UnimplementedError();
  }
}
