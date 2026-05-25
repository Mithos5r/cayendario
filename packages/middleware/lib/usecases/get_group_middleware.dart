import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: GetGroupUseCase)
class GetGroupMiddleware extends GetGroupUseCase {
  GetGroupMiddleware({required this.groupRepository});

  final GroupRepository groupRepository;

  @override
  Future<Either<GetGroupFailure, Group>> execute(GetGroupParams params) {
    return groupRepository.getGroup(params);
  }
}
