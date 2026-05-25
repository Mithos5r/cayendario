# Firebase Storage + Upload de foto de perfil

## Contexto

### Stack
Flutter, Riverpod, go_router, Clean Architecture (domain / data / middleware / ui), Firestore, Firebase Storage, Firebase Auth

### Estado actual

- [x] Firebase inicializado vía `Firebase.initializeApp()` en `cayendario/lib/main.dart`
- [x] `firebase_options.dart` con `storageBucket: 'cayendario.firebasestorage.app'` para web, Android, iOS
- [x] Dependencia `firebase_storage: ^12.3.0` en `cayendario/pubspec.yaml` y `packages/data/pubspec.yaml`
- [x] `_uploadToStorage()` en `upload_photo_middleware.dart` **lanza `UnimplementedError`** — nunca se importa `firebase_storage` ni se llama a `FirebaseStorage.instance`
- [x] `AuthRepository.getCurrentUser()` lee de Firebase Auth (`FirebaseAuth.currentUser`), **no de Firestore**
- [x] Perfiles se almacenan solo en Firebase Auth (`displayName`, `photoURL`), **no en Firestore**
- [x] `UserModel` tiene `fromMap`/`toMap` preparado para Firestore pero **nunca se usa**
- [x] `UpdateProfileMiddleware` y `UploadPhotoMiddleware` **no persisten datos** — solo hacen `copyWith` y retornan
- [x] ProfileScreen tiene icono de cámara decorativo (no hace nada)
- [x] `image_picker: ^1.1.0` está en `cayendario/pubspec.yaml` pero **no** en `profile/pubspec.yaml`
- [x] Firebase Console: Storage bucket creado pero **sin Security Rules configuradas**

### Decisión arquitectónica

Los perfiles se almacenan en **Firestore** (colección `users`), consistentes con events/groups.
Al actualizar perfil se escribe **en Firestore y también en Firebase Auth** (`updateDisplayName`/`updatePhotoURL`) para que `getCurrentUser()` (que lee de Auth) funcione sin cambios.

## Archivos involucrados

| Archivo | Acción | Fase |
|---------|--------|------|
| `packages/data/lib/datasources/remote/user_remote_datasource.dart` | Crear | Fase 1 |
| `packages/data/lib/repositories/auth_repository.dart` | Modificar | Fase 1 |
| `packages/data/lib/data.dart` | Modificar (export) | Fase 1 |
| `packages/data/lib/di/init.module.dart` | Regenerar (build_runner) | Fase 4 |
| `packages/middleware/lib/usecases/upload_photo_middleware.dart` | Modificar | Fase 2 |
| `packages/middleware/lib/usecases/update_profile_middleware.dart` | Modificar | Fase 2 |
| `packages/middleware/lib/di/init.module.dart` | Regenerar (build_runner) | Fase 4 |
| `packages/ui/templates/profile/pubspec.yaml` | Modificar (añadir image_picker) | Fase 3 |
| `packages/ui/templates/profile/lib/providers/profile_provider.dart` | Modificar | Fase 3 |
| `packages/ui/templates/profile/lib/screen/profile_screen.dart` | Modificar | Fase 3 |
| Firebase Console → Storage → Rules | Configurar manualmente | Fase 0 |

---

## Fase 0 — Firebase Console: Security Rules

**Duración estimada:** 5 min  
**Depende de:** Nada  
**Bloquea a:** Fase 2

Ir a Firebase Console → proyecto `cayendario` → Storage → Rules y pegar:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /profile_photos/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null
        && request.auth.uid == userId
        && request.resource.size < 5 * 1024 * 1024;
    }
  }
}
```

### Todo
- [ ] Pegar Security Rules en Firebase Console

---

## Fase 1 — Data layer: persistir perfil en Firestore

**Duración estimada:** 30 min  
**Depende de:** Nada  
**Bloquea a:** Fase 2

### 1.1 Crear `UserRemoteDataSource`

**Archivo:** `packages/data/lib/datasources/remote/user_remote_datasource.dart`

**Propósito:** CRUD de perfiles en Firestore colección `users`. Sigue el mismo patrón que `EventRemoteDataSource` y `GroupRemoteDataSource`.

```
packages/data/lib/datasources/remote/
  ├── auth_remote_datasource.dart    (existente — Firebase Auth)
  ├── event_remote_datasource.dart  (existente — Firestore)
  ├── group_remote_datasource.dart  (existente — Firestore)
  ├── notification_remote_datasource.dart (existente — FCM)
  └── user_remote_datasource.dart   <<< NUEVO — Firestore
```

**Métodos:**
- `Future<UserModel?> getUser(String id)` — `_firestore.collection('users').doc(id).get()`
- `Future<void> upsertUser(UserModel user)` — `set(user.toMap(), SetOptions(merge: true))`

**Anotación:** `@LazySingleton()`

### 1.2 Modificar `AuthRepository`

**Archivo:** `packages/data/lib/repositories/auth_repository.dart`

**Cambios:**
1. Añadir dependencia `UserRemoteDataSource` al constructor
2. Añadir método:

```dart
Future<Either<UpdateProfileFailure, UserProfile>> updateProfile({
  required String nombre,
  String? fotoUrl,
}) async {
  try {
    final userResult = await getCurrentUser();
    return userResult.fold(
      (failure) => Left(const UpdateProfileFailure()),
      (user) async {
        final updated = user.copyWith(nombre: nombre, fotoUrl: fotoUrl);
        final model = UserModel.fromEntity(updated);

        // Persistir en Firestore
        await _userRemoteDataSource.upsertUser(model);

        // Sincronizar Firebase Auth (para que getCurrentUser() funcione)
        final firebaseUser = _firebaseAuth.currentUser;
        if (firebaseUser != null) {
          if (firebaseUser.displayName != nombre) {
            await firebaseUser.updateDisplayName(nombre);
          }
          if (firebaseUser.photoURL != fotoUrl) {
            await firebaseUser.updatePhotoURL(fotoUrl);
          }
        }

        return Right(updated);
      },
    );
  } catch (e) {
    return Left(const UpdateProfileFailure());
  }
}
```

**Nota:** Necesitarás acceder a `FirebaseAuth.instance` directamente (o pasar `AuthRemoteDataSource` que ya lo tiene). La opción más limpia es inyectar `AuthRemoteDataSource` y delegar las operaciones de Auth a él. Simplificando: puedes hacer que `updateProfile` reciba también el `FirebaseAuth.instance` o bien pasar el `AuthRemoteDataSource` al repositorio y añadirle un método `updateProfileInAuth` allí.

**Alternativa más simple:** Añadir `updateProfileInAuth` a `AuthRemoteDataSource`:

```dart
Future<void> updateProfileInAuth(String nombre, String? fotoUrl) async {
  final user = _firebaseAuth.currentUser;
  if (user == null) return;
  if (user.displayName != nombre) await user.updateDisplayName(nombre);
  if (user.photoURL != fotoUrl) await user.updatePhotoURL(fotoUrl);
}
```

Y en `AuthRepository.updateProfile` llamar a ambos datasources.

### 1.3 Exportar en `data.dart`

**Archivo:** `packages/data/lib/data.dart`

Añadir:
```dart
export 'datasources/remote/user_remote_datasource.dart';
```

### 1.4 Actualizar unit tests

**Archivos afectados:** `packages/data/test/repositories/auth_repository_test.dart`

Añadir test para `updateProfile` con `UserRemoteDataSource` mockeado.

### Todo
- [ ] Crear `packages/data/lib/datasources/remote/user_remote_datasource.dart`
- [ ] Añadir `updateProfileInAuth` a `AuthRemoteDataSource`
- [ ] Añadir `updateProfile` a `AuthRepository` con doble persistencia (Firestore + Auth)
- [ ] Actualizar constructor y DI de `AuthRepository`
- [ ] Exportar en `data.dart`
- [ ] Añadir tests de `auth_repository_test.dart` para `updateProfile`

---

## Fase 2 — Middleware: upload a Storage + persistencia

**Duración estimada:** 30 min  
**Depende de:** Fase 1  
**Bloquea a:** Fase 3

### 2.1 Implementar `_uploadToStorage` en `UploadPhotoMiddleware`

**Archivo:** `packages/middleware/lib/usecases/upload_photo_middleware.dart`

**Cambios:**
1. Añadir imports:
   ```dart
   import 'dart:io';
   import 'package:firebase_storage/firebase_storage.dart';
   ```
2. Reemplazar el stub:

```dart
Future<String> _uploadToStorage(String userId, String imagePath) async {
  final ref = FirebaseStorage.instance
      .ref('profile_photos/$userId.jpg');
  final metadata = SettableMetadata(contentType: 'image/jpeg');
  await ref.putFile(File(imagePath), metadata);
  return await ref.getDownloadURL();
}
```

3. Modificar `execute` para:
   - Obtener `userId` del `authRepository.getCurrentUser()`
   - Llamar `_uploadToStorage(userId, params.imagePath)` para obtener URL
   - Llamar `authRepository.updateProfile(nombre: user.nombre, fotoUrl: url)`
   - Retornar el resultado persistido

### 2.2 Modificar `UpdateProfileMiddleware`

**Archivo:** `packages/middleware/lib/usecases/update_profile_middleware.dart`

**Cambio:** Reemplazar el `copyWith` con una llamada a `authRepository.updateProfile(...)`:

```dart
final result = await authRepository.updateProfile(
  nombre: params.nombre,
  fotoUrl: params.fotoUrl,
);
return result;
```

### 2.3 Actualizar unit tests

**Archivos:**
- `packages/middleware/test/usecases/upload_photo_middleware_test.dart`
- `packages/middleware/test/usecases/update_profile_middleware_test.dart`

### Todo
- [ ] Implementar `_uploadToStorage` con `FirebaseStorage.instance`
- [ ] Conectar upload con `authRepository.updateProfile`
- [ ] Modificar `UpdateProfileMiddleware` para persistir
- [ ] Añadir tests

---

## Fase 3 — UI layer: image_picker + provider + pantalla

**Duración estimada:** 40 min  
**Depende de:** Fase 2  
**Bloquea a:** Nada (última fase de código)

### 3.1 Añadir `image_picker` al profile package

**Archivo:** `packages/ui/templates/profile/pubspec.yaml`

Añadir en `dependencies:`:
```yaml
image_picker: ^1.1.0
```

Ejecutar `dart pub get` en el workspace.

### 3.2 Añadir provider de upload

**Archivo:** `packages/ui/templates/profile/lib/providers/profile_provider.dart`

Añadir:
```dart
final uploadPhotoProvider = FutureProvider.family<UserProfile?, String>(
  (ref, imagePath) async {
    final useCase = getIt<UploadPhotoUseCase>();
    final result = await useCase.execute(UploadPhotoParams(imagePath: imagePath));
    return result.fold((_) => null, (user) => user);
  },
);
```

### 3.3 Modificar `ProfileScreen`

**Archivo:** `packages/ui/templates/profile/lib/screen/profile_screen.dart`

**Cambios:**

1. Importar `image_picker`: `import 'package:image_picker/image_picker.dart';`

2. Hacer clicable el icono de cámara — reemplazar el `Container` decorativo por un `IconButton` o `GestureDetector`:

```dart
Positioned(
  bottom: 0,
  right: 0,
  child: GestureDetector(
    onTap: () => _pickAndUploadPhoto(context, ref),
    child: Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.primary,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.camera_alt,
        size: 18,
        color: colors.onPrimary,
      ),
    ),
  ),
),
```

3. Añadir método `_pickAndUploadPhoto`:

```dart
Future<void> _pickAndUploadPhoto(BuildContext context, WidgetRef ref) async {
  final picker = ImagePicker();
  final xFile = await picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 512,
    maxHeight: 512,
  );
  if (xFile == null) return;

  final scaffold = ScaffoldMessenger.of(context);
  try {
    await ref.read(uploadPhotoProvider(xFile.path).future);
    ref.invalidate(currentUserProvider);
    if (context.mounted) {
      scaffold.showSnackBar(
        const SnackBar(content: Text('Foto actualizada')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      scaffold.showSnackBar(
        SnackBar(content: Text('Error al subir foto: $e')),
      );
    }
  }
}
```

4. Opcional: añadir `CircularProgressIndicator` mientras se sube la foto (puede ser un estado local `_isUploading`).

### 3.4 Actualizar widget tests

**Archivo:** `packages/ui/templates/profile/test/profile_screen_test.dart`

### Todo
- [ ] Añadir `image_picker` a `profile/pubspec.yaml`
- [ ] Ejecutar `dart pub get`
- [ ] Añadir `uploadPhotoProvider` en `profile_provider.dart`
- [ ] Hacer clicable el icono de cámara en `ProfileScreen`
- [ ] Implementar `_pickAndUploadPhoto` con ImagePicker + UploadPhotoUseCase + invalidación
- [ ] Añadir widget tests

---

## Fase 4 — Regenerar DI y verificar compilación

**Duración estimada:** 10 min  
**Depende de:** Fase 1 y Fase 2  
**Bloquea a:** Nada

### 4.1 Regenerar módulos injectable

```bash
cd packages/data && dart run build_runner build --delete-conflicting-outputs
cd packages/middleware && dart run build_runner build --delete-conflicting-outputs
```

Esto regenera:
- `packages/data/lib/di/init.module.dart`
- `packages/middleware/lib/di/init.module.dart`

### 4.2 Verificar compilación

```bash
cd cayendario && dart run build_runner build --delete-conflicting-outputs
```

### Todo
- [ ] Regenerar DI de `data` con build_runner
- [ ] Regenerar DI de `middleware` con build_runner
- [ ] Verificar que compila sin errores

---

## Dependencias entre fases

```
Fase 0 (Firebase Rules)
  │
  ▼
Fase 1 (Data layer) ──► Fase 4 (DI regeneration)
  │
  ▼
Fase 2 (Middleware) ──► Fase 4 (DI regeneration)
  │
  ▼
Fase 3 (UI layer)
```

Fase 0, 1 y 2 se pueden hacer secuencialmente.
Fase 3 requiere Fase 2 terminada.
Fase 4 requiere Fase 1 y Fase 2 terminadas.

---

## Comandos útiles

```bash
# Regenerar DI
cd ~/cayendario/packages/data && dart run build_runner build --delete-conflicting-outputs
cd ~/cayendario/packages/middleware && dart run build_runner build --delete-conflicting-outputs

# Obtener dependencias tras modificar pubspec
cd ~/cayendario && melos bootstrap

# Tests
cd ~/cayendario/packages/data && dart test
cd ~/cayendario/packages/middleware && dart test
cd ~/cayendario && flutter test
```

---

## Referencias

- CONTEXT.md — especificaciones del proyecto
- `packages/data/lib/datasources/remote/event_remote_datasource.dart` — patrón a seguir para UserRemoteDataSource
- `packages/data/lib/di/init.module.dart` — ejemplo de registro DI
- `packages/middleware/lib/di/init.module.dart` — registro de middlewares
- `packages/ui/templates/profile/lib/screen/profile_screen.dart` — pantalla a modificar
- `cayendario/design/mockups/profile.png` — mockup de referencia
