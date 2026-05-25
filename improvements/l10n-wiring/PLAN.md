# Plan de Acción: l10n — Conectar AppLocalizations a todas las pantallas

## Problema detectado

Los archivos ARB (`app_es.arb`, `app_en.arb`) con 78 keys de traducción
están correctamente generados y configurados, pero **ninguna pantalla los usa**.
Hay ~115 strings hardcodeados en español/inglés mezclados en 9 screens + widgets.

---

## Problema arquitectónico crítico

`AppLocalizations` se genera dentro del package `cayendario`:
```
cayendario/lib/l10n/app_localizations.dart  →  package:cayendario/l10n/...
```

Pero las pantallas que necesitan usarlo viven en packages template separados
que **no pueden depender de `cayendario`** sin crear una dependencia circular:

```
cayendario → login, dashboard, calendar, groups, event_form, profile
login      → NO puede depender de cayendario (circular)
```

---

## Solución propuesta: Mover l10n a un package compartido

### Opción A (Recomendada): Nuevo package `packages/ui/l10n`

Crear un package independiente que contenga solo los archivos ARB y la
configuración de generación. Todos los demás packages (incluyendo
`cayendario`) dependerán de él.

```
packages/ui/l10n/
├── l10n.yaml
├── lib/
│   └── l10n.dart  (barrel export)
├── lib/l10n/      (generado por flutter gen-l10n)
│   ├── app_localizations.dart
│   ├── app_localizations_en.dart
│   └── app_localizations_es.dart
├── lib/l10n/
│   ├── app_en.arb
│   └── app_es.arb
├── pubspec.yaml
```

**pubspec.yaml:**
```yaml
name: app_l10n
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  intl: ^0.20.0

flutter:
  generate: true
```

**l10n.yaml:**
```yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
output-class: AppLocalizations
```

### Opción B: Definir abstract interface + provider

Si mover ARB es muy costoso, se puede definir una interface de localización
abstracta en un paquete compartido y proveer la implementación via Riverpod:

1. Definir interface en `packages/domain` o un nuevo `packages/ui/l10n_interface`
2. Implementar en `cayendario` usando `AppLocalizations`
3. Pasar a templates via Provider

**Desventaja:** Más boilerplate, menos directo, más difícil de mantener.

### Se recomienda Opción A

---

## Archivos afectados

| Archivo | Cambio |
|---------|--------|
| `packages/ui/l10n/` (nuevo) | Package con ARB + generación |
| `packages/ui/l10n/l10n.yaml` | Config de generación |
| `packages/ui/l10n/pubspec.yaml` | Dependencias |
| `cayendario/l10n.yaml` | Eliminar (se mueve al nuevo package) |
| `cayendario/lib/l10n/` | Eliminar (se mueve al nuevo package) |
| `cayendario/pubspec.yaml` | Cambiar dependencia a `app_l10n` |
| `cayendario/lib/app.dart` | Importar `AppLocalizations` de `app_l10n` |
| Todos los template packages `pubspec.yaml` | Añadir `app_l10n` como dependencia |
| Todos los screen files | Reemplazar strings hardcodeados por `AppLocalizations.of(context)!.key` |
| `packages/ui/templates/login/lib/widgets/google_sign_in_button.dart` | Externalizar `'Continuar con Google'` |
| `packages/ui/templates/login/lib/widgets/auth_text_field.dart` | Externalizar hint/label |
| `packages/ui/templates/dashboard/lib/widgets/` | Externalizar strings |
| `packages/ui/templates/groups/lib/widgets/group_avatar.dart` | Externalizar si aplica |
| `packages/ui/templates/calendar/lib/screen/calendar_screen.dart` | Nombres de meses/días via Intl |
| `packages/ui/templates/dashboard/lib/widgets/mini_calendar.dart` | Nombres de meses/días via Intl |
| `packages/domain/pubspec.yaml` | NO necesita cambios |
| `packages/data/pubspec.yaml` | NO necesita cambios |
| `packages/middleware/pubspec.yaml` | NO necesita cambios |

---

## Strings a externalizar por pantalla

### LoginScreen (~12 strings)
| Hardcodeado | Clave ARB |
|-------------|-----------|
| `'Comparte eventos con tus amigos'` | `welcome_subtitle` |
| `'O usa email y contraseña'` | `login_use_email` |
| `'¿No tienes cuenta? '` | `login_no_account` |
| `'Regístrate'` | `login_sign_up_link` |
| `'Iniciar sesión'` | `login_sign_in` |
| `'Email'` | `email_label` |
| `'Contraseña'` | `password_label` |
| `'¿Olvidaste tu contraseña?'` | `login_forgot_password` |
| `'Continuar con Google'` | `login_google` |
| `'Credenciales inválidas'` | `login_invalid_credentials` |
| `'Cuenta no existe'` | `login_user_not_found` |
| `'Error al iniciar sesión'` | `login_error` |

### CreateAccountScreen (~14 strings)
| Hardcodeado | Clave ARB |
|-------------|-----------|
| `'Create Account'` | `register_title` |
| `'Fill in the form...'` | `register_subtitle` |
| `'Nombre'` | `name_label` |
| `'Email'` | `email_label` |
| `'Password'` | `password_label` |
| `'Sign Up'` | `register_button` |
| `'Already have an account?'` | `register_have_account` |
| `'Sign In'` | `login_sign_in` |
| `'Las contraseñas no coinciden'` | `register_passwords_mismatch` |
| `'El email no es válido'` | `register_invalid_email` |
| `'La contraseña debe tener al menos 6 caracteres'` | `register_password_too_short` |

### ForgotPasswordScreen (~8 strings)
| Hardcodeado | Clave ARB |
|-------------|-----------|
| `'Forgot Password'` | `forgot_title` |
| `'Enter your email...'` | `forgot_subtitle` |
| `'Email'` | `email_label` |
| `'Send Reset Link'` | `forgot_send` |
| `'Back to Sign In'` | `forgot_back_to_login` |
| `'Revisa tu correo'` | `forgot_email_sent` |

### DashboardScreen (~12 strings)
| Hardcodeado | Clave ARB |
|-------------|-----------|
| `'Próximos eventos'` | `dashboard_upcoming` |
| `'Ver todo'` | `dashboard_see_all` |
| `'No tienes eventos próximos'` | `dashboard_no_events` |
| `'Tus grupos'` | `dashboard_your_groups` |
| `'Todavía no tienes grupos'` | `dashboard_no_groups` |
| `'Descubrir grupos'` | `dashboard_discover_groups` |
| `'Calendario'` | `dashboard_calendar` |
| `'Crear evento'` | `event_create` |

### CalendarScreen (~10 strings)
| Hardcodeado | Clave ARB |
|-------------|-----------|
| `'No hay eventos este día'` | `calendar_no_events` |
| Arrays de meses/días | Usar `DateFormat` de `intl` |
| `'Más detalles →'` | `calendar_more_details` |
| `'Crear evento'` | `event_create` |

### GroupsScreen (~10 strings)
| Hardcodeado | Clave ARB |
|-------------|-----------|
| `'Todavía no tienes grupos'` | `groups_empty` |
| `'Crear grupo'` | `group_create` |
| `${count} miembros` | `group_member_count` |
| `'Nombre del grupo'` | `group_name_label` |
| `'Cancelar'` | `cancel` |
| `'Crear'` | `create` |

### GroupDetailScreen (~14 strings)
| Hardcodeado | Clave ARB |
|-------------|-----------|
| `'Grupo no encontrado'` | `group_not_found` |
| `'Código:'` | `group_invite_code` |
| `'Código copiado'` | `group_code_copied` |
| `'Miembros'` | `group_members` |
| `'Invitar miembros'` | `group_invite` |
| `'Salir del grupo'` | `group_leave` |
| `'Invitar por email'` | `group_invite_email` |
| `'Enviar invitación'` | `group_send_invite` |
| `'Salir'` | `exit` |
| `'Cancelar'` | `cancel` |

### EventFormScreen (~20 strings)
| Hardcodeado | Clave ARB |
|-------------|-----------|
| `'Editar evento'` | `event_edit` |
| `'Crear evento'` | `event_create` |
| `'Guardar'` | `save` |
| `'Nombre del evento'` | `event_name` |
| `'Fecha'` | `event_date` |
| `'Hora'` | `event_time` |
| `'Todo el día'` | `event_all_day` |
| `'Invitar personas'` | `event_invite_users` |
| `'Invitar grupos'` | `event_invite_groups` |
| `'Más opciones'` | `event_more_options` |
| `'Descripción'` | `event_description` |
| `'Fecha fin'` | `event_end_date` |
| `'Ubicación'` | `event_location` |
| `'Color'` | `event_color` |
| `'Notificar antes'` | `event_notify_before` |
| `'Sin notificación'` | `event_no_notification` |
| `'Aceptar'` | `accept` |
| `'Rechazar'` | `reject` |
| `'El nombre es obligatorio'` | `event_name_required` |
| `'La fecha es obligatoria'` | `event_date_required` |

### ProfileScreen (~15 strings)
| Hardcodeado | Clave ARB |
|-------------|-----------|
| `'Sin nombre'` | `profile_no_name` |
| `'Editar perfil'` | `profile_edit` |
| `'Tema'` | `theme` |
| `'Seguir sistema'` | `theme_system` |
| `'Claro'` | `theme_light` |
| `'Oscuro'` | `theme_dark` |
| `'Acerca de'` | `about` |
| `'Cerrar sesión'` | `logout` |
| `'Cancelar'` | `cancel` |
| `'Guardar'` | `save` |
| `'Error al cargar perfil'` | `profile_error` |
| `'¿Estás seguro?'` | `logout_confirm` |

---

## Cambios necesarios

### 1. Crear package `packages/ui/l10n`

Migrar ARB files, config y dependencias.

### 2. Actualizar todos los pubspec.yaml

Cada template package necesita:
```yaml
dependencies:
  app_l10n:
    path: ../../l10n
  flutter_localizations:
    sdk: flutter
  intl: ^0.20.0
```

### 3. Reemplazar strings en screens

En cada screen, reemplazar:
```dart
// Antes:
Text('Iniciar sesión'),

// Después:
Text(AppLocalizations.of(context)!.loginSignIn),
```

> Nota: Las keys generadas por `intl_utils` usan `lowerCamelCase` a partir
> de las keys del ARB (e.g., `login_sign_in` → `loginSignIn`).

### 4. Reemplazar arrays de meses/días por DateFormat

```dart
// Antes:
final monthNames = ['Enero', 'Febrero', ...];

// Después:
final monthName = DateFormat('MMMM', locale).format(date);
```

---

## Tests

- [ ] Verificar que cada screen importa `AppLocalizations` correctamente
- [ ] Verificar que no quedan strings hardcodeados visibles
- [ ] Verificar que `AppLocalizations.of(context)` no es null en contexto de test
- [ ] Testear cambio de idioma (si aplica)

---

## Todos

### Fase 1: Crear package compartido

- [ ] **1.1** Crear `packages/ui/l10n/` con pubspec.yaml, l10n.yaml
- [ ] **1.2** Migrar `app_es.arb` y `app_en.arb` de `cayendario/lib/l10n/` al nuevo package
- [ ] **1.3** Mover `cayendario/l10n.yaml` al nuevo package
- [ ] **1.4** Ejecutar `flutter gen-l10n` en el nuevo package
- [ ] **1.5** Eliminar `cayendario/lib/l10n/` y `cayendario/l10n.yaml`

### Fase 2: Actualizar dependencias

- [ ] **2.1** Añadir `app_l10n` como dependencia en `cayendario/pubspec.yaml`
- [ ] **2.2** Añadir `app_l10n` como dependencia en cada template package (login, dashboard, calendar, groups, event_form, profile)
- [ ] **2.3** Añadir `flutter_localizations` + `intl` a template packages que no los tengan
- [ ] **2.4** Ejecutar `flutter pub get` en todos los paquetes

### Fase 3: Migrar screens (por paquete)

- [ ] **3.1** login: login_screen, create_account_screen, forgot_password_screen, google_sign_in_button, auth_text_field
- [ ] **3.2** dashboard: dashboard_screen, upcoming_event_card, group_avatar, mini_calendar
- [ ] **3.3** calendar: calendar_screen (incluir DateFormat para meses/días)
- [ ] **3.4** groups: groups_screen, group_detail_screen
- [ ] **3.5** event_form: event_form_screen
- [ ] **3.6** profile: profile_screen

### Fase 4: Tests

- [ ] **4.1** Verificar que los tests existentes siguen pasando
- [ ] **4.2** Añadir override de `AppLocalizations` en los ProviderScope de tests
- [ ] **4.3** Ejecutar `flutter analyze` y `flutter test` en todos los paquetes

### Fase 5: Cleanup

- [ ] **5.1** Verificar que no quedan strings hardcodeados (grep por comillas simples en widgets)
- [ ] **5.2** Actualizar CONTEXT.md si es necesario
