# Plan de Acción: Google Sign-In Button — Logo oficial

## Problema detectado

El botón de "Continuar con Google" en la pantalla de login usa el icono
genérico `Icons.login` (una flecha entrando por una puerta) en vez del
logo oficial de Google "G".

**Archivo:** `packages/ui/templates/login/lib/widgets/google_sign_in_button.dart`
**Línea 29:**
```dart
icon: isLoading
    ? SizedBox(...)
    : const Icon(Icons.login, size: 20),
```

**Problemas:**
1. Viola las guías de branding de Google (requieren el logo "G" oficial)
2. Confunde al usuario (no asocia el botón con Google)
3. Reduce la tasa de conversión (los usuarios reconocen el logo de Google)

---

## Archivos afectados

| Archivo | Rol |
|---------|-----|
| `packages/ui/templates/login/lib/widgets/google_sign_in_button.dart` | Widget del botón |
| `cayendario/assets/` | Directorio de assets (añadir logo) |
| `cayendario/pubspec.yaml` | Registrar nuevo asset |
| `packages/ui/templates/login/pubspec.yaml` | Si necesita acceso a assets |

---

## Solución propuesta

### Opción A: Usar asset de imagen (Recomendada)

1. Descargar el logo "G" oficial de Google (PNG o SVG) en
   `cayendario/assets/images/google_logo.png`
2. Registrar en `cayendario/pubspec.yaml`:
   ```yaml
   flutter:
     assets:
       - assets/images/google_logo.png
   ```
3. Reemplazar en `google_sign_in_button.dart`:
   ```dart
   icon: isLoading
       ? const SizedBox(
           width: 20,
           height: 20,
           child: CircularProgressIndicator(strokeWidth: 2),
         )
       : Image.asset(
           'assets/images/google_logo.png',
           width: 20,
           height: 20,
         ),
   ```

**Nota de assets:** El botón está en el package `login`
(`packages/ui/templates/login/`). Para que un package acceda a assets del
package principal (`cayendario`), tiene dos opciones:
- Usar `AssetImage` con el prefijo `packages/cayendario/assets/images/...`
  (feo y frágil)
- Mover el asset al package `login` (mejor)
- **Opción recomendada:** Usar un package de assets compartido o definir el
  asset en el package `login` mismo.

Si se pone el asset en `packages/ui/templates/login/assets/`, el pubspec
del package `login` debe declararlo:
```yaml
flutter:
  assets:
    - assets/google_logo.png
```

### Opción B: Usar SVG con flutter_svg

Si se añade `flutter_svg` al proyecto:
```dart
import 'package:flutter_svg/flutter_svg.dart';

icon: SvgPicture.asset(
  'assets/google_logo.svg',
  width: 20,
  height: 20,
),
```

Ventaja: el logo SVG de Google es más nítido en todas las resoluciones.
Desventaja: añade una dependencia.

### Opción C: Usar paquete `google_sign_in_button`

Existe el paquete `google_sign_in_button` que proporciona el botón oficial.
Pero añade una dependencia externa para algo que podemos resolver con un asset.

---

## Consideraciones adicionales

### Tamaño y padding
El botón actual usa `OutlinedButton.icon` (línea 18). El logo debe tener
el mismo tamaño que el icono actual (20px) para mantener la alineación.

### Adaptación a tema oscuro
Google recomienda usar el logo estándar (no invertido) sobre fondos claros
y el logo blanco sobre fondos oscuros. Considerar:
```dart
final brightness = Theme.of(context).brightness;
final logoAsset = brightness == Brightness.dark
    ? 'assets/google_logo_light.png'
    : 'assets/google_logo.png';
```

### Strings hardcodeados
La label `'Continuar con Google'` (línea 30) está hardcodeada en español.
Debe externalizarse via l10n (ver plan `docs/improvements/l10n-wiring`).

---

## Tests

- [ ] Verificar que el logo de Google se renderiza en lugar de `Icons.login`
- [ ] Verificar que el tamaño es correcto (20x20)
- [ ] Verificar que sigue funcionando el loading state (CircularProgressIndicator)
- [ ] Verificar tema oscuro si se implementa

---

## Todos

- [ ] **1.** Elegir enfoque: asset PNG/SVG en package login o en cayendario
- [ ] **2.** Añadir asset del logo Google al proyecto
- [ ] **3.** Registrar asset en pubspec.yaml correspondiente
- [ ] **4.** Reemplazar `Icon(Icons.login)` por `Image.asset(...)` en `google_sign_in_button.dart`
- [ ] **5.** Ejecutar `flutter pub get` en paquetes afectados
- [ ] **6.** Verificar visualmente en simulador/dispositivo
- [ ] **7.** Ejecutar `flutter analyze` y `flutter test`
