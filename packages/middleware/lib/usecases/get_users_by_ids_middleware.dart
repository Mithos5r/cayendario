import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: GetUsersByIdsUseCase)
class GetUsersByIdsMiddleware extends GetUsersByIdsUseCase {
  GetUsersByIdsMiddleware({required this.userRepository});

  final UserRepository userRepository;

  @override
  Future<Either<GetUsersByIdsFailure, UserProfileList>> execute(
    GetUsersByIdsParams params,
  ) async {
    return userRepository.getUsersByIds(params.userIds);
  }
}
