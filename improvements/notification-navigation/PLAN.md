# Plan de Acción: NotificationService — Navegar al evento al tocar notificación

## Problemas detectados

### 1. `_navigateToEvent` es un no-op
**Archivo:** `cayendario/lib/services/notification_service.dart`
**Líneas 182-184:**
```dart
void _navigateToEvent(String eventId) {
  debugPrint('Navigate to event: $eventId');
}
```
Solo imprime en consola, no navega a ninguna pantalla.

### 2. Falta `payload` en `_showLocalNotification`
**Línea 165:**
```dart
await _localNotifications.show(id, title, body, details);
```
No se pasa el argumento `payload`, por lo que `response.payload` en
`_onNotificationTap` (línea 168) siempre es `null`, haciendo imposible
saber a qué evento navegar cuando se toca una notificación local.

### 3. Sin acceso a GoRouter desde NotificationService
`NotificationService` es un singleton (`NotificationService._()` / `instance`),
no tiene acceso a `BuildContext` ni a `GoRouter`. No hay `navigatorKey`
en `MaterialApp.router`.

### 4. Sin preservación de destino deep link tras login
Si un usuario no autenticado recibe una notificación y la toca, el router
redirige a `/login` pero no guarda la ruta original (`/event/:id`) para
restaurarla tras el login.

---

## Archivos afectados

| Archivo | Rol |
|---------|-----|
| `cayendario/lib/services/notification_service.dart` | Singleton de notificaciones |
| `cayendario/lib/router/router.dart` | GoRouter + redirect logic |
| `cayendario/lib/app.dart` | MaterialApp.router |
| `cayendario/lib/di/init.dart` | DI config |

---

## Cambios necesarios

### 1. Pasar `eventId` como payload en notificaciones locales

En `_showLocalNotification` (alrededor de línea 138-165), extraer el
`eventId` del data payload de FCM y pasarlo a `flutter_local_notifications`:

```dart
Future<void> _showLocalNotification(RemoteMessage message) async {
  final data = message.data;
  final title = message.notification?.title ?? 'Cayendario';
  final body = message.notification?.body ?? '';
  final eventId = data['eventId'];  // extraer eventId del payload FCM

  // ... platform-specific settings ...

  await _localNotifications.show(
    id,
    title,
    body,
    details,
    payload: eventId,  // PASAR eventId como payload
  );
}
```

### 2. Navegar al evento al tocar notificación

**Opción A (recomendada):** Registrar `GoRouter` en `GetIt`

En `cayendario/lib/router/router.dart`, después de crear el router:
```dart
final router = GoRouter(
  // ... existing config ...
);

// Registrar en GetIt para acceso desde servicios
if (!getIt.isRegistered<GoRouter>()) {
  getIt.registerSingleton<GoRouter>(router);
}
```

En `notification_service.dart`:
```dart
void _navigateToEvent(String eventId) {
  try {
    final router = GetIt.instance<GoRouter>();
    router.go('/event/$eventId');
  } catch (e) {
    debugPrint('Error navigating to event: $e');
  }
}
```

**Opción B:** Usar un `GlobalKey<NavigatorState>` estático

Crear un helper estático:
```dart
// Cayendario/lib/navigator_helper.dart
class NavigatorHelper {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
}
```

En `app.dart`:
```dart
MaterialApp.router(
  routerConfig: router,
  // No hay manera directa de pasar navigatorKey a GoRouter...
  // Esta opción no es compatible con GoRouter.
)
```

**Opción C:** Usar `streamController` / callback

Hacer que `NotificationService` emita un evento y que la capa de UI lo
escuche. Esto es más complejo pero más desacoplado.

**Se recomienda Opción A** por simplicidad y porque ya se usa `GetIt` en
todo el proyecto.

### 3. Manejar notificación local programada (recordatorio)

Las notificaciones programadas via `scheduleEventReminder` (líneas 186-219)
también deben navegar al evento. Al programar, pasar el `eventId` como
payload:

```dart
Future<void> scheduleEventReminder({
  required int notificationId,
  required String title,
  required String body,
  required DateTime scheduledDate,
}) async {
  final androidDetails = AndroidNotificationDetails(
    'reminders',
    'Recordatorios',
    channelDescription: 'Recordatorios de eventos',
    importance: Importance.defaultImportance,
  );
  const iosDetails = DarwinNotificationDetails();

  await _localNotifications.zonedSchedule(
    notificationId,
    title,
    body,
    tz.TZDateTime.from(scheduledDate, tz.local),
    NotificationDetails(android: androidDetails, iOS: iosDetails),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    payload: eventId,  // <-- PASAR eventId (necesita añadirse como parámetro)
  );
}
```

> **Nota:** `scheduleEventReminder` necesitaría recibir `eventId` como
> parámetro adicional. Actualmente no lo recibe. La llamada desde
> `reminder_scheduler_impl.dart` (línea 20) debería pasar `event.id`.

### 4. Preservar deep link tras login (opcional pero recomendado)

En `router.dart`, guardar la ruta original antes de redirigir a `/login`:

```dart
// StateProvider para preservar destino post-login
final pendingDestinationProvider = StateProvider<String?>((ref) => null);

// En el redirect:
redirect: (context, state) {
  final authState = ref.read(authNotifierProvider);
  if (authState.status == AuthStatus.initial) return null;

  final isLoggedIn = authState.status == AuthStatus.authenticated;
  final isAuthRoute = switch (state.matchedLocation) {
    '/login' || '/create-account' || '/forgot-password' => true,
    _ => false,
  };

  if (!isLoggedIn && !isAuthRoute) {
    // Guardar destino para después del login
    ref.read(pendingDestinationProvider.notifier).state = state.uri.toString();
    return '/login';
  }

  if (isLoggedIn && isAuthRoute) {
    // Restaurar destino pendiente o ir a dashboard
    final pending = ref.read(pendingDestinationProvider);
    ref.read(pendingDestinationProvider.notifier).state = null;
    return pending ?? '/dashboard';
  }

  return null;
},
```

---

## Tests

- [ ] Verificar que `payload` se pasa en `_localNotifications.show()`
- [ ] Verificar que `_navigateToEvent` llama a `router.go('/event/$eventId')`
- [ ] Verificar que `scheduleEventReminder` recibe y pasa `eventId`
- [ ] Verificar preservación de deep link tras login (integration test)

---

## Todos

- [ ] **1.** Pasar `payload: data['eventId']` en `_showLocalNotification`
- [ ] **2.** Añadir parámetro `eventId` a `scheduleEventReminder()` y pasarlo como payload
- [ ] **3.** Pasar `event.id` desde `reminder_scheduler_impl.dart` a `scheduleEventReminder`
- [ ] **4.** Registrar `GoRouter` en `GetIt` en `router.dart`
- [ ] **5.** Reemplazar `debugPrint` por `GetIt.instance<GoRouter>().go('/event/$eventId')` en `_navigateToEvent`
- [ ] **6.** Crear `pendingDestinationProvider` para preservar deep link tras login
- [ ] **7.** Actualizar redirect en router para guardar/restaurar destino pendiente
- [ ] **8.** Ejecutar `flutter analyze` y `flutter test`
