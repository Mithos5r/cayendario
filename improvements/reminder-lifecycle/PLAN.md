# Plan de Acción: Recordatorios — Cancelar al borrar, re-programar al actualizar

## Problemas detectados

### Gap 1: Update no reschedule
Cuando se actualiza un evento (cambia `fecha` o `notificarAntes`), el
recordatorio local antiguo **no se cancela** y el nuevo **no se programa**.

**Archivo:** `packages/ui/templates/event_form/lib/screen/event_form_screen.dart`
**Líneas 505-548 (rama update de `_saveEvent`):**
```dart
// Solo llama UpdateEventUseCase, no hay scheduler.scheduleForEvent()
```

### Gap 2: Delete no cancela
Cuando se borra un evento, el recordatorio local **no se cancela**.

**Archivo:** `packages/middleware/lib/usecases/delete_event_middleware.dart`
**Líneas 12-14:**
```dart
return eventRepository.deleteEvent(params);  // Solo borra, no cancela reminder
```

Además, **no hay botón de borrar evento en la UI**.

### Gap 3: `ReminderScheduler` interface incompleta
**Archivo:** `packages/middleware/lib/reminder_scheduler.dart`
**Líneas 1-6:**
```dart
abstract class ReminderScheduler {
  Future<void> scheduleForEvent(Event event);
  Future<void> cancelAll();  // No hay cancelForEvent(String eventId)
}
```

### Gap 4: `cancelEventReminder` es código muerto
**Archivo:** `cayendario/lib/services/notification_service.dart`
**Líneas 221-223:**
```dart
Future<void> cancelEventReminder(int notificationId) async {
  await _localNotifications.cancel(notificationId);
}
```
Definido pero nunca llamado desde ningún lado.

### Gap 5: Logout no limpia recordatorios
**Archivo:** `packages/middleware/lib/usecases/logout_middleware.dart`
**Líneas 12-14:**
```dart
return authRepository.logout();  // No llama cancelAll()
```

### Gap 6: Sin reconciliación al iniciar app
Si la app se cierra y se reabre, no se reconcilian los recordatorios
programados contra el estado actual de Firestore.

---

## Archivos afectados

| Archivo | Rol |
|---------|-----|
| `packages/middleware/lib/reminder_scheduler.dart` | Interfaz abstracta |
| `cayendario/lib/services/reminder_scheduler_impl.dart` | Implementación |
| `cayendario/lib/services/notification_service.dart` | Notificaciones locales |
| `packages/middleware/lib/usecases/update_event_middleware.dart` | Update middleware |
| `packages/middleware/lib/usecases/delete_event_middleware.dart` | Delete middleware |
| `packages/middleware/lib/usecases/create_event_middleware.dart` | Create middleware |
| `packages/middleware/lib/usecases/logout_middleware.dart` | Logout middleware |
| `packages/ui/templates/event_form/lib/screen/event_form_screen.dart` | Botón de borrar + schedule en update |
| `packages/domain/lib/usecases/event_usecases.dart` | DeleteEventParams |
| `packages/ui/templates/event_form/lib/providers/event_form_provider.dart` | Event detail provider |

---

## Cambios necesarios

### 1. Añadir `cancelForEvent` a `ReminderScheduler`

**Interface** (`packages/middleware/lib/reminder_scheduler.dart`):
```dart
abstract class ReminderScheduler {
  Future<void> scheduleForEvent(Event event);
  Future<void> cancelForEvent(String eventId);
  Future<void> cancelAll();
}
```

**Implementación** (`cayendario/lib/services/reminder_scheduler_impl.dart`):
```dart
@override
Future<void> cancelForEvent(String eventId) async {
  final notificationId = eventId.hashCode;
  await NotificationService.instance.cancelEventReminder(notificationId);
}
```

### 2. Actualizar `UpdateEventMiddleware`

**Archivo:** `packages/middleware/lib/usecases/update_event_middleware.dart`

Inyectar `ReminderScheduler` y cancelar + reschedule tras update:
```dart
@LazySingleton(as: UpdateEventUseCase)
class UpdateEventMiddleware extends UpdateEventUseCase {
  UpdateEventMiddleware({
    required this.eventRepository,
    required this.reminderScheduler,
  });

  final EventRepository eventRepository;
  final ReminderScheduler reminderScheduler;

  @override
  Future<Either<UpdateEventFailure, Event>> execute(
    UpdateEventParams params,
  ) async {
    final result = await eventRepository.updateEvent(params);
    return result.fold(
      (failure) => Left(failure),
      (event) async {
        await reminderScheduler.cancelForEvent(event.id);
        await reminderScheduler.scheduleForEvent(event);
        return Right(event);
      },
    );
  }
}
```

### 3. Actualizar `DeleteEventMiddleware`

**Archivo:** `packages/middleware/lib/usecases/delete_event_middleware.dart`

Inyectar `ReminderScheduler` y cancelar antes de borrar:
```dart
@LazySingleton(as: DeleteEventUseCase)
class DeleteEventMiddleware extends DeleteEventUseCase {
  DeleteEventMiddleware({
    required this.eventRepository,
    required this.reminderScheduler,
  });

  final EventRepository eventRepository;
  final ReminderScheduler reminderScheduler;

  @override
  Future<Either<DeleteEventFailure, Event>> execute(
    DeleteEventParams params,
  ) async {
    await reminderScheduler.cancelForEvent(params.eventId);
    return eventRepository.deleteEvent(params);
  }
}
```

### 4. Actualizar `LogoutMiddleware`

**Archivo:** `packages/middleware/lib/usecases/logout_middleware.dart`

Inyectar `ReminderScheduler` y llamar `cancelAll()`:
```dart
@LazySingleton(as: LogoutUseCase)
class LogoutMiddleware extends LogoutUseCase {
  LogoutMiddleware({
    required this.authRepository,
    required this.reminderScheduler,
  });

  final AuthRepository authRepository;
  final ReminderScheduler reminderScheduler;

  @override
  Future<Either<LogoutFailure, UserProfile>> execute(
    LogoutParams params,
  ) async {
    await reminderScheduler.cancelAll();
    return authRepository.logout();
  }
}
```

### 5. Añadir botón de borrar en EventFormScreen

En modo edición (creador del evento), añadir botón "Borrar evento" con
confirmación:

```dart
// En el ListView del form, al final:
if (widget.eventId != null && !_isReadOnly) ...[
  const SizedBox(height: 16),
  OutlinedButton.icon(
    onPressed: () => _confirmDelete(context),
    icon: const Icon(Icons.delete_outline),
    label: const Text('Borrar evento'),
    style: OutlinedButton.styleFrom(foregroundColor: colors.error),
  ),
],
```

```dart
void _confirmDelete(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Borrar evento'),
      content: const Text('¿Estás seguro? Esta acción no se puede deshacer.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(backgroundColor: colors.error),
          child: const Text('Borrar'),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    final useCase = getIt<DeleteEventUseCase>();
    await useCase.execute(DeleteEventParams(eventId: widget.eventId!));
    if (context.mounted) context.go('/dashboard');
  }
}
```

### 6. Reconciliación al iniciar app (opcional)

Al iniciar la app, leer todos los eventos futuros de Firestore y
re-programar recordatorios. Esto asegura que después de un crash o cierre
forzado, los recordatorios sigan funcionando.

```dart
// En main.dart o NotificationService.init()
Future<void> reconcileReminders() async {
  final useCase = getIt<GetUpcomingEventsUseCase>();
  final result = await useCase.execute(const NoParams());
  result.fold(
    (_) {},
    (eventList) {
      final scheduler = getIt<ReminderScheduler>();
      for (final event in eventList.events) {
        scheduler.scheduleForEvent(event);
      }
    },
  );
}
```

---

## Tests

- [ ] Test que `UpdateEventMiddleware` cancela + reschedule
- [ ] Test que `DeleteEventMiddleware` cancela antes de borrar
- [ ] Test que `LogoutMiddleware` llama `cancelAll()`
- [ ] Test que botón de borrar en UI funciona
- [ ] Test de reconciliación al iniciar (si se implementa)

---

## Todos

- [ ] **1.** Añadir `cancelForEvent(String eventId)` a `ReminderScheduler` interface
- [ ] **2.** Implementar `cancelForEvent` en `AppReminderScheduler`
- [ ] **3.** Inyectar `ReminderScheduler` en `UpdateEventMiddleware` y cancelar + reschedule
- [ ] **4.** Inyectar `ReminderScheduler` en `DeleteEventMiddleware` y cancelar antes de borrar
- [ ] **5.** Inyectar `ReminderScheduler` en `LogoutMiddleware` y llamar `cancelAll()`
- [ ] **6.** Añadir botón "Borrar evento" con confirmación en EventFormScreen
- [ ] **7.** Registrar nuevas dependencias en DI + ejecutar build_runner
- [ ] **8.** Opcional: reconciliación de recordatorios al iniciar app
- [ ] **9.** Actualizar tests de middleware
- [ ] **10.** Ejecutar `flutter analyze` y `flutter test`
