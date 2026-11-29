# La Granja Azul

Sistema multiplataforma de gestión de restaurante (asistencia del personal, carta, mesas, pedidos, cocina, caja, inventario, recetas, compras, reservaciones, utensilios, reportes y auditoría) para La Granja Azul, Chincha (Ica, Perú). Una sola base de código Flutter para Android, Windows y web, con Firebase Authentication y Cloud Firestore (plan Spark).

## Documentación

| Documento | Contenido |
|---|---|
| [`docs/DOCUMENTACION_TECNICA_COMPLETA.md`](docs/DOCUMENTACION_TECNICA_COMPLETA.md) | Toda la documentación técnica: estado de cada módulo, tecnologías y versiones, arquitectura, Firebase y reglas, APIs, seguridad, pruebas, despliegue, pendientes y decisiones |
| [`docs/MANUAL_DE_USUARIO.md`](docs/MANUAL_DE_USUARIO.md) | Instrucciones de uso para trabajadores y administradores |
| [`tools/identity-proxy/README.md`](tools/identity-proxy/README.md) | Guía del servidor intermedio (Cloudflare Worker) para la consulta de DNI y carné de extranjería |

## Requisitos

- Flutter 3.47.7 (stable) con Dart `^3.13.5`.
- Para Android: JDK compatible con Java 17 y Android SDK (Gradle 9.3.1, AGP 9.1.0, Kotlin 2.4.0 los descarga el wrapper).
- Para Windows: Visual Studio con «Desarrollo para el escritorio con C++».
- Para las pruebas de reglas de Firestore: Node.js, Java y `firebase-tools`.
- Acceso al proyecto Firebase `la-granja-azul-app` (archivo `.firebaserc`). **Nunca** subas a Git claves de cuenta de servicio, tokens ni archivos `.env`.

## Comandos

```powershell
flutter pub get
flutter gen-l10n                                  # si cambias lib/l10n/*.arb
dart run build_runner build --delete-conflicting-outputs   # si cambias las tablas de Drift

# Ejecutar (la consulta de identidad necesita la URL del servidor intermedio)
flutter run -d windows --dart-define=IDENTITY_PROXY_URL=https://granja-azul-identidad.identity-proxy.workers.dev

# Compilar
flutter build apk --debug
flutter build windows --debug
flutter build web --release

# Calidad
flutter analyze lib test tool --no-fatal-infos
flutter test --coverage
dart run tool/coverage_check.dart coverage/lcov.info 70

# Reglas de Firestore con el emulador
cd tools
npm ci
npm run test:rules
```

La integración continua (`.github/workflows/ci.yml`) ejecuta el análisis, las pruebas con cobertura, la compilación web y las pruebas de reglas con el emulador. No despliega nada.

## Estado

Los módulos están implementados con pruebas automatizadas; **ninguno tiene prueba física en dispositivos reales** y quedan funciones pendientes. El detalle verificado está en la sección 3 y en la sección 12 de la documentación técnica.
