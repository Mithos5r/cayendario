import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: InviteToGroupUseCase)
class InviteToGroupMiddleware extends InviteToGroupUseCase {
  InviteToGroupMiddleware({required this.groupRepository});

  final GroupRepository groupRepository;

  @override
  Future<Either<InviteToGroupFailure, Group>> execute(
    InviteToGroupParams params,
  ) {
    return groupRepository.inviteToGroup(params);
  }
}
