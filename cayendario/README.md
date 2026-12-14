# Cayendario

Aplicación Flutter para compartir eventos con amigos y grupos. Este paquete contiene la app, la composición de dependencias, el router, el tema y las Cloud Functions.

La arquitectura, la puesta en marcha y la documentación completa están en el [README raíz](../README.md).

## Ejecutar

Desde la raíz del repositorio:

```bash
melos bootstrap
cd cayendario
flutterfire configure --project=<tu-proyecto-firebase>
flutter run
```

## Cloud Functions

```bash
cd cayendario/functions
npm install
npm run build
```
