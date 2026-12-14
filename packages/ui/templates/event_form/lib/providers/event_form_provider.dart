import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

final eventDetailProvider =
    FutureProvider.family<Event?, String>((ref, eventId) async {
  final useCase = getIt<GetEventByIdUseCase>();
  final result = await useCase.execute(GetEventByIdParams(eventId: eventId));
  return result.fold((_) => null, (event) => event);
});

final searchUsersProvider =
    FutureProvider.family<List<UserProfile>, String>((ref, query) async {
  if (query.length < 2) return [];
  final useCase = getIt<SearchUsersUseCase>();
  final result = await useCase.execute(SearchUsersParams(query: query));
  return result.fold((_) => [], (list) => list.users);
});

final myGroupsForEventProvider = FutureProvider<GroupList>((ref) async {
  final useCase = getIt<GetMyGroupsUseCase>();
  final result = await useCase.execute(const GetMyGroupsParams());
  return result.fold(
    (_) => const GroupList([]),
    (groups) => groups,
  );
});
