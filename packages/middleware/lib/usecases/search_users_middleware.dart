import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SearchUsersUseCase)
class SearchUsersMiddleware extends SearchUsersUseCase {
  SearchUsersMiddleware({required this.userRepository});

  final UserRepository userRepository;

  @override
  Future<Either<SearchUsersFailure, UserProfileList>> execute(
    SearchUsersParams params,
  ) async {
    return userRepository.searchUsers(params.query);
  }
}
