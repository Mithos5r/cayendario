# Plan de Acción: EventForm — Selectores de usuarios y grupos

## Problema detectado

Los campos "Invitar personas" e "Invitar grupos" en el formulario de evento
son campos de texto plano donde el usuario debe escribir IDs o emails
separados por coma. La especificación requiere **selectores visuales**
(bottom sheets con búsqueda y selección multi).

**Archivo:** `packages/ui/templates/event_form/lib/screen/event_form_screen.dart`
**Líneas 184-203:**
```dart
_buildField(
  label: 'Invitar personas',
  child: TextFormField(
    controller: _invitedUsersController,
    decoration: const InputDecoration(
      hintText: 'user1@email.com, user2@email.com',
    ),
  ),
),
_buildField(
  label: 'Invitar grupos',
  child: TextFormField(
    controller: _invitedGroupsController,
    decoration: const InputDecoration(
      hintText: 'ID de grupos separados por coma',
    ),
  ),
),
```

---

## Dependencia crítica

Este plan depende de la creación de una **colección `users` en Firestore**
donde se persistan los perfiles de usuario (nombre, email, fotoUrl). Sin
esto, no es posible buscar/listar usuarios para invitarlos.

El plan `docs/improvements/group-member-profiles/` tiene la misma dependencia.
Ambos pueden compartir la nueva capa de datos.

---

## Capa Domain — Nuevos archivos

### 1. Entidad `UserProfileList`
**Archivo:** `packages/domain/lib/entities/user_profile_list.dart`
```dart
class UserProfileList extends Entity {
  const UserProfileList(this.users);
  final List<UserProfile> users;
  @override List<Object?> get props => [users];
}
```

### 2. Use case `SearchUsersUseCase`
**Archivo:** `packages/domain/lib/usecases/search_users_usecases.dart`
```dart
class SearchUsersParams extends Params {
  const SearchUsersParams({required this.query});
  final String query;
  @override bool get isValid => query.length >= 2;
  @override List<Object?> get props => [query];
}

class SearchUsersFailure extends Failure {
  const SearchUsersFailure({super.message});
  @override List<Object?> get props => [message];
}

class SearchUsersUseCase
    extends UseCase<UserProfileList, SearchUsersParams, SearchUsersFailure> {
  const SearchUsersUseCase();
  @override
  Future<Either<SearchUsersFailure, UserProfileList>> execute(SearchUsersParams params);
  @override
  SearchUsersFailure onInvalidParams() => const SearchUsersFailure();
}
```

---

## Capa Data — Nuevos archivos

### 1. Modelo `UserModel` (ya existe, verificar persistencia)
El modelo `UserModel` en `packages/data/lib/models/user_model.dart` ya tiene
`fromMap`/`toMap`. Solo falta persistirlo en Firestore.

### 2. Remote DataSource
**Archivo:** `packages/data/lib/datasources/remote/user_remote_datasource.dart`
```dart
@LazySingleton()
class UserRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> saveUserProfile(UserModel user) async {
    await _users.doc(user.id).set(user.toMap());
  }

  Future<UserModel> getUserById(String userId) async {
    final doc = await _users.doc(userId).get();
    if (!doc.exists) throw Exception('User not found');
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  Future<List<UserModel>> searchUsers(String query) async {
    // Búsqueda por nombre (Firestore no soporta full-text search nativa)
    // Opción 1: where('nombre', isGreaterThanOrEqualTo, query)
    //           .where('nombre', isLessThanOrEqualTo, query + '\uf8ff')
    // Opción 2: Usar Algolia/Typesense para búsqueda textual
    final snapshot = await _users
        .where('nombre', isGreaterThanOrEqualTo: query)
        .where('nombre', isLessThanOrEqualTo: '$query\uf8ff')
        .limit(20)
        .get();
    return snapshot.docs
        .map((doc) => UserModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<Map<String, UserModel>> getUsersByIds(List<String> userIds) async {
    // Firestore 'in' query max 30 values; batch if needed
    final batches = <List<String>>[];
    for (var i = 0; i < userIds.length; i += 30) {
      batches.add(userIds.sublist(i, (i + 30).clamp(0, userIds.length)));
    }
    final result = <String, UserModel>{};
    for (final batch in batches) {
      final snapshot = await _users
          .where(FieldPath.documentId, whereIn: batch)
          .get();
      for (final doc in snapshot.docs) {
        result[doc.id] = UserModel.fromMap(doc.data(), doc.id);
      }
    }
    return result;
  }
}
```

### 3. Repository
**Archivo:** `packages/data/lib/repositories/user_repository.dart`

### 4. Persistir perfil en registro/login
En `AuthRepository` o en el middleware de login/register, llamar a
`userRemoteDataSource.saveUserProfile(userModel)` después de crear/autenticar
al usuario.

---

## Capa Middleware

### `search_users_middleware.dart`
```dart
@LazySingleton(as: SearchUsersUseCase)
class SearchUsersMiddleware extends SearchUsersUseCase {
  SearchUsersMiddleware({required this.userRepository});
  final UserRepository userRepository;

  @override
  Future<Either<SearchUsersFailure, UserProfileList>> execute(
    SearchUsersParams params,
  ) async {
    try {
      final users = await userRepository.searchUsers(params.query);
      return Right(UserProfileList(users));
    } catch (e) {
      return Left(const SearchUsersFailure());
    }
  }
}
```

### Registrar en DI
Ejecutar `flutter pub run build_runner build --delete-conflicting-outputs`
en los paquetes data y middleware.

---

## Capa UI — EventFormScreen

### Estado local de selección
Reemplazar `TextEditingController` por estado manejado con `Set<String>`:
```dart
final Set<String> _selectedUserIds = {};
final Set<String> _selectedGroupIds = {};
```

### Selector de usuarios (bottom sheet)
```dart
void _showUserPicker(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      initialChildSize: 0.7,
      builder: (_, scrollController) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Invitar personas',
                style: Theme.of(sheetContext).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (query) {
                // ref.read(searchUsersProvider(query)).value
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Consumer(builder: (context, ref, _) {
                final usersAsync = ref.watch(searchUsersProvider(query));
                return usersAsync.when(
                  data: (users) => ListView.builder(
                    controller: scrollController,
                    itemCount: users.length,
                    itemBuilder: (_, i) => CheckboxListTile(
                      leading: CircleAvatar(
                        backgroundImage: users[i].fotoUrl != null
                            ? NetworkImage(users[i].fotoUrl!)
                            : null,
                        child: Text(users[i].nombre[0]),
                      ),
                      title: Text(users[i].nombre),
                      subtitle: Text(users[i].email),
                      value: _selectedUserIds.contains(users[i].id),
                      onChanged: (selected) {
                        setState(() {
                          if (selected == true) {
                            _selectedUserIds.add(users[i].id);
                          } else {
                            _selectedUserIds.remove(users[i].id);
                          }
                        });
                      },
                    ),
                  ),
                  loading: () => const Center(CircularProgressIndicator()),
                  error: (_, __) => const Text('Error al cargar usuarios'),
                );
              }),
            ),
            const Divider(),
            Text('${_selectedUserIds.length} seleccionados'),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: const Text('Listo'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
```

### Selector de grupos (bottom sheet similar)
Usar `myGroupsProvider` (ya existente en dashboard/groups) para cargar los
grupos del usuario y permitir selección múltiple.

### Chips de selección en el formulario
Reemplazar los TextFormField por un contenedor con chips:
```dart
_buildField(
  label: 'Invitar personas',
  child: InkWell(
    onTap: () => _showUserPicker(context),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: _selectedUserIds.isEmpty
          ? Text('Seleccionar personas...',
              style: TextStyle(color: colors.onSurfaceVariant))
          : Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _selectedUserIds.map((id) => Chip(
                label: Text(_userNames[id] ?? id),
                onDeleted: () => setState(() => _selectedUserIds.remove(id)),
              )).toList(),
            ),
    ),
  ),
),
```

### Provider de búsqueda de usuarios
**Archivo:** `packages/ui/templates/event_form/lib/providers/event_form_provider.dart`
```dart
final searchUsersProvider = FutureProvider.family<List<UserProfile>, String>(
  (ref, query) async {
    if (query.length < 2) return [];
    final useCase = getIt<SearchUsersUseCase>();
    final result = await useCase.execute(SearchUsersParams(query: query));
    return result.fold((_) => [], (list) => list.users);
  },
);
```

---

## Dependencia con group-member-profiles

Este plan y `docs/improvements/group-member-profiles/` comparten:
- La creación de la colección `users` en Firestore
- `UserRemoteDataSource`
- `UserRepository`
- La persistencia de perfil en registro/login

Se recomienda implementar ambos planes de forma coordinada, o primero
implementar la capa de datos de usuarios y luego los dos planes de UI.

---

## Todos

### Fase 1: Capa de datos de usuarios (compartida con group-member-profiles)

- [ ] **1.1** Crear `UserRemoteDataSource` en data (`saveUserProfile`, `searchUsers`, `getUsersByIds`)
- [ ] **1.2** Crear `UserRepository` en data
- [ ] **1.3** Crear `UserProfileList` entity en domain
- [ ] **1.4** Crear `SearchUsersUseCase` + `GetUsersByIdsUseCase` en domain
- [ ] **1.5** Crear `search_users_middleware` + `get_users_by_ids_middleware` en middleware
- [ ] **1.6** Persistir perfil en Firestore tras registro/login (en `AuthRepository` o middleware)
- [ ] **1.7** Registrar en DI y ejecutar build_runner

### Fase 2: UI del selector

- [ ] **2.1** Migrar estado de `TextEditingController` a `Set<String>` en EventFormScreen
- [ ] **2.2** Crear bottom sheet selector de usuarios con búsqueda
- [ ] **2.3** Crear bottom sheet selector de grupos (usando `myGroupsProvider`)
- [ ] **2.4** Reemplazar TextFormField por contenedor con chips + tap para abrir selector
- [ ] **2.5** Actualizar `_saveEvent` para usar `_selectedUserIds`/`_selectedGroupIds`
- [ ] **2.6** Crear provider `searchUsersProvider` en event_form
- [ ] **2.7** Actualizar tests de event_form
- [ ] **2.8** Ejecutar `flutter analyze` y `flutter test`
