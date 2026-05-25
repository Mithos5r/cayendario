import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LeaveGroupUseCase)
class LeaveGroupMiddleware extends LeaveGroupUseCase {
  LeaveGroupMiddleware({required this.groupRepository});

  final GroupRepository groupRepository;

  @override
  Future<Either<LeaveGroupFailure, Group>> execute(LeaveGroupParams params) {
    return groupRepository.leaveGroup(params);
  }
}
