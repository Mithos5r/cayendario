import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:middleware/middleware.dart';

final getIt = GetIt.instance;

final myGroupsProvider = FutureProvider<GroupList>((ref) async {
  final useCase = getIt<GetMyGroupsMiddleware>();
  final result = await useCase.execute(const GetMyGroupsParams());
  return result.fold(
    (_) => const GroupList([]),
    (groups) => groups,
  );
});

final groupDetailProvider =
    FutureProvider.family<Group?, String>((ref, groupId) async {
  final useCase = getIt<GetGroupMiddleware>();
  final result = await useCase.execute(GetGroupParams(groupId: groupId));
  return result.fold(
    (_) => null,
    (group) => group,
  );
});
