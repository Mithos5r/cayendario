import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

final upcomingEventsProvider = FutureProvider<EventList>((ref) async {
  final useCase = getIt<GetUpcomingEventsUseCase>();
  final result = await useCase.execute(const GetUpcomingEventsParams());
  return result.fold(
    (_) => const EventList([]),
    (events) => events,
  );
});

final myGroupsProvider = FutureProvider<GroupList>((ref) async {
  final useCase = getIt<GetMyGroupsUseCase>();
  final result = await useCase.execute(const GetMyGroupsParams());
  return result.fold(
    (_) => const GroupList([]),
    (groups) => groups,
  );
});

final monthEventsProvider = FutureProvider<EventList>((ref) async {
  final now = DateTime.now();
  final useCase = getIt<GetCalendarEventsUseCase>();
  final result = await useCase.execute(
    GetCalendarEventsParams(year: now.year, month: now.month),
  );
  return result.fold(
    (_) => const EventList([]),
    (events) => events,
  );
});
