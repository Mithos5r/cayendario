# Plan de Acción: GroupDetailScreen — Mostrar nombre y foto real de miembros

## Problema detectado

La grilla de miembros en GroupDetailScreen muestra el primer carácter del
ID del usuario (UUID) en vez de su nombre y foto reales.

**Archivo:** `packages/ui/templates/groups/lib/screen/group_detail_screen.dart`
**Líneas 144-178:**
```dart
Wrap(
  children: group.memberIds.map((memberId) {
    return Column(
      children: [
        CircleAvatar(
          child: Text(
            memberId[0].toUpperCase(),  // ← UUID[0], no nombre real
          ),
        ),
        Text(
          '${memberId.substring(0, 6)}...',  // ← UUID truncado, no nombre
        ),
      ],
    );
  }).toList(),
)
```

---

## Dependencia crítica

Este plan comparte la creación de la **colección `users` en Firestore** y la
capa de datos de usuarios con `docs/improvements/user-group-selectors/`. Ver ese
plan para los detalles completos de `UserRemoteDataSource`, `UserRepository`
y la persistencia de perfil.

---

## Archivos afectados

| Archivo | Rol |
|---------|-----|
| `packages/ui/templates/groups/lib/screen/group_detail_screen.dart` | UI de detalle de grupo |
| `packages/ui/templates/groups/lib/providers/groups_provider.dart` | Provider de grupo y miembros |
| `packages/domain/lib/entities/user_profile.dart` | Entidad UserProfile (ya existe) |
| `packages/domain/lib/usecases/` | GetUsersByIdsUseCase (nuevo) |
| `packages/data/lib/datasources/remote/user_remote_datasource.dart` | Nuevo (compartido) |
| `packages/data/lib/repositories/user_repository.dart` | Nuevo (compartido) |
| `packages/middleware/lib/usecases/get_users_by_ids_middleware.dart` | Nuevo (compartido) |

---

## Cambios necesarios

### 1. Provider de miembros del grupo

En `packages/ui/templates/groups/lib/providers/groups_provider.dart`, añadir:

```dart
final groupMembersProvider = FutureProvider.family<Map<String, UserProfile>, List<String>>(
  (ref, memberIds) async {
    if (memberIds.isEmpty) return {};
    final useCase = getIt<GetUsersByIdsUseCase>();
    final result = await useCase.execute(GetUsersByIdsParams(userIds: memberIds));
    return result.fold(
      (_) => <String, UserProfile>{},
      (list) => {for (final user in list.users) user.id: user},
    );
  },
);
```

### 2. Actualizar GroupDetailScreen

En `group_detail_screen.dart`, reemplazar el `Wrap` de miembros (líneas
144-178) por:

```dart
final memberIds = group.memberIds;
final membersAsync = ref.watch(groupMembersProvider(memberIds));

// En el builder:
membersAsync.when(
  data: (membersMap) => Wrap(
    spacing: 16,
    runSpacing: 12,
    children: memberIds.map((memberId) {
      final user = membersMap[memberId];
      final name = user?.nombre ?? 'Usuario';
      final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: colors.primaryContainer,
            backgroundImage: user?.fotoUrl != null
                ? NetworkImage(user!.fotoUrl!)
                : null,
            child: user?.fotoUrl != null
                ? null
                : Text(initial,
                    style: TextStyle(color: colors.onPrimaryContainer)),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 60,
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall,
            ),
          ),
        ],
      );
    }).toList(),
  ),
  loading: () => const Center(child: CircularProgressIndicator()),
  error: (_, __) => const Text('Error al cargar miembros'),
);
```

### 3. Cachear resolución de miembros

Para evitar fetching en cada rebuild, se puede cachear el resultado del
provider. `FutureProvider.family` ya cachea por `memberIds` (como key).

Si la lista de miembros cambia, el provider se re-ejecuta automáticamente.

---

## Datos duplicados en members subcollection (opcional)

Si no se quiere depender de la colección `users`, se puede almacenar
`nombre` y `fotoUrl` directamente en el subdocumento `members/{userId}`.

**Ventaja:** No necesita fetch adicional ni colección users.
**Desventaja:** Datos desactualizados si el usuario cambia su perfil.

En `group_remote_datasource.dart`, al crear grupo y añadir miembro:
```dart
// Al crear grupo (línea 15):
await doc.collection('members').doc(group.adminId).set({
  'fechaUnion': DateTime.now(),
  'addedBy': group.adminId,
  'nombre': adminUser.nombre,
  'fotoUrl': adminUser.fotoUrl,
});
```

Y en `getGroup()` leer la subcolección `members` para obtener los datos.

Esta es una solución más rápida pero menos mantenible. Se recomienda
la opción con colección `users` (enlace con user-group-selectors).

---

## Tests

- [ ] Actualizar `group_detail_screen_test.dart` para verificar que se muestran nombres reales
- [ ] Testear loading state mientras se resuelven miembros
- [ ] Testear error state
- [ ] Testear que usuarios con foto muestran NetworkImage
- [ ] Testear que usuarios sin foto muestran inicial

---

## Todos

- [ ] **1.** Implementar capa de datos de usuarios (ver user-group-selectors — compartido):
  - `UserRemoteDataSource` con `getUsersByIds`
  - `UserRepository`
  - `GetUsersByIdsUseCase` en domain
  - `get_users_by_ids_middleware` en middleware
  - Persistir perfil en Firestore tras registro/login
  - Registrar en DI + build_runner
- [ ] **2.** Añadir `groupMembersProvider` en `groups_provider.dart`
- [ ] **3.** Reemplazar `Wrap` de miembros en GroupDetailScreen por resolución de usuarios
- [ ] **4.** Manejar loading/error states
- [ ] **5.** Actualizar tests de GroupDetailScreen
- [ ] **6.** Ejecutar `flutter analyze` y `flutter test`
