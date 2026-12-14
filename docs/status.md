# Estado del proyecto (dashboard de contexto — no re-leer los docs)

## Qué es

**Cayendario** es una app Flutter para compartir eventos con amigos: creas un evento, invitas a personas o a grupos completos, los invitados aceptan/rechazan (con push), y todos reciben recordatorios locales antes del evento. Flujo principal = crear evento → invitar → notificar → recordar. Monorepo Melos con Clean Architecture (domain / data / middleware / ui).

Fuente de verdad del stack real: `pubspec.yaml` (raíz = workspace, `cayendario/pubspec.yaml` + `packages/*`) y `pubspec.lock` (versiones resueltas). La documentación original (`docs/context.md`) está desactualizada en varias áreas (ver "Deuda").

## Estado por fases (a 2026-05-25, último commit — verificadas contra código, no en ejecución/runtime)

| Fase | Estado |
|------|--------|
| Monorepo Melos + pubspecs de las 12 entidades del workspace (2026-05-22) | ✅ Completa |
| Domain (entidades + use cases abstractos), Data (models/datasources/repos con injectable), Middleware (mappers + use cases) (2026-05-22) | ✅ Completa |
| Tema M3 completo (AppColors + Plus Jakarta Sans) y ARB es/en (2026-05-22) | ✅ Completa |
| UI packages: login, dashboard, calendar, groups, event_form, profile + composición de app (router, DI, tema, l10n) (2026-05-22) | ✅ Completa |
| Notificaciones: FCM, locales (recordatorios), Cloud Functions, ciclo de vida del token (2026-05-22) | ✅ Completa |
| iOS: entitlements push + deep links, core desugaring (2026-05-25) | ✅ Completa |
| Fix APNS token ausente en simulador iOS (2026-05-25) | ✅ Completa |
| Fixes de `docs/improvements/` ya aplicados en código (userId en middlewares, `_generateCode`, tema persistente, selector de grupos en evento) | ✅ Aplicados aunque sus docs siguen con checkboxes vacíos |
| Prueba end-to-end runtime (auth real, push, deep links en dispositivo) | ⚠️ Pendiente de prueba |
| l10n en pantallas (wiring) | ❌ No hecho — infra wireada pero ~0 uso de `AppLocalizations` en packages (~115 strings hardcodeados en español) |

## Paquetes por feature (del manifest real: pubspec.yaml + versiones resueltas en pubspec.lock)

| Área | Paquete(s) | Versión manifest → lock |
|------|-----------|------------------------|
| Estado global | `flutter_riverpod` | ^2.6.0 → 2.6.1 (auth, theme, FutureProviders de UI) |
| Navegación / deep links | `go_router` | ^14.8.0 → 14.8.1 (StatefulShellRoute, redirect por auth) |
| DI | `get_it` + `injectable` (+ `injectable_generator`) | ^8.0.0 / ^2.3.0 → 8.3.0 / 2.7.1+4 (lazy singletons) |
| Firebase infra | `firebase_core` ^3.12.0 → 3.15.2 · `firebase_auth` ^5.5.0 → 5.7.0 · `firebase_messaging` ^15.2.0 → 15.2.10 · `firebase_storage` ^12.3.0 → 12.4.10 | — |
| Firestore | `cloud_firestore` (en `data`) | ^5.6.0 → 5.6.12 |
| Persistencia local | `sembast` | ^3.7.0 → 3.8.7 (DatabaseManager singleton, stores `events`/`groups`) |
| Data shaft | `data_shaft` ^1.1.3 · `ncc_data_shaft` ^1.0.2 · `ncc` ^1.0.0 · `cool_bedrock` ^2.0.0 (domain/data/middleware/UI) | resueltas tal cual |
| FP / errores | `fpdart` ^1.2.0 (Either), `equatable` ^2.0.7 → 2.0.8 (entidades) | — |
| Auth Google | `google_sign_in` | ^6.2.0 → 6.3.0 |
| Notificaciones locales | `flutter_local_notifications` + `timezone` | ^18.0.0 / ^0.9.4 → 18.0.1 / 0.9.4 (`zonedSchedule`) |
| Compartir código de grupo | `share_plus` | ^10.0.0 → 10.1.4 (usado SOLO en middleware) |
| Tema | `google_fonts` ^6.2.0 → 6.3.3 (Plus Jakarta Sans) · `shared_preferences` ^2.3.0 → 2.5.5 (persistencia ThemeMode) | — |
| i18n | `flutter_localizations` (SDK) + `intl` + dev `intl_utils` | ^0.20.0 → 0.20.3 / 2.8.14 |
| Modelos JSON | `json_annotation` + `json_serializable` | ^4.12.0 / ^6.8.0 → 4.12.0 / 6.14.0 |
| Branding / linting | `flutter_lints` ^6.0.0 · `flutter_native_splash` ^2.4.4 → 2.4.7 · `flutter_launcher_icons` ^0.14.3 → 0.14.4 · `flutter_gen` ^5.8.0 (assets) | — |
| Runner workspace | `melos` | ^7.3.0 → 7.7.0 (scripts analyze/test/build_runner) |
| Declarado sin uso real | `image_picker` | ^1.1.0 (0 usos en packages: la subida de foto es un stub) |

## Infraestructuras clave

- **Firebase Auth** — login/registro/Google/forgot-password; perfiles viven en Auth (displayName/photoURL).
- **Firestore** — `events/{id}/invitedUsers/{uid}` (estado pending/accepted/rejected), `groups/{id}/members/{uid}`, `fcm_tokens` (tokens push). Colección `users` y `users/{id}/preferences/settings` solo están planeadas.
- **Cloud Functions** (`cayendario/functions/src/index.ts`, TypeScript + package.json/tsconfig) — 3 triggers: `onEventCreated`, `onEventUpdated`, `onGroupMemberAdded` → push FCM leyendo `fcm_tokens`.
- **FCM** — push de invitaciones a evento/grupo; token: save al init/refresh, remove al logout.
- **sembast** — caché local offline de eventos y grupos.
- **Notificaciones locales** — recordatorio a `fecha - notificarAntes` minutos con timezone.
- **Deep links** — dominio `cayendario.julenserver.es`, ruta `/event/:id`; intent-filter Android + Associated Domains iOS.
- **Firebase Storage** — bucket `cayendario.firebasestorage.app` declarado, subida stub (`UnimplementedError`).
- **Design** — `docs/design/DESIGN.md` + mockups `docs/design/mockups/*.png`; launcher icon + splash nativos configurados.

## Arquitectura (recorrido del código + reglas vigentes)

- `/packages/domain` — entidades (Event, Group, UserProfile) y use cases abstractos; sin dependencias de Flutter.
- `/packages/data` — modelos json_serializable, datasources remotos (Firestore SDK) y locales (sembast), repositorios; `DatabaseManager`; modelo/datasource/repositorio de FCM tokens (+ `expandGroupIdsToUserIds` en `event_remote_datasource`).
- `/packages/middleware` — implementaciones `{x}_middleware.dart` anotadas `@LazySingleton()`; contiene el `ReminderScheduler` abstracto (con impl Noop) y el middleware de invitación que usa `share_plus`.
- `/packages/ui/theme` — tokens M3 (`AppColors`), `AppTheme` (GoogleFonts), `ThemeModeNotifier` (riverpod + shared_preferences).
- `/packages/ui/templates/{login,dashboard,calendar,groups,event_form,profile}` — features UI vía providers riverpod que resuelven use cases de get_it.
- `/cayendario` — composition root: `main.dart` (Firebase init + configureDependencies + `NotificationService.init`), `app.dart`, `router/`, `di/`, `l10n/` (generado), `services/{notification_service, reminder_scheduler_impl}.dart`, `functions/` (Cloud Functions TS).
- **Reglas de trabajo vigentes** (de docs/context.md): los colores viven SOLO en `ui_theme` (`AppColors`), prohibido hardcodearlos fuera; naming `{x}_middleware.dart` por caso de uso; errores de formulario: mensaje por campo + snackbar para errores generales; ejecutar `build_runner` tras cada edición de clases anotadas; `melos run analyze/test` como verificación global; mockups en `docs/design/mockups/` como referencia visual.

## Flujo end-to-end

1. **Login** (Google o email) → redirect por `authNotifierProvider` al shell de 4 tabs (dashboard, calendar, groups, profile).
2. **Crear evento** (`/event/add`) → selector de personas + selector visual de grupos → datasource expande `invitedGroupIds` a usuarios → doc `events` + subcolección de invitados pendientes.
3. **Push de invitación** → Cloud Functions (triggers sobre events/groups) → FCM a tokens de `fcm_tokens` → el app lo muestra como notificación local si está en foreground.
4. **Deep link `/event/:id`** → invitado: Aceptar/Rechazar (`updateInvitationStatus`); creador: modo edición; no logueado: login primero.
5. **Recordatorio** → al guardar el evento, `AppReminderScheduler.scheduleForEvent` agenda la notificación local; al logout se cancelan todos y se elimina el token FCM.
6. **Grupos** → crear (admin = current user, incluido en memberIds), unirse por código (`join_group_with_code`), compartir código con `share_plus`, salir del grupo.

## Mapa de docs

| Doc | Para qué consultar |
|-----|--------------------|
| `docs/context.md` | Stack, entidades, layout Firestore, rutas, design system, pantallas, permisos. Cuidado: desactualizado (omite FCM/Cloud Functions/ReminderScheduler/join-by-code) |
| `docs/design/DESIGN.md` | Design system visual (tokens, tipografía, componentes) |
| `docs/improvements/*/PLAN.md` | 11 planes abiertos con root-causes detallados (ver Deuda) |
| `docs/firebase/` | Reglas de Firestore/Storage e índices versionados |
| `cayendario/functions/src/index.ts` | Lógica server-side de pushes |
| `git log` | Las fechas/estado NO están en bitácoras: única fuente de "cuándo" es el historial |

## Deuda / pendientes de verificación

1. **Subida de foto de perfil** — `UploadPhotoMiddleware._uploadToStorage` lanza `UnimplementedError`; `image_picker` sin usos reales. Plan completo en `docs/improvements/firebase-storage-upload/` (decisión: persistir en Firestore **y también** en Auth para que `getCurrentUser` no cambie).
2. **Navegación al tocar una notificación** — `_navigateToEvent` es un no-op (`debugPrint`); sin `payload` ni `eventId` en el scheduler. Plan: `docs/improvements/notification-navigation/` (registrar GoRouter en GetIt; `GlobalKey` descartada por incompatible con go_router).
3. **l10n** — infra en app pero pantallas hardcodean ~115 strings. Plan: `docs/improvements/l10n-wiring/` (decisión: package `app_l10n` independiente para evitar dependencia circular cayendario ↔ templates).
4. **Config de notificaciones en perfil** — `UserPreferences` (Firestore + caché sembast + toggles) no implementado. Plan: `docs/improvements/notification-settings/notifications.md` (16 pasos, 5 fases).
5. **Life-cycle de recordatorios** — update no re-programa, sin botón de borrar evento en UI, `cancelForEvent` es código muerto, sin reconciliación al arrancar. Plan: `docs/improvements/reminder-lifecycle/`.
6. **Logo Google** — botón usa `Icons.login` genérico (viola branding); el asset debe vivir dentro del package `login` (no del app) por rutas de assets multi-package. Plan: `docs/improvements/google-sign-in-logo/`.
7. **Calendario** — sin flechas de año (±3 años) ni dialog rápido al tocar día. Plan: `docs/improvements/calendar-day-tap-dialog/` (decisión: NO migrar a `table_calendar`, mantener GridView custom).
8. **User/Group selectors y member profiles** — la capa de datos de usuarios compartida (`search_users`/`get_users_by_ids`) necesita colección `users` en Firestore; limitaciones documentadas (búsqueda solo por prefijo, `whereIn` máx 30 → batching). Plans: `docs/improvements/user-group-selectors/` + `docs/improvements/group-member-profiles/`.
9. **Tests incompletos** — `data` cubre mucho menos de lo previsto en docs/context.md (sin tests de datasources/repos/user_model); notificaciones/FCM sin tests; `cayendario/test/widget_test.dart` es un placeholder con TODO de mock Firebase. Última corrida de `melos run test`: sin verificar.
10. **Docs desalineados con código** — los planes de `docs/improvements/` muestran todos sus checkboxes sin marcar aunque varios fixes YA están en el código (userId propagado, `_generateCode` con `Random()`, tema persistente, selector de grupos). No fiarse de los checkboxes: verificar contra código.

## Features en detalle

### Autenticación completa
- **Qué hace:** entrar con Google o email/contraseña, crear cuenta y recuperar contraseña; la sesión controla el acceso a toda la app.
- **Cómo:** `firebase_auth` + `google_sign_in` en `auth_remote_datasource.dart`; middlewares `login`/`login_with_google`/`register`/`logout`/`forgot_password` (`@LazySingleton()`); `go_router` redirige según `authNotifierProvider` (riverpod StateNotifier).
- **Lo interesante:** el logout no solo cierra sesión: invalida providers de Riverpod en el router, elimina el token FCM y cancela recordatorios — root-cause de "notificaciones fantasma" resuelto en la fase de notificaciones.

### Dashboard
- **Qué hace:** resumen con próximos 7 días de eventos, scroll horizontal de grupos y mini-calendario del mes con dots de eventos; FAB para crear evento.
- **Cómo:** package `dashboard` (riverpod + use cases de middleware vía get_it); widgets propios `mini_calendar.dart`, `upcoming_event_card.dart`, `group_avatar.dart`; grid custom, sin librería de calendario.
- **Lo interesante:** se evaluó `table_calendar` y se descartó (docs de `calendar-day-tap-dialog`); el precio es duplicar arrays de meses/días entre `calendar_screen.dart` y `mini_calendar.dart`, con salida documentada: `DateFormat`/`intl`.

### Calendario
- **Qué hace:** calendario mensual a pantalla completa con navegación mes a mes; al pulsar un día lista sus eventos.
- **Cómo:** package `calendar` (riverpod + `intl` para fechas), grid custom derivado de `DateTime`.
- **Lo interesante:** el plan del dialog rápido documenta que el `onTap` del día solo hacía `setState` y fixes de type-safety; el dialog del día y las flechas de año siguen pendientes (Deuda 7).

### Grupos
- **Qué hace:** crear grupos, lista en grid 2 columnas, detalle con miembros (foto real si la hay), unirse compartiendo código, salir.
- **Cómo:** package `groups`; código generado con `Random()` en `group_repository.dart`; compartir vía `share_plus` desde `invite_to_group_middleware.dart`; el detalle resuelve nombres/fotos con `get_users_by_ids` y usa `CircleAvatar` (NetworkImage o inicial).
- **Lo interesante:** root-cause histórico documentado: la primera versión de `_generateCode()` usaba `DateTime.now().microsecond` (constante durante la ejecución → códigos idénticos tipo "AAAAAAAA"); fix aplicado con `Random()`. Decisión de producto: la invitación no envía email, se comparte el código con share sheet.

### Eventos (CRUD + invitaciones)
- **Qué hace:** crear/ver/editar eventos con fecha, hora, "todo el día", fechaFin, ubicación, color y recordatorio; invitar a personas y a grupos completos; los invitados aceptan/rechazan.
- **Cómo:** package `event_form` (depende internamente de `dashboard` y `calendar`); `cloud_firestore` con subcolección `invitedUsers` (pending/accepted/rejected); middlewares `create`/`update`/`delete`/`accept_event_invitation`; al guardar se agenda el recordatorio.
- **Lo interesante:** el bug más grave documentado del proyecto: userId hardcodeado a `''` en los repositorios → eventos/grupos vacíos o sin creador. El fix (propagar el usuario real con `authRepository.getCurrentUser()` en los middlewares) ya está aplicado en ~15 middlewares. Además `expandGroupIdsToUserIds` expande grupos a usuarios al escribir. Deuda declarada del mismo plan: snackbar en errores de creación y loading anti doble-click, en proceso.

### Perfil y tema
- **Qué hace:** ver/editar nombre y foto, cambiar tema claro/oscuro/sistema, cerrar sesión.
- **Cómo:** package `profile`; la persistencia del tema vive en `ui_theme` (`ThemeModeNotifier` + `shared_preferences`, key `themeMode`, default `system`) y `app.dart` reacciona vía riverpod; la foto se muestra con `Image.network` si existe `fotoUrl`.
- **Lo interesante:** el selector de tema original tenía 3 bugs documentados (`theme_fix/theme-fix.md`): solo hacía `Navigator.pop`, mostraba un check falso hardcodeado en "Claro" y el `themeMode` estaba hardcodeado a `system` en `app.dart`. Fix aplicado. El Notifier se colocó en `ui_theme` (no en `profile`) para evitar dependencias circulares — decisión de diseño explícita.

### Notificaciones push (FCM + Cloud Functions)
- **Qué hace:** push al ser invitado a un evento o grupo; presentación local cuando la app está en foreground; ciclo de vida del token.
- **Cómo:** `firebase_messaging` (token init/refresh, 3 canales Android: events/groups/reminders) + Cloud Functions TS que reaccionan a eventos/grupos y leen `fcm_tokens`; el lado app muestra la notificación local en foreground con `flutter_local_notifications`.
- **Lo interesante:** en el simulador iOS no existe APNS token (requisito para generar el FCM token) → hotfix dedicado que lo maneja gracefully. Cloud Functions existe en el repo pero docs/context.md no lo menciona: el doc original quedó atrás respecto al código.

### Recordatorios locales de eventos
- **Qué hace:** notificación X minutos antes del evento según `notificarAntes` (0/15/30/60/1440).
- **Cómo:** `flutter_local_notifications` + `timezone` (`zonedSchedule` con `TZDateTime`); interfaz `ReminderScheduler` en middleware con impl Noop para UI y impl real `AppReminderScheduler` registrada en la DI de la app; id de notificación = `eventId.hashCode`.
- **Lo interesante:** decisión de arquitectura: "interfaz en middleware, impl con plugin nativo en la app" — los packages UI no pueden depender de plugins nativos. Gap abierto documentado: update/delete/logout no gestionan cancel/reprograma (Deuda 5).

### Deep links
- **Qué hace:** abrir `https://cayendario.julenserver.es/event/:id` desde fuera de la app abre el evento (creador = edición; invitado = Aceptar/Rechazar; no logueado = login y después al evento).
- **Cómo:** `go_router` con ruta parametrizada; intent-filter Android + Associated Domains iOS (entitlements añadidos 2026-05-25).
- **Lo interesante:** push, entitlements y deep links se aterrizaron en los últimos commits del proyecto (`b27e41c`, `47ae834`); el "destino pendiente tras login" (`pendingDestinationProvider`) quedó anotado como mejora opcional pero recomendada en `notification-navigation/PLAN.md`.

## Documentación que faltó para cerrar este dashboard

- **Bitácoras con fechas** (WORKING/TODO/CHANGELOG): no existen — las fechas y el "qué cambió" solo salen del `git log`; cualquier estado "completa/verificada" descrito aquí es de código, no de ejecución.
- **Registro de tests ejecutados**: no hay evidencia de la última corrida de `melos run test/analyze`; el estado de pase es desconocido.
- **Estado real de `docs/improvements/`**: los planes no registran qué se aplicó; la correspondencia plan↔código se reconstruyó con greps (puede haber partes aplicadas que quedaron sin detectar).
- **Specs de Cloud Functions** (deployment/secretos de Admin SDK): no hay doc específico en el repo. Las reglas de seguridad de Firestore/Storage y los índices sí están versionados en `docs/firebase/`.
