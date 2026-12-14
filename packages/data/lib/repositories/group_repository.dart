import 'dart:math';

import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:injectable/injectable.dart';

import '../datasources/local/group_local_datasource.dart';
import '../datasources/remote/group_remote_datasource.dart';
import '../models/group_model.dart';

@LazySingleton()
class GroupRepository {
  GroupRepository({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final GroupRemoteDataSource remoteDataSource;
  final GroupLocalDataSource localDataSource;

  Future<Either<CreateGroupFailure, Group>> createGroup(
    CreateGroupParams params,
  ) async {
    try {
      final group = GroupModel(
        id: '',
        nombre: params.nombre,
        descripcion: params.descripcion,
        adminId: params.adminId,
        memberIds: [params.adminId],
        codigoInvitacion: _generateCode(),
        fechaCreacion: DateTime.now(),
        color: params.color,
      );
      final created = await remoteDataSource.createGroup(group);
      return Right(created.toEntity());
    } catch (e) {
      return Left(const CreateGroupFailure());
    }
  }

  Future<Either<GetMyGroupsFailure, GroupList>> getMyGroups(
    String userId,
  ) async {
    try {
      final groups = await remoteDataSource.getMyGroups(userId);
      return Right(GroupList(groups.map((g) => g.toEntity()).toList()));
    } catch (e) {
      return Left(const GetMyGroupsFailure());
    }
  }

  Future<Either<GetGroupFailure, Group>> getGroup(
    GetGroupParams params,
  ) async {
    try {
      final group = await remoteDataSource.getGroup(params.groupId);
      return Right(group.toEntity());
    } catch (e) {
      return Left(const GetGroupFailure());
    }
  }

  Future<Either<InviteToGroupFailure, Group>> inviteToGroup(
    InviteToGroupParams params,
  ) async {
    try {
      final group = await remoteDataSource.getGroup(params.groupId);
      return Right(group.toEntity());
    } catch (e) {
      return Left(const InviteToGroupFailure());
    }
  }

  Future<Either<LeaveGroupFailure, Group>> leaveGroup(
    LeaveGroupParams params,
  ) async {
    try {
      final group = await remoteDataSource.getGroup(params.groupId);
      await remoteDataSource.leaveGroup(params.groupId, params.userId);
      return Right(group.toEntity());
    } catch (e) {
      return Left(const LeaveGroupFailure());
    }
  }

  Future<Either<JoinGroupWithCodeFailure, Group>> joinGroupWithCode(
    String code,
    String userId,
  ) async {
    try {
      final group = await remoteDataSource.joinGroupWithCode(
        code,
        userId,
        userId,
      );
      return Right(group.toEntity());
    } catch (e) {
      if (e is Exception && e.toString().contains('Código de grupo inválido')) {
        return Left(const GroupCodeNotFoundFailure());
      }
      return Left(const JoinGroupWithCodeFailure());
    }
  }

  Future<Either<UpdateGroupFailure, Group>> updateGroup(
    UpdateGroupParams params,
  ) async {
    try {
      final current = await remoteDataSource.getGroup(params.groupId);
      final updated = GroupModel(
        id: current.id,
        nombre: params.nombre ?? current.nombre,
        descripcion: params.descripcion,
        color: params.color ?? current.color,
        adminId: current.adminId,
        memberIds: current.memberIds,
        codigoInvitacion: current.codigoInvitacion,
        fechaCreacion: current.fechaCreacion,
        fotoUrl: current.fotoUrl,
      );
      final result = await remoteDataSource.updateGroup(updated);
      return Right(result.toEntity());
    } catch (e) {
      return Left(const UpdateGroupFailure());
    }
  }

  String _generateCode() {
    final chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return List.generate(8, (_) => chars[random.nextInt(chars.length)]).join();
  }
}
