import 'package:cool_bedrock/cool_bedrock.dart' hide Group;

import '../entities/group.dart';

sealed class GroupFailure extends Failure {
  const GroupFailure({super.message});

  @override
  List<Object?> get props => [message];
}

final class CreateGroupFailure extends GroupFailure {
  const CreateGroupFailure({super.message});
}

final class InvalidGroupDataFailure extends CreateGroupFailure {
  const InvalidGroupDataFailure() : super(message: 'Datos del grupo inválidos');
}

final class GetGroupFailure extends GroupFailure {
  const GetGroupFailure({super.message});
}

final class GroupNotFoundFailure extends GetGroupFailure {
  const GroupNotFoundFailure() : super(message: 'Grupo no encontrado');
}

final class InviteToGroupFailure extends GroupFailure {
  const InviteToGroupFailure() : super(message: 'Error al invitar');
}

final class JoinGroupWithCodeFailure extends GroupFailure {
  const JoinGroupWithCodeFailure({super.message});
}

final class GroupCodeNotFoundFailure extends JoinGroupWithCodeFailure {
  const GroupCodeNotFoundFailure() : super(message: 'Código de grupo inválido');
}

final class UpdateGroupFailure extends GroupFailure {
  const UpdateGroupFailure() : super(message: 'Error al actualizar grupo');
}

final class LeaveGroupFailure extends GroupFailure {
  const LeaveGroupFailure() : super(message: 'Error al salir del grupo');
}

class CreateGroupParams extends Params {
  const CreateGroupParams({
    required this.nombre,
    this.adminId = '',
    this.descripcion,
    this.color,
  });

  final String nombre;
  final String adminId;
  final String? descripcion;
  final String? color;

  @override
  bool get isValid => nombre.isNotEmpty;

  @override
  List<Object?> get props => [nombre, adminId, descripcion, color];
}

class CreateGroupUseCase
    extends UseCase<Group, CreateGroupParams, CreateGroupFailure> {
  const CreateGroupUseCase();

  @override
  CreateGroupFailure onInvalidParams() => const InvalidGroupDataFailure();

  @override
  Future<Either<CreateGroupFailure, Group>> execute(CreateGroupParams params) {
    throw UnimplementedError();
  }
}

class GetMyGroupsParams extends Params {
  const GetMyGroupsParams();

  @override
  bool get isValid => true;

  @override
  List<Object?> get props => [];
}

final class GetMyGroupsFailure extends GroupFailure {
  const GetMyGroupsFailure() : super(message: 'Error al obtener grupos');
}

class GetMyGroupsUseCase
    extends UseCase<GroupList, GetMyGroupsParams, GetMyGroupsFailure> {
  const GetMyGroupsUseCase();

  @override
  GetMyGroupsFailure onInvalidParams() => const GetMyGroupsFailure();

  @override
  Future<Either<GetMyGroupsFailure, GroupList>> execute(
    GetMyGroupsParams params,
  ) {
    throw UnimplementedError();
  }
}

class GetGroupParams extends Params {
  const GetGroupParams({required this.groupId});

  final String groupId;

  @override
  bool get isValid => groupId.isNotEmpty;

  @override
  List<Object?> get props => [groupId];
}

class GetGroupUseCase
    extends UseCase<Group, GetGroupParams, GetGroupFailure> {
  const GetGroupUseCase();

  @override
  GetGroupFailure onInvalidParams() => const GroupNotFoundFailure();

  @override
  Future<Either<GetGroupFailure, Group>> execute(GetGroupParams params) {
    throw UnimplementedError();
  }
}

class InviteToGroupParams extends Params {
  const InviteToGroupParams({
    required this.groupId,
    this.userEmail = '',
  });

  final String groupId;
  final String userEmail;

  @override
  bool get isValid => groupId.isNotEmpty;

  @override
  List<Object?> get props => [groupId, userEmail];
}

class InviteToGroupUseCase
    extends UseCase<Group, InviteToGroupParams, InviteToGroupFailure> {
  const InviteToGroupUseCase();

  @override
  InviteToGroupFailure onInvalidParams() => const InviteToGroupFailure();

  @override
  Future<Either<InviteToGroupFailure, Group>> execute(
    InviteToGroupParams params,
  ) {
    throw UnimplementedError();
  }
}

class LeaveGroupParams extends Params {
  const LeaveGroupParams({
    required this.groupId,
    this.userId = '',
  });

  final String groupId;
  final String userId;

  @override
  bool get isValid => groupId.isNotEmpty;

  @override
  List<Object?> get props => [groupId, userId];
}

class LeaveGroupUseCase
    extends UseCase<Group, LeaveGroupParams, LeaveGroupFailure> {
  const LeaveGroupUseCase();

  @override
  LeaveGroupFailure onInvalidParams() => const LeaveGroupFailure();

  @override
  Future<Either<LeaveGroupFailure, Group>> execute(LeaveGroupParams params) {
    throw UnimplementedError();
  }
}

class JoinGroupWithCodeParams extends Params {
  const JoinGroupWithCodeParams({required this.codigoInvitacion});

  final String codigoInvitacion;

  @override
  bool get isValid => codigoInvitacion.isNotEmpty;

  @override
  List<Object?> get props => [codigoInvitacion];
}

class JoinGroupWithCodeUseCase
    extends UseCase<Group, JoinGroupWithCodeParams, JoinGroupWithCodeFailure> {
  const JoinGroupWithCodeUseCase();

  @override
  JoinGroupWithCodeFailure onInvalidParams() => const GroupCodeNotFoundFailure();

  @override
  Future<Either<JoinGroupWithCodeFailure, Group>> execute(
    JoinGroupWithCodeParams params,
  ) {
    throw UnimplementedError();
  }
}

class UpdateGroupParams extends Params {
  const UpdateGroupParams({
    required this.groupId,
    this.nombre,
    this.descripcion,
    this.color,
  });

  final String groupId;
  final String? nombre;
  final String? descripcion;
  final String? color;

  @override
  bool get isValid => groupId.isNotEmpty;

  @override
  List<Object?> get props => [groupId, nombre, descripcion, color];
}

class UpdateGroupUseCase
    extends UseCase<Group, UpdateGroupParams, UpdateGroupFailure> {
  const UpdateGroupUseCase();

  @override
  UpdateGroupFailure onInvalidParams() => const UpdateGroupFailure();

  @override
  Future<Either<UpdateGroupFailure, Group>> execute(UpdateGroupParams params) {
    throw UnimplementedError();
  }
}
