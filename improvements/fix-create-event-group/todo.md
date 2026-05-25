# Fix Crear Evento y Crear Grupo — Checklist

## Fase 1 — Domain: Añadir userId a los Params (10 min)
- [ ] `CreateEventParams`: añadir `creadorId`, actualizar `isValid` y `props`
- [ ] `GetUpcomingEventsParams`: añadir `userId`, actualizar `isValid` y `props`
- [ ] `GetCalendarEventsParams`: añadir `userId`, actualizar `isValid` y `props`
- [ ] `AcceptEventInvitationParams`: añadir `userId`, actualizar `isValid` y `props`
- [ ] `CreateGroupParams`: añadir `adminId`, actualizar `isValid` y `props`
- [ ] `GetMyGroupsParams`: añadir `userId`, actualizar `isValid` y `props`
- [ ] `LeaveGroupParams`: añadir `userId`, actualizar `isValid` y `props`
- [ ] Tests: actualizar `event_usecases_test.dart` y `group_usecases_test.dart`
- [ ] `dart test` en packages/domain

## Fase 2 — Data: Usar userId de los Params (20 min)
- [ ] `event_repository.dart`:
  - [ ] `createEvent()`: usar `params.creadorId`
  - [ ] `getUpcomingEvents()`: aceptar `String userId`
  - [ ] `getCalendarEvents()`: aceptar `String userId`
  - [ ] `acceptInvitation()`: usar `params.userId`
- [ ] `group_repository.dart`:
  - [ ] `createGroup()`: usar `params.adminId`, añadir `memberIds: [params.adminId]`
  - [ ] `getMyGroups()`: aceptar `String userId`
  - [ ] `leaveGroup()`: usar `params.userId`
  - [ ] `_generateCode()`: fix con `Random()` de `dart:math`
- [ ] Tests: actualizar `event_repository_test.dart` y `group_repository_test.dart`
- [ ] `dart test` en packages/data

## Fase 3 — Middleware: Inyectar authRepository + resolver userId (30 min)
- [ ] `create_event_middleware.dart`: inyectar `authRepository`, resolver userId
- [ ] `create_group_middleware.dart`: inyectar `authRepository`, resolver userId
- [ ] `get_upcoming_events_middleware.dart`: inyectar `authRepository`, pasar userId
- [ ] `get_calendar_events_middleware.dart`: inyectar `authRepository`, pasar userId
- [ ] `get_my_groups_middleware.dart`: inyectar `authRepository`, pasar userId
- [ ] `accept_event_invitation_middleware.dart`: inyectar `authRepository`, resolver userId
- [ ] `leave_group_middleware.dart`: inyectar `authRepository`, resolver userId
- [ ] Tests: actualizar tests de cada middleware con authRepository mockeado
- [ ] `dart test` en packages/middleware

## Fase 4 — UI: Actualizar providers y screens (15 min)
- [ ] Providers que usan `GetUpcomingEventsParams`: pasar `userId` desde `currentUserProvider`
- [ ] Providers que usan `GetCalendarEventsParams`: pasar `userId` desde `currentUserProvider`
- [ ] Providers que usan `GetMyGroupsParams`: pasar `userId` desde `currentUserProvider`
- [ ] `event_form_screen.dart`: eliminar `creadorId: ''` hardcodeado en ruta update
- [ ] `event_form_screen.dart`: mostrar snackbar en error de creación (en lugar de `(_) {}`)
- [ ] `groups_screen.dart`: añadir loading state al crear grupo
- [ ] Widget tests

## Fase 5 — DI + Compilación (5 min)
- [ ] `dart run build_runner build --delete-conflicting-outputs` en packages/middleware
- [ ] `flutter pub get && dart run build_runner build` en cayendario
- [ ] Verificar compilación sin errores
