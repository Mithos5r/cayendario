import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LeaveGroupUseCase)
class LeaveGroupMiddleware extends LeaveGroupUseCase {
  LeaveGroupMiddleware({
    required this.groupRepository,
    required this.authRepository,
  });

  final GroupRepository groupRepository;
  final AuthRepository authRepository;

  @override
  Future<Either<LeaveGroupFailure, Group>> execute(
    LeaveGroupParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();
    return userResult.fold(
      (failure) => Left(const LeaveGroupFailure()),
      (user) => groupRepository.leaveGroup(
        LeaveGroupParams(
          groupId: params.groupId,
          userId: user.id,
        ),
      ),
    );
  }
}
