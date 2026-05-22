import 'package:domain/domain.dart';

abstract class ReminderScheduler {
  Future<void> scheduleForEvent(Event event);
}
