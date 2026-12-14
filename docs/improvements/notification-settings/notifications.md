# Plan de Acción: Configuración de Notificaciones en Perfil

## Objetivo

Añadir una sección de configuración de notificaciones en la pantalla de perfil
para que el usuario pueda elegir qué notificaciones recibir, basándose en los
tipos de notificaciones que la app ya puede emitir hoy.

---

## Contexto: Notificaciones existentes

La app tiene 3 tipos de notificaciones operativas:

| Tipo | Canal | Disparador | Origen |
|------|-------|------------|--------|
| Invitación a evento | `events` | Alguien te agrega a un evento (create/update) | Push FCM via Cloud Functions |
| Invitación a grupo | `groups` | Te añaden a un grupo | Push FCM via Cloud Functions |
| Recordatorio de evento | `reminders` | Programado localmente según `notificarAntes` | Local (flutter_local_notifications) |

### Referencias de código

- **Push FCM setup:** `cayendario/lib/services/notification_service.dart`
- **Cloud Functions:** `cayendario/functions/src/index.ts`
- **Reminder scheduler:** `packages/middleware/lib/reminder_scheduler.dart`
- **Reminder impl:** `cayendario/lib/services/reminder_scheduler_impl.dart`
- **FCM token storage:** `packages/data/lib/datasources/remote/notification_remote_datasource.dart`
- **Abstract use cases:** `packages/domain/lib/usecases/notification_usecases.dart`
- **Middleware use cases:** `packages/middleware/lib/usecases/save_fcm_token_middleware.dart`, `remove_fcm_token_middleware.dart`

## Contexto: ProfileScreen

```dart
// packages/ui/templates/profile/lib/screen/profile_screen.dart
// packages/ui/templates/profile/lib/providers/profile_provider.dart
// packages/ui/templates/profile/lib/profile.dart (barrel)
```

El ProfileScreen actual tiene:
- Foto de perfil + nombre + email
- Editar perfil
- Tema (no funcional — los 3 botones hacen `Navigator.pop()` sin persistir)
- Acerca de
- Cerrar sesión

### Referencias de estado

- **currentUserProvider** en `providers/profile_provider.dart` — `FutureProvider<UserProfile?>`
- **UserProfile entity:** `packages/domain/lib/entities/user_profile.dart` — solo `id`, `email`, `nombre`, `fotoUrl`
- **UserModel:** `packages/data/lib/models/user_model.dart` — mapeo Firestore
- **AuthRemoteDataSource:** `packages/data/lib/datasources/remote/auth_remote_datasource.dart`
- **AuthRepository:** `packages/data/lib/repositories/auth_repository.dart`

## Contexto: Almacenamiento local (sembast)

- **DatabaseManager:** `packages/data/lib/database_manager.dart` — singleton sembast
- **EventLocalDataSource:** `packages/data/lib/datasources/local/event_local_datasource.dart` — store `events`
- **GroupLocalDataSource:** `packages/data/lib/datasources/local/group_local_datasource.dart` — store `groups`

Patrón:
```dart
@LazySingleton()
class FooLocalDataSource {
  FooLocalDataSource({required this.databaseManager});
  final DatabaseManager databaseManager;
  Database get _database => databaseManager.database;
  static const _storeName = 'foo';
  StoreRef<String, Map<String, Object?>> get _store =>
      stringMapStoreFactory.store(_storeName);
  // CRUD methods...
}
```

## Contexto: DI (injectable)

- **Data DI config:** `packages/data/lib/di/init.config.dart`
- **Middleware DI config:** `packages/middleware/lib/di/init.config.dart`
- **App DI config:** `cayendario/lib/di/init.config.dart`

## Decisiones de arquitectura

### 1. Almacenamiento de preferencias

Se usará una **subcolección de Firestore** `users/{userId}/preferences/settings`
(documento único). Esto mantiene el modelo `UserProfile`/`UserModel` desacoplado
de la configuración de notificaciones.

Además se cacheará en **sembast** (local) para acceso offline.

### 2. Entidad UserPreferences

| Campo | Tipo | Default | Descripción |
|-------|------|---------|-------------|
| eventInvitations | bool | true | Push de invitaciones a eventos |
| groupInvitations | bool | true | Push de invitaciones a grupos |
| eventReminders | bool | true | Recordatorios locales de eventos |
| defaultReminderMinutes | int | 30 | Valor por defecto de `notificarAntes` al crear evento |

### 3. Flujo de datos

```
ProfileScreen (UI)
  └── userPreferencesProvider (Riverpod FutureProvider)
        └── GetUserPreferencesUseCase (middleware)
              └── UserPreferencesRepository (data)
                    ├── UserPreferencesRemoteDataSource (Firestore)
                    └── UserPreferencesLocalDataSource (sembast cache)
```

### 4. Respetar preferencias al recibir notificaciones

- **Push FCM (NotificationService):** En `_onForegroundMessage` y
  `_firebaseMessagingBackgroundHandler`, leer `message.data['channel']` y
  checkear la preferencia correspondiente antes de mostrar la notificación
  local.
- **Cloud Functions:** En `index.ts`, antes de enviar push, leer el documento
  `users/{userId}/preferences/settings` del destinatario y checkear si tiene
  habilitado el tipo correspondiente.
- **Recordatorios locales (AppReminderScheduler):** En `scheduleForEvent`,
  checkear `eventReminders` antes de programar.

### 5. UI en ProfileScreen

Nueva sección "Notificaciones" entre "Editar perfil" y "Tema":

```
┌─────────────────────────┐
│ Editar perfil           │
├─────────────────────────┤
│ Notificaciones          │ ← header
│ ─────────────────────── │
│ Invitaciones a eventos  │ [Toggle]
│ Invitaciones a grupos   │ [Toggle]
│ Recordatorios           │ [Toggle]
│ Recordatorio por defecto│ [30 min ▼]
├─────────────────────────┤
│ Tema                    │
│ Acerca de               │
│ Cerrar sesión           │
└─────────────────────────┘
```

---

## Todos (16 pasos)

### Fase 1: Domain layer

- [ ] **1.1** Crear `UserPreferences` entity en
      `packages/es/domain/lib/entities/user_preferences.dart`
      - `eventInvitations`, `groupInvitations`, `eventReminders`,
        `defaultReminderMinutes`
      - `copyWith`, `props` (Equatable)
- [ ] **1.2** Crear abstract use cases en
      `packages/domain/lib/usecases/user_preferences_usecases.dart`
      - `GetUserPreferencesUseCase` + `GetUserPreferencesParams` +
        `GetUserPreferencesFailure`
      - `SaveUserPreferencesUseCase` + `SaveUserPreferencesParams` +
        `SaveUserPreferencesFailure`
- [ ] **1.3** Exportar en `packages/domain/lib/domain.dart`

### Fase 2: Data layer

- [ ] **2.1** Crear `UserPreferencesModel` en
      `packages/data/lib/models/user_preferences_model.dart`
      - `fromMap`, `toMap`, `fromEntity`, `toEntity`
- [ ] **2.2** Crear `UserPreferencesRemoteDataSource` en
      `packages/data/lib/datasources/remote/user_preferences_remote_datasource.dart`
      - `getPreferences(String userId)` → `UserPreferencesModel`
      - `savePreferences(String userId, UserPreferencesModel)` → `void`
      - Firestore path: `users/{userId}/preferences/settings`
- [ ] **2.3** Crear `UserPreferencesLocalDataSource` en
      `packages/data/lib/datasources/local/user_preferences_local_datasource.dart`
      - Store sembast: `user_preferences`
      - `cachePreferences(UserPreferencesModel)`, `getCachedPreferences()`,
        `clear()`
- [ ] **2.4** Crear `UserPreferencesRepository` en
      `packages/data/lib/repositories/user_preferences_repository.dart`
      - `getPreferences(String userId)` → `Either<GetUserPreferencesFailure, UserPreferences>`
      - `savePreferences(UserPreferences)` → `Either<SaveUserPreferencesFailure, Success>`
- [ ] **2.5** Registrar en DI (ejecutar build_runner en data)

### Fase 3: Middleware layer

- [ ] **3.1** Crear `get_user_preferences_middleware.dart` en
      `packages/middleware/lib/usecases/`
      - `@LazySingleton(as: GetUserPreferencesUseCase)`
- [ ] **3.2** Crear `save_user_preferences_middleware.dart` en
      `packages/middleware/lib/usecases/`
      - `@LazySingleton(as: SaveUserPreferencesUseCase)`
- [ ] **3.3** Registrar en DI (ejecutar build_runner en middleware)

### Fase 4: UI layer

- [ ] **4.1** Crear `userPreferencesProvider` en profile providers
      - `FutureProvider<UserPreferences?>`
      - Provider para guardar: `saveUserPreferencesProvider`
- [ ] **4.2** Añadir sección "Notificaciones" en ProfileScreen
      - 3 `SwitchListTile`: invitaciones eventos, invitaciones grupos, recordatorios
      - 1 selector dropdown: tiempo de recordatorio por defecto
      - Título de sección: "Notificaciones"
      - Los cambios se persisten inmediatamente al Firestore + local cache
- [ ] **4.3** Actualizar widget test `test/profile_screen_test.dart` para cubrir
      la nueva sección

### Fase 5: Integración con sistemas existentes

- [ ] **5.1** Actualizar `NotificationService._onForegroundMessage` y
      `_firebaseMessagingBackgroundHandler` para checkear preferences antes de
      mostrar notificación local según `data['channel']`
- [ ] **5.2** Actualizar Cloud Functions (`index.ts`) para checkear
      `users/{userId}/preferences/settings` antes de enviar push
- [ ] **5.3** Actualizar `AppReminderScheduler.scheduleForEvent` para checkear
      `eventReminders` antes de programar recordatorio
- [ ] **5.4** Actualizar `LogoutMiddleware` para limpiar FCM token
      (hoy no se elimina al cerrar sesión)
- [ ] **5.5** Actualizar `EventFormScreen` para que el dropdown de
      `notificarAntes` use `defaultReminderMinutes` de preferences como
      valor inicial

---

## Dependencias entre fases

```
Fase 1 (domain) ──→ Fase 2 (data) ──→ Fase 3 (middleware) ──→ Fase 4 (UI)
                                        │
                                        └──→ Fase 5 (integraciones)
```

- La Fase 4 puede empezar en paralelo con la Fase 3 (mockeando providers)
- La Fase 5 requiere Fase 1-3 completadas
- Cada `build_runner` debe ejecutarse después de crear/editar archivos anotados
