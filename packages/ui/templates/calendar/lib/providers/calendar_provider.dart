import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:middleware/middleware.dart';

final getIt = GetIt.instance;

final calendarEventsProvider =
    FutureProvider.family<EventList, int>((ref, monthTimestamp) async {
  final date = DateTime.fromMillisecondsSinceEpoch(monthTimestamp);
  final useCase = getIt<GetCalendarEventsMiddleware>();
  final result = await useCase.execute(
    GetCalendarEventsParams(year: date.year, month: date.month),
  );
  return result.fold(
    (_) => const EventList([]),
    (events) => events,
  );
});
