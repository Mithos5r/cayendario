# Plan de Acción: Fix Crear Evento y Crear Grupo — Identidad de Usuario

## Objetivo

Reparar los flujos de "crear evento" y "crear grupo" para que **el ID del usuario autenticado se propague correctamente** desde la UI hasta Firestore, permitiendo que los datos creados sean atribuibles a su creador y recuperables en las pantallas de dashboard, calendario y grupos.

---

## Contexto: Estado actual

### Arquitectura

```
UI (getIt<UseCase>())
  → Middleware (sin authRepository)
    → Repository (userId hardcodeado a '')
      → RemoteDataSource → Firestore
```

El **ID del usuario autenticado nunca se captura ni se propaga** en ninguna capa. Todos los flujos relacionados con eventos y grupos usan `''` como userId.

### Stack

Flutter, Riverpod, go_router, Clean Architecture (domain / data / middleware / ui), Firestore, Firebase Auth, injectable

### Estado actual detallado

- [x] `CreateEventParams` en `packages/domain/lib/usecases/event_usecases.dart:32` — **sin campo `creadorId`**
- [x] `GetUpcomingEventsParams` en `event_usecases.dart:91` — **sin campo `userId`**
- [x] `GetCalendarEventsParams` en `event_usecases.dart:121` — **sin campo `userId`**
- [x] `AcceptEventInvitationParams` en `event_usecases.dart:211` — **sin campo `userId`**
- [x] `CreateGroupParams` en `packages/domain/lib/usecases/group_usecases.dart:36` — **sin campo `adminId`**
- [x] `GetMyGroupsParams` en `group_usecases.dart:67` — **sin campo `userId`**
- [x] `LeaveGroupParams` en `group_usecases.dart:152` — **sin campo `userId`**
- [x] `EventRepository.createEvent()` en `packages/data/lib/repositories/event_repository.dart:30` — `creadorId: ''`
- [x] `EventRepository.getUpcomingEvents()` en `event_repository.dart:49` — `getEventsForUser('')`
- [x] `EventRepository.getCalendarEvents()` en `event_repository.dart:61` — `getEventsByMonth('', ...)`
- [x] `EventRepository.acceptInvitation()` en `event_repository.dart:108` — `updateInvitationStatus(..., '', ...)`
- [x] `GroupRepository.createGroup()` en `packages/data/lib/repositories/group_repository.dart:28` — `adminId: ''`
- [x] `GroupRepository.createGroup()` en `group_repository.dart:24-32` — no añade creador a `memberIds`
- [x] `GroupRepository.getMyGroups()` en `group_repository.dart:42` — `getMyGroups('')`
- [x] `GroupRepository.leaveGroup()` en `group_repository.dart:76` — `leaveGroup(..., '')`
- [x] `GroupRepository._generateCode()` en `group_repository.dart:83-90` — bug: `DateTime.now().microsecond` constante, genera 8 chars idénticos
- [x] `CreateEventMiddleware` — sin `authRepository` inyectado
- [x] `CreateGroupMiddleware` — sin `authRepository` inyectado
- [x] `GetUpcomingEventsMiddleware` — sin `authRepository` inyectado
- [x] `GetCalendarEventsMiddleware` — sin `authRepository` inyectado
- [x] `GetMyGroupsMiddleware` — sin `authRepository` inyectado
- [x] `AcceptEventInvitationMiddleware` — sin `authRepository` inyectado
- [x] `LeaveGroupMiddleware` — sin `authRepository` inyectado
- [x] `EventFormScreen._saveEvent()` en `packages/ui/templates/event_form/lib/screen/event_form_screen.dart:519` — `creadorId: ''` en ruta update
- [x] `EventFormScreen._saveEvent()` en `event_form_screen.dart:457-504` — `result.fold((_){}, ...)` engulle errores en creación
- [x] `GroupsScreen._showCreateGroupDialog()` en `packages/ui/templates/groups/lib/screen/groups_screen.dart:170-191` — sin loading state
- [x] Providers (`myGroupsProvider`, `eventDetailProvider`) construyen params sin userId

---

## Problemas encontrados

### 🟥 Críticos

| # | Problema | Archivo:línea | Impacto |
|---|----------|---------------|---------|
| 1 | `CreateEventParams` sin `creadorId` | `event_usecases.dart:32-76` | El campo `creadorId` nunca llega al modelo. |
| 2 | `EventRepository.createEvent()` hardcodea `creadorId: ''` | `event_repository.dart:30` | Evento se guarda en Firestore sin creador. |
| 3 | `EventRepository.getUpcomingEvents()` pasa `''` como userId | `event_repository.dart:49` | `getEventsForUser('')` siempre devuelve vacío. |
| 4 | `EventRepository.getCalendarEvents()` pasa `''` como userId | `event_repository.dart:61` | `getEventsByMonth('', ...)` siempre devuelve vacío. |
| 5 | `CreateGroupParams` sin `adminId` | `group_usecases.dart:36-52` | El campo `adminId` nunca llega al modelo. |
| 6 | `GroupRepository.createGroup()` hardcodea `adminId: ''` | `group_repository.dart:28` | Grupo se guarda sin admin. |
| 7 | `GroupRepository.createGroup()` no añade creador a `memberIds` | `group_repository.dart:24-32` | `getMyGroups()` filtra por `memberIds`, creador nunca aparece. |
| 8 | `GroupRepository.getMyGroups()` pasa `''` como userId | `group_repository.dart:42` | `getMyGroups('')` siempre devuelve vacío. |
| 9 | `_generateCode()` bug: microsecond constante | `group_repository.dart:83-90` | Códigos predecibles (`"AAAAAAAA"`, `"BBBBBBBB"`). |

### 🟡 Moderados

| # | Problema | Archivo:línea | Impacto |
|---|----------|---------------|---------|
| 10 | 6 middlewares sin `authRepository` | `create_event_middleware.dart`, `create_group_middleware.dart`, `get_upcoming_events_middleware.dart`, `get_calendar_events_middleware.dart`, `get_my_groups_middleware.dart`, `accept_event_invitation_middleware.dart`, `leave_group_middleware.dart` | No pueden resolver el userId. |
| 11 | `AcceptEventInvitationParams` sin `userId` | `event_usecases.dart:211-225` | `updateInvitationStatus(..., '', ...)` no vincula al usuario. |
| 12 | `LeaveGroupParams` sin `userId` | `group_usecases.dart:152-162` | `leaveGroup(..., '')` no identifica quién sale. |
| 13 | `event_form_screen.dart` engulle errores en creación | `event_form_screen.dart:496-504` | Usuario no ve errores. |
| 14 | `groups_screen.dart` sin loading en creación | `groups_screen.dart:168-193` | Usuario puede pulsar múltiples veces. |
| 15 | Providers construyen params sin userId | `dashboard`, `calendar`, `groups` providers | No pueden pasar userId aunque se añada a params. |

---

## Decisión arquitectónica

Los middlewares resuelven el userId mediante `authRepository.getCurrentUser()` y lo inyectan en los params (o lo pasan al repositorio).

Este patrón **ya existe** en el proyecto:
- `UpdateProfileMiddleware` (`update_profile_middleware.dart:17`): llama `authRepository.getCurrentUser()` antes de actualizar
- `UploadPhotoMiddleware` (`upload_photo_middleware.dart:17`): llama `authRepository.getCurrentUser()` antes de subir

### Flujo corregido

```
UI (getIt<UseCase>())
  → Middleware (authRepository.getCurrentUser() → user.id)
    → Repository (userId real)
      → RemoteDataSource → Firestore
```

---

## Archivos involucrados

| Archivo | Acción | Fase |
|---------|--------|------|
| `packages/domain/lib/usecases/event_usecases.dart` | Modificar (4 params classes) | Fase 1 |
| `packages/domain/lib/usecases/group_usecases.dart` | Modificar (3 params classes) | Fase 1 |
| `packages/domain/test/usecases/event_usecases_test.dart` | Actualizar tests | Fase 1 |
| `packages/domain/test/usecases/group_usecases_test.dart` | Actualizar tests | Fase 1 |
| `packages/data/lib/repositories/event_repository.dart` | Modificar | Fase 2 |
| `packages/data/lib/repositories/group_repository.dart` | Modificar | Fase 2 |
| `packages/data/test/repositories/event_repository_test.dart` | Actualizar tests | Fase 2 |
| `packages/data/test/repositories/group_repository_test.dart` | Actualizar tests | Fase 2 |
| `packages/middleware/lib/usecases/create_event_middleware.dart` | Modificar | Fase 3 |
| `packages/middleware/lib/usecases/create_group_middleware.dart` | Modificar | Fase 3 |
| `packages/middleware/lib/usecases/get_upcoming_events_middleware.dart` | Modificar | Fase 3 |
| `packages/middleware/lib/usecases/get_calendar_events_middleware.dart` | Modificar | Fase 3 |
| `packages/middleware/lib/usecases/get_my_groups_middleware.dart` | Modificar | Fase 3 |
| `packages/middleware/lib/usecases/accept_event_invitation_middleware.dart` | Modificar | Fase 3 |
| `packages/middleware/lib/usecases/leave_group_middleware.dart` | Modificar | Fase 3 |
| `packages/middleware/lib/di/init.module.dart` | Regenerar (build_runner) | Fase 5 |
| `packages/middleware/test/usecases/*_test.dart` | Actualizar tests | Fase 3 |
| `packages/ui/templates/event_form/lib/screen/event_form_screen.dart` | Modificar | Fase 4 |
| `packages/ui/templates/event_form/lib/providers/event_form_provider.dart` | Modificar | Fase 4 |
| `packages/ui/templates/groups/lib/providers/groups_provider.dart` | Modificar | Fase 4 |
| `packages/ui/templates/dashboard/lib/providers/dashboard_provider.dart` (si existe) | Modificar | Fase 4 |
| `packages/ui/templates/calendar/lib/providers/calendar_provider.dart` (si existe) | Modificar | Fase 4 |

---

## Fase 1 — Domain Layer: Añadir userId a los Params

**Duración estimada:** 10 min  
**Depende de:** Nada  
**Bloquea a:** Fase 2, Fase 3, Fase 4

### 1.1 `event_usecases.dart`

#### `CreateEventParams` — añadir `creadorId`

```dart
class CreateEventParams extends Params {
  const CreateEventParams({
    required this.nombre,
    required this.fecha,
    required this.creadorId,      // ← NUEVO
    this.descripcion,
    this.hora,
    this.ubicacion,
    this.color,
    this.fechaFin,
    this.todoElDia = false,
    this.notificarAntes = 0,
    this.invitedUserIds = const [],
    this.invitedGroupIds = const [],
  });

  final String nombre;
  final String? descripcion;
  final DateTime fecha;
  final DateTime? hora;
  final String? ubicacion;
  final String? color;
  final DateTime? fechaFin;
  final bool todoElDia;
  final int notificarAntes;
  final List<String> invitedUserIds;
  final List<String> invitedGroupIds;
  final String creadorId;         // ← NUEVO

  @override
  bool get isValid => nombre.isNotEmpty && creadorId.isNotEmpty;  // ← MODIFICADO

  @override
  List<Object?> get props => [
    nombre,
    descripcion,
    fecha,
    hora,
    ubicacion,
    color,
    fechaFin,
    todoElDia,
    notificarAntes,
    invitedUserIds,
    invitedGroupIds,
    creadorId,                  // ← NUEVO
  ];
}
```

#### `GetUpcomingEventsParams` — añadir `userId`

```dart
class GetUpcomingEventsParams extends Params {
  const GetUpcomingEventsParams({required this.userId});  // ← MODIFICADO

  final String userId;                                    // ← NUEVO

  @override
  bool get isValid => userId.isNotEmpty;                  // ← MODIFICADO

  @override
  List<Object?> get props => [userId];                    // ← MODIFICADO
}
```

#### `GetCalendarEventsParams` — añadir `userId`

```dart
class GetCalendarEventsParams extends Params {
  const GetCalendarEventsParams({
    required this.userId,    // ← NUEVO
    required this.year,
    required this.month,
  });

  final String userId;      // ← NUEVO

  @override
  bool get isValid => userId.isNotEmpty && year > 2000 && month >= 1 && month <= 12;  // ← MODIFICADO

  @override
  List<Object?> get props => [userId, year, month];  // ← MODIFICADO
}
```

#### `AcceptEventInvitationParams` — añadir `userId`

```dart
class AcceptEventInvitationParams extends Params {
  const AcceptEventInvitationParams({
    required this.eventId,
    required this.userId,     // ← NUEVO
    required this.accept,
  });

  final String eventId;
  final String userId;        // ← NUEVO
  final bool accept;

  @override
  bool get isValid => eventId.isNotEmpty && userId.isNotEmpty;  // ← MODIFICADO

  @override
  List<Object?> get props => [eventId, userId, accept];         // ← MODIFICADO
}
```

### 1.2 `group_usecases.dart`

#### `CreateGroupParams` — añadir `adminId`

```dart
class CreateGroupParams extends Params {
  const CreateGroupParams({
    required this.nombre,
    required this.adminId,    // ← NUEVO
    this.descripcion,
    this.color,
  });

  final String nombre;
  final String adminId;       // ← NUEVO
  final String? descripcion;
  final String? color;

  @override
  bool get isValid => nombre.isNotEmpty && adminId.isNotEmpty;  // ← MODIFICADO

  @override
  List<Object?> get props => [nombre, adminId, descripcion, color];  // ← MODIFICADO
}
```

#### `GetMyGroupsParams` — añadir `userId`

```dart
class GetMyGroupsParams extends Params {
  const GetMyGroupsParams({required this.userId});  // ← MODIFICADO

  final String userId;                              // ← NUEVO

  @override
  bool get isValid => userId.isNotEmpty;            // ← MODIFICADO

  @override
  List<Object?> get props => [userId];              // ← MODIFICADO
}
```

#### `LeaveGroupParams` — añadir `userId`

```dart
class LeaveGroupParams extends Params {
  const LeaveGroupParams({
    required this.groupId,
    required this.userId,     // ← NUEVO
  });

  final String groupId;
  final String userId;        // ← NUEVO

  @override
  bool get isValid => groupId.isNotEmpty && userId.isNotEmpty;  // ← MODIFICADO

  @override
  List<Object?> get props => [groupId, userId];                 // ← MODIFICADO
}
```

### Tests

Actualizar `event_usecases_test.dart` y `group_usecases_test.dart`:
- Testear que `isValid` es `false` cuando los nuevos campos están vacíos
- Testear que `isValid` es `true` con valores válidos

---

## Fase 2 — Data Layer: Usar userId de los Params

**Duración estimada:** 20 min  
**Depende de:** Fase 1  
**Bloquea a:** Fase 3

### 2.1 `event_repository.dart`

#### `createEvent()` — usar `params.creadorId`

```dart
Future<Either<CreateEventFailure, Event>> createEvent(
  CreateEventParams params,
) async {
  try {
    final event = EventModel(
      id: '',
      nombre: params.nombre,
      descripcion: params.descripcion,
      fecha: params.fecha,
      hora: params.hora,
      creadorId: params.creadorId,    // ← ANTES: ''
      invitedUserIds: params.invitedUserIds,
      invitedGroupIds: params.invitedGroupIds,
      ubicacion: params.ubicacion,
      color: params.color,
      fechaFin: params.fechaFin,
      todoElDia: params.todoElDia,
      notificarAntes: params.notificarAntes,
    );
    final created = await remoteDataSource.createEvent(event);
    return Right(created.toEntity());
  } catch (e) {
    return Left(const CreateEventFailure());
  }
}
```

#### `getUpcomingEvents()` — aceptar y pasar `userId`

```dart
Future<Either<GetUpcomingEventsFailure, EventList>> getUpcomingEvents(
  String userId,                                     // ← NUEVO parámetro
) async {
  try {
    final events = await remoteDataSource.getEventsForUser(userId);  // ← ANTES: ''
    return Right(EventList(events.map((e) => e.toEntity()).toList()));
  } catch (e) {
    return Left(const GetUpcomingEventsFailure());
  }
}
```

#### `getCalendarEvents()` — aceptar y pasar `userId`

```dart
Future<Either<GetCalendarEventsFailure, EventList>> getCalendarEvents(
  String userId,                                     // ← NUEVO parámetro
  GetCalendarEventsParams params,
) async {
  try {
    final events = await remoteDataSource.getEventsByMonth(
      userId,                                        // ← ANTES: ''
      params.year,
      params.month,
    );
    return Right(EventList(events.map((e) => e.toEntity()).toList()));
  } catch (e) {
    return Left(const GetCalendarEventsFailure());
  }
}
```

#### `acceptInvitation()` — usar `params.userId`

```dart
Future<Either<AcceptEventInvitationFailure, Event>> acceptInvitation(
  AcceptEventInvitationParams params,
) async {
  try {
    final status = params.accept ? 'accepted' : 'rejected';
    await remoteDataSource.updateInvitationStatus(
      params.eventId,
      params.userId,                    // ← ANTES: ''
      status,
    );
    final event = await remoteDataSource.getEvent(params.eventId);
    return Right(event.toEntity());
  } catch (e) {
    return Left(const AcceptEventInvitationFailure());
  }
}
```

### 2.2 `group_repository.dart`

#### `createGroup()` — usar `params.adminId`, añadir a `memberIds`

```dart
Future<Either<CreateGroupFailure, Group>> createGroup(
  CreateGroupParams params,
) async {
  try {
    final group = GroupModel(
      id: '',
      nombre: params.nombre,
      descripcion: params.descripcion,
      adminId: params.adminId,                          // ← ANTES: ''
      memberIds: [params.adminId],                      // ← NUEVO: creador es miembro
      codigoInvitacion: _generateCode(),
      fechaCreacion: DateTime.now(),
      color: params.color,
    );
    final created = await remoteDataSource.createGroup(group);
    return Right(created.toEntity());
  } catch (e) {
    return Left(const CreateGroupFailure());
  }
}
```

#### `getMyGroups()` — aceptar y pasar `userId`

```dart
Future<Either<GetMyGroupsFailure, GroupList>> getMyGroups(
  String userId,                           // ← NUEVO parámetro
) async {
  try {
    final groups = await remoteDataSource.getMyGroups(userId);  // ← ANTES: ''
    return Right(GroupList(groups.map((g) => g.toEntity()).toList()));
  } catch (e) {
    return Left(const GetMyGroupsFailure());
  }
}
```

#### `leaveGroup()` — usar `params.userId`

```dart
Future<Either<LeaveGroupFailure, Group>> leaveGroup(
  LeaveGroupParams params,
) async {
  try {
    final group = await remoteDataSource.getGroup(params.groupId);
    await remoteDataSource.leaveGroup(params.groupId, params.userId);  // ← ANTES: ''
    return Right(group.toEntity());
  } catch (e) {
    return Left(const LeaveGroupFailure());
  }
}
```

#### `_generateCode()` — fix con `dart:math`

```dart
import 'dart:math';

// ...

String _generateCode() {
  final chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final random = Random();
  return List.generate(8, (_) => chars[random.nextInt(chars.length)]).join();
}
```

### Tests

Actualizar `event_repository_test.dart` y `group_repository_test.dart`:
- Pasar userId real en lugar de `''`
- Testear que `creadorId`/`adminId` se usan correctamente
- Testear que `memberIds` incluye al admin

---

## Fase 3 — Middleware: Inyectar authRepository y resolver userId

**Duración estimada:** 30 min  
**Depende de:** Fase 1, Fase 2  
**Bloquea a:** Fase 5

### 3.1 `create_event_middleware.dart`

```dart
@LazySingleton(as: CreateEventUseCase)
class CreateEventMiddleware extends CreateEventUseCase {
  CreateEventMiddleware({
    required this.eventRepository,
    required this.authRepository,            // ← NUEVO
  });

  final EventRepository eventRepository;
  final AuthRepository authRepository;       // ← NUEVO

  @override
  Future<Either<CreateEventFailure, Event>> execute(CreateEventParams params) async {
    final userResult = await authRepository.getCurrentUser();  // ← NUEVO
    return userResult.fold(
      (failure) => Left(const CreateEventFailure()),
      (user) => eventRepository.createEvent(
        CreateEventParams(                   // ← Reconstruir params con creadorId
          nombre: params.nombre,
          fecha: params.fecha,
          hora: params.hora,
          descripcion: params.descripcion,
          ubicacion: params.ubicacion,
          color: params.color,
          fechaFin: params.fechaFin,
          todoElDia: params.todoElDia,
          notificarAntes: params.notificarAntes,
          invitedUserIds: params.invitedUserIds,
          invitedGroupIds: params.invitedGroupIds,
          creadorId: user.id,                // ← NUEVO
        ),
      ),
    );
  }
}
```

### 3.2 `create_group_middleware.dart`

Mismo patrón:

```dart
@LazySingleton(as: CreateGroupUseCase)
class CreateGroupMiddleware extends CreateGroupUseCase {
  CreateGroupMiddleware({
    required this.groupRepository,
    required this.authRepository,            // ← NUEVO
  });

  final GroupRepository groupRepository;
  final AuthRepository authRepository;       // ← NUEVO

  @override
  Future<Either<CreateGroupFailure, Group>> execute(CreateGroupParams params) async {
    final userResult = await authRepository.getCurrentUser();  // ← NUEVO
    return userResult.fold(
      (failure) => Left(const CreateGroupFailure()),
      (user) => groupRepository.createGroup(
        CreateGroupParams(                   // ← Reconstruir params con adminId
          nombre: params.nombre,
          descripcion: params.descripcion,
          color: params.color,
          adminId: user.id,                  // ← NUEVO
        ),
      ),
    );
  }
}
```

### 3.3 `get_upcoming_events_middleware.dart`

```dart
@LazySingleton(as: GetUpcomingEventsUseCase)
class GetUpcomingEventsMiddleware extends GetUpcomingEventsUseCase {
  GetUpcomingEventsMiddleware({
    required this.eventRepository,
    required this.authRepository,            // ← NUEVO
  });

  final EventRepository eventRepository;
  final AuthRepository authRepository;       // ← NUEVO

  @override
  Future<Either<GetUpcomingEventsFailure, EventList>> execute(
    GetUpcomingEventsParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();        // ← NUEVO
    return userResult.fold(
      (failure) => Left(const GetUpcomingEventsFailure()),
      (user) => eventRepository.getUpcomingEvents(user.id),          // ← NUEVO: pasa userId
    );
  }
}
```

### 3.4 `get_calendar_events_middleware.dart`

```dart
@LazySingleton(as: GetCalendarEventsUseCase)
class GetCalendarEventsMiddleware extends GetCalendarEventsUseCase {
  GetCalendarEventsMiddleware({
    required this.eventRepository,
    required this.authRepository,            // ← NUEVO
  });

  final EventRepository eventRepository;
  final AuthRepository authRepository;       // ← NUEVO

  @override
  Future<Either<GetCalendarEventsFailure, EventList>> execute(
    GetCalendarEventsParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();        // ← NUEVO
    return userResult.fold(
      (failure) => Left(const GetCalendarEventsFailure()),
      (user) => eventRepository.getCalendarEvents(user.id, params),  // ← NUEVO: pasa userId
    );
  }
}
```

### 3.5 `get_my_groups_middleware.dart`

```dart
@LazySingleton(as: GetMyGroupsUseCase)
class GetMyGroupsMiddleware extends GetMyGroupsUseCase {
  GetMyGroupsMiddleware({
    required this.groupRepository,
    required this.authRepository,            // ← NUEVO
  });

  final GroupRepository groupRepository;
  final AuthRepository authRepository;       // ← NUEVO

  @override
  Future<Either<GetMyGroupsFailure, GroupList>> execute(
    GetMyGroupsParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();      // ← NUEVO
    return userResult.fold(
      (failure) => Left(const GetMyGroupsFailure()),
      (user) => groupRepository.getMyGroups(user.id),              // ← NUEVO: pasa userId
    );
  }
}
```

### 3.6 `accept_event_invitation_middleware.dart`

```dart
@LazySingleton(as: AcceptEventInvitationUseCase)
class AcceptEventInvitationMiddleware extends AcceptEventInvitationUseCase {
  AcceptEventInvitationMiddleware({
    required this.eventRepository,
    required this.authRepository,            // ← NUEVO
  });

  final EventRepository eventRepository;
  final AuthRepository authRepository;       // ← NUEVO

  @override
  Future<Either<AcceptEventInvitationFailure, Event>> execute(
    AcceptEventInvitationParams params,
  ) async {
    final userResult = await authRepository.getCurrentUser();            // ← NUEVO
    return userResult.fold(
      (failure) => Left(const AcceptEventInvitationFailure()),
      (user) => eventRepository.acceptInvitation(
        AcceptEventInvitationParams(                                     // ← Reconstruir params
          eventId: params.eventId,
          accept: params.accept,
          userId: user.id,                                               // ← NUEVO
        ),
      ),
    );
  }
}
```

### 3.7 `leave_group_middleware.dart`

```dart
@LazySingleton(as: LeaveGroupUseCase)
class LeaveGroupMiddleware extends LeaveGroupUseCase {
  LeaveGroupMiddleware({
    required this.groupRepository,
    required this.authRepository,            // ← NUEVO
  });

  final GroupRepository groupRepository;
  final AuthRepository authRepository;       // ← NUEVO

  @override
  Future<Either<LeaveGroupFailure, Group>> execute(LeaveGroupParams params) async {
    final userResult = await authRepository.getCurrentUser();            // ← NUEVO
    return userResult.fold(
      (failure) => Left(const LeaveGroupFailure()),
      (user) => groupRepository.leaveGroup(
        LeaveGroupParams(                                                // ← Reconstruir params
          groupId: params.groupId,
          userId: user.id,                                               // ← NUEVO
        ),
      ),
    );
  }
}
```

### Tests

Actualizar tests de cada middleware con `authRepository` mockeado:
- Mockear `AuthRepository` para que `getCurrentUser()` devuelva un `UserProfile` con ID conocido
- Verificar que el userId correcto se pasa al repositorio

---

## Fase 4 — UI Layer: Actualizar providers y screens

**Duración estimada:** 15 min  
**Depende de:** Fase 1  
**Bloquea a:** Nada

**Nota:** Los middlewares de las Fase 3 ahora resuelven el userId automáticamente. Sin embargo, los providers que construyen params (como `GetUpcomingEventsParams`, `GetCalendarEventsParams`, `GetMyGroupsParams`) necesitan pasar el userId aunque el middleware lo sobrescriba, porque el `isValid` ahora lo requiere.

### 4.1 Providers que usan `GetUpcomingEventsParams`

Buscar usos de `GetUpcomingEventsParams` en la UI:

```dart
// Antes:
final result = await useCase.execute(const GetUpcomingEventsParams());

// Después:
final user = await ref.read(currentUserProvider.future);
final result = await useCase.execute(
  GetUpcomingEventsParams(userId: user!.id),
);
```

### 4.2 Providers que usan `GetCalendarEventsParams`

```dart
// Antes:
final result = await useCase.execute(
  GetCalendarEventsParams(year: year, month: month),
);

// Después:
final user = await ref.read(currentUserProvider.future);
final result = await useCase.execute(
  GetCalendarEventsParams(userId: user!.id, year: year, month: month),
);
```

### 4.3 Providers que usan `GetMyGroupsParams`

```dart
// Antes:
final result = await useCase.execute(const GetMyGroupsParams());

// Después:
final user = await ref.read(currentUserProvider.future);
final result = await useCase.execute(
  GetMyGroupsParams(userId: user!.id),
);
```

### 4.4 `event_form_screen.dart` — eliminar `creadorId: ''` hardcodeado

```dart
// Ruta update (línea 519 aprox):
// Antes:
creadorId: '',
// Después:
creadorId: widget.event?.creadorId ?? '',  // o cargar desde el evento existente
```

### 4.5 `event_form_screen.dart` — mejorar manejo de errores

```dart
result.fold(
  (failure) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message ?? 'Error al crear evento')),
      );
    }
  },
  (event) async {
    // ... scheduler ...
  },
);
```

### 4.6 `groups_screen.dart` — añadir loading state en creación

```dart
FilledButton(
  onPressed: () async {
    if (nameController.text.trim().isEmpty) return;
    // Deshabilitar botón durante creación
    setState(() => /* loading indicator */);
    final useCase = getIt<CreateGroupUseCase>();
    final result = await useCase.execute(
      CreateGroupParams(
        nombre: nameController.text.trim(),
        descripcion: descController.text.trim().isEmpty
            ? null
            : descController.text.trim(),
        // adminId: ...  ← el middleware lo resuelve
      ),
    );
    // ...
  },
  child: const Text('Crear'),
),
```

---

## Fase 5 — DI: Regenerar módulos injectable

**Duración estimada:** 5 min  
**Depende de:** Fase 3

```bash
cd packages/middleware && dart run build_runner build --delete-conflicting-outputs
```

Esto regenera `packages/middleware/lib/di/init.module.dart` con las nuevas dependencias de `authRepository` en los middlewares.

### Verificar compilación

```bash
cd cayendario && flutter pub get && dart run build_runner build --delete-conflicting-outputs
```

---

## Dependencias entre fases

```
Fase 1 (Domain params) ──► Fase 2 (Data repositories) ──► Fase 3 (Middleware resolve userId) ──► Fase 5 (DI build_runner)
  │
  └──► Fase 4 (UI providers)
```

- **Fase 1** debe hacerse primero (cambia la interfaz de params)
- **Fase 2** y **Fase 4** pueden hacerse en paralelo después de Fase 1
- **Fase 3** requiere Fase 1 y Fase 2
- **Fase 5** requiere Fase 3

---

## Comandos útiles

```bash
# Regenerar DI de middleware (después de Fase 3)
cd ~/cayendario/packages/middleware
dart run build_runner build --delete-conflicting-outputs

# Verificar compilación
cd ~/cayendario/cayendario
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# Tests
cd ~/cayendario/packages/domain && dart test
cd ~/cayendario/packages/data && dart test
cd ~/cayendario/packages/middleware && dart test
```

---

## Referencias

- `packages/middleware/lib/usecases/update_profile_middleware.dart` — patrón de middleware que resuelve userId
- `packages/middleware/lib/usecases/upload_photo_middleware.dart` — patrón de middleware que resuelve userId
- `packages/domain/lib/usecases/event_usecases.dart` — params a modificar
- `packages/domain/lib/usecases/group_usecases.dart` — params a modificar
- `packages/data/lib/repositories/event_repository.dart` — repositorio a modificar
- `packages/data/lib/repositories/group_repository.dart` — repositorio a modificar
- `packages/middleware/lib/di/init.module.dart` — DI a regenerar
- `packages/ui/templates/event_form/lib/screen/event_form_screen.dart` — UI a modificar
- `packages/ui/templates/groups/lib/screen/groups_screen.dart` — UI a modificar
