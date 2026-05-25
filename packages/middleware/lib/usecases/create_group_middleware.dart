import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CreateGroupUseCase)
class CreateGroupMiddleware extends CreateGroupUseCase {
  CreateGroupMiddleware({required this.groupRepository});

  final GroupRepository groupRepository;

  @override
  Future<Either<CreateGroupFailure, Group>> execute(CreateGroupParams params) {
    return groupRepository.createGroup(params);
  }
}
