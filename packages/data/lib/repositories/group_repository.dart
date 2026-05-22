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
        adminId: '',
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

  Future<Either<GetMyGroupsFailure, GroupList>> getMyGroups() async {
    try {
      final groups = await remoteDataSource.getMyGroups('');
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
      await remoteDataSource.leaveGroup(params.groupId, '');
      return Right(group.toEntity());
    } catch (e) {
      return Left(const LeaveGroupFailure());
    }
  }

  String _generateCode() {
    final chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final code = List.generate(
      8,
      (_) => chars[DateTime.now().microsecond % chars.length],
    ).join();
    return code;
  }
}
