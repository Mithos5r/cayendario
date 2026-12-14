# Cayendario

Aplicación Flutter para organizar y compartir eventos con amigos y grupos: crea un evento, invita a personas o a un grupo completo, gestiona las respuestas de los invitados y recibe recordatorios locales y notificaciones push.

## Arquitectura

Monorepo gestionado con [Melos](https://pub.dev/packages/melos) siguiendo Clean Architecture:

| Ruta | Responsabilidad |
|------|-----------------|
| `cayendario/` | App Flutter (composición, router, DI, tema, l10n) y Cloud Functions en `cayendario/functions/` |
| `packages/domain/` | Entidades y casos de uso abstractos |
| `packages/data/` | Modelos, datasources y repositorios |
| `packages/middleware/` | Implementación de casos de uso, mappers e inyección de dependencias |
| `packages/ui/theme/` | Design system Material 3 |
| `packages/ui/templates/` | Paquetes UI por feature: login, dashboard, calendar, groups, event_form, profile |
| `docs/` | Documentación técnica, diseño, planes y reglas de Firebase |

Servicios: Firebase Auth (email/contraseña y Google), Cloud Firestore, Cloud Functions (envío de push) y notificaciones locales.

## Requisitos

- Flutter y Dart (ver restricciones en `pubspec.yaml`)
- Melos
- Firebase CLI y FlutterFire CLI
- Un proyecto de Firebase propio (o acceso al proyecto existente)

## Puesta en marcha

```bash
git clone git@github.com:Mithos5r/cayendario.git
cd cayendario

dart pub global activate melos
melos bootstrap

cd cayendario
flutterfire configure --project=<tu-proyecto-firebase>
flutter run
```

Las claves y la configuración generada por Firebase (`firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`, `firebase.json` dentro de `cayendario/`) están en `.gitignore` y no se versionan.

Para usar un proyecto Firebase propio, crea el proyecto, habilita Authentication, Firestore, Functions y Cloud Messaging, y despliega las reglas e índices versionados en `docs/firebase/`:

```bash
firebase deploy --project=<tu-proyecto-firebase> --only firestore:rules,firestore:indexes
```

## Comandos útiles

```bash
melos run analyze
melos run test
melos run build_runner
```

## Documentación

- [Contexto técnico](docs/context.md)
- [Estado del proyecto](docs/status.md)
- [Diseño](docs/design/DESIGN.md)
- [Planes y mejoras](docs/improvements/)
- [Reglas de Firebase](docs/firebase/README.md)
- [Agentes de desarrollo](docs/agents/agents.md)

## Licencia

MIT — ver [LICENSE](LICENSE).
