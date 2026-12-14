import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: GetMyGroupsUseCase)
class GetMyGroupsMiddleware extends GetMyGroupsUseCase {
  GetMyGroupsMiddleware({
    required this.groupRepository,
    required this.authRepository,
  });

  final GroupRepository groupRepository;
  final AuthRepository authRepository;

  @override
  Future<Either<GetMyGroupsFailure, GroupList>> execute(
    GetMyGroupsParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();
    return userResult.fold(
      (failure) => Left(const GetMyGroupsFailure()),
      (user) => groupRepository.getMyGroups(user.id),
    );
  }
}
