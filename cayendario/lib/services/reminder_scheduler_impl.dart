import 'package:domain/domain.dart';
import 'package:middleware/middleware.dart';

import 'notification_service.dart';

class AppReminderScheduler implements ReminderScheduler {
  @override
  Future<void> scheduleForEvent(Event event) async {
    if (event.notificarAntes <= 0) return;

    final scheduledDate = event.fecha.subtract(
      Duration(minutes: event.notificarAntes),
    );
    if (scheduledDate.isBefore(DateTime.now())) return;

    final id = event.id.hashCode;
    await NotificationService.instance.scheduleEventReminder(
      notificationId: id,
      title: 'Recordatorio: ${event.nombre}',
      body: 'El evento "${event.nombre}" comienza pronto',
      scheduledDate: scheduledDate,
    );
  }
}
