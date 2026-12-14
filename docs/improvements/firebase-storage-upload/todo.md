# Firebase Storage + Upload de foto de perfil — Todos

## Fase 0 — Firebase Rules (5 min)
- [ ] Pegar Security Rules en Firebase Console

## Fase 1 — Data layer (30 min)
- [ ] Crear `packages/data/lib/datasources/remote/user_remote_datasource.dart`
- [ ] Añadir `updateProfileInAuth` a `AuthRemoteDataSource`
- [ ] Añadir `updateProfile` a `AuthRepository` (Firestore + Auth)
- [ ] Actualizar constructor y DI de `AuthRepository`
- [ ] Exportar en `data.dart`
- [ ] Tests de `auth_repository_test.dart` para `updateProfile`

## Fase 2 — Middleware (30 min)
- [ ] Implementar `_uploadToStorage` con `FirebaseStorage.instance`
- [ ] Conectar upload con `authRepository.updateProfile`
- [ ] Modificar `UpdateProfileMiddleware` para persistir
- [ ] Tests de middlewares

## Fase 3 — UI layer (40 min)
- [ ] Añadir `image_picker` a `profile/pubspec.yaml`
- [ ] Ejecutar `melos bootstrap` o `dart pub get`
- [ ] Añadir `uploadPhotoProvider` en `profile_provider.dart`
- [ ] Hacer clicable el icono de cámara en `ProfileScreen`
- [ ] Implementar `_pickAndUploadPhoto` (ImagePicker → Upload → invalidar)
- [ ] Widget tests de ProfileScreen

## Fase 4 — DI + compilación (10 min)
- [ ] Regenerar DI de `data` con build_runner
- [ ] Regenerar DI de `middleware` con build_runner
- [ ] Verificar que compila sin errores (flutter build)
