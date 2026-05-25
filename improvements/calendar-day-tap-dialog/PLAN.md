# Plan de Acción: CalendarScreen — Año ±3 y Dialog al pulsar día

## Problemas detectados

### 1. Sin flechas de navegación anual
En `packages/ui/templates/calendar/lib/screen/calendar_screen.dart` solo hay
flechas de mes (`chevron_left`/`chevron_right`). La especificación en
CONTEXT.md requiere flechas también para navegar entre años (±3 años desde
el actual).

### 2. Sin dialog al pulsar un día
Al pulsar un día (línea 140), solo se ejecuta:
```dart
onTap: () => setState(() => _selectedDay = date),
```
La especificación requiere un dialog rápido con: nombre del evento, hora,
selector rápido de invitados + botón "Más detalles →" para ir a `/event/add`.

### 3. Tipo `List<dynamic>` en vez de `List<Event>`
El método `_buildSelectedDayEvents` (línea 184) recibe `List<dynamic>` perdiendo
type safety. Debería ser `List<Event>`.

### 4. Spec vs implementación: `table_calendar`
CONTEXT.md menciona usar el paquete `table_calendar`, pero la implementación
actual es un `GridView.builder` custom. Esto también se replica en el
`MiniCalendar` del dashboard.

### 5. Arrays de meses/días duplicados
Las listas de nombres de meses (`Enero, Febrero...`) y días (`DO, LU, MA...`)
están definidas tanto en `calendar_screen.dart` (líneas 250-268) como en
`mini_calendar.dart` (líneas 124-127). Deberían compartirse y usar l10n.

---

## Archivos afectados

| Archivo | Rol |
|---------|-----|
| `packages/ui/templates/calendar/lib/screen/calendar_screen.dart` | Pantalla principal del calendario |
| `packages/ui/templates/calendar/lib/providers/calendar_provider.dart` | Provider de eventos del calendario |
| `packages/ui/templates/calendar/test/calendar_screen_test.dart` | Tests widget |
| `packages/ui/templates/dashboard/lib/widgets/mini_calendar.dart` | Mini calendario del dashboard (código duplicado) |
| `packages/domain/lib/entities/event.dart` | Entidad Event (type a usar) |

---

## Cambios necesarios

### 1. Añadir navegación anual (±3 años)

En `_buildMonthNavigator()` (líneas 58-88), añadir:
- `IconButton` con `Icons.keyboard_double_arrow_left` para año anterior
- `IconButton` con `Icons.keyboard_double_arrow_right` para año siguiente
- Límite: `_currentMonth.year - now.year <= 3` y `now.year - _currentMonth.year <= 3`

```dart
Widget _buildMonthNavigator() {
  final now = DateTime.now();
  final canGoBackYear = now.year - _currentMonth.year < 3;
  final canGoForward = _currentMonth.year - now.year < 3;
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(children: [
        if (canGoBackYear)
          IconButton(
            icon: const Icon(Icons.keyboard_double_arrow_left),
            onPressed: () => setState(() {
              _currentMonth = DateTime(_currentMonth.year - 1, _currentMonth.month);
            }),
          ),
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => setState(() {
            _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
          }),
        ),
      ]),
      Text('${_monthNames[_currentMonth.month - 1]} ${_currentMonth.year}',
          style: theme.textTheme.titleMedium),
      Row(children: [
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () => setState(() {
            _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
          }),
        ),
        if (canGoForward)
          IconButton(
            icon: const Icon(Icons.keyboard_double_arrow_right),
            onPressed: () => setState(() {
              _currentMonth = DateTime(_currentMonth.year + 1, _currentMonth.month);
            }),
          ),
      ]),
    ],
  );
}
```

### 2. Añadir dialog al pulsar día

Reemplazar el `onTap` del grid cell (línea 140) para que muestre un dialog
con la información del día y opción de crear evento.

Flujo:
1. Al pulsar día sin eventos → mostrar dialog con botón "Crear evento"
   que navega a `/event/add` con fecha pre-seleccionada
2. Al pulsar día con eventos → mostrar dialog listando eventos del día,
   con botón "Más detalles →" por cada uno que navega a `/event/:id`

```dart
onTap: () {
  final dayEvents = eventsAsync.asData?.value.events
      .where((e) => e.fecha.year == date.year &&
          e.fecha.month == date.month &&
          e.fecha.day == date.day)
      .toList() ?? [];

  if (!context.mounted) return;
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(formatDate(date)),
      content: dayEvents.isEmpty
          ? const Text('No hay eventos este día')
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: dayEvents.map((event) => ListTile(
                title: Text(event.nombre),
                subtitle: event.hora != null
                    ? Text(DateFormat.Hm().format(event.hora!))
                    : null,
                trailing: TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    context.push('/event/${event.id}');
                  },
                  child: const Text('Más detalles →'),
                ),
              )).toList(),
            ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(dialogContext).pop();
            // Navegar a crear evento con fecha pre-seleccionada
            // context.push('/event/add?date=${date.toIso8601String()}');
          },
          child: const Text('Crear evento'),
        ),
      ],
    ),
  );

  setState(() => _selectedDay = date);
},
```

> **Nota:** La navegación a `/event/add` con fecha pre-seleccionada requeriría
> pasar la fecha como query parameter. Actualmente `EventFormScreen` no
> soporta esto. Se puede añadir como mejora futura.

### 3. Corregir tipo `List<dynamic>` → `List<Event>`

Línea 184: cambiar firma del método y añadir import si es necesario.

```dart
Widget _buildSelectedDayEvents(
  ThemeData theme,
  ColorScheme colors,
  List<Event> selectedEvents,  // ANTES: List<dynamic>
)
```

`Event` ya está disponible via `import 'package:domain/domain.dart';`.

### 4. Decidir sobre `table_calendar`

**Opción A (recomendada):** Mantener implementación custom actual. Es más
ligera y evita añadir una dependencia grande. Actualizar CONTEXT.md para
reflejar la decisión.

**Opción B:** Migrar a `table_calendar`. Añadir dependencia al pubspec,
reemplazar el grid, configurar event dots, etc.

### 5. Arrays de meses/días a l10n

Los nombres de meses y días deben obtenerse via `Intl` o `DateFormat` en vez
de arrays hardcodeados. Esto también resuelve la internacionalización.

```dart
// En vez de array hardcodeado:
final monthName = DateFormat('MMMM', Localizations.localeOf(context).languageCode)
    .format(DateTime(2024, month));
```

---

## Tests

- [ ] Actualizar `calendar_screen_test.dart`:
  - Testear que las flechas de año aparecen/desaparecen según el límite ±3
  - Testear que al pulsar un día se muestra el dialog
  - Testear que el dialog muestra eventos del día
  - Testear empty state en el dialog
  - Testear navegación desde dialog a `/event/:id`

---

## Todos

- [ ] **1.** Añadir flechas de año (doble chevron) con límite ±3
- [ ] **2.** Reemplazar `onTap` del grid cell por `showDialog` con info del día
- [ ] **3.** Cambiar `List<dynamic>` → `List<Event>` en `_buildSelectedDayEvents`
- [ ] **4.** Decidir mantener calendario custom o migrar a `table_calendar` (y ejecutar acción)
- [ ] **5.** Reemplazar arrays hardcodeados de meses/días por `DateFormat` con l10n
- [ ] **6.** Extraer lógica de calendario compartida entre `calendar_screen.dart` y `mini_calendar.dart` (opcional)
- [ ] **7.** Actualizar tests de calendar_screen
- [ ] **8.** Ejecutar `flutter analyze` y `flutter test`
