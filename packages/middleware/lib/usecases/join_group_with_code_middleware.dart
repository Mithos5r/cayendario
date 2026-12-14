import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: JoinGroupWithCodeUseCase)
class JoinGroupWithCodeMiddleware extends JoinGroupWithCodeUseCase {
  JoinGroupWithCodeMiddleware({
    required this.groupRepository,
    required this.authRepository,
  });

  final GroupRepository groupRepository;
  final AuthRepository authRepository;

  @override
  Future<Either<JoinGroupWithCodeFailure, Group>> execute(
    JoinGroupWithCodeParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();
    return userResult.fold(
      (failure) => Left(const JoinGroupWithCodeFailure()),
      (user) => groupRepository.joinGroupWithCode(
        params.codigoInvitacion,
        user.id,
      ),
    );
  }
}
