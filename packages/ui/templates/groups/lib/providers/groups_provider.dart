import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

final currentUserProvider = FutureProvider<UserProfile?>((ref) async {
  final useCase = getIt<GetCurrentUserUseCase>();
  final result = await useCase.execute(const NoParams());
  return result.fold((_) => null, (user) => user);
});

final myGroupsProvider = FutureProvider<GroupList>((ref) async {
  final useCase = getIt<GetMyGroupsUseCase>();
  final result = await useCase.execute(const GetMyGroupsParams());
  return result.fold(
    (_) => const GroupList([]),
    (groups) => groups,
  );
});

final groupDetailProvider =
    FutureProvider.family<Group?, String>((ref, groupId) async {
  final useCase = getIt<GetGroupUseCase>();
  final result = await useCase.execute(GetGroupParams(groupId: groupId));
  return result.fold(
    (_) => null,
    (group) => group,
  );
});

final groupMembersProvider =
    FutureProvider.family<Map<String, UserProfile>, List<String>>(
  (ref, memberIds) async {
    if (memberIds.isEmpty) return {};
    final useCase = getIt<GetUsersByIdsUseCase>();
    final result = await useCase.execute(
      GetUsersByIdsParams(userIds: memberIds),
    );
    return result.fold(
      (_) => <String, UserProfile>{},
      (list) => {for (final user in list.users) user.id: user},
    );
  },
);
