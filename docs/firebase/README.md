# Firebase

Este directorio contiene la configuración versionada de Firebase para el proyecto `cayendario`:

- `firestore.rules`: reglas de seguridad de Firestore.
- `firestore.indexes.json`: índices compuestos de Firestore.
- `storage.rules`: reglas de Cloud Storage (denegación por defecto; la subida de fotos aún no está implementada).

`firebase.json` en la raíz del repositorio apunta a las reglas e índices de Firestore y a `cayendario/functions`.

> Cloud Storage todavía no está inicializado en el proyecto `cayendario`. Cuando se active desde Firebase Console, añade `"storage": { "rules": "docs/firebase/storage.rules" }` a `firebase.json` y despliega con `firebase deploy --project cayendario --only storage`.

## Configuración local

Las credenciales y la configuración generada por Firebase **no se versionan**. Cada desarrollador debe ejecutar:

```bash
cd cayendario
flutterfire configure --project=cayendario
```

Esto genera localmente, entre otros:

- `cayendario/lib/firebase_options.dart`
- `cayendario/android/app/google-services.json`
- `cayendario/ios/Runner/GoogleService-Info.plist`
- `cayendario/firebase.json`

Todos están incluidos en `.gitignore`.

## Desplegar reglas e índices

Desde la raíz del repositorio:

```bash
firebase deploy --project cayendario --only firestore:rules,firestore:indexes
```
