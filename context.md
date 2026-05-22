# Cayendario

App para compartir eventos con amigos.

## Stack técnico
- **Framework:** Flutter (Dart SDK ^3.11.3)
- **Estado:** Riverpod (flutter_riverpod)
- **Router:** go_router (StatefulShellRoute con BottomNavigationBar)
- **DI:** get_it + injectable (lazy singleton)
- **Assets:** flutter_gen
- **Data layer:** ncc_data_shaft + data_shaft + ncc (network_cool_client)
- **Local storage:** sembast
- **Backend:** Firebase (Auth + Firestore + Storage + FCM)
- **Auth:** Firebase Auth + Google Sign-In + Email/Password
- **Deep links:** cayendario.julenserver.es
- **Monorepo:** Melos v7+ workspace
- **Arquitectura:** Clean Architecture (domain / data / middleware / ui)
- **Internacionalización:** Flutter ARB oficial (flutter_localizations + intl)
- **Notificaciones:** flutter_local_notifications + Firebase Cloud Messaging (FCM)

## Estructura
- `/packages/domain` — Entidades y casos de uso abstractos
- `/packages/data` — Datasources remotos (Firebase SDK + ncc_data_shaft), locales (sembast), modelos, repositorios
- `/packages/middleware` — Implementaciones de casos de uso, mappers
- `/packages/ui/theme` — Tema claro/oscuro
- `/packages/ui/templates/{login,dashboard,calendar,groups,event_form,profile}` — Features
- `/cayendario` — App principal (composition root)

## Entidades

### Event
| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | String | Firestore doc ID |
| nombre | String | Nombre del evento |
| descripcion | String? | Descripción |
| fecha | DateTime | Fecha del evento |
| hora | DateTime? | Hora |
| creadorId | String | User ID del creador |
| invitedUserIds | List\<String\> | Usuarios invitados |
| invitedGroupIds | List\<String\> | Grupos invitados |
| ubicacion | String? | Ubicación texto libre |
| color | String? | Hex color |
| fechaFin | DateTime? | Fecha fin |
| todoElDia | bool | Si es todo el día |
| notificarAntes | int | Minutos antes para notificar |

Firestore: `events/{id}/invitedUsers/{userId}` con campo `estado: pending/accepted/rejected`

### Group
| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | String | Firestore doc ID |
| nombre | String | Nombre del grupo |
| descripcion | String? | Descripción |
| fotoUrl | String? | URL foto |
| adminId | String | Creador/admin |
| memberIds | List\<String\> | Miembros |
| color | String? | Hex color |
| codigoInvitacion | String | Generado por sistema |
| fechaCreacion | DateTime | |

Firestore: `groups/{id}/members/{userId}` con campo `fechaUnion`

### UserProfile
| Campo | Tipo |
|-------|------|
| id | String |
| email | String |
| nombre | String |
| fotoUrl | String? |

## Middleware naming
Cada caso de uso en `packages/middleware/lib/usecases/` va en su propio archivo `{nombre_caso_uso}_middleware.dart` anotado con `@LazySingleton()`.

Casos de uso:
- login_middleware, register_middleware, logout_middleware, get_current_user_middleware
- create_event_middleware, get_upcoming_events_middleware, get_calendar_events_middleware
- update_event_middleware, delete_event_middleware, accept_event_invitation_middleware
- create_group_middleware, get_my_groups_middleware, get_group_middleware
- invite_to_group_middleware, leave_group_middleware
- update_profile_middleware, upload_photo_middleware

## Design System
- El design system completo está definido en `cayendario/design/DESIGN.md`
- **Todos los colores se definen exclusivamente en `packages/ui/theme` (clase `AppColors`)**
- **Ningún package fuera de `ui/theme` puede hardcodear colores**
- Si se necesita un color no definido, se añade primero a `ui/theme` y se importa desde allí
- Las imágenes de referencia visual están en `cayendario/design/mockups/{pantalla}.png`

### Colors (Material 3)
| Token | Light | Dark |
|-------|-------|------|
| primary | `#7e4a8a` | `#efb1f9` |
| on-primary | `#ffffff` | `#381e43` |
| primary-container | `#ce93d8` | `#643370` |
| on-primary-container | `#592865` | `#fdd6ff` |
| secondary | `#006398` | `#94ccff` |
| on-secondary | `#ffffff` | `#00344c` |
| secondary-container | `#6cbdfe` | `#004b74` |
| on-secondary-container | `#004b75` | `#cde5ff` |
| surface | `#fdf7ff` | `#1c1b20` |
| on-surface | `#1c1b20` | `#f5eff7` |
| surface-variant | `#e6e1e8` | `#4d444d` |
| error | `#ba1a1a` | `#ffb4ab` |
| error-container | `#ffdad6` | `#93000a` |

### Typography
- **Font family:** Plus Jakarta Sans
- **Headlines:** semibold (600), 28-32px
- **Title:** medium (500) / semibold (600), 16-22px
- **Body:** regular (400), 14-16px, letter-spacing 0.25-0.5px
- **Label:** medium (500), 12-14px, letter-spacing 0.1-0.5px

### Shapes
| Nivel | Tamaño | Uso |
|-------|--------|-----|
| sm | 4px | — |
| md | 12px | Botones, inputs |
| lg | 16px | Cards, bottom sheets |
| xl | 24px | FABs, banners |
| full | 9999px | Chips, badges |

### Elevation
- **Level 0:** Flat (background, page areas)
- **Level 1:** Card default (2% primary tint + shadow blur: 4px, Y: 2px, opacity: 0.05)
- **Level 2:** Hover/active card (5% primary tint)
- **Level 3:** FAB / Dialogs (8% primary tint)
- **Bottom Nav:** Semi-transparent con backdrop blur 20px (glassmorphism)

### Input Fields
- Filled text fields con background `surface-variant`
- Bottom stroke, rounded top corners (8px)
- Focused stroke: primary color

## Navegación
| Ruta | Pantalla | BottomNav |
|------|----------|-----------|
| `/login` | LoginScreen | No |
| `/create-account` | CreateAccountScreen | No |
| `/forgot-password` | ForgotPasswordScreen | No |
| `/` | ShellRoute | Sí (4 tabs) |
| `/dashboard` | DashboardScreen | Tab 0 |
| `/calendar` | CalendarScreen | Tab 1 |
| `/groups` | GroupsScreen | Tab 2 |
| `/profile` | ProfileScreen | Tab 3 |
| `/event/add` | EventFormScreen (crear) | No |
| `/event/:id` | EventFormScreen (ver/editar deep link) | No |
| `/group/:id` | GroupDetailScreen | No |

## Deep links
- **Dominio:** cayendario.julenserver.es
- **Ruta:** /event/:id — abre el evento en modo solo lectura
  - Si el usuario NO está logueado → redirige a /login y después al evento
  - Si el usuario es el creador → muestra el evento en modo edición
  - Si el usuario es invitado → muestra opciones Aceptar/Rechazar
- **Android:** intent-filter en AndroidManifest.xml
- **iOS:** Associated Domains + apple-app-site-association

## Firestore reglas de seguridad
- Solo usuarios autenticados pueden leer/escribir
- Los usuarios solo ven/modifican sus propios datos o datos de grupos a los que pertenecen
- Los eventos son visibles para el creador y los invitados

## Assets
- `cayendario/assets/images/` — imágenes placeholder para perfiles y grupos
- `cayendario/design/mockups/` — mockups de referencia visual: `login.png`, `sign_up.png`, `login_email_sign_in.png`, `forgot_password.png`, `dashboard.png`, `calendar.png`, `groups.png`, `group_details.png`, `create_event.png`, `profile.png`
- Generado con flutter_gen

## DI (injectable)
- `data` y `middleware` paquetes: @LazySingleton() en datasources, repositorios y use case impls
- `cayendario` app: @InjectableInit que importa las configs de data + middleware
- UI packages: acceden via riverpod providers que resuelven de get_it

## Internacionalización
- Flutter ARB oficial (flutter_localizations + intl)
- Archivos ARB en `cayendario/lib/l10n/`
- Idiomas: español (app_es.arb) e inglés (app_en.arb) mínimo
- Todos los strings visibles externalizados
- Generado con build_runner + intl_utils

## Formularios y errores
- **Validación por campo:** mensaje de error debajo del input en color error (#ba1a1a)
- **Errores generales:** Snackbar en la parte inferior (red, servidor, cuota, etc.)

## Notificaciones
- **Locales:** flutter_local_notifications para recordatorios de eventos (campo notificarAntes)
- **Push:** Firebase Cloud Messaging (FCM) para notificar cuando alguien te invita a un evento o grupo

## Especificaciones de pantallas

### LoginScreen
- **Ruta:** /login
- **Estados:** no logueado, cargando, error
- **UI:**
  - Pantalla de bienvenida con ilustración + texto "Comparte eventos con tus amigos"
  - Botón "Continuar con Google"
  - Enlace "O usa email y contraseña"
  - Al pulsar email → formulario email + password + botón "Iniciar sesión"
  - Enlace "¿No tienes cuenta? Regístrate" → navega a /create-account
  - Enlace "¿Olvidaste tu contraseña?" → navega a /forgot-password
- **Loading:** Botón deshabilitado con indicador circular
- **Error:** Snackbar con mensaje (cuenta no existe, credenciales inválidas, etc.)
- **Éxito:** Navega a /

### CreateAccountScreen
- **Ruta:** /create-account
- **Estados:** cargando, error, éxito
- **UI:**
  - Ilustración en la parte superior
  - Título: "Create Account"
  - Subtítulo descriptivo
  - Formulario: Nombre, Email, Password, Confirm Password
  - Botón "Sign Up"
  - Enlace "Already have an account? **Sign In**" → navega a /login
- **Loading:** Botón deshabilitado con indicador circular
- **Error field:** Texto en rojo debajo del campo inválido
- **Error general:** Snackbar
- **Éxito:** Navega a /dashboard

### ForgotPasswordScreen
- **Ruta:** /forgot-password
- **Estados:** cargando, error, éxito
- **UI:**
  - Icono de recuperación en la parte superior
  - Texto descriptivo: "Enter your email and we'll send you a reset link"
  - Campo Email
  - Botón "Send Reset Link"
  - Enlace "Back to Sign In" → navega a /login
- **Loading:** Botón deshabilitado con indicador circular
- **Error field:** Texto en rojo debajo del campo
- **Error general:** Snackbar
- **Éxito:** Snackbar "Revisa tu correo" + redirige a /login

### DashboardScreen
- **Ruta:** /dashboard (tab 0 del BottomNav)
- **Scroll vertical** con 3 secciones en orden:
  1. **Próximos eventos** — Tarjetas de eventos en los próximos 7 días. Cada tarjeta: nombre, fecha, hora, color, indicador de invitación pendiente
  2. **Tus grupos** — Scroll horizontal con avatares circulares de grupos. Al pulsar → navega a /group/:id
  3. **Mini calendario** — table_calendar del mes actual con dots en días con eventos
- **FAB:** + flotante abajo a la derecha → navega a /event/add
- **Empty states:** "No tienes eventos próximos" / "Todavía no tienes grupos" + botón de acción

### CalendarScreen
- **Ruta:** /calendar (tab 1 del BottomNav)
- table_calendar a pantalla completa con flechas mes a mes y flechas año a año (±3 años)
- Al pulsar día → dialog rápido con: nombre del evento, hora, selector rápido de invitados + botón "Más detalles →" para ir a /event/add
- Debajo del calendario: lista de eventos del día seleccionado
- **Empty state:** "No hay eventos este día" + icono

### GroupsScreen
- **Ruta:** /groups (tab 2 del BottomNav)
- Grid 2 columnas de tarjetas de grupo. Cada tarjeta: foto, nombre, nº miembros
- FAB + para crear grupo
- **Empty state:** "Todavía no tienes grupos" + botón "Crear grupo"

### GroupDetailScreen
- **Ruta:** /group/:id (no está en BottomNav, se navega desde GroupsScreen)
- Foto grande del grupo
- Nombre, descripción
- Código de invitación (generado por sistema, con botón copiar)
- Grid de miembros (foto + nombre)
- Botón "Invitar miembros" → bottom sheet con campo email + botón "Enviar invitación"
  - La invitación se hace compartiendo el código (no envía email automático)
- Botón "Salir del grupo" → confirmación → volver a GroupsScreen
- Solo el admin puede editar nombre/descripción/foto

### EventFormScreen
- **Ruta:** /event/add (crear), /event/:id (editar/ver)
- **Orden de campos:**
  1. Nombre del evento (requerido)
  2. Fecha (requerido, date picker)
  3. Hora (con toggle "Todo el día")
  4. Invitar personas (selector de usuarios)
  5. Invitar grupos (selector de grupos)
  6. "Más opciones" expandible:
     - Descripción
     - Fecha fin (toggle "¿Tiene fecha fin?")
     - Ubicación
     - Color picker
     - Notificar antes (selector minutos: 0, 15, 30, 60, 1440)
- **Modos:**
  - **Crear** (/event/add): campos vacíos, botón "Crear evento"
  - **Ver invitado** (/event/:id deep link como invitado): solo lectura, botones "Aceptar" / "Rechazar" + "Volver"
  - **Ver creador** (/event/:id deep link como creador): modo edición

### ProfileScreen
- **Ruta:** /profile (tab 3 del BottomNav)
- Foto de perfil grande (circular, editable)
- Nombre, email
- Botón "Editar perfil" → cambiar nombre + foto (image_picker → Firebase Storage)
- Selector de tema: Claro / Oscuro / Seguir sistema
- Botón "Acerca de" → versión de la app
- Botón "Cerrar sesión" → confirmación → vuelve a /login

## Tests

### Unit tests

| Capa | Archivo | Qué testear |
|------|---------|-------------|
| domain | `test/entities/event_test.dart` | Creación, Equatable props, copyWith |
| domain | `test/entities/group_test.dart` | Creación, Equatable props, copyWith |
| domain | `test/entities/user_profile_test.dart` | Creación, Equatable props |
| domain | `test/usecases/event_usecases_test.dart` | Params validations |
| domain | `test/usecases/group_usecases_test.dart` | Params validations |
| domain | `test/usecases/auth_usecases_test.dart` | Params validations |
| data | `test/models/event_model_test.dart` | fromMap, toMap, fromJson, toJson |
| data | `test/models/group_model_test.dart` | fromMap, toMap |
| data | `test/models/user_model_test.dart` | fromMap, toMap |
| data | `test/datasources/remote/event_remote_datasource_test.dart` | CRUD con Firebase mocked |
| data | `test/datasources/remote/group_remote_datasource_test.dart` | CRUD con Firebase mocked |
| data | `test/datasources/local/event_local_datasource_test.dart` | Sembast operations |
| data | `test/datasources/local/group_local_datasource_test.dart` | Sembast operations |
| data | `test/repositories/event_repository_test.dart` | Repository con datasource mockeado |
| data | `test/repositories/group_repository_test.dart` | Repository con datasource mockeado |
| data | `test/repositories/auth_repository_test.dart` | Repository con datasource mockeado |
| middleware | `test/mappers/event_mapper_test.dart` | EventModel ↔ Event |
| middleware | `test/mappers/group_mapper_test.dart` | GroupModel ↔ Group |
| middleware | `test/mappers/user_mapper_test.dart` | UserModel ↔ UserProfile |
| middleware | `test/usecases/*_test.dart` | Cada use case impl con repository mockeado |

### Widget tests

| Archivo | Qué testear |
|---------|-------------|
| `ui/templates/login/test/login_screen_test.dart` | Renderiza bienvenida, botón Google, enlace email. Al pulsar email → formulario visible. Login exitoso navega. Error muestra snackbar |
| `ui/templates/login/test/create_account_screen_test.dart` | Renderiza título, subtítulo, formulario. Sign Up exitoso navega. Error campo inválido muestra mensaje |
| `ui/templates/login/test/forgot_password_screen_test.dart` | Renderiza icono, texto, campo email. Send exitoso muestra snackbar. Error campo vacío muestra mensaje |
| `ui/templates/dashboard/test/dashboard_screen_test.dart` | Renderiza 3 secciones. Empty states visibles sin datos. FAB presente y navega a /event/add |
| `ui/templates/calendar/test/calendar_screen_test.dart` | Calendario se renderiza. Al pulsar día → dialog aparece. Lista eventos del día |
| `ui/templates/groups/test/groups_screen_test.dart` | Grid 2 columnas. Empty state sin grupos. FAB presente |
| `ui/templates/groups/test/group_detail_screen_test.dart` | Foto, nombre, descripción, miembros, código invitación |
| `ui/templates/event_form/test/event_form_screen_test.dart` | Campos en orden. Modo solo lectura no permite editar. Sección "Más opciones" expandible |
| `ui/templates/profile/test/profile_screen_test.dart` | Foto, nombre, email visibles. Selector tema funciona. Cerrar sesión abre confirmación |

## Próximos Firebase
- Crear proyecto en Firebase Console
- Añadir apps Android (mithos5r.cayendario) e iOS
- Descargar google-services.json y GoogleService-Info.plist
- Habilitar Auth (Google + Email/Password)
- Crear Firestore database
- Crear Storage bucket
- Habilitar FCM (Firebase Cloud Messaging)

## Permisos nativos

### Android (AndroidManifest.xml)
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

### iOS (Info.plist)
```xml
<key>NSCameraUsageDescription</key>
<string>Take a profile photo</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Choose a profile photo</string>
```
