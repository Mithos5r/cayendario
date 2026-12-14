import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:share_plus/share_plus.dart';

@LazySingleton(as: InviteToGroupUseCase)
class InviteToGroupMiddleware extends InviteToGroupUseCase {
  InviteToGroupMiddleware({
    required this.groupRepository,
    required this.authRepository,
  });

  final GroupRepository groupRepository;
  final AuthRepository authRepository;

  @override
  Future<Either<InviteToGroupFailure, Group>> execute(
    InviteToGroupParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();
    return userResult.fold(
      (failure) => Left(const InviteToGroupFailure()),
      (user) async {
        final groupResult = await groupRepository.inviteToGroup(params);
        return groupResult.fold(
          (failure) => Left(const InviteToGroupFailure()),
          (group) async {
            await Share.share(
              'Únete al grupo de Cayendario "${group.nombre}" '
              'pegando el siguiente código en la vista de grupos: '
              '${group.codigoInvitacion}',
              subject: 'Invitación a grupo en Cayendario',
            );
            return Right(group);
          },
        );
      },
    );
  }
}
