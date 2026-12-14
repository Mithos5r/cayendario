import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: UpdateGroupUseCase)
class UpdateGroupMiddleware extends UpdateGroupUseCase {
  UpdateGroupMiddleware({
    required this.groupRepository,
    required this.authRepository,
  });

  final GroupRepository groupRepository;
  final AuthRepository authRepository;

  @override
  Future<Either<UpdateGroupFailure, Group>> execute(
    UpdateGroupParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();
    return userResult.fold(
      (failure) => Left(const UpdateGroupFailure()),
      (user) async {
        final groupResult = await groupRepository.getGroup(
          GetGroupParams(groupId: params.groupId),
        );
        return groupResult.fold(
          (failure) => Left(const UpdateGroupFailure()),
          (group) {
            if (group.adminId != user.id) {
              return Left(const UpdateGroupFailure());
            }
            return groupRepository.updateGroup(params);
          },
        );
      },
    );
  }
}
