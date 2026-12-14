# Plan de Acción: Arreglar Theme Switcher en Perfil

## Problemas detectados

Tras revisar el ProfileScreen y el `CayendarioApp` se identifican **4 problemas**:

### 1. El picker no cambia el tema
En `packages/ui/templates/profile/lib/screen/profile_screen.dart:220,227,234`:

```dart
onTap: () => Navigator.of(sheetContext).pop(),
```

Los tres botones solo cierran el bottom sheet. No hay lógica de cambio de tema.

### 2. Checkmark falso
```dart
// Línea 218-219 — Check visible solo en "Claro"
trailing: Icon(Icons.check, color: colors.primary, size: 20),

// Líneas 225-226, 232-233 — Check transparente en "Oscuro" y "Seguir sistema"
trailing: Icon(Icons.check, color: Colors.transparent, size: 20),
```

El check está hardcodeado. No refleja el estado real del tema.

### 3. Sin persistencia
No hay almacenamiento local (sembast/shared_preferences) ni remoto (Firestore)
que guarde la preferencia de tema. Se pierde al reiniciar la app.

### 4. App no conectada al estado
En `cayendario/lib/app.dart:21`:
```dart
themeMode: ThemeMode.system,
```

Hardcodeado. No lee ningún provider ni estado externo.

## Solución propuesta

### Estrategia

Añadir un `StateNotifier<ThemeMode>` en el paquete `packages/ui/theme`
con persistencia via `shared_preferences`. Este paquete ya es dependencia tanto
de `cayendario` como de `profile`, por lo que ambos pueden consumir el mismo
provider sin crear dependencias circulares.

### Flujo de datos

```
shared_preferences
      ↑↓
ThemeModeNotifier (StateNotifier<ThemeMode> en ui/theme)
      ↑↓
themeModeProvider (StateNotifierProvider en ui/theme)
      ↑↓           ↑↓
CayendarioApp    ProfileScreen
(ref.watch)      (ref.watch + ref.read)
```

### Cambios necesarios

#### 1. ui/theme/pubspec.yaml
Añadir dependencias:
- `flutter_riverpod: ^2.6.0`
- `shared_preferences: ^2.3.0`

#### 2. ui/theme/lib/theme_mode_provider.dart (nuevo)
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('themeMode') ?? 'system';
    state = switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      _ => 'system',
    };
    await prefs.setString('themeMode', value);
  }
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});
```

#### 3. ui/theme/lib/ui_theme.dart
Añadir export:
```dart
export 'theme_mode_provider.dart';
```

#### 4. cayendario/lib/app.dart
Cambiar línea 21:
```dart
// Antes:
themeMode: ThemeMode.system,
// Después:
themeMode: ref.watch(themeModeProvider),
```

Añadir import de `ui_theme` si no existe (ya existe línea 4).

#### 5. profile_screen.dart — Fix picker
Reemplazar `_showThemePicker` para:
1. Recibir `WidgetRef ref` como parámetro
2. Leer `ref.watch(themeModeProvider)` para saber el estado actual
3. `ref.read(themeModeProvider.notifier).setThemeMode(mode)` al seleccionar
4. Mostrar check solo en la opción activa

```dart
void _showThemePicker(BuildContext context, WidgetRef ref) {
  final currentMode = ref.watch(themeModeProvider);
  showModalBottomSheet(
    context: context,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Tema',
              style: Theme.of(sheetContext).textTheme.titleMedium),
          const SizedBox(height: 16),
          _themeOption(sheetContext, ref, 'Claro', Icons.light_mode,
              ThemeMode.light, currentMode),
          _themeOption(sheetContext, ref, 'Oscuro', Icons.dark_mode,
              ThemeMode.dark, currentMode),
          _themeOption(sheetContext, ref, 'Seguir sistema',
              Icons.settings_brightness, ThemeMode.system, currentMode),
        ],
      ),
    ),
  );
}

Widget _themeOption(BuildContext sheetContext, WidgetRef ref, String label,
    IconData icon, ThemeMode mode, ThemeMode currentMode) {
  final colors = Theme.of(sheetContext).colorScheme;
  final isSelected = mode == currentMode;
  return ListTile(
    leading: Icon(icon),
    title: Text(label),
    trailing: Icon(Icons.check,
        color: isSelected ? colors.primary : Colors.transparent, size: 20),
    onTap: () {
      ref.read(themeModeProvider.notifier).setThemeMode(mode);
      Navigator.of(sheetContext).pop();
    },
  );
}
```

#### 6. profile_screen.dart — Actualizar onTap de "Tema"
Cambiar de:
```dart
_buildMenuItem(
  context,
  icon: Icons.palette_outlined,
  title: 'Tema',
  trailing: const Text('Seguir sistema'),
  onTap: () => _showThemePicker(context),
),
```
a:
```dart
_buildMenuItem(
  context,
  icon: Icons.palette_outlined,
  title: 'Tema',
  trailing: Text(
    switch (ref.watch(themeModeProvider)) {
      ThemeMode.light => 'Claro',
      ThemeMode.dark => 'Oscuro',
      _ => 'Seguir sistema',
    },
  ),
  onTap: () => _showThemePicker(context, ref),
),
```

#### 7. Ejecutar `melos run pub-get` o `flutter pub get` en paquetes afectados
- `packages/ui/theme`
- `cayendario`
- `packages/ui/templates/profile`

#### 8. Actualizar profile_screen_test.dart
Añadir test que verifique:
- Al pulsar "Tema" se abre el bottom sheet con 3 opciones
- Provider override para testear estado inicial
- Verificar check en opción activa

```dart
// Añadir override del provider en createTestApp
final _testThemeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

// En el test:
testWidgets('theme picker shows and updates', (tester) async {
  await tester.pumpWidget(createTestApp());
  await tester.pumpAndSettle();

  await tester.tap(find.text('Tema'));
  await tester.pumpAndSettle();

  expect(find.text('Claro'), findsOneWidget);
  expect(find.text('Oscuro'), findsOneWidget);
  expect(find.text('Seguir sistema'), findsOneWidget);

  // "Seguir sistema" debería tener check (estado inicial)
  // "Claro" y "Oscuro" no deberían tener check visible
});
```

---

## Todos resumen

- [ ] **1.** Añadir `flutter_riverpod` y `shared_preferences` a `packages/ui/theme/pubspec.yaml`
- [ ] **2.** Crear `packages/ui/theme/lib/theme_mode_provider.dart`
- [ ] **3.** Exportar en `packages/ui/theme/lib/ui_theme.dart`
- [ ] **4.** Actualizar `cayendario/lib/app.dart` → `ref.watch(themeModeProvider)`
- [ ] **5.** Actualizar `profile_screen.dart` → arreglar picker, pasar `ref`
- [ ] **6.** `flutter pub get` en paquetes afectados
- [ ] **7.** Ejecutar tests (`flutter test` en profile package)

## Referencias clave

| Archivo | Líneas |
|---------|--------|
| `packages/ui/theme/lib/app_theme.dart` | 203-235 (`lightTheme`, `darkTheme`) |
| `cayendario/lib/app.dart` | 21 (`themeMode: ThemeMode.system`) |
| `profile/.../profile_screen.dart` | 203-240 (`_showThemePicker`), 74 (`onTap: Tema`) |
| `profile/.../profile_screen.dart` | 69 (`trailing: const Text('Seguir sistema')`) |
| `profile/.../profile_provider.dart` | completo (patrón de providers) |
| `profile/pubspec.yaml` | 18 (`ui_theme` dependency) |
| `ui/theme/pubspec.yaml` | 11-14 (deps actuales) |
