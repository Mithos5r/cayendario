import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: GetMyGroupsUseCase)
class GetMyGroupsMiddleware extends GetMyGroupsUseCase {
  GetMyGroupsMiddleware({required this.groupRepository});

  final GroupRepository groupRepository;

  @override
  Future<Either<GetMyGroupsFailure, GroupList>> execute(
    GetMyGroupsParams params,
  ) {
    return groupRepository.getMyGroups();
  }
}
