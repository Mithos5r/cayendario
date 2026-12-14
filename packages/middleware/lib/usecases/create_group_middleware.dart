import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CreateGroupUseCase)
class CreateGroupMiddleware extends CreateGroupUseCase {
  CreateGroupMiddleware({
    required this.groupRepository,
    required this.authRepository,
  });

  final GroupRepository groupRepository;
  final AuthRepository authRepository;

  @override
  Future<Either<CreateGroupFailure, Group>> execute(
    CreateGroupParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();
    return userResult.fold(
      (failure) {
        return Left(const CreateGroupFailure());
      },
      (user) {
        return groupRepository.createGroup(
          CreateGroupParams(
            nombre: params.nombre,
            descripcion: params.descripcion,
            color: params.color,
            adminId: user.id,
          ),
        );
      },
    );
  }
}
