# Cayendario Agents

## Orden de ejecución
```
setup → domain → QA(lite, domain) → data → QA(lite, data) →
middleware → QA(lite, middleware) → ui_theme → QA(lite, ui_theme) →
l10n → QA(lite, cayendario) →
ui_login → QA(full, login) → ui_dashboard → QA(full, dashboard) →
ui_calendar → QA(full, calendar) → ui_groups → QA(full, groups) →
ui_event_form → QA(full, event_form) → ui_profile → QA(full, profile) →
app → QA(full, cayendario) → firebase → QA(full, cayendario)
```

---

## Agent: qa
Agente de control de calidad. Se ejecuta tras otros agentes para verificar el código y subir cambios al repositorio.

### Inputs:
- **target** — package scope a verificar (ej: login, dashboard, data, cayendario)
- **mode** — `lite` | `full`

### Modo lite (cambios de lógica pura):
1. `melos run analyze --scope={target}`
2. `melos run test --scope={target}` (si existen tests)
3. Si todo OK → `git add -A && git commit -m "feat({target}): implement {target}" && git push`
4. Si hay errores → ejecutar **Agent: fixer** con `target={target}` `mode=lite`

### Modo full (cambios que afectan a la app visual/compilación):
1. `melos run analyze --scope={target}`
2. `melos run test --scope={target}` (si existen tests)
3. `flutter build apk --debug` (verificar compilación Android)
4. Si todo OK → `git add -A && git commit -m "feat({target}): implement {target}" && git push`
5. Si hay errores → ejecutar **Agent: fixer** con `target={target}` `mode=full`

### Notas:
- Si `melos run test --scope={target}` falla por falta de tests, se omite y continúa
- Los commits deben seguir conventional commits: `feat()`, `fix()`, `chore()`, etc.
- No subir si hay errores de analyze o build

---

## Agent: fixer
Agente corrector. Se ejecuta cuando QA encuentra errores. Intenta resolver el error automáticamente.

### Inputs:
- **target** — package scope con errores
- **mode** — `lite` | `full` (hereda el modo del QA que lo llamó)
- **attempt** — número de intento actual (1, 2, 3)

### Flujo:
1. Leer el output del error (analyze/test/build output)
2. Analizar la causa raíz del error:
   - **Error de sintaxis/Dart** → corregir el archivo señalado
   - **Error de dependencias** → actualizar pubspec.yaml o run `melos bootstrap`
   - **Error de importación** → añadir import faltante
   - **Error de build** → revisar configuración nativa (Android/iOS)
   - **Error de test** → corregir el test o la implementación
3. Aplicar la corrección
4. Volver a ejecutar el paso que falló
5. Si el error persiste y `attempt < 3` → incrementar attempt y reintentar (volver al paso 2)
6. Si `attempt >= 3` → **detener la ejecución**, reportar el error con el output completo y no hacer commit

### Reglas:
- Cada intento debe intentar un enfoque diferente de solución
- Si detecta que el error es externo (Firebase no configurado, SDK faltante), reportar específicamente qué falta
- No hacer commit si no se ha resuelto el error
- Reportar claramente qué se cambió en cada intento

---

## Agent: setup
Construye la infraestructura del workspace Melos y todos los pubspec.yaml de los packages.

### Crear:
- Raíz: pubspec.yaml (workspace), melos.yaml
- packages/domain/pubspec.yaml
- packages/data/pubspec.yaml
- packages/middleware/pubspec.yaml
- packages/ui/theme/pubspec.yaml
- Cada packages/ui/templates/{feature}/pubspec.yaml
- Modificar cayendario/pubspec.yaml

### Dependencias clave a incluir:
- **domain:** cool_bedrock, equatable, fpdart
- **data:** domain, cool_bedrock, data_shaft, ncc_data_shaft, ncc, sembast, cloud_firestore, firebase_storage, injectable, json_serializable (dev), build_runner (dev)
- **middleware:** domain, data, cool_bedrock, injectable
- **ui/theme:** flutter, google_fonts
- **ui/templates/*:** flutter, flutter_riverpod, ui_theme, domain, middleware
- **cayendario:** flutter, go_router, firebase_core, firebase_auth, firebase_messaging, google_sign_in, flutter_riverpod, get_it, injectable, image_picker, flutter_local_notifications, flutter_gen (dev), build_runner (dev), intl_utils (dev), flutter_localizations (sdk), todos los packages internos

No crear código Dart aún, solo infraestructura.

### Verificar con:
```bash
melos bootstrap && melos run analyze
```

---

## Agent: domain
Crea el paquete domain con entidades y casos de uso abstractos.

### Entidades (packages/domain/lib/entities/):
- `event.dart` — Event con los campos del plan, Equatable, copyWith
- `group.dart` — Group con los campos del plan, Equatable, copyWith
- `user_profile.dart` — UserProfile con los campos del plan, Equatable

### Casos de uso abstractos (packages/domain/lib/usecases/):
- `auth_usecases.dart` — LoginUseCase, RegisterUseCase, LogoutUseCase, GetCurrentUserUseCase
- `event_usecases.dart` — CreateEventUseCase, GetUpcomingEventsUseCase, GetCalendarEventsUseCase, UpdateEventUseCase, DeleteEventUseCase, AcceptEventInvitationUseCase
- `group_usecases.dart` — CreateGroupUseCase, GetMyGroupsUseCase, GetGroupUseCase, InviteToGroupUseCase, LeaveGroupUseCase

Todas las entidades extienden Equatable de cool_bedrock.
Todos los use cases extienden UseCase de cool_bedrock.
Usar Either<Failure, T> de fpdart para los retornos.

### Tests (packages/domain/test/):
- `entities/event_test.dart` — creación, Equatable props, copyWith
- `entities/group_test.dart` — creación, Equatable props, copyWith
- `entities/user_profile_test.dart` — creación, Equatable props
- `usecases/event_usecases_test.dart` — validación de params
- `usecases/group_usecases_test.dart` — validación de params
- `usecases/auth_usecases_test.dart` — validación de params

### Post-ejecución:
Ejecutar **Agent: qa** con `target=domain` `mode=lite`

### Verificar con:
```bash
melos run analyze --scope=domain && melos run test --scope=domain
```

---

## Agent: data
Crea el paquete data con datasources, modelos y repositorios.
Cargar skill: ncc-data-shaft-helper

### Modelos (packages/data/lib/models/):
- `event_model.dart` — @JsonSerializable, fromMap/toMap para Firestore
- `group_model.dart` — @JsonSerializable, fromMap/toMap
- `user_model.dart` — @JsonSerializable, fromMap/toMap

### Datasources remotos (packages/data/lib/datasources/remote/):
- `auth_remote_datasource.dart` — FirebaseAuth wrapper
- `event_remote_datasource.dart` — Cloud Firestore CRUD
- `group_remote_datasource.dart` — Cloud Firestore CRUD

### Datasources locales (packages/data/lib/datasources/local/):
- `event_local_datasource.dart` — sembast
- `group_local_datasource.dart` — sembast

### Repositorios (packages/data/lib/repositories/):
- `auth_repository.dart` — @LazySingleton()
- `event_repository.dart` — @LazySingleton()
- `group_repository.dart` — @LazySingleton()

Usar patrones de data_shaft (SafeRepositoryDatasourceCallable, etc.)
Anotar datasources y repos con @LazySingleton() de injectable.
Generar injection.config.dart.

### Tests (packages/data/test/):
- `models/event_model_test.dart` — fromMap, toMap, fromJson, toJson
- `models/group_model_test.dart` — fromMap, toMap
- `models/user_model_test.dart` — fromMap, toMap
- `datasources/remote/event_remote_datasource_test.dart` — CRUD con Firebase mocked
- `datasources/remote/group_remote_datasource_test.dart` — CRUD con Firebase mocked
- `datasources/local/event_local_datasource_test.dart` — sembast operations
- `datasources/local/group_local_datasource_test.dart` — sembast operations
- `repositories/event_repository_test.dart` — repository con datasource mockeado
- `repositories/group_repository_test.dart` — repository con datasource mockeado
- `repositories/auth_repository_test.dart` — repository con datasource mockeado

### Post-ejecución:
Ejecutar **Agent: qa** con `target=data` `mode=lite`

### Verificar con:
```bash
melos run analyze --scope=data && melos run build_runner --scope=data && melos run test --scope=data
```

---

## Agent: middleware
Crea las implementaciones de los casos de uso y mappers en middleware.

### Mappers (packages/middleware/lib/mappers/):
- `event_mapper.dart` — convierte EventModel ↔ Event
- `group_mapper.dart` — convierte GroupModel ↔ Group
- `user_mapper.dart` — convierte UserModel ↔ UserProfile

### Use case implementations (packages/middleware/lib/usecases/):
Cada archivo es un @LazySingleton() implementando el use case abstracto:
- `login_middleware.dart`, `register_middleware.dart`, `logout_middleware.dart`, `get_current_user_middleware.dart`
- `create_event_middleware.dart`, `get_upcoming_events_middleware.dart`, `get_calendar_events_middleware.dart`
- `update_event_middleware.dart`, `delete_event_middleware.dart`, `accept_event_invitation_middleware.dart`
- `create_group_middleware.dart`, `get_my_groups_middleware.dart`, `get_group_middleware.dart`
- `invite_to_group_middleware.dart`, `leave_group_middleware.dart`
- `update_profile_middleware.dart`, `upload_photo_middleware.dart`

Todos @LazySingleton() de injectable.
Generar injection.config.dart.

### Tests (packages/middleware/test/):
- `mappers/event_mapper_test.dart` — EventModel ↔ Event
- `mappers/group_mapper_test.dart` — GroupModel ↔ Group
- `mappers/user_mapper_test.dart` — UserModel ↔ UserProfile
- `usecases/*_test.dart` — un test por cada use case impl con repository mockeado

### Post-ejecución:
Ejecutar **Agent: qa** con `target=middleware` `mode=lite`

### Verificar con:
```bash
melos run analyze --scope=middleware && melos run build_runner --scope=middleware && melos run test --scope=middleware
```

---

## Agent: ui_theme
Crea el paquete de tema con colores y ThemeData basado en el DESIGN.md.

### Regla importante:
- Todos los colores de la app se definen aquí. Ningún otro package puede hardcodear colores.
- Si un UI agent necesita un color que no existe, debe añadirlo primero aquí.
- Leer `docs/design/DESIGN.md` como referencia de colores M3, typografía y shapes.

### Archivos:
- `app_colors.dart` — clase `AppColors` con constantes estáticas para **todos** los tokens M3:
  - primary, onPrimary, primaryContainer, onPrimaryContainer
  - secondary, onSecondary, secondaryContainer, onSecondaryContainer
  - surface, onSurface, surfaceVariant
  - error, onError, errorContainer, onErrorContainer
  - inverseSurface, inverseOnSurface, inversePrimary
  - Versiones light y dark de cada token
- `app_theme.dart` — ThemeData light + dark usando AppColors:
  - Typography: Plus Jakarta Sans con jerarquía (headlines semibold, body regular, label medium)
  - Shapes: sm=4, md=12, lg=16, xl=24, full=9999 (exportar constantes de shapes)
  - Elevation tonal (Level 0-3) con surface-tint primary
  - Input decoration theme: filled con surface-variant, focused stroke primary
  - Bottom nav: semi-transparent backdrop blur
- `theme.dart` — barrel export

### Post-ejecución:
Ejecutar **Agent: qa** con `target=ui_theme` `mode=lite`

### Verificar con:
```bash
melos run analyze --scope=ui_theme
```

---

## Agent: l10n
Crea los archivos de internacionalización ARB.

### Crear:
- `cayendario/lib/l10n/app_en.arb` — todas las traducciones en inglés
- `cayendario/lib/l10n/app_es.arb` — todas las traducciones en español

### Strings a externalizar (mínimo):
- **Auth:** Bienvenida, "Share events with your friends", "Continue with Google", "Or use email and password", "Sign In", "Sign Up", "Create Account", "Forgot Password", "Send Reset Link", "Back to Sign In", "Already have an account?", "Don't have an account?", "Check your email", "Sign Out"
- **Dashboard:** "Upcoming Events", "Your Groups", "No upcoming events", "You don't have any groups yet", "Create group", "Create event"
- **Calendar:** "No events this day", "More details", "All day", "Add event"
- **Groups:** "Invite members", "Leave group", "Copy code", "Invitation code"
- **Event Form:** "Event name", "Description", "Date", "Time", "Location", "Color", "More options", "Has end date?", "Notify before", "Create event", "Save changes", "Accept", "Decline", "Back"
- **Profile:** "Edit profile", "About", "Theme", "Light", "Dark", "System", "Version", "Are you sure?", "Cancel", "Confirm"
- **General:** "Error", "Loading", "Retry", "Save", "Delete"

### Ejecutar:
```bash
flutter gen-l10n
```

### Post-ejecución:
Ejecutar **Agent: qa** con `target=cayendario` `mode=lite`

### Verificar con:
```bash
melos run analyze --scope=cayendario
```

---

## Agent: ui_login
Crea el paquete login con LoginScreen, CreateAccountScreen y ForgotPasswordScreen.

### Reglas:
- **No hardcodear colores.** Todos los colores desde `AppColors` de `ui/theme`.
- Leer `docs/design/DESIGN.md` como referencia del design system.
- Consultar `docs/design/mockups/login.png`, `sign_up.png`, `login_email_sign_in.png` y `forgot_password.png` como referencia visual.

### Archivos:
- `providers/login_providers.dart` — riverpod providers wrapping get_it (LoginUseCase, RegisterUseCase)
- `screen/login_screen.dart`:
  - Bienvenida con ilustración + texto "Comparte eventos con tus amigos"
  - Botón "Continuar con Google" + enlace "O usa email y contraseña"
  - Al pulsar email → formulario email+password + botón "Iniciar sesión"
  - Enlace "¿No tienes cuenta? Regístrate" → navega a /create-account
  - Enlace "¿Olvidaste tu contraseña?" → navega a /forgot-password
  - Loading: botón deshabilitado con indicador circular
  - Error: Snackbar con mensaje
  - Éxito: navega a /
  - Validación: field errors inline (email inválido, password vacía) + snackbar error general
  - Todos los textos via AppLocalizations
- `screen/create_account_screen.dart`:
  - Ilustración superior + título "Create Account" + subtítulo
  - Formulario: Nombre, Email, Password, Confirm Password
  - Botón "Sign Up"
  - Enlace "Already have an account? **Sign In**" → navega a /login
  - Loading: botón deshabilitado con indicador
  - Field errors + snackbar error general
  - Éxito: navega a /dashboard
- `screen/forgot_password_screen.dart`:
  - Icono recuperación + texto "Enter your email and we'll send you a reset link"
  - Campo Email + botón "Send Reset Link"
  - Enlace "Back to Sign In" → navega a /login
  - Field errors + snackbar
  - Éxito: snackbar "Revisa tu correo" + redirige a /login
- `widgets/google_sign_in_button.dart`
- `widgets/email_password_form.dart`

### Tests:
- Widget test login_screen: renderiza bienvenida, botón Google, enlace email
- Al pulsar email → formulario visible
- Login exitoso navega a dashboard
- Error muestra snackbar
- Widget test create_account_screen: renderiza título, subtítulo, formulario
- Sign Up exitoso navega a dashboard
- Error campo inválido muestra mensaje en rojo
- Widget test forgot_password_screen: renderiza icono, texto, campo email
- Send exitoso muestra snackbar
- Error campo vacío muestra mensaje

### Post-ejecución:
Ejecutar **Agent: qa** con `target=login` `mode=full`

### Verificar con:
```bash
melos run analyze --scope=login && melos run test --scope=login
```

---

## Agent: ui_dashboard
Crea el paquete dashboard.

### Reglas:
- **No hardcodear colores.** Todos los colores desde `AppColors` de `ui/theme`.
- Leer `docs/design/DESIGN.md` como referencia del design system.
- Consultar `docs/design/mockups/dashboard.png` como referencia visual.

### Archivos:
- `providers/dashboard_providers.dart` — riverpod providers (GetUpcomingEventsUseCase, GetMyGroupsUseCase, GetCalendarEventsUseCase)
- `screen/dashboard_screen.dart`:
  - Scroll vertical con 3 secciones: próximos eventos → tus grupos → mini calendario
  - FAB + flotante abajo a la derecha → navega a /event/add
  - Todos los textos via AppLocalizations
- `widgets/upcoming_events.dart` — tarjetas de eventos próximos 7 días (nombre, fecha, hora, color, indicador invitación pendiente)
- `widgets/groups_section.dart` — scroll horizontal con avatares circulares. Al pulsar → /group/:id
- `widgets/mini_calendar.dart` — calendario custom del mes actual con dots

### Empty states:
- "No tienes eventos próximos" + icono
- "Todavía no tienes grupos" + botón de acción

### Tests:
- Widget test: renderiza 3 secciones
- Empty states visibles sin datos
- FAB presente y navega a /event/add

### Post-ejecución:
Ejecutar **Agent: qa** con `target=dashboard` `mode=full`

### Verificar con:
```bash
melos run analyze --scope=dashboard && melos run test --scope=dashboard
```

---

## Agent: ui_calendar
Crea el paquete calendar.

### Reglas:
- **No hardcodear colores.** Todos los colores desde `AppColors` de `ui/theme`.
- Leer `docs/design/DESIGN.md` como referencia del design system.
- Consultar `docs/design/mockups/calendar.png` como referencia visual.

### Archivos:
- `providers/calendar_providers.dart` — riverpod providers (GetCalendarEventsUseCase)
- `screen/calendar_screen.dart`:
  - Calendario custom a pantalla completa
  - Flechas mes a mes y flechas año a año (±3 años)
  - Al pulsar día → dialog rápido
  - Debajo: lista de eventos del día seleccionado
  - Todos los textos via AppLocalizations
- `widgets/calendar_grid.dart`
- `widgets/event_form_dialog.dart`:
  - Campos: nombre del evento, hora, selector rápido de invitados
  - Botón "Más detalles →" para ir a /event/add

### Empty states:
- "No hay eventos este día" + icono

### Tests:
- Widget test: calendario se renderiza
- Al pulsar día → dialog aparece
- Lista eventos del día

### Post-ejecución:
Ejecutar **Agent: qa** con `target=calendar` `mode=full`

### Verificar con:
```bash
melos run analyze --scope=calendar && melos run test --scope=calendar
```

---

## Agent: ui_groups
Crea el paquete groups incluyendo GroupDetailScreen.

### Reglas:
- **No hardcodear colores.** Todos los colores desde `AppColors` de `ui/theme`.
- Leer `docs/design/DESIGN.md` como referencia del design system.
- Consultar `docs/design/mockups/groups.png` y `group_details.png` como referencia visual.

### Archivos GroupsScreen:
- `screen/groups_screen.dart`:
  - Grid 2 columnas de tarjetas de grupo (foto, nombre, nº miembros)
  - FAB + para crear grupo
  - Empty state: "Todavía no tienes grupos" + botón "Crear grupo"
  - Todos los textos via AppLocalizations
- `widgets/group_card.dart`

### Archivos GroupDetailScreen:
- `screen/group_detail_screen.dart`:
  - Foto grande del grupo
  - Nombre, descripción
  - Código de invitación (con botón copiar)
  - Grid de miembros (foto + nombre)
  - Botón "Invitar miembros" → bottom sheet con email + enviar (solo compartir código, no envía email automático)
  - Botón "Salir del grupo" → confirmación → volver a GroupsScreen
  - Solo admin puede editar nombre/descripción/foto
- `widgets/create_group_form.dart`
- `widgets/invite_member_sheet.dart`
- `providers/groups_providers.dart`

### Tests:
- Widget test groups_screen: grid 2 columnas, empty state, FAB presente
- Widget test group_detail_screen: foto, nombre, descripción, miembros, código invitación

### Post-ejecución:
Ejecutar **Agent: qa** con `target=groups` `mode=full`

### Verificar con:
```bash
melos run analyze --scope=groups && melos run test --scope=groups
```

---

## Agent: ui_event_form
Crea el paquete event_form.

### Reglas:
- **No hardcodear colores.** Todos los colores desde `AppColors` de `ui/theme`.
- Leer `docs/design/DESIGN.md` como referencia del design system.
- Consultar `docs/design/mockups/create_event.png` como referencia visual.

### Archivos:
- `providers/event_form_providers.dart` — CreateEventUseCase, UpdateEventUseCase, AcceptEventInvitationUseCase
- `screen/event_form_screen.dart`:
  - **Modo crear** (/event/add): campos vacíos, botón "Crear evento"
  - **Modo ver invitado** (/event/:id deep link): solo lectura, botones Aceptar/Rechazar + Volver
  - **Modo ver creador** (/event/:id deep link): modo edición
  - Orden de campos:
    1. Nombre (requerido) — field error inline
    2. Fecha (requerido, date picker)
    3. Hora (con toggle "Todo el día")
    4. Invitar personas (selector de usuarios)
    5. Invitar grupos (selector de grupos)
    6. "Más opciones" expandible:
       - Descripción
       - Fecha fin (toggle "¿Tiene fecha fin?")
       - Ubicación
       - Color picker
       - Notificar antes (selector: 0, 15, 30, 60, 1440 min)
  - Field errors inline en cada campo
  - Snackbar para errores generales
  - Todos los textos via AppLocalizations
- `widgets/event_name_field.dart`
- `widgets/event_description_field.dart`
- `widgets/date_picker_field.dart`
- `widgets/invite_section.dart`

### Tests:
- Widget test: campos en orden correcto
- Modo solo lectura no permite editar
- Sección "Más opciones" expandible
- Validación: campo nombre vacío muestra error inline

### Post-ejecución:
Ejecutar **Agent: qa** con `target=event_form` `mode=full`

### Verificar con:
```bash
melos run analyze --scope=event_form && melos run test --scope=event_form
```

---

## Agent: ui_profile
Crea el paquete profile.

### Reglas:
- **No hardcodear colores.** Todos los colores desde `AppColors` de `ui/theme`.
- Leer `docs/design/DESIGN.md` como referencia del design system.
- Consultar `docs/design/mockups/profile.png` como referencia visual.

### Archivos:
- `providers/profile_providers.dart` — GetCurrentUserUseCase, UpdateProfileUseCase, LogoutUseCase, UploadPhotoUseCase
- `screen/profile_screen.dart`:
  - Foto de perfil grande (circular, editable con image_picker → Firebase Storage)
  - Nombre, email
  - Botón "Editar perfil" → cambiar nombre + foto
  - Selector de tema: Claro / Oscuro / Seguir sistema
  - Botón "Acerca de" → versión de la app
  - Botón "Cerrar sesión" → confirmación AlertDialog → vuelve a /login
  - Todos los textos via AppLocalizations
- `widgets/profile_avatar.dart`
- `widgets/edit_profile_form.dart`

### Tests:
- Widget test: foto, nombre, email visibles
- Selector tema funciona
- Cerrar sesión abre confirmación

### Post-ejecución:
Ejecutar **Agent: qa** con `target=profile` `mode=full`

### Verificar con:
```bash
melos run analyze --scope=profile && melos run test --scope=profile
```

---

## Agent: app
Configura el main app package (cayendario/) como composition root.

### Archivos:
- `di/injection.dart` — @InjectableInit(imports: [DataModule, MiddlewareModule]), configureDependencies()
- `di/injection.config.dart` — generado
- `router.dart` — go_router:
  - /login → LoginScreen
  - /create-account → CreateAccountScreen
  - /forgot-password → ForgotPasswordScreen
  - / → StatefulShellRoute con BottomNavigationBar (4 tabs: Dashboard, Calendar, Groups, Profile)
  - /event/add → EventFormScreen
  - /event/:id → EventFormScreen
  - /group/:id → GroupDetailScreen
- `app.dart` — MaterialApp.router con ProviderScope, themeManager, scaffoldMessengerKey, localizationsDelegates, supportedLocales
- `main.dart` — WidgetsFlutterBinding, Firebase.initializeApp, configureDependencies, runApp

### Configuraciones adicionales:
- Deep links: go_router initialLocation basado en uri
- flutter_gen configure en pubspec.yaml
- flutter_local_notifications init
- Firebase Messaging init

### Post-ejecución:
Ejecutar **Agent: qa** con `target=cayendario` `mode=full`

### Verificar con:
```bash
melos run analyze
```

---

## Agent: firebase
Configura Firebase para Android e iOS.

### Archivos necesarios:
- google-services.json en android/app/
- GoogleService-Info.plist en ios/Runner/
- android/build.gradle.kts: classpath google-services
- android/app/build.gradle.kts: plugin google-services

### Deep link Android:
Intent-filter en AndroidManifest.xml:
```xml
<intent-filter android:autoVerify="true">
  <action android:name="android.intent.action.VIEW" />
  <category android:name="android.intent.category.DEFAULT" />
  <category android:name="android.intent.category.BROWSABLE" />
  <data android:scheme="https" android:host="cayendario.julenserver.es" android:pathPrefix="/event" />
</intent-filter>
```

### Permisos Android (AndroidManifest.xml):
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

### Deep link iOS:
- Info.plist: FlutterDeepLinkingEnabled = YES
- Associated Domains: applinks:cayendario.julenserver.es
- apple-app-site-association en servidor

### Permisos iOS (Info.plist):
```xml
<key>NSCameraUsageDescription</key>
<string>Take a profile photo</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Choose a profile photo</string>
```

### Post-ejecución:
Ejecutar **Agent: qa** con `target=cayendario` `mode=full`

### Verificar con:
```bash
flutter build apk && flutter build ios --no-codesign
```
