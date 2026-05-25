import 'package:domain/domain.dart';

import '../reminder_scheduler.dart';

class NoopReminderScheduler implements ReminderScheduler {
  const NoopReminderScheduler();

  @override
  Future<void> scheduleForEvent(Event event) async {}

  @override
  Future<void> cancelAll() async {}
}
