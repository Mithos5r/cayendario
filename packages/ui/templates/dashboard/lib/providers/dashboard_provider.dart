import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:middleware/middleware.dart';

final getIt = GetIt.instance;

final upcomingEventsProvider = FutureProvider<EventList>((ref) async {
  final useCase = getIt<GetUpcomingEventsMiddleware>();
  final result = await useCase.execute(const GetUpcomingEventsParams());
  return result.fold(
    (_) => const EventList([]),
    (events) => events,
  );
});

final myGroupsProvider = FutureProvider<GroupList>((ref) async {
  final useCase = getIt<GetMyGroupsMiddleware>();
  final result = await useCase.execute(const GetMyGroupsParams());
  return result.fold(
    (_) => const GroupList([]),
    (groups) => groups,
  );
});
