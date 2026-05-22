import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:middleware/middleware.dart';

final getIt = GetIt.instance;

final eventDetailProvider =
    FutureProvider.family<Event?, String>((ref, eventId) async {
  final useCase = getIt<GetCalendarEventsMiddleware>();
  final result = await useCase.execute(
    GetCalendarEventsParams(
      year: DateTime.now().year,
      month: DateTime.now().month,
    ),
  );
  return result.fold(
    (_) => null,
    (eventList) {
      try {
        return eventList.events.firstWhere((e) => e.id == eventId);
      } catch (_) {
        return null;
      }
    },
  );
});
