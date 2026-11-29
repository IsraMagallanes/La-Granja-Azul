# Documentación técnica completa — La Granja Azul

> Documento técnico único del proyecto. Reúne y sustituye al README extenso, a `ESTADO_PROYECTO`, `ARQUITECTURA`, `FASE_4`, `FASE_5`, `PLAN_MEJORAS_RUBRICA`, `INFORME_CUMPLIMIENTO_RUBRICAS`, `PROPUESTA_ASISTENCIA_QR_E_INVENTARIOS`, `LIMITES_FIRESTORE`, `VALIDACION_FIREBASE_REAL`, `RETIRO_CUENTAS_TERMINAL` y los nueve `CHECKLIST_FISICO_*`. Las instrucciones para el personal están en `docs/MANUAL_DE_USUARIO.md` y **no** se repiten aquí.

**Fecha de verificación contra el código:** 2026-11-29 · **Rama:** `main` · **Cambios sin confirmar:** sí (el árbol de trabajo contiene las fases 1 a 5 del plan de la rúbrica y esta reorganización; no hay commit de ellas).

## Índice

1. [Cómo leer este documento](#1-cómo-leer-este-documento)
2. [Resumen del sistema](#2-resumen-del-sistema)
3. [Estado de implementación](#3-estado-de-implementación)
4. [Tecnologías, versiones y entorno](#4-tecnologías-versiones-y-entorno)
5. [Arquitectura, POO, SOLID y patrones](#5-arquitectura-poo-solid-y-patrones)
6. [Estructura del repositorio](#6-estructura-del-repositorio)
7. [Firebase: proyecto, autenticación, Firestore y reglas](#7-firebase-proyecto-autenticación-firestore-y-reglas)
8. [Servicios externos y APIs](#8-servicios-externos-y-apis)
9. [Seguridad y privacidad](#9-seguridad-y-privacidad)
10. [Pruebas, calidad y CI](#10-pruebas-calidad-y-ci)
11. [Compilación, ejecución, herramientas y despliegue](#11-compilación-ejecución-herramientas-y-despliegue)
12. [Pendientes, riesgos y límites conocidos](#12-pendientes-riesgos-y-límites-conocidos)
13. [Trazabilidad con la rúbrica DAE-FR-19](#13-trazabilidad-con-la-rúbrica-dae-fr-19)
14. [Información no recuperada o no verificada](#14-información-no-recuperada-o-no-verificada)
- Anexos (material conservado de los documentos retirados): [A](#anexo-a-registro-técnico-por-funcionalidad-2026-11-27-a-2026-11-28) · [B](#anexo-b-plan-maestro-decisiones-técnicas-y-fase-8b) · [C](#anexo-c-historial-de-fases-y-estado-del-proyecto) · [D](#anexo-d-fases-históricas-4-y-5-carta-mesas-y-pedidos) · [E](#anexo-e-propuesta-de-asistencia-qr-retiro-de-almacén-e-inventarios) · [F](#anexo-f-límites-de-firestore-validación-en-firebase-real-y-retiro-de-terminales) · [G](#anexo-g-plan-de-mejoras-e-informe-de-cumplimiento-de-la-rúbrica) · [H](#anexo-h-checklists-de-pruebas-físicas) · [I](#anexo-i-guía-de-git-y-github-entorno-y-secretos) · [J](#anexo-j-pago-mixto-comprobantes-códigos-de-barras-de-utensilios-e-información-comercial-2026-11-29)

---

## 1. Cómo leer este documento

- **Secciones 2 a 14:** redactadas y **contrastadas con el código y la configuración del repositorio el 2026-11-29**. Son la referencia vigente.
- **Anexos A a I:** texto conservado de los documentos de seguimiento que se retiraron (decisiones, antecedentes, resultados de pruebas, procedimientos). Llevan la fecha en que se escribieron; **cuando una cifra o una frase de un anexo contradice las secciones 2 a 14, valen las secciones 2 a 14**. Las referencias a archivos retirados dentro de los anexos apuntan ahora al anexo correspondiente. Dentro de los anexos, «el README» o «README.md» designa el **antiguo README del plan maestro** (hoy repartido entre los Anexos A, B e I); el  actual es solo una entrada breve.
- **Estados:** ✅ implementado · 🟡 parcial · ⏳ pendiente · **no demostrado** = no hay evidencia en el repositorio (por ejemplo, ninguna prueba en dispositivo físico).
- **Tipos de evidencia** (no se mezclan): *código* (existe), *automatizada* (prueba que pasó en una corrida documentada), *servicio real* (se ejecutó contra Firebase u otra API real), *visual* (alguien miró la pantalla), *física* (dispositivo real). Hoy hay mucha evidencia de código y automatizada, poca de servicio real y ninguna física.

## 2. Resumen del sistema

**La Granja Azul** es un sistema multiplataforma de gestión de restaurante (Chincha, Ica, Perú): asistencia del personal, carta, mesas, pedidos, cocina, caja, inventario, recetas, compras, reservaciones, utensilios, reportes y auditoría, con permisos por rol. Es el producto formativo del curso *Desarrollo de Sistemas Multiplataforma* (UPSJB, ciclo VI).

- Una sola base de código **Flutter/Dart** para Android, Windows (escritorio) y web (carta pública y administración).
- **Firebase Authentication** + **Cloud Firestore** en plan **Spark** (sin Blaze, sin Cloud Functions, sin Storage). La seguridad se apoya en `firestore.rules`, probadas con el emulador.
- **5 roles:** Superadmin, Admin, Mesero, Cocina y Cajero (el rol «Almacén» se retiró; ver Anexo E). Los permisos se aplican en la app (`PermissionService`) y en las reglas, y una prueba contrasta ambas matrices.
- Identidad visual azul y blanco (referencia `docs/referencias/diseno.jpeg`), tema claro/oscuro, español e inglés.
- Tamaño medido el 2026-11-29: 217 archivos Dart en `lib/` (≈30 200 líneas sin código generado), ≈15 100 líneas de pruebas Dart, 47 archivos de prueba Flutter y 21 archivos `*.test.js` en `tools/`.

## 3. Estado de implementación

«Implementado» significa: interfaz, lógica, reglas de Firestore, permisos y pruebas automatizadas. **Ningún módulo tiene prueba física en dispositivo real** (ver §10 y Anexo H).

### 3.1 Los 15 módulos

| # | Módulo | Estado | Qué está hecho | Qué falta |
|---|---|---|---|---|
| 1 | Autenticación y permisos | ✅ | Login con correo verificado, recuperación, bloqueo de inactivos, matriz módulo×acción en app y reglas, jornada como condición de acceso | Prueba física |
| 2 | Gestión de personal | ✅ | Alta con cuenta, estados, baja lógica, restricciones de recontratación, consulta de DNI/CE, corrección de documento | Editar el correo; prueba física |
| 3 | Asistencia (QR, GPS, mapa) | ✅ | QR con hora del servidor, horarios, correcciones, validación GPS, mapa de asistencia, conservación 90 días (manual) | Cierre automático de jornada; plazo de conservación por definir; prueba física con Android |
| 4 | Productos y categorías | ✅ | Carta, fotos (bytes en Firestore), disponibilidad | Precio/costo enlazados a recetas |
| 5 | Carta digital pública | ✅ | `/carta` sin login, web | Sin carrito ni pagos (por diseño) |
| 6 | Mesas | ✅ | Estado, ocupación con el primer plato, unir/separar mesas | Prueba física |
| 7 | Pedidos | ✅ | Pedidos de mesa, sin mesa y «Para llevar», colaboración entre meseros, cancelación con motivo | Prueba física |
| 8 | Cocina | 🟡 | Tablero por estados, tiempos, descuento automático de inventario al marcar «Listo» | Aviso sonoro, impresión de tickets, consulta por estado |
| 9 | Caja y ventas | 🟡 | Cobro, turnos de caja, movimientos, cierre | Anulaciones y devoluciones, comprobantes |
| 10 | Inventario | ✅ | Insumos, movimientos, alertas, código de barras, foto del insumo | Prueba física; consulta real de las APIs de código de barras |
| 11 | Recetas y costos | 🟡 | Receta, costo por porción, margen | Precio enlazado a la receta |
| 12 | Proveedores y compras | ✅ | Compra → recepción atómica a stock | Pagos a proveedores, adjuntos |
| 13 | Reservaciones | 🟡 | Reserva por mesa y horario, estados, «Sentar y abrir pedido» atómico | Bloqueo del cruce de horarios a nivel de reglas; avisos al cliente |
| 14 | Reportes y estadísticas | 🟡 | Ventas, platos, asistencia, inventario/costos por periodo | Exportar CSV/PDF, gráficos, comparar periodos |
| 15 | Configuración y auditoría | 🟡 | Auditoría de solo lectura (Superadmin); **configuración personal** (tema, idioma, país, moneda) | Configuración del negocio; auditoría en todos los módulos |

### 3.2 Funciones adicionales (fuera de los 15 módulos)

| Función | Estado | Referencia |
|---|---|---|
| Utensilios (catálogo, asignaciones a meseros, movimientos, costos) | ✅ | Anexo E §8 |
| Consulta de identidad DNI/CE vía servidor intermedio (Cloudflare Worker) | ✅ código · **sin prueba real** (falta el token de Factiliza) | §8, Anexo A |
| Configuración personal y tipos de cambio (Frankfurter) | ✅ | Anexo A |
| Caché SQLite (Drift) de la carta, con aviso de datos antiguos | ✅ · verificado en Windows, emulador Android y Chrome con Firestore simulado | §5, Anexo C |
| Internacionalización es/en (1 017 claves por idioma) | 🟡 | §5.9; ≈264 literales candidatos sin migrar (inventario heurístico) |
| Accesibilidad (contraste, texto 2×, semántica en componentes) | 🟡 | §5.10 |
| CI en GitHub Actions | 🟡 archivo creado, **nunca ejecutado en GitHub** | §10 |

### 3.3 Qué es nuevo respecto a lo escrito antes del 2026-11-28

Las versiones anteriores del informe académico y de varios documentos decían que no había API, almacenamiento local, CI ni internacionalización. Hoy existen (verificado en `pubspec.yaml` y `lib/`): cuatro clientes HTTP (`frankfurter_client.dart`, `product_lookup.dart`, `product_image.dart`, `factiliza_proxy_provider.dart`), SQLite con Drift (`lib/core/local/`), `shared_preferences` en uso (`preferences_repository.dart`), `lib/l10n/` y `.github/workflows/ci.yml`.

## 4. Tecnologías, versiones y entorno

### 4.1 Requisitos del proyecto (de `pubspec.yaml`, `android/` y `.firebaserc`)

| Requisito | Valor | Origen |
|---|---|---|
| Dart SDK | `^3.13.5` | `pubspec.yaml` |
| Flutter | 3.47.7 estable (la usa el CI y el equipo) | `flutter --version`, `ci.yml` |
| Java del proyecto Android | compatibilidad 17 | `android/app/build.gradle.kts` |
| Gradle Wrapper | 9.3.1 | `android/gradle/wrapper/gradle-wrapper.properties` |
| Android Gradle Plugin / Kotlin / Google Services | 9.1.0 / 2.4.0 / 4.4.4 | `android/settings.gradle.kts` |
| Proyecto Firebase | `la-granja-azul-app` (plan Spark, región Firestore `southamerica-east1`) | `.firebaserc`, `firebase.json` |
| Dependencias Dart | las de `pubspec.lock` (`flutter pub get`) | `pubspec.lock` |

### 4.2 Dependencias (`pubspec.yaml`, restricciones declaradas)

| Paquete | Restricción | Uso |
|---|---|---|
| flutter_riverpod | ^3.4.3 | Estado e inyección de dependencias |
| go_router | ^18.1.1 | Navegación, redirección por sesión, rol y jornada |
| equatable / rxdart | ^3.0.0 / ^0.28.0 | Igualdad por valor; combinación de flujos |
| firebase_core / firebase_auth / cloud_firestore | ^5.1.0 / ^7.0.1 / ^7.1.0 | Firebase |
| qr_flutter / mobile_scanner | ^4.1.0 / ^7.4.2 | Generar y leer QR (y códigos de barras); el escaneo con cámara no existe en Windows |
| shared_preferences | ^2.5.6 | Copia local de preferencias por cuenta y de tipos de cambio |
| drift / drift_flutter (dev: drift_dev, build_runner) | ^2.35.4 / ^0.3.1 (^2.35.3, ^2.17.1) | SQLite local (caché de la carta) |
| http | ^1.6.0 | Clientes de API REST |
| intl / flutter_localizations | ^0.20.3 / SDK | Formatos e internacionalización |
| geolocator / flutter_map / latlong2 | ^14.1.2 / ^8.3.2 / ^0.10.1 | GPS de asistencia y mapa (OpenStreetMap) |
| image_picker / image | ^1.2.4 / ^4.13.1 | Foto de platos e insumos y su compresión |
| url_launcher | ^6.3.3 | Abrir WhatsApp |
| cupertino_icons | ^1.0.8 | Iconos |
| flutter_lints (dev) | ^6.0.0 | Análisis estático (`analysis_options.yaml`) |

Los demás complementos de herramientas (Node, Firebase CLI, etc.) figuran en el Anexo I.

### 4.3 Plataformas

- **Android:** permisos `INTERNET`, `CAMERA`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`; `uses-feature` de cámara y GPS no obligatorios. El build de **release se firma hoy con la clave de debug** (`android/app/build.gradle.kts`): hay que definir una firma propia antes de distribuir.
- **Windows:** `DefaultFirebaseOptions.windows` reutiliza la app Web registrada (Anexo A, «Windows y Firebase»). `mobile_scanner` no tiene implementación para Windows.
- **Web:** `web/` incluye `sqlite3.wasm` y `drift_worker.js` (copias de las versiones `sqlite3-3.5.2` y `drift-2.35.4`); si se actualizan los paquetes hay que volver a descargarlos de la misma versión. Firebase Hosting **no** está configurado (`firebase.json` no tiene `hosting`).
- **iOS/macOS/Linux:** no configurados.
- `pubspec.yaml` conserva `description: "A new Flutter project."` y `version: 1.0.0+1`.

## 5. Arquitectura, POO, SOLID y patrones

El texto siguiente (§5.1 a §5.11) es el documento `ARQUITECTURA.md` tal como estaba el 2026-11-28, con las cifras actualizadas aquí:

| Dato | Valor verificado el 2026-11-29 |
|---|---|
| `abstract interface class` en `lib/` | 29 (19 de repositorio) |
| `StreamProvider` | 36 (el recuento no se repitió; el resto del texto lo cita igual) |
| Lecturas de servicios desde pantallas y diálogos (`ref.read(...ServiceProvider)`) | 10 (eran 15 antes de la Fase 1) |
| Archivos de más de 500 líneas (sin generados) | 6: `attendance_map_screen.dart` (886), `inventory_dialogs.dart` (876), `attendance_admin_screen.dart` (644), `firestore_order_repository.dart` (579), `settings_screen.dart` (574), `reports_screen.dart` (572) |
| `mixin` | 0 (decisión razonada en §5.5) |
| Archivos de `lib/` que usan `context.l10n` o `currentL10n` | 114 |
| Persistencia de Firestore | `lib/main.dart:57` fija `Settings(persistenceEnabled: true)` |

Documento técnico de la arquitectura **tal como existe en el código** (revisada el 2026-11-28). Cada afirmación remite a archivos reales; lo que no existe se declara como límite en §5.6.

### 5.1 Patrón: MVVM con Riverpod, por módulo

La aplicación está organizada por módulos (`lib/features/<módulo>/`) y cada módulo sigue las mismas capas. El patrón es **MVVM** con Riverpod como enlace entre capas.

| MVVM | Carpeta del módulo | Qué contiene | Ejemplo real |
|---|---|---|---|
| **Vista** | `screens/`, `widgets/` | Widgets que dibujan, recogen y validan lo escrito; observan estado y envían intenciones | `reservations/widgets/reservation_editor.dart` |
| **ViewModel** | `controllers/` | Providers que exponen el estado a la vista (streams de Firestore, `Notifier`) y *acciones* que coordinan servicios | `reservations/controllers/reservation_actions.dart`, `inventory/controllers/inventory_actions.dart`, `settings/controllers/settings_providers.dart` |
| **Modelo (dominio)** | `models/`, `services/` | Entidades inmutables y reglas de negocio puras | `inventory/services/inventory_service.dart`, `reservations/models/reservation.dart` |
| **Modelo (datos)** | `repositories/` | Interfaz abstracta + implementación Firestore | `inventory/repositories/inventory_repository.dart` + `firestore_inventory_repository.dart` |

Flujo de datos (lectura): `Firestore → Repository.watchX() (Stream) → StreamProvider → ref.watch en la Vista`. La interfaz se actualiza sola cuando cambia Firestore.
Flujo de escritura: `Vista → ViewModel (…Actions / Notifier) → Service (reglas) → Repository (Firestore)`.

Inyección: `lib/main.dart` crea las implementaciones Firestore y las inyecta con `overrideWithValue` sobre los providers `…RepositoryProvider` (19 repositorios). Las pruebas inyectan dobles (`test/support/*_fakes.dart`) sin tocar la app.

#### Estado de la migración a ViewModels
No es uniforme, y se declara tal cual:
- **Con ViewModel de acciones** (la Vista ya no llama al servicio): inventario (compras, recetas, alta y edición de insumos, incl. foto) → `InventoryActions`; reservaciones (crear/editar) → `ReservationActions`; sesión → `AuthController`; preferencias → `PreferencesController`; tipos de cambio → `ExchangeRatesController`; filtro de personal → `StaffQueryNotifier`.
- **Vista que aún llama al servicio** (patrón anterior, funciona y está probado): `attendance_admin_screen`, `kitchen_screen`, `reservations_screen` (tarjeta: confirmar/cancelar/sentar), `restrictions_screen`, `tables_screen` (separar), `users_screen`, `staff_detail_sheet`, `menu_editor`, `item_editor`, y otras llamadas de `inventory_dialogs.dart` (proveedores, costo, movimientos). Migrarlas es trabajo futuro; no se hizo en bloque para no arriesgar regresiones.

### 5.2 Estructura de carpetas

```
lib/
  main.dart            composición: Firebase + inyección de repositorios
  app.dart             MaterialApp.router, temas, localización
  core/                transversal: routing, theme, widgets, error, async, validators, l10n, shell
  features/<módulo>/   models · repositories · services · controllers · screens · widgets
  l10n/                .arb (es/en) y código generado
```
Módulos: admin, attendance, audit, auth, cashier, identity, inventory, kitchen, menu, orders, reports, reservations, roles, settings, staff, tables, users, utensils, waiters.

### 5.3 Principios SOLID — evidencia real

| Principio | Cómo se aplica | Clases y archivos |
|---|---|---|
| **S** Responsabilidad única | Cada capa hace una cosa: la Vista dibuja, el servicio valida reglas, el repositorio persiste | `InventoryService` (reglas) vs `FirestoreInventoryRepository` (persistencia) vs `SupplyDialog` (formulario); `AuthRedirect` (`core/routing/auth_redirect.dart`) es lógica pura sin UI |
| **O** Abierto/cerrado | Se añaden fuentes o implementaciones sin tocar a quien las usa | `ProductSourceClient` (`inventory/barcode/product_lookup.dart`): Open Food Facts y UPCitemdb implementan la misma interfaz y `ProductLookupService` recibe `primary`/`secondary`; `IdentityLookupProvider` (`identity/services/`) con `FactilizaProxyProvider` |
| **L** Sustitución de Liskov | Cualquier implementación sirve donde se pide la interfaz | `FirestoreXRepository` ↔ dobles de `test/support/` bajo la misma `XRepository`; `DeviceLocator` ↔ `GeolocatorDeviceLocator` y simulado en `attendance_location_test.dart` |
| **I** Segregación de interfaces | Interfaces pequeñas por necesidad, no un repositorio global | `attendance_repositories.dart`: `WorkerAttendanceRepository`, `QrGenerationRepository`, `QrScanRepository`, `AttendanceAdminRepository` (4 contratos separados); `UrlOpener`, `DishPhotoPicker`, `ProductPhotoPicker` |
| **D** Inversión de dependencias | Servicios y ViewModels dependen de abstracciones; la implementación se elige en `main.dart` | `InventoryService(InventoryRepository)`, `CashService(CashRepository, OrderRepository)`; providers `…RepositoryProvider` con `overrideWithValue` en `lib/main.dart` |

### 5.4 Patrones de diseño — matriz

Solo se listan los que están en el código.

| Patrón | Dónde | Clases / archivos |
|---|---|---|
| **Repository** | Acceso a datos tras interfaz | 19 `abstract interface class …Repository` en `lib/features/*/repositories/` (p. ej. `MenuRepository` → `FirestoreMenuRepository`) |
| **MVVM / ViewModel** | Ver §5.1 | `InventoryActions`, `ReservationActions`, `AuthController` |
| **Inyección de dependencias** | Providers de Riverpod | `lib/main.dart` (`overrideWithValue`), `*_providers.dart` |
| **Observer** | Streams de Firestore observados por la UI | `StreamProvider` (36) en `controllers/*_providers.dart` |
| **Estado con tipos selladores (State)** | Estados cerrados y exhaustivos | `SessionState` (`auth/models/session_state.dart`), `GuardOutcome` (`core/async/request_guard.dart`), `ScanDecision` (`attendance/services/scan_validator.dart`), `NavNode` (`roles/services/navigation_menu.dart`) |
| **Strategy (por interfaz intercambiable)** | Varias implementaciones de un mismo contrato elegidas en tiempo de ejecución | `ProductSourceClient`, `IdentityLookupProvider`, `DeviceLocator` |
| **Factory (constructores de fábrica)** | Modelos creados desde mapas | 14 `factory …fromMap/fromJson` (p. ej. `rehire_restriction.dart`) |
| **Value Object** | Igualdad por valor, inmutabilidad | 14 modelos con `extends Equatable` |
| **Policy / tabla de reglas** | Permisos por rol y módulo en un solo lugar | `PermissionService` (`roles/services/permission_service.dart`); `StaffPolicy` |
| **Mapper de errores** | Traduce excepciones a mensajes controlados | `ErrorMapper` + `AppFailure` (`core/error/`) |
| **Decorator + caché SQLite** | La carta se sirve desde SQLite si Firestore no responde | `CachedMenuRepository` + `DriftMenuLocalStore` (§5.8) |
| **Cache clave-valor** | Última respuesta disponible sin conexión | `RatesCache`, `LocalPreferencesCache` (`settings/repositories/preferences_repository.dart`) |

No existen en el proyecto (y no se afirman): Singleton propio, Facade formal, BLoC.

### 5.5 POO: pilares → clases reales

| Pilar | Evidencia |
|---|---|
| Abstracción | 28 `abstract interface class` en total, p. ej. `AuthRepository`, `OrderRepository` |
| Encapsulamiento | Modelos inmutables con campos `final` y estado privado (`_ref`, `_form`); la Vista no conoce Firestore |
| Herencia | Jerarquías selladas (`SessionState`→`Authenticated`/…, `GuardOutcome`, `ScanDecision`, `NavNode`); `extends Equatable`; `Notifier<T>` |
| Polimorfismo | Un mismo contrato con varias implementaciones: `DeviceLocator`, `ProductSourceClient`, repositorios Firestore/dobles |
| Composición | `ProductLookupService(primary, secondary)`, `CashService(repository, orders)` |

#### Sobre `mixin`
Se evaluó y **no se introdujo ninguno**. El único candidato real es el patrón `_busy`/`_error`/`try…catch ErrorMapper` que repiten unos 16 formularios (`State`), pero cada uno difiere en cuándo cierra, qué muestra y qué refresca; extraerlo exigiría tocar muchos archivos que hoy funcionan. `RequestGuard` (`core/async/request_guard.dart`) es una clase con estado propio y se usa por composición (`EmailRequester`), no encaja como mixin. Queda como mejora opcional, no como requisito.

### 5.6 Límites conocidos (no ocultos)

- Migración a ViewModels parcial (ver §5.1).
- Archivos grandes: `attendance_map_screen.dart` (844 líneas), `inventory_dialogs.dart` (~840), `firestore_order_repository.dart` (583), `attendance_admin_screen.dart` (578), `settings_screen.dart` (572). No se dividieron: están en trabajo sin confirmar de otras tareas y dividirlos ahora provocaría conflictos sin mejorar el comportamiento.
- Gestión de estado: predominan streams; solo 4 `Notifier`.
- La base SQLite (§5.8) solo cubre la carta; no hay pruebas en dispositivo (ver Anexo G).

### 5.7 Documentación generada

`dart doc` genera HTML a partir de los comentarios `///` (`dart doc .` crea `doc/api/`). La salida **no se versiona**; para obtenerla: `dart doc .` en la raíz. Ver el estado de esta ejecución en Anexo C.

### 5.8 Persistencia local: SQLite con Drift (Fase 2, 2026-11-28)

**Firestore sigue siendo la fuente de verdad.** SQLite guarda una copia de lectura de la carta (categorías y platos) para mostrarla sin conexión. Nada se escribe en Firestore desde la copia local (no hay sincronización bidireccional) y no se guardan ni sincronizan pagos, caja, inventario ni otras operaciones sensibles.

#### Tecnología y plataformas
| Plataforma | Motor | Dónde guarda | Estado de la verificación |
|---|---|---|---|
| Android | SQLite nativo (`sqlite3` 3.x, `libsqlite3.so` empaquetada) | Carpeta de documentos de la app (`granja_azul.sqlite`) | El APK debug compila e incluye `libsqlite3.so` (arm64, armv7, x86_64). Verificado en un emulador (ver «Verificación real» abajo). |
| Windows | SQLite nativo (`sqlite3.dll` empaquetada) | Carpeta de documentos de la app | El build debug compila e incluye `sqlite3.dll`; las pruebas automatizadas corren sobre este SQLite (v3.53.4). Verificado ejecutando la herramienta de verificación (ver abajo). |
| Web | SQLite compilado a WebAssembly (`web/sqlite3.wasm` + `web/drift_worker.js`) | IndexedDB u OPFS según el navegador; solo en memoria si el navegador no ofrece ninguno (drift lo avisa por consola) | `flutter build web --release` compila. Verificado en Chrome (ver abajo): persistencia entre sesiones con IndexedDB. |

Paquetes: `drift` y `drift_flutter` (dependencias), `drift_dev` y `build_runner` (desarrollo). `drift_flutter` arrastra de forma transitiva `sqlite3_flutter_libs` y `sqlcipher_flutter_libs`, ambos publicados como «+eol». Revisados: son paquetes vacíos que `drift_flutter` declara solo para impedir que se use la versión antigua `0.5.x` con `sqlite3` 3.x; no aportan código nativo ni aparecen en los registrantes de plugins, y la biblioteca SQLite llega por los *build hooks* de `sqlite3` 3.x (`libsqlite3.so` en el APK, `sqlite3.dll` en Windows). **No se pueden quitar sin dejar de usar `drift_flutter`**, que además resuelve la apertura por plataforma; se mantienen y no tienen efecto en la app. Los archivos de `web/` son copias de los binarios oficiales (`drift_worker.js` de la versión `drift-2.35.4` y `sqlite3.wasm` de `sqlite3-3.5.2`); si se actualizan los paquetes hay que volver a descargarlos de la misma versión.

#### Capas (MVVM + Repository)
```
Vista    MenuAsyncView / pantallas de la carta      observa menuCatalogProvider y menuCacheStatusProvider
ViewModel menu_providers.dart                         (sin cambios en la lógica; añade menuCacheStatusProvider)
Modelo    CachedMenuRepository  (Decorator de MenuRepository)
            ├─ remote: FirestoreMenuRepository       fuente de verdad
            └─ local:  MenuLocalStore ← DriftMenuLocalStore ← AppDatabase (SQLite)
```
- `lib/core/local/app_database.dart`: tablas y migraciones. `database_connection.dart`: apertura según plataforma. `app_database.g.dart` está generado (`dart run build_runner build`).
- `lib/features/menu/repositories/menu_local_store.dart`: contrato `MenuLocalStore` y `DriftMenuLocalStore`.
- `lib/features/menu/repositories/cached_menu_repository.dart`: decorador (patrón Decorator, ahora presente en el proyecto). Se inyecta en `lib/main.dart`; el resto de la app sigue dependiendo de `MenuRepository`, sin cambios. Los modelos `Dish` y `MenuCategory` se reutilizan; las filas de Drift solo existen dentro de `DriftMenuLocalStore`.
- `lib/features/menu/models/menu_cache_status.dart`: `MenuCacheStatus` (`live`/`cache`/`unknown`, momento de sincronización, `stale`).

#### Esquema (versión 1)
| Tabla | Columnas | Restricciones |
|---|---|---|
| `cached_categories` | `id` (PK), `name`, `active` | PK `id` |
| `cached_dishes` | `id` (PK), `name`, `description`, `category_id`, `price` (real), `image_url`, `available` | PK `id`; FK `category_id → cached_categories.id` con `ON DELETE CASCADE`; índice `idx_cached_dishes_category` |
| `sync_states` | `scope` (PK), `synced_at_ms`, `item_count` | PK `scope` (hoy solo `menu`) |

Las claves foráneas se activan en cada conexión (`PRAGMA foreign_keys = ON` en `beforeOpen`). No se guardan las fotos de los platos (viven en Firestore como bytes; `imageUrl` sí se guarda).

#### Migraciones
`schemaVersion` sube de uno en uno; cada versión nueva añade un paso en `AppDatabase.steps` (`Map<int, MigrationStep>`). `onUpgrade` ejecuta en orden los pasos entre la versión guardada y la actual; si falta un paso lanza un error y la versión no cambia. Hoy solo existe la versión 1, así que `steps` está vacío: el mecanismo está probado con pasos de prueba (v1→v2 con `ALTER TABLE`, saltos de varias versiones, paso ausente), pero **no hay todavía ninguna migración real**.

#### Sincronización y reglas
1. Una única suscripción a Firestore (categorías + platos combinados) se comparte entre `watchCategories` y `watchDishes`.
2. Cada envío se guarda en una transacción (`replace`): se retira lo que Firestore ya no entrega, se actualiza por `id` (sin duplicados) y se anota el momento de sincronización. Una repetición del mismo envío no cambia el número de filas.
3. Al suscribirse se emite de inmediato la última copia guardada (estado `cache`); cuando Firestore responde pasa a `live`. Si Firestore falla y hay copia, se sigue sirviendo la copia; si no hay copia, el error llega a la pantalla como antes.
4. **Datos antiguos y reloj (corregido en el cierre de la Fase 2):** ya no se descarta ningún envío por comparar fechas. La carta de Firestore no tiene marca de tiempo propia (las reglas solo admiten 6 campos en `carta` y 2 en `categorias`) y los metadatos de la instantánea no la incluyen, por lo que cualquier comparación se haría con el reloj del dispositivo, que puede retroceder y hacer que se rechacen datos válidos. En su lugar: (a) los envíos se procesan en serie, en el orden en que Firestore los entrega, y cada uno reemplaza al anterior; (b) Firestore entrega siempre su estado más reciente conocido; (c) si dos pestañas web comparten la base, el último en escribir gana y la siguiente instantánea lo corrige. `syncedAt` solo se usa para mostrar la fecha y calcular la antigüedad. **Riesgo residual:** una pestaña con datos algo atrasados podría escribir un momento después que otra con datos nuevos, hasta su siguiente instantánea; no hay forma segura de evitarlo sin una marca de tiempo del servidor en los documentos.
5. **Listas vacías:** si categorías o platos llegan vacíos y la copia tiene datos de esa lista, el envío se ignora entero. La carta no admite borrados (`delete: false` en `firestore.rules`), así que una lista vacía solo puede ser una lectura sin datos. Las dos instantáneas llegan por separado: vaciar solo las categorías habría borrado los platos en cascada (error encontrado en la verificación real en Windows y corregido; ver Anexo C).
6. **Desactualizada:** copia con más de 24 h (`staleAfter`) → `stale = true` y la pantalla lo avisa.
7. **Platos sin categoría en el envío (causa y tratamiento):** la clave foránea impide guardar un plato cuyo `category_id` no esté en `cached_categories`. Ocurre cuando la instantánea de platos llega antes que la de categorías (p. ej. un plato nuevo en una categoría nueva); no es un dato corrupto. No se crean categorías ficticias: el plato no se guarda y, si ya había una copia suya, se conserva la anterior; cuando llega la instantánea de categorías se emite un envío consistente y el plato se guarda (probado). Si en Firestore existiera un plato con una categoría inexistente de forma permanente, nunca se guardaría en SQLite (aunque la pantalla lo seguiría mostrando en línea); las reglas no permiten borrar categorías, por lo que no debería ocurrir.
8. Un fallo de SQLite (lectura, escritura, migración) nunca rompe la carta: se registra y la app sigue con Firestore.

#### Persistencia propia de Firestore
`main.dart` activa `Settings(persistenceEnabled: true)` de forma explícita en Android y Windows. En web se deja el valor por defecto (sin persistencia) para evitar conflictos entre pestañas; allí la copia offline es SQLite WASM. **No se verificó** el comportamiento sin conexión de la persistencia del propio SDK de Firestore (requiere el proyecto Firebase real).

#### Verificación real en plataformas (cierre de la Fase 2, 2026-11-28)
Herramienta: `tool/sqlite_probe.dart` (`flutter run -t tool/sqlite_probe.dart -d <dispositivo>`). Abre la base SQLite **real** de cada plataforma y ejecuta `CachedMenuRepository` + `DriftMenuLocalStore` con un origen que **simula** a Firestore (no usa Firebase). Se ejecuta dos veces seguidas sin borrar datos: la segunda debe encontrar la copia de la primera.

| Plataforma (entorno real usado) | Corrida 1 | Corrida 2 (reapertura) | Notas |
|---|---|---|---|
| Windows 10/11, app en modo debug | 11 de 11 tras la corrección (la primera ejecución falló 2 comprobaciones: ver abajo) | PASS 11/11; encontró la copia anterior (2 categorías, 3 platos) y la sirvió «sin conexión» | SQLite 3.53.4 nativo |
| Android 15 (API 35), **emulador** Pixel 6 x86_64, debug | PASS 10/10 | PASS 11/11; encontró la copia anterior | SQLite 3.53.4; no es un dispositivo físico |
| Web, **Chrome 158 headless**, build release servida por HTTP local | PASS 10/10 | PASS 11/11; encontró la copia anterior | Drift eligió `sharedIndexedDb` (sin OPFS porque la página no tiene los encabezados COOP/COEP); la base persistió entre sesiones del navegador |

Comprobaciones por corrida: claves foráneas activas; sin conexión sin copia no inventa datos; sin conexión con copia la sirve y avisa; guarda categorías y platos; estado «en vivo» al llegar datos; repeticiones sin duplicados; lista vacía conserva la copia; plato sin categoría no se guarda y lo demás se conserva; SQLite rechaza un plato con categoría inexistente; con SQLite roto la carta sigue llegando.

**Error real encontrado y corregido gracias a esta verificación:** en Windows fallaron «un envío vacío conserva la copia» y, en cadena, «plato sin categoría…». Causa: las instantáneas de categorías y platos llegan por separado; categorías vacías con platos anteriores no era un «envío vacío» para la guarda, se guardaba y borraba en cascada todos los platos. Las pruebas unitarias no lo detectaron porque emitían ambas listas vacías cuando aún no había una instantánea previa. Corrección: se ignora el envío si cualquiera de las dos listas llega vacía teniendo la copia datos de esa lista; prueba de regresión añadida.

**Límites de esta verificación:** el origen de datos es simulado; no se probó contra Firestore ni la persistencia del SDK; Android fue emulador (no dispositivo físico); en web se usó Chrome headless con un perfil persistente, no navegadores de usuario (Firefox, Safari, Edge) ni modo privado; no se probó modo avión real ni la pantalla de la carta con el aviso (solo pruebas de widget).

### 5.9 Internacionalización (Fase 3, 2026-11-29)

Dos vías según haya o no `BuildContext`:

- **Widgets:** `context.l10n.clave` (`AppLocalizations`, generado por `gen-l10n` desde
  `lib/l10n/app_es.arb`/`app_en.arb`).
- **Sin contexto** (validadores, `ErrorMapper`, servicios, repositorios, `label` de enumerados,
  `LimaTime`): `currentL10n` de `lib/core/l10n/current_l10n.dart`. Es estado global mutable: solo
  lo fija `GranjaAzulApp` (en el `builder` del `MaterialApp`) al montar y al cambiar de idioma.
  Es un compromiso consciente para no cambiar las firmas de decenas de servicios; vale español
  antes de montar la app y en pruebas unitarias.

Los valores guardados (nombres de enum, claves de fecha `dateKey`, colecciones y campos de
Firestore, rutas, permisos) no se traducen. Calidad: `test/core/i18n_resources_test.dart` valida
la paridad de claves y marcadores entre idiomas y que el código no use claves inexistentes.

Cierre de la Fase 3: los importes pasan por `MoneyFormatter.number` (`NumberFormat` con la
combinación idioma_país de `_numberLocale` en `app.dart`; Perú usa los separadores de EE. UU.), y
los plurales son ICU en los ARB (1 001 claves por idioma). Los mensajes ya generados no se
retraducen al cambiar de idioma.

Segundo cierre: `soles()` y `Qty.format` (sin contexto) leen `currentNumberLocale`, el segundo
estado global de `current_l10n.dart`, fijado junto a `currentL10n` en el `builder` de
`GranjaAzulApp`. Mismo compromiso que `currentL10n`; los ARB tienen 1 017 claves por idioma.

### 5.10 Accesibilidad (Fase 4)

Los colores siguen saliendo solo de `AppPalette`; `test/a11y/contrast_test.dart` falla si un par
texto/fondo baja de 4,5:1 (o 3:1 en bordes y controles). Los componentes compartidos
(`ui_kit`, `form_kit`, `page_scaffold`, `nav_sidebar`) concentran la semántica; las pantallas no
repiten `Semantics`. `HeaderWithActions` resuelve el título con acciones en celular/escritorio sin
duplicar pantallas. Los tamaños se adaptan al `TextScaler` del sistema (sin límite artificial).

### 5.11 Calidad y automatización (Fase 5)

Niveles de prueba: **unitarias** (validadores, servicios, modelos), **de widget con repositorios en
memoria** (pantallas + servicios + permisos; es lo más parecido a integración que hay en Dart),
**reglas de Firestore con emulador** (`tools/*.rules.test.js`, Node) y **manuales** (dispositivos,
Firebase real). `flutter test --coverage` + `tool/coverage_check.dart` miden líneas de los archivos
cargados; las implementaciones `firestore_*` no se cargan en pruebas de Dart. El CI
(`.github/workflows/ci.yml`) ejecuta análisis, pruebas, umbral y compilación web, y las reglas con
el emulador en un trabajo aparte; no despliega nada.

## 6. Estructura del repositorio

```
granja_azul/
├── lib/
│   ├── main.dart            composición: Firebase + inyección de 19 repositorios
│   ├── app.dart             MaterialApp.router, temas, localización
│   ├── firebase_options.dart (android, web, windows; configuración de cliente, no secreta)
│   ├── core/                config, error, async, format, l10n, local (Drift), routing, shell, theme, time, validators, widgets
│   ├── features/            admin, attendance, audit, auth, cashier, identity, inventory, kitchen, menu,
│   │                        orders, reports, reservations, roles, settings, staff, tables, users, utensils, waiters
│   │                        (cada uno: models · repositories · services · controllers · screens · widgets)
│   └── l10n/                app_es.arb, app_en.arb y código generado (gen-l10n)
├── test/                    a11y/ (2) · core/ (5) · features/ (40) · support/ (fakes)
├── tool/                    coverage_check.dart · sqlite_probe.dart · live_advance_check.dart (herramientas Dart)
├── tools/                   Node: pruebas de reglas (*.rules.test.js), scripts administrativos, identity-proxy/ (Cloudflare Worker),
│                            fixtures/, informes/ y backups/ (salidas de la purga de terminales)
├── android/ windows/ web/   plataformas
├── assets/images/           imágenes de la app
├── docs/                    DOCUMENTACION_TECNICA_COMPLETA.md · MANUAL_DE_USUARIO.md · manual_imagenes/ · referencias/
├── firestore.rules · firestore.indexes.json · firebase.json · firebase.test.json · .firebaserc
├── l10n.yaml · analysis_options.yaml · pubspec.yaml
├── .github/workflows/ci.yml · .vscode/launch.json
└── README.md                entrada breve: requisitos y comandos
```

Rutas principales (`lib/core/routing/app_routes.dart`): públicas `/carta`, `/login`, `/recuperar`, `/verificar-correo`, `/acceso-denegado`, `/cargando`; autenticadas bajo `/app/…` (mesero, cocina, caja, usuarios, mesas, carta, pedidos, reportes, auditoría, configuración y las demás de la matriz de permisos). Cada ruta declara el permiso que exige; `AuthRedirect` (lógica pura) decide por sesión, rol y jornada.

## 7. Firebase: proyecto, autenticación, Firestore y reglas

### 7.1 Proyecto y servicios

- Proyecto `la-granja-azul-app`, plan **Spark**. Se usan **Authentication** (correo y contraseña) y **Firestore**. **No** se usan Storage, Cloud Functions, Hosting, Messaging, Analytics ni App Check (Anexo B, decisión 4; Anexo A).
- `firestore.indexes.json` define un índice compuesto (`asistencias`: `uid` ascendente, `entrada` descendente). El resto de las consultas usa igualdades.
- `firebase.test.json` configura el emulador para `npm run test:rules:menu`; `firebase.json` define emuladores de Auth (9099) y Firestore (8080).
- Reglas **publicadas el 2026-11-28 17:06 UTC** e idénticas al `firestore.rules` local de ese momento (comprobado entonces; Anexo A, «Mesas y pedidos», §12). **No se volvió a comparar** publicado contra local después; cualquier cambio posterior de `firestore.rules` exige otra comparación antes de desplegar.

### 7.2 Autenticación

Correo y contraseña; el acceso exige correo verificado y perfil activo en `usuarios/{uid}`. Las cuentas del personal se crean desde la app con una instancia secundaria de Firebase y contraseña aleatoria; el trabajador define la suya con el correo de restablecimiento. El primer Superadmin se crea fuera de la app con `tools/create_superadmin.js` (ningún cliente puede crear Superadmins). Detalle de activación, WhatsApp y correo en el Anexo C.

### 7.3 Colecciones de Firestore (las definidas en `firestore.rules`)

| Área | Colecciones |
|---|---|
| Personal y acceso | `usuarios` (incluye `preferencias` propias), `documentos`, `correos`, `movimientosPersonal`, `restricciones`, `auditoria`, `configuracion` |
| Asistencia | `horarios`, `qrTokens`, `estadoAsistencia`, `asistencias`, `correcciones` |
| Carta | `categorias`, `carta`, `cartaFotos` |
| Salón | `mesas`, `pedidos` (+ subcolección `detalles`), `reservaciones` |
| Caja | `pagos`, `cajas`, `cajaActiva`, `movimientosCaja` |
| Inventario y abastecimiento | `insumos`, `costosInsumos`, `codigosBarras`, `insumoFotos`, `movimientosInventario`, `descuentosInventario`, `excepcionesInventario`, `recetas`, `proveedores`, `compras` |
| Utensilios | `utensilios`, `costosUtensilios`, `directorioMeseros`, `asignacionesUtensilios`, `movimientosUtensilios` |

La última regla `{document=**}` deniega todo lo demás. Los nombres de ruta de Dart están en `lib/core/config/` (`FirestorePaths`). Las colecciones del sistema antiguo de terminales (`terminales`, `terminalClaves`, `terminalPruebas`) se retiraron y purgaron el 2026-11-27 (Anexo F).

### 7.4 Reglas: principios y límites

- **Doble aplicación de permisos:** `PermissionService` (matriz rol → módulo → acciones `read/create/update/delete/special`) en la app y las mismas celdas en `firestore.rules`. `tools/fixtures/permission_matrix.json` se genera desde Dart (`UPDATE_PERMISSION_MATRIX=1 flutter test test/features/permission_service_test.dart`) y `tools/permissions.rules.test.js` ejecuta cada celda contra las reglas reales.
- **Jornada:** `onShift()` exige `estadoAsistencia/{uid}.abierta == true` para Mesero, Cocina y Cajero; Superadmin y Admin están exentos.
- **Sin Cloud Functions:** la lógica va en el cliente, reglas y transacciones. Las reglas **no pueden** recorrer recetas ni consultar otras reservas; validan coherencia, no que la cantidad coincida con la receta (el descuento de inventario es auditoría, no un control preventivo).
- **Límites de Firestore a vigilar:** 1000 expresiones por evaluación de regla (el margen es estrecho en `pedidos`: toda condición nueva debe probarse con la suite de reglas) y 10 accesos a documentos por operación / 20 por lote o transacción, que **el emulador no aplica**. Por eso son provisionales los máximos de 8 insumos por pedido y 5 líneas por compra (Anexo F).
- **Baja lógica:** los registros históricos (asistencia, auditoría, pagos, pedidos) no se borran; `allow delete: if false` en las colecciones de historial.
- **Fotos:** bytes en Firestore (`cartaFotos`, `insumoFotos`), ≤ 90 KB comprimidas por la app y tope de 100 KB en las reglas (Anexo B, decisión 3).

### 7.5 Despliegue de reglas

Solo con autorización del propietario: `firebase deploy --only firestore:rules` desde la raíz. Antes, ejecutar la suite de reglas (§10) y comparar el ruleset publicado con el archivo local.

## 8. Servicios externos y APIs

| Servicio | Archivo cliente | Uso | Condiciones y estado |
|---|---|---|---|
| Frankfurter v2 (`api.frankfurter.dev/v2/rates?base=PEN&quotes=USD,EUR`) | `settings/services/frankfurter_client.dart` | Tipos de cambio informativos; caché 6 h; último dato si no hay red | Gratuita, sin clave. Comprobada con `curl` el 2026-11-28 según el registro. La v1 no sirve (no incluye PEN). |
| Open Food Facts v3 | `inventory/barcode/product_lookup.dart`, `product_image.dart` | Nombre e imagen del producto por código de barras | 15 lecturas/min por IP (la app limita a 10); User-Agent propio obligatorio; datos ODbL, imágenes CC BY-SA. **Respuestas reales no probadas.** |
| UPCitemdb (plan FREE) | ídem | Respaldo | 100 consultas/día por IP (la app limita a 90/día y 1 cada 10 s). **Respuestas reales no probadas.** |
| Factiliza (DNI y CE) vía Cloudflare Worker `tools/identity-proxy/` | `identity/services/factiliza_proxy_provider.dart` | Completar nombres del trabajador | El token vive como secreto del Worker, no en la app. Solo Admin/Superadmin activos. Worker desplegado; **falta guardar el token y probar una consulta real** (guía en `tools/identity-proxy/README.md`). La app se compila con `--dart-define=IDENTITY_PROXY_URL=…`. |
| Teselas de OpenStreetMap | `attendance/screens/attendance_map_screen.dart` | Mapa de asistencia | Sin clave; política de uso de OSM; sin garantía de disponibilidad. |
| WhatsApp (enlace) | `staff/services/whatsapp_invite.dart` (vía `url_launcher`) | Invitación al personal | El envío lo hace quien usa la app. |

Descripciones, tablas de planes y decisiones de cada servicio: Anexo A.

## 9. Seguridad y privacidad

- **Secretos:** nunca se suben claves de Admin SDK, tokens ni `.env` (`.gitignore` excluye `serviceAccount*.json`, `.env*`, `tools/identity-proxy/.env*`). `google-services.json` y `firebase_options.dart` son configuración de cliente, no secretos; la seguridad real está en las reglas y en la autenticación (Anexo I).
- **Datos personales (Ley N.° 29733 y su reglamento, D.S. 016-2024-JUS):** DNI/CE (consulta vía Worker, solo Admin/Superadmin) y ubicación GPS de asistencia (solo al marcar, sin seguimiento; conservación propuesta de 90 días con depuración manual; **el plazo y quién depura están por definir con el negocio**). Cada trabajador lee solo sus registros; Admin y Superadmin leen todos.
- **Preferencias:** una cuenta solo escribe el campo `preferencias` de su propio documento.
- **Límites declarados:** el servidor no puede saber si el GPS del teléfono está falsificado (se detecta la marca de ubicación simulada de Android); sin rate limiting ni App Check (límites de Spark); el contador del Worker es de mejor esfuerzo.
- **Sin revisión formal OWASP ni pruebas de penetración.** La evidencia de seguridad es la suite de reglas con el emulador y la prueba de alineación de permisos.

## 10. Pruebas, calidad y CI

### 10.1 Resultados documentados (no se repitieron en la Fase 6 ni en esta reorganización)

| Verificación | Resultado | Fecha y fuente |
|---|---|---|
| `flutter test --coverage` completo | **716 pasan, 0 fallan** | Fase 5, 2026-11-29 (Anexo C) |
| `flutter analyze lib test tool` | 0 errores, 0 advertencias, 4 `info` (`prefer_initializing_formals`) | Fase 5 |
| Cobertura de líneas | **78,5 %** (8 758 / 11 159) de los archivos que las pruebas cargan; 33 archivos (≈3 687 líneas, sobre todo `firestore_*_repository.dart`) no los carga ninguna prueba, así que **no** es la cobertura de todo el código | Fase 5 |
| Reglas de Firestore con emulador | Última suite completa documentada: **668 / 668** (2026-11-28); después solo subconjuntos (379 / 379). No se re-ejecutó desde entonces | Anexo A, «Mesas y pedidos» |
| Accesibilidad | Pruebas de contraste (4,5:1 texto, 3:1 bordes) y de texto ×2 | Fase 4 |
| Compilaciones | Web (release) y Android (debug) 2026-11-19; Windows (debug) 2026-11-27 | Anexo C |
| Verificación real de la caché SQLite | Windows, emulador Android 15 y Chrome headless, con Firestore **simulado** | §5.8 |

### 10.2 Clasificación

- **Pruebas automatizadas aprobadas:** unitarias, de widget con repositorios en memoria (lo más parecido a integración en Dart), reglas con emulador.
- **No existe** `integration_test/`; no hay pruebas Dart contra el emulador ni contra Firebase real.
- **Servicios reales:** login real del Superadmin (Fase 2 histórica), Frankfurter, comprobaciones de solo lectura de Firebase. APIs de códigos de barras y Factiliza, **no**.
- **Visual:** solo Windows (Dashboard en español); la web se compiló pero la captura headless salió en blanco; Android sin verificar; inglés y modo oscuro sin revisar pantalla a pantalla.
- **Física:** 0 de 54 pasos del intento del 2026-11-19; los checklists de fases posteriores no se ejecutaron (Anexo H).
- **CI:** `.github/workflows/ci.yml` (analyze, test con cobertura, umbral 70 %, build web; trabajo aparte para las reglas con emulador). **Nunca se ejecutó en GitHub**; los pasos se probaron localmente. Android no se compila en CI.

### 10.3 Comandos

```powershell
flutter pub get
flutter gen-l10n                       # si se cambian los .arb
dart run build_runner build --delete-conflicting-outputs   # si se cambian las tablas de Drift
flutter analyze lib test tool --no-fatal-infos
flutter test --coverage
dart run tool/coverage_check.dart coverage/lcov.info 70
cd tools; npm ci; npm run test:rules   # reglas con el emulador (requiere Java y firebase-tools)
```

## 11. Compilación, ejecución, herramientas y despliegue

```powershell
flutter run -d windows --dart-define=IDENTITY_PROXY_URL=https://granja-azul-identidad.identity-proxy.workers.dev
flutter build apk --debug
flutter build windows --debug
flutter build web --release
```

- Sin `IDENTITY_PROXY_URL` (o sin `https://`) la consulta de identidad queda desactivada y el registro del trabajador es manual. `.vscode/launch.json` ya trae esas configuraciones.
- **Herramientas Node (`tools/`)**: `create_superadmin.js`, `check_*`, `inventory_terminal_accounts.js`, `purge_terminals_dryrun.js`, `migrate_supply_costs.js`, `verify_live.js`, etc. Los scripts que tocan datos reales exigen credenciales de servicio que **no** están en el repositorio.
- **Herramientas Dart (`tool/`)**: `coverage_check.dart`, `sqlite_probe.dart` (verifica SQLite real con origen simulado), `live_advance_check.dart` (validación de `advanceKitchen` contra un proyecto de pruebas; procedimiento en el Anexo F).
- **Cloudflare Worker de identidad:** `tools/identity-proxy/` (`worker.mjs`, `wrangler.toml`, `worker.test.mjs`, `README.md` con la guía de despliegue y costos).
- **Despliegue:** hoy solo se han desplegado las reglas de Firestore y el Worker. La app no está publicada en tiendas; la distribución prevista es APK directo para Android, instalador Windows y la carta web (Firebase Hosting es una propuesta, no implementada).
- **Convenciones** (Anexo B, decisión 5): repositorio abstracto + implementación Firestore + doble de prueba (`test/support/*_fakes.dart`); rutas nuevas en `AppRoute`; colecciones nuevas en `FirestorePaths`; dinero en centavos.

## 12. Pendientes, riesgos y límites conocidos

> **Actualización 2026-11-29 (Anexo J):** siguen **pendientes** la emisión electrónica de comprobantes (solo se registra la solicitud «pendiente de emisión»), el registro de propinas, el despliegue de las reglas nuevas en Firebase real y todas las comprobaciones físicas (cámara, selección de logotipo, navegadores y móviles reales).

**Validación real (lo más importante):** ninguna prueba física; la transacción de cocina (`advanceKitchen`) y las transacciones de cobro, cancelación, unión y colaboración no tienen prueba propia contra Firestore real; los máximos de 8 insumos por pedido y 5 líneas por compra no se probaron en producción.

**Funcionales:** cierre automático de jornada; configuración del negocio; anulaciones/devoluciones y comprobantes en caja; aviso sonoro y tickets en cocina; exportación de reportes; edición de correo de trabajadores; foto del trabajador en el mapa; consolas compartidas de Caja y Cocina (propuesta no aprobada).

**Técnicos:** migración a ViewModels parcial (10 lecturas de servicios desde la vista); archivos de más de 500 líneas; sin `mixin` (decisión razonada); `dart doc` no genera salida completa (falla en dartdoc); build de release firmado con la clave de debug; copia de la carta en SQLite sin prueba en dispositivo físico ni contra Firestore real; migraciones de Drift sin ninguna migración real (solo el mecanismo, probado con pasos simulados).

**Datos y legal:** plazo de conservación de ubicaciones y responsable de depurar; correo de contacto en el User-Agent de Open Food Facts (`lookupUserAgent`); respaldo de Firestore solo manual en Spark.

**Internacionalización y accesibilidad:** ≈264 literales candidatos sin migrar, algunos mensajes de repositorios y diálogos de personal en español, textos del mapa sin ARB; sin revisión con lector de pantalla; modo oscuro sin revisión visual completa.

**Calidad:** CI sin ejecutar en GitHub; cobertura sin medir en los repositorios Firestore; pruebas de integración con el emulador desde Dart no existen.

**Documentación:** el informe académico (`LRPD`) quedó desfasado respecto a este documento (ver su apartado en el informe de la Fase 6); el Manual de Usuario no refleja pruebas físicas porque no existen.

## 13. Trazabilidad con la rúbrica DAE-FR-19

La rúbrica evalúa **tres evidencias de software** con criterios de 40/30/30 %; no pide informe, cobertura ni CI. Niveles: En inicio 00–10, En proceso 11–13, Logrado 14–16, Destacado 17–20. La columna *Estado* mide el cumplimiento del nivel **Destacado** (2026-11-29); «parcial» no equivale a una nota.

| Criterio | Evidencia en el repositorio | Estado | Brecha |
|---|---|---|---|
| 1.1 POO en Dart (40 %) | §5.5: 29 interfaces abstractas, jerarquías selladas, `Equatable`, composición; `///` extensos | 🟡 | 0 `mixin`; 6 archivos > 500 líneas; sin `dart doc` generado |
| 1.2 Interfaces y navegación (30 %) | go_router con `ShellRoute`, menú por rol, diseño adaptable (13 archivos con `LayoutBuilder`/`Breakpoints`), pruebas de no desborde | 🟡 | Revisión visual solo en Windows; Android y web sin verificar |
| 1.3 Estado (30 %) | Riverpod: 36 `StreamProvider`, `Notifier`s y `*Actions` | ✅ (código y pruebas) | Diagrama de flujo de datos solo textual (§5.1) |
| 2.1 Interfaces, auth y negocio (40 %) | Login con verificación de correo, `Validators`, formularios, reglas | 🟡 | «Libre de errores» exige prueba real: 0 pasos físicos |
| 2.2 Persistencia local y nube (30 %) | Drift (carta), `shared_preferences`, Firestore con persistencia habilitada, transacciones | 🟡 | Sin prueba sin red en dispositivo; escritura sin red no se encola por diseño para pagos, caja e inventario |
| 2.3 API y CRUD (30 %) | CRUD de 9 entidades con baja lógica; 4 clientes HTTP con timeout y errores | 🟡 | Respuestas reales de las APIs de códigos de barras y de Factiliza no probadas |
| 3.1 Arquitectura y estado avanzado (40 %) | MVVM + SOLID + patrones con archivos reales (§5) | 🟡 | 10 lecturas de servicios desde la vista; no hay BLoC (no se afirma) |
| 3.2 Integración de servicios y plugins (30 %) | Firebase, 12 plugins, Worker propio | 🟡 | Rendimiento y seguridad no medidos en real; sin tabla de mediciones |
| 3.3 Calidad, i18n, UX y accesibilidad (30 %) | es/en (1 017 claves), pruebas WCAG, 716 pruebas, CI preparado | 🟡 | ≈264 literales; CI sin ejecutar; liderazgo del equipo sin registro de contribuciones |

Conteo: ✅ 1 · 🟡 8 · ⏳ 0. Para el detalle de planes y evidencias a presentar ver el Anexo G.

## 14. Información no recuperada o no verificada

- **Figuras 1 a 16 del informe académico:** el informe tiene 18 imágenes que esta revisión no pudo inspeccionar; no se sabe si coinciden con el código.
- **Contenido de `MANUAL_DE_USUARIO.docx`:** era una copia más antigua (2026-11-28 12:44) del `.md` (2026-11-28 20:03); se retiró como duplicado. Si contenía algo que el `.md` no tiene, solo existe en el historial de Git.
- **Estado de Firebase real:** no se consultó en esta reorganización (restricción de no operar sobre Firebase). Lo afirmado sobre reglas publicadas proviene del registro del 2026-11-28.
- **Referencias de código a documentos retirados:** `lib/features/inventory/services/inventory_service.dart:13` (`docs/LIMITES_FIRESTORE.md`) y `tool/live_advance_check.dart:7` y `:369` (`docs/VALIDACION_FIREBASE_REAL.md`) son comentarios y mensajes que apuntan a archivos que ya no existen; ahora el contenido está en el Anexo F. No se modificó código fuente por restricción expresa.
- **Cifras históricas** (por ejemplo «142 pruebas», «354 pruebas», «556/556») están en los anexos con su fecha y **no** representan el estado actual.
- **Material del README original (rama `Isra`, árbol de trabajo)** estaba corrupto por doble codificación de caracteres; se recuperó decodificándolo de nuevo (las 568 líneas afectadas quedaron sin caracteres sospechosos). La versión de `HEAD` está íntegra en Git.

---

---

## Anexo A. Registro técnico por funcionalidad (2026-11-27 a 2026-11-28)

> Procedente del README del plan maestro. Documenta, funcionalidad por funcionalidad, qué se hizo, las decisiones, los servicios externos y sus condiciones, las pruebas de ese día y los pendientes. Los cuatro **«No se actualizó `MANUAL_DE_USUARIO`»** que aparecen abajo se refieren al estado de ese día; el manual se actualizó el 2026-11-29 (ver su sección 7.17 y las ampliaciones de 5.4, 7.2, 7.3, 7.7 y 7.13).


### Windows (escritorio) y Firebase — diagnóstico del 2026-11-27

**Problemas encontrados**
1. **Causa del fallo al iniciar en Windows (local, de código):** `lib/firebase_options.dart` no tenía configuración para Windows y `DefaultFirebaseOptions.currentPlatform` lanzaba `UnsupportedError` antes de `runApp`. En Firebase solo hay registradas la app Android (`1:56647616323:android:5dc6069edd9b44dde6d1f6`) y la Web (`1:56647616323:web:81de814f00013928e6d1f6`); Firebase no tiene plataforma «Windows» propia.
2. **Banner «DEBUG»** en la esquina superior derecha: era el `debugShowCheckedModeBanner` de Flutter (activo en modo debug por defecto).
3. **Toolchain y compilación: sin problemas.** `flutter doctor` sin incidencias (Flutter 3.47.7, Visual Studio Community 2026 con C++ y Windows SDK 10.0.26100, escritorio Windows habilitado); la carpeta `windows/` está completa y `flutter build windows --debug` compila (solo avisos del enlazador `LNK4099` por PDB de libcurl, inofensivos). Plugins en Windows: `cloud_firestore`, `firebase_auth`, `firebase_core`, `url_launcher`, `file_selector` (de `image_picker`). `mobile_scanner` **no tiene implementación para Windows**: no impide compilar ni iniciar, pero el escaneo con cámara solo funciona en Android/Web.

**Correcciones (mínimas)**
- `lib/firebase_options.dart`: se añadió `DefaultFirebaseOptions.windows`, que reutiliza la app Web ya registrada (misma `apiKey`, `appId` y proyecto `la-granja-azul-app`). El SDK de escritorio solo necesita esos datos. No se modificó nada en Firebase.
- `lib/app.dart`: `debugShowCheckedModeBanner: false` en `MaterialApp.router`. Los `debugPrint`, logs y herramientas de diagnóstico se conservan; Android y Web no cambian (el banner solo existía en debug).
- No se tocaron reglas, autenticación, roles ni permisos.

**Revisión de Firebase (solo lectura)**
- Apps registradas: Android y Web (`firebase apps:list`).
- La API key web **no rechaza peticiones sin `Referer`** (no está restringida por sitio web) y **Email/Password está habilitado**: un login con un usuario inexistente devolvió `INVALID_LOGIN_CREDENTIALS` (no `OPERATION_NOT_ALLOWED` ni `API_KEY_HTTP_REFERRER_BLOCKED`).
- Firestore con la misma key y sin sesión devuelve `PERMISSION_DENIED`: las reglas protegen correctamente.
- **No verificable desde aquí** (sin `gcloud` ni acceso a la consola): restricciones por API de la key en Google Cloud y dominios autorizados. Los dominios autorizados no afectan a Windows.

**Pruebas**
- Aprobadas: `flutter build windows --debug`; `flutter run -d windows` abre la ventana, inicializa Firebase y muestra el login sin el banner DEBUG (captura de la ventana); `flutter analyze` de `firebase_options.dart`; `flutter test` completo: **354 aprobadas**.
- Pendientes (requieren credenciales reales): iniciar sesión con un usuario real en Windows y leer/escribir en Firestore.

**Intervención manual / decisión del propietario**
- *Opcional:* registrar una app propia «granja_azul (windows)» con `flutterfire configure --platforms=windows` (crea una app Web adicional en Firebase y regenera `firebase_options.dart`). Se dejó sin hacer por tocar la configuración remota; hoy no es necesario. Sería útil solo para separar analíticas/restricciones por plataforma.
- Si algún día se restringe la API key web por referrer, Windows dejaría de conectar (las peticiones nativas no envían `Referer`): en ese caso Windows necesitaría su propia key sin esa restricción.
- Probar el flujo de login/Firestore con un usuario real y confirmar la cámara QR solo en Android.

### Consulta de identidad (DNI y carné de extranjería) y corrección de documentos

Proveedor definitivo: **Factiliza** para DNI y carné de extranjería (ApisTED y
endpoint.pe ya no se usan; se evaluaron y se descartaron). Documentación
revisada el 2026-11-27 en `docs.factiliza.com` y `factiliza.com`.

| Dato | Verificado en la documentación oficial |
|---|---|
| Base | `https://api.factiliza.com/v1` |
| DNI | `GET /dni/info/{dni}` → `data.numero, nombres, apellido_paterno, apellido_materno…` |
| Carné de extranjería | `GET /cee/info/{cee}` → `data.numero, nombres, apellido_paterno, apellido_materno` |
| Autenticación | `Authorization: Bearer <token>`; el token se copia del panel (`app.factiliza.com`) |
| Planes (sin IGV) | Gratuito 100 consultas/mes; Básico 10 000 por S/ 15/mes; Plus 30 000 por S/ 25/mes; Premium 100 000 por S/ 45/mes |
| Contratación extra | La documentación no indica plan ni autorización especial para DNI ni CEE |

Lo que la documentación **no** dice (no se supone): costo en créditos por
consulta, límite por segundo, caducidad del token, códigos 401/404/429 (solo
documenta 200 y 400) ni CORS. Además el ejemplo oficial de CEE parece traer
`nombres` y `apellido_paterno` cruzados; por eso el formulario deja revisar y
corregir los datos antes de guardar. **No se hizo ninguna llamada real a la
API** (no hay token): ambas consultas figuran como disponibles en la
documentación, pero su funcionamiento real queda por comprobar con un token.

**Arquitectura** (`lib/features/identity/`): `IdentityLookupService` valida el
formato y enruta por tipo de documento hacia un `IdentityLookupProvider`
(hoy `FactilizaProxyProvider`). Cambiar de proveedor es registrar otro en
`identity_providers.dart`; los formularios no cambian. Caja podrá usar el mismo
`identityLookupServiceProvider` en su formulario de cliente (aún sin integrar;
no se tocó ventas ni comprobantes).

**Seguridad (Spark, sin Cloud Functions):** el token de Factiliza no está en la
app ni en el repositorio. La app llama a un servidor intermedio propio
(`tools/identity-proxy/`, Cloudflare Workers, plan gratuito: 100 000
peticiones/día según su documentación) que guarda el token como secreto y
verifica la sesión de Firebase. **Solo Admin y Superadmin activos pueden
consultar**: el Worker lee `usuarios/{uid}` en Firestore con el propio token del
usuario (las reglas impiden que alguien cambie su rol), de modo que el rol no
lo declara la app. Sin sesión válida responde 401; sin permiso, 403; si no
puede verificar el permiso, 503 (nunca se asume). Frenos contra abuso: por
usuario 5/minuto y 30/día, y 200/día en total (variables `MAX_PER_MINUTE`,
`MAX_PER_DAY`, `MAX_GLOBAL_PER_DAY`); son contadores en memoria de cada
instancia del Worker, un freno de mejor esfuerzo y no un límite exacto (el tope
real lo fija el plan de Factiliza). La app tampoco repite la consulta de un
documento ya resuelto. Cloud Functions exigiría pasar a Blaze (el
despliegue no es posible en Spark), por lo que no se usó. Estado a 2026-11-28: **Worker
desplegado** en `https://granja-azul-identidad.identity-proxy.workers.dev`
(rechazos 401/404/405/400 comprobados contra Cloudflare real). Falta guardar el
token de Factiliza como secreto (`wrangler secret put FACTILIZA_TOKEN`) y
probar una consulta real. La app debe compilarse con
`--dart-define=IDENTITY_PROXY_URL=<url>`; sin esa URL el formulario avisa que
la consulta no está disponible y se registra a mano. En VS Code basta usar las
configuraciones de `.vscode/launch.json`.

**Formulario de trabajadores:** tipo de documento DNI/CE, botón «Consultar y
completar nombres», mensajes durante la consulta y ante errores; si falla, no
hay respuesta o no encuentra el documento, el registro manual sigue disponible.

**Corrección de documentos de trabajadores existentes:** antes el tipo y el
número estaban bloqueados en el formulario y en `firestore.rules`
(`validStaffEdit` no los admitía y el índice `documentos/{numero}` era
inmodificable). Ahora el admin puede corregirlos: se conserva el `uid` (la
asistencia y demás registros siguen ligados), se valida el formato por tipo,
se rechaza un número ya asignado a otro trabajador (activo o de baja) y en un
mismo lote se actualiza la ficha, se crea el índice nuevo, se libera el
anterior y se audita. El correo sigue sin poder cambiarse. Los datos antiguos
no se modifican automáticamente. **Las reglas modificadas NO están
desplegadas**: hay que publicarlas para que la corrección funcione en
producción.

**Restricciones de recontratación al corregir un documento:** se indexan por
número (`restricciones/{documento}`) y solo el Superadmin las escribe. Si el
documento anterior tiene una restricción (activa o levantada), solo el
Superadmin puede corregirlo y, en el mismo lote, se crea la restricción en el
número nuevo (`migradaDesde`, con la justificación copiada) y la anterior se
conserva como historial marcada con `reemplazadaPor` (autor, estado y
justificación originales intactos; nada se borra). Una restricción trasladada
deja de avisar en el número antiguo y sigue vigente en el nuevo. Un Admin que
intente corregir ese documento recibe un mensaje claro. Si el número nuevo ya
tiene su propia restricción no se traslada ni se pisa (sin duplicados): hay que
resolverlo manualmente. Las reglas lo exigen, no solo la app. Ningún registro
existente se modifica: los campos nuevos no existían (las reglas anteriores no
los permitían) y solo se escriben al corregir un documento.

#### Preparación para producción (2026-11-27)

Guía completa paso a paso (Cloudflare, Wrangler, token de Factiliza, URL,
compilación, tabla de errores, costos y pruebas reales pendientes):
[`tools/identity-proxy/README.md`](../tools/identity-proxy/README.md).

- **Firebase:** el proyecto `la-granja-azul-app` sigue en **Spark**
  (facturación deshabilitada, verificado con la API de Cloud Billing a través
  de la sesión de la CLI, solo lectura).
- **Reglas locales vs. publicadas:** las publicadas son **idénticas al último
  commit**; la diferencia con `firestore.rules` local son exactamente cuatro
  cambios, sin tocar otros módulos: (1) `validStaffEdit` admite
  `tipoDocumento`/`numeroDocumento` con formato válido, índice nuevo libre y
  `restrictionFollows`; (2) nueva función `restrictionFollows`; (3)
  `documentos/{numero}`: `delete` permitido solo a Admin/Superadmin cuando el
  trabajador pasa a otro número en el mismo lote (`update` sigue prohibido);
  (4) `restricciones/{documento}`: campos `migradaDesde`/`reemplazadaPor` y
  conservación del autor original al marcar el reemplazo. **Publicadas el
  2026-11-28** con `firebase deploy --only firestore:rules`.
- **Compilar:** `flutter run -d windows --dart-define=IDENTITY_PROXY_URL=https://granja-azul-identidad.identity-proxy.workers.dev`
  (igual con `flutter build apk|windows`). Sin la variable, o sin `https://`,
  el formulario funciona en modo manual.
- **Pruebas:** las simuladas están hechas (ver guía); las **reales siguen
  pendientes** (DNI, carné de extranjería, rechazo por rol, límites, edición de
  documentos y traslado de restricciones con datos reales).
- **Costos:** Firebase Spark S/ 0; Cloudflare Workers Free $0 (100 000
  peticiones/día, 10 ms de CPU por invocación); Factiliza gratuito S/ 0 (100
  consultas/mes). No se contrata ningún plan. Posible costo adicional solo si se
  supera el plan gratuito de Factiliza (Básico S/ 15/mes sin IGV) o de Cloudflare
  (desde $5/mes).

### Configuración personal (tema, idioma, país y moneda) — 2026-11-28

Disponible para **toda cuenta autenticada** (cualquier rol, con o sin jornada abierta) en
`/app/configuracion` («Configuración» en el menú). Solo toca las preferencias de quien la
usa; no hay ninguna opción administrativa ni de datos del restaurante.

#### Funcionalidades implementadas

- **Apariencia:** claro, oscuro o automático (sigue al dispositivo). Se aplica a toda la app
  (`AppTheme.light` / `AppTheme.dark`, paleta `AppPalette` en `core/theme/app_colors.dart`).
  Mantiene la identidad azul y blanco; el oscuro es azul noche con el mismo azul de marca.
  Los encabezados y el panel lateral siguen en azul marino en ambos modos.
- **Idioma:** español e inglés con `flutter_localizations` + `gen-l10n`
  (`lib/l10n/app_es.arb`, `app_en.arb`; código generado en `lib/l10n/generated/`).
  Los nombres propios y los datos registrados nunca se traducen.
- **País y moneda:** Perú → PEN (S/), Estados Unidos → USD ($), Zona euro → EUR (€).
  Elegir un país propone su moneda, que se puede cambiar a mano.
- **Sugerencia del dispositivo:** al no haber preferencias guardadas se usan el idioma y la
  región del dispositivo (`DeviceDefaults`). Es solo una sugerencia: se puede cambiar cuando
  se quiera y hay un botón «Usar sugerencia» para volver a ella.
- **Persistencia por cuenta:** `usuarios/{uid}.preferencias = {tema, idioma, pais, moneda}`.
  Al iniciar sesión se cargan las de esa cuenta; al cerrarla (o cambiar de cuenta) el estado
  vuelve a lo sugerido por el dispositivo, de modo que nada personal pasa de una cuenta a otra.
  Hay además una copia local por cuenta (`preferencias.<uid>` en `shared_preferences`) para
  arrancar sin esperar a la red y conservar la elección sin conexión.
- **Reglas de Firestore:** cada cuenta activa y con correo verificado solo puede cambiar el
  campo `preferencias` de **su propio** documento, con valores del catálogo; ni un Admin puede
  tocar las de otra cuenta, y no sirve para cambiar rol, estado ni otros campos.
- **Tipos de cambio (Frankfurter):** PEN, USD y EUR, con la fecha de cada tasa y el momento de
  la consulta, botón «Actualizar», caché de 6 h (en memoria y en disco) y último dato
  disponible —marcado como no actualizado— si no hay conexión o el servicio no responde. La
  consulta es independiente de la moneda elegida.
- **Importes:** los valores guardados siguen en soles y **no se convierten ni se modifican**.
  Con USD o EUR, cada importe muestra el valor original y, entre paréntesis, un equivalente
  aproximado e informativo (`S/ 100.00 (≈ $ 28.84)`); sin tasas solo se muestra el original.
  Los campos de captura (precios, costos) siguen en soles.

#### Decisiones a tener en cuenta

- Frankfurter **v1 no sirve**: solo publica las monedas del BCE y no incluye el sol. Se usa la
  **v2** (`https://api.frankfurter.dev/v2/rates?base=PEN&quotes=USD,EUR`), que sí incluye PEN;
  las demás tasas (USD↔PEN, EUR↔PEN, USD↔EUR) se derivan de esa respuesta. Cada moneda trae su
  propia fecha de observación, por eso se muestra por tasa.
- La pantalla «Configuración» se aplica con **Guardar cambios** (no al tocar); mientras tanto
  hay un borrador. Al cambiar de modo claro/oscuro se reconstruye el árbol de widgets para que
  todos tomen la nueva paleta (se cierran los diálogos abiertos; la ruta se conserva).
- `AppColors` ya no es todo `const`: `blue`, `blueDark`, `blueSoft`, `blueMist`, `ink`,
  `inkMuted`, `line`, los estados, `surface` y `heading` siguen al modo activo; `navy`,
  `navyDeep`, `white` y `accentYellow` son fijos. Lo que deba adaptarse al modo usa
  `AppColors.surface` y `AppColors.heading` (no `white` ni `navy`).

#### Dependencias incorporadas

| Paquete | Uso | Costo |
|---------|-----|-------|
| `flutter_localizations` (SDK de Flutter) | Textos de Material/Cupertino y delegados de idioma | Gratuito |
| `intl` ^0.20.3 | Formato de fechas por idioma | Gratuito |

`http` y `shared_preferences` ya estaban en el proyecto. No se añadió ninguna dependencia
comercial, clave privada ni SDK de pago.

#### Servicios externos y condiciones gratuitas

| Servicio | Uso | Verificación |
|----------|-----|--------------|
| Frankfurter API (`api.frankfurter.dev`, v2) | Tipos de cambio informativos | Su sitio (frankfurter.dev) la describe como API gratuita y de código abierto que no necesita API key. Se comprobó con `curl` (2026-11-28) que `/v2/rates?base=PEN&quotes=USD,EUR` responde 200 sin clave, cuenta ni tarjeta. No se encontró un límite de peticiones publicado; las respuestas llevan `cache-control` de ~11 h y la app consulta como máximo cada 6 h (más el botón «Actualizar»). No se leyeron la licencia ni los términos completos. |

Firebase se mantiene en el plan **Spark**: no se activó Blaze, no hay Cloud Functions ni
servicios con cargo por consumo, y no hay claves privadas en el código de Flutter. Si Frankfurter
dejara de ser gratuito o cambiara sus condiciones, las tasas son solo informativas: la app sigue
funcionando y mostraría el último dato guardado.

#### Configuración necesaria

1. `flutter pub get` y, si se cambian los `.arb`, `flutter gen-l10n` (regenera `lib/l10n/generated/`).
2. **Desplegar `firestore.rules`** (no se desplegó). Hasta entonces las preferencias se aplican
   y guardan en el dispositivo, pero no se sincronizan y la pantalla avisa «no se pudieron
   sincronizar».
3. No hay claves ni variables de entorno nuevas.

#### Pruebas ejecutadas (2026-11-28) y resultados reales

- `flutter test test/features/settings_test.dart`: **42 pruebas, todas pasan**. Cubren:
  sugerencia por región (PE, US, zona euro, sin región, idioma desconocido); modelo; cliente
  Frankfurter (URL v2 sin clave, fechas por moneda, cruces USD↔EUR, errores de red/HTTP/JSON/
  datos vacíos o inválidos); caché (sin repetir consulta dentro de 6 h, sin conexión con dato
  guardado → último dato marcado y su fecha, sin conexión y sin dato → sin excepción,
  reintento); presentación de importes en PEN/USD/EUR y sin tasas; independencia entre cuentas
  (cierre de sesión, cambio directo de cuenta, copia local por cuenta, fallo de sincronización,
  cambio remoto en vivo); acceso a Configuración de los 5 roles con y sin jornada; la app con
  los tres modos de apariencia, inglés, país→moneda, selección manual, «Usar sugerencia»,
  descartar, guardar deshabilitado sin cambios, tasas con fecha, sin conexión; y sin desbordes
  en celular (390), tablet (800) y escritorio (1400), en claro y oscuro.
- `flutter test` completo: **429 pruebas, todas pasan** (387 previas + 42 nuevas). Las 4 pruebas
  previas que montan `GranjaAzulApp` ahora fijan `deviceLocaleProvider` en `es_PE` para seguir
  esperando español (el dispositivo de pruebas es `en_US`).
- Reglas de Firestore (`tools`, emulador con `firestore,auth`, igual que `npm run test:rules`):
  **594 pruebas, todas pasan**, incluidas 7 nuevas de preferencias (propias sí; de otra cuenta,
  incluso admin/superadmin, no; valores/claves fuera del catálogo no; no sirve para rol/estado;
  exige correo verificado y perfil activo).
- `flutter analyze`: 0 errores y 0 advertencias; quedan 10 avisos
  `curly_braces_in_flow_control_structures` de código que ya existía.

#### Limitaciones pendientes

- **Traducción casi completa (cierre de la Fase 3, 2026-11-29).** Pantallas, diálogos, formularios,
  validadores, mensajes de servicios y repositorios (incluidos `product_lookup`,
  `consumption_planner`, `email_requester`, `whatsapp_invite`, `staff_validator` y
  `frankfurter_client`), enumerados, fechas, importes (`soles()` y `Qty.format` siguen el país
  activo: «1,234.56» o «1.234,56»; solo presentación) y plurales ICU. ARB con **1 017 claves** en
  es y en en. Inventario heurístico (`inv.pl`, no es un porcentaje exacto de cobertura):
  **1 432 → 264 literales candidatos**, en su mayoría fragmentos de frases ya migradas,
  identificadores, rutas, textos técnicos y datos dinámicos de Firestore. Quedan algunos mensajes
  de repositorios de Firestore y diálogos de `staff` en español. Los mensajes de error ya generados
  conservan el idioma de creación, y el mensaje de bienvenida de WhatsApp se redacta en el idioma
  del administrador que lo envía. **Validación visual limitada:** solo Windows (release) se
  ejecutó y se vio en español (Dashboard); Web se compiló pero la captura headless salió en
  blanco; Android no se pudo (sin emulador/dispositivo). Ver Anexo C.
- **Modo oscuro sin revisión visual.** Se verificó por pruebas (paleta, `ThemeMode`, sin
  desbordes) y revisando los colores fijos del código, pero no se ejecutó la app en un
  dispositivo para mirar cada pantalla; puede haber colores fijos sueltos por pulir. El QR de
  asistencia se mantiene blanco a propósito para que siga siendo legible.
- **Importes:** el equivalente aproximado se añade al texto del importe y puede alargarlo en
  celdas muy angostas. Los reportes, caja, inventario y utensilios usan este formato; la carta
  pública y los campos de captura siguen mostrando soles.
- Antes de iniciar sesión (login, carta pública) se usa lo sugerido por el dispositivo, no la
  última elección de una cuenta.
- No se actualizó `docs/MANUAL_DE_USUARIO.md`.

### Validación GPS de asistencia y Mapa de asistencia — 2026-11-28

#### Qué hace

- **Al escanear el QR** (solo ahí, en primer plano) la app pide la ubicación con `geolocator`,
  captura latitud, longitud, precisión y hora del dispositivo, calcula la distancia al
  restaurante y la guarda **en el mismo lote** que la entrada o la salida
  (`asistencias/{id}.ubicacionEntrada` / `ubicacionSalida`).
- Estados: **dentro del radio**, **fuera del radio** y **precisión insuficiente**. Una ubicación
  con precisión peor que 50 m, simulada (`Position.isMocked`) o solo aproximada nunca se acepta
  como válida: se informa al trabajador y puede **reintentar** (sin volver a escanear, mientras
  el QR siga vigente) o **registrar como pendiente de revisión**, que queda con estado
  «precisión insuficiente».
- Si el GPS está apagado, el permiso está denegado (o bloqueado), el tiempo se agota o no hay
  conexión, **no se registra nada** y la jornada no cambia; se ofrece reintentar y abrir los
  ajustes. Si la sesión se cierra durante el proceso no se escribe nada.
- **Mapa de asistencia** (Superadmin y Admin, permiso `manageAttendance`, ruta
  `/app/mapa-asistencia`): mapa OpenStreetMap con el marcador del restaurante, el círculo del
  radio, un marcador por trabajador con jornada abierta y ubicación de entrada (verde = dentro,
  rojo = fuera, amarillo = precisión insuficiente), panel lateral con pestañas **Activos**,
  **Historial** (filtros: fecha, trabajador, entrada/salida, estado) y **Ubicación**
  (latitud, longitud y radio oficiales, con auditoría). Al elegir un elemento se centra el mapa
  y aparece una tarjeta (nombre, hora, distancia, precisión, estado). El mapa rotula «Última
  ubicación registrada, no es tiempo real»: no hay rastreo ni actualización. El trabajador sale
  del mapa de activos al confirmar su salida; ambas ubicaciones siguen en el historial. No hay
  fotos de perfil en el modelo de personal, por lo que la tarjeta muestra la inicial.
- **Las coordenadas del restaurante no están en el código**: un Admin las configura en la
  pestaña «Ubicación» (`configuracion/asistencia`). Mientras no estén configuradas la asistencia
  se registra sin ubicación y el mapa lo indica. Radio inicial: 100 m (20–2000 m).

#### Arquitectura

| Pieza | Archivo |
|---|---|
| Modelos (config, ubicación, estados, conservación) | `lib/features/attendance/models/location_models.dart` |
| Distancia y evaluación (puro, probado) | `lib/features/attendance/services/geo.dart` |
| GPS (interfaz + `geolocator`) | `lib/features/attendance/services/device_locator.dart` |
| Flujo del escaneo | `services/attendance_services.dart`, `screens/qr_scan_screen.dart` |
| Puntos y filtros del mapa (puro) | `services/map_points.dart` |
| Pantalla del mapa | `screens/attendance_map_screen.dart` |
| Reglas y pruebas | `firestore.rules`, `tools/ubicacion.rules.test.js` |

#### Confianza sin Cloud Functions

La distancia usa la aproximación equirectangular (difiere de Haversine < 0,5 % a esta escala).
Las reglas de Firestore **recalculan** la distancia y el estado con la misma fórmula (el coseno
de la latitud se guarda junto a la configuración y las reglas lo verifican con una serie de
Taylor) y rechazan el lote si lo declarado no coincide, si el radio no es el oficial o si falta
la ubicación cuando el restaurante la tiene configurada. Así un cliente modificado no puede
declararse «dentro» estando fuera. **Límite honesto:** el servidor no puede saber si el GPS del
teléfono está falsificado; se detecta la marca de ubicación simulada de Android, pero un
dispositivo con root puede ocultarla. Por eso los estados «fuera» y «precisión insuficiente»
quedan visibles para revisión del Admin y no bloquean el trabajo.

#### Privacidad y conservación

- La ubicación se toma solo al registrar entrada o salida; no hay seguimiento continuo ni
  permiso de segundo plano (solo `ACCESS_FINE/COARSE_LOCATION`). La pantalla de escaneo informa
  la finalidad.
- Cada trabajador lee solo sus registros; Admin y Superadmin leen todos (reglas, no solo UI).
  Nadie modifica una ubicación ya guardada.
- Se guardan lat, lon, precisión, distancia, estado, radio, hora del dispositivo y dos
  indicadores (simulada, aproximada). Nada más.
- **Conservación: 90 días** (`LocationRetention.days`). Sin Cloud Functions la depuración es una
  acción manual del Admin (pestaña «Ubicación» → «Depurar ubicaciones antiguas»): borra solo las
  coordenadas de marcaciones de más de 90 días y conserva el registro de asistencia. Las reglas
  solo permiten esa operación, y solo sobre registros con esa antigüedad. **Pendiente de
  definir con el negocio/asesoría legal**: el plazo (90 días es una propuesta) y quién ejecuta
  la depuración periódicamente.

#### Dependencias y servicios gratuitos

- `geolocator` ^14.1.2, `flutter_map` ^8.3.2, `latlong2` ^0.10.1 (licencias de código abierto,
  sin claves ni cuenta).
- Tiles de `tile.openstreetmap.org`, bajo su [política de uso](https://operations.osmfoundation.org/policies/tiles/):
  uso interactivo (solo los tiles visibles, sin precarga ni «descargar para uso sin conexión»),
  atribución «© OpenStreetMap» visible, User-Agent propio (`pe.rgkingenieros.granja_azul`) y
  caché de `flutter_map` respetando las cabeceras del servidor. El servicio es de voluntarios,
  **sin garantía de disponibilidad** y puede bloquear el acceso sin aviso; para uso intensivo o
  comercial habría que cambiar `osmTileUrl` por un proveedor propio/alterno (las coordenadas y
  reglas no cambian). Sin API keys, tarjeta ni cargos. Firestore sigue en Spark (sin Blaze ni
  Cloud Functions).

#### Configuración y permisos

- Android: `ACCESS_FINE_LOCATION` y `ACCESS_COARSE_LOCATION` en `AndroidManifest.xml`.
- **iOS no está configurado en este proyecto**; si se añade, hace falta
  `NSLocationWhenInUseUsageDescription` en `Info.plist`.
- Un Admin debe fijar la latitud/longitud del restaurante antes de que se valide la asistencia.
- **Desplegar `firestore.rules`** (no se desplegó nada en esta tarea): sin las reglas nuevas
  Firestore rechazaría el campo `ubicacionEntrada`.

#### Pruebas (2026-11-28)

- Automáticas: ver el informe de resultados reales al final de esta tarea; archivos
  `test/features/attendance_location_test.dart` (distancia, estados, configuración, flujo de
  escaneo con GPS simulado, puntos/filtros, acceso, pantalla del mapa) y
  `tools/ubicacion.rules.test.js` (emulador: configuración, ubicación recalculada, falsificación,
  privacidad, depuración).
- **No se probaron (requieren comprobación física):** GPS real, diálogos de permisos de Android,
  ubicación aproximada real, carga de tiles OSM en un dispositivo, comportamiento sin
  conexión, ubicación simulada real y rendimiento del mapa en celular.

#### Pendientes

- Comprobación física en dispositivo (arriba) y configuración de la ubicación real del restaurante.
- Definir el plazo de conservación y quién depura.
- Foto del trabajador en la tarjeta (no existe en el modelo de personal).
- Sin actualizar `docs/MANUAL_DE_USUARIO.md`; textos del mapa en español (sin ARB, salvo el nombre del menú).

### Registro de insumos por código de barras — 2026-11-28

#### Qué hace

- El formulario **Nuevo insumo** ofrece **Escanear código de barras** y, debajo, el formulario
  manual de siempre (que sigue siendo suficiente para productos sin código o que ninguna base
  conoce). La lógica de stock, movimientos, costos y compras no se tocó.
- **Lectura:** `mobile_scanner` (ya usado en la asistencia; en Android usa ML Kit de Google,
  gratuito) con EAN-13, EAN-8, UPC-A y UPC-E. La lectura es local: **funciona sin Internet**.
  También se puede **escribir el código** (se valida longitud y dígito verificador). Tras aceptar
  un código se ignoran las lecturas siguientes; se puede cancelar y volver a escanear. En Windows
  no hay cámara compatible: se usa la entrada manual.
- **Canonización:** se guarda GTIN-13 (un UPC-A de 12 dígitos es el mismo código que su EAN-13 con
  un 0 delante; un UPC-E se expande) o EAN-8.
- **Consulta (solo nombre e imagen):** primero Open Food Facts; si no devuelve un producto con
  nombre, UPCitemdb. No se toman precios, cantidades, unidades, categorías, marcas, proveedores
  ni información nutricional. El resultado se muestra en el formulario con su procedencia, el
  nombre es editable y la imagen se puede cambiar (cámara o galería) o quitar. **Nada se guarda
  hasta pulsar Guardar.**
- **Imagen:** se descarga una sola vez, se comprueba que sea accesible (HTTPS, `image/*`, ≤ 5 MB,
  legible) y se reduce a un JPEG ≤ 100 KB con el compresor de la carta; se guarda como bytes en
  Firestore (`insumoFotos/{id}`), igual que `cartaFotos`: **no usa Firebase Storage ni depende de
  enlaces externos**. Si la imagen no existe o no está accesible se avisa y se puede registrar sin
  foto. En un insumo existente (Editar) también se puede cambiar o quitar la foto.
- **Duplicados:** un código solo puede tener un insumo. Se detecta en la lista local (sin
  conexión) y en `codigosBarras/{código}`; se muestra el insumo registrado con un botón
  **Abrir**, y no se consultan las APIs ni se permite guardar. Es **atómico y verificado por las
  reglas**: el documento `codigosBarras/{código}` solo se puede crear una vez y en el mismo lote
  que el insumo, así que dos dispositivos no pueden registrar el mismo código. El código no se
  edita después.
- **Procedencia:** el insumo guarda `origenNombre` (`openfoodfacts`, `upcitemdb` o `manual` si
  se editó el nombre) y `origenImagen` (`openfoodfacts`, `upcitemdb`, `camara`, `galeria`).
- **Errores:** código inválido (no se acepta), producto no encontrado, imagen ausente o rota,
  sin conexión y límite de consultas alcanzado se explican y siempre se puede continuar
  manualmente.

#### Servicios gratuitos y sus condiciones (verificadas el 2026-11-28)

| Servicio | Uso | Límites y condiciones |
|---|---|---|
| **Open Food Facts** (`world.openfoodfacts.org/api/v3/product/{código}`) | Primera consulta | Sin clave. **15 lecturas por minuto por IP** (la app se limita a 10/min). Exige un **User-Agent propio** `Nombre/versión (contacto)`: la app envía `GranjaAzul/1.0 (pe.rgkingenieros.granja_azul)`; **conviene cambiar `lookupUserAgent` por un correo de contacto del negocio**. Datos bajo ODbL; **imágenes CC BY-SA** (la pantalla indica la procedencia; si las imágenes se redistribuyen hay que atribuir y compartir igual). Sin garantía de exactitud ni disponibilidad. |
| **UPCitemdb** (`api.upcitemdb.com/prod/trial/lookup`) | Respaldo | Plan FREE sin registro: **100 consultas combinadas por día** y por IP, con tope de ráfaga; la app se limita a 90/día y 1 cada 10 s, y respeta 429 / `EXCEED_LIMIT`. Servicio «tal cual», sin garantías. Los contadores locales viven en memoria (se reinician al cerrar la app): el límite real lo aplica el servidor. |

Si se alcanza un límite, **no se intenta evadir**: se avisa y se continúa en manual. Sin tarjeta, sin
claves, sin Blaze ni Cloud Functions. El resto de la identidad visual y los permisos (quien
gestiona insumos: Cocina, Admin, Superadmin) no cambian.

#### Dependencias

Sin dependencias nuevas: `mobile_scanner`, `image_picker`, `image` y `http` ya estaban en el
proyecto.

#### Archivos

`lib/features/inventory/barcode/` (`barcode_code.dart`, `product_lookup.dart`, `product_image.dart`,
`barcode_scan_page.dart`), `widgets/supply_dialog.dart`, proveedores en
`inventory_providers.dart`, repositorio de inventario (alta con código/foto, foto del insumo),
`firestore.rules` (`codigosBarras`, `insumoFotos`, campos opcionales del insumo),
`test/features/supply_barcode_test.dart`, `test/features/barcode_scan_page_test.dart`,
`tools/barcode.rules.test.js`.

#### Pruebas y pendientes

Ver el informe de resultados reales de esta tarea. **No probado (requiere dispositivo y red
reales):** lectura con la cámara real, respuestas reales de las dos APIs (las pruebas usan
respuestas simuladas con la forma documentada), carga de imágenes reales, comportamiento del
límite diario de UPCitemdb, la cámara/galería del sistema. **Pendiente:** correo de contacto en el
User-Agent; desplegar `firestore.rules` (no se desplegó nada); los insumos creados antes no tienen
código (no se migran).

### Mesas ocupadas sin pedido real — corrección del 2026-11-28

**Causa.** Abrir un pedido (aunque estuviera vacío) marcaba la mesa como ocupada, y solo se liberaba cancelando un pedido *abierto* o cobrando. Un pedido vacío olvidado, un pedido registrado sin cobrar o una reservación sentada con un fallo a medias dejaban la mesa «OCUPADA» sin pedido real.

**Cambios**
- **Ocupar con el primer plato.** `openOrder` ya no toca la mesa; se ocupa en la misma transacción que registra el primer plato (si otro pedido la tiene, se rechaza). Retirar el último plato la libera.
- **Cancelar pedidos sin cobrar, con motivo.** Se pueden cancelar los pedidos *abiertos* (quien los edita) y los *registrados* aún sin cobrar (solo Admin/Superadmin, botón «Cancelar pedido» en el detalle). Los cobrados no.
- **Liberación segura.** Cancelar libera la mesa **solo si `pedidoActivo` es ese pedido**; jamás libera la de otro pedido activo (en la app y en las reglas).
- **Sentar es atómico.** `ReservationRepository.seatWithOrder` crea el pedido y marca la reservación `cumplida` en una sola transacción; si falla, no queda pedido huérfano y la reservación sigue confirmada. `ReservationService` ya no depende del repositorio de pedidos.
- **Mesa con mesero y estado.** El mosaico de una mesa ocupada muestra «Mesero: … / Pedido: …» (estado del pedido o de cocina) y un botón «Ver pedido». Un mesero solo lee sus pedidos; si el de la mesa es de otro, se indica «Pedido de otro mesero».
- **Reglas (`firestore.rules`).** Se reemplazó `orderLock` por `orderTableOk`/`tableClaim`/`tableRelease`, se añadió `validRegisteredCancel`, y la reservación `cumplida` usa `existsAfter/getAfter` para validar el pedido creado en el mismo lote.

**Pruebas (resultados reales)**
- `flutter test`: 504 pruebas, todas pasan (nuevas en `test/features/table_occupancy_test.dart`; reservaciones adaptadas a la operación atómica).
- Reglas con el emulador (`node --test`, suite completa): 633 pruebas, 633 pasan (tras la revisión final). Nuevas: pedido vacío no ocupa; primer plato ocupa; segundo pedido no puede ocuparla; vaciar libera; cancelar libera solo la propia; cancelar registrado solo Admin con motivo; pagado no se cancela; sentar atómico (4 casos); pedidos antiguos vacíos con mesa ocupada se pueden cancelar o continuar.
- `flutter analyze`: sin errores; quedan avisos previos ajenos a este cambio (imports sin usar en `cashier`, estilo en `inventory_service.dart`).

**Pendiente / a tener en cuenta**
- **Desplegar `firestore.rules`** (no se desplegó nada); sin ello la app nueva no podrá ocupar mesas ni cancelar registrados.
- No se tocaron datos reales: las mesas que ya quedaron ocupadas se liberan desde la app cancelando su pedido (vacío o registrado) con motivo.
- Cancelar un pedido que Cocina ya marcó «Listo» **no repone el stock** ya descontado; ajustarlo con una merma.

#### Revisión final de la corrección (2026-11-28)

| Punto revisado | Resultado |
|---|---|
| Ocupar/liberar mesa | Correcto. Solo se ocupa con el primer plato (`tableClaim`) y solo libera quien la tiene (`orderTableOk`/`tableRelease`); cancelar un pedido que no la tiene no la toca. Probado con intentos de liberar la mesa de otro pedido dentro del mismo lote. |
| Pedidos cobrados | Correcto. Un pedido `pagado` no se cancela (ni por la app ni por reglas); el cobro sigue liberando la mesa solo en el lote con el pago. |
| Cancelar registrados | Solo Admin/Superadmin, con motivo, sin pago existente. **Se encontró y corrigió un fallo** (abajo). |
| Stock | Correcto: ninguna ruta repone stock. El descuento solo se crea en el mismo lote que pasa a «Listo» (exige `estadoCocina == 'listo'`), un pedido cancelado no puede llegar a «Listo», y cancelar no escribe movimientos. Si ya estaba «Listo», el stock queda descontado y se corrige a mano con una merma. |
| Reservaciones | La transacción `seatWithOrder` es atómica (pedido + reservación en un commit; si falla, nada cambia). Ver hallazgo 3. |

**Problema corregido.** Cancelar un pedido *registrado y ya entregado, sin cobrar* era rechazado por el límite de 1000 expresiones de las reglas: la rama de cobro evaluaba `validOrderShape` antes de comprobar `after.estado == 'pagado'`, sumando un recorrido completo que, junto con las otras ramas, superaba el límite. **Corrección aplicada** (`validPaymentUpdate`: comprobar `after.estado == 'pagado'` primero) y prueba nueva en `tools/orders.rules.test.js`. Suite de reglas completa tras el cambio: 633/633. No se repitió `flutter test` (el cambio fue solo en reglas).

**Hallazgos pendientes (recomendaciones, no aplicadas)**
1. **Pedido vacío en mesa desactivada no se puede cancelar.** `validOrderUpdate` exige `mesa.activo == true` incluso al cancelar, y ahora una mesa con pedido vacío (sin `pedidoActivo`) sí puede desactivarse. *Verificado* en el emulador. Recomendación: exigir mesa activa solo al agregar el primer plato, no al cancelar/vaciar; o impedir desactivar mesas con pedidos abiertos.
2. **Una reservación puede enlazarse a un pedido ajeno ya existente.** La rama `cumplida` usa `existsAfter/getAfter`, que también aceptan un pedido preexistente de la misma mesa. *Verificado*: un mesero distinto pudo enlazarlo. Recomendación: exigir `!exists(pedidos/{id})` (que el pedido se cree en ese mismo lote).
3. **Pedidos vacíos duplicados.** Como la mesa sigue «Libre» con un pedido vacío, «Abrir pedido» puede crear varios; solo el primero en agregar un plato ocupa la mesa y los demás quedan vacíos hasta cancelarlos. Incluye el pedido que abre «Sentar» si otro mesero ocupó antes la mesa. Recomendación: en la app, reutilizar el pedido abierto vacío del mismo mesero y mostrar «Ver pedido» también en mesas libres con pedido abierto.
4. **Cancelar un pedido ya entregado y sin cobrar** pierde la venta; queda restringido a Admin con motivo, pero conviene un aviso de confirmación específico en la app.

### Mesas y pedidos: correcciones, pedidos sin mesa, colaboración y unión de mesas — 2026-11-28

Continúa la corrección de «mesas ocupadas sin pedido real» (secciones anteriores). Todo está **solo en el código local**: no se desplegó nada, no se tocaron datos reales y no hay commit.

#### 1. Correcciones pendientes
| Tema | Qué se hizo |
|---|---|
| Mesa desactivada | Un pedido vacío se cancela aunque la mesa esté desactivada. La mesa activa solo se exige al **agregar el primer plato** (`orderTableLinks`, reglas; `_item`, app). Una mesa desactivada tampoco puede ocuparse. |
| Reservaciones | La regla de «sentar» exige `!exists(pedidos/{id})` (el pedido debe **crearse en el mismo lote**) y que `meseroId` sea quien opera. Ya no se puede enlazar un pedido existente, propio ni ajeno. |
| Pedidos vacíos duplicados | `openOrder` reutiliza el pedido vacío abierto **del mismo mesero** en esa mesa (consulta con `mesaId + meseroId + estado`), nunca el de otro. El mosaico de una mesa libre con pedido vacío propio muestra «Ver pedido» en vez de «Abrir pedido». |
| Cancelar entregados | Al cancelar un pedido registrado ya **entregado** aparece una confirmación especial («se perderá el registro de la venta» y «el stock no se repondrá automáticamente»), antes del motivo obligatorio. Sigue siendo solo Admin/Superadmin. |

#### 2. Pedidos sin mesa y «Para llevar»
- Nuevo campo `tipo` en `pedidos`: `mesa` (por defecto, también para los antiguos), `sinMesa`, `paraLlevar`. Los dos últimos guardan `mesaId: ''`.
- **Quién**: Mesero, Cajero, Admin y Superadmin (Cocina no). El Cajero **nunca** abre pedidos de mesa. En la matriz de permisos es la acción `orders.especial` (así el Cajero no entra al panel del Mesero); fixture `tools/fixtures/permission_matrix.json` regenerado.
- **Pantalla Pedidos**: botones «Pedido sin mesa» y «Para llevar» (reutilizan el pedido vacío propio del mismo tipo). Listados, detalle, cocina, caja, ventas y tablero muestran «Para llevar» / «Pedido sin mesa» en lugar de «Mesa N» (`RestaurantOrder.placeLabel`; los pagos sin mesa figuran «Sin mesa»).
- **Flujo**: se llena, se **registra** (pasa a Cocina como cualquier pedido, y consume inventario al llegar a «Listo»), lo **entrega** quien lo creó (también el Cajero) o Admin, y **Caja lo cobra** sin exigir mesa (`pagos.mesaId == ''`).
- **No tocan mesas**: ni abrir, ni agregar platos, ni cancelar, ni cobrar leen o escriben una mesa; las reglas lo garantizan (una mesa solo se ocupa con un pedido cuyo `mesaId` es esa mesa).

#### 3. Colaboración entre meseros
- Cada mesa ocupada muestra **«Colaborar»** a los demás meseros (también se muestra el mesero y el estado del pedido). Se suma al mapa `colaboradores {uid: nombre}` del pedido, con su **registro de auditoría** (`colaborar_pedido`) en el mismo lote. El **responsable (`meseroId`) nunca cambia**; el historial de colaboradores solo crece.
- El colaborador puede **agregar platos** y **editar o retirar solo los suyos**; no puede registrar, cancelar ni retirar platos ajenos. El responsable y el Admin gestionan todo.
- Cada plato guarda `agregadoPor`, `agregadoPorNombre` y `agregadoEn` (hora del servidor); el detalle muestra «Agregado por … · hora» y «Colaboran: …». Las reglas obligan a que el autor sea quien escribe.
- Solo en pedidos de mesa **abiertos**; con el pedido registrado ya no se agregan productos (si alguien toca «Colaborar» se le explica).
- Concurrencia: cada alta de plato es una transacción sobre el pedido (`revision + 1`, plato único por id); dos meseros que agregan a la vez no pisan datos, y reclamar la mesa sigue siendo exclusivo (solo un pedido ocupa la mesa).
- Lectura (ajustada en la revisión final, ver sección 8): un mesero **solo lee** los pedidos que son suyos o en los que ya colabora. Conocer el id de un pedido no da acceso; «Colaborar» es una **escritura** que las reglas validan, no una lectura.

#### 4. Unir y separar mesas
- Botón **«Unir mesas»**: se eligen de 2 a 4 mesas **libres, activas y sin grupo**; la de menor número es la principal. Cada mesa del grupo se ve en azul con «Grupo: 1 + 2 + 3» / «Unida a la mesa 1».
- **Un solo pedido y una sola cuenta**: el pedido vive en la mesa principal (`mesaId`), se abre y se atiende desde cualquiera de las mesas del grupo («Abrir pedido del grupo»), se cobra una sola vez y las mesas unidas figuran ocupadas mientras lo esté la principal (también en el tablero). El detalle muestra «Mesas unidas: 1 + 2 + 3».
- **Pedidos independientes activos**: no se unen automáticamente; la operación se **impide** hasta cobrarlos o cancelarlos (así no se pierde ningún producto ni registro). Se explica qué mesa lo impide.
- **Separar**: «Separar mesas», solo con el grupo libre; no toca pedidos ni historial. Las mesas unidas no se pueden desactivar ni abrir pedido propio.
- Al cobrar o cancelar el pedido las mesas quedan libres **y el grupo se separa en la misma operación** (ver sección 8). «Separar mesas» queda para deshacer un grupo que nunca llegó a usarse.
- Modelo: la principal guarda `grupo: [ids]`, cada unida `unidaA: principal`. La unión y la separación se escriben en **un lote** con su auditoría (`unir_mesas` / `separar_mesas`).

#### 5. Seguridad y auditoría
- `firestore.rules`: nuevas `canTakeAny`, `canPeekOrder`, `canManageOrder`, `canEditOrder` (con colaboradores), `auditEntry` (la auditoría debe crearse en el mismo lote, por quien actúa y sobre el objetivo), `validOrderJoin`, `validGroup*`, `orderTableLinks`; ajustes en `validOrderShape`, cobro, cancelación, ítems y reservaciones. `auditoria` ahora admite crear a Mesero solo `colaborar_pedido`, `unir_mesas` y `separar_mesas`.
- La app valida los mismos permisos (`OrderPolicy.canManage / canEdit / canEditItem / canCollaborate / canOpenTakeaway`, `KitchenPolicy.canDeliver`) y las reglas lo hacen cumplir de forma definitiva.
- **Límite de 1000 expresiones por regla**: se reordenaron las condiciones (estructura barata primero, comprobación de rol al final) para que las ramas que no aplican no gasten el presupuesto. El margen es **estrecho**: cualquier condición nueva en `pedidos` debe probarse con la suite de reglas (el emulador avisa con «maximum of 1000 expressions»).
- Inventario, ventas y reservaciones: sin cambios de comportamiento; los pedidos sin mesa descuentan stock al pasar a «Listo» como cualquier otro, y cancelar sigue sin reponerlo.

#### 6. Pruebas (resultados reales)
- **Reglas con el emulador, suite completa** (`node --test --test-concurrency=1`): **668 / 668** pasan. Nuevas en `tools/mesas_ampliado.rules.test.js` (22: mesa desactivada, pedidos sin mesa/para llevar con todos los roles, no tocan mesas, entrega y cobro sin mesa, colaboración con sus negativas, autoría de platos, unión/separación, cobro del grupo), más ajustes en `orders`, `reservations` y `permissions` (nueva celda `orders.special` por rol, con y sin jornada).
- **`flutter test`**: **534 / 534** pasan. Nuevas en `test/features/mesas_pedidos_ampliado_test.dart` (27: modelos, permisos por rol, servicios, «Colaborar», pedido vacío propio vs. ajeno, grupos, «Unir mesas», pedidos sin mesa por rol, confirmación de cancelar entregados).
- `flutter analyze`: sin errores; quedan avisos previos ajenos a este cambio (imports sin usar en `cashier`, llaves en `if` de otros módulos).
- Dos pruebas de widgets ajenas (`login_flow`, `reports`) fallaron una vez de forma intermitente en una corrida completa y pasaron al repetirlas solas y en la corrida siguiente.
- **No probado contra Firebase real**: las transacciones de Dart (`_item`, `collaborate`, `joinTables`, `separateTables`, `openTakeaway`) no tienen prueba automática propia; su contraparte exacta está cubierta por las pruebas de reglas y su lógica de decisión por pruebas con fakes.

#### 7. Pendientes antes de usarlo
1. **Desplegar `firestore.rules`** (sin ello la app nueva no puede ocupar mesas, colaborar, unir ni cobrar pedidos sin mesa). Se despliega solo, sin índices nuevos (las consultas de reutilización usan igualdades).
2. Pedidos antiguos: siguen funcionando (sin `tipo` = mesa); los vacíos que dejaron la mesa ocupada se cancelan desde la app.
3. Hacer las pruebas manuales de la sección 8.4 (dos usuarios y Firebase real).

#### 8. Ajustes finales — separación automática y colaboración segura (2026-11-28)

##### 8.1 Separación automática al cobrar o cancelar
- **Cobrar** (`FirestoreCashRepository.charge`) o **cancelar** (`_close`, pedido abierto o registrado por Admin) el pedido de un grupo ahora, **en la misma transacción**: libera la mesa principal, borra `grupo`, suelta cada mesa unida (`unidaA: null`) y escribe la auditoría `separar_mesas` (`campos: ['automática: cobro' | 'automática: cancelación', …mesas]`, con quién lo hizo). Nada queda bloqueado y los pedidos, pagos y el historial no se tocan. Ayudante común: `lib/features/tables/repositories/group_dissolution.dart`.
- Solo se sueltan las mesas que **siguen unidas a esa principal**; si el dato estuviera inconsistente no se rompe el cobro.
- Si el pedido solo se **vacía** (se retira el último plato) o se cancela un pedido vacío que nunca ocupó la mesa, el grupo **no** se deshace: la mesa tampoco queda bloqueada y se separa con «Separar mesas».
- **Reglas**: `releaseShape` acepta liberar solo `pedidoActivo` (como antes) **o** liberar + disolver el grupo (`groupDissolved`: `grupo` vacío, auditoría `separar_mesas` del mismo lote, y cada mesa del grupo suelta en el mismo lote). Una mesa unida solo se suelta si su principal queda libre y sin ella en `grupo` (`validGroupMemberSeparation` ahora mira el estado **después** del lote, así vale también al cobrar). El **Cajero** puede soltar mesas unidas únicamente dentro de ese cobro, y crear solo la auditoría `separar_mesas`; por su cuenta no separa nada.

##### 8.2 Colaboración sin leer pedidos ajenos
- Se **quitó** la lectura `get` por id de pedidos abiertos para cualquier mesero (`canPeekOrder`), tanto en `pedidos` como en `detalles`. Ahora leen: responsable, colaboradores, Admin/Superadmin, Cocina y Cajero (según jornada), igual que el listado.
- **«Colaborar» es una escritura** (`FirestoreOrderRepository.collaborate`, lote con la auditoría) que **no lee el pedido**. `validOrderJoin` exige: pedido de mesa **abierto**, quien lo pide no es el responsable ni colaborador, mesero con jornada, su nombre real, la auditoría `colaborar_pedido` del mismo lote y, nuevo, que ese pedido **sea el que ocupa su mesa** (`mesas/{mesaId}.pedidoActivo == id`). Un pedido vacío, sin mesa, registrado o cancelado no admite colaborar aunque se conozca su id. Ya no se pide `revision` (el cliente no lee el pedido); las altas de plato siguen siendo transacciones, que se reintentan si el pedido cambia.
- En la app, el mosaico de una mesa ocupada por otro mesero muestra «Pedido de otro mesero» (no puede leerlo) y «Colaborar»; tras colaborar se refresca la escucha (que había fallado por permisos) y se abre el pedido. Si las reglas rechazan, se explica: «ya fue registrado, ya no está activo o ya colaboras en él».

##### 8.3 Reglas y límite de expresiones (evaluación final)
**Qué es el aviso.** Firestore evalúa cada regla con un tope de **1000 expresiones**. El emulador imprime «maximum of 1000 expressions» cuando una evaluación lo alcanza. En la corrida de reglas (379 pruebas) salía en unas 158 líneas, **todas dentro de peticiones denegadas**: la regla recorre sus alternativas (`a || b || c`), las que fallan consumen presupuesto y la petición se rechaza igual. Una operación legítima que lo alcanzara sería **rechazada**, y eso es lo que había que descartar.

**Cómo se midió el margen** (sin tocar datos ni el proyecto): se creó una copia temporal de `firestore.rules` que antepone a **cada** `allow` un relleno de N sumas (`pad()`), se ejecutaron las suites y se anotaron las pruebas **de éxito** que dejaban de pasar. Una operación que sigue pasando con relleno N tiene al menos N de margen. Un relleno de unos 95 ya rechaza hasta operaciones triviales (tope de referencia). El archivo se restauró al terminar y se comprobó idéntico (`cmp`).

| Operación (peor caso probado) | Relleno que tolera, antes del ajuste | Después |
|---|---|---|
| Unir 4 mesas (mesero) | < 35 | **≥ 90** |
| Cobrar el pedido de un grupo de 4 mesas (cajero) | 0–50 | **≥ 90** |
| Cancelar el pedido de un grupo de 4 mesas | 50–75 | 50–75 (la más cara que queda) |
| Retirar el último plato (libera mesa) | 60–75 | ≥ 90 |
| Resto: abrir/agregar/registrar/cancelar/entregar, colaborar, reservar, caja, permisos | ≥ 90 | ≥ 90 |

Conclusión: **ninguna operación legítima se acerca al límite**; la más costosa (cancelar un grupo de 4 mesas) usa menos de la mitad del presupuesto de referencia. Los números son relativos (unidades de relleno), no expresiones exactas.

**Problema encontrado y corrección** (sin quitar validaciones, solo ordenando condiciones baratas antes de las caras):
1. En `/mesas`, «unir mesas» evaluaba antes `isAdmin()` y `canTakeOrders()` (cada uno recorre roles y jornada) en alternativas que no le aplicaban. Ahora la comparación estructural de claves va primero y `canTakeOrders()` al final de `validTableLock`.
2. Al **cobrar un grupo**, la alternativa «cancelar» evaluaba la disolución del grupo y los roles antes de descartarse. Ahora `tableRelease` comprueba `after.estado` antes de `isAdmin()`, se evalúa antes que `releaseShape`, y en `validTableRelease` las comprobaciones del pago van antes que `releaseShape`.
3. La prueba de cobro y la de cancelación de grupo ahora usan el **grupo máximo (4 mesas)**, el peor caso, y añaden la variante «suelta solo una mesa → rechazado».
- Lectura de pedidos y detalles: una sola regla (`canReadOrder`), sin la excepción por id (menos expresiones).
- **Riesgo residual**: el margen sigue siendo finito. Cualquier condición nueva sobre `mesas`/`pedidos` debe revalidarse con las suites y, si toca estas rutas, con la medición de margen (el script es temporal y no se versiona; el método está descrito arriba).

##### 8.4 Pruebas: qué está automatizado y qué requiere Firebase y dispositivos reales
**Automatizado** (emulador de reglas, `flutter test`): cada regla de las ocho pruebas de abajo (permisos, atomicidad, auditoría, grupos de hasta 4 mesas, cobro y cancelación, lectura por id, colaboración) y la lógica de pantallas con repositorios simulados. **No cubierto automáticamente**: las transacciones reales de Dart contra Firestore (`charge`, `_close`, `GroupDissolution`, `collaborate`, `joinTables`, `separateTables`), los listeners en vivo entre dos dispositivos, los mensajes de error en pantalla y la concurrencia real. Eso solo se comprueba con las pruebas manuales.

**Antes de empezar** (no se ejecutó nada de esto):
- Usar un proyecto Firebase de **pruebas** (no el de producción) o hacerlo con datos descartables, con `firestore.rules` desplegado **solo ahí**.
- Cuentas: **Mesero A**, **Mesero B**, **Mesero C**, un **Cajero**, un **Admin** y un **Superadmin** (para ver Auditoría). A, B, C y el Cajero con **jornada abierta** (marcar asistencia). Dos dispositivos o navegadores: uno con A, otro con B.
- Datos: 5 mesas activas y libres (1–5), 2 platos disponibles en la carta, una **caja abierta** por el Cajero.
- Anotar el estado final de las mesas y los registros de Auditoría de cada prueba.

**1. Colaboración entre meseros** (A y B)
1. A: Mesas → «Abrir pedido» en la mesa 1 → agrega el plato 1. La mesa 1 pasa a «Ocupada» en ambos dispositivos sin recargar.
2. B: en la mesa 1 ve «Pedido de otro mesero» y el botón «Colaborar» (no ve «Ver pedido»). Pulsa «Colaborar».
3. Esperado: se abre el pedido; B agrega el plato 2. Detalle: «Colaboran: B» y «Agregado por B · hora» en su plato; A sigue como responsable.
4. B no ve «Registrar pedido» ni «Cancelar pedido»; puede editar o retirar solo su plato, no el de A.
5. A ve en vivo el plato de B. Superadmin → Auditoría: una entrada `colaborar_pedido` con el pedido y B.

**2. Sin acceso por id** (B/C sobre un pedido de A)
1. Con C (nunca colaboró): abrir la mesa 1 → solo «Colaborar»; no se puede abrir el detalle. En la consola de depuración/herramienta de reglas, leer `pedidos/{id}` y `pedidos/{id}/detalles` → **permiso denegado**; listar `pedidos` solo devuelve los propios.
2. A abre la mesa 2 y **no** agrega platos (pedido vacío). C toca «Colaborar» en la mesa 2: no debe existir el botón (la mesa está libre); forzar la escritura por consola → rechazada.
3. A registra el pedido de la mesa 1. C: «Colaborar» → mensaje «ya fue registrado, ya no está activo…». B (colaborador) **sí** lo sigue leyendo; C no.
4. Reintentar «Colaborar» con B (ya colabora) no duplica entradas: queda una sola en `colaboradores` y en Auditoría.

**3. Unir mesas** (A)
1. «Unir mesas» → solo ofrece mesas libres. Elegir 1, 2 y 3 → «Grupo: 1 + 2 + 3» / «Unida a la mesa 1» en azul en los dos dispositivos; Auditoría: `unir_mesas`.
2. En la mesa 2 aparece «Abrir pedido del grupo»: el pedido se crea en la mesa 1. Abrir otro pedido en la 2 o en la 3 por separado no debe ser posible.
3. Con una mesa 4 ocupada por un pedido con platos, intentar unirla → bloqueada con el motivo; ningún pedido se modifica.
4. Intentar desactivar una mesa del grupo (Admin) → rechazado.

**4. Cobro y liberación automática del grupo** (A, Cocina/Admin, Cajero)
1. A agrega platos al pedido del grupo y lo registra; Cocina lo lleva a «Listo»; A (responsable) o el Admin lo marca «Entregado».
2. Cajero: cobra una sola vez. Esperado: **las tres mesas** pasan a «Libre» y desaparece «Grupo…/Unida a…» en ambos dispositivos al instante; un solo registro de pago.
3. Auditoría: `separar_mesas` con «automática: cobro», el Cajero como actor y las mesas 2 y 3. Reintentar el cobro (otro Cajero, pantalla antigua) → rechazado sin cambios.
4. Abrir pedidos independientes en las mesas 1, 2 y 3 → todos posibles.

**5. Cancelación y conservación de auditoría**
1. Une 1+2; A abre pedido, agrega un plato y **cancela** (abierto, con motivo) → mesas libres y sin grupo; Auditoría: `separar_mesas` «automática: cancelación». El pedido cancelado y sus platos siguen consultables por Admin.
2. Une 1+2 de nuevo; A registra y se entrega; solo el **Admin** puede cancelar: aparece la confirmación «pedido ya entregado» (se pierde la venta, stock no se repone) y luego el motivo. Mesas libres y sin grupo; Mesero A y el Cajero **no** ven «Cancelar».
3. Pedido vacío en una mesa desactivada (desactivarla antes): A lo cancela sin problema.
4. Vaciar un pedido de grupo retirando su último plato: la mesa se libera pero el grupo sigue unido; «Separar mesas» lo deshace con su auditoría.

**6. Reservaciones**: reservar la mesa 5 a nombre de A; «Sentar» crea el pedido y marca la reserva «cumplida» en una sola acción; no hay forma de enlazar un pedido ya existente. Si falla la red a mitad, la reserva no queda cumplida sin pedido.

**7. Concurrencia** (A y B a la vez, dos dispositivos)
1. A y B agregan platos distintos al mismo pedido (B ya colaborando) al mismo tiempo → ambos quedan, sin pisarse.
2. A y B pulsan «Abrir pedido»/primer plato en la **misma mesa libre** casi a la vez → solo uno ocupa la mesa; el otro recibe el mensaje de mesa ocupada y no deja una mesa «fantasma».
3. Cajero 1 y Cajero 2 cobran el mismo pedido a la vez → solo uno lo logra.

**8. Pedidos sin mesa y permisos por rol**
1. Cajero y Mesero: «Pedido sin mesa» y «Para llevar» → agregar platos, registrar; Cocina lo ve como «Para llevar»; lo entrega quien lo creó; el Cajero lo cobra. Ninguna mesa cambia de estado.
2. Cajero no ve «Abrir pedido» ni «Unir mesas»; Cocina no ve botones de pedidos; un Mesero sin jornada no accede a mesas ni pedidos.
3. Mesero no cobra ni cancela pedidos registrados; Admin sí cancela, siempre con motivo.

#### 9. Resultados de la revisión final (reales)
- **Reglas con el emulador** (suites relacionadas: `mesas_ampliado`, `orders`, `caja`, `reservations`, `permissions`, `rules`), **tras el ajuste de orden de condiciones de la revisión final**: **379 / 379**. Pruebas nuevas o cambiadas: cancelar un pedido de grupo (con auditoría, o a medias: sin auditoría / solo la principal / solo las unidas → rechazado); cancelar sin deshacer el grupo sigue válido; Admin cancela un registrado de grupo; cobro por el Cajero de un grupo de **4 mesas** (a medias, incluso soltando solo una, → rechazado; completo → libera todo); un Cajero no separa por su cuenta; conocer el id no da lectura ni permite colaborar en vacíos o sin mesa.
- **Medición de margen del límite de expresiones**: ver 8.3. Con relleno de 50 sobre cada `allow`: mesas/pedidos/caja/reservaciones 104/104 y permisos+reglas generales 275/275; con 75, solo falla la cancelación de un grupo de 4 mesas.
- **Flutter** (solo `mesas_pedidos_ampliado`, `orders`, `cashier`; sin cambios posteriores en lo que cubren): **56 / 56**, incluida la nueva «pedido ajeno ilegible: Colaborar lo pide y lo abre». `flutter analyze`: sin errores (solo los avisos previos).
- **No se repitieron** las suites completas (668 reglas / 534 Flutter) porque el cambio no toca permisos, asistencia, inventario ni reportes; quedan de la corrida anterior como referencia, no revalidadas con estos ajustes.
- **Sin prueba automática**: las transacciones de Dart (`charge`, `_close`, `GroupDissolution`, `collaborate`) no tienen prueba propia porque el proyecto no usa un Firestore simulado; su contraparte exacta está cubierta por las reglas y su ejecución real queda en las pruebas manuales 8.4.
- **Despliegue**: sigue pendiente desplegar `firestore.rules` (sin ello la app nueva no funciona). No se desplegó nada, no hay commit ni push.

#### 10. Revisión técnica de transacciones de Dart (final)
Revisadas, sin datos reales:
- `charge` (cobro) y `_close` (cancelar): todas las lecturas (pedido, mesa, mesas del grupo, perfil) ocurren **antes** de cualquier escritura; las escrituras (pago/pedido/mesa principal/mesas unidas/auditoría) van en la **misma transacción**, así un fallo o reintento no deja un grupo a medias. El id de la auditoría se genera dentro del intento: si Firestore reintenta, solo se confirma el último. `GroupDissolution` suelta solo las mesas que siguen unidas a esa principal.
- `joinTables` / `separateTables`: lecturas primero, luego auditoría y escrituras; validan estado vigente dentro de la transacción (otro usuario que ocupe una mesa a la vez provoca un reintento o error claro).
- `collaborate`: lote de dos escrituras (auditoría + pedido). **Cambio**: si el commit ya se había aplicado y se repite (red caída), la regla lo rechaza por «ya colabora»; ahora se comprueba si ya puede leer el pedido y, en ese caso, se trata como éxito en vez de mostrar un error.
- Riesgo conocido: si los datos de un grupo quedaran inconsistentes (una mesa listada en `grupo` pero unida a otra principal), las reglas rechazarían el cobro; las propias reglas impiden crear esa situación, pero conviene vigilarlo en las pruebas manuales.
- No hay prueba automática de estas transacciones (el proyecto no usa un Firestore simulado); se comprueban con 8.4.

#### 11. Estado final antes de desplegar
- Verificado: reglas (379/379 en suites relacionadas, margen medido), Flutter relacionado (56/56), `flutter analyze` sin errores.
- **No desplegado.** Pendiente de tu autorización: desplegar `firestore.rules` (solo reglas; sin índices nuevos) y ejecutar 8.4.
- No se modificaron datos de Firestore, cuentas de Authentication, Hosting ni Storage; no hubo migraciones, commit, push, merge ni rebase.

#### 12. Compatibilidad del Pull Request #2 con las reglas desplegadas (2026-11-28)
- **Estado Git/PR:** `origin/main` = `339c2e9`; `Isra` = `8488605` (1 commit adelante, sin divergencia). PR #2 abierto, `mergeable: clean`, sin conflictos (`git merge-tree` también). Los cambios de esta sección están **solo en el árbol local, sin commit**.
- **Reglas publicadas = `firestore.rules` local**: se descargó el ruleset publicado (liberado 2026-11-28 17:06 UTC) y su contenido es idéntico al archivo (solo lectura).
- **Qué falla con el `main` actual** (evidencia: las pruebas de reglas de `main` ejecutadas contra las reglas nuevas en el emulador): 35 de 556 fallan; 2 son artefactos de la prueba (leen `lib/`, ausente en la copia) y ~33 son reales. Causas, todas **endurecimientos intencionales**: (1) agregar un plato sin `agregadoPor/agregadoPorNombre/agregadoEn`; (2) abrir un pedido ocupando la mesa al crearlo (ahora se ocupa con el primer plato); (3) sentar una reservación enlazando un pedido existente; (4) la celda `orders.create` de la matriz antigua. No se corrige en las reglas: hacer opcional la autoría o permitir el enlace de pedidos existentes **debilitaría** la seguridad (identidad de quien agrega, atomicidad de reservaciones).
- **Conclusión:** la incompatibilidad solo existe mientras `main` conserve la app antigua. **La versión que llega a `main` al fusionar `Isra` es compatible**; no se requiere ningún cambio en las reglas.
- **Revisión Dart ↔ reglas** (lectura de cada escritura de la app frente a `firestore.rules`): crear pedidos (mesa, sin mesa, desde reservación), agregar/editar/retirar platos (con autoría), registrar, cancelar y cobrar con separación del grupo, colaborar, unir y separar mesas y sus auditorías usan exactamente las claves y condiciones que exigen las reglas. Nuevo: prueba de reglas con **las consultas exactas** de la app (reutilizar pedido vacío de mesa y para llevar, mesero y cajero; un mesero no consulta por mesa ni por otro responsable ni siquiera siendo colaborador).
- **Corrección hallada:** sentar una reservación en una **mesa unida** fallaba con un error genérico de permisos (las reglas no permiten abrir pedido en una mesa unida). Ahora `seatWithOrder` lo detecta y explica que debe sentarse desde la mesa principal; la reservación sigue confirmada.
- **Aviso para el equipo:** hasta fusionar el PR, quien use la app de `main` no podrá agregar platos, abrir pedidos que ocupen mesa ni sentar reservaciones. No se desplegó nada nuevo en esta revisión.


---

## Anexo B. Plan maestro, decisiones técnicas y Fase 8B

> Procedente del README del plan maestro (cabecera escrita el 2026-11-27). Sus fases 0 a 10 usan la numeración **del proyecto**, distinta de las fases 0 a 6 del plan de la rúbrica (Anexo G). El texto de «Reglas permanentes» es la política de trabajo acordada con el propietario.


> Fuente principal de planificación y seguimiento. Cada fase se ejecuta al escribir **«Siguiente fase»**: se lee este archivo, se implementa solo la primera fase pendiente, se prueba lo modificado, se actualiza este README y se espera revisión. La guía de Git y las versiones del entorno están más abajo (sin cambios). Historial de las fases ya construidas: Anexo C, Anexo D, Anexo D.

**Última actualización:** 2026-11-27 · **Rama:** `Isra` · **Fases 0 a 8 y 8B completadas en código y pruebas automatizadas (Fase 1 pendiente de revisión visual; pruebas físicas de las fases 2 a 8 pendientes y bloqueadas por falta de dispositivo, cuentas y reglas desplegadas: Anexo H) → Fase 8 en revisión del propietario; después viene la Fase 8B (descuento automático de inventario), sin iniciar**

### Reglas permanentes

- **Git/despliegue:** sin commit ni push; solo las reglas de Firestore se desplegaron (2026-11-27, con autorización); ningún otro servicio, sin Blaze ni Cloud Functions (Firebase Spark), sin exponer credenciales, sin borrar ni revertir cambios existentes.
- **Pruebas:** ejecutar solo las relacionadas con lo modificado; no repetir las que ya pasaron sin cambios relevantes; suite completa solo en cambios transversales o en la Fase 10; ampliar pruebas existentes antes de crear nuevas. Al cerrar cada fase informar qué se ejecutó y por qué, qué no se ejecutó y qué validación queda pendiente. Distinguir **prueba automatizada** de **prueba física real**.
- **«Terminado»:** un módulo no lo está por tener interfaz; requiere lógica, reglas Firestore, permisos, pruebas automatizadas y la prueba física que aplique.
- **Seguridad doble:** todo permiso se aplica en Flutter (`PermissionService`) y en `firestore.rules`, y ambos deben mantenerse alineados.
- **Datos:** conservar el histórico (asistencias, auditoría, pedidos); preferir baja lógica a borrado.
- **Carta pública:** `/carta` sin login, carrito, pagos ni pedidos públicos.
- **Identidad visual (todos los módulos; PC, tablet y celular):** **modelo obligatorio: `docs/referencias/diseno.jpeg`** (encabezados azul marino con logotipo blanco, panel lateral, tarjetas blancas, azul intenso en acciones, etiquetas de estado de colores suaves); azul y blanco; interfaz clara, moderna, limpia y gastronómica; fotografías reales de platos; sin interfaz predominantemente oscura; sin gallinas ni pollos como marca.

### Diagnóstico (Fase 0, 2026-11-12)

**Base técnica:** Flutter + Riverpod + go_router; Firebase Auth + Firestore (proyecto `la-granja-azul-app`, Spark). Arquitectura modular `lib/features/<módulo>/{models,repositories,services,controllers,screens,widgets}` con repositorios inyectados (los widgets no tocan Firebase). Unas 9.900 líneas Dart; 13 archivos de prueba Flutter y 6 de reglas/herramientas Node.

**Git:** (Fase 0) rama `Isra` con 8 archivos modificados y 4 sin seguimiento. A 2026-11-18 el trabajo de las fases 1 y 2 y la eliminación de terminales siguen **sin commit** (decisión del propietario: no hacer commit ni push hasta revisar la Fase 1). Últimos commits: fase 5 (mesas/pedidos), fase 4 (carta), fase 3 (personal/asistencia QR). La numeración de Anexo D es la histórica anterior y **no** coincide con las fases de este plan.

**Pruebas:** no se ejecutaron en la Fase 0. Las cifras de Anexo C (142 pruebas Flutter, 77 de reglas) son de la fase 3 histórica y no están reverificadas.

**Hallazgos transversales**
- **Diseño (Fase 1 rehecha según la referencia):** ver registro de fases. Logotipo = `BrandWordmark` (tipográfico, punto amarillo); sin fotos reales en el repositorio todavía.
- **Permisos:** 18 permisos por módulo/pantalla en `PermissionService` (matriz rol → permisos) y `RoleNavigation`. **No hay** granularidad por acción (lectura/creación/edición/eliminación/especial); `RolesScreen` es placeholder.
- **Asistencia y acceso operativo:** *(resuelto en la Fase 2)* la asistencia ahora condiciona el acceso operativo en Flutter y en reglas; ver Decisión técnica 2.
- **Placeholders (`ModulePlaceholder`, ya con marca):** ya no queda ninguna pantalla con `ModulePlaceholder` (verificado en la Fase 8; el widget sigue existiendo sin uso). El dashboard muestra indicadores de pedidos y mesas, sin ingresos todavía.
- **Colecciones Firestore existentes:** `usuarios, documentos, correos, movimientosPersonal, restricciones, auditoria, horarios, qrTokens, estadoAsistencia, asistencias, correcciones, categorias, carta, mesas, pedidos(+detalles)`. La regla final `{document=**}` deniega el resto.

### Estado de los 15 módulos

Leyenda: ✅ implementado · 🟡 parcial · 🧩 solo pantalla provisional · ⬜ sin código. «Auto» = pruebas automatizadas; «Físico» = prueba real en dispositivo/Firebase real (ninguna documentada para fases 3–5).

| # | Módulo | Estado | Existente (reutilizar, no duplicar) | Pendiente | Fase |
|---|--------|--------|-------------------------------------|-----------|------|
| 1 | Autenticación y permisos | 🟡 | `features/auth` (login, recuperar, verificar correo, `SessionResolver`, `AuthRedirect`), `features/roles` (6 roles, `Permission`, `PermissionService`, `RoleNavigation`), `features/users`. Auto: `permission_service_test`, `auth_redirect_test`, `login_flow_test`, `rules.test.js` | Hecho en la Fase 2: matriz por módulo y acción, pantalla Roles (solo lectura), prueba de alineación Flutter↔reglas, asistencia como condición de acceso. Pendiente: despliegue de reglas y prueba física (checklist) | 2 ✅ |
| 2 | Gestión de personal | 🟡 | `features/staff` (alta con cuenta, estados, movimientos, restricciones), `users_screen`. Auto: `staff_test`, `personal.rules.test.js` | Los permisos por acción ya cubren personal (ver módulo 1); el alta y las bajas siguen cubiertas por `personal.rules.test.js`. Pendiente: prueba física | 2 ✅ |
| 3 | Control de asistencia | 🟡 | `features/attendance` (Superadmin/Admin/Cajero muestran el QR; Mesero/Cocina/Cajero lo escanean con `mobile_scanner` y la entrada/salida se decide sola, horarios, correcciones, reporte, `terminals_screen`). Auto: `attendance_test`, `phase3_widgets_test`, `asistencia.rules.test.js`. **En curso sin commit:** eliminación definitiva de terminales (`tools/delete_terminal.js`, `tools/lib/terminal_deletion.js`, `terminals_screen`, `terminals_screen_test`) | Hecho en la Fase 2: solicitud de eliminación desde la app (Superadmin, auditada) procesada por el script; asistencia como condición de acceso. Pendiente: despliegue de reglas; prueba física con Android | 2 ✅ |
| 4 | Gestión de productos | 🟡 | `features/menu` (`Dish`, `MenuCategory`, repositorio, editor, `menu_admin_screen`). Auto: `menu_test`, `menu_repository_errors_test`, `rules.test.js` | Hecho en la Fase 3: fotos reales (Decisión 3), disponibilidad rápida, URL opcional. Pendiente: precio/costo enlazables a recetas (Fase 7); prueba física | 3 ✅ |
| 5 | Carta digital | 🟡 | `public_menu_screen`, `dish_image`, ruta pública `/carta` | Hecho en la Fase 3: fotos reales, ficha del plato, agotados al final; sigue sin login/carrito/pagos. Pendiente: prueba física y revisión visual | 1, 3 ✅ |
| 6 | Gestión de mesas | ✅ | `features/tables` (modelo, repositorio transaccional, servicio, editor, pantalla). Auto: `orders_test`, `reservations_test` | Hecho en la Fase 4: el mosaico muestra «Reservada HH:mm · cliente». Pendiente: liberación por pago (Fase 6); prueba física | 4 ✅, 6 |
| 7 | Gestión de pedidos | ✅ | `features/orders` + `features/waiters` (apertura, ítems, transiciones, política de edición, pedidos propios, cancelación con motivo, estado de cocina). Auto: `orders_test`, `orders.rules.test.js` | Hecho en las fases 4 y 5: cancelación con motivo y autor; flujo hacia cocina (registrar → pendiente en cocina). Pendiente: pago y cierre (Fase 6); prueba física | 4 ✅, 5 ✅ |
| 8 | Cocina | 🟡 | `features/kitchen` (`KitchenScreen`, `KitchenPolicy`), `KitchenStatus` y `advanceKitchen` en `features/orders`. Auto: `kitchen_test`, `orders.rules.test.js`, `permissions.rules.test.js` | Hecho en la Fase 5: tablero por estados (pendiente, en preparación, listo), tiempos de espera con urgencia, entrega por el mesero, reglas. Pendiente: aviso sonoro, impresión de tickets, consulta por estado; prueba física en tablet | 5 ✅ |
| 9 | Caja y ventas | ✅ | `features/cashier` (modelos, repositorio transaccional, servicio, pantallas con navegación vertical propia). Auto: `cashier_test`, `caja.rules.test.js` | Hecho en la Fase 6. Pendiente: anulaciones/devoluciones con auditoría, comprobantes; prueba física | 6 ✅ |
| 10 | Inventario | ✅ | `features/inventory` (insumos, movimientos de stock, alertas de stock bajo). Auto: `inventory_test`, `inventario.rules.test.js` | Hecho en la Fase 7. Pendiente: descuento automático por venta; prueba física | 7 ✅ |
| 11 | Recetas y costos | 🟡 | `recetas/{platoId}`, pestaña Recetas (costo por porción y margen) | Hecho: receta y costo. Pendiente: descuento de stock al vender | 7 ✅ |
| 12 | Proveedores y compras | ✅ | `proveedores`, `compras` (pendiente → recibida/cancelada, ingreso atómico a stock) | Hecho en la Fase 7. Pendiente: pagos a proveedores, adjuntos | 7 ✅ |
| 13 | Reservaciones | 🟡 | `features/reservations` (modelo, repositorio, servicio, pantalla, editor), colección `reservaciones`. Auto: `reservations_test`, `reservations.rules.test.js`, `permissions.rules.test.js` | Hecho en la Fase 4: reservas por mesa y horario (hora de Lima), estados pendiente → confirmada → cumplida / cancelada (con motivo) / no asistió, «Sentar y abrir pedido». Pendiente: bloqueo del cruce de horarios a nivel de reglas; avisos al cliente; prueba física | 4 ✅ |
| 14 | Reportes y estadísticas | ✅ | `features/reports` (ventas, platos, asistencia, inventario/costos por periodo; solo Admin y Superadmin). Auto: `reports_test`, `reportes.rules.test.js` | Hecho en la Fase 8. Pendiente: exportar CSV/PDF, comparar periodos, gráficos, indicadores en el dashboard; prueba física | 8 ✅ |
| 15 | Configuración y auditoría | 🟡 | `features/audit` (modelo, repositorio, `audit_screen` de solo lectura); auditoría en reglas de personal | Configuración del negocio; auditoría en todos los módulos; filtros | 9 |

### Hoja de ruta por fases

Estado: ⏳ pendiente · 🔄 en curso · ✅ completada.

| Fase | Alcance | Estado |
|------|---------|--------|
| **0** | Auditoría integral y planificación (este README) | ✅ 2026-11-12 |
| **1** | **Diseño visual global:** tema claro azul/blanco (sin predominio oscuro), tokens de color/tipografía/espaciado, logotipo con el plato, componentes reutilizables (tarjeta, tabla, estados vacío/error/carga, formularios), navegación responsiva PC/tablet/celular sobre `StaffShell`, reemplazo de `ModulePlaceholder` por un «módulo en preparación» con marca, dashboard base. Sin lógica de negocio nueva. **Rehecha según la referencia visual** | ✅ 2026-11-12 (pendiente revisión visual) |
| **2** | **Autenticación, permisos, personal y asistencia:** permisos por acción en Flutter y reglas con prueba de alineación; pantalla Roles; **asistencia como condición de acceso operativo** junto al rol; cerrar eliminación definitiva de terminales (decisión 1); checklist de prueba física; despliegue de reglas solo con autorización | ✅ 2026-11-18 (sin desplegar ni probar físicamente) |
| **3** | **Productos y carta digital:** fotos reales (decidir almacenamiento en Spark), ficha de plato, disponibilidad, carta pública con la nueva identidad | ✅ 2026-11-18 (sin desplegar ni probar físicamente) |
| **4** | **Mesas, pedidos y reservaciones:** completar lo existente, módulo de reservaciones, reglas y pruebas | ✅ 2026-11-19 (sin desplegar ni probar físicamente) |
| **5** | **Cocina:** cola de pedidos, estados, tiempos, tablero para tablet | ✅ 2026-11-19 (sin desplegar ni probar físicamente) |
| **6** | **Caja y ventas:** cobro, cierre de caja, ventas, liberación de mesa | ✅ 2026-11-19 |
| **7** | **Inventario, recetas, costos, proveedores y compras** | ✅ 2026-11-19 · **aceptada por el propietario; validada automáticamente, pendiente de pruebas físicas y Firebase real** (Anexo H) |
| **8** | **Reportes y estadísticas** sobre datos reales de las fases 2–7 | ✅ 2026-11-19 (sin desplegar ni probar físicamente) |
| **8B** | **Descuento automático de inventario al marcar «Listo» en Cocina** (fase independiente, posterior a la 8; ver «Fase 8B» abajo) | ✅ hecha en código y pruebas automatizadas; sin desplegar ni prueba física |
| **9** | **Configuración y auditoría** transversal | ⏳ |
| **10** | **Integración y validación general:** suite completa, reglas completas, `flutter analyze`, revisión de identidad visual, pruebas físicas, preparación de despliegue | ⏳ |

### Decisiones técnicas

1. **Sistema antiguo de terminales retirado (2026-11-27):** el código de la app y las reglas locales ya no lo contienen. Quedan por eliminar, **solo tras auditoría y aprobación expresa del propietario**, los datos de `terminales`, `terminalClaves`, `terminalPruebas`, las solicitudes de eliminación, los residuos de `qrTokens` antiguos y las cuentas de Authentication exclusivas de terminales (ver Anexo F; auditoría de solo lectura con `tools/inventory_terminal_accounts.js`). Las asistencias y la auditoría de trabajadores reales no se tocan. **Simulación de purga (2026-11-27, solo lectura, único modo):** `tools/purge_terminals_dryrun.js` verifica las 3 cuentas, los documentos de `terminales`/`terminalPruebas`, 8 `qrTokens` y 21 registros de auditoría autorizados y guarda el informe en `tools/informes/`; no existe modo de eliminación y la purga real fue autorizada y **ejecutada el 2026-11-27** (38 elementos eliminados; ver Anexo F).
2. **Asistencia y acceso (decidido por el propietario, implementado en la Fase 2):** condición adicional al permiso del rol, verificada en reglas (`onShift()`: `estadoAsistencia/{uid}.abierta == true`) y reflejada en Flutter (`Authenticated.onShift`, `RoleNavigation`, `AuthRedirect`). **Superadmin y Admin están exentos.** Mesero, Cocina y Cajero necesitan la entrada registrada para sus módulos operativos (mesas, pedidos, mesero, cocina, caja, insumos, utensilios) y **pierden el acceso al registrar la salida**, en vivo. «Mi asistencia» siempre está disponible. Límite: no hay cierre automático de jornada; quien olvida marcar la salida conserva el acceso hasta que se regularice.
3. **Fotos de platos (decidido en la Fase 3):** Firebase Storage exige Blaze, así que la foto se guarda **como bytes en Firestore** (`cartaFotos/{platoId}`: `foto`, `tipo: image/jpeg`, `actualizadoEn`), ya reducida por la app a ≤ 90 KB (tope de 100 KB en las reglas, alineado con `DishPhotoCompressor`). La lista de la carta no las carga: cada foto se pide solo al mostrar el plato (`dishPhotoProvider`). `imagenUrl` pasa a ser **opcional** (prioridad: foto → URL → marcador) y se conserva como alternativa gratuita (p. ej. Firebase Hosting o una URL externa) si el tráfico de la carta pública llegara a pesar. Se descartaron los assets empaquetados (cada foto exigiría publicar una versión nueva de la app). El propietario puede vetar esta decisión: es la única que introduce un patrón nuevo (binarios en Firestore).
4. **Sin Cloud Functions:** la lógica va en cliente + reglas + transacciones; lo que no se pueda así se resuelve con herramientas locales de administración.
5. **Convenciones:** repositorio abstracto + implementación Firestore + fake de prueba (`test/support/*_fakes.dart`); rutas nuevas en `AppRoute`; colecciones nuevas en `FirestorePaths`; dinero en centavos.
6. **Permisos por acción:** `PermissionService` guarda la matriz rol → módulo → acciones (`read/create/update/delete/special`) y de ella se derivan los permisos de pantalla (`Permission`). `tools/fixtures/permission_matrix.json` se genera desde Dart (`UPDATE_PERMISSION_MATRIX=1 flutter test test/features/permission_service_test.dart`) y `tools/permissions.rules.test.js` ejecuta cada celda contra las reglas reales. La pantalla Roles es de **solo lectura** a propósito: la matriz está en código y reglas, y editarla desde la app las desalinearía.

### Riesgos y validaciones pendientes

- **Reglas desplegadas el 2026-11-27 (18:05 UTC)** en `la-granja-azul-app` (solo `firestore:rules`), con la autorización del propietario: ya no existen `isTerminal()` ni las colecciones de terminales. Lo publicado es idéntico al `firestore.rules` local. **Revisión final (2026-11-27):** la única diferencia local↔publicado es ese bloque; Firestore real ya no tiene colecciones de terminales; suite completa de reglas en emulador, **556/556 correctas** tras corregir el aislamiento de `terminal_purge_plan.test.js` (corrida inicial: 553 + 3 fallas de esa herramienta, no de las reglas). Detalle en Anexo C.
- Sin pruebas físicas (Android con QR, Firebase real) para las fases históricas 3–5 ni para la Fase 2 (Anexo H).
- Trabajo de las fases 1 y 2 y del retiro de terminales sin commit en la rama `Isra`.
- Matriz de permisos duplicada (Dart y reglas): mitigado con `permissions.rules.test.js`, que cubre las celdas con colección propia. Las celdas de Dashboard, Roles y Reportes (que leen con las reglas de cada módulo; ver `reportes.rules.test.js`) solo se aplican en Flutter hasta que tengan colecciones (el test falla si aparece una celda nueva sin clasificar).
- Jornada sin cierre automático (ver Decisión 2) y sin rate limiting ni App Check (límites de Spark).
- **Pruebas físicas (intento del 2026-11-19): 0 de 54 pasos ejecutados** (fase 2: 22, fase 3: 13, fase 4: 19; todos *bloqueados*). Motivo: sin dispositivo Android ni emulador, sin cuentas de prueba ni clave de servicio, y reglas sin desplegar (no autorizado). Solo se comprobaron las compilaciones: `flutter build web --release` y `flutter build apk --debug` aprobadas. Qué se necesita para desbloquear cada fase: al final de Anexo H, Anexo H y Anexo H.
- **Inventario (Fase 7), auditoría de seguridad del 2026-11-19: hallazgos corregidos el mismo día en reglas, modelos, repositorio y pruebas (ver «Corrección de seguridad de la Fase 7» en el registro de la Fase 7); verificación en Firebase real pendiente.** Los hallazgos eran: reescribir el stock con un movimiento histórico; usar la recepción de una compra para sumar/restar stock de cualquier insumo y fijar costos; recibir sin movimientos; compras con líneas basura; costo cambiado en entradas manuales; `proveedorNombre` falso; recepción por quien creó la compra. **Límites que siguen abiertos:** (a) el **máximo de 8 líneas por compra es provisional**: el emulador no aplica el límite de accesos a documentos de producción (10 por operación y 20 por lote/transacción), y una recepción de 8 líneas toca unos 20 documentos distintos (perfil, asistencia, compra, 8 movimientos y 8 insumos; estimación, no medida), justo en el tope de 20 por lote; hay que **probarla en Firebase real** y, si falla, bajar el máximo (`InventoryValidation.maxLines` y las reglas `validPurchase`/`purchaseFullyMoved`); (b) por el límite de **1000 expresiones por evaluación** de las reglas, al **crear** una compra no se consulta cada insumo: el insumo (existente, activo, mismo nombre en el movimiento) se exige **al recibir**, así que una compra con insumo inexistente puede crearse pero no recibirse (solo cancelarse); el `nombre` de la línea es informativo y no se contrasta; (c) una línea con cantidad > 10⁹ o costo > S/ 100 000 puede crearse pero no recibirse; (d) quien tenga Admin/Superadmin sigue pudiendo recibir su propia compra y cambiar costos de insumos a mano (por diseño).
- Inventario (Fases 7 y 8B): sin pruebas físicas ni Firebase real; el descuento automático (8B) **bloquea «Listo» si falta stock** (Admin y Superadmin pueden forzarlo con motivo; ver «Excepción de Admin»), y el máximo de 8 insumos distintos por pedido es provisional (ver Fase 8B).
- Cocina: la pantalla escucha todos los pedidos y filtra en la app (como el resto de las pantallas de pedidos); con mucho historial conviene una consulta por estado. No hay aviso sonoro ni impresión de tickets. Decisión a confirmar por el propietario: **Admin y Superadmin también operan la cocina** (módulo `kitchen` con ver y editar; antes solo Cocina), para poder destrabar un ticket; Cocina no entrega y el mesero no mueve la cocina.
- Reservaciones: las reglas no pueden consultar otras reservas, así que el cruce de horarios de una misma mesa (2 h por reserva) solo lo avisa la app; dos altas simultáneas podrían coincidir. Alternativa si hiciera falta: documento «candado» por mesa y bloque horario.
- Cancelaciones de pedido y de reserva guardan motivo y autor en el propio documento, no en `auditoria` (esa colección solo la escribe el Admin y solo la lee el Superadmin; ver Fase 9).
- Fotos en Firestore: cada visita a la carta descarga ~40–90 KB por plato mostrado; revisar el uso de Firestore (cuotas Spark) tras publicar (checklist de la Fase 3, paso 13). Una foto cambiada no se actualiza en una carta ya abierta hasta recargar.
- Cada comprobación de acceso operativo añade una lectura de `estadoAsistencia` por petición en las reglas (dentro del límite de 10/20 accesos por petición).

### Fase 8B — Descuento automático de inventario (hecha el 2026-11-19)

Al pasar un pedido de «Preparando» a «Listo» en Cocina, **en la misma transacción** se descuenta del inventario lo que consume (receta de cada plato × cantidad pedida, acumulado por insumo).

1. **Un único descuento por pedido:** el documento `descuentosInventario/{pedidoId}` es de solo creación (las reglas prohíben actualizarlo o borrarlo) y el paso a «Listo» exige que se cree en el mismo lote; un segundo intento (otro cocinero, reintento o corte) falla. Dos cocineros a la vez: solo uno confirma.
2. **Una sola transacción:** `FirestoreOrderRepository.advanceKitchen` lee recetas e insumos con `tx.get`, calcula con `ConsumptionPlanner` y escribe marcador, movimientos, stock y estado juntos. Si algo falla (stock, reglas, concurrencia) no cambia nada. Las reglas obligan a que el pedido solo pase a «Listo» si el marcador y los movimientos de todas sus líneas existen en el lote (`consumptionDone`).
3. **Sin stock negativo:** si un insumo no alcanza, la transición se rechaza con «No hay stock suficiente de «X»: el pedido necesita A y hay B» y no se descuenta nada. Las reglas también exigen `stock ≥ 0`.
4. **Auditoría:** un movimiento `consumo` por insumo (id `{pedido}_{n}`, insumo, cantidad negativa, stock resultante, `pedidoId`, responsable uid y nombre, hora del servidor) más el marcador (n.º de insumos, platos sin receta, insumos omitidos, responsable y hora). Los movimientos de consumo aparecen en la pestaña Movimientos con «Pedido {id}».
5. **Sin devolución automática:** ningún camino de código ni de reglas repone stock al cancelar (un consumo positivo se rechaza); la reposición es un **ajuste manual con motivo** de Cocina o la administración.

**Decisiones de diseño:**
- *Platos sin receta:* no descuentan; se cuentan en `platosSinReceta` del marcador. *Insumos inexistentes o desactivados* en una receta: se omiten y se cuentan en `insumosOmitidos`.
- *Permisos:* Cocina (con jornada) y Admin/Superadmin pueden escribir; Cocina **lee** `insumos` y `recetas` (necesario para calcular; ve el costo) pero solo toca el stock con un movimiento `consumo` ligado al pedido y no ve movimientos ni descuentos. La matriz de `PermissionService` no cambia (no hay módulo nuevo).
- *Orden de lectura:* los platos del pedido (inmutable tras registrarse) se leen antes de la transacción; recetas e insumos, dentro.
- Caja no se tocó.

**Excepción de Admin/Superadmin: forzar «Listo» con stock insuficiente (añadida el 2026-11-19).**
- *Flujo:* Cocina no cambia: si falta stock sigue viendo el rechazo. Si quien pulsa «Marcar listo» es Admin o Superadmin, la app muestra «Falta stock» con los faltantes (insumo, necesario, disponible, faltan) y pide un **motivo de 10 a 200 caracteres** (se recorta; con menos de 10 caracteres reales no deja). Al confirmar, la **misma transacción** descuenta **solo lo disponible** (cada insumo baja como mucho hasta 0; un insumo en 0 no genera movimiento), marca «Listo» y guarda la excepción. Si no falta nada, forzar no hace nada especial (no se registra excepción).
- *Auditoría independiente:* `excepcionesInventario/{pedidoId}` (solo creación; solo lectura Admin/Superadmin): motivo, **faltantes** (`insumoId`, `insumo`, `necesario`, `descontado`, `faltante`; hasta 8), usuario (uid y nombre), hora del servidor; el pedido es el id del documento. El marcador `descuentosInventario/{pedido}` lleva `forzado: true`.
- *Reglas:* la excepción solo la crea `isAdmin()` junto al paso preparando→listo (comprueba `getAfter` del pedido y del marcador); el marcador con `forzado: true` exige `isAdmin()` y que la excepción exista en el mismo lote, y la excepción exige el marcador forzado (no hay una sin la otra). Motivo ≥ 10 caracteres reales, faltantes con `necesario = descontado + faltante`, `faltante > 0`, 1 a 8. El stock sigue sin poder quedar negativo y el consumo solo resta (un consumo mayor al stock ya fallaba por `stockResultante ≥ 0`). Un solo descuento por pedido: el marcador (mismo id) es de solo creación, así que un segundo intento, forzado o no, falla; la excepción tampoco se edita ni se borra.
- *Límite de lote:* un forzado a 8 insumos toca unos 20 documentos (19 sin la asistencia, que Admin no consulta, más la excepción): en el tope de 20 de producción; **validar en Firebase real**.
- *Límite de confianza:* las reglas no pueden comprobar que los faltantes y cantidades sean los de la receta (como el descuento normal): un Admin con cliente alterado podría registrar una excepción distinta de la real o forzar sin marcar `forzado` (descontando menos). La excepción es auditoría, no un control.

**Límites y puntos abiertos:**
- **Las cantidades las calcula el cliente** (no hay Cloud Functions) y las reglas **no pueden recorrer recetas** (límite de accesos): validan coherencia (stock = anterior + delta, nunca negativo, consumo negativo, vínculo con el pedido, un descuento por pedido), no que la cantidad coincida con la receta. Un cliente alterado con rol Cocina/Admin podría descontar menos o más (siempre dentro del stock) de lo que dice la receta.
- **Máximo 8 insumos distintos por pedido** (provisional): una recepción de ese tamaño toca unos 20 documentos, en el tope de 20 por lote de producción, que el emulador **no aplica**. Un pedido que necesite más no se puede marcar «Listo» hasta que la administración simplifique recetas o se amplíe el límite tras medir en Firebase real.
- **Si falta stock, Cocina queda bloqueada** en ese pedido hasta que reponga Cocina o un Admin/Superadmin fuerce el «Listo» con motivo (ver arriba).
- Un pedido que **ya estaba «Listo» antes de esta fase** no descuenta; los que estaban «Preparando» al desplegar descuentan al marcarse.
- Hay que **desplegar las reglas** (con autorización) y probar en Firebase real (checklist Anexo H).

**Pendientes explícitos de la Fase 8B (la Fase queda aceptada solo a nivel de pruebas automáticas):**
1. **Validar la transacción desde la aplicación contra Firebase real.** `FirestoreOrderRepository.advanceKitchen` / `_deductInventory` (lecturas con `tx.get`, marcador, movimientos, stock, excepción y estado en una sola transacción) **no tiene prueba automática**: las pruebas cubren el planificador (`ConsumptionPlanner`), el servicio, el diálogo y las reglas por separado, pero nunca la app real contra Firestore real. Hay que ejecutar los pasos 1 a 19 del checklist con las reglas desplegadas (requiere autorización del propietario): descuento normal, concurrencia de dos cocineros, falta de stock, forzado con motivo y que los permisos de cada rol se comporten como en el emulador.
2. **Probar el límite de 8 insumos y de accesos por lote en Firebase real.** El emulador **no aplica** el tope de producción (10 accesos por operación, 20 por lote/transacción); un pedido de 8 insumos toca unos 20 documentos (un forzado con excepción, también ~20: 19 sin la asistencia de Admin + la excepción). Es una estimación, no una medida. Hay que probar en Firebase real un pedido de 8 insumos (normal y forzado) y uno de 9 (debe rechazarlo la app). Si falla con `permission-denied`, bajar `ConsumptionPlanner.maxSupplies` y las reglas (`consumptionDone`, `validShortages`, tope de `insumos` del marcador) y repetir; el mismo criterio vale para las líneas de compra de la Fase 7.
3. **Limitación de las reglas: no pueden verificar que cantidades y faltantes coincidan con la receta.** Recorrer recetas e insumos de cada plato excede el límite de accesos y de 1000 expresiones por evaluación, así que las reglas solo validan coherencia: stock = anterior + delta, nunca negativo, consumo solo resta, vínculo con el pedido, un descuento por pedido, y en la excepción `necesario = descontado + faltante`, motivo ≥ 10 caracteres, usuario y hora. Quien tenga rol Cocina/Admin con un cliente alterado podría descontar más o menos que la receta (dentro del stock), y un Admin podría registrar faltantes distintos de los reales o forzar sin marcar `forzado`. El descuento y la excepción son **auditoría con trazabilidad**, no un control preventivo; el cálculo correcto depende de la app. La contrapartida es revisar periódicamente los movimientos `consumo` y `excepcionesInventario`.


### Registro de fases

| Fase | Completado | Pendiente | Pruebas |
|------|-----------|-----------|---------|
| 0 | Auditoría y este plan; sin cambios de código | — | No aplican (sin cambios de código) |
| 1 | **Rehecha (2026-11-12) siguiendo `docs/referencias/diseno.jpeg`.** *Sistema:* paleta de la referencia (`AppColors`: azul marino de encabezados, azul intenso `#1C5FD4` en acciones, fondo `#F3F6FB`, etiquetas de estado verde/amarillo/rojo suaves); tema único claro (`AppTheme.light`, sin tema oscuro); AppBar azul marino, pestañas con subrayado azul, tablas, campos y botones restilizados. *Marca:* logotipo tipográfico «LA GRANJA AZUL / RESTAURANTE» en blanco con punto amarillo (`BrandWordmark`) sobre degradado azul marino (`BrandBackdrop`, con el plato `assets/images/plato.png` (recorte de `docs/referencias/plato.png`) grande, saliendo por el borde derecho y difuminado hacia el azul marino, con animación (entrada, flotación suave y resplandor azul; respeta «reducir animaciones»; `core/widgets/motion.dart`: `Interactive` = crece al pasar el cursor y se hunde al presionar, usado en el botón «Ingresar», filtros y platos; `Reveal` = aparición escalonada de la tarjeta de acceso y los platos). Las animaciones aún no se aplican a mesas, pedidos ni indicadores); se retiró el plato dibujado de la primera versión. *Componentes (`core/widgets`):* `StatusPill`, `StatCard`, `PanelCard`, `FilterPill`, `PageBody`, `SectionHeader`, `StateMessage`. *Navegación (`StaffShell`):* panel lateral azul marino con logotipo, ítem activo en azul intenso y usuario al pie (escritorio ≥ 840 dp, extendido; tablet 600–839, solo iconos), barra superior blanca con título/usuario/salir; celular = encabezado azul marino con cajón. *Pantallas rehechas:* acceso y recuperación/verificación (`CenteredCard`: encabezado azul + tarjeta que lo solapa, «Iniciar sesión», botón «Ingresar»), dashboard (indicadores reales de pedidos y mesas + tabla «Últimos pedidos»), carta pública (encabezado «Nuestra Carta», filtros por categoría, platos con foto, precio azul y etiqueta de disponibilidad), mesas (mosaicos verde/rojo/gris), pedidos (tarjetas con etiqueta de estado), administración de carta (miniatura de foto), marcadores de módulos. Resto de pantallas (usuarios, personal, restricciones, asistencia, terminales, auditoría) heredan el tema pero **conservan su disposición anterior**. Sin cambios de lógica, rutas ni permisos. | **No hecho:** (a) fotografías reales de cada plato — solo está la foto del plato de marca en los encabezados; los platos de la carta muestran un marcador azul si su `imagenUrl` está vacía o no carga (decisión de fotos en Fase 3); (b) indicadores de ingresos/reservas, gráfico de ventas, pestañas Comedor/Terraza y estado «Reservada» de la referencia: dependen de datos que aún no existen (Caja, Reservaciones, zonas de mesa); (c) «Recordar sesión» del acceso: no hay lógica; (d) pantallas de usuarios, personal, asistencia, terminales, restricciones y auditoría sin rediseño de disposición (tablas/tarjetas como en la referencia); (e) pantalla de cámara de la terminal y vista de QR sin rediseño; (f) contraste y tamaños de texto sin auditoría de accesibilidad; (g) revisión visual real. | `flutter analyze lib` y `login_flow_test` (incluye prueba de navegación a 390/800/1280 px sin desbordes, actualizada al nuevo panel); `menu_test`, `activation_test`, `email_and_welcome_test`, `orders_test`, `session_and_reset_test`. La corrida detectó un desborde real en la tarjeta de plato; se corrigió y se repitieron solo `menu_test` y `activation_test` (pasan). **No ejecutadas:** suite completa, reglas Firestore, asistencia/personal (no se tocó su código). **Pendiente:** prueba física/visual en celular, tablet y PC y comparación con la referencia. |
| 2 | **Hecha el 2026-11-18** (decisión del propietario: Superadmin y Admin exentos de la asistencia; el resto necesita entrada y pierde el acceso con la salida). *Permisos:* `Permission` ahora equivale a (módulo, acción); `PermissionService` guarda la matriz rol → módulo → acciones (15 módulos, 5 acciones) y deriva de ella los permisos de pantalla sin cambiar ninguno (hay prueba). Nadie tiene `delete`: el histórico se conserva. *Pantalla Roles:* matriz de solo lectura por rol con su condición de asistencia (sustituye al marcador). *Asistencia como condición:* reglas `onShift()` (Admin/Super exentos; el resto con `estadoAsistencia.abierta`) aplicada a `mesas` y `pedidos`(+detalles); `sessionProvider` sigue `estadoAsistencia` en vivo (`Authenticated.onShift`, fallo = jornada cerrada); `AppRoute.requiresShift`, `RoleNavigation` y `AuthRedirect` esconden y bloquean los módulos operativos sin jornada; «Mi asistencia» siempre disponible, con aviso. `_accountSession` se reescribió con suscripciones manuales (el `switchMap` anidado no propagaba un cierre de sesión en las pruebas de widgets). *Eliminación de terminales:* solicitud desde la app (`solicitudesEliminacionTerminal`, regla, auditoría `solicitar_eliminacion_terminal`, estado y menú en Terminales; reactivar cancela) y `delete_terminal.js` con `--pendientes`, exigencia de solicitud y limpieza de la solicitud al terminar. *Documentación:* Anexo H. | **No hecho:** (a) despliegue de reglas (requiere su autorización); (b) prueba física con Firebase real y Android (checklist); (c) permisos por acción aplicados a pantallas distintas de las rutas (los botones de cada pantalla siguen controlados por rol/regla, no por la matriz); (d) edición de la matriz desde la app (descartado por diseño); (e) cierre automático de jornada; (f) editar documento/correo de un trabajador; (g) las celdas de Dashboard, Roles, Cocina, Caja, Inventario y Reportes no tienen colección en reglas todavía; (h) Anexo C sigue siendo histórico y no refleja esta fase. | **Ejecutadas:** `flutter analyze` (completo, sin problemas); Flutter: `permission_service_test` (matriz, derivación, exención, fixture), `auth_redirect_test` (jornada), `login_flow_test` (ampliada: sin entrada, entrada y salida en vivo, exentos), `terminals_screen_test` (solicitud), `roles_screen_test` (nueva), `session_and_reset_test`, `activation_test`, `attendance_test`, `phase3_widgets_test`, `staff_test`, `orders_test` (por tocar sesión, navegación y fakes). Reglas y herramientas, **suite completa** (`npm run test:rules`, por tocar `firestore.rules`): **263 pruebas OK**, incluidas las nuevas `permissions.rules.test.js` (cada celda de la matriz × 6 roles contra las reglas, jornada abierta/cerrada/inexistente, salida en vivo, solicitud de eliminación) y 2 pruebas CLI + 1 de proceso en `delete_terminal.test.js`; `orders.rules.test.js` se actualizó para sembrar la jornada. **No ejecutadas:** `flutter test` completo (no se tocó menú, carta ni correos); `flutter build`. **Pendiente:** prueba física (checklist) y despliegue. |
| 3 | **Hecha el 2026-11-18.** *Fotos:* decisión 3 (bytes en Firestore, ver arriba). `DishPhotoCompressor` reduce cualquier foto (JPG/PNG/WebP) a un JPEG ≤ 90 KB probando lados 800→360 px y calidades 80→40, aplica la orientación EXIF y quita la transparencia; `DishPhotoPicker` (image_picker: galería en Android, selector de archivos en la web) está detrás de una interfaz; `DishPhotoRepository` + `FirestoreDishPhotoRepository` guardan, leen y quitan; `DishImage` muestra foto → URL → marcador. Editor de platos: elegir/cambiar/quitar foto con vista previa y aviso de proceso; el plato se guarda primero y luego la foto (las reglas exigen que exista), y si la foto falla el plato queda guardado y «Guardar» reintenta. Los platos nuevos reciben su id en el cliente (`MenuService.newDishId`) para poder asociar la foto. *Reglas:* `cartaFotos` (lectura pública; solo admin/superadmin activos escriben, solo JPEG ≤ 100 KB, campos exactos, hora del servidor, plato existente; borrar = quitar la foto) y `imagenUrl` opcional (vacía o HTTPS). *Disponibilidad:* interruptor en la lista de administración (guarda al instante), y en la carta pública los agotados van al final de su categoría, atenuados y con «No disponible». *Ficha del plato:* al tocar un plato de la carta pública se abre la ficha (foto grande, descripción completa, precio y disponibilidad). *Dependencias nuevas:* `image_picker`, `image`. *Documentación:* Anexo H. | **No hecho:** (a) prueba física con el selector real, Firebase real y Android (checklist); (b) despliegue de reglas (requiere su autorización); (c) fotos con actualización en vivo en cartas ya abiertas; (d) varias fotos por plato y recortado manual; (e) precio/costo enlazados a recetas (Fase 7); (f) auditoría de cambios de la carta (Fase 9); (g) medir el consumo real de Firestore con fotos. | **Ejecutadas:** `flutter analyze` (completo, sin problemas); `flutter build apk --debug` (compila con los plugins nuevos); Flutter: `dish_photos_test` (nueva: compresor, editor, administración, carta pública) y `menu_test` + `menu_repository_errors_test`; reglas: `rules.test.js` (25 OK, con 4 pruebas nuevas de `cartaFotos` y URL opcional). **No ejecutadas:** suite completa de Flutter y de reglas (no se tocaron sesión, permisos ni pedidos; los demás archivos de reglas no usan `carta`/`cartaFotos`); `flutter test` web. **Pendiente:** prueba física (checklist) y despliegue. |
| 4 | **Hecha el 2026-11-19.** *Revisión previa:* mesas, pedidos y su estructura (Anexo D histórico) ya existían y se conservaron; no se duplicó nada. *Pedidos:* la cancelación exige motivo (3–200 caracteres) y deja `canceladoPor`; `OrderRepository.cancelOrder` separado de `changeStatus` (que solo registra); diálogo de motivo; el detalle muestra el motivo; reglas: los campos solo existen en pedidos cancelados y `canceladoPor` = quien cancela. *Reservaciones (nuevo):* `reservaciones/{id}` (mesa, cliente, teléfono, personas, fecha/hora, notas, estado, quién la registró, `pedidoId`/`motivoCancelacion` opcionales); estados pendiente → confirmada → cumplida (enlaza el pedido de esa mesa) / cancelada (motivo) / noAsistio (solo pasada la hora), finales inmutables, sin borrado; rol: Admin, Superadmin y Mesero con jornada abierta crean y gestionan, Caja solo consulta; reglas validan mesa activa, capacidad y fecha futura; la app valida formato, cruce de horario (2 h por mesa) y orquesta «Sentar y abrir pedido»; pantalla con vistas Hoy / Próximas / Historial, editor con fecha y hora de Lima, y «Reservada HH:mm» en el mosaico de la mesa. Nuevo módulo `AppModule.reservations`, permisos `viewReservations` y `manageReservations`, ruta `/app/reservaciones` (exige jornada abierta), matriz y fixture regenerados. *Documentación:* `docs/CHECKLIST_FISICO_Anexo D. | **No hecho:** (a) bloqueo del cruce de horarios en reglas (límite de Firestore, ver riesgos); (b) avisos o recordatorios al cliente (WhatsApp/SMS); (c) reserva pública desde la carta (la carta sigue sin pedidos ni reservas públicas); (d) zonas Comedor/Terraza; (e) indicador de reservas en el dashboard; (f) motivo/autor de cancelaciones en `auditoria` (Fase 9); (g) prueba física y despliegue de reglas. | **Validación integral (2026-11-19):** `flutter analyze` completo: sin incidencias (corrida inicial: 3 avisos de estilo causados por mi `dart format lib`; se corrigieron con llaves y, tras la limpieza posterior, 2 de esos archivos se restauraron a `HEAD`); `flutter test` **completo: 261 aprobadas** (incluye 24 nuevas de `reservations_test`, 3 de cancelación en `orders_test`, matriz de permisos y todas las fases 1–3); reglas Firestore, suite **completa** con emulador (`npm run test:rules`: **320 pruebas**: reglas de carta/fotos, personal, asistencia, terminales, restricciones, pedidos y mesas, permisos por celda de la matriz, nuevas de reservaciones) — 319 aprobadas y 1 fallo en una prueba nueva mía de `orders.rules.test.js` (usaba dos instancias de Firestore en una transacción; error de la prueba, no de las reglas), corregida y repetida solo `orders.rules.test.js`: 18/18. Tras agregar las llaves se repitieron solo `attendance_test` y `phase3_widgets_test` (63 aprobadas). **No ejecutadas:** `flutter build` (esta fase no añade plugins ni cambia configuración nativa; el APK se compiló en la Fase 3); pruebas en dispositivo o navegador reales; Firebase real (producción). **Efecto colateral (resuelto el 2026-11-19):** por error ejecuté `dart format lib`, que reformateó archivos de otras fases. Análisis posterior (comparando cada archivo con `HEAD` ya formateado): 41 archivos eran solo formato y 2 solo llevaban las llaves que agregué (43 en total, sin ningún cambio funcional); con autorización del propietario se restauraron exactamente esos 43 con `git restore`. Los 49 archivos `.dart` con cambios funcionales de las fases 1–4 conservan sus cambios (un informe previo decía 51 porque contaba también los 2 de solo llaves); algunos llevan además formato mezclado, que no se puede separar sin riesgo y se dejó. No se tocó ningún archivo nuevo, recurso, regla ni prueba. Tras la limpieza se repitieron `flutter analyze` y las pruebas de asistencia y personal |
| 5 | **Hecha el 2026-11-19.** *Revisión previa:* pedidos, mesas, reservaciones, permisos y asistencia ya existían y se reutilizaron; `KitchenScreen` era un marcador. *Estados:* un pedido registrado entra a cocina como `pendiente` y avanza en línea `pendiente → preparando → listo → entregado`, sin saltos ni retrocesos; los pedidos abiertos o cancelados no entran; un pedido registrado antes de la fase (sin el campo) cuenta como pendiente. Cocina (y Admin/Superadmin) preparan y marcan listo; entrega el mesero responsable o la administración. Cada paso guarda su hora del servidor (`registradoEn`, `preparandoEn`, `listoEn`, `entregadoEn`) y `cocinaPor`. *Reglas:* `validKitchenUpdate` (solo cambia el estado de cocina y su hora, revisión +1, el pedido sigue inmutable en lo demás; cocina y mesero exigen jornada abierta, admin exento); registrar exige `estadoCocina: pendiente` y `registradoEn` = hora del servidor; los campos de cocina solo existen en pedidos registrados. *App:* `KitchenStatus` y `RestaurantOrder` (campos de cocina), `OrderRepository.advanceKitchen` (transacción que rechaza un paso ya dado por otro usuario), `OrderService.advanceKitchen`, `KitchenPolicy` (quién mueve, cola ordenada, minutos de espera, urgencia a los 15 y 30 min), `KitchenScreen` (3 columnas desde 720 px de ancho, una columna con filtros en celular, tickets con detalle y observaciones, reloj que se actualiza cada 30 s), «Cocina: …» y «Marcar entregado» en el detalle del pedido y en la lista de pedidos. Matriz de permisos y fixture regenerados (módulo `kitchen` para Admin y Superadmin). *Documentación:* `docs/CHECKLIST_FISICO_Anexo D. | **No hecho:** (a) aviso sonoro y impresión de tickets; (b) consulta de Firestore por estado en vez de filtrar en la app; (c) tiempos de preparación promedio y reportes (Fase 8); (d) cancelar o devolver un ticket desde cocina; (e) prueba física en tablet y despliegue de reglas; (f) liberar la mesa al entregar (le corresponde a Caja, Fase 6). | **Ejecutadas:** `flutter analyze` completo: sin incidencias; `flutter test` **completo: 282 aprobadas** (21 nuevas de `kitchen_test`: modelo, política, servicio, pantalla ancha y angosta, entrega desde el detalle); reglas Firestore, suite **completa** (`npm run test:rules`): **343 aprobadas** (14 nuevas de cocina en `orders.rules.test.js`, celda `kitchen.update` contrastada contra la matriz y la condición de asistencia en `permissions.rules.test.js`). *Se corrigió:* (1) `OrderService.advanceKitchen` lanzaba el error de forma síncrona (la prueba lo detectó): ahora es `async`; (2) una prueba de reglas mía usaba un valor que no cambiaba nada (`detalleModificado`): se corrigió la prueba, no las reglas; (3) un error de escape en la pantalla de cocina recién escrita se corrigió antes de compilar. **No ejecutadas:** `flutter build` (la fase no añade plugins), tablet y Firebase real. **Pendiente:** prueba física (checklist) y despliegue de reglas. |
| 6 | **Hecha el 2026-11-19.** *Revisión previa:* pedidos, cocina, mesas, permisos y asistencia ya existían y se reutilizaron (el cobro entra por `OrderRepository`/`orderTotal`, sin duplicar); `CashierScreen` era un marcador. *Flujo:* mesero registra → cocina prepara/listo → mesero entrega → **Caja cobra → mesa libre**. Solo se cobra un pedido `registrado` con cocina `entregado`. Nuevo estado terminal `OrderStatus.pagado` (inmutable; conserva los datos de cocina). *Datos:* `pagos/{pedidoId}` (el id del pedido impide el doble cobro), `cajas/{id}`, `cajaActiva/actual` (candado: una sola caja abierta, se crea/borra en el mismo lote que abre/cierra la caja), `movimientosCaja/{id}` (ingresos y egresos). Todo en centavos enteros, con quién operó (uid y nombre) y hora del servidor; solo de agregar: pagos, movimientos y cajas cerradas no se editan ni borran. *Atomicidad:* `FirestoreCashRepository.charge` es una transacción (pago + pedido pagado con revisión +1 + mesa `pedidoActivo: null`); las reglas exigen los tres a la vez (`validPaymentUpdate`, `validTableRelease` con `getAfter/existsAfter`), así que un cobro fallido o interrumpido no libera la mesa y no queda pago suelto. *Reglas:* `canCash()` = cajero, admin o superadmin (jornada abierta salvo exentos); validan método (efectivo/tarjeta/Yape/Plin), vuelto (efectivo ≥ total; el resto exacto), caja abierta, identidad y nombre de quien cobra, hora del servidor, y en el cierre: diferencia = contado − esperado, nota obligatoria si no cuadra, solo quien abrió la caja o un administrador cierra. *App:* `CashService` (valida caja abierta, estado del pedido, efectivo suficiente), pantalla de Caja con **riel vertical propio** (barra inferior en celular): Cobrar, Caja (apertura, ingresos/egresos, cierre con diferencia), Ventas (Hoy / Caja actual / Todas, por método) e Historial de cajas; diálogo de cobro con vuelto en vivo que queda abierto con el motivo si falla. `AppModule.cashier` ahora con crear/actualizar para cajero, admin y superadmin (ven «Caja» en su menú). Dashboard y detalle conocen «Pagado». Matriz y fixture regenerados; `permissions.rules.test.js` ya no declara Caja «sin reglas». *Documentación:* Anexo H. | **No hecho:** (a) anular o devolver un cobro, y modificar operaciones cerradas con autorización y auditoría (hoy son inmutables por reglas; el flujo de excepción queda pendiente, la auditoría general es Fase 9); (b) el total del pago lo calcula el cliente: las reglas no pueden sumar subcolecciones, así que un cliente adulterado podría registrar otro total (valida método, vuelto, estado y mesa, no el importe); (c) comprobantes, propinas, división de cuenta, facturación; (d) varias cajas simultáneas; (e) estadísticas, ampliación de roles y planificación (excluidas por instrucción); (f) prueba física y despliegue de reglas. | **Ejecutadas:** `flutter analyze` completo: sin incidencias; `flutter test` **completo: 294 aprobadas** (con 12 de `cashier_test`) y después se añadieron 6 de pantalla a `cashier_test` (ahora **18 aprobadas**, repetido solo ese archivo); `permission_service_test` actualizado y fixture regenerado; reglas con emulador, suite **completa** (`--only firestore`): **370 pruebas, 369 aprobadas**; el único fallo fue `delete_terminal.test.js`, que requiere además el emulador de Auth: repetido con `firestore,auth`: **19/19**. Nuevas: `tools/caja.rules.test.js` (**21**: apertura única, cobro por método, doble cobro y concurrencia, cobros incompletos que no liberan la mesa, estados no cobrables, roles, jornada, inmutabilidad, movimientos, cierre cuadrado y con diferencia, cierre ajeno) y 3 celdas de Caja en `permissions.rules.test.js`. *Se corrigió:* errores de mis pruebas (valores `undefined` en Firestore, intentos lanzados en paralelo, instancias de Firestore mezcladas, depuración que pisó una línea) — ninguno era un defecto de las reglas ni de la app. **No ejecutadas:** `flutter build`, dispositivos y Firebase real. **Pendiente:** prueba física (checklist) y despliegue de reglas con su autorización. |
| 7 | **Hecha el 2026-11-19.** *Revisión previa:* `InventoryScreen` era un marcador; el módulo `AppModule.inventory` (Almacén, Admin y Superadmin con lectura/alta/edición) ya existía, así que **no cambió la matriz de permisos**; se reutilizaron `Money` (Caja), `ErrorMapper`, `OperationButton`, el catálogo de la carta y los componentes de interfaz. *Datos* (cantidades en milésimas de la unidad y costos en centavos, enteros): `insumos` (stock, mínimo, costo, activo; nunca se borran), `movimientosInventario` (solo de agregar: entrada, salida, merma, ajuste, compra, con motivo, stock resultante y autor), `proveedores`, `compras` (hasta 8 líneas tras la corrección de seguridad; pendiente → recibida o cancelada con motivo), `recetas/{platoId}` (ingredientes por porción). *Reglas:* `canStock()`; el stock solo cambia junto a su movimiento (`ultimoMovimiento` + `getAfter`), sin quedar negativo y, en movimientos manuales, con `stock = anterior + delta`; salida/merma/ajuste exigen motivo y signo correcto; recibir una compra exige pasar de pendiente a recibida en el mismo lote (no se recibe dos veces); identidad y hora del servidor en todo. *App:* `InventoryService` (validaciones, sin duplicados, sin stock negativo), `FirestoreInventoryRepository` (transacciones: movimiento de stock y recepción de compra con costo actualizado), pantalla con 5 pestañas (Insumos con filtro de stock bajo, Movimientos, Recetas con costo y margen, Proveedores, Compras). *Documentación:* Anexo H. | **No hecho:** (a) **descuento automático de stock al vender o preparar** (las recetas solo calculan costo; la salida por consumo se registra a mano). Hacerlo bien exige un lote por pedido que toque Caja/Cocina y reglas de otros módulos, y sin Cloud Functions recae en el cliente: queda como decisión del propietario; (b) *(resuelto después, ver «Corrección de seguridad de la Fase 7»: las reglas sí validan cada línea desenrollándolas por índice)*; (c) anular una compra ya recibida o revertir un movimiento (hoy se corrige con un ajuste con motivo); (d) pagos a proveedores, adjuntos, lotes y vencimientos; (e) reportes de inventario (Fase 8); (f) prueba física y despliegue de reglas. | **Ejecutadas:** `flutter analyze` completo: sin incidencias; `flutter test` **completo: 317 aprobadas** (17 nuevas de `inventory_test`: cantidades, costos de receta, movimientos, compras, recetas, permisos y pantalla ancha y angosta); reglas Firestore, suite **completa** con emulador de Firestore y Auth (`npm run test:rules`): **428 aprobadas** (16 nuevas de `inventario.rules.test.js` y 2 celdas de inventario en `permissions.rules.test.js`; `delete_terminal.test.js` incluido). *Se corrigió:* un identificador de movimiento reutilizado en una prueba mía, y dos métodos del servicio que lanzaban de forma síncrona (`receivePurchase`, `cancelPurchase`: ahora `async`); una prueba de pantalla necesitó mantener viva la sesión como lo hace el panel real. **No ejecutadas:** `flutter build`, dispositivos y Firebase real. **Pendiente:** prueba física (checklist) y despliegue de reglas con su autorización. |
| 7 (corrección de seguridad) | **Hecha el 2026-11-19, a raíz de la auditoría; sin desplegar.** *Reglas (`firestore.rules`, bloque Fase 7):* (1) **el stock solo cambia con un movimiento NUEVO del mismo lote**: el movimiento debe tener `creadoEn == request.time`, ser del mismo insumo, `stock_nuevo == stock_anterior + delta` y `stockResultante == stock_nuevo`; ya no sirve apuntar `ultimoMovimiento` a un movimiento histórico; el insumo debe estar activo; (2) el **costo del insumo** solo cambia con un movimiento «compra» y toma el costo de su línea; el catálogo solo lo cambia Admin/Superadmin; (3) los movimientos de compra tienen **id fijo `{compraId}_{línea}`**, campos `linea` y `costoUnitario`, y la regla los contrasta con `compras/{id}.lineas[línea]` (mismo insumo, misma cantidad, mismo costo) y con la compra pasando de pendiente a recibida en el mismo lote; el movimiento exige `insumoNombre` igual al del insumo; (4) **recibir exige que existan los movimientos de todas sus líneas** (`getAfter`), y no se puede recibir sin ellos; (5) **separación de funciones:** quien creó la compra no la recibe, salvo Admin y Superadmin; (6) **cada línea se valida** (desenrollada por índice, máximo 8): cantidad entera ≥ 1, costo entero ≥ 0, `subtotal` coherente con cantidad × costo (tolerancia de redondeo de 0,5 centavo), líneas ordenadas por `insumoId` (sin repetidos); el `total` **ya no se guarda** (es la suma de subtotales, derivada en el cliente); `proveedorNombre` debe ser el del proveedor; (7) **toda entrada manual exige motivo** (≥ 3 caracteres), igual que salida, merma y ajuste; (8) los ingredientes de una receta se validan (mapa con `insumoId`, `nombre`, `cantidad` entera ≥ 1). *Cliente:* `PurchaseLine.tryParse`/`RecipeIngredient.tryParse` y `Purchase.fromMap`/`Recipe.fromMap` **ya no lanzan** con datos alterados (descartan lo ilegible; `Purchase.invalidLines` impide recibir); `Purchase.total` es un getter; `createPurchase` ordena las líneas y escribe `subtotal`; `receivePurchase` crea los movimientos con id `{compra}_{n}` y `linea`/`costoUnitario`; `InventoryService.receivePurchase` rechaza al creador (salvo `isAdmin`) y `maxLines` baja a 8; el diálogo de movimiento exige motivo siempre; el costo de un insumo existente es de solo lectura para Almacén. *Pruebas:* los **17 intentos de la auditoría** (A, A2, B, B2, B3, B4, C, D, D2, E, E2, F, G, G2, H, H2 más A3) son pruebas de regresión en `tools/inventario.rules.test.js` (ahora 40 pruebas), con casos de línea inválida, límite de 8 líneas, separación de funciones, movimientos sin stock y viceversa, e ingredientes de receta. | **No hecho / límites:** ver «Inventario (Fase 7), auditoría» en Riesgos: (a) el máximo de 8 líneas y el consumo de accesos de una recepción **no están verificados en Firebase real** (el emulador no aplica el límite de 10/20); (b) el insumo de cada línea se valida al recibir, no al crear (límite de 1000 expresiones por evaluación: con las comprobaciones completas solo cabían 4–5 líneas); (c) sin despliegue ni pruebas físicas; (d) la Fase 8B sigue sin iniciar. | **Ejecutadas:** `flutter analyze lib test` sin errores (solo avisos de estilo ya existentes); Flutter `inventory_test` + `reports_test` (**32 aprobadas**; nuevas: separación de funciones, líneas ilegibles, lectura tolerante, entrada sin motivo, límite de 8 líneas); reglas, suite **completa** con Firestore y Auth (`npm run test:rules`): **456 aprobadas** (`inventario.rules.test.js` 40). **No ejecutadas:** suite completa de Flutter (no se tocó nada transversal), `flutter build`, Firebase real. **Pendiente:** verificaciones del checklist de la Fase 7 (ítems 17–21), despliegue de reglas con su autorización. |
| 8 | **Hecha el 2026-11-19.** *Revisión previa:* `ReportsScreen` era un marcador; el módulo `AppModule.reports` (solo lectura, **solo Admin y Superadmin**) ya existía, así que **no cambió la matriz de permisos ni `firestore.rules`**: los reportes leen con las reglas de Caja, Inventario, Asistencia y Pedidos. Se reutilizaron `Payment`, `Supply`/`Recipe`, `AttendanceRecord`, `staffListProvider`, `attendanceAdminRepositoryProvider` y los componentes de interfaz. *Periodos:* Hoy, 7 días, 30 días y mes actual, siempre por día de Lima (el fin es exclusivo). *Pestañas:* **Ventas** (total, n.º, ticket promedio, hora pico, por método, por día, por cajero), **Platos** (ranking por cantidad con ingreso, costo y margen estimados con la receta y el costo vigente; se calcula solo al pulsar «Analizar» y lee hasta 300 pedidos para cuidar la cuota), **Asistencia** (jornadas y horas por persona, abiertas y regularizadas; en vivo; no calcula pagos ni sanciones), **Inventario y costos** (valor del stock, compras recibidas y mermas del periodo, movimientos por tipo, stock bajo). *Modelos puros* (`report_models.dart`) separados de la lectura (`ReportsRepository`, consultas puntuales por rango de un solo campo, sin índices compuestos). `Purchase` ganó `receivedAt`. *Documentación:* Anexo H. | **No hecho:** (a) exportar a CSV/PDF; (b) comparar periodos y gráficos de línea (hay barras de proporción); (c) indicadores de ingresos y reservas en el dashboard (siguen pendientes de la Fase 1); (d) costo y margen **históricos** (se usa el costo vigente de los insumos y la receta de hoy); (e) puntualidad y tardanzas por periodo (el reporte diario de asistencia ya existía en Asistencia); (f) reportes de reservaciones y de cancelaciones; (g) los reportes no están en vivo (salvo Asistencia): se leen al abrir o al pulsar «Actualizar»; (h) un reporte de platos de más de 300 pedidos se trunca y lo avisa; (i) prueba física con datos reales y despliegue de reglas de las fases 6 y 7. | **Ejecutadas:** `flutter analyze` completo: sin incidencias; `reports_test` **12 aprobadas** (periodos incluido el cambio de día en UTC, ventas, platos con y sin receta, asistencia, inventario, permisos, pantalla ancha y angosta y el límite de 300 pedidos); por tocar `Purchase`, `main.dart` y la navegación se repitieron solo `inventory_test`, `login_flow_test` y `permission_service_test` (en total **55 aprobadas** con `reports_test`); reglas: solo el archivo nuevo `reportes.rules.test.js` (**4 aprobadas**: Admin y Superadmin ejecutan las consultas exactas por rango; mesero, cocina y almacén no leen ventas; mesero, cocina y caja no leen compras, movimientos ni asistencia; nadie corrige ventas desde reportes). **No ejecutadas:** `flutter test` y reglas completos (no se tocaron reglas, permisos ni lógica de otras fases), `flutter build`, dispositivos y Firebase real. **Pendiente:** prueba física (checklist) y despliegue de reglas con su autorización. |
| 8B | **Hecha el 2026-11-19; sin desplegar.** *Reglas:* `descuentosInventario/{pedido}` (solo creación), movimientos `consumo` (`validConsumeMovement`), `consumptionDone` en la transición preparando→listo, `canConsume` (Cocina con jornada, Admin, Superadmin) y lectura de `insumos`/`recetas` para Cocina. *App:* `MovementKind.consumo`, `StockMovement.orderId`, `ConsumptionPlanner` (cálculo puro), descuento dentro de `advanceKitchen` y paso de Movimientos con el pedido; `FirestorePaths` con las colecciones de inventario. *Excepción de Admin (mismo día):* `excepcionesInventario`, `forzado` en el marcador, `StockShortage`/`InsufficientStockFailure`, `allowShortage`, `forceReason` en `advanceKitchen` y `ForceReadyDialog`. *Documentación:* este apartado y Anexo H. | **No hecho:** comprobar en reglas que la cantidad coincide con la receta (imposible por el límite de accesos); más de 8 insumos por pedido; devolución automática (descartada); prueba física y despliegue. | **Ejecutadas:** `flutter analyze lib test` sin errores; Flutter `consumption_test` (7), `force_ready_test` (nueva, 11: planificador con faltantes, servicio y diálogo), `kitchen_test`, `inventory_test`, `reports_test` (70 aprobadas); reglas, suite **completa** con Firestore y Auth: **483 aprobadas** (`descuento.rules.test.js` nueva con 27 pruebas, 12 de ellas de la excepción de Admin; las 15 base: descuento atómico, un único descuento, concurrencia, stock negativo, consumo inválido, marcador coherente, tope de 8, permisos de Cocina, sin reposición; `orders.rules.test.js` adaptada para que «listo» incluya el descuento; `inventario.rules.test.js` y `permissions.rules.test.js` ajustadas a la lectura de Cocina). **No ejecutadas:** el flujo real contra Firestore desde la app (la transacción de `advanceKitchen` no tiene prueba automática, solo el planificador y las reglas), suite completa de Flutter, `flutter build`, Firebase real. **Pendientes explícitos (ver «Fase 8B»):** (1) validar la transacción de la app contra Firebase real; (2) probar en Firebase real el límite de 8 insumos y de accesos por lote; (3) las reglas no pueden verificar que cantidades y faltantes coincidan con la receta (auditoría, no control). |
| UI/UX de formularios y diálogos | **Hecha el 2026-11-27 (en revisión visual del propietario; sin commit ni despliegue).** *Revisión previa:* `AppTheme` no definía relleno de campos, estilos de etiqueta/error/ayuda ni temas de selectores, fechas, hojas, tablas y diálogos; los 22 diálogos eran `AlertDialog` básicos con campos pegados. *Tema (`app_theme.dart`):* campos de 56 px con relleno 16×18, borde 1,2 px, etiqueta flotante azul, errores rojos visibles, estado deshabilitado; temas de diálogo (radio 20), selector de fecha y hora (encabezado azul marino), menús, hoja inferior, tabla de datos, segmentados, casillas, interruptores, botones y tooltips. *Componentes nuevos:* `core/widgets/app_dialog.dart` (`AppDialog`: encabezado con icono y subtítulo, tono normal/peligro, pie de acciones) y `core/widgets/form_kit.dart` (`FormSection`, `FormStack`, `FormRow` adaptable, `FieldColumn`, `PickerField`, `FormLegend`, `InfoBanner`). *Aplicado:* los 19 archivos con diálogos usan `AppDialog` con icono (los de baja, cancelación y falta de stock en tono de peligro) y separación uniforme entre campos; el alta/edición de personal se reorganizó en secciones (Datos personales, Contacto, Puesto) con filas de dos columnas en escritorio y una en celular. Sin cambios de lógica, permisos, autenticación, reglas ni Firebase; sin dependencias nuevas. | **Pendiente:** secciones y subtítulos en el resto de formularios (inventario, utensilios, carta, reservas, caja, asistencia), pulido de tablas/paginación y estados vacíos por módulo, y revisión de dashboard, reportes, QR y carta digital. **Sin revisión visual** (solo código): todas las pantallas salvo las capturas del formulario de personal (escritorio y celular) y del diálogo de baja (escritorio). | `flutter analyze lib` sin errores; `flutter test test/features`: 341 pruebas pasan. Ajuste de una prueba (`phase3_widgets_test`: `ensureVisible` antes de tocar la casilla, por la nueva altura del diálogo). Capturas con una prueba temporal ya eliminada. |
| Renovación visual (login, desplegables, panel) | **Hecha el 2026-11-27 (en revisión visual del propietario; sin commit ni despliegue).** *Login (referencia):* `CenteredCard` pasó a una composición dividida en pantallas ≥ 900 dp (panel azul marino a la izquierda con logotipo, mensaje, chips de módulos y el plato `assets/images/plato.png` como protagonista; formulario sobre superficie clara a la derecha) y, en pantallas pequeñas, encabezado con el plato y tarjeta flotando sobre azul marino. Etiquetas separadas del campo (`AuthFieldLabel`), iconos en los campos, errores en `InfoBanner` y botón principal de 54 px. Lo heredan recuperación de contraseña (rehecha sin barra superior), verificación de correo y acceso denegado. *Sistema:* `AppDropdown` (menú blanco redondeado con sombra, chevron en círculo azul claro, opción elegida en azul claro) reemplaza a todos los `DropdownButtonFormField`; `StatCard`, `PanelCard` y `StateMessage` rediseñados; nuevo `WelcomeBanner` en el dashboard; barra lateral con degradado, ítem activo con brillo y tarjeta de usuario. Sin cambios de lógica, autenticación, permisos, reglas ni Firebase; sin dependencias nuevas. | **Pendiente:** secciones y subtítulos en los demás formularios, tablas/paginación y estados vacíos por módulo, carta digital pública y fotos de platos, reportes, QR y asistencia, y revisión en la app real. **Sin revisión visual** (solo código): todo lo no listado en las pruebas de captura (login en 4 tamaños, recuperación, dashboard Superadmin en escritorio, desplegable abierto). El dashboard en celular y las vistas por rol (Mesero, Cocina, Caja…) no se revisaron. | `flutter analyze lib test` sin errores; `flutter test` (suite completa): 356 pruebas pasan. Capturas con una prueba temporal ya eliminada. |
| Barra lateral por rol | **Hecha el 2026-11-28 (en revisión; sin commit ni despliegue).** Superadmin y Admin usan un menú administrativo con secciones (Inicio, Operaciones, Administración, Información, Sistema) y grupos desplegables; Mesero, Cocina y Cajero usan uno propio y simple (Mi trabajo, Mi cuenta). `NavigationMenu` (`lib/features/roles/services/navigation_menu.dart`) solo distribuye las rutas que `RoleNavigation.routesFor` ya autorizó; la autorización (rutas, `AuthRedirect`, reglas de Firestore) no cambió. Widget: `lib/core/shell/nav_sidebar.dart`; en tablet los grupos se aplanan a iconos. Sin «Mi perfil» (no existe). | Revisión visual en la app real. | Pruebas: `test/core/navigation_menu_test.dart`; `login_flow_test` ajustado (el grupo «Servicio y cocina» arranca plegado). |
| Pedido sin mesa / para llevar al primer plato | **Hecha el 2026-11-28 (en revisión; sin commit ni despliegue).** «Pedido sin mesa» y «Para llevar» ya no escriben nada al pulsarse: abren «Añadir plato» (`ItemEditor` en modo nuevo) y el pedido se crea con `OrderRepository.openTakeawayWithItem` solo al guardar el primer plato (comprobación previa de plato y categoría, luego la apertura y el plato con las transacciones y reglas de siempre). Cancelar o un error previo no dejan documento; el listado oculta los pedidos sin mesa con 0 productos. Los pedidos con mesa, cocina, caja y `firestore.rules` no cambian. | Si la red falla justo entre crear el pedido y guardar el plato, puede quedar un pedido vacío (oculto y reutilizado en el siguiente intento): las reglas exigen crear el pedido con 0 platos, y hacerlo atómico exigiría modificarlas. | `mesas_pedidos_ampliado_test.dart` (cancelar, primer plato, error, vacío residual oculto, servicio). |
| Selector de insumos de la receta | **Hecha el 2026-11-28 (en revisión; sin commit ni despliegue).** «Agregar insumo» en la receta abre `SupplyPickerDialog`: búsqueda por nombre, filtro de disponibilidad (todos, con stock, stock bajo, agotados), páginas de 20 con «Anterior»/«Siguiente» y «Página X de Y», selección múltiple que se conserva entre páginas y que solo se aplica con «Agregar seleccionados»; cancelar no cambia la receta. Los insumos ya en la receta aparecen marcados y deshabilitados y se respeta el tope de 30 insumos. La lógica está en `SupplyPickerQuery`. No toca stock, cantidades, reglas ni permisos. | La paginación es sobre el listado de insumos que la pantalla ya tiene cargado (`suppliesProvider`, colección completa en tiempo real): una consulta por cursor en Firestore no admite búsqueda por subcadena y repetiría lecturas. Los insumos no tienen categoría en el modelo, así que no hay filtro por categoría. | `supply_picker_test.dart`; regresión: `inventory_test`, `consumption_test`, `supply_barcode_test`. |
| Selector de insumos en Compras | **Hecha el 2026-11-28 (en revisión; sin commit ni despliegue).** «Nueva compra» ya abría un formulario independiente que no escribe nada hasta «Guardar»; lo que fallaba era «Agregar insumo» dentro de él, que añadía el primer insumo libre. Ahora abre el mismo `SupplyPickerDialog` de Recetas (texto «la compra»): búsqueda, filtro de stock, páginas de 20, selección entre páginas y «Agregar seleccionados»; cancelar no cambia la compra y los insumos ya incluidos salen marcados y deshabilitados (máx. `maxLines`). Cada línea nueva conserva su cantidad, costo vigente precargado, proveedor y validaciones; el stock solo sube al recibir la compra, como antes. Sin cambios en servicios, reglas ni permisos. | Misma salvedad que Recetas: paginación sobre el listado ya cargado, sin filtro por categoría (el insumo no la tiene). | `inventory_test.dart` (flujo de compra ajustado + selector sin duplicar/cancelable), `supply_picker_test.dart`, `consumption_test`, `supply_barcode_test`. |
| 9 | **Hecha el 2026-11-27 en local; sin desplegar, sin commit y sin tocar Firebase real.** *Inventarios separados y retiro del rol Almacén* (plan en Anexo E §8). **Insumos** (`/app/insumos`: Cocina, Admin, Superadmin) y **Compras** (`/app/compras`: solo Admin/Superadmin, máximo **5 líneas**). Los costos de insumos viven aparte en `costosInsumos/{id}` (solo Admin; Cocina nunca los lee) y la recepción valida el costo de cada línea con un `getAfter` (18 accesos con 5 líneas; ver Anexo F). **Utensilios** (`/app/utensilios`: Mesero, Admin, Superadmin): catálogo solo Admin con auditoría, asignaciones por Mesero, movimientos inmutables y costos versionados en `costosUtensilios` (el Mesero nunca los lee). Almacén se retiró de roles, permisos, navegación, reglas, pruebas y documentación; el historial no se borra. *Pendiente:* `tools/migrate_supply_costs.js` contra Firebase real (requiere autorización), despliegue de reglas y la sonda de límites en un proyecto separado. *Entrega de utensilios:* el Mesero elige a cualquier mesero activo con el directorio mínimo `directorioMeseros` (solo nombre y estado). Checklist: Anexo H. |

---

---

## Anexo C. Historial de fases y estado del proyecto

> Procedente de `ESTADO_PROYECTO.md` (última actualización 2026-11-29, Fase 5 del plan de la rúbrica). Contiene: arquitectura inicial, Firebase, verificación real, activación de trabajadores, asistencia QR, purga de terminales, revisión final de reglas y los cierres de las fases 1 a 5 del plan de la rúbrica (arquitectura, SQLite, i18n, accesibilidad, calidad). Su sección «Arquitectura» inicial describe módulos que entonces eran marcadores y está superada por la sección 5.


### Estado del proyecto — La Granja Azul

Última actualización: 2026-11-12 (Fase 3 histórica + diseño visual del Plan maestro; la planificación vigente está en `README.md`)

#### Resumen

| Fase | Estado |
|------|--------|
| 1. Estructura del proyecto | Completada (analyze limpio, 15 pruebas Flutter) |
| 2. Firebase y autenticación | **Completada y verificada contra Firebase real** (Superadmin accedió a su dashboard) |
| 3. Personal y asistencia QR | **Implementada y probada en local** (analyze limpio, 142 pruebas Flutter, 77 de reglas con emulador). **Pendiente de desplegar y de probar con Firebase real y un Android físico** (ver "Fase 3") |

#### Arquitectura

Modular por funcionalidades; presentación (screens/widgets) → controladores
(Riverpod) → servicios/repositorios. Los widgets nunca consultan Firebase: lo
hacen los repositorios, inyectados mediante providers (`authRepositoryProvider`,
`userRepositoryProvider`) y sobrescritos en `main.dart`.

```
lib/
  main.dart, app.dart, firebase_options.dart
  core/
    config/      AppConfig, FirestorePaths
    error/       AppFailure, ErrorMapper
    routing/     AppRoute (catálogo), AuthRedirect (lógica pura), app_router
    shell/       StaffShell (panel lateral azul marino responsivo por rol)
    theme/       AppColors (paleta), AppTheme (tema único claro)
    widgets/     BrandWordmark/BrandBackdrop, StatusPill/StatCard/PanelCard/FilterPill,
                 PageBody/SectionHeader/StateMessage, Interactive/Reveal (animación),
                 CenteredCard, Breakpoints, ModulePlaceholder
    validators/
  features/
    auth/        modelos de sesión, AuthRepository (+Firebase), controladores, pantallas
    users/       AppUser, UserRepository (+Firestore), StaffProvisioningService (contrato)
    roles/       UserRole, Permission, PermissionService, RoleNavigation
    admin/ waiters/ kitchen/ cashier/ tables/ menu/ orders/ inventory/ reports/
                 pantallas base (placeholders); la lógica no está implementada.
```

##### Diseño visual (Plan maestro, Fase 1 — 2026-11-12)

Modelo obligatorio: `docs/referencias/diseno.jpeg`. Tema único claro (no hay
tema oscuro): encabezados azul marino con el logotipo tipográfico en blanco,
fondos blancos, azul intenso en acciones y etiquetas de estado verde/amarillo/
rojo suaves. El plato de marca es `assets/images/plato.png` (recorte de
`docs/referencias/plato.png`) y aparece animado en los encabezados. Navegación:
panel lateral (≥ 840 dp extendido, 600–839 solo iconos) o cajón en celular.
Rediseñadas: acceso y pantallas de cuenta, dashboard, carta pública, mesas,
pedidos y administración de carta. El resto hereda el tema. Detalle y
pendientes: tabla «Registro de fases» del `README.md`.

##### Roles y permisos

`superadmin`, `admin`, `mesero`, `cocina`, `cajero` (el rol Almacén se retiró el
2026-11-27; sus datos históricos se conservan). La matriz vive
en `PermissionService` y se replica en `firestore.rules`. Superadmin y Admin
comparten el dashboard; solo Superadmin tiene `manageAdmins` y `manageRoles`.

##### Sesión y redirección

`sessionProvider` combina `authStateChanges` con un listener del documento
`usuarios/{uid}`, de modo que desactivar un usuario o cambiar su rol surte
efecto en vivo. `AuthRedirect` decide: cargando → `/cargando`; anónimo →
carta (web) o login (móvil); sin perfil o inactivo → `/acceso-denegado`;
autenticado → home de su rol, y bloquea rutas sin permiso.

La web pública es solo la carta (`/carta`): sin login de clientes, carrito,
pedidos ni pagos.

#### Firebase

- Proyecto: `la-granja-azul-app` (nombre "La Granja Azul"), cuenta
  horarioapps@gmail.com, plan Spark (sin facturación activada).
- Apps registradas: Android `pe.rgkingenieros.granja_azul`
  (`1:56647616323:android:5dc6069edd9b44dde6d1f6`) y Web
  (`1:56647616323:web:81de814f00013928e6d1f6`). Configuración generada con
  `flutterfire configure` en `lib/firebase_options.dart` (las claves de
  cliente de Firebase no son secretas; la seguridad la dan las reglas).
- Se cambió el `applicationId` de Android de `com.example.granja_azul` a
  `pe.rgkingenieros.granja_azul`.

##### Colección `usuarios/{uid}`

| Campo | Tipo | Nota |
|-------|------|------|
| `email` | string | |
| `nombre` | string | |
| `rol` | string | uno de los 6 roles |
| `activo` | bool | |
| `creadoEn` | timestamp | |

Sin contraseñas ni credenciales en Firestore.

##### Reglas (`firestore.rules`)

- `usuarios`: lectura del propio perfil (aunque esté inactivo) o por admin/superadmin
  activos; **ninguna escritura desde el cliente** → nadie puede registrarse como
  superadmin ni cambiar su propio rol.
- `carta`: lectura pública; escritura solo admin/superadmin activos.
- Todo lo demás: denegado.

##### Primer Superadmin

Script `tools/create_superadmin.js` (Admin SDK), ejecutado desde un equipo de
confianza con una clave de cuenta de servicio guardada **fuera del repo**
(`GOOGLE_APPLICATION_CREDENTIALS`). Pide la contraseña por consola; no se
guarda en ningún lado.

##### Altas posteriores de personal

`StaffProvisioningService` define el contrato. Crear cuentas requiere
privilegios de servidor; la opción habitual (Cloud Functions) exige plan
Blaze, **no activado**. Alternativas sin costo: ampliar el script de `tools/`.

#### Verificación real (proyecto `la-granja-azul-app`)

- Authentication (correo/contraseña) y Firestore habilitados; reglas publicadas
  con `firebase deploy --only firestore`.
- Conexión con la clave administrativa comprobada (Auth y Firestore) sin
  imprimir su contenido. La clave vive fuera del repo
  (`C:\Users\carlo\firebase-secrets\`) y está cubierta por `.gitignore`.
- Primer Superadmin creado con `tools/create_superadmin.js`: el documento
  `usuarios/{uid}` tiene `rol: superadmin` y `activo: true` (comprobado con
  Admin SDK). El Superadmin inició sesión en la app y accedió a su dashboard
  (confirmado por el usuario).
- `tools/verify_live.js` (12/12 OK): con usuarios temporales (ya eliminados) se
  comprobó login válido/inválido; que un mesero no puede cambiar su rol, crear
  superadmins, leer perfiles ajenos, listar usuarios, editar la carta ni
  acceder a colecciones no declaradas; que sin sesión solo se lee la carta; y
  que un usuario inactivo ve `activo=false`.
- `firebase.json` restaurado con Firestore, emuladores y configuración
  FlutterFire (Android/Web).

#### Resultados de pruebas

- `flutter analyze`: sin problemas.
- `flutter test`: **142 pruebas OK** (18 de Fases 1–2 + validaciones DNI/CE/
  celular, jerarquía de roles, bajas y modal, restricciones, lista/paginación,
  QR, terminal, asistencias, horarios, dashboard y regularización).
- `npm run test:rules` (en `tools/`): **77 OK** con el emulador (13 de Fase 2 +
  64 de Fase 3: altas, duplicados, formatos, escalamiento, bajas, motivos
  confidenciales, restricciones, auditoría, QR, terminales, entradas/salidas,
  regularización, horarios y correcciones).
- `flutter build apk --debug`: compila.
- `node verify_live.js` (en `tools/`): 12 OK contra el proyecto real.

#### Fase 3: gestión de personal y asistencia QR

##### Decisión de arquitectura: reglas de Firestore como "API segura"

El proyecto está en plan **Spark** (sin Cloud Functions, que exigen Blaze, no
activado). No hay servidor propio, así que la validación del servidor se hace
con **`firestore.rules`**, que Firebase ejecuta del lado del servidor aunque el
cliente sea modificado:

- La hora de cada marcación es `request.time` (hora del servidor): el cliente
  no puede enviar otra (probado).
- Un lote atómico (`WriteBatch`) consume el token QR, crea/cierra la asistencia
  y actualiza el estado de jornada; si cualquier regla falla no se escribe nada.
- Ninguna credencial administrativa vive en Flutter. Las claves de servicio solo
  se usan en `tools/`.

Limitaciones que esto implica (no se simulan; requieren Blaze/servidor):

- No hay limitación de frecuencia (rate limiting): un trabajador autenticado
  podría crear muchos tokens QR. Recomendado: Firebase App Check y/o Cloud
  Functions al activar Blaze.
- La creación de cuentas de Auth (personal y terminales) usa una **instancia
  secundaria de Firebase Auth en el cliente** (contraseña aleatoria que nadie
  conoce + correo de restablecimiento; en terminales, contraseña fijada por el
  Superadmin y no almacenada). Como el registro por correo está habilitado en
  Firebase, cualquiera puede crear una cuenta de Auth, pero sin perfil en
  `usuarios/` solo ve "acceso denegado". Más seguro con Cloud Functions +
  Admin SDK.
- No hay "cron" servidor: tardanzas/ausencias se calculan al consultar el
  dashboard (hora de Lima); no se generan avisos ni sanciones automáticas.

##### Endurecimiento previo al despliegue

- **Cuentas huérfanas:** el alta crea la cuenta de Auth, guarda la ficha en un
  lote atómico y, si ese lote falla, elimina la cuenta recién creada
  (`PendingAccount.rollback`). Lo mismo al autorizar una terminal. El correo de
  contraseña se envía solo después de guardar la ficha.
- **Contraseña inicial:** 32 caracteres aleatorios (`Random.secure`) que nadie
  conoce ni se guardan; el trabajador la define con el enlace oficial de
  restablecimiento de Firebase. Si el envío falla, el alta lo avisa y la ficha
  tiene "Reenviar enlace de contraseña". Plantilla y política de contraseñas
  viven en la consola de Auth (no se tocaron).
- **Sistema antiguo de terminales: RETIRADO (2026-11-27).** Se eliminaron del
  código las pantallas (`/asistencia/terminal`, `/app/terminales`), el servicio de
  administración, el enlace tablet↔dispositivo (`terminalClaves`,
  `terminalPruebas`), las solicitudes de eliminación, la sesión
  `TerminalAuthenticated` y el permiso `manageTerminals`. Las reglas ya no
  contienen `isTerminal()` ni las colecciones `terminales`, `terminalClaves`,
  `terminalPruebas` y `solicitudesEliminacionTerminal` (quedan cerradas por la
  regla final `{document=**}`). Una cuenta sin perfil de personal queda sin acceso.
  Los datos de esas colecciones y las cuentas de Authentication de las
  terminales se eliminan **solo tras una auditoría y la aprobación expresa del
  propietario** (ver Anexo F).
- **Auditoría de restablecimientos:** se registra, pero las reglas no pueden
  exigirla en un borrado.
- Reglas validadas contra el proyecto real con
  `firebase deploy --only firestore --dry-run` (compila; sin desplegar).

##### Activación de trabajadores (correo + WhatsApp)

Flujo:

1. El administrador registra al trabajador. Se crea su cuenta en Authentication
   con **contraseña aleatoria** (32 caracteres, `Random.secure`) que nadie
   conoce. La sesión del administrador no se toca (instancia secundaria de Auth).
2. Tras guardar la ficha se envían **dos correos oficiales de Firebase**: el
   enlace para **definir la contraseña** (el mismo mecanismo de recuperación de
   contraseña) y el de **verificación del correo**. Si falla la ficha, la cuenta
   se elimina (sin huérfanas). Si falla un envío, la ficha queda y el diálogo de
   alta lo indica (cada correo es independiente).
3. Botón **«Enviar bienvenida por WhatsApp»** (diálogo de alta y ficha del
   trabajador): abre `https://wa.me/51<celular>?text=…` con `url_launcher`; el
   administrador pulsa enviar. El mensaje solo dice que revise sus dos correos;
   **no lleva contraseña ni enlaces de activación**. Sin WhatsApp Business ni
   APIs de pago.
4. **«Pendiente de activación»** (lista y ficha) hasta que `usuarios/{uid}.activadoEn`
   existe. Ese campo lo escribe la propia app la **primera vez que el trabajador
   entra con `emailVerified = true`** (las reglas solo lo permiten una vez, con
   hora del servidor, token verificado y perfil activo). Haber enviado el correo
   no activa la cuenta.
5. **Acceso**: dashboard solo con perfil `activo = true` **y** correo verificado.
   Sin verificar se muestra `/verificar-correo` (reenviar verificación, reenviar
   enlace de contraseña, «Ya verifiqué», cerrar sesión). Además las reglas exigen
   `request.auth.token.email_verified` para cualquier dato (solo se puede leer
   el propio perfil para mostrar esa pantalla). Las terminales (cuentas de
   dispositivo) no requieren correo verificado.
6. Después de activada, el trabajador entra con correo y contraseña; no se pide
   otro cambio. El administrador puede **reenviar el enlace de contraseña**
   desde la ficha. Reenviar la *verificación* solo es posible desde la sesión del
   propio trabajador (Firebase lo exige): lo hace en la pantalla de verificación.
7. Duplicados: se comprueba antes (índices de documento y correo, incluso de
   bajas) y Auth rechaza correos repetidos (mensaje claro).

**Correos y diálogo de alta (corrección tras prueba real):**
- Diagnóstico: `sendOobCode` (REST de `sendPasswordResetEmail`) respondió 200 en
  ~0.5–0.8 s desde el equipo de desarrollo; la protección de enumeración de
  correos está activa (`enableImprovedEmailPrivacy: true`), por lo que Firebase
  responde igual exista o no la cuenta: «enviado» solo puede significar
  «solicitud aceptada», nunca «entregado». La lentitud observada es de red del
  dispositivo y la app no tenía tiempo máximo ni indicador, así que el alta
  quedaba esperando sin mostrar el diálogo de WhatsApp.
- `core/async/request_guard.dart`: tiempo máximo (20 s), una solicitud por clave
  y pausa de 60 s tras un éxito; fallo o tiempo agotado permiten reintentar ya.
- `auth/services/email_requester.dart`: contraseña y verificación con mensajes
  que no afirman más de lo confirmado. Lo usan «¿Olvidaste tu contraseña?», la
  pantalla de verificación y «Reenviar enlace» de la ficha.
- Alta: diálogo de progreso (`core/widgets/progress_dialog.dart`); los dos
  correos salen en paralelo con tope de 20 s cada uno. El diálogo final
  («Enviar bienvenida por WhatsApp» y «Finalizar», no se cierra tocando fuera)
  indica qué correo no se confirmó y permite «Reintentar envío» sin crear otra
  cuenta. El botón de WhatsApp sigue también en la ficha.
- `node tools/check_staff_accounts.js` (solo lectura): compara Authentication y
  Firestore (huérfanas, perfiles sin cuenta, correos/documentos, verificación y
  activación) sin mostrar contraseñas ni enlaces.
- Límites de Firebase (Spark): cuota diaria de correos y `too-many-requests`;
  se muestran con mensaje claro.

**Cambio de correo del Superadmin (el actual es ficticio):**
`node tools/change_superadmin_email.js` (simulación) y `--apply`. Pide el nuevo
correo por consola (dos veces), comprueba que no pertenezca a otra cuenta
(Authentication, `usuarios`, índice `correos`), actualiza Authentication
(`emailVerified: false`, misma contraseña/UID) y luego `usuarios/{uid}` +
auditoría + índice de correos en un lote atómico. Si Firestore falla, revierte
Authentication; si tampoco puede, repetir con el mismo correo reanuda lo
pendiente. La lógica pura está en `tools/lib/email_change.js` (pruebas en
`tools/email_change.test.js`). No crea ni borra cuentas. Después: entrar a la
app con el correo nuevo y la misma contraseña, «Reenviar verificación» desde la
pantalla de verificación, abrir el enlace en ese buzón y comprobar con
`node tools/check_superadmin_auth.js` antes de publicar las reglas restrictivas.

**Orden seguro de publicación:** (0) cambiar el correo ficticio por uno real; (1) el Superadmin entra con la app nueva y
verifica su correo con el enlace real de Firebase; (2) `node tools/check_superadmin_auth.js`
(solo lectura) debe decir «Seguro endurecer»; (3) `node tools/complete_superadmin.js --interactive`
(simulación) y luego con `--apply`; (4) `firebase deploy --only firestore`.
Nota: en producción ya hay reglas de Fase 3 publicadas **sin** `email_verified`
(529 líneas); las locales (541) añaden verificación de correo y activación.

**Atención (Superadmin existente):** su correo en Authentication figura
`emailVerified: false`. Al desplegar las reglas nuevas, entrará a la pantalla de
verificación y deberá abrir el enlace que le llegue. Si no puede,
`tools/complete_superadmin.js --verify-email --apply` marca solo ese campo.

##### Error «Sin conexión» al iniciar sesión en Android

Se reprodujo una vez en el equipo físico conectado (Android 16, HyperOS): el
primer inicio tras instalar devolvió `network-request-failed` aunque el DNS
resolvía; el segundo intento llegó a Firebase (respondió credencial inválida,
no un fallo de red) y no volvió a ocurrir. Revisado: `google-services.json`,
`applicationId` y `appId` coinciden; `INTERNET` está en el manifiesto
principal (release incluido; antes solo estaba en debug). Medidas: reintento
automático único del inicio de sesión ante `network-request-failed`; en depuración
se imprime la excepción real (`Auth error: tipo -> detalle`) para distinguir las
causas. Si persiste en otro equipo, revisar: restricciones de la clave de API de
Android (huella SHA-1/paquete) en Google Cloud, permiso de datos/Internet por app
de MIUI/HyperOS, y fecha/hora del dispositivo.

##### Gestión de personal (`features/staff`, pantalla `/app/usuarios`)

- Colección `usuarios/{uid}` ampliada: nombres, apellidos, tipo y número de
  documento (DNI 8 dígitos / CE 9–12 alfanuméricos), correo, celular (9 dígitos,
  +51), celular alternativo opcional, rol, `estado` (activo / suspendido /
  baja), `activo` (derivado: bloquea el acceso), fecha de ingreso, horario.
- Duplicados: índices `documentos/{numero}` y `correos/{email}` creados en el
  mismo lote que el alta y **nunca borrados**, por lo que también detectan a
  personal dado de baja. Documento y correo son inmutables.
- Lista responsiva: búsqueda (nombre, documento, correo, sin tildes), filtros
  por rol y estado, paginación de 20. En la lista el documento y el celular van
  enmascarados; la ficha completa solo la ven admin/superadmin.
- Jerarquía (UI, `StaffPolicy` y reglas): Superadmin asigna admin + roles
  operativos; Admin solo mesero/cocina/cajero; nadie crea superadmins
  desde la app; nadie se administra a sí mismo; un Admin nunca toca a otro Admin.
- Bajas: modal obligatorio (Renuncia / Despido / Suspensión / Otro, motivo
  escrito ≥ 10 caracteres y casilla de confirmación). Baja lógica: `activo=false`
  bloquea el acceso en vivo (la sesión ya escucha el perfil); cuenta e historial
  se conservan. Reactivar también exige motivo.
- Motivos confidenciales en `movimientosPersonal/` (solo lee el Superadmin).
  `usuarios` solo guarda el *tipo* de la última baja.
- Restricciones de recontratación (`restricciones/{documento}`, pantalla
  `/app/restricciones`): solo Superadmin; justificación confidencial en
  `restricciones/{doc}/privado/detalle`, fecha de revisión obligatoria (se marca
  "revisión pendiente" al vencer). **Informativas**: al crear un trabajador con
  documento restringido solo se muestra un aviso, nunca se bloquea.
- Auditoría (`auditoria/`, pantalla `/app/auditoria`, solo Superadmin): quién,
  cuándo, acción, objetivo y nombres de campos cambiados (sin valores ni
  motivos). Las reglas exigen que cada escritura administrativa incluya su
  registro de auditoría en el mismo lote y a nombre de quien escribe; es
  append-only.

##### Asistencia por QR (`features/attendance`)

Flujo (corregido: **ni Mesero ni Cocina generan QR**):

1. **Generadores** — solo Superadmin, Admin y Cajero (`/app/generar-qr`,
   permiso `generateAttendanceQr`): muestran un QR que se renueva solo cada
   30 s (`qrTokens/{id}`, id aleatorio de 128 bits; el QR contiene solo
   `GA1:<id>`). Vigencia 45 s. El documento guarda `generadorUid`,
   `generadorRol` y el nombre de pila. **Generarlo no registra asistencia.**
2. **Escáneres** — Mesero, Cocina y Cajero (`/app/escanear-asistencia`,
   permiso `scanAttendanceQr`, `mobile_scanner`): abren la cámara, leen el QR y
   registran **su propia** entrada o salida. **No hay selección manual**: sin
   jornada abierta es entrada; con jornada abierta, salida. Muestra la
   confirmación con la hora del servidor (Lima) o el motivo del rechazo.
3. **Quién puede escanear qué**: Mesero y Cocina, QR de Superadmin, Admin o
   Cajero. El **Cajero solo QR de Admin o Superadmin** (nunca de otro Cajero).
   Nadie escanea su propio QR. Admin y Superadmin no escanean (están exentos de
   la condición de jornada).
4. **Servidor (reglas)** — lo anterior se exige en `firestore.rules`, no solo
   en la interfaz: escáner con perfil activo y rol permitido; QR de ≤ 45 s;
   generador activo y con el mismo rol; entrada solo con jornada cerrada,
   salida solo con la jornada abierta del mismo registro; `entrada`/`salida` =
   `request.time`; el trabajador solo escribe lo suyo; un mismo QR no encadena
   dos marcaciones seguidas (`estadoAsistencia.tokenId`). Un QR vigente lo
   pueden escanear varias personas (no es de un solo uso por diseño: es el QR de
   la estación; la vigencia corta limita el reenvío de capturas).
5. `/app/mi-asistencia` (todos los roles) ya **no genera QR**: muestra jornada,
   historial, turno y solicitudes de corrección, y enlaza al escáner o al
   generador según el rol.
6. **Terminales**: el sistema antiguo fue retirado por completo (ver arriba). Las
   reglas ya no reconocen ninguna cuenta de dispositivo; los registros
   históricos de asistencia y auditoría no se tocan.

Administración (`/app/asistencia`, admin/superadmin):

- **Hoy**: presentes, puntuales, tardanzas (minutos) y ausencias, según el
  horario asignado y la hora de Lima (turnos nocturnos incluidos).
- **Historial** con filtros (rango, trabajador, tardanzas, regularizadas,
  abiertas).
- **Horarios**: hora de inicio/fin, tolerancia (0–120 min), días y turno
  nocturno (fin ≤ inicio). Se asignan desde la ficha del trabajador.
- **Regularización**: solo Superadmin o Admin autorizado por el Superadmin
  (`puedeRegularizar`); motivo obligatorio, auditoría, nunca sobre uno mismo ni
  sobre jerarquías superiores; no admite fechas futuras.
- **Trabajadores sin celular**: "marcación supervisada" (origen `supervisada`)
  registrada por un responsable con motivo y auditoría.
- **Correcciones**: el trabajador solicita; quien regulariza aprueba/rechaza con
  respuesta (aprobar no modifica horas: se regulariza aparte).
- Sin sanciones ni descuentos automáticos.
- Hora: America/Lima = UTC-5 fijo (Perú no tiene horario de verano); se guardan
  `Timestamp` (UTC) y se convierte para mostrar (`core/time/lima_time.dart`).

Colecciones nuevas: `documentos`, `correos`, `movimientosPersonal`,
`restricciones`, `auditoria`, `horarios`, `terminales`, `qrTokens`,
`asistencias`, `estadoAsistencia`, `correcciones`. Índice compuesto nuevo en
`firestore.indexes.json`: `asistencias(uid ↑, entrada ↓)` (historial del
trabajador).

##### Cambios en código previo (Fases 1–2)

- `PermissionService`/`AppRoute`: permisos y rutas nuevos; la ruta de inicio de
  cada rol no cambia (hay prueba).
- `sessionProvider`: solo el personal con perfil accede; una cuenta sin perfil
  queda en `AccessDenied` (ya no existen sesiones de terminal).
- `AppUser` suma `nombres`, `horarioId`, `puedeRegularizar` (opcionales).
- `firestore.rules`: `usuarios` ya no es "solo lectura"; admite altas y
  ediciones validadas (jerarquía, formatos, unicidad, auditoría). Sigue siendo
  imposible crear superadmins o cambiar el propio rol (pruebas de Fase 2 intactas).
- `AndroidManifest.xml`: permisos `INTERNET` (faltaba en release) y `CAMERA`.
- `pubspec.yaml`: `mobile_scanner`, `qr_flutter`.
- `test/support/fakes.dart`: `FakeAuthRepository` usa `BehaviorSubject` (no
  pierde eventos por temporización).

#### Comandos útiles

- Ejecutar: `flutter run -d chrome`
- Desplegar reglas: `firebase deploy --only firestore`
- Pruebas de reglas: `cd tools && npm run test:rules`
- Nuevo Superadmin: definir `GOOGLE_APPLICATION_CREDENTIALS` con la ruta de la
  clave y ejecutar `node tools/create_superadmin.js`

#### Problemas / pendientes

- El envío real del correo de recuperación de contraseña solo se probó con un
  repositorio simulado; probarlo manualmente con un correo real.
- Solo se ha ejecutado en web; comprobar manualmente en Android.
- Alta de personal: ahora se hace desde la app con una instancia secundaria de
  Auth (ver Fase 3). `StaffProvisioningService` (contrato de Fase 2) queda sin
  uso; puede eliminarse o sustituirse por Cloud Functions si se activa Blaze.
- Revisar la plantilla del correo de restablecimiento en la consola de Firebase
  (idioma y remitente).
- Recomendado: rotar la clave de servicio si se comparte o se sospecha
  exposición.

#### Pendientes de la Fase 3 (no hechos / por verificar)

1. **Desplegar** reglas e índices (no se desplegó nada; requiere tu
   autorización): `firebase deploy --only firestore`. Hasta entonces, contra
   Firebase real siguen las reglas de la Fase 2 y las pantallas nuevas fallarán
   por permisos. Después, ampliar `tools/verify_live.js` con casos de Fase 3 y
   probar a mano.
2. **No se probó contra Firebase real ni en un Android físico**: cámara,
   permiso de cámara, lectura de un QR real, creación de cuentas por instancia
   secundaria y envío del correo de contraseña. Solo hay pruebas unitarias, de
   widgets y de reglas con emulador; el APK debug compila.
3. Completar la ficha del Superadmin existente con
   `tools/complete_superadmin.js` (simulación por defecto; `--apply` escribe;
   conserva UID, correo, rol y `activo`). Requiere nombres, apellidos, tipo y
   número de documento y celular reales.
4. Probar en dispositivo real el flujo completo de activación (llegada de los
   dos correos, plantilla en español en la consola de Auth —no modificada—,
   apertura de WhatsApp). No se sabe con certeza si el enlace de contraseña
   también marca el correo como verificado; por eso se envían ambos correos.
   Sin rate limiting ni App Check; sin Cloud Functions (ver limitaciones).
5. Una terminal sin conexión no puede marcar (no hay cola offline, por diseño:
   no se aceptan marcaciones sin validar).
6. Aprobar una solicitud de corrección no regulariza automáticamente.
7. Editar documento/correo de un trabajador no está soportado (índices de
   unicidad inmutables); requeriría un flujo propio del Superadmin.

#### Pendientes de producto

Lógica de pedidos, inventario, reportes, carta digital real, alta de personal
desde la app.


#### Simulación de purga de terminales (2026-11-27)

Herramienta `tools/purge_terminals_dryrun.js` (+ `tools/lib/terminal_purge_plan.js`, `tools/terminal_purge_plan.test.js`): solo lectura y único modo. Se usó antes de la purga real (ver más abajo).

Respaldo y reverificación previos a la purga: `tools/prepare_purge_backup.js` (+ `tools/lib/terminal_purge_backup.js`), solo lectura. Se usó antes de la purga real.

Purga real de terminales: ejecutor `tools/execute_terminal_purge.js` (+ `tools/lib/terminal_purge_exec.js`) implementado con protecciones y probado en emulador; **ejecutado el 2026-11-27: 38 de 38 elementos eliminados** y datos protegidos intactos (ver Anexo F).

#### Revisión final de reglas de Firestore (2026-11-27)

Revisión posterior a la purga de terminales. **No se desplegó nada, no hubo commit ni push.**

**Local vs. publicado** (conjunto de reglas publicado `4fbf23ab-…`, actualizado el 2026-11-27 15:16 UTC, leído por la API de Firebase Rules en solo lectura): la única diferencia es el retiro del sistema de terminales. Las reglas publicadas aún tienen `isTerminal()`, la condición `!exists(terminales/{uid})` en la creación de perfiles y las colecciones `terminales`, `solicitudesEliminacionTerminal`, `terminalClaves` y `terminalPruebas`. Las locales no contienen nada de eso (solo un comentario explicativo); lo no declarado cae en la regla final `{document=**} → false`. El resto (≈1400 líneas) es idéntico.

**Datos en vivo:** `listCollectionIds` sobre `la-granja-azul-app` devuelve solo `asistencias, auditoria, cajaActiva, cajas, carta, categorias, correos, descuentosInventario, documentos, estadoAsistencia, mesas, pagos, pedidos, qrTokens, usuarios`. No existe ninguna colección de terminales.

**Pruebas (emulador Firestore + Auth, `npm run test:rules` en `tools/`, una sola corrida completa):** 556 pruebas, 553 correctas y 3 fallidas. Las 3 fallas eran de aislamiento de `tools/terminal_purge_plan.test.js` (no de las reglas): `terminal_purge_exec.test.js`, que corre antes, deja cuentas y documentos en los emuladores compartidos y la prueba de la simulación sembraba sobre ellos (`auth/uid-already-exists`, 33≠35 documentos, `qrTokens` no encontrado). Se corrigió añadiendo una limpieza (`wipe()`, solo emuladores) al inicio de su `seed()`, igual que ya hacía el otro archivo. Se volvieron a correr únicamente esos dos archivos: 13/13 correctas. Las otras 543 pruebas no se repitieron.

Cobertura de reglas por área (todas correctas): autenticación, perfiles, roles y matriz de permisos (`permissions`, `personal`, `email_change`), asistencia QR (`asistencia`: generación, escaneo, rol del escáner, QR propio/vencido, duplicados, hora del servidor, regularización y que las cuentas de terminal restantes no puedan marcar, generar QR ni leer), carta, categorías y mesas (`rules`), pedidos y cocina (`orders`, `descuento`), reservaciones, caja (`caja`), inventario y costos (`inventario`, `utensilios`) y reportes.

**Pendientes:** desplegar `firestore.rules` (requiere autorización del propietario). Tras desplegar, los clientes antiguos que aún usaran terminales quedarán sin acceso (ya sin cuentas ni datos).

**Corrida final (2026-11-27, tras la corrección):** `npm run test:rules` completo, una sola vez: 556 pruebas, **556 correctas, 0 fallidas, 0 omitidas** (86,6 s). Las reglas no se modificaron en esta revisión. Estado: listo para desplegar, a la espera de autorización del propietario.

**Despliegue (2026-11-27, 18:05 UTC):** autorizado por el propietario. `firebase deploy --only firestore:rules --project la-granja-azul-app`: compilación correcta (2 avisos de variables sin usar, líneas 151 y 600, sin efecto) y `released rules firestore.rules to cloud.firestore`. Conjunto publicado `548e7660-39ad-4bdb-9419-7507925e1bc5`; el anterior era `4fbf23ab-…`. Verificación posterior: el texto publicado es idéntico al local y su única mención de terminales es un comentario. No se desplegó Hosting, Functions ni otros recursos.


#### Fase 1 del plan de rúbrica — arquitectura, POO y documentación (2026-11-28)

Sin commit, push ni despliegue; no se tocaron datos ni reglas de Firebase. Los cambios locales de otros trabajos se conservaron.

**Hecho**
- §5: MVVM por módulo con correspondencia a carpetas, tabla SOLID, matriz de patrones y de pilares de POO con clases y archivos reales; declara lo que no existe (Decorator, BLoC…) y el estado parcial de la migración.
- ViewModels de acciones (la Vista deja de llamar al servicio; lógica sin cambios): `inventory/controllers/inventory_actions.dart` (compra, receta, alta/edición de insumo con foto y refresco) y `reservations/controllers/reservation_actions.dart` (crear/editar reservación). Usados por `inventory_dialogs.dart`, `supply_dialog.dart` y `reservation_editor.dart`. Misma búsqueda `ref.read(…Service…Provider)` en `screens/` y `widgets/`: 15 → 11.
- Documentación `///` de 7 servicios (`Cash`, `Inventory`, `Menu`, `Order`, `Reservation`, `Table`, `Utensil`) y 10 contratos de repositorio.
- Pruebas nuevas: `test/features/view_model_actions_test.dart` (4: sin sesión no se compra/receta/reserva; la foto del insumo se guarda, se quita o no se toca).

**Validación**
- `flutter analyze lib test`: 0 errores; 12 avisos preexistentes (curly braces, `prefer_initializing_formals` y 3 imports sin usar de `orders/models/order_item.dart` en `cashier/`, de trabajo ajeno; no se tocaron).
- Pruebas ejecutadas solo sobre lo afectado: `view_model_actions_test`, `inventory_test`, `reservations_test`, `supply_barcode_test`, `supply_picker_test`, `dish_photos_test`: aprobadas (la última corrida de 5 archivos: 96 pruebas; `dish_photos_test` + los anteriores: 109). No se repitió la suite completa.

**Limitaciones**
- `dart doc` **no se pudo generar**: falla dentro de dartdoc 9.0.6 (`RangeError` en `_stripDocImports` al precalcular documentación local). No se investigó la causa; sin salida HTML.
- Migración parcial: siguen con llamadas directas al servicio `attendance_admin_screen`, `kitchen_screen`, `reservations_screen`, `restrictions_screen`, `tables_screen`, `users_screen`, `staff_detail_sheet`, `menu_editor`, `item_editor` y otras acciones de `inventory_dialogs.dart`.
- No se dividieron archivos grandes (`inventory_dialogs.dart`, `attendance_map_screen.dart`…): están con cambios sin confirmar de otros trabajos y la división no aporta comportamiento.
- No se introdujo ningún `mixin`: se evaluó y no hay un candidato que no obligue a tocar muchos formularios (razones en §5).


#### Fase 2 del plan de rúbrica — SQLite (Drift), caché de la carta y sincronización (2026-11-28)

Sin commit, push ni despliegue; no se tocaron datos ni reglas de Firebase; sin Cloud Functions ni Blaze. Diseño completo en §5 §8.

**Implementado**
- Base SQLite con **Drift** (`lib/core/local/`): tablas `cached_categories`, `cached_dishes` (FK con `ON DELETE CASCADE` e índice por categoría) y `sync_states`; claves foráneas activadas por conexión; estrategia de migraciones por pasos (hoy solo existe la versión 1).
- Caché de la carta (`CachedMenuRepository`, decorador de `MenuRepository`, inyectado en `main.dart`): guarda cada envío de Firestore en una transacción, sirve la última copia sin conexión, se actualiza al volver Firestore, marca copias de más de 24 h como desactualizadas y avisa en pantalla (`MenuAsyncView`, solo cuando se muestra la copia). Rechaza escrituras con fecha anterior a la guardada y envíos vacíos sobre una copia con datos.
- `main.dart`: `persistenceEnabled: true` explícito de Firestore en Android y Windows (no en web).
- Web: `web/sqlite3.wasm` y `web/drift_worker.js` (copias de los binarios oficiales, versiones indicadas en §5).
- Dependencias: `drift`, `drift_flutter`; desarrollo: `drift_dev`, `build_runner`. `drift_flutter` arrastra `sqlite3_flutter_libs` y `sqlcipher_flutter_libs` (paquetes «+eol», sin uso real).

**Pruebas (resultados reales de esta sesión)**
- Nuevas, todas aprobadas: `test/core/app_database_test.dart` (14: SQLite disponible en Windows, creación, índices, versión, claves foráneas, insertar/consultar/actualizar/borrar, cascada, transacción fallida, persistencia al cerrar y reabrir un archivo, migraciones v1→v2, saltos de varias versiones, paso ausente, base nueva); `test/features/menu_cache_test.dart` (21: almacén y repositorio; sin conexión, recuperación, duplicados, conflictos de fecha, envío vacío, error de Firestore con y sin copia, SQLite roto, copia desactualizada); `test/features/menu_cache_banner_test.dart` (3).
- Regresión sobre lo afectado (246 pruebas en 11 archivos: `test/core`, `menu_test`, `dish_photos_test`, `mesas_pedidos_ampliado_test`, `orders_test`, `inventory_test`, `supply_barcode_test`, `login_flow_test`, `settings_test` y las nuevas): todas aprobadas. No se repitió la suite completa.
- Compilación: `flutter build web --release` correcto; `flutter build apk --debug` correcto (incluye `libsqlite3.so`); `flutter build windows --debug` correcto (incluye `sqlite3.dll`).
- `flutter analyze lib test`: 0 errores; 17 avisos (3 imports sin usar de trabajo ajeno en `cashier/`, 10 de estilo preexistentes y 2 `prefer_initializing_formals` en `cached_menu_repository.dart`, mismo patrón que `product_lookup.dart`).

**No verificado (requiere dispositivos o navegador)**
- Ejecución real en Android, Windows (app compilada) y navegador; persistencia de SQLite en web entre sesiones; comportamiento sin conexión real con Firestore (persistencia del SDK incluida); respuesta de la pantalla en modo avión.
- La prueba «compatibilidad de plataformas» automatizada solo cubre Windows (VM de pruebas); Android y web están acreditados únicamente por la compilación.

**Limitaciones**
- Solo se cachea la carta; fotos de platos (bytes en Firestore) y el resto de módulos no. Inventario, caja, pagos y pedidos siguen exigiendo conexión, por diseño.
- El guardado de platos/categorías sin conexión depende de la cola del SDK de Firestore, no de SQLite.
- La protección contra datos antiguos usa el reloj del dispositivo.
- Un plato sin su categoría en el mismo envío no se guarda.
- Sin migraciones reales todavía: solo el mecanismo, probado con pasos de prueba.
- `docs/MANUAL_DE_USUARIO.md` no se actualizó con el aviso de carta guardada.


#### Cierre técnico de la Fase 2 (2026-11-28)

Sin commit, push ni despliegue; sin cambios en reglas ni datos de Firebase. Detalle técnico y tabla de verificación: §5 §8.

**Correcciones**
- **Platos sin categoría (A):** causa = las instantáneas de platos y categorías de Firestore son independientes y la clave foránea exige la categoría. Ahora se conserva la copia anterior del plato hasta que llega un envío consistente (que se emite solo); no se inventan categorías. Limitación: un plato con categoría inexistente de forma permanente no se guardaría (no debería ocurrir: las categorías no se pueden borrar).
- **Reloj del dispositivo (B):** se **eliminó** el rechazo de envíos por fecha (un reloj atrasado podía descartar datos válidos y la carta de Firestore no tiene marca de tiempo propia). El orden lo dan el procesamiento en serie y Firestore; `syncedAt` solo informa la antigüedad. Riesgo residual documentado (dos pestañas web).
- **Listas vacías (error real hallado en la verificación en Windows):** categorías vacías con platos anteriores borraban todos los platos en cascada. Corregido y con prueba de regresión.
- **Web (C):** verificada la ejecución real de SQLite WASM en Chrome headless: inicializa, crea y consulta, y conserva los datos entre sesiones (IndexedDB). No basta la compilación; se ejecutó `tool/sqlite_probe.dart`.
- **Manual (D):** `docs/MANUAL_DE_USUARIO.md` §7.1.3 explica el aviso de carta guardada y la copia desactualizada. El `.docx` **no se regeneró**.
- **Paquetes «+eol»:** revisados; son vacíos y obligatorios mientras se use `drift_flutter`; se mantienen.

**Archivos de este cierre:** `lib/features/menu/repositories/menu_local_store.dart`, `cached_menu_repository.dart`, `test/features/menu_cache_test.dart`, `tool/sqlite_probe.dart` (nuevo), `docs/MANUAL_DE_USUARIO.md`, §5, este archivo, Anexo G y `README.md`.

**Pruebas automatizadas:** `menu_cache_test` (ahora 25 pruebas; se reemplazaron 2 de «datos antiguos» por 3 de reloj/orden, y se añadieron 3: plato huérfano con copia previa, categoría nueva que llega después, listas vacías por separado), `menu_cache_banner_test` (3) y `app_database_test` (14): 42 aprobadas. No se repitieron las 246 de regresión previas, cuyo código no cambió. `flutter analyze lib test tool`: 0 errores, 14 avisos (3 imports sin usar de trabajo ajeno, 2 del patrón `prefer_initializing_formals` ya existente en `product_lookup.dart` y 2 equivalentes en `cached_menu_repository.dart` —no aplicable a parámetros con nombre—, 7 de estilo previos).

**Verificación real (herramienta `tool/sqlite_probe.dart`, origen de Firestore simulado):** Windows, Android 15 en emulador y Chrome headless, dos corridas cada uno: aprobadas con persistencia entre cierres (ver tabla en §5).

**Pendiente (no realizado):** dispositivo Android físico; navegadores de usuario y modo privado; carta real con Firestore y modo avión real (incluida la persistencia del SDK de Firestore); la pantalla con el aviso en dispositivo (solo pruebas de widget); regenerar el `.docx` del manual.

#### Fase 3 del plan de rúbrica — internacionalización (2026-11-29)

Se usó el sistema existente (ARB en `lib/l10n`, `l10n.yaml`, `context.l10n`, selector en
Configuración). No se reconstruyó nada ni se tocó la lógica de negocio, permisos, reglas ni datos.

**Mecanismo nuevo para código sin `BuildContext`:** `lib/core/l10n/current_l10n.dart`
(`currentL10n`/`setCurrentL10n`). `GranjaAzulApp` lo actualiza en el `builder` del `MaterialApp`
cada vez que cambia el idioma; antes de montar la app y en pruebas unitarias vale español.
Lo usan `Validators`, `ErrorMapper`, los `AppFailure` de servicios y repositorios, los mensajes
de `ScanResult`, las etiquetas `label` de 15 enumerados y `LimaTime`.

| Medida | Antes | Después |
|---|---|---|
| Claves en cada ARB (es / en) | 110 / 110 | **746 / 746** (+636) |
| Archivos de `lib/` que consumen traducciones | 12 | **95** |
| Referencias a `context.l10n.*`/`currentL10n.*` | — | **809** |
| Literales candidatos sin migrar (inventario heurístico, ver nota) | 1 432 | **605** (−58 %) |

Nota: el inventario cuenta literales con un script (`Text('…')`, `label:`, `title:`, `AppFailure(`…);
incluye algunas cadenas que no son de interfaz y omite las que se arman con expresiones, así que
es una referencia para comparar antes/después, **no** un porcentaje de cobertura exacto.

**Qué se migró:** Dashboard, asistencia (admin, mapa, QR, mi asistencia, diálogos), personal y
restricciones, caja y ventas, pedidos, mesas, reservaciones, cocina, carta pública y de
administración (incl. aviso de carta guardada de la Fase 2), insumos, compras/proveedores,
utensilios, reportes (títulos, cabeceras y estados vacíos), auditoría, roles. Validadores
(`Validators`), mensajes de Firebase (`ErrorMapper`) y de servicios, etiquetas de estados, métodos
de pago, unidades, periodos y módulos. Fechas y horas: en inglés 12 h y «Nov 29, 2026 2:30 PM»; en
español se conserva 24 h y `aaaa-mm-dd`. Las claves internas (`dateKey`), nombres de colección y
campos de Firestore, rutas y permisos **no** cambian.

**Herramienta:** la migración se hizo con scripts de un solo uso (fuera del repo) y se revisó con
`dart analyze`; las traducciones al inglés se redactaron a mano.

**Pruebas nuevas:** `test/core/i18n_resources_test.dart` (5: mismas claves en es/en, sin claves
duplicadas, sin textos vacíos y con los mismos marcadores, marcadores declarados, el código no
referencia claves inexistentes) y `test/features/i18n_behavior_test.dart` (11: validadores, errores,
enumerados, fechas, aviso de carta guardada y Dashboard completo en inglés y en español). El
cambio de idioma en caliente y su persistencia ya estaban cubiertos en `settings_test.dart`.

**Resultados:** `flutter test`: **619 pruebas, 618 pasan, 1 falla**
(`session_and_reset_test.dart › sesión persistida: entra directo al dashboard`). Esa prueba busca
«Roles y permisos» en el menú lateral, que ahora está agrupado en secciones plegadas
(`lib/core/shell/nav_sidebar.dart`, trabajo local sin confirmar que esta fase no modificó); no se
comprobó contra una copia limpia, así que es una conclusión por inspección, no medida.
`flutter analyze lib test tool`: **0 errores, 7 avisos** (eran 14): 3 imports sin uso en `cashier`
y 4 `prefer_initializing_formals` ya existentes.

**Limitaciones:** (1) quedan los pendientes descritos en el README; (2) los mensajes de error ya
generados no cambian de idioma retroactivamente (se traducen al producirse); (3) los importes no
usan separador de miles ni cambian de formato por idioma (solo la moneda elegida); (4) los plurales
son texto fijo («plato(s)»), no ICU; (5) no se verificó visualmente cada pantalla en inglés en
Android/Windows/Web: solo pruebas automáticas.

##### Cierre de la Fase 3 (2026-11-29)

**Prueba fallida:** `session_and_reset_test › sesión persistida…` buscaba «Roles y permisos» en
el menú, ahora agrupado en secciones plegables (`nav_sidebar.dart`, trabajo local ajeno a i18n).
La navegación es correcta; se adaptó la prueba (abre «Personal y permisos» y comprueba que el
ítem aparece). No se tocaron permisos ni reglas de acceso.

**Migración:** ARB 746 → **1 001 claves** (es = en); 112 archivos consumen traducciones, ≈1 125
referencias. Se migraron reportes, detalle de pedido, resumen de mesas, insumos/recetas/compras,
caja, cocina, asistencia, roles/usuarios, identidad, lector de códigos de barras, diálogos de
staff y enumerados (`UserRole`, `OrderStatus`, `MovementKind`, etc.; los valores guardados no
cambian). Candidatos heurísticos: 1 432 → 605 → **285**. Clasificación de los restantes (por
inspección de la lista, aproximada): fragmentos de frases ya migradas o formato (`padLeft`,
`${…}`), identificadores y rutas (`AppRoute` crudo), cadenas técnicas/depuración (PRAGMA, cabeceras,
`Auth error`), datos dinámicos de Firestore, y unas decenas de mensajes de servicios/diálogos de
`staff`/`product_lookup`/`frankfurter_client` aún en español. **Esto no es un porcentaje de
cobertura exacto.**

**Formatos:** `MoneyFormatter` usa `NumberFormat` (miles y decimales por país: Perú y EE. UU.
«1,234.50»; zona euro «1.234,50»); plurales ICU en reportes, mesas, reservas, caja, asistencia e
insumos; horas y fechas en inglés con AM/PM. Solo cambia la presentación.

**`currentL10n`:** estado global fijado en el `builder` de `GranjaAzulApp`; los mensajes nuevos
usan el idioma actual; los ya generados conservan el de su creación (documentado, aceptado).

**Pruebas:** `flutter test` completo: **633 pasan, 0 fallan** (nuevo
`test/features/i18n_formats_test.dart`: plurales, formatos, mensajes, dashboard en inglés en tres
tamaños). `flutter analyze lib test tool`: 0 errores, 7 avisos preexistentes (imports sin uso de
otros archivos de `cashier`, `prefer_initializing_formals`).

**Validación visual:** NO realizada en Android, Windows ni Web; solo pruebas de widgets
automáticas. Pendiente revisar a ojo Cocina, Caja, Inventario, Compras, Reservaciones, Reportes
y Carta pública en es/en.

##### Segundo cierre de la Fase 3 (2026-11-29)

- **Mensajes migrados:** `product_lookup` (`LookupIssue` pasó a getter localizado), `consumption_planner`
  (stock insuficiente), `email_requester`, `whatsapp_invite`, `staff_validator`, `frankfurter_client`.
  ARB: 1 001 → **1 017 claves** (es = en). Candidatos heurísticos: 285 → **264**.
- **`soles()` y `Qty.format`:** usan `currentNumberLocale` (nuevo en `current_l10n.dart`, fijado por
  `GranjaAzulApp`). Mismo valor guardado y mismos cálculos; solo cambia el separador. `Qty.parse`
  ya aceptaba coma y punto, así que el ida y vuelta se mantiene (probado).
- **Protección del trabajo local:** antes de editar se guardó `git diff` completo (1,2 MB) en el
  directorio temporal de la sesión; no se descartó ni restauró nada. `git status`: 162 archivos
  (160 al inicio; los 2 nuevos son tests/archivos de esta fase y compilaciones).
- **Validación visual real:** *Windows (release):* se compiló, se ejecutó y se capturó la pantalla:
  el Dashboard en español con sesión persistida se ve sin desbordes ni textos cortados salvo
  etiquetas del menú con elipsis («Inventario y abastec…», diseño ya existente). No se navegó
  ni se cambió el idioma a inglés para no escribir preferencias en la cuenta real de Firebase.
  *Web:* `flutter build web` correcto; la captura con Chrome headless salió en blanco (sin GPU),
  así que **no hay validación visual de Web**. *Android:* sin emulador ni dispositivo: **no
  validado**. Cocina, Caja, Inventario, Compras, Reservaciones, Reportes y Carta pública **no se
  revisaron a ojo**. Como sustituto parcial se reejecutaron temporalmente (copias ya borradas) las
  pruebas existentes de esas siete pantallas con locale inglés/español a 360×740 y 1400×900: **no
  apareció ningún «RenderFlex overflowed»**, pero ~66 de 324 casos fallaron por motivos del
  arnés (textos en español buscados en inglés, toques fuera de pantalla), por lo que la cobertura
  es parcial y no equivale a una revisión visual.
- **Resultados:** `flutter test` completo: **636 pasan, 0 fallan**; `flutter analyze lib test tool`:
  0 errores, 8 avisos (3 imports sin uso en `cashier` y 4 `prefer_initializing_formals`
  preexistentes; 1 import sin uso en mi test, ya eliminado).
- **Pendiente:** revisión visual en dispositivo/emulador Android y en navegador real; mensajes de
  repositorios de Firestore y diálogos de `staff` aún en español.

#### Fase 4 — Accesibilidad y UX (2026-11-29)

**Protección:** antes de editar se guardó `git diff` completo en el directorio temporal; no se
descartó nada. Sin cambios de lógica, roles, permisos, reglas ni datos de Firebase; sin
dependencias nuevas.

**Criterios revisados (WCAG 2.2 AA, por pruebas automáticas):** 1.4.3 contraste de texto, 1.4.11
contraste de componentes, 1.4.4 escalado de texto (x1,5 y x2), 2.5.8 tamaño de objetivo, 4.1.2
nombre/rol/valor (Semantics), 2.1.1 teclado.

**Problemas encontrados y corregidos:**
- Contraste: texto secundario claro 4,39:1 (→ 5,3:1, `inkMuted` `#56677E`); borde de campos
  1,48:1 claro y 1,95:1 oscuro (→ 3,5:1 y 3,8:1); botón primario oscuro con blanco 4,01:1
  (→ 4,66:1, azul oscuro `#3570DC`). Cambio mínimo y dentro de la paleta azul/blanca.
- Desbordes con texto x2: barra superior móvil (alto fijo de 40), cabecera de «Mesas» (fila con
  botones), tarjeta de pedido de Caja (total + botón), fila de tasas de cambio en Configuración y
  `PanelCard` con acciones. Nuevo `HeaderWithActions` (fila en escritorio, columna en celular o con
  texto grande), `Flexible` en `PanelCard`/tasas y tarjeta de Caja en dos líneas en celular.
- Semantics: `StatCard` se lee como «etiqueta valor»; `FilterPill` y elementos del menú lateral
  anuncian botón/seleccionado (los grupos, plegado/desplegado); marcadores del mapa de asistencia
  son botones con etiqueta; `InfoBanner` de error es región en vivo; iconos decorativos excluidos;
  títulos como encabezados; indicadores de carga con etiqueta «Cargando».
- Teclado: Enter/Tab en acceso (`textInputAction`); etiqueta completa del menú lateral como
  tooltip (hay etiquetas truncadas con elipsis). Se respeta `disableAnimations` (ya existía).

**Pruebas nuevas:** `test/a11y/contrast_test.dart` (35: pares texto/fondo, estados, bordes,
claro y oscuro) y `test/a11y/accessibility_test.dart` (24: guías de Flutter `androidTapTarget`,
`iOSTapTarget`, `labeledTapTarget` y `textContrast` sobre acceso y Dashboard; Dashboard x1,5 y x2
en celular/tablet/escritorio y es/en; semántica; adaptación de `HeaderWithActions`; Tab entre
campos). Además se reejecutaron temporalmente (copias ya borradas) las pruebas de Cocina, Caja,
Inventario, Reservaciones, Reportes, Carta, Utensilios, Pedidos, Personal, Roles, Mesas, Asistencia
y Configuración con texto x2 a 360×740 y x1,5 a 800×1100: tras las correcciones, **0 desbordes**
(esas copias tienen fallos de arnés ajenos a la UI, así que es cobertura parcial).

**Resultados:** `flutter test` completo: **695 pasan, 0 fallan**; `flutter analyze lib test tool`:
0 errores, 7 avisos preexistentes.

**Plataformas realmente verificadas:** Windows (release): compilado, ejecutado y capturado con la
paleta nueva; Dashboard en español sin desbordes visibles, con etiquetas del menú truncadas. Web:
solo compilación y pruebas de widgets (la captura headless salió en blanco). Android: no verificado
(sin emulador). Lectores de pantalla reales (TalkBack, NVDA, Narrador): **no probados**; solo se
comprobó el árbol de Semantics por pruebas.

**Pendientes y limitaciones:** revisión manual con lector de pantalla; modo oscuro y pantallas
internas (Cocina, Caja, Inventario…) sin revisión visual en dispositivo; chips/píldoras con
altura ~38 px (cumplen 2.5.8, 24 px, pero no el 44–48 px recomendado); contraste de texto azul
sobre fondo oscuro usa `blueDark` (el `blue` oscuro cumple 3:1 solo para iconos/controles);
etiquetas del menú lateral truncadas en ventanas estrechas.

#### Fase 5 — Calidad y automatización (2026-11-29)

**Protección:** `git diff` completo guardado en el directorio temporal antes de empezar; no se
descartó nada. Sin cambios de reglas de Firestore, permisos, autenticación ni datos.

**Cobertura medida** (`flutter test --coverage`, líneas, sin código generado de l10n/Drift ni
`firebase_options.dart`; script `tool/coverage_check.dart`):

| Momento | Líneas cubiertas | Archivos en el informe |
|---|---|---|
| Inicio de la fase (695 pruebas) | 8 224 / 11 150 = **73,8 %** | 183 |
| Final (716 pruebas) | 8 758 / 11 159 = **78,5 %** | 183 |

Salvedad importante: el informe solo incluye los archivos que alguna prueba llega a cargar. **33
archivos (3 687 líneas físicas) no los carga ninguna prueba**: casi todos son las implementaciones
de Firestore (`firestore_*_repository.dart`, cuentas de personal), `main.dart` y configuración.
Esos se cubren con las pruebas de reglas del emulador (`tools/*.rules.test.js`, no medidas en
porcentaje) y con comprobaciones manuales, así que el 78,5 % **no** es la cobertura de todo el código.
Módulos con menor cobertura al final: `core/local` 42,9 %, `features/audit` 50,0 %,
`features/attendance` 55,1 % (pantallas del mapa, QR y diálogos de horario/regularización),
`features/utensils` 60,3 %, `features/users` 66,5 %, `features/admin` 67,9 %. Antes de la fase:
`audit` 2,6 %, `users` 9,0 %, `attendance` 46,0 %, `cashier` 55,8 %, `staff` 60,8 %.

**Pruebas nuevas (21, solo donde no había cobertura):**
- `cash_dialogs_test.dart` (8): movimientos manuales y cierre de caja (validación, centavos
  enviados, rechazo del servicio, faltante/sobrante, nota obligatoria si no cuadra).
- `staff_screens_test.dart` (7): auditoría (vacío, lista, error) y personal (lista, acciones por
  rol, un admin no puede modificar a un superadmin, interruptor de regularización solo del
  superadmin).
- `attendance_admin_screen_test.dart` (6): pestañas, correcciones sin permiso, aprobación con
  respuesta, respuesta corta rechazada, cancelar.
Clasificación: son pruebas de **widget con repositorios en memoria** (integración de pantalla,
servicio y permisos); no hay pruebas de integración contra Firebase real ni en dispositivo.

**Errores reales encontrados y corregidos:**
1. `AttendanceAdminScreen`: el `TextEditingController` de la respuesta a correcciones se liberaba
   al volver de `showDialog`, mientras la animación de cierre aún lo usaba («used after being
   disposed»). Ahora lo gestiona un `StatefulWidget` (`_ReplyDialog`).
2. Tarjeta de resumen de asistencia (`_Stat`): la fila desbordaba (42 px) con etiquetas largas;
   ahora el texto está en `Expanded`.
3. Tres imports sin uso en `cashier` (avisos de `analyze`).

**Automatización:**
- `.github/workflows/ci.yml` (GitHub Actions, gratuito, sin credenciales): `flutter analyze lib test
  tool --no-fatal-infos`, `flutter test --coverage`, umbral de cobertura (`tool/coverage_check.dart`,
  70 %), `flutter build web`, y un trabajo aparte que ejecuta las reglas de Firestore con el
  emulador (Java + `firebase-tools`). **El flujo no se ha ejecutado en GitHub** (no hay
  repositorio remoto accesible desde aquí): solo se validó localmente cada paso equivalente.
- `tool/coverage_check.dart`: calcula la cobertura y falla bajo el umbral.
- Android no se compila en CI (requiere SDK y firmas); queda como comprobación manual.

**Resultados:** `flutter test --coverage` completo (una vez): **716 pasan, 0 fallan**;
`flutter analyze lib test tool`: 0 errores, 0 advertencias, 4 `info`
(`prefer_initializing_formals`, ya existentes, por eso el CI usa `--no-fatal-infos`).

**Pendientes y limitaciones:** pruebas de integración con el emulador de Firebase desde Dart
(hoy solo las de reglas en Node); cobertura de `attendance` (mapa, QR, diálogos de horario y
regularización), `utensils` y `core/local`; sincronización/concurrencia verificadas solo con
fakes y con las reglas del emulador (no con dos dispositivos reales); sin pruebas en
dispositivos físicos; textos `objetivo`/`campos` de la pantalla de auditoría siguen en español.

### Arquitectura y documentación técnica (Fase 1 del plan de rúbrica, 2026-11-28)

§5 describe la arquitectura real (MVVM con Riverpod por módulo, SOLID, patrones y POO con archivos y clases). Nuevos ViewModels de acciones: `InventoryActions` y `ReservationActions`. Pendiente: migrar el resto de pantallas y que `dart doc` funcione (hoy falla en dartdoc). Detalle y pruebas: Anexo C.

### Base de datos local SQLite y caché de la carta (Fase 2 del plan de rúbrica, 2026-11-28)

La carta (categorías y platos) se guarda en **SQLite con Drift** y se muestra sin conexión con la última copia, con aviso en pantalla (y de si está desactualizada, pasadas 24 h). Firestore sigue siendo la fuente de verdad y no se sincroniza nada hacia él desde SQLite. Android y Windows usan SQLite nativo; web usa SQLite WebAssembly (`web/sqlite3.wasm`, `web/drift_worker.js`). Tras cambiar tablas: `dart run build_runner build --delete-conflicting-outputs`. Detalle, esquema, migraciones y limitaciones: §5 §8 y Anexo C. **Verificado ejecutando la app de verificación** (`tool/sqlite_probe.dart`, Firestore simulado, 2 corridas): Windows, emulador Android 15 y Chrome headless; los datos persisten entre cierres. **Pendiente:** dispositivo Android físico, Firestore real y modo avión real. Aviso explicado en `docs/MANUAL_DE_USUARIO.md` §7.1.3.

---

## Anexo D. Fases históricas 4 y 5: carta, mesas y pedidos

> Procedente de `FASE_4.md` y `FASE_5.md`. La numeración es la histórica del proyecto y no coincide con las fases del plan de la rúbrica.


### Fase 4: categorías, platos y carta digital

#### Cambios y responsabilidades

- `lib/features/menu/models/`: `MenuCategory` y `Dish`, datos y serialización.
- `repositories/`: contrato `MenuRepository` e implementación Firestore. Solo esta implementación consulta Firebase.
- `services/menu_service.dart`: validación compartida entre formularios y escrituras; normalización de textos.
- `controllers/menu_providers.dart`: inyección del repositorio y servicio; combinación de listeners de categorías/platos con Riverpod. Proveedor autoDispose para liberar suscripciones al abandonar las pantallas.
- `widgets/`: formulario de edición, imagen con carga/fallback y estados asíncronos reutilizables.
- `screens/`: administración protegida y carta pública agrupada por categorías, precio en soles y disponibilidad.
- `lib/main.dart`: únicamente registra la implementación del repositorio.
- `lib/core/config/firestore_paths.dart`: nueva colección `categorias`.
- `firestore.rules`: permisos y validación de esquema, tipos, límites y referencia de categoría.
- `test/features/menu_test.dart` y `tools/rules.test.js`: pruebas de fase 4 y seguridad.
- `firebase.test.json` y `tools/package.json`: ejecución aislada de reglas con proyecto demo y puerto 8180; la configuración Firebase de la aplicación permanece intacta.

Se conservan las rutas existentes `/carta` y la ruta administrativa de carta definida en AppRoute, el shell y la matriz de permisos. No se implementan pedidos, carrito, pagos ni fases posteriores.

#### Datos y política de desactivación

`categorias/{id}`: `nombre` (string, hasta 120 caracteres), `activo` (bool).
`carta/{id}`: `nombre` (string, 120), `descripcion` (string, 2000), `categoriaId` (ID existente), `precio` (number, > 0 y <= 1000000), `imagenUrl` (HTTPS, hasta 2048 caracteres), `disponible` (bool).

Los textos son obligatorios. Los formularios aceptan coma o punto decimal. Los precios se muestran con dos decimales en soles.

Desactivar una categoría oculta de la carta pública todos sus platos; conserva sus IDs y referencias. La advertencia aparece antes de guardar. Reactivarla vuelve a mostrar sus platos con su disponibilidad individual. Las reglas prohíben eliminar categorías y platos. Se permite editar un plato asociado a una categoría inactiva; sigue oculto hasta reactivarla o trasladarlo a otra categoría. La desactivación es una única escritura: no necesita actualizaciones masivas ni puede dejar referencias huérfanas por carreras entre clientes.

Lectura de ambas colecciones pública, incluyendo documentos de categorías inactivas: desactivar controla presentación, no confidencialidad. No guardar información privada en ellas. Solo perfiles `usuarios/{uid}` activos con rol `admin` o `superadmin` escriben. La ruta y pantalla usan los permisos existentes y Firestore los verifica independientemente.

#### Imágenes

No existían carga de archivos, dependencia de Firebase Storage ni reglas de Storage. Se guarda únicamente una URL HTTPS, con vista previa y sustituto visual si no carga. Se requiere alojar imágenes en un servidor accesible públicamente por HTTPS que permita su uso desde la web (cabeceras CORS compatibles con el dominio de la app, sin bloqueo de hotlink). El proveedor y su configuración son responsabilidad del administrador. No hay nueva dependencia, base64, subida de archivos ni cambio de plan Firebase. La validación comprueba el formato de URL; no garantiza que el servidor responda con una imagen.

#### Configuración manual de Firebase

1. Revisar las reglas locales y ejecutar las pruebas del emulador antes de publicarlas.
2. Publicar manualmente `firestore.rules` en el proyecto existente cuando se aprueben: `firebase deploy --only firestore:rules`. **No se ha desplegado nada automáticamente.** Sin las nuevas reglas, la app no podrá escribir/leer categorías bajo la política anterior.
3. No se necesitan índices compuestos: las consultas escuchan colecciones completas y ordenan en el cliente; adecuado para una carta de restaurante.
4. No reemplazar `firebase_options.dart`, `firebase.json` ni perfiles existentes. Mantener administrador activo en `usuarios`.
5. Si hay documentos antiguos en `carta` con esquema de prueba (p. ej. solo `nombre`), respaldarlos y migrarlos manualmente al esquema anterior y crear primero sus categorías. El lector usa el esquema de fase 4 y reportará error ante datos incompatibles; no hay migración destructiva automática.

#### Ejecución y prueba manual

1. Desde la raíz: `flutter pub get` y `flutter run -d chrome`.
2. Entrar como admin/superadmin y abrir Administración de la carta desde el menú existente.
3. Crear una categoría y editar su nombre. Crear un plato con descripción, categoría, precio `25,50`, URL HTTPS y disponibilidad.
4. Comprobar que campos vacíos, precio 0/negativo/no numérico y URL no HTTPS bloquean Guardar; comprobar vista previa y fallo de imagen.
5. Abrir `/carta` en una ventana privada sin sesión. Debe mostrar categoría, imagen, descripción, `S/ 25.50` y disponibilidad.
6. Mantener ambas ventanas abiertas: editar precio y disponibilidad desde administración y comprobar actualización pública sin recargar.
7. Desactivar una categoría con platos: desaparece el grupo público; los platos permanecen en administración. Reactivarla y comprobar su retorno.
8. Probar sin datos, error de permisos/red y Reintentar. Firestore puede servir caché al perder conexión; la pérdida de red no siempre produce un error inmediato y una escritura puede esperar confirmación.
9. Entrar como mesero/cocina/cajero/almacén: administración denegada. Comprobar además las reglas con el emulador; ocultar botones no sustituye seguridad.

#### Pruebas automatizadas

- `flutter analyze`
- `flutter test test/core test/features` (pruebas de autenticación previas y fase 4).
- `flutter test` incluye también el archivo local preexistente `test/widget_test.dart`, que importa `package:aranjazul/main.dart` y espera `MyApp`/contador; no corresponde al proyecto `granja_azul`. Se conserva ese archivo del usuario sin modificar.
- En `tools`: `npm install --no-package-lock` y `npm run test:rules` (Node, Firebase CLI y Java compatible con el emulador). Usa solo emulador local; no ejecuta `verify_live.js` ni toca datos reales.

Las pruebas nuevas cubren validación, serialización, política de categorías, formulario, cambios reactivos de precio/disponibilidad, estados de carga/error/vacío y permisos/esquemas de Firestore.

#### Resultados de esta implementación

- `flutter test test/core test/features`: **26 pruebas aprobadas** (incluye regresión de errores de Firestore).
- `npm run test:rules`: **21 pruebas aprobadas**, emulador local con proyecto demo.
- `flutter analyze`: únicamente los tres diagnósticos preexistentes de `test/widget_test.dart` (importación `aranjazul` y clase `MyApp`). Sin diagnósticos en el código de fase 4.
- No se ejecutaron pruebas contra Firebase real ni despliegues. La comprobación con navegador y datos reales queda como prueba manual siguiendo los pasos anteriores.

#### Diagnóstico de “No tienes permisos para realizar esta acción”

Origen del texto exacto: `ErrorMapper` traduce `permission-denied`. En fase 4 llegaba desde los listeners de Firestore o desde el guardado; no era el mensaje de la ruta ni del control local de roles. `AuthRedirect` permite `/carta` incluso mientras carga la sesión y sin login. `/app/carta` exige `manageMenu`, asignado solo a admin/superadmin. `SessionResolver` rechaza perfiles inactivos o inexistentes. Ninguno de esos permisos se modificó.

Las dos pantallas consumen el mismo `menuCatalogProvider`: combina `categorias.snapshots()` y `carta.snapshots()` (colecciones completas, ordenadas en el cliente). Si falla cualquiera de las dos, falla la carga de ambas vistas.

Se reprodujo en el emulador con una copia histórica de las reglas anteriores (`tools/fixtures/firestore.pre_phase4.rules`):

| Consulta | Reglas anteriores | Reglas locales fase 4 |
|---|---|---|
| Listar carta sin sesión | Permitida | Permitida |
| Listar categorías sin sesión | Denegada | Permitida |
| Listar ambas como admin/superadmin activo | Categorías denegada | Permitida |
| Crear/editar como admin/superadmin activo | Categorías denegada | Permitida con esquema válido |
| Crear/editar como rol operativo o perfil inactivo | Denegada | Denegada |

No se consultaron las reglas remotas ni el perfil de una sesión real: la reproducción demuestra la incompatibilidad de las reglas anteriores, pero no certifica qué versión está publicada ahora. Si el error ocurre al abrir la carta y siguen publicadas las reglas anteriores, falta publicarlas. Si ocurre solo al guardar, también comprobar rol/activo del perfil real y datos válidos. Ahora el repositorio diferencia lectura y guardado, preserva el código del error e identifica la colección en el mensaje; las pantallas siguen sin consultar Firebase.

##### Publicación manual, solo reglas, cuando se decida

Proyecto configurado: **`la-granja-azul-app`**, coincidente en `.firebaserc`, opciones Android/Web de `lib/firebase_options.dart` y `firebase.json`. Base de datos: **`(default)`**.

1. En Firebase Console, seleccionar `la-granja-azul-app` → Firestore Database → base `(default)` → Reglas. Comprobar si aparece el bloque `match /categorias/{category}` y comparar con `firestore.rules` local. Conservar una copia de las reglas publicadas antes de reemplazarlas.
2. Desde la raíz del proyecto, confirmar la cuenta del CLI con `firebase login:list`. Si hace falta autenticarse: `firebase login`. La cuenta debe poder publicar reglas en ese proyecto; no es el rol del usuario dentro de la app.
3. Revisar el archivo `firestore.rules`. El acceso público solo alcanza `carta` y `categorias`; `usuarios` conserva sus restricciones y el resto permanece denegado.
4. Cuando se autorice la publicación, ejecutar exactamente:

   ```powershell
   firebase deploy --only firestore:rules --project la-granja-azul-app
   ```

   Este comando publica el conjunto de reglas Firestore del archivo configurado; no despliega índices, Hosting, Functions, Storage ni modifica perfiles. No se pueden publicar bloques individuales de reglas: se publica el archivo completo, conservando las protecciones del resto de colecciones.
5. Tras propagarse las reglas, usar Reintentar o recargar la app. Probar `/carta` en incógnito sin login y `/app/carta` con un administrador activo. Si el guardado sigue denegado, revisar sin modificar automáticamente `usuarios/{uid}`: `rol` debe ser `admin` o `superadmin`, y `activo` booleano `true`.

No se ha ejecutado ningún despliegue. No se cambiaron roles ni se abrió acceso global a la base de datos.

### Fase 5 — Mesas y pedidos de meseros

#### Base revisada y alcance

Trabajo realizado en **`cristi`**, inicialmente limpia, sobre `9986465` (`Integra fase 4 conservando fases anteriores`), que contiene la integración de las fases 1–4: autenticación y verificación de correo, roles, personal, asistencia QR y carta digital. Se conservaron las rutas y los módulos anteriores. No se cambiaron opciones Firebase, configuración de plataformas, dependencias, datos reales ni roles de cuentas. No se hizo push, merge ni despliegue.

Se implementan mesas, apertura y edición de pedidos y su registro. No hay cocina operativa, pagos, cierre de caja, inventario ni liberación por pago.

#### Responsabilidades y archivos

- `features/tables/models/restaurant_table.dart`: mesa y ocupación derivada del vínculo al pedido activo.
- `features/tables/repositories/{table_repository,firestore_table_repository}.dart`: contrato, listeners y creación/edición transaccional de mesas.
- `features/tables/services/table_service.dart`: validación de número y capacidad.
- `features/tables/controllers/table_providers.dart`: inyección y estado reactivo.
- `features/tables/screens/tables_screen.dart` y `widgets/table_editor.dart`: listado, apertura de pedido, formulario y controles por rol.
- `features/orders/models/{restaurant_order,order_item}.dart`: estados, detalle histórico, subtotales y total en centavos.
- `features/orders/repositories/{order_repository,firestore_order_repository}.dart`: listeners y transacciones de apertura, detalles y transiciones.
- `features/orders/services/{order_service,order_policy}.dart`: validaciones de cantidades/observaciones y política de edición.
- `features/orders/controllers/order_providers.dart`: estado y filtro de pedidos propios según sesión.
- `features/orders/screens/orders_screen.dart`: listado de pedidos persistidos.
- `features/orders/widgets/{order_detail,item_editor,operation_button,order_async_view}.dart`: detalle, formulario, acciones con estado de guardado y carga/error/reintento.
- `features/waiters/screens/waiter_screen.dart`: pestañas Mesas y Mis pedidos.
- `main.dart`: solo inyección de los dos repositorios Firebase nuevos.
- `core/config/firestore_paths.dart`: nombres `mesas` y `pedidos`.
- `features/roles/models/permission.dart` y `services/permission_service.dart`: permiso `manageTables`, toma de pedidos para administradores y consulta de pedidos propios para meseros.
- `firestore.rules`: bloques específicos de mesas/pedidos/detalles; conserva todas las reglas anteriores.
- `test/features/orders_test.dart`, `test/support/order_fakes.dart`: dominio, servicios, política, estado y widgets con repositorios falsos.
- `test/features/login_flow_test.dart`: se conserva la prueba de entrada del mesero, actualizando la expectativa del placeholder al módulo real e inyectando repositorios falsos. Ninguna prueba se desactiva.
- `tools/orders.rules.test.js`: pruebas de reglas, transacciones concurrentes y persistencia/listeners.
- `tools/support.js`: permite a las pruebas anteriores tomar el host/puerto y proyecto demo del entorno del emulador; no cambia la configuración de la app.

Las interfaces no consultan Firebase. Los modelos no dependen del SDK. Las escrituras sensibles se resuelven en repositorios transaccionales y se vuelven a verificar en reglas, incluso si un cliente omite el servicio o los botones.

#### Permisos

Se conserva el requisito de fase 3: perfil activo **y correo verificado**.

| Rol | Mesas | Pedidos |
|---|---|---|
| Mesero | Consultar ocupación, abrir sobre mesa activa libre | Consultar y editar solo propios mientras estén abiertos; registrar o cancelar |
| Admin / Superadmin | Crear, editar capacidad, activar/desactivar; abrir pedidos | Consultar todos; gestionar cualquier pedido abierto; responsable original inmutable |
| Cajero | Consultar | Consulta de pedidos y detalles; sin escritura |
| Cocina | Sin gestión de mesas | Consulta de pedidos y detalles; sin escritura |
| Anónimo / perfil inactivo / correo no verificado | Sin acceso | Sin acceso |

La carta `/carta` continúa pública. Los permisos del resto de módulos permanecen intactos. No se reasignan responsables ni roles automáticamente.

Rutas: `/app/mesas`, `/app/pedidos` y módulo `/app/mesero` con pestañas. La pantalla inicial de cada rol no cambia. El mesero consulta pedidos con `where('meseroId', isEqualTo: uid)`: las reglas rechazan una consulta global de ese rol. Admin/superadmin/cocina/caja consultan todos según su permiso previo de consulta.

#### Datos y validaciones

##### `mesas/{numero}`

- `numero`: string canónico entre `1` y `9999`, igual al ID; no admite ceros iniciales ni duplicados con otros IDs.
- `capacidad`: entero de 1 a 50.
- `activo`: booleano.
- `pedidoActivo`: ID de pedido o null.

El número es identidad estable y no se renumera al editar: se editan capacidad y activación. No se eliminan mesas. La creación transaccional rechaza un número existente. Para otro número se crea otra mesa y, estando libre, se desactiva la anterior, conservando el historial.

Una mesa está ocupada si tiene pedido abierto o registrado vinculado. El vínculo se conserva atómicamente con el pedido y no puede editarse de forma aislada. No se permite desactivar una mesa con pedido activo, ni desde la interfaz ni con una escritura directa.

##### `pedidos/{id}`

`mesaId`, `meseroId` (UID del actor que abre), `meseroNombre` (nombre copiado del perfil y validado por reglas), `creadoEn`, `actualizadoEn` (hora del servidor), `estado`, `revision` (entero), `cantidadDetalles` y `detalleModificado` (ID del plato de la última mutación).

Mesa, responsable, nombre histórico del responsable y fecha de creación son inmutables. El nombre se muestra en la interfaz; el UID se conserva para autorización. Fechas mostradas en hora de Lima mediante la utilidad existente `LimaTime`. `revision` aumenta de uno en uno. `cantidadDetalles` cuenta platos diferentes, no unidades; máximo 50 platos por pedido.

##### `pedidos/{id}/detalles/{platoId}`

`nombre`, `precio` (copias de la carta al agregar), `cantidad` (entero 1–99), `observaciones` (opcional, representada por string vacío, hasta 500 caracteres).

El repositorio lee plato y categoría dentro de la transacción y toma el precio del servidor, nunca del formulario. Las reglas exigen plato disponible y categoría activa al agregar, y nombre/precio exactamente iguales a la carta. Después solo permiten cambiar cantidad y observaciones, o retirar el detalle mientras el pedido sea abierto. El mismo plato tiene un único detalle; para más unidades se edita su cantidad.

Cambiar precio, nombre, disponibilidad o categoría de la carta no altera detalles anteriores. Se puede seguir editando un detalle existente con su precio histórico aunque el plato se haya deshabilitado; no se puede agregar como nuevo. Retirarlo y agregarlo de nuevo aplica el precio vigente y vuelve a validar disponibilidad.

Subtotales y total no se almacenan como campos independientes manipulables: se calculan desde los detalles persistidos. Cada precio unitario se redondea al centavo, se multiplica por cantidad y se suman enteros, evitando acumulación de errores binarios. Se muestran en soles con dos decimales.

#### Estados mínimos y fases posteriores

| Origen | Destino | Efecto |
|---|---|---|
| Nueva apertura | `abierto` | Bloquea mesa; editable; puede estar vacío |
| `abierto` | `registrado` | Requiere al menos un detalle; bloquea edición y mantiene mesa ocupada |
| `abierto` | `cancelado` | Libera mesa en la misma transacción; conserva pedido y detalles históricos |

`registrado` y `cancelado` son inmutables en esta fase. No se puede reabrir, reasignar, borrar ni inventar estados como pagado/preparado. **Un pedido registrado mantiene la mesa ocupada y no se puede cerrar o cancelar desde fase 5.** Usar pedidos abiertos/cancelados para pruebas repetibles. Antes de registrar, la interfaz pide confirmación.

La fase de cocina podrá consumir pedidos registrados y añadir sus transiciones explícitas. Una futura fase de cobro/cierre deberá liberar la mesa de forma atómica con su estado terminal, validando el vínculo exacto y sus permisos. Estas acciones y reglas no se han anticipado.

#### Integridad y concurrencia

- Apertura: transacción lee la mesa, comprueba activa/libre y crea pedido + vínculo. Dos meseros compiten por el mismo documento; uno confirma y el otro reintenta y encuentra ocupación. Las reglas también impiden pedidos sin vínculo y reemplazar un vínculo existente.
- Desactivación: transacción sobre la misma mesa. Si una apertura gana, no se desactiva; si gana la desactivación, no se abre el pedido.
- Mutación de detalle: transacción lee pedido y detalle, aplica cambio y aumenta revisión/contador del padre. Las reglas exigen la misma revisión y el mismo ID de detalle, y verifican el contador con la existencia antes/después. No puede falsificarse el contador para registrar pedidos vacíos o escribir detalles sin actualizar el padre.
- Registro/cancelación: transacción valida estado abierto y vínculo a mesa. Las reglas impiden cambios después del registro, incluso cuando compiten con otra edición. Cancelar requiere liberar exactamente la mesa de ese pedido en la misma operación.
- Ediciones concurrentes se serializan por revisión del padre. Si dos usuarios guardan cantidades distintas del mismo producto, prevalece el último guardado válido; son cantidades absolutas, no incrementos acumulativos. Una acción que encuentre el pedido ya registrado/cancelado se rechaza.
- Las transacciones requieren conexión. Los listeners pueden mostrar caché; no se confirma una apertura o edición offline como si hubiera sido aceptada por servidor. Los datos confirmados se recuperan tras reiniciar la app.

#### Pruebas automatizadas

Resultados: `flutter analyze --no-pub` sin incidencias; `flutter test` **175 aprobadas** (incluye fases anteriores y 7 nuevas de fase 5); suite Node completa **107 aprobadas**, incluidas **15 nuevas** de pedidos y concurrencia.

Comandos desde la raíz:

```powershell
flutter analyze
flutter test
```

Para ejecutar toda la suite de reglas/herramientas de forma aislada usando la configuración de pruebas existente, desde `tools` (dependencias declaradas, Java y Firebase CLI disponibles):

```powershell
firebase emulators:exec --config ../firebase.test.json --only firestore --project demo-la-granja-azul "node --test --test-concurrency=1"
```

Solo pedidos:

```powershell
firebase emulators:exec --config ../firebase.test.json --only firestore --project demo-la-granja-azul "node --test orders.rules.test.js"
```

Las pruebas crean perfiles, mesas y pedidos **solo dentro del emulador demo**; no usan cuentas reales ni Admin SDK contra producción. Si el puerto de pruebas 8180 está ocupado, usar una copia temporal local de `firebase.test.json` con otro puerto libre. En esta implementación se usó 8380 para no interferir con otros emuladores. Se adaptó el helper de pruebas previas para usar `FIRESTORE_EMULATOR_HOST` y `GCLOUD_PROJECT` suministrados por el CLI.

Cobertura: roles, correo verificado/inactividad, restricciones de consulta, datos inválidos, copia histórica de precio/nombre, mutaciones sin revisión, suplantación, transiciones ilegales, apertura simultánea, desactivación concurrente, lectura desde otro cliente y notificaciones en vivo. Se conservaron todas las pruebas anteriores; los primeros fallos de la nueva suite se corrigieron antes del resultado final.

#### Prueba manual con administrador y mesero

No se realizaron pruebas con datos reales. Los pasos siguientes son una comprobación manual pendiente tras autorizar la publicación de reglas en el entorno elegido.

1. Desde la raíz, `flutter pub get` y `flutter run -d chrome`. Usar cuentas existentes con perfil activo y correo verificado; no cambiar roles para la prueba.
2. Administrador: abrir **Mesas** (`/app/mesas`), crear mesa 1 con capacidad 4. Intentar crear otra mesa 1 y probar capacidad 0: debe rechazarse. Editar capacidad a 6. Desactivar y reactivar estando libre.
3. Administrador: en Carta confirmar una categoría activa con un plato disponible y precio conocido (por ejemplo S/ 25.50).
4. Mesero: iniciar sesión en otra ventana. En **Mesero → Mesas**, abrir pedido en mesa 1. Debe pasar a Ocupada también en la ventana administrativa.
5. Añadir 2 unidades del plato con observación. Debe mostrar subtotal/total S/ 51.00. Editar cantidad y observación; retirar un producto y volver a agregarlo. Cantidad cero, decimal, negativa o mayor que 99 debe rechazarse.
6. Administrador: consultar **Pedidos** (`/app/pedidos`); puede editar ese pedido abierto conservando el mesero responsable. Intentar desactivar la mesa ocupada: debe impedirlo.
7. Cambiar en Carta el nombre/precio del plato ya agregado. El detalle existente debe conservar nombre y precio anteriores. Deshabilitar otro plato o categoría: no debe poder seleccionarse para agregar.
8. Recargar la ventana del mesero: deben recuperarse el pedido y sus detalles. Cancelar el pedido abierto: la mesa debe quedar Libre y el pedido Cancelado permanecer en el historial sin controles de edición.
9. Con dos meseros existentes en ventanas separadas, intentar abrir al mismo tiempo la misma mesa libre. Solo uno obtiene pedido. El otro ve la mesa ocupada o un error comprensible; cada mesero solo ve sus propios pedidos.
10. Abrir otro pedido y añadir un plato. Pulsar **Registrar pedido** y confirmar. Ya no debe admitir edición ni cancelación y la mesa seguirá ocupada hasta una fase posterior de cierre. Cocina/caja pueden consultar desde su ruta existente de Pedidos; no tienen controles de mutación. No hay flujo de cocina ni cobro.
11. Sin sesión, `/carta` sigue disponible; mesas y pedidos no son públicos. Probar listas vacías y errores de red/permisos con Reintentar. El total se muestra al abrir el detalle; el listado muestra cantidad de productos y responsable.

#### Configuración y despliegue pendientes

- Proyecto existente: **`la-granja-azul-app`**, base **`(default)`**. No se modificó `firebase.json`, `firebase_options.dart`, `.firebaserc` ni `firestore.indexes.json`.
- Pendiente revisar/publicar manualmente **el archivo completo `firestore.rules`**, que ahora incluye mesas y pedidos y conserva fases 1–4. Hasta publicarlo, producción puede devolver `permission-denied` al consultar las colecciones nuevas.
- Cuando se autorice explícitamente, desde la raíz: `firebase deploy --only firestore:rules --project la-granja-azul-app`. Ese comando no se ejecutó.
- **Sin índices compuestos nuevos**. El filtro por `pedidos.meseroId` usa el índice simple automático de Firestore; conservarlo habilitado. Ordenación local, sin consultas de collectionGroup. No hay índices que desplegar en esta fase.
- Sin Storage, Functions, servicios externos, nuevas dependencias ni cambios de plan. No se crearon colecciones ni datos reales desde esta sesión: se crearán con las primeras operaciones autorizadas desde la app tras publicar reglas.


---

## Anexo E. Propuesta de asistencia QR, retiro de Almacén e inventarios

> Procedente de `PROPUESTA_ASISTENCIA_QR_E_INVENTARIOS.md`. Es el antecedente de las decisiones de asistencia QR, del retiro del rol Almacén, de la separación entre insumos (Cocina) y utensilios (Mesero) y de los límites de accesos; su §8 es el plan técnico de inventarios vigente al 2026-11-26.


### Propuesta técnica: asistencia QR, retiro de Almacén e inventarios separados

**Estado (2026-11-26): propuesta aprobada en sus decisiones; NADA implementado.**
No se ha cambiado `firestore.rules`, la app, ni Firebase real. No se ha
reasignado ni eliminado ningún perfil, no se ha deshabilitado ni eliminado
ninguna cuenta, no se ha purgado ningún token y no se han desplegado reglas.
Lo único creado hasta ahora son herramientas de solo lectura y de retiro
(probadas solo con emuladores): ver Anexo F y
`tools/inventory_almacen_users.js`.

#### 1. Decisiones aprobadas

| | Decisión |
|---|---|
| A | Se elimina el enlace con dispositivos físicos. Caja, Admin y Superadmin generan QR desde sus sesiones habituales; la auditoría identifica al generador. Los documentos históricos de terminales se conservan. |
| B | Caja genera QR y escanea los generados por Admin o Superadmin para su propia entrada y salida. Caja nunca escanea un QR que ella generó. Admin y Superadmin mantienen su exención. Mesero y Cocina escanean desde sus dispositivos. |
| C | Cocina administra existencias y movimientos de insumos (entradas, salidas, mermas, ajustes, consumo por recetas). Admin y Superadmin administran proveedores, costos y recepción de compras, con las restricciones de recepción y protecciones contra duplicados actuales. |
| D | Utensilios: catálogo (crear, editar, desactivar) solo Admin y Superadmin; Mesero registra entregas, devoluciones, pérdidas, daños y deterioros; Mesero, Admin y Superadmin consultan existencias e historial; cada entrega se asocia a un mesero concreto; costo unitario opcional para valorar pérdidas y daños; historial y responsables conservados; sin stock negativo; disponibles ≠ en uso. |
| E | Inventario de perfiles Almacén de solo lectura (`tools/inventory_almacen_users.js`), sin tocar perfiles. |
| — | Cuentas de terminal antiguas `qcws9YWDVPef3THHTQESmdE3LyC3` (Asistencia), `WlEJWNwIvFRzULaO1hQ6vYxbTjF2` (La Granja Azul), `29519GHJw0RHouh6yj4lcdQkIVg1` (prueba): clasificadas para retiro (`--retirar-cuenta --marcar-retirada`), sujeto a autorización final. Ninguna seguirá como terminal. |
| — | Se conservan asistencias, auditorías y tokens usados; los seis tokens vencidos sin usar quedan pendientes de decisión (no se purgan). `terminales/{uid}` no se elimina hasta verificar nombres en reportes. |

**Supuestos a confirmar** (no estaban explícitos):
1. Compras y proveedores son solo de Admin/Superadmin (crear, recibir, cancelar). Cocina no los usa.
2. Cocina crea insumos y edita nombre, mínimo y activo; el costo solo lo cambia Admin.
3. Un Cajero solo escanea QR de Admin o Superadmin (no de otro Cajero).
4. Alta de stock inicial y ajustes de utensilios: solo Admin/Superadmin.
5. El destinatario de una entrega puede ser cualquier mesero activo, no solo quien registra.

#### 2. Asistencia QR

##### Roles

| Rol | Genera QR | Escanea | Registra asistencia |
|---|---|---|---|
| Superadmin, Admin | sí | no | exentos (sin cambios) |
| Cajero | sí | solo QR de Admin/Superadmin | sí (al escanear) |
| Mesero, Cocina | no | sí | sí (al escanear) |

Iniciar o cerrar sesión **nunca** registra asistencia. La entrada o salida la
decide la jornada: sin jornada abierta solo cabe una entrada; con jornada abierta,
solo una salida (`estadoAsistencia`, como hoy).

##### Datos

- `sesionesQr/{id}`: `generadoPor`, `rol`, `activa`, `tokenActual`, `creadaEn`,
  `vigenteHasta` (se renueva con latido), `cerradaEn`. Sin `terminalId`.
- `qrTokens/{id}` (esquema nuevo): `sesionId`, `generadoPor`, `generadoPorRol`,
  `creadoEn`, `usadoEn`, `usadoPor`. Vida de 45 s, un solo uso, a demanda.
- `asistencias`: `uid` (quien escanea), `generadoPor`, `sesionId`, `tokenId`,
  `origen: 'qr'`, horas del servidor.

##### Reglas (en un solo lote atómico: token usado + asistencia + estado)

1. Escanea un Mesero, Cocina o Cajero activo con correo verificado y
   `uid == request.auth.uid`.
2. Si escanea un Cajero, `generadoPorRol in ['admin','superadmin']`.
3. `usadoPor != generadoPor` (nadie se marca con su propio QR).
4. Token sin usar, de menos de 45 s y es el `tokenActual` de su sesión activa
   y vigente; el generador sigue activo y con rol autorizado.
5. Entrada/salida coherente con `estadoAsistencia`; `entrada`/`salida ==
   request.time`.
6. Genera solo Cajero, Admin o Superadmin; Mesero y Cocina denegados por regla.

##### Se retira (después de aprobar la implementación)

`isTerminal()`, `terminalClaves`, `terminalPruebas`, `TerminalAuthenticated`,
`TerminalScanService`, `TerminalBindingService`, `QrIssueService`,
`terminal_screen`, ruta `/asistencia/terminal` y la creación de cuentas de
terminal. `terminales` queda como historial de solo lectura (Superadmin).

##### Nombres de terminales en reportes

Ningún reporte ni pantalla de asistencia lee hoy `terminalId` (el modelo
`AttendanceRecord` no lo incluye); el nombre solo aparece en la pantalla de
Terminales y en `auditoria.campos`. Conservar `terminales/{uid}` basta para que
cualquier reporte futuro resuelva el nombre por `terminalId`, sin modificar
asistencias históricas.

#### 3. Retiro del rol Almacén

- **Código:** `UserRole.almacen`, `StaffPolicy.operationalRoles`,
  `PermissionService` y la matriz (`tools/fixtures/permission_matrix.json`).
- **Reglas:** `operationalRoles()`, `assignableRoles()`, `canStock()`.
- **Pruebas:** ≥ 10 suites de reglas y 7 de Flutter con semillas o casos de
  Almacén. **Documentación:** README y 7 archivos de `docs/`.
- Rutas, reportes e indicadores no lo mencionan; los formularios toman los
  roles del enum, así que se corrigen solos.

**Riesgo si se retira con perfiles Almacén vivos:** `UserRole.tryParse` devuelve
`null`; `AppUser.fromMap` y `StaffMember.fromMap` descartan el perfil (el usuario
ve «sin perfil» y desaparece de la lista) y las reglas impedirían a un Admin
editarlo, suspenderlo o darlo de baja (`rol in assignableRoles()`). Por eso cada
perfil se resuelve **antes** del despliegue, con la app actual (queda auditado).

**Inventario de perfiles:** `node inventory_almacen_users.js [--json]`. Muestra
UID, nombres de pila, estado, fechas, jornada, estado de Authentication
(correo enmascarado) y cuántos registros referencian a cada perfil
(movimientos, compras creadas/pendientes/recibidas/canceladas, recetas,
asistencias, correcciones, auditoría, movimientos de personal, tokens). No
expone documento, celular, apellidos ni correo completo. Lista aparte los
perfiles con rol no reconocido (p. ej. variantes de escritura de «almacén»).

**Conservación del histórico:** movimientos, compras y auditoría guardan `uid` y
un nombre copiado (`creadoPorNombre`, `recibidoPorNombre`, `actorNombre`), no el
rol. Cambiar el rol o dar de baja un perfil no los altera, y los perfiles no se
borran. No se reasigna a nadie automáticamente.

#### 4. Inventario dividido

> **Vigente: §8.** Las decisiones posteriores (costos protegidos, máximo de 5
> líneas por compra, Mesero con las cinco operaciones, costos de utensilios en
> documentos protegidos) sustituyen lo que este apartado dice sobre costos,
> líneas de compra y campos de utensilios.

Se conservan los nombres de colección y los datos actuales de insumos
(`insumos`, `movimientosInventario`, `recetas`, `proveedores`, `compras`,
`descuentosInventario`, `excepcionesInventario`): migración de datos cero.

##### Insumos (Cocina)

| Acción | Cocina | Admin / Superadmin |
|---|---|---|
| Ver existencias, movimientos, alertas, recetas | sí | sí |
| Entrada, salida, merma, ajuste, consumo por receta | sí | sí |
| Crear insumo; editar nombre, mínimo, activo | sí | sí |
| Costo unitario | no | sí |
| Proveedores; crear, recibir y cancelar compras | no | sí |

Jornada abierta para Cocina (los exentos no la necesitan). Se mantienen:
movimiento y stock en el mismo lote, sin stock negativo, quien crea una compra
no la recibe (salvo Admin) y la recepción exacta línea por línea. Cambios:
`canStock()` pasa de `almacen,admin,superadmin` a `cocina,admin,superadmin`;
proveedores y compras pasan a `isAdmin()`; `AppModule.inventory` se renombra a
`AppModule.supplies`; ruta `/app/insumos`.

##### Utensilios (Mesero) — modelo independiente

Sin recetas, sin descuentos por pedido y sin relación con insumos.

- `utensilios/{id}`: `nombre`, `disponible`, `enUso`, `stockMinimo`,
  `costoUnitario` (opcional, centavos), `activo`, `ultimoMovimiento`,
  `creadoEn`, `actualizadoEn`. Total = `disponible + enUso`. Catálogo (crear,
  editar, desactivar y costo): solo Admin/Superadmin.
- `asignaciones/{utensilioId}_{meseroId}`: `cantidad` en poder de ese mesero. Cada
  movimiento actualiza utensilio y asignación en el mismo lote (`getAfter`), de
  modo que lo «en uso» siempre se reparte entre meseros concretos y nunca se
  confunde con lo disponible.
- `movimientosUtensilios/{id}` (solo de agregar): `utensilioId`, `tipo`,
  `cantidad`, `meseroId`/`meseroNombre` (obligatorio en entrega, devolución,
  pérdida, daño y deterioro), `costoUnitario` y `valor` (copia del costo vigente,
  para valorar), `motivo`, `creadoPor`, `creadoPorNombre`, `creadoEn`.
- Tipos y efecto: `entrega` (disponible → en uso del mesero), `devolucion` (en uso
  del mesero → disponible), `perdida`/`dano`/`deterioro` (bajan lo que el mesero
  tiene en uso; reducen el total; motivo obligatorio), `alta` y `ajuste` (solo
  Admin/Superadmin).
- Reglas: `canUtensils()` = Mesero (con jornada), Admin, Superadmin; lectura de
  existencias e historial para los tres; sin negativos en `disponible`, `enUso`
  ni asignación; el destinatario debe ser un mesero activo; sin borrado.
- Alertas: `disponible < stockMinimo`. Ruta `/app/utensilios`, `AppModule.utensils`.
  Cocina y Caja no reciben acceso.

#### 5. Cambios por capa

- **Reglas:** quitar Almacén y el bloque de terminal; asistencia QR nueva
  (`sesionesQr`, `qrTokens`, `asistencias`, `estadoAsistencia`); `canStock` →
  Cocina; proveedores y compras Admin; reglas de utensilios.
- **Servicios/modelos:** `UserRole`, `StaffPolicy`, `PermissionService`,
  `AppModule`; `QrGenerateService`, `QrScanService`; `UtensilService`,
  repositorio y modelos; `InventoryService` ajustado a Cocina/Admin.
- **Pantallas:** Generar QR (Cajero, Admin, Superadmin); escáner del trabajador
  (Mesero, Cocina, Cajero); Insumos (renombrada); Utensilios (nueva); Terminales
  pasa a listado histórico; se ajustan rutas, `AuthRedirect` y menús.
- **Pruebas:** reescribir `asistencia.rules.test.js`; actualizar
  `inventario.rules.test.js`, `permissions.rules.test.js`, fixture de la matriz y
  las semillas con Almacén; nuevas: `utensilios.rules.test.js`, sesiones QR,
  `utensil_test`, `qr_scan_test`.

#### 6. Plan de migración

1. **(Hecho)** Herramientas de solo lectura y de retiro, probadas en emuladores.
2. El propietario ejecuta `inventory_almacen_users.js` contra Firebase real y
   decide, por UID, qué hacer con cada perfil.
3. Aplicar esas decisiones con la app actual (cambio de rol, suspensión o baja,
   con auditoría). Repetir el inventario hasta que no queden perfiles Almacén ni
   roles desconocidos.
4. Implementar y probar en emuladores (QR, retiro de Almacén, inventarios), tras
   autorización.
5. Despliegue único de reglas y app (autorización expresa).
6. Prueba física con checklist actualizado.
7. Retirar las tres cuentas de terminal con `--marcar-retirada` (autorización
   expresa tras revisar la lista); `terminales/{uid}` se conserva.
8. Retirar el código antiguo de terminales.
9. Decidir la purga de los seis tokens vencidos y una política TTL.

#### 7. Riesgos

- Un QR fotografiado y reenviado permite marcar sin estar en el local; lo limitan
  los 45 s, el uso único y la auditoría del generador. No hay verificación de
  ubicación en reglas.
- Sin Cloud Functions el cierre de sesión es de mejor esfuerzo; `vigenteHasta`
  acota la exposición.
- Cuota de escrituras de Spark (20 000/día): por eso el QR se genera a demanda.
- Un perfil Almacén sin resolver quedaría inaccesible y no administrable tras el
  despliegue (ver §3).

#### 8. Etapa de inventarios: plan técnico vigente (2026-11-26)

**Estado:** sin implementar. Hecho hasta ahora: solo `tools/migrate_supply_costs.js`
(desarrollado y probado con emuladores; **no ejecutado contra Firebase real**).
Confirmado por el propietario: 0 perfiles Almacén y 0 roles desconocidos.

##### 8.1 Decisiones

1. Mesero registra entregas, devoluciones, pérdidas, daños y deterioros; el
   catálogo, el stock inicial (`alta`) y los `ajuste` son de Admin y Superadmin.
2. Quien registra una entrega elige a cualquier Mesero activo; el movimiento guarda
   `meseroId` y `meseroNombre` de quien recibe.
3. Utensilios: solo Mesero, Admin y Superadmin. Cocina y Cajero, sin acceso.
4. Proveedores y compras: ruta `/app/compras`, solo Admin y Superadmin.
5. `costoUnitario = 0` significa «costo no registrado».
6. Los cambios del catálogo de utensilios generan registros en `auditoria`.
7. Cocina no lee costos de insumos (datos separados, no solo ocultos en pantalla).
8. **Recepción de compras: Opción B.** La regla valida el costo de cada línea y una
   compra admite **como máximo 5 líneas**.
9. **Costos de utensilios protegidos:** el Mesero no lee costos unitarios ni
   valoraciones; Admin y Superadmin sí.
10. Migración de costos de insumos: script autorizado solo para desarrollo y pruebas
    en emuladores.

##### 8.2 Matriz de permisos

| Módulo | Superadmin / Admin | Cocina | Mesero | Cajero |
|---|---|---|---|---|
| `supplies` ver, crear, editar | sí | sí | no | no |
| `supplies` especial (costos) | sí | **no** | no | no |
| `purchasing` | ver, crear, editar | no | no | no |
| `utensils` | ver, crear, editar | **no** | ver, crear (registrar movimientos) | **no** |
| `utensils` especial (costos y valoración) | sí | no | **no** | no |

##### 8.3 Costos de insumos

- **`costosInsumos/{insumoId}`:** `costoUnitario`, `actualizadoEn`,
  `actualizadoPor`. Lectura y escritura solo Admin y Superadmin; sin borrado. Un
  insumo sin documento de costo = costo no registrado.
- `insumos` y los movimientos `compra` dejan de tener `costoUnitario`. El costo de
  cada compra vive en `compras.lineas` (solo Admin).
- Recetas: no guardan costos. Cocina ve ingredientes y cantidades; el costo y el
  margen los calcula Admin con `costosInsumos`. Reportes (solo Admin) leen
  `costosInsumos` para costo de platos, mermas y valoración. Ninguna pantalla de
  Cocina observa el proveedor de costos.
- **Integridad de la recepción (Opción B):** al recibir, el movimiento `compra` de
  cada línea exige `getAfter(costosInsumos/{insumo}).costoUnitario ==
  compra.lineas[linea].costoUnitario`. La regla de `costosInsumos` no consulta el
  insumo (ahorra accesos): pueden existir documentos de costo huérfanos, que son
  inofensivos (solo Admin).
- **Datos existentes:** la separación solo es completa tras
  `migrate_supply_costs.js` (ver 8.7). Mientras queden campos antiguos, Cocina los
  leería.

##### 8.4 Utensilios

- **`utensilios/{id}`:** `nombre`, `disponible`, `enUso`, `stockMinimo`, `activo`,
  `versionCosto` (entero, 0 = sin costo; no es un importe), `ultimoMovimiento`,
  `ultimaAuditoriaId`, `creadoEn`, `actualizadoEn`. Sin ningún importe.
- **`costosUtensilios/{utensilioId}_{version}`:** inmutable y solo Admin/Superadmin:
  `utensilioId`, `version`, `costoUnitario` (≥ 0; 0 = no registrado),
  `vigenteDesde == request.time`, `creadoPor`. Se crea en el mismo lote que sube
  `versionCosto` del utensilio (`version == antes + 1`, comprobado con `getAfter`).
- **`asignacionesUtensilios/{utensilioId}_{meseroId}`:** `cantidad`, `meseroNombre`,
  `ultimoMovimiento`. Solo cambia junto a un movimiento.
- **`movimientosUtensilios/{id}`** (solo agregar): `tipo`, `cantidad`,
  `deltaDisponible`, `deltaEnUso`, `disponibleResultante`, `enUsoResultante`,
  `meseroId`, `meseroNombre`, `versionCosto` (copiada del utensilio y validada),
  `motivo`, `creadoPor`, `creadoPorNombre`, `creadoEn`. **Sin importes.**
- **Valoración de pérdidas y daños:** el Mesero no puede copiar un costo que no
  lee, y las reglas no pueden rellenar campos. Por eso el movimiento guarda solo la
  `versionCosto` vigente; Admin calcula `cantidad × costosUtensilios/{id}_{version}`
  en su pantalla, con el costo exacto de ese momento y sin que el Mesero lo vea.
- **Reglas:** `canUtensils()` = Mesero (jornada abierta), Admin, Superadmin. Mesero
  registra `entrega`, `devolucion`, `perdida`, `dano`, `deterioro`; `alta` y
  `ajuste` solo Admin. Destinatario: Mesero activo. Sin negativos en `disponible`,
  `enUso` ni asignación; una devolución o baja no supera lo asignado; utensilio
  desactivado no recibe movimientos; movimientos inmutables y sin borrado; un
  movimiento por cambio de stock (`ultimoMovimiento`).
- **Auditoría del catálogo:** crear, editar y activar/desactivar escriben una
  entrada en `auditoria` en el mismo lote (`auditOk`), con las acciones
  `crear_utensilio` y `editar_utensilio` y los campos cambiados (sin importes).
  Los cambios de costo quedan además en las versiones inmutables.

##### 8.5 Límites de accesos de Firestore (revisión)

Producción admite 10 accesos (`get/exists/getAfter`) por operación y 20 por
lote o transacción; el emulador **no** los aplica, así que estas cifras son
cálculo y **deben validarse en Firebase real**. Criterio conservador: `get` y
`getAfter` del mismo documento cuentan por separado.

| Caso | Por operación | Por lote | Margen |
|---|---|---|---|
| Recibir compra, n líneas (usuario, compra ×2, movimiento ×n, insumo ×n, costo ×n) | ≤ 6 | 3 + 3n → **18 con n = 5** (21 con n = 6) | 2 |
| Mismo caso antes (sin costo, 8 líneas) | — | 19 | 1 |
| Cocina marca «Listo» con 8 insumos (Fase 8B) | sin cambio | sin cambio (los costos no intervienen) | el existente |
| Cocina: movimiento manual de stock | ~4 | ~4 | amplio |
| Mesero: entrega (usuario, jornada, destinatario, utensilio ×2, asignación ×2, movimiento) | ~6 | ~9 | amplio |
| Admin: editar catálogo de utensilios con costo (usuario, utensilio, auditoría) | ~3 | ~4 | amplio |

- Por eso el máximo de 5 líneas: con 6 el lote pasaría de 20. Cualquier regla que
  añada un acceso a la recepción (por ejemplo, comprobar que el insumo exista al
  escribir su costo) la dejaría sin margen: no se añade.
- Escrituras: como mucho 16 documentos por lote (1 compra, 5 movimientos, 5 insumos,
  5 costos), lejos del tope de 500.
- Expresiones por evaluación (límite 1000): `validPurchase` se acorta al pasar de 8
  a 5 líneas.
- **Compras pendientes anteriores con más de 5 líneas** no podrían recibirse (solo
  cancelarse o rehacerse). La simulación de la migración las lista.

##### 8.6 Revisión de seguridad de las reglas

- Cocina: denegado en `costosInsumos`, `compras`, `proveedores`,
  `excepcionesInventario` y reportes; crea insumos sin costo y no registra el tipo
  `compra`.
- `insumos` rechaza el campo `costoUnitario`: tras la migración, ni Cocina ni nadie
  puede reintroducirlo.
- Recibir una compra solo la hace Admin: un movimiento `compra` exige además que la
  compra pase de pendiente a recibida en el mismo lote (sin duplicados), con quien
  la creó impedido de recibirla (salvo Admin), y ahora con el costo validado.
- Utensilios: Mesero sin lectura de `costosUtensilios`; sin campos de importe en
  `utensilios` ni en movimientos (las reglas de creación usan `hasOnly`).
- Un movimiento no se puede duplicar, editar ni borrar; el stock solo cambia con un
  movimiento nuevo (`creadoEn == request.time`) al que apunta `ultimoMovimiento`.
- Las reglas leen `costosUtensilios` con `get()` aunque el usuario no pueda leerlas.

##### 8.7 Migración de costos de insumos (`tools/migrate_supply_costs.js`)

Desarrollada y probada con emuladores (19 pruebas). **No se ha ejecutado contra
Firebase real** y necesita autorización expresa aparte.

- **Simulación por defecto**; `--execute` exige terminal interactiva y escribir el
  ID del proyecto y «MIGRAR COSTOS».
- Copia `insumos.costoUnitario` a `costosInsumos` solo con `create` (nunca
  sobrescribe) y relee las copias antes de quitar nada.
- **Conflictos que bloquean todo sin cambiar nada:** costo no válido; costo ya
  existente y distinto; movimiento con costo que no es de compra; movimiento de
  compra cuyo insumo o costo no coincide con su línea en `compras`, o cuya compra o
  línea no existe.
- Solo quita el campo `costoUnitario` (con precondición de la última modificación
  leída: si alguien cambia el documento entretanto, esa operación falla y se puede
  repetir). No toca ningún otro campo ni documento; añade una entrada de auditoría
  `migrar_costos_insumos`.
- Idempotente y reanudable; procesa por lotes de 200.
- Lista las compras pendientes con más de 5 líneas.
- Es el único cambio previsto sobre documentos históricos (quitar un campo
  duplicado): el valor queda en `costosInsumos` y, en las compras, en
  `compras.lineas`.
- **Orden recomendado:** simulación → copia de costos → despliegue de reglas y app
  nuevas → limpieza de campos. Las fases de inventario aún no están desplegadas, así
  que la simulación podría informar cero documentos.

##### 8.8 Archivos del plan

- **Dart, modificar:** `user_role`, `staff_policy`, `permission`,
  `permission_service`, `app_routes`, `app_router`, `firestore_paths`, `main`,
  `audit_entry`; inventario (modelos con el costo separado, `Recipe.cost` con
  mapa de costos, repositorio —recepción con 5 líneas y costos—, servicio,
  providers, pantallas y diálogos) y reportes (modelos, providers, repositorio,
  pantalla).
- **Dart, nuevos:** `features/purchasing/` y `features/utensils/` (con su proveedor
  de costos solo para Admin).
- **Reglas y pruebas:** `firestore.rules`; actualizar las suites de inventario,
  descuento, permisos, `rules.test.js` y las semillas con Almacén; nuevas:
  `utensilios.rules.test.js` (incluye costos protegidos y auditoría), pruebas de
  `costosInsumos` y de recepción con 5 líneas, `utensils_test.dart`; matriz y
  fixture regenerados.
- **Ya creados:** `tools/migrate_supply_costs.js`,
  `tools/lib/supply_costs_migration.js`, `tools/migrate_supply_costs.test.js`.
- **Documentación:** README, `ESTADO_PROYECTO`, checklists de inventario y uno nuevo.

##### 8.9 Riesgos pendientes

1. Los límites de accesos no se pueden comprobar en el emulador: validar en Firebase
   real (margen de 2 accesos en la recepción).
2. Los costos antiguos siguen legibles para Cocina hasta ejecutar la migración y
   desplegar las reglas; la limpieza modifica documentos históricos.
3. El costo de un insumo no tiene historial (una sola versión): mermas y
   valoraciones usan el costo vigente. El de utensilios sí se versiona.
4. Documentos huérfanos en `costosInsumos` posibles e inofensivos.
5. Una edición manual de un costo de insumo no deja auditoría propia (solo
   `actualizadoPor/En`); añadirla es posible, pero cuesta un acceso más en cada
   edición suelta (no en la recepción).
6. Compras pendientes de más de 5 líneas quedan sin recepción posible.
7. El descuento por pedido sigue calculándose en el cliente (límite documentado de
   las reglas), y el límite de 20 de la Fase 8B sigue pendiente de validar.

##### 8.10 Implementación (2026-11-27)

Implementado en local; **sin desplegar, sin commit, sin migración real y sin
tocar Firebase real**. Cambios: rol Almacén retirado (roles, permisos, rutas,
reglas, pruebas, documentación; el historial no se borra), módulos Insumos,
Compras y Utensilios, `costosInsumos`, utensilios con asignaciones por Mesero,
movimientos inmutables y catálogo auditado, y costos de utensilios versionados.
La herramienta `tools/inventory_almacen_users.js` queda como diagnóstico legado
de perfiles Almacén previos.

Pruebas ejecutadas el 2026-11-27: 584 de reglas (emulador, 18 archivos) y `flutter test`
(366 OK); `flutter analyze` sin errores ni advertencias (solo infos previas).
Cálculo y sonda de límites: Anexo F
(sonda **no ejecutada**). Checklist: Anexo H.

Pendientes: migración de costos, despliegue de reglas, validación real de límites.

##### 8.11 Etapa 1 de puesta a punto (2026-11-27)

El Firebase `la-granja-azul-app` es de desarrollo y pruebas (la versión definitiva
usará otro proyecto, más adelante). Cambios de esta etapa, sin desplegar:

- **Fase 8B:** cadena de movimientos y transición probada con `listoEn == request.time`
  (4 + 2n accesos; ver Anexo F).
- **Directorio de meseros** (`directorioMeseros/{uid}`: solo `nombre`, `activo`,
  `actualizadoEn`): lo leen Mesero y administración; solo Admin/Superadmin lo escriben, en el
  mismo lote que el cambio del perfil (alta, edición, cambio de estado), y la regla exige que
  coincida con el perfil (un `getAfter`). La app del Admin lo reconcilia al abrir Utensilios.
  No concede nada: el movimiento valida al destinatario contra `usuarios`. Sustituye la
  limitación anterior del selector.
- **Migración de costos:** el script ahora escribe una copia de seguridad JSON en
  `tools/backups/` (ignorada por git) antes de ejecutar.


---

## Anexo F. Límites de Firestore, validación en Firebase real y retiro de terminales

> Procedente de `LIMITES_FIRESTORE.md`, `VALIDACION_FIREBASE_REAL.md` y `RETIRO_CUENTAS_TERMINAL.md`. La validación en Firebase real **está preparada y no se ejecutó**; los comandos no deben correrse sin autorización del propietario y sobre un proyecto de pruebas.


### Límites de accesos de las reglas de Firestore

Firestore permite **10 accesos a documentos** (`get`, `exists`, `getAfter`,
`existsAfter`) por petición de un solo documento y **20** por lote o
transacción. **El emulador no aplica estos límites**, por lo que las pruebas
de reglas locales no los detectan. Este documento recoge el cálculo y cómo
comprobarlo de verdad **sin tocar producción**.

#### Cálculo (criterio conservador)

`get()` y `getAfter()` del mismo documento se cuentan por separado; Firestore
puede contarlos una vez, así que el valor real es igual o menor.

| Escenario | Accesos | Límite | Resultado |
|---|---|---|---|
| Recibir compra de **n** líneas (Admin) | 3 + 3n | 20 | n=5 → **18** ✅ · n=6 → **21** ❌ |
| Entrega de utensilios (Mesero) | 6 | 20 | ✅ |
| Editar catálogo de utensilios con costo nuevo (Admin) | 4 | 20 | ✅ |
| Editar un insumo / fijar un costo | 2 / 1 | 10 | ✅ |
| Cocina marca «Listo» con 8 insumos (Fase 8B, **optimizada**) | 4 + 2n = **20** (antes 5 + 2n = 21) | 20 | ✅ sin margen: **validar en real** (con 7 insumos: 18) |

Desglose de la recepción: perfil del usuario (1), compra antes/después (2),
y por línea: movimiento, insumo y `costosInsumos` (3n). La regla del costo
(opción B) usa **un solo** `getAfter(costosInsumos/{id})` por línea y no
consulta `insumos`, por eso el máximo de **5 líneas** deja 2 accesos de margen.
El máximo está fijado de forma coherente en `firestore.rules`,
`InventoryValidation.maxLines` y `tools/lib/supply_costs_migration.js`.

#### Fase 8B: qué se encontró y cómo se corrigió (Etapa 1)

La documentación de Firebase confirma que, además de los 20 accesos del lote, **cada
operación individual dentro del lote tiene un límite de 10**. Con el diseño anterior:

- La operación del pedido («→ Listo») consultaba perfil, jornada, el marcador y **los n
  movimientos**: 3 + n = **11 con 8 insumos** → superaba el límite de 10 por operación.
- El lote completo sumaba 5 + 2n = **21** (límite 20).

Correcciones (en `firestore.rules`, sin perder integridad):

1. **Cadena de movimientos:** el movimiento k exige `existsAfter` del k-1, así que basta
   comprobar el último (`consumptionDone` pasa de n accesos a 1). Por operación:
   pedido 4, marcador 4, movimiento 5, insumo 4.
2. **El marcador y la excepción ya no leen el pedido anterior:** prueban la transición con
   `getAfter(pedido).listoEn == request.time` (la regla del pedido solo permite pasar a «Listo»
   desde «preparando» y fija `listoEn = request.time`). Un acceso menos; un pedido ya «Listo»
   no admite un descuento nuevo (prueba incluida).

Resultado: 4 + 2n = 20 con n = 8 (Cocina) y también en el forzado de Admin (exento de la jornada).
**No hay margen:** si la prueba real falla con 8, bajar el máximo a 7 (constante
`ConsumptionPlanner.maxSupplies` + reglas `<= 8`) deja 18 accesos.

#### Pruebas reproducibles

1. **Cálculo (sin red):** `node --test tools/limits_budget.test.js` verifica los
   totales anteriores y que reglas, app y migración usan el mismo máximo.
2. **Proyecto Firebase separado (real):** `tools/limits_probe.js`.
   - Crear un proyecto de pruebas (nunca `la-granja-azul-app`), habilitar
     Firestore y Authentication, y descargar una clave de cuenta de servicio.
   - Desplegar las reglas **en ese proyecto**: `firebase deploy --only firestore:rules --project <id>`.
   - `GOOGLE_APPLICATION_CREDENTIALS=<clave>` y `LIMITS_API_KEY=<web api key>`.
   - `node tools/limits_probe.js --project <id> --i-confirm-separate-project`
   - Espera: compra de 5 líneas **aceptada**, de 6 **rechazada**, entrega de
     utensilios **aceptada**, «Listo» con 8 insumos **aceptada** y con 9 **rechazada**. Sale con código 1 si algo difiere. Limpia lo
     sembrado salvo con `--keep`.
   - El script **rechaza** el id de producción y exige la confirmación explícita.

**Estado:** la sonda está escrita y verificada solo en sintaxis y en el rechazo
de producción. **No se ha ejecutado contra ningún proyecto real**: queda
pendiente de que el propietario cree el proyecto de pruebas.

### Validación de `advanceKitchen` contra Firebase real (Fase 8B)

Objetivo: comprobar con el código **real** de la app (`FirestoreOrderRepository.advanceKitchen` y `_deductInventory`) lo que el emulador no mide: los límites de accesos de las reglas en producción (10 por operación, 20 por transacción) para pedidos de 8 insumos, normal y forzado, y el rechazo de 9.

**Estado: preparado, nunca ejecutado.** Nada de lo de abajo se ha corrido todavía.

#### Regla de oro

Solo en un **proyecto Firebase de pruebas, aislado** (id con «test» o «prueba»). **Nunca** en `la-granja-azul-app`. El script se niega a correr contra producción, contra un id sin «test»/«prueba» o si `LIVE_CONFIRM` no repite el id. No uses el SDK Admin ni cuentas reales del negocio.

`firebase.json`, `.firebaserc` y `lib/firebase_options.dart` apuntan a producción: por eso **todos** los comandos llevan `--project` explícito y el script recibe su configuración por `--dart-define`, sin tocar esos archivos.

#### Autorizaciones necesarias (del propietario)

1. Crear el proyecto de pruebas (por ejemplo `la-granja-azul-test`) con Authentication (correo/contraseña) y Firestore.
2. Desplegar `firestore.rules` **solo** en ese proyecto.
3. Crear las cuentas y los 3 documentos de la sección siguiente.
4. Autorizar la ejecución del script contra ese proyecto.

#### Preparación manual (consola del proyecto de pruebas)

Las reglas exigen **correo verificado**, y la consola no permite marcarlo: usa buzones reales (por ejemplo `tucorreo+admin@…` y `tucorreo+cocina@…`) y abre el enlace de verificación que llega.

1. Authentication → crear 2 usuarios: **Admin** y **Cocina**. Verifica ambos correos y anota sus uid.
2. Firestore → crear `usuarios/{uidAdmin}` con `rol: "admin"`, `nombre: "TEST Admin"`, `activo: true` y los demás campos que pida el modelo `AppUser` (ver `lib/features/users/models/app_user.dart`).
3. Firestore → crear `usuarios/{uidCocina}` con `rol: "cocina"`, `nombre: "TEST Cocina"`, `activo: true` (más los campos de `AppUser`).
4. Firestore → crear `estadoAsistencia/{uidCocina}` con `abierta: true` y `asistenciaId: "test"`. Admin está exento de la asistencia.

Todo lo demás (insumos, categoría, platos, recetas, mesas y pedidos) lo siembra el script con los repositorios reales y las reglas.

#### Comandos (sin ejecutar)

Desde `Isra`, en la raíz del proyecto. Reemplaza los valores; **no pegues contraseñas en el historial compartido**.

```powershell
# 1. Reglas SOLO al proyecto de pruebas (requiere autorización del propietario)
firebase deploy --only firestore:rules --project la-granja-azul-test

# 2. Datos de la app web del proyecto de pruebas (apiKey, appId, senderId)
firebase apps:sdkconfig WEB --project la-granja-azul-test

# 3. Validación con el código real, en Windows de escritorio
flutter run -d windows -t tool/live_advance_check.dart `
  --dart-define=LIVE_PROJECT_ID=la-granja-azul-test `
  --dart-define=LIVE_CONFIRM=la-granja-azul-test `
  --dart-define=LIVE_API_KEY=<apiKey> `
  --dart-define=LIVE_APP_ID=<appId> `
  --dart-define=LIVE_SENDER_ID=<senderId> `
  --dart-define=LIVE_ADMIN_EMAIL=<correo admin> `
  --dart-define=LIVE_ADMIN_PASSWORD=<clave admin> `
  --dart-define=LIVE_COCINA_EMAIL=<correo cocina> `
  --dart-define=LIVE_COCINA_PASSWORD=<clave cocina>
```

Para repetir en el mismo proyecto añade `--dart-define=LIVE_TABLE_BASE=9200` (cada pedido registrado ocupa una mesa; el script usa una mesa nueva por escenario). El script termina con código 0 si todo coincide con lo esperado, 1 si algo no coincide y 2 si una guarda lo bloqueó.

#### Qué prueba cada escenario

| Escenario | Quién | Resultado esperado por diseño |
|---|---|---|
| Barrido de 1 a 8 insumos, normal | Cocina | OK en todos |
| 8 insumos, normal | Admin | OK |
| 9 insumos | Cocina | **La app** rechaza (`AppFailure`), sin escribir nada |
| 8 insumos con faltante: primero sin motivo, luego forzado | Admin | Sin motivo: la app rechaza («stock-insuficiente»). Forzado: OK, con excepción |

El forzado va **al final** porque deja en cero el stock de los insumos 1 a 8.

#### Cómo distinguir los dos tipos de rechazo

| | La **aplicación** rechaza | **Firestore** rechaza |
|---|---|---|
| Excepción | `AppFailure` (p. ej. «El pedido usa más de 8 insumos distintos…») | `FirebaseException`, normalmente `permission-denied` |
| Momento | En `ConsumptionPlanner.plan`, tras leer y **antes** de cualquier `tx.set` | Al confirmar la transacción |
| Efecto | No se escribe nada; sin documento en `descuentosInventario` | No se escribe nada; sin documento en `descuentosInventario` |
| Salida del script | `APP rechaza` | `FIRESTORE permission-denied` |

**Un límite de accesos excedido también se informa como `permission-denied`**, igual que una regla incumplida: por el código o el mensaje no se distinguen. Lo que los separa es el patrón entre filas del barrido, donde todo es igual salvo el número de insumos:

- Pasa con n y falla con n+1 con Cocina, y el emulador acepta 8: es el **límite de accesos** (cada insumo suma un acceso a `getAfter` en `consumptionDone`).
- Falla con Cocina pero pasa con Admin con el mismo n: confirma el límite (Admin evita la consulta de jornada, así que le sobra un acceso).
- Falla con todos los n, incluso con 1: no es el límite; revisa permisos, cuentas, `estadoAsistencia`, correo verificado o las reglas desplegadas.
- `aborted` o `failed-precondition`: conflicto de concurrencia, no de reglas.

El script también consulta con Admin, al final, si quedó el marcador `descuentosInventario/{pedido}` (y `excepcionesInventario/{pedido}` en el forzado) para confirmar que un rechazo no dejó escrituras a medias.

#### Si falla con 8 insumos

Hay que reducir el máximo: bajar `ConsumptionPlanner.maxSupplies` y los números fijos de `firestore.rules` (los `getAfter` de `consumptionDone`, `d.linea < 8`, `insumos <= 8` y el límite de 8 faltantes). No lo cambies sin revisar `descuento.rules.test.js`. Esa corrección es un cambio de código aparte, con su propia autorización.

#### Qué NO valida

- La interfaz (`KitchenScreen`, el diálogo «Falta stock», el flujo mesero → cocina): solo con una compilación de la app apuntando al proyecto de pruebas, con otro `firebase_options` y otro punto de entrada.
- Las reglas de las demás fases, que siguen cubiertas por las pruebas del emulador (`tools/*.rules.test.js`).
- El tope de 20 por transacción con más de 8 insumos: la app no lo permite (máximo 8).
- La concurrencia de dos cocineros a la vez (paso 3 del checklist): se prueba a mano con dos dispositivos.
- Windows de escritorio es el destino previsto: requiere las herramientas de compilación de C++ para Windows. No se probó que el punto de entrada compile.

#### Limpieza

Sin SDK Admin no se puede borrar: las reglas prohíben borrar pedidos, movimientos y marcadores. La limpieza es **eliminar el proyecto de pruebas completo** desde la consola de Firebase (o desactivarlo). Por eso nunca debe usarse un proyecto con datos reales.

### Retiro del sistema antiguo de terminales

El proyecto `la-granja-azul-app` es el Firebase temporal de desarrollo y pruebas,
y el propietario autorizó (2026-11-27) retirar y eliminar definitivamente el
sistema antiguo de terminales **y sus datos asociados**. La asistencia ahora la
registra cada trabajador escaneando el QR que muestran Superadmin, Admin o
Cajero (ver Anexo C).

#### Estado

| Parte | Estado |
|---|---|
| Código de la app (pantallas, rutas, menú, controladores, servicios, permisos, sesión) | **Retirado** (local, sin commit) |
| `firestore.rules` (sin `isTerminal()` ni colecciones de terminales) | **Desplegado el 2026-11-27** |
| Datos en Firebase (documentos y cuentas de Authentication) | **Purgados el 2026-11-27** (38 de 38; ver «Paso 2»). Verificado de nuevo en vivo: Firestore ya no tiene ninguna colección de terminales |
| Herramientas antiguas (`delete_terminal.js`, retiro de cuentas) | Retiradas; se sustituirán por una única herramienta de purga con simulación por defecto |

Un cliente ya **no puede** leer ni escribir `terminales`, `terminalClaves`,
`terminalPruebas` ni `solicitudesEliminacionTerminal` (regla final de denegación
y pruebas en `tools/asistencia.rules.test.js`). Las reglas nuevas se desplegaron el 2026-11-27 (ver «Revisión final de reglas» en Anexo C).

#### Paso 1: auditoría (solo lectura)

```powershell
cd tools; npm install
$env:GOOGLE_APPLICATION_CREDENTIALS = 'C:\ruta\fuera-del-repo\clave.json'
node inventory_terminal_accounts.js          # informe en texto
node inventory_terminal_accounts.js --json   # mismo contenido en JSON
```

No escribe nada (hay pruebas sobre el código y sobre el estado de los
emuladores). Informa de:

- cada cuenta candidata con su veredicto (`TERMINAL EXCLUSIVA`, `EXCLUIDA` con el
  criterio incumplido, o `SIN CUENTA AUTH`), y los documentos que tiene
  (`terminales`, `terminalClaves`, `terminalPruebas`, solicitud de eliminación);
- sus referencias: asistencias (`terminalId`), auditoría y tokens;
- la clasificación de `qrTokens`: del **sistema nuevo** (nunca se tocan), antiguos
  usados y referenciados por una asistencia (**se conservan**: son historia de
  trabajadores reales), antiguos usados sin asistencia y antiguos sin usar
  (**residuos**);
- los registros de auditoría del sistema antiguo de terminales.

#### Paso 1b: simulación de la purga (solo lectura)

```powershell
cd tools
$env:GOOGLE_APPLICATION_CREDENTIALS = 'C:utauera-del-repoclave.json'
node purge_terminals_dryrun.js
```

Verifica solo los elementos autorizados por el propietario (3 UIDs, 8 `qrTokens`, 21 ids de `auditoria`, documentos de `terminales` y `terminalPruebas`), excluye con motivo los que no coincidan y escribe `tools/informes/purga_terminales_simulacion.txt`. **No existe modo de eliminación**; `tools/terminal_purge_plan.test.js` comprueba que el código no contiene escrituras. La ejecución real requiere aprobación expresa.

#### Paso 1c: respaldo y reverificación previos (solo lectura)

Después de la simulación (38 candidatos aprobados como lista), `node prepare_purge_backup.js` vuelve a consultar Firebase, compara con el informe anterior, excluye lo que haya cambiado, guarda en `tools/backups/purga_terminales_<fecha>/` (fuera de git, confidencial) un respaldo con manifiesto SHA-256 y escribe `tools/informes/purga_terminales_previa.txt`. No guarda hash de contraseña de Authentication. **Sigue sin existir ninguna eliminación implementada.**

#### Paso 2: purga real autorizada (2026-11-27)

El propietario autorizó eliminar exactamente los 38 elementos del informe previo. `tools/execute_terminal_purge.js --backup <carpeta> --confirmar ELIMINAR-38` verifica el respaldo (SHA-256), vuelve a consultar Firebase y **aborta sin borrar nada** ante cualquier diferencia; si falla a mitad, se detiene e informa eliminados y pendientes. No toca `terminalClaves`, `solicitudesEliminacionTerminal`, asistencias, perfiles ni otras cuentas. Escribe `tools/informes/purga_terminales_resultado.txt`. **Estado: EJECUTADA el 2026-11-27 (17:52 UTC): 38 de 38 eliminados** (3 cuentas de Authentication, 3 `terminales`, 3 `terminalPruebas`, 8 `qrTokens`, 21 `auditoria`); verificación en vivo correcta. Quedan: 6 asistencias, 5 perfiles, 14 `qrTokens`, 9 `auditoria`, 5 cuentas de Authentication. Respaldo local: `tools/backups/purga_terminales_2026-11-27T17-38-05-625Z` (confidencial, fuera de git). Resultado: `tools/informes/purga_terminales_resultado.txt`. Reglas nuevas desplegadas el 2026-11-27. Los scripts de simulación, búsqueda y respaldo siguen siendo de solo lectura.

#### Qué es una «cuenta de terminal exclusiva»

Cumple las **cuatro** condiciones (`tools/lib/terminal_criteria.js`):

1. existe `terminales/{uid}`;
2. **no** existe `usuarios/{uid}` (ni trabajador, ni Caja, ni Admin, ni Superadmin);
3. su correo no está en `correos` y su UID no está en `correos`/`documentos`;
4. su UID nunca aparece como trabajador (`asistencias.uid`) ni como actor
   (`auditoria.actorUid`); solo como `terminalId`.

Si falla cualquiera, la cuenta queda **EXCLUIDA** y no se propone para
eliminación.

#### Propuesta de eliminación (a aprobar tras la auditoría)

| Dato | Propuesta |
|---|---|
| Cuentas de Authentication de terminales **exclusivas** | Eliminar |
| `terminales/{uid}`, `terminalClaves/{uid}`, `terminalPruebas/{uid}` de esas cuentas | Eliminar |
| `solicitudesEliminacionTerminal/*` | Eliminar (sin utilidad) |
| `qrTokens` antiguos **sin usar** o **usados sin ninguna asistencia** | Eliminar (residuos) |
| `qrTokens` antiguos usados y referenciados por una asistencia | **Conservar** |
| `qrTokens` del sistema nuevo (`generadorUid`) | **Conservar** |
| `asistencias` (aunque tengan `terminalId`): son de trabajadores reales | **Conservar** |
| `auditoria` del sistema antiguo (actor: el Superadmin real) | **Conservar** salvo orden expresa |
| `usuarios` y cualquier cuenta con perfil | **Nunca** se tocan |

Nada se ejecuta sin la aprobación expresa del propietario sobre la lista exacta
que muestre la auditoría.


---

## Anexo G. Plan de mejoras e informe de cumplimiento de la rúbrica

> Procedente de `PLAN_MEJORAS_RUBRICA.md` (2026-11-27, con avances hasta la Fase 5) y de `INFORME_CUMPLIMIENTO_RUBRICAS.md` (2026-11-28, anterior a las fases 1 a 5). **Las cifras de estos dos documentos están superadas** por la sección 13; se conservan por sus esquemas técnicos, la lectura criterio por criterio de la rúbrica, las tareas y los riesgos.


### Plan de mejoras según la rúbrica DAE-FR-19 — La Granja Azul

**Fecha de elaboración:** 2026-11-27 · **Rama revisada:** `Isra` (con cambios sin confirmar en el árbol de trabajo)
**Asignatura:** Desarrollo de sistemas multiplataforma · Ingeniería de Sistemas · ciclo VI · plan 2024-I
**Propósito:** guía de trabajo del equipo para llegar al nivel de logro más alto posible en las tres evidencias de la rúbrica.

> Este documento **solo diagnostica y planifica**. No se modificó código, ni documentos académicos, ni se hizo commit, push o despliegue para escribirlo.

---

#### Actualización del diagnóstico — Fase 0 (2026-11-28)

> **Lo que sigue prevalece sobre las cifras y afirmaciones del resto del documento**, que se conserva como registro del diagnóstico del 2026-11-27. Fuente: Anexo G (2026-11-28) y revisión del código. Las funcionalidades principales ya fueron verificadas por el propietario; aquí solo se evalúan brechas de la rúbrica.

##### Brechas del plan original que ya están resueltas (o resueltas en parte)

| Brecha original | Estado hoy | Evidencia |
|---|---|---|
| Sin consumo de API REST (2.3, 3.2) | **Resuelta** (con otras APIs; no feriados) | `http` en `pubspec.yaml`; `settings/services/frankfurter_client.dart`, `inventory/barcode/product_lookup.dart`, `product_image.dart`, `identity/services/factiliza_proxy_provider.dart`; pruebas `settings_test`, `supply_barcode_test`, `identity_test` |
| `shared_preferences` sin uso (A3a) | **Resuelta** | `settings/repositories/preferences_repository.dart` (`LocalPreferencesCache`, `RatesCache`) |
| Sin i18n (A2a) | **Base resuelta**; migración **avanzada** (A2b, Fase 3) | ARB es/en con 1 017 claves cada uno, 112 archivos consumen traducciones, 636 pruebas verdes; quedan 264 literales candidatos heurísticos (de 1 432), no un porcentaje exacto |
| Archivos sin confirmar: 49 | 28 | `git status` |
| Llamadas a servicios desde widgets: 12 | **Fase 1:** 15 → 11 con la misma búsqueda `ref.read(…Service…Provider)` del plan (en 12 → 10 archivos); además quedan llamadas en varias líneas (p. ej. 4 en `inventory_dialogs.dart`) | §5 §1 |
| `Notifier`: 2 | 4 (+ 2 ViewModels de acciones) | `AuthController`, `PreferencesController`, `ExchangeRatesController`, `StaffQueryNotifier`; `InventoryActions`, `ReservationActions` |
| Documentación `///`: 740 líneas | 1069 + 17 clases/contratos documentados en Fase 1 | |

##### Brechas que siguen abiertas — solo lo necesario para el nivel Destacado

| ID | Criterio | Tarea | Por qué es necesaria para Destacado |
|---|---|---|---|
| ~~A3b~~ **Hecha (Fase 2)** | 2.2 (30 %) | SQLite (Drift) con caché de la carta y sincronización desde Firestore | Implementada y probada en automático; falta comprobarla en dispositivos y navegador |
| **A3c** (parcial; SQLite verificado en 3 plataformas, persistencia del SDK sin verificar) | 2.2 | Persistencia de Firestore | Activada de forma explícita en Android y Windows; **sin probar en dispositivo**; web sin persistencia del SDK (la copia offline es SQLite WASM) |
| **A2b** | 3.3 (30 %) | Completar la migración de textos a ARB (alcance real declarado) | Destacado pide internacionalización completa; el README admite traducción incompleta |
| **M3** | 3.3 | Accesibilidad: `Semantics`, 48 dp, escala de texto, `meetsGuideline` | Se nombra en el nivel Destacado; hoy 3 `Semantics` |
| **M4** | 3.3 | `integration_test` (1–2 flujos), CI, cobertura | Calidad profesional demostrable; no existen |
| **M5** | 2.1, 3.2 | Pruebas físicas (checklists) y desplegar reglas pendientes en un proyecto de pruebas | «Libre de errores», seguridad e interoperabilidad solo se demuestran en real; 0 casillas marcadas |
| **M2 (resto)** | 3.1 (40 %) | Migrar las llamadas restantes a ViewModels, módulo a módulo | Arquitectura «rigurosa»; Fase 1 cubrió inventario (compras, recetas, insumos) y reservaciones (editor) |
| **M6 (resto)** | 1.1 (40 %) | `dart doc` funcional (hoy falla, ver Fase 1), dividir archivos grandes, completar `///` en modelos | Destacado pide código «documentado» |
| **A5** | evidencia académica | Alinear el LRPD con el código | El LRPD no está en el repositorio |

Quedan **fuera** del camino a Destacado y se descartan por ahora: API de feriados (A4 se cumplió con otras APIs), publicación en Hosting (B3), medición de rendimiento (B4), formatos por *locale* ampliados (B2).

##### Fase 2 (2026-11-28) — SQLite y caché
**Cierre técnico (2026-11-28):** corregidos los platos huérfanos (se conserva la copia previa), la guarda por reloj (eliminada), un borrado en cascada por listas vacías (hallado ejecutando la app) y el manual; verificación real con `tool/sqlite_probe.dart` en Windows, emulador Android y Chrome headless (2 corridas cada uno, persistencia entre cierres). Sigue pendiente: dispositivo físico, Firestore real y modo avión real.

Hecha: SQLite con Drift (`lib/core/local/`), `CachedMenuRepository` (Decorator) con sincronización Firestore→SQLite, aviso de copia guardada o desactualizada, migraciones por pasos (aún sin migraciones reales), 38 pruebas nuevas, compilación verificada en Android (APK debug), Windows (debug) y web. **No verificado:** ejecución en dispositivos y navegador. Detalle en §5 §8 y Anexo C.

##### Fase 1 (2026-11-28) — Arquitectura, POO y documentación
Hecha: ver §5 (MVVM real, SOLID, patrones y POO con archivos reales), `InventoryActions` y `ReservationActions` (ViewModels), documentación `///` de 7 servicios y 10 contratos de repositorio, pruebas `test/features/view_model_actions_test.dart`. Resultados y límites en Anexo C, sección «Fase 1 del plan de rúbrica».

---

#### 0. Cómo leer este documento

| Si eres… | Lee primero |
|---|---|
| Cualquier integrante | §1 (qué pide la rúbrica), §3 (resumen), §8 (matriz de cumplimiento) |
| Quien programa | §4 (hallazgos por criterio), §6 (soluciones técnicas), §7 (fases) |
| Quien redacta el LRPD | §4 (discrepancias con el documento), §10 (evidencias) |

**Fuentes consultadas (todas leídas, no supuestas):**

1. `DAE-FR-19 Formato de Rúbrica de Evaluación de los Aprendizajes (V.1.0)-DSM.pdf` (3 evidencias, 9 criterios).
2. El código del proyecto (`lib/`, `test/`, `pubspec.yaml`, `firestore.rules`, `tools/`, `docs/`, `README.md`).
3. El texto del documento `LRPD - Multiplataformas.docx` (extraído durante esta sesión). Existe además `LRPD - Multiplataformas - FINAL corregido.docx` en Descargas; **no se volvió a leer esa versión para este plan**, así que las afirmaciones del documento se contrastan con el texto de la primera.

**Verificaciones ejecutadas hoy:** `flutter analyze lib test` sin errores y `flutter test` con 356 pruebas pasando. **No se ejecutó** la app en un dispositivo real, ni las pruebas de reglas con el emulador de Firebase (`tools/*.rules.test.js`), ni se midió cobertura.

**Regla de este plan:** algo se marca como "existe" solo si se encontró en el código. Que el LRPD lo mencione no basta.

---

#### 1. La rúbrica, criterio por criterio

La rúbrica tiene **tres evidencias** (todas con "Nivel de medición 02"). Cada una se califica con 3 criterios y la nota es la suma ponderada. Niveles: **Destacado 17-20 · Logrado 14-16 · En proceso 11-13 · En inicio 00-10**.

> Nota sobre el PDF: el texto de las columnas "Criterios" y "Peso" está maquetado en bloques. Se asignó cada criterio a su peso y a su fila por orden de aparición; conviene que el equipo lo confirme mirando el PDF.

##### Evidencia 1 — Prototipo funcional navegable con múltiples pantallas y gestión básica del estado

| # | Criterio | Peso | Destacado (17-20) | Logrado (14-16) | En proceso (11-13) | En inicio (00-10) |
|---|---|---|---|---|---|---|
| 1.1 | Estructura de la aplicación con **POO en Dart** | 40 % | Solución organizada, modular y escalable; clases, objetos, **encapsulamiento, herencia y reutilización**; código limpio, **documentado**, con buenas prácticas | Aplica adecuadamente los principales conceptos de POO con estructura funcional y organizada | Aplica parcialmente POO; limitaciones en organización o reutilización | Dificultades que afectan la funcionalidad y estructura |
| 1.2 | **Interfaces** multiplataforma: composición de widgets y **navegación** entre pantallas | 30 % | Interfaces atractivas, funcionales y **responsivas**; widgets, layouts y componentes correctos; navegación fluida y coherente | Interfaces funcionales con widgets de Flutter y navegación correcta entre las pantallas requeridas | Interfaces básicas con limitaciones en composición o navegación | Interfaces incompletas o con errores que afectan navegación e interacción |
| 1.3 | **Gestión básica de estado** | 30 % | Estado gestionado eficientemente con herramientas adecuadas; **actualización dinámica de la interfaz, consistencia de datos** | Gestión básica adecuada; interacciones y componentes funcionan | Gestión parcial; inconsistencias o comportamientos inesperados | No logra implementarla; afecta el funcionamiento general |

##### Evidencia 2 — Módulo funcional de negocio: Login, Formularios, CRUD, Consumo de API, Base de datos local y Sincronización/almacenamiento en Firebase

| # | Criterio | Peso | Destacado (17-20) | Logrado (14-16) | En proceso (11-13) | En inicio (00-10) |
|---|---|---|---|---|---|---|
| 2.1 | **Interfaces avanzadas, autenticación** y funcionalidades de negocio | 40 % | Interfaces modernas, intuitivas y responsivas; **autenticación segura**; **formularios validados**; experiencia **excelente y libre de errores** | Interfaces, autenticación y formularios funcionales que cumplen los requerimientos | Implementación parcial; limitaciones en validación, navegación o experiencia | Deficiencias significativas en interfaces, autenticación o formularios |
| 2.2 | **Persistencia**: almacenamiento **local** y servicios en la **nube** | 30 % | Almacenamiento local **y sincronización con Firebase** eficientes; **integridad, disponibilidad y consistencia**; maneja **actualización y recuperación** | Mecanismos de almacenamiento local y persistencia en la nube que gestionan correctamente la información | Persistencia parcial; problemas de sincronización, almacenamiento o recuperación | No logra persistencia local o remota |
| 2.3 | **Servicios web (API) y CRUD** que automatizan procesos | 30 % | **CRUD completo** + consumo de **APIs** seguro y eficiente; gestiona solicitudes, respuestas, **excepciones y validaciones** | CRUD y consumo de APIs correctos para el módulo | CRUD o consumo de APIs parcial, con errores o limitaciones | Dificultades para integrar servicios web o CRUD |

##### Evidencia 3 — Proyecto Integrador Final: Arquitectura MVC/MVVM/BLoC, gestión avanzada del estado, consumo de servicios, Firebase, Internacionalización, Plugins especializados

| # | Criterio | Peso | Destacado (17-20) | Logrado (14-16) | En proceso (11-13) | En inicio (00-10) |
|---|---|---|---|---|---|---|
| 3.1 | **Arquitectura empresarial**, patrones de diseño y **gestión avanzada del estado** | 40 % | Arquitectura **MVC, MVVM o BLoC** rigurosa; **patrones de diseño y principios SOLID**; gestión avanzada del estado; escalable, mantenible, diseño profesional | Arquitectura y mecanismos de estado adecuados que garantizan funcionamiento y organización | Arquitectura o estado parciales; inconsistencias en organización o flujo de datos | Arquitectura poco definida o mal implementada |
| 3.2 | **Integración de servicios**, nube y **plugins/paquetes especializados** | 30 % | Integra eficientemente servicios web, Firebase, APIs, bases de datos y plugins; **interoperabilidad, seguridad y rendimiento** | Integra adecuadamente servicios externos, Firebase y plugins requeridos | Integración parcial; limitaciones de comunicación, sincronización o funcionalidad | Dificultades en la integración |
| 3.3 | Solución **multiplataforma con calidad, internacionalización y experiencia de usuario** | 30 % | Aplicación completa y de calidad profesional con **internacionalización, usabilidad, accesibilidad** y UX consistente; responde a los requerimientos; **liderazgo y responsabilidad** | Aplicación funcional con **mecanismos básicos de internacionalización**; cumple los requerimientos principales | Parcialmente funcional; limitaciones en **internacionalización**, calidad o UX | Solución incompleta o con deficiencias significativas |

**Lo que la rúbrica exige expresamente y hay que poder demostrar:** POO documentada · navegación · estado · login + formularios validados · CRUD · **consumo de API** · **base de datos local** · sincronización con Firebase · **MVC/MVVM/BLoC** · **SOLID y patrones** · plugins · **internacionalización** · **accesibilidad** · liderazgo/responsabilidad.

---

#### 2. Qué existe realmente en el proyecto (verificado en el código)

Cada fila indica cómo se comprobó, para que cualquiera pueda repetirlo.

| Requisito | Estado | Evidencia encontrada |
|---|---|---|
| Código Flutter/Dart multiplataforma | ✅ Existe | Carpetas `android/`, `windows/`, `web/`; 175 archivos `.dart` en `lib/` |
| Organización modular por capas | ✅ Existe | `lib/features/<módulo>/{models,repositories,services,controllers,screens,widgets}` (15 módulos) y `lib/core/` |
| POO: abstracciones e interfaces | ✅ Existe | 17 archivos con repositorios abstractos (`abstract interface class …Repository`) y su implementación Firestore; 29 `enum` |
| POO: herencia / jerarquías | 🟡 Parcial | Jerarquías selladas (`SessionState`, `GuardOutcome`, `ScanDecision`, `AppFailure`); 10 modelos con `extends Equatable`. **No hay `mixin`** en el código |
| Encapsulamiento y reutilización | ✅ Existe | Modelos inmutables, servicios, widgets compartidos en `lib/core/widgets` (`AppDialog`, `AppDropdown`, `form_kit`, `ui_kit`…) |
| Documentación del código | 🟡 Parcial | 740 líneas de comentarios `///`; no hay documentación generada (`dart doc`) ni guía de estilo |
| Navegación | ✅ Existe | `go_router` 18: `lib/core/routing/` (27 referencias a `AppRoute` en el router), `redirect` por sesión y rol, panel lateral `StaffShell` |
| Interfaces responsivas | ✅ Existe (sin revisión completa) | `Breakpoints`, `PageBody`, `FormRow`; login, dashboard y formularios revisados en capturas; **no todas las pantallas se revisaron** (ver README, fila "Renovación visual") |
| Gestión de estado | 🟡 Parcial | Riverpod 3: 34 `StreamProvider`, 41 `Provider`, 4 `FutureProvider`, 3 `StateProvider`, **solo 2 `Notifier`** (`AuthController`, `StaffQueryNotifier`). Predominan streams de Firestore; el estado de formularios y acciones vive casi siempre en `StatefulWidget` |
| Lógica de negocio fuera de la UI | 🟡 Parcial | Hay servicios y validadores probados, **pero 10 archivos de `screens/` y `widgets/` llaman directamente a servicios** con `ref.read(…ServiceProvider)` (12 llamadas), p. ej. `PurchaseDialog` en `inventory_dialogs.dart` |
| Archivos grandes (riesgo de SRP) | 🟡 | `inventory_dialogs.dart` (898 líneas), `attendance_admin_screen.dart` (578), `reports_screen.dart` (505), `supplies_screen.dart` (404) |
| Login y autenticación | ✅ Existe | Firebase Auth (`firebase_auth`), verificación de correo, recuperación de contraseña, usuario inactivo → acceso denegado; `AuthRedirect` con pruebas |
| Autorización por roles | ✅ Existe | `PermissionService`, `firestore.rules` (21 reglas `allow delete: if false`), prueba de alineación rol↔reglas |
| Formularios validados | ✅ Existe | `Validators` (`test/core/validators_test.dart`), formularios de personal, compras, mesas, carta, etc. |
| CRUD | ✅ Existe (con baja lógica) | Personal, mesas, carta/platos, insumos, proveedores, compras, utensilios, reservas. **Casi no hay borrado físico** (reglas `delete: false`): se usa baja/cancelación. Hay que explicarlo al docente |
| Firebase | ✅ Existe | `firebase_core`, `firebase_auth`, `cloud_firestore`; **no** hay Storage, Functions ni Hosting configurados (las fotos de platos se guardan como bytes en Firestore) |
| **Consumo de API REST** | ❌ **No existe** | No hay paquete `http`/`dio` en `pubspec.yaml` ni llamadas HTTP en `lib/`. `url_launcher` solo abre un enlace `wa.me` (invitación por WhatsApp, `whatsapp_invite.dart`), eso **no es consumir una API**. El SDK de Firestore no se considera "API REST" |
| **Base de datos / almacenamiento local** | ❌ **No existe** | `shared_preferences` está **declarado en `pubspec.yaml` pero no se importa en ningún archivo de `lib/` ni `test/`**. No hay `sqflite`, `drift`, `hive` ni similares. La persistencia offline de Firestore **no está configurada explícitamente** y no se ha probado |
| **Internacionalización** | ❌ **No existe** | No hay `flutter_localizations` ni `intl` en `pubspec.yaml`, ni `l10n.yaml`, ni archivos `.arb`, ni `supportedLocales`/`localizationsDelegates`. Todos los textos están escritos en español dentro del código (≥ 193 `Text('…')` literales, más validadores y mensajes de error) |
| Plugins especializados | ✅ Existe | `qr_flutter` (generar QR), `mobile_scanner` (cámara/QR), `image_picker` (fotos), `image` (compresión), `url_launcher` |
| Accesibilidad | ❌/🟡 Mínima | Solo 2 usos de `Semantics` (logotipo); ~19 `tooltip`; **sin manejo de escala de texto** (`textScaler`), sin auditoría de contraste ni pruebas de accesibilidad |
| Calidad / pruebas | 🟡 | `flutter_lints` activo; 24 archivos de prueba Flutter (356 pruebas, pasan hoy); pruebas de reglas Firestore en `tools/*.rules.test.js` (no ejecutadas hoy). **No hay `integration_test`, ni CI (`.github/` no existe), ni cobertura medida** |
| Prueba en dispositivo real | ❌ Pendiente | El README y Anexo H indican que las pruebas físicas de las fases 2 a 8 siguen pendientes |
| Documentación de usuario | ✅ Existe | `docs/MANUAL_DE_USUARIO.md``, `README.md`, checklists |

##### Discrepancias entre el LRPD y el código (hay que corregirlas, no ocultarlas)

1. **SharedPreferences.** El documento lo presenta como tecnología usada ("se utilizará SharedPreferences para almacenar localmente…", glosario y tabla de tecnologías), pero **el código no lo usa**. O se implementa (recomendado, ver A3) o se retira del documento.
2. **Persistencia offline.** El LRPD (4.2.3) dice con razón que el comportamiento "deberá verificarse en las pruebas de compatibilidad, en especial en Windows". Esa verificación **no existe todavía**.
3. **Patrón arquitectónico.** El LRPD describe capas con controladores Riverpod y repositorios tras interfaces (correcto), pero **no nombra** MVC/MVVM/BLoC. La rúbrica de la evidencia 3 exige nombrarlo y demostrarlo.
4. **Internacionalización, API REST y accesibilidad** no aparecen como funcionalidades implementadas porque no lo están: no deben figurar como logradas.

---

#### 3. Resumen ejecutivo

**Lo que ya favorece al equipo:** arquitectura por capas con repositorios abstractos, Riverpod, `go_router` con control por rol, Firebase Auth + Firestore con reglas de seguridad, formularios validados, CRUD completo con baja lógica, plugins reales (QR, cámara, imágenes), 356 pruebas pasando y una interfaz recién renovada.

**Lo que hoy impide los niveles más altos (en orden de gravedad):**

1. 🔴 **No hay consumo de API REST** (pedido explícito en las evidencias 2 y 3).
2. 🔴 **No hay base de datos ni almacenamiento local** (evidencia 2, criterio de 30 %).
3. 🔴 **No hay internacionalización** (evidencia 3, criterio de 30 %).
4. 🟠 **La arquitectura no está formalizada** como MVVM (o MVC/BLoC) ni se demuestran SOLID/patrones; hay lógica de negocio en widgets y archivos muy grandes.
5. 🟠 **Gestión "avanzada" del estado limitada:** casi todo son streams; poco uso de `Notifier`/`AsyncNotifier` para acciones y formularios.
6. 🟠 **Accesibilidad casi inexistente.**
7. 🟡 **Faltan evidencias reales:** pruebas en dispositivo, pruebas de integración, CI, cobertura.

**Estimación orientativa del nivel actual** (hipótesis del equipo para priorizar, **no es una nota**; la califica el docente):

| Evidencia | Criterio | Nivel probable hoy | Nivel alcanzable si se ejecuta el plan |
|---|---|---|---|
| 1 | 1.1 POO | Logrado | Destacado (documentar, mixins/herencia explícita, SOLID demostrado) |
| 1 | 1.2 Interfaces y navegación | Logrado–Destacado | Destacado (revisión visual completa + responsivo comprobado) |
| 1 | 1.3 Estado básico | Logrado | Destacado (consistencia demostrada) |
| 2 | 2.1 Interfaces + auth + formularios | Logrado | Destacado (prueba física y sin errores) |
| 2 | 2.2 Persistencia local + nube | **En proceso** (solo nube) | Logrado–Destacado |
| 2 | 2.3 API + CRUD | **En proceso** (CRUD sí, API no) | Logrado–Destacado |
| 3 | 3.1 Arquitectura y estado avanzado | Logrado | Destacado |
| 3 | 3.2 Integración servicios/plugins | **En proceso–Logrado** (sin API) | Destacado |
| 3 | 3.3 Calidad, i18n, UX, accesibilidad | **En proceso** (sin i18n, sin a11y) | Logrado–Destacado |

---

#### 4. Análisis y recomendaciones por criterio

Cada criterio sigue el mismo formato: **situación actual · deficiencia · mejora recomendada · cómo implementarla · archivos afectados · pruebas · evidencias para el docente.** Los identificadores (A1, M2…) remiten a las fases del §7.

##### 1.1 — POO en Dart (Evidencia 1, 40 %)

- **Situación actual:** repositorios abstractos + implementaciones Firestore, modelos inmutables con `Equatable`, jerarquías selladas, enums, servicios y validadores puros. Buena reutilización de widgets.
- **Deficiencia:** no se usan `mixin`; la herencia se limita a jerarquías selladas; muchos widgets/archivos largos mezclan presentación y orquestación; la documentación `///` es irregular y no hay documentación generada.
- **Mejora recomendada:** (a) completar la documentación `dartdoc` de las clases públicas de `core/` y de un módulo de referencia; (b) introducir uno o dos `mixin` con sentido real (p. ej. un mixin de "guardia de solicitudes" o de validación reutilizable); (c) dividir los archivos de más de ~400 líneas; (d) documentar con diagrama de clases qué clases ejemplifican encapsulamiento, herencia, polimorfismo y abstracción.
- **Cómo implementarlo:** extraer cada diálogo de `inventory_dialogs.dart` a su propio archivo; comentar con `///` (propósito, parámetros, errores); generar `dart doc` y adjuntar la salida; actualizar la Figura 2 del LRPD con clases reales.
- **Archivos afectados:** `lib/core/**`, `lib/features/inventory/widgets/inventory_dialogs.dart`, `lib/features/attendance/screens/attendance_admin_screen.dart`, `lib/features/reports/screens/reports_screen.dart`, `lib/core/async/request_guard.dart` (candidato a mixin).
- **Pruebas:** `flutter analyze` sin advertencias; las pruebas existentes deben seguir pasando tras dividir archivos (refactor sin cambio funcional).
- **Evidencias:** salida de `dart doc`, diagrama de clases con los 4 pilares, tabla "pilar de POO → clase y archivo", antes/después del tamaño de archivos.

##### 1.2 — Interfaces multiplataforma y navegación (Evidencia 1, 30 %)

- **Situación actual:** `go_router` con redirección por rol, panel lateral responsivo, diálogos y formularios unificados, login renovado. Las plataformas existen (`android/`, `windows/`, `web/`).
- **Deficiencia:** la renovación visual **no se ha revisado en todas las pantallas** (README); no hay prueba de responsive sistemática por rol; no hay evidencia de ejecución en Android real.
- **Mejora recomendada:** recorrido visual completo (escritorio, tablet, celular) por cada rol; completar el rediseño de formularios restantes; añadir pruebas de "sin desbordes" por módulo (ya existe un patrón en `login_flow_test.dart`).
- **Cómo implementarlo:** reutilizar el patrón de pruebas con `tester.view.physicalSize` para 390×800, 800×1000 y 1440×900 en cada pantalla principal; capturar pantallas con una prueba temporal (como se hizo en la renovación visual).
- **Archivos afectados:** `lib/features/*/screens`, `test/features/*_test.dart`.
- **Pruebas:** pruebas de no-desborde por módulo; prueba de navegación por rol (`login_flow_test`, `auth_redirect_test` ya existen).
- **Evidencias:** capturas por rol y tamaño, mapa de navegación (diagrama de rutas), video corto del recorrido.

##### 1.3 — Gestión básica de estado (Evidencia 1, 30 %)

- **Situación actual:** Riverpod con 34 `StreamProvider` que mantienen la interfaz sincronizada con Firestore en tiempo real; `AuthController` y `StaffQueryNotifier` como `Notifier`.
- **Deficiencia:** el estado de acciones (guardar, cargar, error) se maneja localmente en cada diálogo; la consistencia entre pantallas depende de los streams.
- **Mejora recomendada:** documentar el flujo de datos (stream → provider → pantalla) como evidencia de actualización dinámica y consistencia; ver M2 para estandarizar el estado de acciones.
- **Archivos afectados:** `lib/features/*/controllers/*.dart`.
- **Pruebas:** una prueba que demuestre actualización en vivo (hay ejemplos: `login_flow_test` "al registrar la entrada gana acceso… en vivo").
- **Evidencias:** diagrama de flujo de estado, la prueba anterior, video de dos dispositivos/ventanas viendo el mismo cambio.

##### 2.1 — Interfaces avanzadas, autenticación y funcionalidades de negocio (Evidencia 2, 40 %)

- **Situación actual:** autenticación Firebase con verificación de correo, recuperación, bloqueo de inactivos y roles; formularios validados; módulos de negocio completos en código (pedidos, caja, inventario, reservas, asistencia QR…).
- **Deficiencia:** "excelente y libre de errores" exige prueba real; **las pruebas físicas están pendientes**; hay reglas por desplegar según el README; no hay política de contraseñas documentada más allá de `Validators.password`.
- **Mejora recomendada:** ejecutar los checklists físicos (Anexo H), validar contra Firebase real (Anexo F), documentar la política de contraseñas y el manejo de errores de autenticación.
- **Cómo implementarlo:** desplegar reglas en el proyecto Firebase de pruebas (no en producción sin acuerdo), correr `tools/*.rules.test.js` con el emulador, ejecutar el flujo en un teléfono Android y en Windows.
- **Archivos afectados:** ninguno de código si todo funciona; correcciones puntuales si aparecen fallos.
- **Pruebas:** reglas con emulador; flujo de login por rol en dispositivo; casos de error (contraseña errónea, usuario inactivo, sin red).
- **Evidencias:** checklists completados con fecha, capturas del dispositivo, salida de las pruebas de reglas, video del flujo login → módulo.

##### 2.2 — Persistencia local y en la nube (Evidencia 2, 30 %) — 🔴 brecha principal

- **Situación actual:** persistencia en la nube sólida (Firestore con reglas, transacciones, índices). **Persistencia local inexistente** (ver §2).
- **Deficiencia:** la rúbrica pide almacenamiento local y sincronización; hoy solo hay nube. El LRPD afirma SharedPreferences, que no se usa.
- **Mejora recomendada (en dos niveles):**
  1. **Mínimo viable (A3a):** usar `shared_preferences` (ya declarado) para preferencias reales: idioma elegido, último filtro/pestaña, último correo (opcional). Cumple "almacenamiento local" básico y alimenta la i18n.
  2. **Para nivel alto (A3b):** una **base de datos local** (candidatas: `drift` sobre SQLite, `sqflite`, `hive`; **verificar en pub.dev compatibilidad con Flutter 3.47/Dart 3.13 y con Android + Windows + web antes de elegir**) como **caché de lectura** de la carta, categorías, mesas e insumos, con sincronización desde Firestore y lectura sin conexión.
  3. **Persistencia nativa de Firestore (A3c):** configurarla de forma explícita (`Settings(persistenceEnabled: true)` según plataforma) y **probarla**; es un complemento, no sustituye a la BD local porque la gestiona el SDK y el docente puede no considerarla "base de datos local".
- **Cómo implementarlo (A3b):** definir `LocalCatalogRepository` (interfaz) con implementación en la BD local; un `CachedMenuRepository` que decora al `FirestoreMenuRepository` existente (patrón **Decorator/Repository**): lee de Firestore, escribe en local y, si no hay red, sirve lo local. Estrategia de conflicto: "el servidor gana" (Firestore es la fuente de verdad). **No encolar** pagos, descuentos de inventario ni cierres de caja sin conexión: requieren transacciones (el propio LRPD lo indica) y las reglas lo impedirían.
- **Archivos afectados:** `pubspec.yaml`, `lib/main.dart` (inyección), `lib/features/menu/repositories/`, `lib/features/menu/controllers/menu_providers.dart`, nuevo `lib/core/local/`.
- **Pruebas:** unitarias de la BD en memoria (CRUD local), prueba del decorador con repositorio remoto simulado que falla (debe servir lo local), prueba de sincronización (cambio remoto → se actualiza lo local), prueba de recuperación (arranque sin red con datos previos).
- **Evidencias:** esquema de la BD local, diagrama de sincronización, video con modo avión mostrando la carta, salida de pruebas, texto corregido en el LRPD (4.2.4 y 4.3).

##### 2.3 — Servicios web (API) y CRUD (Evidencia 2, 30 %) — 🔴 brecha principal

- **Situación actual:** CRUD funcional en varios módulos (con baja lógica por decisión de seguridad). **Ninguna API REST consumida.**
- **Deficiencia:** la rúbrica exige consumir una API con manejo de solicitudes, respuestas, excepciones y validaciones.
- **Mejora recomendada (A4):** integrar **una** API REST pública **sin clave** que aporte valor real al restaurante, p. ej. **feriados de Perú** (la API pública Nager.Date ofrece feriados por país y año) para avisar en reservas y horarios que una fecha es feriado. **Verificar antes de adoptarla:** disponibilidad, términos de uso, formato de respuesta, límites y cobertura de Perú; si no cumple, buscar otra equivalente. Evitar APIs con datos personales (p. ej. consulta de DNI) por la Ley 29733 citada en el propio LRPD, y evitar claves secretas en el cliente.
- **Cómo implementarlo:** añadir el paquete `http` (única dependencia nueva justificada por la rúbrica); `core/api/HolidayApiClient` (interfaz) + implementación HTTP con *timeout*, códigos de estado, `try/catch` hacia `AppFailure` (ya existe `ErrorMapper`), validación del JSON y modelo `Holiday`; `HolidayRepository`; `holidaysProvider` (`FutureProvider.family` por año) con caché local (conecta con A3b); uso en `reservation_editor.dart` (aviso) y selector de fecha. Degradar con elegancia si no hay red.
- **Archivos afectados:** `pubspec.yaml`, nuevo `lib/features/holidays/{models,repositories,controllers}`, `lib/features/reservations/widgets/reservation_editor.dart`, `lib/main.dart`.
- **Pruebas:** con `MockClient` de `package:http/testing.dart`: respuesta 200, JSON malformado, 404/500, *timeout*, sin red; prueba de widget del aviso de feriado.
- **Evidencias:** documentación del endpoint usado, capturas del aviso, salida de pruebas, tabla de casos de error manejados, diagrama de secuencia de la llamada.

##### 3.1 — Arquitectura, patrones y estado avanzado (Evidencia 3, 40 %)

- **Situación actual:** capas por módulo, interfaces de repositorio, inyección con Riverpod (`overrideWithValue` en `main.dart`), servicios puros probados, `AuthRedirect` con lógica pura. En la práctica es un **MVVM con Riverpod** (Vista = screens/widgets, ViewModel = controladores/providers, Modelo = models + repositories), pero **no está nombrado ni aplicado de forma uniforme**.
- **Deficiencia:** (a) el patrón no está declarado; (b) 12 llamadas a servicios desde widgets rompen la separación; (c) pocos `Notifier`/`AsyncNotifier`; (d) SOLID y patrones no están evidenciados.
- **Mejora recomendada (M1, M2, M6):**
  1. **Declarar MVVM** (Vista–ViewModel–Modelo) y documentar la correspondencia con las carpetas.
  2. Mover la orquestación de los widgets a **ViewModels** (`AsyncNotifier`) para al menos los módulos de compras/inventario, personal y reservas; los widgets solo observan estado y envían intenciones.
  3. Estado de acción unificado (`AsyncValue` de carga/éxito/error) y `ref.listen` para mensajes.
  4. Documentar **SOLID** con ejemplos reales (S: servicios separados; O/L: repositorios intercambiables en pruebas; I: interfaces pequeñas por módulo; D: inyección vía providers) y los **patrones** presentes (Repository, Decorator —nuevo—, Strategy/Policy en `PermissionService`, State/sealed en `SessionState`, Observer vía streams, Factory en modelos `fromMap`).
- **Cómo implementarlo:** empezar por `PurchaseDialog` → `PurchaseFormController` (`AsyncNotifier`); mantener `InventoryService` intacto. Repetir el patrón módulo a módulo, sin reescribir lo que ya funciona.
- **Archivos afectados:** `lib/features/inventory/{widgets,controllers}`, `lib/features/staff`, `lib/features/reservations`, y la lista de 10 archivos que hoy llaman a servicios desde la UI (comando de verificación en el Apéndice B).
- **Pruebas:** pruebas unitarias de cada ViewModel con repositorios simulados (ya existen fakes en `test/support/`); las pruebas de widget existentes deben seguir pasando.
- **Evidencias:** diagrama MVVM real del proyecto, tabla SOLID → archivo, tabla de patrones, conteo antes/después de llamadas a servicios desde widgets.

##### 3.2 — Integración de servicios y plugins (Evidencia 3, 30 %)

- **Situación actual:** Firebase Auth y Firestore con reglas; plugins de QR, cámara, imágenes y enlaces.
- **Deficiencia:** falta API REST (A4) y BD local (A3); **no se ha demostrado** interoperabilidad, seguridad y rendimiento (reglas sin desplegar/verificar según README; sin medición de rendimiento).
- **Mejora recomendada:** completar A3 y A4; verificar y documentar la seguridad (reglas + pruebas de reglas); medir un par de indicadores de rendimiento simples (tiempo de carga de la carta con y sin caché).
- **Archivos afectados:** los de A3/A4; `docs/` para evidencias.
- **Pruebas:** reglas con emulador; pruebas de integración de los servicios con dobles; prueba de que el QR se genera y se valida (existen en `attendance_test.dart`).
- **Evidencias:** diagrama de integraciones actualizado (LRPD Figura de despliegue), tabla "plugin → función → módulo → prueba", resultados de rendimiento.

##### 3.3 — Calidad, internacionalización, usabilidad y accesibilidad (Evidencia 3, 30 %) — 🔴 brecha principal

- **Situación actual:** UX cuidada y consistente (tema único, componentes compartidos); calidad de código con lints y 356 pruebas. **Sin i18n; accesibilidad mínima.**
- **Deficiencia:** i18n ausente (pedida en la evidencia y en los dos niveles superiores); accesibilidad no trabajada; sin CI ni integración.
- **Mejora recomendada:**
  - **Internacionalización (A2):** usar el mecanismo oficial de Flutter (`flutter_localizations` + `intl`, archivos ARB). Idiomas: español (base) e inglés. Selector de idioma persistido (A3a). Migrar por prioridad: login y recuperación → navegación/shell → botones y diálogos comunes → un módulo completo de referencia (p. ej. carta pública) → resto. Formatos de fecha y moneda por *locale* (hoy `S/` y fechas `yyyy-MM-dd` están fijos). **No prometer traducir el 100 % si no se hace:** declarar el alcance real.
  - **Accesibilidad (M3):** etiquetas `Semantics` en iconos y acciones, tamaño mínimo táctil 48 dp, contraste AA en el tema (verificar pares de `AppColors`), soporte de escala de texto sin desbordes, orden de foco y teclado en escritorio, pruebas con `meetsGuideline(...)`.
  - **Calidad (M4):** `integration_test` con un flujo (login → operación → resultado), CI con `flutter analyze` + `flutter test`, medición de cobertura.
- **Cómo implementarlo (i18n):** en `pubspec.yaml` agregar `flutter_localizations` (SDK) e `intl`, y `generate: true`; crear `l10n.yaml` y `lib/l10n/app_es.arb`, `app_en.arb`; registrar `AppLocalizations.localizationsDelegates` y `supportedLocales` en `app.dart`; provider de `Locale` respaldado por `shared_preferences`; reemplazar literales por `context.l10n.clave` módulo a módulo (cambios mecánicos, sin tocar lógica).
- **Archivos afectados:** `pubspec.yaml`, `lib/app.dart`, nuevo `lib/l10n/`, todas las pantallas por oleadas, `lib/core/validators/validators.dart` y `lib/core/error/error_mapper.dart` (mensajes), `lib/core/theme/app_colors.dart` (contraste).
- **Pruebas:** prueba que cambia el idioma y comprueba textos clave; prueba de que no faltan claves entre `es` y `en`; pruebas de escala de texto 1.5× sin desbordes; pruebas `meetsGuideline(androidTapTargetGuideline / labeledTapTargetGuideline / textContrastGuideline)`.
- **Evidencias:** capturas en ambos idiomas, listado de claves traducidas y % migrado, informe de accesibilidad (qué se corrigió), pipeline de CI en verde, reporte de cobertura.

---

#### 5. Lo que ya está bien y no hay que rehacer

No se recomienda reconstruir nada. Se conservan: la estructura por módulos, los repositorios y sus interfaces, `go_router` con control por rol, Riverpod, las reglas de Firestore y sus pruebas, el sistema de diseño (`AppTheme`, `AppDialog`, `AppDropdown`, `form_kit`, `ui_kit`) y las 356 pruebas. Todas las mejoras del §7 se integran **encima** de lo existente (decoradores, nuevos paquetes, ViewModels progresivos, archivos ARB).

---

#### 6. Recomendaciones técnicas (esquemas)

##### 6.1 Clasificación de funcionalidades

| Tipo | Elementos |
|---|---|
| **Ya implementadas** | Navegación con roles, Firebase Auth/Firestore, CRUD con baja lógica, formularios validados, plugins QR/cámara/imágenes, reglas de seguridad, sistema visual |
| **Necesitan corrección o refuerzo** | Separación UI/lógica (12 llamadas directas a servicios), tamaño de archivos, documentación `///`, estado de acciones, discrepancia SharedPreferences en el LRPD, revisión visual completa |
| **Nuevas (obligatorias por la rúbrica)** | Consumo de API REST, almacenamiento/BD local con sincronización, internacionalización, accesibilidad, arquitectura MVVM declarada y demostrada |
| **Evidencias a recopilar** | Pruebas físicas, capturas por rol/idioma/tamaño, salidas de pruebas y cobertura, diagramas actualizados, video de demostración, tabla de trazabilidad rúbrica → código |

##### 6.2 Internacionalización (esquema)

```yaml
# pubspec.yaml (cambios)
dependencies:
  flutter_localizations:
    sdk: flutter
  intl: any        # fijar la versión que resuelva `flutter pub add intl`
flutter:
  generate: true
```
```yaml
# l10n.yaml
arb-dir: lib/l10n
template-arb-file: app_es.arb
output-localization-file: app_localizations.dart
```
`app.dart`: añadir `localizationsDelegates: AppLocalizations.localizationsDelegates`, `supportedLocales: AppLocalizations.supportedLocales` y `locale:` desde un provider respaldado por `shared_preferences`.

##### 6.3 Cliente de API REST (esquema)

```
core/api/api_client.dart            interfaz + implementación http (timeout, status, JSON)
features/holidays/models/holiday.dart
features/holidays/repositories/holiday_repository.dart     (interfaz + HTTP)
features/holidays/controllers/holiday_providers.dart       FutureProvider.family<List<Holiday>, int>
```
Errores: red → `AppFailure` "sin conexión"; 4xx/5xx → mensaje controlado; JSON inválido → fallo de formato. Nunca mostrar excepciones crudas (ya existe `ErrorMapper`).

##### 6.4 Caché local con sincronización (esquema)

```
core/local/local_database.dart                 apertura y esquema (versión + migraciones)
features/menu/repositories/cached_menu_repository.dart   Decorator de FirestoreMenuRepository
```
Flujo: UI → provider → `CachedMenuRepository` → (1) emite lo local de inmediato, (2) suscribe a Firestore, (3) guarda cada actualización en local. Sin red: sirve lo local con aviso "sin conexión". Servidor siempre gana. Operaciones críticas (pagos, caja, inventario) siguen exigiendo conexión.

##### 6.5 Arquitectura MVVM con Riverpod (esquema)

```
View        screens/widgets             observan estado, envían intenciones
ViewModel   AsyncNotifier por pantalla  estado de carga/éxito/error, validación, llama al servicio
Model       models + services + repositories (interfaces) → Firestore / API / BD local
```

##### 6.6 Dependencias nuevas previstas (justificadas)

| Paquete | Para qué | Criterio |
|---|---|---|
| `flutter_localizations` + `intl` | Internacionalización | 3.3 |
| `http` | Consumo de API REST | 2.3, 3.2 |
| Paquete de BD local (a decidir tras verificar compatibilidad) | Persistencia local | 2.2 |
| `integration_test` (SDK) | Pruebas de integración | 3.3 |

`shared_preferences` ya está declarado y pasará a usarse. No se proponen más dependencias.

---

#### 7. Plan de trabajo por fases y prioridad

Esfuerzo relativo: **S** pequeño · **M** mediano · **L** grande (no son horas comprometidas; el equipo debe estimarlas).

##### Prioridad ALTA — requisitos obligatorios que hoy no se cumplen

| ID | Tarea | Criterio | Esfuerzo | Depende de |
|---|---|---|---|---|
| **A0** | Acordar alcance, rama de trabajo y qué se hace con los cambios sin confirmar del árbol actual (49 archivos modificados/nuevos) | todos | S | — |
| **A1** | Verificar compatibilidad de paquetes (BD local, `http`, `intl`) con Flutter 3.47/Dart 3.13 en Android, Windows y web; decidir | 2.2, 2.3, 3.3 | S | A0 |
| **A2a** | Base de i18n: `l10n.yaml`, ARB es/en, delegates, `LocaleController` | 3.3 | M | A1 |
| **A3a** | `shared_preferences` real: idioma y preferencias de UI | 2.2, 3.3 | S | A1 |
| **A2b** | Migrar textos a ARB por oleadas (login → shell → comunes → carta → módulos) | 3.3 | L | A2a, A3a |
| **A3b** | BD local + `CachedMenuRepository` + sincronización | 2.2, 3.2 | L | A1 |
| **A3c** | Configurar y probar la persistencia de Firestore por plataforma | 2.2 | S | A1 |
| **A4** | Cliente de API REST + uso en reservas, con pruebas de errores | 2.3, 3.2 | M | A1 |
| **A5** | Corregir el LRPD (SharedPreferences, persistencia, patrón arquitectónico, i18n/API como implementadas) **cuando A2–A4 estén terminadas** | evidencia académica | S | A2a, A3b, A4 |

##### Prioridad MEDIA — fortalecen los criterios

| ID | Tarea | Criterio | Esfuerzo | Depende de |
|---|---|---|---|---|
| **M1** | Declarar MVVM y documentar correspondencia con el código | 3.1 | S | — |
| **M2** | ViewModels (`AsyncNotifier`) para compras/inventario, personal y reservas; quitar llamadas directas a servicios desde widgets | 3.1, 1.3 | L | M1 |
| **M3** | Accesibilidad: `Semantics`, objetivos táctiles, contraste, escala de texto, foco/teclado, pruebas `meetsGuideline` | 3.3 | M | puede ir en paralelo; se integra mejor tras A2b |
| **M4** | `integration_test` (1–2 flujos), CI local/remoto, medición de cobertura | 3.3 | M | A2–A4 estables |
| **M5** | Pruebas físicas (checklists) y validación contra Firebase real; ejecución de pruebas de reglas con emulador | 2.1, 3.2 | M | reglas desplegadas en proyecto de pruebas |
| **M6** | Documentación `dartdoc`, mixin(s), partir archivos >400 líneas, tabla SOLID/patrones | 1.1, 3.1 | M | M2 (para no documentar dos veces) |

##### Prioridad BAJA — complementarias

| ID | Tarea | Esfuerzo |
|---|---|---|
| **B1** | Completar el rediseño visual de formularios y módulos pendientes (README) y revisión visual total | M |
| **B2** | Formatos de fecha/moneda por *locale*; pluralización con `intl` | S |
| **B3** | Publicación web en Firebase Hosting (hoy solo propuesta) | S |
| **B4** | Medición simple de rendimiento (carga de carta con y sin caché) | S |
| **B5** | Guía de contribución y de estilo para el equipo | S |

##### Dependencias y paralelismo

```
A0 ─▶ A1 ─┬─▶ A2a ─▶ A2b ─────────────┐
          ├─▶ A3a ─┘                   │
          ├─▶ A3b ─────────────────────┼─▶ M4 ─▶ evidencias finales ─▶ A5 (corregir LRPD)
          ├─▶ A3c ─────────────────────┤
          └─▶ A4 ──────────────────────┘
M1 ─▶ M2 ─▶ M6          (independiente de A2–A4; puede ir en paralelo)
M3                      (en paralelo; mejor después de A2b)
M5                      (en paralelo; no depende de código nuevo)
B1–B5                   (al final o cuando haya tiempo)
```

**Puede hacerse en paralelo desde el inicio:** (i) A2a/A2b, (ii) A3b, (iii) A4, (iv) M1→M2, (v) M5. Cuatro frentes que casi no se tocan en archivos.
**Debe terminarse antes de empezar otra cosa:** A1 antes de cualquier paquete nuevo; A2a y A3a antes de A2b; A3b antes de usar caché en A4; M1 antes de M2; A2–A4 y M2 antes de M4 y de A5.
**Cuidado con los conflictos de archivos:** A2b y M2 tocan muchas pantallas; conviene hacer A2b por módulo y acordar quién modifica cada carpeta en cada momento.

---

#### 8. Matriz de cumplimiento

| Criterio | Estado actual | Mejora necesaria | Prioridad | Evidencia requerida |
|---|---|---|---|---|
| 1.1 POO en Dart (40 %) | Interfaces, `Equatable`, jerarquías selladas, modelos inmutables; sin `mixin`; documentación irregular; archivos grandes | Documentar con `dartdoc`, introducir mixin útil, partir archivos grandes, tabla de pilares de POO | Media (M6) | Salida de `dart doc`, diagrama de clases con 4 pilares, antes/después de tamaños |
| 1.2 Interfaces y navegación (30 %) | `go_router` con roles, shell responsivo, tema y componentes propios; revisión visual parcial | Revisión visual completa por rol y tamaño; pruebas de no-desborde por módulo | Baja–Media (B1) | Capturas por rol y tamaño, mapa de rutas, video del recorrido |
| 1.3 Estado básico (30 %) | Riverpod: 34 streams, 2 `Notifier`; actualización en vivo probada | Documentar flujo de datos y consistencia | Baja | Diagrama de flujo, prueba de actualización en vivo, video |
| 2.1 Interfaces, auth y negocio (40 %) | Firebase Auth completo, formularios validados, módulos en código; **sin prueba física** | Pruebas físicas, reglas verificadas con emulador, política de contraseñas | Media (M5) | Checklists firmados con fecha, capturas del dispositivo, salida de pruebas de reglas |
| 2.2 Persistencia local + nube (30 %) | Nube sólida; **local inexistente**; `shared_preferences` declarado sin uso | Preferencias (A3a), BD local con caché y sincronización (A3b), persistencia Firestore probada (A3c) | **Alta** | Esquema de BD, diagrama de sincronización, video en modo avión, pruebas, LRPD corregido |
| 2.3 API + CRUD (30 %) | CRUD con baja lógica completo; **sin API REST** | Cliente HTTP con manejo de errores y pruebas (A4) | **Alta** | Documentación del endpoint, pruebas de errores, capturas, diagrama de secuencia |
| 3.1 Arquitectura y estado avanzado (40 %) | Capas e interfaces correctas, sin patrón nombrado; 12 llamadas a servicios desde widgets | Declarar MVVM, ViewModels `AsyncNotifier`, SOLID y patrones documentados | Media (M1, M2) | Diagrama MVVM real, tabla SOLID/patrones, métrica antes/después |
| 3.2 Integración de servicios/plugins (30 %) | Firebase y 5 plugins; **sin API ni BD local**; seguridad sin verificar en real | Completar A3/A4; verificar reglas; medir rendimiento básico | **Alta** (depende de A3, A4) | Diagrama de integraciones, tabla plugin→módulo→prueba, resultados |
| 3.3 Calidad, i18n, UX, accesibilidad (30 %) | UX consistente y lints; **sin i18n; accesibilidad mínima; sin CI/integración** | i18n es/en con selector (A2), accesibilidad (M3), integración y CI (M4) | **Alta** (i18n) / Media | Capturas en 2 idiomas, % de claves migradas, informe de accesibilidad, CI verde, cobertura |

---

#### 9. Tareas para distribuir entre los integrantes

No se asignan nombres ni responsables: el equipo los define. Cada paquete es suficientemente independiente para trabajarse en paralelo. Completar la columna **Responsable** en la reunión.

| Paquete | Contenido (IDs del §7) | Perfil sugerido | Responsable | Fecha objetivo |
|---|---|---|---|---|
| **WP0 — Coordinación** | A0, A1, calendario, tabla de trazabilidad rúbrica→código, revisión final | Quien coordine y revise | ______ | ______ |
| **WP1 — Internacionalización** | A2a, A2b, B2 | Quien trabaje UI y textos | ______ | ______ |
| **WP2 — Persistencia local y sincronización** | A3a, A3b, A3c | Quien domine datos y repositorios | ______ | ______ |
| **WP3 — API REST** | A4 | Quien trabaje servicios y pruebas de red | ______ | ______ |
| **WP4 — Arquitectura y estado** | M1, M2, M6 | Quien domine Riverpod y POO | ______ | ______ |
| **WP5 — Calidad y accesibilidad** | M3, M4, B4 | Quien trabaje pruebas y UX | ______ | ______ |
| **WP6 — Pruebas físicas y Firebase real** | M5 | Quien tenga dispositivo Android y acceso al proyecto Firebase | ______ | ______ |
| **WP7 — Documento académico** | A5, capturas, diagramas, video, tabla de evidencias | Quien redacte el LRPD | ______ | ______ |

Reglas de trabajo sugeridas: una rama por paquete; no mezclar refactor (WP4) con traducción (WP1) en el mismo archivo a la vez; cada tarea termina con `flutter analyze` sin errores y las pruebas relacionadas en verde; no se afirma "probado" sin prueba (distinguir **automatizada** de **física**, como ya exige el README).

---

#### 10. Evidencias que hay que presentar al docente

| Evidencia | Qué debe contener | Se obtiene en |
|---|---|---|
| Tabla de trazabilidad | Cada criterio → archivos → prueba → captura | WP0 |
| Capturas por rol y tamaño | Escritorio, tablet, celular; español e inglés | WP1, B1 |
| Video de demostración (3–5 min) | Login → operación del módulo → cambio de idioma → modo avión → llamada a la API | todos |
| Salida de pruebas | `flutter test` completo, pruebas de reglas con emulador, cobertura | WP5, WP6 |
| Diagramas actualizados | Clases (POO), MVVM, secuencia de la API, sincronización local↔nube, despliegue | WP4, WP2, WP3 |
| Informe de accesibilidad | Qué se evaluó, qué se corrigió, qué queda | WP5 |
| Checklists físicos firmados | Anexo H con fecha y dispositivo | WP6 |
| LRPD coherente con el código | Sin SharedPreferences "fantasma"; i18n/API/BD local descritos solo si existen | WP7 (A5) |
| Registro de contribuciones | Historial de ramas/commits por integrante (apoya "liderazgo y responsabilidad") | WP0 |

---

#### 11. Riesgos y supuestos

- **Tiempo:** A2b (traducir) y M2 (ViewModels) son los más grandes; si el tiempo apremia, declarar un alcance real (p. ej. i18n completa en login, navegación, carta y un módulo; ViewModels en dos módulos) es mejor que prometer todo.
- **Compatibilidad de la BD local en Windows y web:** no se verificó; por eso A1 es previa. Plan B: caché local en `shared_preferences` (JSON) para el nivel "Logrado" y BD local solo en móvil.
- **API externa:** depende de un tercero; hay que verificar disponibilidad y términos, y degradar con elegancia si falla.
- **Cambios sin confirmar:** el árbol de trabajo tiene 49 archivos modificados o nuevos (renovación visual y formularios). Conviene decidir en A0 cómo integrarlos antes de abrir ramas nuevas para evitar conflictos.
- **Pruebas físicas bloqueadas** por falta de dispositivo, cuentas y reglas desplegadas (README); WP6 puede retrasarse si no se resuelve.
- **Supuestos no confirmados:** pesos y filas de la rúbrica leídos del PDF por orden de aparición; versión del LRPD usada = `LRPD - Multiplataformas.docx` (texto extraído en esta sesión).
- **No verificado en este análisis:** ejecución en dispositivo, pruebas de reglas con emulador, cobertura, rendimiento, contraste real de colores, comportamiento offline de Firestore.

---

#### Apéndice A — Resumen de prioridades (para la reunión)

1. 🔴 **Hacer ya:** A1 (decidir paquetes) → en paralelo **i18n (A2)**, **BD local (A3)** y **API REST (A4)**. Son los tres requisitos explícitos de la rúbrica que hoy no existen.
2. 🟠 **Después / en paralelo:** formalizar **MVVM** y mover lógica fuera de los widgets (M1–M2); **accesibilidad** (M3); **pruebas físicas** (M5).
3. 🟡 **Al final:** CI e integración (M4), documentación y diagramas (M6), corregir el LRPD (A5), pulido visual (B1).

#### Apéndice B — Comandos usados para verificar los hechos (reproducibles, desde la raíz del proyecto)

```bash
# Dependencias
sed -n 1,75p pubspec.yaml
# i18n, API, almacenamiento local (esperado: sin coincidencias relevantes)
grep -rn "flutter_localizations\|AppLocalizations\|supportedLocales" lib pubspec.yaml
grep -rnE "package:http|dio" lib pubspec.yaml
grep -rn "shared_preferences\|SharedPreferences" lib test
# Estado y arquitectura
grep -rn "StreamProvider" lib | wc -l      # 34
grep -rn "ref.read(\w*[sS]ervice\w*Provider)" lib/features/*/screens lib/features/*/widgets
# Accesibilidad
grep -rn "Semantics(" lib | wc -l          # 2
# Calidad
flutter analyze lib test
flutter test
ls .github integration_test                # no existen
```

#### Avance de la Fase 3 (internacionalización, 2026-11-29)

Estado: **cierre casi completo** (1 017 claves, `soles()`/`Qty.format` por país; reportes, detalle de pedido, insumos, caja, cocina, asistencia, identidad migrados; plurales ICU; formato de miles por país). Quedan 264 literales candidatos heurísticos (fragmentos, identificadores, técnicos). Validación visual solo en Windows (Dashboard en español); Web y Android sin validar. Detalle en Anexo C.

#### Avance de la Fase 4 (accesibilidad y UX, 2026-11-29)

Hecho: contraste AA en la paleta (3 correcciones), Semantics en `StatCard`, `FilterPill`, menú
lateral, mapa e `InfoBanner`, `HeaderWithActions` y arreglos de desbordes con texto x2, 59 pruebas
nuevas (`test/a11y`), suite completa 695/695. Pendiente: lector de pantalla real, revisión visual en
Android/Web y pantallas internas en dispositivo. Detalle en Anexo C.

#### Avance de la Fase 5 (calidad y automatización, 2026-11-29)

Hecho: cobertura medida (73,8 % → 78,5 % de líneas cargadas por las pruebas; 33 archivos de
repositorios Firestore sin cargar), 21 pruebas nuevas (caja, personal, auditoría, correcciones),
2 errores corregidos, CI en `.github/workflows/ci.yml` (análisis, pruebas con umbral del 70 %,
compilación web y reglas con emulador) sin ejecutar aún en GitHub. Pendiente: integración con
emulador desde Dart, cobertura de mapa/QR/horarios, pruebas en dispositivos reales. Detalle en
Anexo C.

### Informe de cumplimiento de la rúbrica DAE-FR-19 — La Granja Azul

**Fecha de revisión:** 2026-11-28 · **Rama:** `main` (28 archivos modificados o nuevos sin confirmar)
**Documento evaluado:** Anexo G (elaborado el 2026-11-27; el nombre real del archivo es `RUBRICA`, sin «S»).
**Alcance:** solo lectura. No se modificó código ni documentos (salvo este informe), no se ejecutaron migraciones, no se tocaron datos ni reglas de Firebase, no hubo commit, push ni despliegue.

#### 0. Método y límites

- Cada estado se contrastó con el código (`lib/`, `pubspec.yaml`, `test/`, `tools/`, `firestore.rules`) mediante búsquedas (`grep`, conteos de archivos). El README y Anexo C (está en `docs/`, no en la raíz) se usaron como fuente de lo que el equipo **declara** haber ejecutado; no se tomaron como prueba de que el código lo cumple.
- **No se reejecutaron pruebas** (`flutter test`, `flutter analyze`, pruebas de reglas con emulador): el README documenta corridas aprobadas y no hay motivo para repetirlas. Los resultados que cito como «aprobados» son **declarados en el README, no verificados hoy**. El código cambió después de esas corridas (hay archivos sin confirmar), así que el último conteo documentado puede estar desactualizado.
- **No verificado:** el texto del LRPD (el `.docx` no está en el repositorio), el PDF de la rúbrica, ejecución en dispositivos, Firebase real, cobertura, contraste de colores, rendimiento.
- Estados usados: **Cumplido · Parcialmente cumplido · Pendiente · No demostrado · No aplica**. «Cumplido» se refiere a lo exigido por el nivel *Destacado* del plan, y distingue tres niveles de evidencia: **código** (existe), **automatizado** (hay prueba declarada aprobada) y **real** (dispositivo/Firebase; hoy inexistente).
- **Sobre porcentajes:** no calculo un porcentaje global de cumplimiento. Los pesos de la rúbrica sí son objetivos (40/30/30), pero el nivel por criterio lo decide el docente y no hay una escala numérica que convierta «parcial» en puntos sin inventarla. Solo doy conteos de estados.

#### 1. Resumen

| Estado | Criterios de la rúbrica (9) | Requisitos obligatorios (§3, 14) | Tareas del plan (A/M/B, 20) |
|---|---|---|---|
| Cumplido | 1 (1.3) | 6 | 4 |
| Parcialmente cumplido | 8 | 3 | 4 |
| Pendiente | 0 | 4 | 9 |
| No demostrado | 0 | 1 | 3 |

Ningún criterio está en «Pendiente» porque ya existe base en todos, pero **ninguno puede afirmarse en nivel Destacado** mientras falten las comprobaciones reales y las brechas de §2.

**Cambio importante respecto al plan:** el plan (2026-11-27) listaba como inexistentes la API REST, el almacenamiento local y la internacionalización. Hoy **los tres tienen implementación parcial** (ver §3); el plan está desactualizado en esos puntos y en sus cifras (ver §6).

#### 2. Los nueve criterios

##### Evidencia 1

**1.1 POO en Dart (40 %) — Parcialmente cumplido**
- *Evidencia:* 23 archivos con clases/interfaces abstractas (repositorios `…Repository` + implementación Firestore), 4 jerarquías `sealed`, 14 modelos con `extends Equatable`, modelos inmutables, widgets compartidos en `lib/core/widgets/`; 1069 líneas `///` (el plan contó 740).
- *Brecha:* no hay ningún `mixin`; la herencia es mínima; no hay documentación generada (`dart doc`) ni diagrama de clases con los pilares de POO en el repositorio; archivos grandes (`attendance_map_screen.dart` 844 líneas, `inventory_dialogs.dart` 839, `firestore_order_repository.dart` 583, `attendance_admin_screen.dart` 578, `settings_screen.dart` 572, `reports_screen.dart` 517).
- *Acción:* M6 — documentar con `///` las clases públicas de `core/`, generar `dart doc`, tabla «pilar de POO → clase y archivo», dividir los archivos >500 líneas y, si tiene sentido real, un `mixin`.

**1.2 Interfaces multiplataforma y navegación (30 %) — Parcialmente cumplido**
- *Evidencia:* `go_router` con `redirect` por sesión y rol (`lib/core/routing/app_router.dart`, `auth_redirect.dart`); menú por rol (`lib/core/shell/nav_sidebar.dart`, `lib/features/roles/services/navigation_menu.dart`); plataformas `android/`, `windows/`, `web/`. Pruebas: `test/core/auth_redirect_test.dart`, `test/core/navigation_menu_test.dart`, `test/features/login_flow_test.dart`, y pruebas «sin desbordes» a 390/800/1400 px en `settings_test.dart` (8 archivos de prueba usan tamaños de ventana).
- *Brecha:* la revisión visual no cubre todas las pantallas; el modo oscuro **no tuvo revisión visual** (el propio README lo dice); no hay prueba de no-desborde en todos los módulos; sin evidencia en Android real.
- *Acción:* B1 — recorrido visual por rol y tamaño con capturas; extender el patrón de no-desborde a las pantallas sin prueba.

**1.3 Gestión básica de estado (30 %) — Cumplido** (en código y automatizado)
- *Evidencia:* Riverpod (36 `StreamProvider`); 4 `Notifier` (`AuthController`, `PreferencesController`, `ExchangeRatesController`, `StaffQueryNotifier`); actualización en vivo probada (`login_flow_test`, `settings_test`: «cambio remoto en vivo»).
- *Brecha menor:* sin diagrama del flujo de datos (stream → provider → pantalla) como evidencia.
- *Acción:* documentar ese flujo (parte de M1).

##### Evidencia 2

**2.1 Interfaces avanzadas, autenticación y negocio (40 %) — Parcialmente cumplido / No demostrado en real**
- *Evidencia:* Firebase Auth con verificación de correo, recuperación, bloqueo de inactivos (`lib/features/auth/`, `firebase_auth_repository_test.dart`, `login_flow_test.dart`, `session_and_reset_test.dart`); `Validators` (`test/core/validators_test.dart`); `firestore.rules` con pruebas de emulador (594 declaradas aprobadas en el README, 2026-11-28).
- *Brecha:* «excelente y libre de errores» exige prueba real. Anexo H: **0 casillas marcadas** en los 9 checklists; el README declara 0 de 54 pasos físicos ejecutados (2026-11-19). Reglas desplegadas el 2026-11-27 18:05; las funciones posteriores (preferencias, ubicación GPS, códigos de barras, mesas/pedidos ampliados) **no están desplegadas** según el README, así que la app nueva no funciona contra Firebase real hasta desplegarlas. Política de contraseñas sin documentar fuera de `Validators.password`.
- *Acción:* M5 — con autorización del propietario, desplegar reglas en el proyecto de pruebas, ejecutar los checklists en Android y Windows con fecha y dispositivo.

**2.2 Persistencia local y nube (30 %) — Parcialmente cumplido**
- *Evidencia:* nube sólida (Firestore, reglas, transacciones, índices). Local: `shared_preferences` **ya se usa** (`lib/features/settings/repositories/preferences_repository.dart`: `LocalPreferencesCache` por cuenta y `RatesCache` de tipos de cambio), con pruebas en `settings_test.dart` («copia local por cuenta», «sin conexión con dato guardado → último dato»).
- *Brecha:* **no hay base de datos local** (sin `drift`/`sqflite`/`hive`/similar en `pubspec.yaml`); no hay caché de la carta ni de datos de negocio; no hay `CachedMenuRepository`; la persistencia de Firestore no se configura explícitamente (no hay `Settings`/`persistenceEnabled` en `lib/`) ni se probó. Un almacén clave-valor para preferencias es válido como «almacenamiento local básico», pero un docente puede no aceptarlo como base de datos para el nivel Destacado. No hay sincronización local↔nube de datos de negocio.
- *Acción:* A3b (BD local + caché de la carta con «el servidor gana», sin encolar pagos/caja/inventario) o, como plan B del propio plan, caché JSON de la carta en `shared_preferences`; A3c (configurar y probar persistencia de Firestore por plataforma).

**2.3 Servicios web (API) y CRUD (30 %) — Parcialmente cumplido**
- *CRUD — Cumplido:* personal, mesas, carta, insumos, proveedores, compras, utensilios, reservas, pedidos; baja lógica por reglas (`allow delete: if false`), decisión documentada que conviene explicar al docente.
- *API — Cumplido en código y con simulacros:* `http` ^1.6.0 en `pubspec.yaml`; clientes reales en `lib/features/settings/services/frankfurter_client.dart` (tipos de cambio, timeout 10 s, estado ≠ 200, JSON inválido, caché 6 h), `lib/features/inventory/barcode/product_lookup.dart` y `product_image.dart` (Open Food Facts y UPCitemdb, con límites de uso) y `lib/features/identity/services/factiliza_proxy_provider.dart` (DNI/CEE vía servidor intermedio propio en `tools/identity-proxy/`, con token de sesión). Pruebas: `settings_test.dart`, `supply_barcode_test.dart`, `identity_test.dart`.
- *Brecha:* las pruebas usan respuestas simuladas; el README declara que **no se probaron las respuestas reales** de las APIs de códigos de barras (Frankfurter sí se comprobó con `curl` el 2026-11-28 según el README; no lo reverifiqué). La API de feriados prevista en A4 no se implementó (se eligieron otras; es una decisión válida, la rúbrica no exige un servicio concreto). Consultar DNI implica datos personales (el plan advertía de la Ley 29733): conviene dejar documentada la base legal/uso.
- *Acción:* una corrida real documentada (captura/salida) de cada API; tabla de casos de error manejados por cliente; diagrama de secuencia de una llamada.

##### Evidencia 3

**3.1 Arquitectura, patrones y estado avanzado (40 %) — Parcialmente cumplido**
- *Evidencia:* capas por módulo (`models/repositories/services/controllers/screens/widgets`), interfaces de repositorio, inyección con Riverpod en `lib/main.dart`, `AuthRedirect` puro y probado; 4 `Notifier` (el plan contaba 2).
- *Brecha:* ningún documento del proyecto nombra MVC/MVVM/BLoC (solo lo hace el plan); no hay tabla de SOLID ni de patrones; **hay 15 llamadas `ref.read(…Service…Provider)` desde widgets y pantallas en 12 archivos** (el plan contaba 12 en 10: la situación empeoró), p. ej. `supply_dialog.dart` (3), `inventory_dialogs.dart` (2), `item_editor.dart`, `reservation_editor.dart`, `kitchen_screen.dart`, `tables_screen.dart`; no hay `AsyncNotifier` de formulario; el estado de acciones vive en `StatefulWidget`.
- *Acción:* M1 (declarar MVVM y su correspondencia con las carpetas, tabla SOLID/patrones con archivos reales), M2 (ViewModels para compras/inventario, personal y reservas) y reducir las 15 llamadas con una métrica antes/después.

**3.2 Integración de servicios y plugins (30 %) — Parcialmente cumplido**
- *Evidencia:* Firebase Auth y Firestore; plugins `qr_flutter`, `mobile_scanner`, `image_picker`, `image`, `url_launcher`, y nuevos `geolocator`, `flutter_map`, `latlong2`; APIs REST (ver 2.3); servidor intermedio propio para el token de Factiliza. Pruebas de QR y GPS en `attendance_test.dart`, `attendance_location_test.dart`, `barcode_scan_page_test.dart`.
- *Brecha:* sin BD local (2.2); interoperabilidad, seguridad y rendimiento **no demostrados** en real (cámara, GPS real, tiles OSM, límites de APIs); sin tabla «plugin → módulo → prueba» ni medición de rendimiento.
- *Acción:* completar 2.2, ejecutar M5 y documentar la tabla de plugins y un par de mediciones simples.

**3.3 Calidad, internacionalización, UX y accesibilidad (30 %) — Parcialmente cumplido**
- *i18n — Parcial:* `l10n.yaml`, `lib/l10n/app_es.arb` y `app_en.arb` (110 claves cada uno), `localizationsDelegates`/`supportedLocales` en `lib/app.dart:35-36`, selector de idioma persistido por cuenta, formato de moneda por país y fechas con `intl`. Solo **12 archivos** usan `context.l10n`/`AppLocalizations` (shell, menú, login, recuperación, verificación, acceso denegado, configuración). Quedan **≥213 textos literales** `Text('…')` (conteo por búsqueda), más validadores, mensajes de error y `LimaTime`; el README lo reconoce como «traducción incompleta» (Dashboard, Mesero, Cocina, Caja, Insumos, Compras, etc. siguen en español). No se buscó una prueba de paridad de claves entre ARB (ambos tienen 110).
- *Accesibilidad — Pendiente:* solo 3 usos de `Semantics(` (logo, ajustes) y algunos `semanticLabel`; 18 `tooltip:`; sin `textScaler`; sin `meetsGuideline` ni auditoría de contraste.
- *Calidad:* `flutter_lints` y pruebas abundantes (549 declaraciones `test`/`testWidgets` en 33 archivos; el último conteo aprobado documentado es 429 el 2026-11-28 y el código cambió después). **Sin `integration_test`, sin CI (`.github/` no existe), sin cobertura medida.**
- *Liderazgo/responsabilidad:* no demostrado (depende del historial de commits por integrante y del registro de contribuciones, que no se revisó).
- *Acción:* A2b por oleadas con alcance real declarado; M3 (Semantics, 48 dp, escala de texto 1.5×, `meetsGuideline`); M4 (un `integration_test`, CI con analyze+test, cobertura).

#### 3. Requisitos que la rúbrica exige demostrar (§1 del plan)

| Requisito | Estado | Evidencia | Brecha / acción |
|---|---|---|---|
| POO documentada | Parcial | Ver 1.1 | `dart doc`, mixin, partir archivos, diagrama |
| Navegación | **Cumplido** | `go_router`, `auth_redirect_test`, `navigation_menu_test` | — (falta captura de mapa de rutas) |
| Estado | **Cumplido** (básico) / Parcial (avanzado) | 36 streams, 4 `Notifier` | M2 para avanzado |
| Login + formularios validados | **Cumplido** (automatizado); real No demostrado | `auth/`, `validators_test` | M5 |
| CRUD | **Cumplido** | Ver 2.3 | Explicar la baja lógica |
| Consumo de API | **Cumplido** (código + simulacros) | 4 clientes HTTP | Corrida real documentada |
| Base de datos local | **Pendiente** | solo `shared_preferences` | A3b/A3c |
| Sincronización con Firebase | Parcial | Firestore en vivo; preferencias con copia local | Sin caché de negocio ni persistencia probada |
| MVC/MVVM/BLoC | **Pendiente** | no nombrado en docs | M1, M2 |
| SOLID y patrones | **Pendiente** | solo en el plan | M1/M6 con archivos reales |
| Plugins | **Cumplido** | 8 plugins especializados | Tabla plugin→módulo→prueba |
| Internacionalización | Parcial | Ver 3.3 | A2b |
| Accesibilidad | **Pendiente** | 3 `Semantics` | M3 |
| Liderazgo y responsabilidad | No demostrado | — | Registro de contribuciones (WP0) |

#### 4. Tareas del plan (§7) frente al código

| ID | Estado | Evidencia / comentario |
|---|---|---|
| A0 alcance y cambios sin confirmar | Parcial | Hoy 28 archivos sin confirmar (el plan decía 49); rama `main`. Decisión de integración no documentada |
| A1 compatibilidad de paquetes | Parcial | `http`, `intl`, `flutter_localizations` añadidos y en uso; BD local no elegida; compatibilidad web/Windows no documentada |
| A2a base de i18n | **Cumplido** | `l10n.yaml`, ARB es/en, delegates, `PreferencesController` |
| A2b migración de textos | Parcial | 12 archivos; ≥213 literales pendientes |
| A3a `shared_preferences` real | **Cumplido** | `preferences_repository.dart` |
| A3b BD local + caché + sync | Pendiente | no existe |
| A3c persistencia Firestore | Pendiente | sin configuración ni prueba |
| A4 cliente de API REST | **Cumplido** (con otras APIs, no feriados) | ver 2.3; no se usa en reservas |
| A5 corregir LRPD | No demostrado | el LRPD no está en el repo; además el LRPD aún debería ajustarse a lo que sí existe |
| M1 declarar MVVM | Pendiente | |
| M2 ViewModels | Pendiente | 15 llamadas directas (empeoró) |
| M3 accesibilidad | Pendiente | |
| M4 integración/CI/cobertura | Pendiente | `.github/` e `integration_test/` no existen |
| M5 pruebas físicas y Firebase real | Pendiente | 0 casillas marcadas; reglas por desplegar para funciones nuevas. Pruebas de reglas en emulador: declaradas aprobadas (594) |
| M6 dartdoc, mixin, partir archivos | Pendiente | 0 `mixin`; 7 archivos >450 líneas |
| B1 revisión visual completa | No demostrado | modo oscuro sin revisión |
| B2 formatos por locale | Parcial | importes en PEN/USD/EUR con `intl`; `LimaTime` y validadores sin localizar |
| B3 Firebase Hosting | Pendiente | no desplegado según docs |
| B4 rendimiento | No demostrado | no se encontró medición |
| B5 guía de contribución | Cumplido | guía de Git en `README.md` (sin guía de estilo de código) |

#### 5. Prioridades (impacto en alcanzar el nivel máximo)

1. **Pruebas reales y despliegue de reglas (2.1, 3.2; afecta 40 %+30 %).** Es la brecha mayor y la más barata en código: 0 de 54 pasos físicos, funciones nuevas sin reglas desplegadas. Sin esto «libre de errores», «seguridad» e «interoperabilidad» no son defendibles. *Requiere autorización del propietario y un dispositivo Android.*
2. **Arquitectura declarada y demostrada (3.1, 40 %).** MVVM nombrado, SOLID/patrones con archivos reales, y bajar las 15 llamadas desde widgets. El criterio de mayor peso en la evidencia 3.
3. **Base de datos/caché local con sincronización (2.2, 30 %).** Hoy solo clave-valor. Mínimo defendible: caché de la carta con prueba de «sin red».
4. **Terminar la i18n con alcance real (3.3, 30 %).** La base está; faltan los módulos operativos. Declarar el porcentaje real migrado en lugar de prometer todo.
5. **Accesibilidad (3.3).** Casi nula; coste moderado y de efecto directo en el texto del nivel Destacado.
6. **Calidad: integración, CI, cobertura (3.3).** Un flujo `integration_test` y un workflow de analyze+test.
7. **POO documentada (1.1, 40 % de la evidencia 1).** `dart doc`, mixin, división de archivos; riesgo bajo, trabajo mecánico.
8. **Coherencia documental (A5).** Verificar el LRPD contra el código (SharedPreferences ya existe; persistencia local de negocio aún no; patrón arquitectónico por nombrar) y actualizar `MANUAL_DE_USUARIO.md` (el README admite que no se actualizó).

#### 6. Hallazgos principales

1. **El plan está desactualizado** en tres puntos centrales: API REST (hoy existe), `shared_preferences` (hoy se usa) e i18n (hoy parcial). Conviene actualizarlo antes de repartir tareas, para no duplicar trabajo.
2. **Cifras del plan que ya no coinciden:** llamadas a servicios desde widgets 12→15 (10→12 archivos); `Notifier` 2→4; `StreamProvider` 34→36; líneas `///` 740→1069; archivos modificados 49→28; `inventory_dialogs.dart` 898→839 líneas; pruebas 356→429 declaradas aprobadas el 2026-11-28 (549 declaraciones hoy).
3. **La arquitectura se degradó en un aspecto medible** (más acceso directo a servicios desde la UI) mientras se añadían funciones; hay más archivos grandes nuevos (`attendance_map_screen.dart`, 844 líneas).
4. **Evidencia automatizada abundante, evidencia real nula:** 594 pruebas de reglas y ~429 de Flutter declaradas aprobadas, frente a 0 pasos físicos. Las reglas desplegadas no incluyen las funciones del 2026-11-28.
5. **La i18n está declarada por el propio README como incompleta**; presentar la aplicación como «internacionalizada» sin ese matiz sería inexacto.
6. **Riesgo de datos personales:** la consulta de DNI/CEE (Factiliza vía proxy) y la ubicación GPS de asistencia manejan datos personales; el plan recomendaba evitar APIs con DNI por la Ley 29733. El proyecto las incorporó con proxy y reglas; falta documentar base legal, conservación y quién depura (el README lo lista como pendiente para el GPS).

#### 7. Qué no se verificó

El LRPD y el PDF de la rúbrica (no están en el repositorio); resultados actuales de `flutter test`/`analyze` y de las pruebas de reglas; ejecución en Android/Windows; Firebase real; respuestas reales de las APIs; contraste, rendimiento y cobertura; historial de contribuciones por integrante.


---

## Anexo H. Checklists de pruebas físicas

> Procedente de los nueve `CHECKLIST_FISICO_*.md`. **Ninguna casilla está marcada**: no hay pruebas físicas ejecutadas. Los pasos requieren dispositivo, cuentas de prueba y, según el caso, reglas desplegadas con autorización del propietario.


### Checklist de prueba física — Fase 2

Lo que las pruebas automatizadas **no** cubren: Firebase real y dispositivos reales. Nada de esto se ha ejecutado todavía. Marca cada punto con la fecha y quién lo probó.

**Requisito previo:** desplegar las reglas con autorización del propietario (`firebase deploy --only firestore`). Hasta entonces, contra Firebase real siguen las reglas anteriores: no existe la condición de asistencia ni la colección `solicitudesEliminacionTerminal`. Antes de desplegar, seguir el orden seguro de Anexo C (verificación del correo del Superadmin).

Datos de prueba: un Superadmin, un Admin, un mesero y un cocinero reales (o de prueba) con la ficha completa, y un celular por trabajador (la asistencia se registra escaneando el QR de Superadmin, Admin o Cajero; el sistema antiguo de terminales fue retirado) autorizada.

#### 1. Asistencia como condición de acceso (Android + Firebase real)

| # | Paso | Resultado esperado | OK |
|---|------|--------------------|----|
| 1 | Mesero inicia sesión **sin** haber registrado entrada | Aterriza en «Mi asistencia» con el aviso «Registra tu entrada…». El menú no muestra Mesas, Pedidos ni Mesero | ☐ |
| 2 | Mesero escribe a mano `/app/mesas` o `/app/pedidos` (web) | Lo devuelve a «Mi asistencia» | ☐ |
| 3 | Mesero abre «Escanear asistencia» y escanea el QR que muestra el Cajero o el Admin (sin elegir entrada/salida) | La app confirma «Entrada registrada» con la hora del servidor | ☐ |
| 4 | Sin cerrar la app del mesero | En segundos aparecen Mesas y Pedidos en su menú, sin volver a iniciar sesión | ☐ |
| 5 | Mesero abre una mesa y toma un pedido | Funciona (reglas de mesas y pedidos con la jornada abierta) | ☐ |
| 6 | Mesero vuelve a escanear un QR vigente (la app registra la salida sola) | Pierde el acceso en vivo: lo saca del módulo y desaparecen Mesas y Pedidos | ☐ |
| 7 | Con la salida registrada, el mesero intenta leer pedidos (p. ej. recargando la web) | No puede leer ni escribir pedidos ni mesas | ☐ |
| 8 | Cocinero: repetir 1, 3, 4 y 6 | Mismo comportamiento (su módulo es Cocina) | ☐ |
| 9 | Admin y Superadmin inician sesión **sin** registrar entrada | Acceden a Dashboard, Mesas y Pedidos con normalidad | ☐ |
| 10 | Un pedido queda abierto al registrar la salida del mesero | El mesero ya no lo ve; el Admin sí puede verlo y editarlo | ☐ |
| 11 | Mesero olvida registrar la salida | Conserva el acceso hasta que alguien con permiso regularice la jornada (no hay cierre automático) | ☐ |

#### 2. Permisos y pantalla Roles

| # | Paso | Resultado esperado | OK |
|---|------|--------------------|----|
| 12 | Superadmin abre «Roles y permisos» | Ve la matriz por rol (solo lectura) y la condición de asistencia de cada uno | ☐ |
| 13 | Admin intenta entrar a `/app/roles` | Lo devuelve a su inicio | ☐ |
| 14 | Admin consulta si un documento tiene restricción al dar de alta | Ve el aviso informativo (sigue pudiendo leerlo) | ☐ |

#### 3. Eliminación definitiva de una terminal

**Retirada (2026-11-27):** el sistema antiguo de terminales ya no existe en la app; se retiró junto con sus datos (ver Anexo F). Estos pasos (15 a 22) quedan sin efecto.

#### Notas

- Las reglas y la matriz se contrastan en el emulador (`npm run test:rules` en `tools/`); esta lista es para lo que solo se ve con Firebase real y dispositivos.
- Reportar cualquier desajuste junto con la hora aproximada y el correo del usuario de prueba, sin contraseñas.

#### Sesión de pruebas del 2026-11-19 (Claude Code, equipo de desarrollo)

**Entorno disponible:** Windows 11, Chrome y Edge, Android SDK instalado **sin** emulador creado y **sin** teléfono ni tablet conectados; sin clave de servicio de Admin SDK ni contraseñas de cuentas de prueba; las reglas nuevas **no están desplegadas** (no autorizado) y la app no tiene modo emulador. Por eso ningún paso de esta lista pudo ejecutarse contra Firebase real y **ninguna casilla ☐ se marcó**.

**Comprobaciones reales realizadas (no sustituyen los pasos):**
- `flutter build web --release`: compila (con `image_picker`, `image` y los módulos de las fases 2–4). Aprobado.
- `flutter build apk --debug`: compila. Aprobado.
- Pruebas automatizadas de la fase: ver README (registro de fases).

**Estado por paso:** 1–11 *bloqueados* (necesitan Android + terminal + cuentas reales + reglas desplegadas); 12–14 *bloqueados* (necesitan sesión de Superadmin/Admin real); 15–17 *bloqueados* (app con Firebase real); 18–22 *bloqueados* (necesitan la clave de servicio en el equipo del propietario y una terminal real; el script solo se probó en el emulador con `delete_terminal.test.js`, automatizado).

**Qué necesito de ti:** (1) autorizar el despliegue de `firestore.rules` (`firebase deploy --only firestore:rules --project la-granja-azul-app`) siguiendo el orden de Anexo C; (2) conectar un teléfono Android con depuración USB o decirme que cree un emulador; (3) pasarme por un canal seguro (o iniciar tú sesión en el equipo) cuentas de prueba de Superadmin, Admin, mesero y cocina; (4) para 18–22, ejecutar los comandos del script tú mismo con tu clave de servicio.

### Checklist de prueba física — Fase 3 (productos y carta digital)

Lo que las pruebas automatizadas **no** cubren: selector de fotos real, Firebase real y la vista en dispositivos. Nada de esto se ha ejecutado todavía.

**Requisito previo:** desplegar las reglas con autorización del propietario (`firebase deploy --only firestore`). Hasta entonces, contra Firebase real siguen las reglas anteriores: no existe `cartaFotos` y la URL de imagen sigue siendo obligatoria, así que guardar una foto o un plato sin URL fallaría por permisos.

| # | Paso | Resultado esperado | OK |
|---|------|--------------------|----|
| 1 | Admin (web) abre Carta → Nuevo plato → «Elegir foto» y elige una foto de varios MB | Muestra «Procesando…» unos segundos y luego la vista previa; el botón pasa a «Cambiar foto» | ☐ |
| 2 | Guardar el plato sin escribir URL | Se guarda; en la lista aparece con su miniatura | ☐ |
| 3 | En la consola de Firebase, `cartaFotos/{id del plato}` | Existe, `tipo: image/jpeg`, `foto` ≤ 100 KB | ☐ |
| 4 | Repetir 1–2 desde Android (galería del teléfono) con una foto tomada con la cámara en vertical | La foto queda derecha (no girada) | ☐ |
| 5 | Editar el plato → «Cambiar foto» y guardar | La carta pública muestra la foto nueva (tras recargar la página) | ☐ |
| 6 | Editar el plato → «Quitar foto» y guardar | Desaparece `cartaFotos/{id}`; el plato vuelve a su URL o al marcador | ☐ |
| 7 | Elegir un archivo que no es imagen (p. ej. un PDF renombrado) | Mensaje «No se pudo leer la imagen…»; no cambia nada | ☐ |
| 8 | Interruptor de disponibilidad en la lista de administración | Cambia al instante; la carta pública lo refleja sin recargar | ☐ |
| 9 | Carta pública (sin sesión) en celular, tablet y PC | Fotos reales visibles; los platos agotados van al final, atenuados y con «No disponible» | ☐ |
| 10 | Tocar un plato en la carta pública | Abre la ficha: foto grande, descripción completa, precio y disponibilidad; «Cerrar» la cierra | ☐ |
| 11 | Mesero (con la entrada registrada) intenta guardar una foto o editar un plato | No puede (las reglas lo rechazan) | ☐ |
| 12 | Carta con 20–30 platos con foto, en datos móviles | Carga razonable; las fotos aparecen a medida que llegan, sin bloquear la lista | ☐ |
| 13 | Consola de Firebase → Uso de Firestore tras una semana de pruebas | Lecturas y transferencia lejos de las cuotas de Spark (50 000 lecturas/día; 10 GiB/mes de salida) | ☐ |

#### Notas

- Cada visita a la carta pública descarga una foto por plato mostrado (≈ 40–90 KB cada una). Con ~30 platos son 1–3 MB por visita; 10 GiB/mes de salida alcanza para unos miles de visitas. Si el tráfico crece, alternativas sin Blaze: alojar las fotos con Firebase Hosting o en una URL externa (el campo URL sigue funcionando).
- Una foto cambiada no se actualiza en la carta de quien ya la tenía abierta hasta que recargue.

#### Sesión de pruebas del 2026-11-19 (Claude Code, equipo de desarrollo)

**Entorno disponible:** Windows 11, Chrome y Edge, Android SDK instalado **sin** emulador creado y **sin** teléfono ni tablet conectados; sin clave de servicio de Admin SDK ni contraseñas de cuentas de prueba; las reglas nuevas **no están desplegadas** (no autorizado) y la app no tiene modo emulador. Por eso ningún paso de esta lista pudo ejecutarse contra Firebase real y **ninguna casilla ☐ se marcó**.

**Comprobaciones reales realizadas (no sustituyen los pasos):**
- `flutter build web --release`: compila (con `image_picker`, `image` y los módulos de las fases 2–4). Aprobado.
- `flutter build apk --debug`: compila. Aprobado.
- Pruebas automatizadas de la fase: ver README (registro de fases).

**Estado por paso:** 1–13 *bloqueados*. Los pasos 1–7 requieren el selector real de fotos (Android/web) y escribir en Firebase real con reglas desplegadas; 8–10 y 12 requieren la carta real y dispositivos; 11 una cuenta de mesero real; 13 una semana de uso. Lo comprobado: la compilación web y Android con las dependencias de fotos.

**Qué necesito de ti:** autorizar el despliegue de reglas (necesario para `cartaFotos` y la URL opcional), una cuenta de Admin de prueba y un dispositivo Android o emulador; para el paso 13, revisar tú el uso de Firestore en la consola tras una semana.

### Checklist de prueba física — Fase 4 (mesas, pedidos y reservaciones)

Lo que las pruebas automatizadas **no** cubren: Firebase real, dos dispositivos a la vez y selectores de fecha/hora reales. Nada de esto se ha ejecutado todavía.

**Requisito previo:** desplegar `firestore.rules` con autorización del propietario (`firebase deploy --only firestore:rules`). Con las reglas anteriores, cancelar un pedido con motivo y toda la colección `reservaciones` darían `permission-denied`. No hay índices nuevos.

Usa cuentas existentes: un Admin, dos Meseros con la entrada registrada y un Cajero con la entrada registrada.

| # | Paso | Resultado esperado | OK |
|---|------|--------------------|----|
| 1 | Mesero: «Reservaciones» → «Nueva reservación». Mesa de 4, cliente, teléfono, 3 personas, hoy dentro de 3 h | Se guarda como «Pendiente» y aparece en «Hoy» | ☐ |
| 2 | Sin elegir mesa ni hora, pulsar «Guardar» | Marca los campos obligatorios; no guarda | ☐ |
| 3 | Reservar 5 personas en la mesa de 4 | Mensaje «La mesa 4 es para 4 personas como máximo» | ☐ |
| 4 | Reservar la misma mesa 1 h después de la anterior | Mensaje de cruce con la hora de la reserva existente | ☐ |
| 5 | Reservar la misma mesa 2 h exactas después | Se acepta | ☐ |
| 6 | Reservar una hora pasada | Rechaza («fecha y hora futuras») | ☐ |
| 7 | En Mesas, mirar la mesa reservada | Muestra «Reservada HH:mm · cliente» (hora de Lima) en la ventana del admin y del otro mesero | ☐ |
| 8 | «Confirmar» la reserva; luego «Editar» el teléfono | Pasa a «Confirmada» y la edición conserva el estado | ☐ |
| 9 | Cajero abre «Reservaciones» | Ve la lista, sin botones de gestión | ☐ |
| 10 | «Sentar y abrir pedido» en una confirmada | Abre el pedido de la mesa; la reserva pasa a «Cumplida» con «Ver pedido» | ☐ |
| 11 | Repetir 10 con la mesa ocupada por otro pedido | Error comprensible; la reserva sigue «Confirmada» | ☐ |
| 12 | Cancelar una reserva sin motivo, luego con motivo | Exige motivo (3–200 caracteres); queda «Cancelada» y muestra el motivo | ☐ |
| 13 | Reserva con la hora ya pasada | Aparece «No asistió»; antes de la hora no aparece | ☐ |
| 14 | Dos meseros: uno confirma mientras el otro edita la misma reserva | Ninguno se rompe; gana el último guardado válido | ☐ |
| 15 | Mesero: «Cancelar pedido» en un pedido abierto | Pide el motivo; la mesa queda libre; el detalle muestra «Motivo de cancelación» | ☐ |
| 16 | Admin cancela el pedido abierto de un mesero | Funciona y queda como cancelado por el admin | ☐ |
| 17 | Pedido registrado: buscar cancelar o editar | No hay botones; el pedido sigue inmutable | ☐ |
| 18 | Mesero registra la salida y abre «Reservaciones» | Pierde el acceso (módulo operativo); el Admin no | ☐ |
| 19 | Consola de Firebase: `reservaciones/{id}` y `pedidos/{id}` cancelado | Campos `motivoCancelacion` y `canceladoPor` correctos; ninguna reserva borrada | ☐ |

#### Notas

- El cruce de horarios de una misma mesa lo avisa la app; las reglas de Firestore no pueden consultar otras reservas. Dos personas reservando la misma mesa y hora en el mismo instante podrían crear ambas. Para el volumen del local es aceptable; si no, la alternativa es un documento «candado» por mesa y bloque horario.
- «Sentar» abre el pedido y luego marca la reserva: si la segunda escritura falla, el pedido queda abierto y la reserva «Confirmada» (la app lo avisa).

#### Sesión de pruebas del 2026-11-19 (Claude Code, equipo de desarrollo)

**Entorno disponible:** Windows 11, Chrome y Edge, Android SDK instalado **sin** emulador creado y **sin** teléfono ni tablet conectados; sin clave de servicio de Admin SDK ni contraseñas de cuentas de prueba; las reglas nuevas **no están desplegadas** (no autorizado) y la app no tiene modo emulador. Por eso ningún paso de esta lista pudo ejecutarse contra Firebase real y **ninguna casilla ☐ se marcó**.

**Comprobaciones reales realizadas (no sustituyen los pasos):**
- `flutter build web --release`: compila (con `image_picker`, `image` y los módulos de las fases 2–4). Aprobado.
- `flutter build apk --debug`: compila. Aprobado.
- Pruebas automatizadas de la fase: ver README (registro de fases).

**Estado por paso:** 1–19 *bloqueados*: todos necesitan las reglas nuevas desplegadas (la colección `reservaciones` y la cancelación con motivo no existen en las reglas de producción) y cuentas reales de Admin, dos meseros y cajero con la entrada registrada. Lo comprobado: la compilación.

**Qué necesito de ti:** autorizar el despliegue de reglas, cuentas de prueba (Admin, 2 meseros, cajero) y que el administrador de la consola de Firebase confirme que puedo crear y borrar datos de prueba, o crear un proyecto Firebase aparte para pruebas.

### Checklist de prueba física — Fase 5 (cocina)

Lo que las pruebas automatizadas **no** cubren: Firebase real, la tablet de cocina y varios dispositivos a la vez. Nada de esto se ha ejecutado todavía (ver el estado de las pruebas físicas de las fases 2 a 4 en el README).

**Requisito previo:** desplegar `firestore.rules` con autorización del propietario (`firebase deploy --only firestore:rules`). Con las reglas anteriores, registrar un pedido no lo envía a cocina y el tablero no puede mover nada. No hay índices nuevos. Los pedidos registrados antes de la Fase 5 aparecen como «Pendiente».

Cuentas: un cocinero y un mesero con la entrada registrada, y un Admin.

| # | Paso | Resultado esperado | Estado |
|---|------|--------------------|--------|
| 1 | Mesero abre una mesa, añade 2 platos (uno con observación) y pulsa «Registrar pedido» | El pedido aparece en la tablet de cocina, columna «Pendiente», en segundos y sin recargar | ☐ |
| 2 | Ver el ticket en la tablet (horizontal y vertical) | Mesa, mesero, hora de registro (Lima), cada plato con cantidad y observación, minutos de espera | ☐ |
| 3 | Cocinero pulsa «Empezar a preparar» | El ticket pasa a «En preparación»; el mesero ve «Cocina: En preparación» en su pedido | ☐ |
| 4 | Cocinero pulsa «Marcar listo» | Pasa a «Listo» con el aviso «Listo: espera al mesero»; el mesero ve «Cocina: Listo» | ☐ |
| 5 | Mesero abre el pedido → «Marcar entregado» | El ticket sale del tablero; el detalle muestra «Cocina: Entregado» | ☐ |
| 6 | Varios pedidos con horas distintas | El más antiguo va primero; el tiempo sube solo cada 30 s; pasa a color de atención a los 15 min y de retraso a los 30 min | ☐ |
| 7 | Dos cocineros pulsan «Empezar a preparar» sobre el mismo ticket a la vez | Solo uno lo logra; el otro ve un mensaje claro y el tablero se actualiza | ☐ |
| 8 | Otro mesero abre el pedido ajeno (si lo puede ver) o el mesero intenta mover un ticket en cocina | No ve «Marcar entregado» ni botones de cocina | ☐ |
| 9 | Cocinero registra su salida y mira el tablero | Pierde el acceso en vivo (módulo operativo); el Admin sigue viéndolo | ☐ |
| 10 | Admin abre «Cocina» sin registrar entrada | Ve el tablero y puede mover tickets (incluida la entrega) | ☐ |
| 11 | Cajero abre Pedidos | Ve el estado de cocina, sin botones de gestión; no tiene el módulo Cocina | ☐ |
| 12 | Celular (≈ 400 px): abrir Cocina | Una columna a la vez con filtros «Pendiente (n) / En preparación (n) / Listo (n)» | ☐ |
| 13 | Cancelar un pedido abierto y registrar otro | El cancelado no aparece en cocina; el registrado sí | ☐ |
| 14 | Consola de Firebase: `pedidos/{id}` entregado | `estadoCocina`, `registradoEn`, `preparandoEn`, `cocinaPor`, `listoEn`, `entregadoEn` con hora del servidor | ☐ |
| 15 | Tablet con la pantalla encendida durante un servicio completo | Sin cortes; los pedidos nuevos llegan solos | ☐ |

#### Notas

- La cocina escucha todos los pedidos (no solo los registrados) y filtra en la app; con mucho historial convendrá una consulta por estado (Fase 10).
- No hay aviso sonoro ni impresión de tickets.
- Un mesero que olvidó marcar «entregado» deja el ticket en la columna «Listo» hasta que él o un Admin lo entregue.

### Checklist de prueba física — Fase 6 (caja y ventas)

Lo que las pruebas automatizadas **no** cubren: Firebase real, varios dispositivos a la vez y conexiones interrumpidas. Nada de esto se ha ejecutado todavía.

**Requisito previo:** desplegar `firestore.rules` con autorización del propietario (`firebase deploy --only firestore:rules`). Sin las reglas nuevas, `pagos`, `cajas`, `cajaActiva` y `movimientosCaja` no existen y todo cobro es rechazado. Hay una consulta nueva con filtro `cajaId` y otra con filtro `creadoEn` (un solo campo, sin índice compuesto): si la consola pidiera un índice, créalo desde el enlace del error.

Cuentas: un cajero y un mesero con entrada registrada, un cocinero y un Admin. Usar datos de prueba, no datos reales del restaurante.

| # | Paso | Resultado esperado | Estado |
|---|------|--------------------|--------|
| 1 | Cajero con entrada abre «Caja» → «Caja» → fondo S/ 100.00 → «Abrir caja» | Caja abierta; aparece «Caja abierta» en el riel; `cajas/{id}` y `cajaActiva/actual` existen | ☐ |
| 2 | Un segundo usuario de caja o el Admin intenta abrir otra caja | Mensaje «Ya hay una caja abierta» | ☐ |
| 3 | Flujo completo: mesero registra pedido, cocina prepara y marca listo, mesero entrega | En Caja → «Cobrar» aparece la mesa con su total | ☐ |
| 4 | Antes de entregar: mirar «Cobrar» | El pedido está en «Aún no entregados», sin botón de cobro | ☐ |
| 5 | Cobrar en efectivo con S/ 60 sobre un total de S/ 51 | Muestra «Vuelto: S/ 9.00»; confirma; mesa libre en Mesas; pedido «Pagado» | ☐ |
| 6 | Cobrar otro pedido con tarjeta, Yape y Plin | Cobra el total exacto, sin vuelto | ☐ |
| 7 | Efectivo menor al total | «Falta S/ x» y no deja confirmar | ☐ |
| 8 | Dos cajeros abren el mismo pedido y cobran a la vez | Solo uno lo logra; el otro ve «ya fue cobrado» | ☐ |
| 9 | Cortar la red del dispositivo justo al confirmar el cobro; luego restaurarla | O se cobró todo (pago + pedido pagado + mesa libre) o nada; nunca la mesa libre sin pago ni pago sin cerrar el pedido | ☐ |
| 10 | Pulsar «Confirmar cobro» dos veces seguidas | Un solo pago en `pagos/{pedidoId}` | ☐ |
| 11 | Registrar un egreso (S/ 20, «Hielo») y un ingreso | Aparecen en «Movimientos»; el efectivo esperado cambia | ☐ |
| 12 | Cerrar la caja contando exactamente lo esperado | Cierra sin nota; «Cuadra» en Historial; ya se puede abrir otra caja | ☐ |
| 13 | Cerrar otra caja contando de menos | Exige motivo; Historial marca «Faltan S/ x» | ☐ |
| 14 | Con la caja cerrada, intentar cobrar | Botones deshabilitados y aviso «La caja está cerrada» | ☐ |
| 15 | Cajero registra su salida | Pierde el acceso a Caja en vivo; el Admin sigue entrando sin entrada | ☐ |
| 16 | Admin y Superadmin abren «Caja» desde su menú | Ven las 4 secciones y pueden cobrar y cerrar | ☐ |
| 17 | Mesero y cocinero | No ven el módulo Caja; abrir `/app/caja` los redirige | ☐ |
| 18 | «Ventas»: Hoy / Caja actual / Todas | Totales por método coinciden con lo cobrado | ☐ |
| 19 | Consola de Firebase: `pagos/{pedidoId}` | `cobradoPor`, `cobradoPorNombre`, `creadoEn` (hora del servidor), método, recibido y vuelto | ☐ |
| 20 | Celular (≈ 400 px): recorrer las 4 secciones | Barra inferior; sin desbordes; botones táctiles cómodos | ☐ |
| 21 | Intentar editar o borrar un pago o una caja cerrada desde la consola con un usuario de la app | Rechazado por las reglas | ☐ |

#### Notas

- No hay anulación ni devolución de cobros: un pago es definitivo. Corregirlo exigiría un flujo con autorización y auditoría que queda pendiente.
- El total del cobro lo calcula la app (las reglas no pueden sumar los detalles de un pedido); las reglas sí validan método, vuelto, quién cobra, hora del servidor, estado del pedido y la liberación de la mesa.
- No hay impresión de comprobantes ni facturación electrónica.

> **Reemplazado el 2026-11-27.** El módulo «Inventario» y el rol Almacén se retiraron: usar Anexo H. Este archivo se conserva solo como historial de la Fase 7.

### Checklist de prueba física — Fase 7 (inventario, recetas, costos, proveedores y compras)

Lo que las pruebas automatizadas **no** cubren: Firebase real y varios dispositivos. Nada de esto se ha ejecutado todavía.

**Requisito previo:** desplegar `firestore.rules` con autorización del propietario. Sin ellas las colecciones `insumos`, `movimientosInventario`, `proveedores`, `compras` y `recetas` rechazan todo. Hay consultas con `orderBy('creadoEn')` de un solo campo (sin índice compuesto). Usar datos de prueba, no los reales del restaurante.

Cuentas: un usuario de Almacén con entrada registrada, un Admin, un mesero y un cajero.

| # | Paso | Resultado esperado | Estado |
|---|------|--------------------|--------|
| 1 | Almacén abre «Inventario» → «Nuevo insumo» (Pollo, kg, mínimo 2, costo S/ 12.00) | Aparece con stock 0 kg | ☐ |
| 2 | «Entrada» de 10 kg | Stock 10 kg; en «Movimientos» queda con su autor y hora de Lima | ☐ |
| 3 | «Salida» de 1.5 kg con motivo; luego una salida mayor al stock | La primera baja el stock; la segunda muestra «No hay stock suficiente» y no cambia nada | ☐ |
| 4 | «Entrada», «Merma» y «Ajuste» (sumar y restar) sin motivo y con motivo | Sin motivo no deja guardar (también en entradas) | ☐ |
| 5 | Bajar el stock hasta el mínimo | Aparece «Stock bajo» y el filtro «Stock bajo (n)» lo lista; en 0, «Agotado» | ☐ |
| 6 | Dos usuarios sacan stock del mismo insumo a la vez | Ninguno deja el stock negativo ni inconsistente con los movimientos | ☐ |
| 7 | «Proveedores» → alta con RUC de 11 dígitos; RUC inválido; desactivar | RUC inválido se rechaza; el inactivo no sale al crear compras | ☐ |
| 8 | «Compras» → nueva compra de 2 insumos a un proveedor activo | Queda «Pendiente»; el stock no cambia | ☐ |
| 9 | «Recibir compra» | Pasa a «Recibida»; el stock sube en cada línea; el costo de cada insumo pasa al de la compra; hay un movimiento «Compra» por línea | ☐ |
| 10 | Intentar recibir otra vez la misma compra (otro dispositivo) | Mensaje «ya no está pendiente»; el stock no se duplica | ☐ |
| 11 | Cancelar una compra pendiente con motivo | Queda «Cancelada» con el motivo; ya no se puede recibir | ☐ |
| 12 | «Recetas» → crear la receta de un plato con 2 insumos | Muestra costo por porción, precio y margen; al cambiar el costo de un insumo, el costo de la receta cambia | ☐ |
| 13 | Almacén registra su salida y abre Inventario | Pierde el acceso en vivo; el Admin sigue entrando sin entrada | ☐ |
| 14 | Mesero, cajero y cocinero | No ven «Inventario»; abrir `/app/inventario` los redirige | ☐ |
| 15 | Consola de Firebase: intentar editar o borrar un movimiento o un insumo con un usuario de la app | Rechazado por las reglas | ☐ |
| 16 | Celular (≈ 400 px): recorrer las 5 pestañas y los diálogos | Sin desbordes; teclado no tapa los campos | ☐ |
| 17 | **Corrección de seguridad.** Almacén A crea una compra e intenta «Recibir compra» | Rechazada: «debe recibirla otra persona de Almacén»; Almacén B (u Admin) sí puede | ☐ |
| 18 | **Límite de 8 líneas en Firebase real:** crear una compra de 8 insumos distintos y recibirla con otro usuario; luego crear una de 9 | La de 8 se recibe sin «permission-denied» (si falla, el límite de accesos de producción es menor: bajar `InventoryValidation.maxLines` y las reglas); la de 9 no deja crearla | ☐ |
| 19 | Con un usuario de Almacén, editar un insumo existente | El costo aparece de solo lectura; con Admin se puede editar | ☐ |
| 20 | Recibir una compra y revisar en la consola los movimientos | Hay uno por línea con id `{compra}_{n}`, `linea`, `costoUnitario` y motivo vacío | ☐ |
| 21 | Con la consola de reglas (Simulador) o un cliente alterado: reescribir `stock` de un insumo sin movimiento nuevo | Rechazado | ☐ |

#### Notas

- **El stock no se descuenta solo al vender.** Las recetas calculan el costo, pero la salida de insumos por consumo se registra a mano («Salida»). Descontar automáticamente al cobrar o preparar un pedido queda pendiente (ver README).
- Una compra admite hasta **8 insumos** (límite **provisional**, hay que validarlo en Firebase real: producción limita los accesos a documentos por lote) y un insumo no puede repetirse en la compra (las líneas van ordenadas por insumo).
- Las reglas desenrollan las 8 líneas por índice y contrastan cada movimiento de compra con su línea (insumo, cantidad y costo). Por el límite de 1000 expresiones, el insumo de cada línea se exige al **recibir**, no al crear.
- Toda entrada manual exige motivo; el costo de un insumo solo lo cambia una compra recibida o Admin/Superadmin.

### Checklist de prueba física — Fase 8 (reportes y estadísticas)

Lo que las pruebas automatizadas **no** cubren: Firebase real con datos reales y el uso de lecturas (cuota de Spark). Nada de esto se ha ejecutado todavía.

**Requisito previo:** reglas de las fases 6 y 7 desplegadas (los reportes leen `pagos`, `compras`, `movimientosInventario`, `insumos`, `recetas`, `asistencias` y `pedidos/*/detalles`; la Fase 8 **no cambia las reglas**). Hay consultas por rango de un solo campo (`creadoEn`, `recibidoEn`, `entrada`), sin índice compuesto. Cuentas: un Admin o Superadmin, y un mesero, un cajero y un cocinero para comprobar que no entran. Tener algunos cobros, compras y asistencias de prueba.

| # | Paso | Resultado esperado | Estado |
|---|------|--------------------|--------|
| 1 | Admin abre «Reportes» → «Ventas», periodo «Hoy» | Total, n.º de ventas, ticket promedio y hora pico coinciden con lo cobrado en Caja (Caja → Ventas → Hoy) | ☐ |
| 2 | Cambiar a «Últimos 7 días», «Últimos 30 días» y «Este mes» | Las cifras cambian; «Por día» lista cada día de Lima; coincide con Caja → Ventas | ☐ |
| 3 | Cobrar algo pasadas las 19:00 de Lima (00:00 UTC) y mirar «Hoy» | Cuenta en el día de Lima, no en el siguiente | ☐ |
| 4 | Revisar «Por método de pago» y «Por cajero» | Las sumas cierran con el total; cada cajero con sus ventas | ☐ |
| 5 | «Platos» → «Analizar platos vendidos» | Ranking por cantidad; ingreso por plato coincide con los pedidos; sin pulsar el botón no se lee ningún detalle | ☐ |
| 6 | Platos con receta y sin receta | Con receta: costo y margen; sin receta: «sin receta» y aviso de cuántos quedan fuera del margen | ☐ |
| 7 | Con más de 300 pedidos cobrados en el periodo (si se puede) | Aviso «Solo se analizaron los 300 pedidos más recientes» | ☐ |
| 8 | «Asistencia» | Jornadas y horas por persona; una jornada abierta aparece como «abierta» y no suma horas; coincide con Asistencia (admin) | ☐ |
| 9 | «Inventario» | Valor del stock = suma stock × costo de los insumos activos; compras recibidas y mermas del periodo; lista de stock bajo | ☐ |
| 10 | Botón «Actualizar» de cada pestaña | Vuelve a leer y refleja un cobro o compra nuevos | ☐ |
| 11 | Mesero, cajero y cocinero | No ven «Reportes» en el menú; abrir `/app/reportes` los redirige | ☐ |
| 12 | Consola de Firebase → Uso | Abrir los reportes unas 10 veces no excede por mucho las lecturas esperadas (ventas ≈ n.º de cobros; platos ≈ n.º de pedidos) | ☐ |
| 13 | Celular (≈ 400 px): recorrer las 4 pestañas y los periodos | Sin desbordes; los filtros de periodo se acomodan en varias líneas | ☐ |

#### Notas

- Los reportes **no se actualizan en vivo** (salvo Asistencia): se leen al abrir o al pulsar «Actualizar», para cuidar la cuota de lecturas.
- El costo y el margen de platos usan el costo **vigente** de los insumos, no el de la fecha de la venta; son estimaciones.
- No hay exportación (CSV/PDF), gráficos de línea ni comparación entre periodos.
- Un cajero puede leer los pagos por las reglas de Caja, pero no ve el módulo Reportes.

### Checklist de prueba física — Fase 8B (descuento automático de inventario)

Lo que las pruebas automatizadas **no** cubren: la transacción real de la app contra Firestore, el límite de accesos de producción y el uso desde Cocina. Nada de esto se ha ejecutado.

**Requisito previo:** desplegar `firestore.rules` con autorización del propietario. Datos de prueba: 2 insumos con stock, un plato con receta (2 insumos), un plato sin receta, cuentas de Cocina (con jornada), Mesero y Admin.

| # | Paso | Resultado esperado | Estado |
|---|------|--------------------|--------|
| 1 | Mesero registra un pedido de 2 porciones del plato con receta; Cocina lo pasa a «Preparando» y luego «Marcar listo» | Pasa a «Listo»; el stock de cada insumo baja receta × 2; Movimientos muestra un «Consumo» por insumo con «Pedido …», responsable y hora | ☐ |
| 2 | En la consola, abrir `descuentosInventario/{pedido}` | Existe con n.º de insumos, platos sin receta, responsable y hora | ☐ |
| 3 | Dos cocineros pulsan «Marcar listo» a la vez en dos dispositivos | Solo uno descuenta; el otro ve el aviso; el stock baja una sola vez | ☐ |
| 4 | Pedido que necesita más stock del que hay, con Cocina | «Marcar listo» muestra «No hay stock suficiente…» con los insumos; el pedido sigue «Preparando» y el stock no cambia | ☐ |
| 5 | Pedido solo con el plato sin receta | Pasa a «Listo» sin movimientos; el marcador tiene `platosSinReceta` > 0 | ☐ |
| 6 | Receta con un insumo desactivado | Pasa a «Listo»; ese insumo no se descuenta; marcador con `insumosOmitidos` | ☐ |
| 7 | **Límite de accesos:** pedido que consuma 8 insumos distintos | Pasa a «Listo» sin «permission-denied». Si falla, bajar `ConsumptionPlanner.maxSupplies` y las reglas | ☐ |
| 8 | Pedido que necesite 9 insumos | Mensaje «usa más de 8 insumos»; no cambia nada | ☐ |
| 9 | Cancelar un pedido ya «Listo» | El stock **no** se repone; Cocina o la administración reponen con un ajuste con motivo | ☐ |
| 10 | Cocina intenta ver Movimientos/Inventario | No tiene el módulo; solo calcula el descuento | ☐ |
| 11 | Admin marca «Listo» un pedido | Descuenta igual, con su nombre como responsable | ☐ |
| 12 | Un pedido que ya estaba «Listo» antes del despliegue | No descuenta (ver README) | ☐ |
| 13 | **Forzado:** con Admin, repetir el paso 4 | Aparece «Falta stock» con los faltantes y un campo de motivo | ☐ |
| 14 | Motivo de 9 caracteres, vacío o solo espacios | No deja forzar; con 10 o más, sí | ☐ |
| 15 | Confirmar el forzado | Pasa a «Listo»; cada insumo baja hasta 0 como máximo (nunca negativo); un insumo que estaba en 0 no genera movimiento | ☐ |
| 16 | Consola: `excepcionesInventario/{pedido}` y `descuentosInventario/{pedido}` | La excepción tiene motivo, faltantes (necesario, descontado, faltante), tu uid y nombre y la hora; el marcador tiene `forzado: true` | ☐ |
| 17 | Intentar forzar el mismo pedido otra vez (otro dispositivo) o con otro Admin | Rechazado; el stock no vuelve a bajar | ☐ |
| 18 | Con Cocina y Mesero | No aparece la opción de forzar; Cocina no puede leer `excepcionesInventario` | ☐ |
| 19 | Forzado de un pedido con 8 insumos faltantes | Pasa sin «permission-denied» (si falla, el lote de 8 con excepción supera el límite de producción: bajar `maxSupplies`) | ☐ |

### Checklist físico: insumos, compras y utensilios

**Requisito previo:** reglas desplegadas con autorización del propietario (no
desplegadas todavía). Cuentas: Cocina, Mesero ×2, Cajero, Admin, Superadmin,
todos con entrada registrada salvo Admin/Superadmin. Los costos históricos de
insumos siguen pendientes de la migración autorizada aparte.

| # | Acción | Resultado esperado | ✔ |
|---|---|---|---|
| 1 | Cocina abre «Insumos» y crea un insumo | Se crea sin costo; no ve costos ni «Compras» | ☐ |
| 2 | Cocina registra una merma con motivo | Stock y movimiento coinciden | ☐ |
| 3 | Cocina abre `/app/compras` | Redirigida | ☐ |
| 4 | Admin fija el costo de un insumo | Aparece solo en pantallas de Admin | ☐ |
| 5 | Admin crea una compra de 5 líneas y la recibe | Recibida; stock y costos actualizados | ☐ |
| 6 | Intentar una compra de 6 líneas | La app no lo permite | ☐ |
| 7 | Cocina abre recetas | Ve ingredientes sin costos ni margen | ☐ |
| 8 | Admin da de alta un utensilio con costo | Aparece en el catálogo, con auditoría | ☐ |
| 9 | Admin registra el alta de existencias | Disponibles suben | ☐ |
| 10 | Mesero entrega utensilios a un compañero | Disponibles bajan, «en uso» y asignación suben | ☐ |
| 11 | Mesero registra devolución, pérdida y daño (con motivo) | Cantidades coherentes; sin negativos | ☐ |
| 12 | Mesero abre «Utensilios» | No ve costos ni valoración | ☐ |
| 13 | Admin revisa pérdidas | Ve el valor con el costo de la versión del movimiento | ☐ |
| 14 | Admin cambia el costo de un utensilio | Nueva versión; pérdidas viejas conservan su valor | ☐ |
| 15 | Cocina y Cajero abren `/app/utensilios` | Redirigidos | ☐ |
| 16 | Consola: editar o borrar un movimiento de utensilios | Rechazado | ☐ |
| 17 | Como Mesero, entregar utensilios a cualquier mesero activo | El selector lista todos los meseros activos (directorio mínimo: nombre y estado); no aparecen inactivos ni otros roles | ☐ |
| 18 | Proyecto separado: `limits_probe.js` | 5 líneas aceptada, 6 rechazada (ver Anexo F) | ☐ |
| 19 | Celular (≈ 400 px): recorrer Insumos, Compras y Utensilios | Sin desbordes | ☐ |


---

## Anexo I. Guía de Git y GitHub, entorno y secretos

> Procedente del README del plan maestro: guía de trabajo en equipo con Git, diagnóstico del entorno del 2026-10-26 (equipo de referencia, **no reverificado**) y normas sobre secretos. Los comandos usan PowerShell.


### Guía de Git y GitHub para el equipo

Repositorio: <https://github.com/IsraMagallanes/La-Granja-Azul>

#### Reglas de oro

1. **Nadie hace push directo a `main`.** Los cambios llegan a `main` solo mediante **Pull Request (PR)**.
2. **Cada integrante trabaja en su propia rama.** Ejemplos:

| Rama | Para qué |
|---|---|
| `feature/carta` | Módulo de la carta |
| `feature/pedidos` | Módulo de pedidos |
| `feature/inventario` | Módulo de inventario |

3. Antes de crear una rama, actualiza `main`.
4. Antes de abrir un PR, trae a tu rama los últimos cambios de `main`.
5. Haz commits pequeños y con mensajes claros.

> Todos los comandos son para **PowerShell**. Ejecútalos dentro de la carpeta del proyecto, salvo el primero.

#### 1. Clonar el proyecto y descargar dependencias

Solo se hace una vez por computadora.

```powershell
cd C:\Users\TU_USUARIO\StudioProjects
git clone https://github.com/IsraMagallanes/La-Granja-Azul.git
cd La-Granja-Azul
flutter pub get
```

Comprueba que el entorno esté sano:

```powershell
flutter doctor -v
```

#### 2. Actualizar `main` con `git pull`

Haz esto al comenzar cada día de trabajo y antes de crear una rama nueva.

```powershell
git switch main
git pull origin main
```

#### 3. Crear una rama personal desde `main` actualizado

Cada quien usa la rama de su módulo. Ejemplo para la carta:

```powershell
git switch main
git pull origin main
git switch -c feature/carta
```

Para los otros módulos cambia solo el nombre:

```powershell
git switch -c feature/pedidos
git switch -c feature/inventario
```

Comprueba en qué rama estás:

```powershell
git branch --show-current
```

#### 4. Guardar cambios con `git add` y `git commit`

```powershell
git status
git add lib/features/carta/carta_page.dart
git commit -m "Agrega pantalla de carta con lista de platos"
```

Para agregar todo lo modificado (revisa antes con `git status` que no haya archivos que no quieras subir):

```powershell
git add .
git commit -m "Agrega pantalla de carta con lista de platos"
```

Recomendaciones para el mensaje:

- Empieza con un verbo: `Agrega`, `Corrige`, `Actualiza`.
- Describe qué hace el cambio, no "cambios" ni "arreglos".

#### 5. Subir tu rama

**Primera vez** (la rama aún no existe en GitHub):

```powershell
git push -u origin feature/carta
```

**Siguientes veces** (la rama ya está enlazada):

```powershell
git push
```

#### 6. Traer cambios recientes de `main` a tu rama

Hazlo cuando otro compañero ya fusionó su trabajo en `main`, y siempre antes de abrir tu PR.

```powershell
git switch main
git pull origin main
git switch feature/carta
git merge main
```

Si no hay conflictos, sube el resultado:

```powershell
git push
```

#### 7. Pull Request: crear, revisar y fusionar

##### Crear el PR

1. Sube tu rama (`git push`).
2. Entra a <https://github.com/IsraMagallanes/La-Granja-Azul>.
3. Pulsa **Compare & pull request** (o ve a la pestaña *Pull requests* → **New pull request**).
4. Configura: **base: `main`** ← **compare: `feature/carta`**.
5. Escribe un título claro y una descripción breve de qué cambia y cómo probarlo.
6. Pide la revisión de al menos un compañero en **Reviewers**.

##### Revisar el PR

- Abre la pestaña **Files changed** y lee los cambios.
- Comenta líneas concretas si hay dudas.
- Usa **Review changes** → **Approve** o **Request changes**.
- Si piden cambios, haz los commits en tu misma rama y ejecuta `git push`; el PR se actualiza solo.

##### Fusionar el PR

- Fusiona solo cuando esté aprobado y GitHub no muestre conflictos.
- Pulsa **Merge pull request** → **Confirm merge**.
- Opcional: pulsa **Delete branch** para borrar la rama en GitHub.

#### 8. Actualizar el `main` local después de la fusión

```powershell
git switch main
git pull origin main
```

Si vas a seguir trabajando en el mismo módulo, vuelve a tu rama y trae `main`:

```powershell
git switch feature/carta
git merge main
```

Si ya borraste la rama en GitHub y no la necesitas, bórrala también en tu computadora:

```powershell
git branch -d feature/carta
```

#### 9. Cambios locales sin guardar

Si necesitas cambiar de rama o hacer `git pull` y tienes cambios sin commit, puedes guardarlos temporalmente:

```powershell
git stash push -m "trabajo en carta a medias"
git switch main
git pull origin main
git switch feature/carta
git stash pop
```

Alternativa: haz un commit con lo que tengas (`git add .` y `git commit -m "..."`) y cambia de rama después.

Comandos útiles para ver qué tienes:

```powershell
git status
git diff
git stash list
```

#### 10. Qué hacer si aparecen conflictos

Un conflicto ocurre cuando dos personas modificaron las mismas líneas. Git lo avisa al hacer `git merge main` o `git pull`.

1. Mira qué archivos tienen conflicto:

   ```powershell
   git status
   ```

2. Abre cada archivo en conflicto. Verás marcas como estas:

   ```text
   <<<<<<< HEAD
   tu versión
   =======
   versión de main
   >>>>>>> main
   ```

3. Deja el código final correcto y **borra las marcas** `<<<<<<<`, `=======` y `>>>>>>>`.
4. Marca el conflicto como resuelto y termina la fusión:

   ```powershell
   git add lib/features/carta/carta_page.dart
   git commit
   ```

5. Comprueba que el proyecto sigue funcionando:

   ```powershell
   flutter pub get
   flutter analyze
   ```

6. Sube el resultado:

   ```powershell
   git push
   ```

Si te enredas y quieres cancelar la fusión antes de terminarla:

```powershell
git merge --abort
```

Si dudas sobre qué versión conservar, pregunta a quien escribió el otro cambio antes de borrar nada.

#### 11. Errores comunes

| Mensaje o situación | Causa | Solución |
|---|---|---|
| `error: failed to push some refs ... (non-fast-forward)` | Tu rama remota tiene commits que no tienes | `git pull` y luego `git push` |
| `fatal: The current branch ... has no upstream branch` | Es la primera vez que subes la rama | `git push -u origin nombre-rama` |
| `Your local changes would be overwritten by merge` | Tienes cambios sin guardar | Haz commit o `git stash push` y repite |
| Estoy trabajando en `main` por error (aún sin commit) | No creaste tu rama | `git switch -c feature/carta` (los cambios te acompañan) |
| Hice commit en `main` por error (aún sin push) | Igual que arriba | Crea la rama con `git switch -c feature/carta` y pide ayuda para devolver `main` a su estado |
| `Permission denied` o `Authentication failed` | Falta acceso o sesión de GitHub | Pide que te agreguen como colaborador e inicia sesión de nuevo |
| El PR muestra conflictos | `main` avanzó desde que creaste la rama | Haz el paso 6 y resuelve conflictos (paso 10) |
| La app no compila tras un `pull` | Cambiaron dependencias | `flutter pub get` |

#### 12. Recomendaciones para no sobrescribir el trabajo de otros

- **Nunca** uses `git push --force` ni `git push -f`.
- **No** hagas push directo a `main`; usa siempre PR.
- **No** trabajes en la rama de otra persona sin avisarle.
- Ejecuta `git pull origin main` antes de crear una rama y `git merge main` antes de abrir el PR.
- Revisa `git status` antes de cada `git add`.
- Evita editar a la vez los mismos archivos que otro compañero (por ejemplo `pubspec.yaml`, rutas o configuración compartida); avisen por el grupo cuando haya que tocarlos.
- Haz PR pequeños y frecuentes en lugar de uno gigante al final.
- No uses `git reset --hard` ni `git checkout -- .` si no estás seguro: borran cambios sin guardar.
- Para ramas largas, haz `git merge main` seguido para que los conflictos sean pequeños.

---

### Versiones y tecnologías del proyecto

Entorno diagnosticado el **26/10/2026**. Este bloque distingue dos cosas:

- **Requisitos del proyecto:** lo que el proyecto necesita realmente y que todos deben cumplir.
- **Equipo de referencia:** las versiones exactas de la computadora donde se hizo el diagnóstico. Sirven como referencia, no son obligatorias salvo donde se indica.

#### Requisitos obligatorios para los compañeros

Estos valores salen de los archivos del proyecto (`pubspec.yaml`, `android/`):

| Requisito | Valor exigido | Origen |
|---|---|---|
| Dart SDK | `^3.13.5` (o superior compatible) | `pubspec.yaml` → `environment.sdk` |
| Flutter | Una versión estable que incluya Dart 3.13.5 o superior (la de referencia es 3.47.7) | Se deriva del requisito de Dart |
| Java del proyecto | Compatibilidad Java 17 | `android/app/build.gradle.kts` |
| Gradle Wrapper | 9.3.1 (se descarga solo con `gradlew`) | `android/gradle/wrapper/gradle-wrapper.properties` |
| Android Gradle Plugin | 9.1.0 | `android/settings.gradle.kts` |
| Kotlin (plugin Gradle) | 2.4.0 | `android/settings.gradle.kts` |
| Dependencias Dart | Las versiones de `pubspec.lock` (se instalan con `flutter pub get`) | `pubspec.lock` |
| Git | Cualquier versión reciente | — |
| Acceso a Firebase | Proyecto `la-granja-azul-app` | `.firebaserc` |

Para Node.js, npm, Firebase CLI y FlutterFire CLI el proyecto no fija una versión; se recomienda usar versiones actuales y similares a las del equipo de referencia.

#### Equipo de referencia (diagnóstico del 26/10/2026)

##### Herramientas

| Herramienta | Versión |
|---|---|
| Flutter | 3.47.7 (stable) |
| Dart | 3.13.5 |
| Node.js | 24.21.0 |
| npm | 11.19.0 |
| Firebase CLI | 15.31.0 |
| FlutterFire CLI | 1.4.1 |
| Android Studio | 261.26222.65 |
| Android SDK | 37.0.0 (plataformas 34, 35, 36 y 37.0) |
| Android NDK | 28.2.13676358 |
| Emulador de Android | 37.1.11 |
| JDK Temurin (`JAVA_HOME`) | 21.0.12 |
| JDK de Flutter / Android Studio | 25.0.3 |
| Gradle Wrapper | 9.3.1 |
| Android Gradle Plugin | 9.1.0 |
| Git | 2.55.0.windows.5 |

##### Dependencias principales de Flutter

| Paquete | Versión | Uso |
|---|---|---|
| flutter_riverpod | 3.4.3 | Manejo de estado |
| go_router | 18.1.1 | Navegación |
| equatable | 3.0.0 | Comparación de objetos |
| rxdart | 0.28.0 | Programación reactiva |
| firebase_core | 5.1.0 | Base de Firebase |
| firebase_auth | 7.0.1 | Autenticación |
| cloud_firestore | 7.1.0 | Base de datos |
| qr_flutter | 4.1.0 | Generación de códigos QR |
| mobile_scanner | 7.4.2 | Lectura de códigos QR |
| shared_preferences | 2.5.6 | Almacenamiento local |
| url_launcher | 6.3.3 | Abrir enlaces externos |
| flutter_lints (dev) | ^6.0.0 | Reglas de estilo |

#### Comandos para consultar las versiones

```powershell
flutter --version
dart --version
node -v
npm -v
firebase --version
dart pub global list
java -version
git --version
flutter doctor -v
```

Para ver la versión de Gradle Wrapper y del plugin de Android:

```powershell
Get-Content android\gradle\wrapper\gradle-wrapper.properties
Get-Content android\settings.gradle.kts
```

Para ver las versiones exactas de las dependencias:

```powershell
flutter pub deps --style=compact
```

> Si `flutterfire --version` no responde, la carpeta `%LOCALAPPDATA%\Pub\Cache\bin` probablemente no está en el `PATH` de Windows. Si `flutter doctor` marca algún problema, compártelo con el equipo antes de continuar.

#### Seguridad: qué nunca se sube a GitHub

> ⚠️ **Nunca subas a GitHub claves privadas de Firebase Admin SDK, contraseñas, tokens ni ningún secreto.** Un repositorio, aunque luego se borre el archivo, conserva el historial. Si se sube un secreto por error, avisa de inmediato al responsable del proyecto: hay que **revocar y regenerar** la clave, no solo borrarla.

**No subir:**

- Archivos JSON de cuenta de servicio / clave privada del Firebase Admin SDK (por ejemplo `*-firebase-adminsdk-*.json`).
- Contraseñas, tokens de acceso, claves de API privadas.
- Archivos `.env` o similares con secretos.
- Archivos de firma de Android (`*.jks`, `*.keystore`) ni `key.properties`.

##### Diferencia con `google-services.json` y `firebase_options.dart`

| Archivo | Qué contiene | ¿Es un secreto? |
|---|---|---|
| Clave privada de Firebase Admin SDK | Credenciales de administrador con acceso total al proyecto | **Sí. Nunca se sube.** |
| `android/app/google-services.json` | Identificadores de la app Android para conectarse a Firebase | No es una clave privada. Es configuración de cliente. |
| `lib/firebase_options.dart` | Identificadores de las apps (Android, web, Windows) para Firebase | No es una clave privada. Es configuración de cliente. |

`google-services.json` y `firebase_options.dart` los genera FlutterFire y los necesita la app para funcionar; su contenido viaja dentro de la app instalada. Aun así, **la seguridad real está en las reglas de Firestore** (`firestore.rules`) y en la autenticación, no en ocultar estos archivos. Si las reglas son laxas, cualquiera con esos identificadores podría leer o escribir datos.

Antes de cada commit revisa qué vas a subir:

```powershell
git status
git diff --staged
```


---

## Anexo J. Pago mixto, comprobantes, códigos de barras de utensilios e información comercial (2026-11-29)

Este anexo documenta el trabajo de la sesión del 2026-11-29. **Nada se desplegó ni se migró:** no se ejecutó `firebase deploy`, no se tocó Firestore real, Hosting ni Storage, no se cambió el plan Spark y no se contrató ningún servicio. Las reglas nuevas solo existen en `firestore.rules` local y se probaron en el emulador. **Antes de usar estas funciones contra el proyecto real hay que desplegar las reglas (con autorización del propietario)**; sin ellas, el cobro nuevo, el código de barras de utensilios y la información comercial serán rechazados por el servidor.

### J.1 Estado de las funcionalidades

| Funcionalidad | Estado |
|---|---|
| Cobro con Efectivo, Tarjeta, Yape, Plin y **Mixto** (2 a 4 métodos, un importe por método) | ✅ implementado y probado (pruebas Dart y de reglas) |
| Desglose guardado por pago y repartido en Caja, Ventas y Reportes | ✅ |
| Solicitud de **boleta** o **factura** con datos del cliente (pendiente de emisión) | ✅ solo el registro de la solicitud |
| **Emisión electrónica** (SUNAT / proveedor autorizado) | ⏳ **pendiente**: no existe integración, número, serie, QR, XML ni PDF |
| **Propinas** | ⏳ **pendiente**: no se registran ni afectan ventas ni reportes |
| Código de barras en Utensilios (registro, edición, escaneo, búsqueda, duplicados) | ✅ implementado y probado; escaneo con cámara real sin verificar |
| Información comercial en Configuración (solo Superadmin) | ✅ |
| Logotipo guardado en Firestore (≤ 100 KB) | ✅ (carga de archivo real sin verificar en dispositivo) |
| Footer público, «Quiénes somos» y logotipo/descripción en la carta pública | ✅ en pruebas de widget; 🟡 sin verificar en navegadores reales |

### J.2 Caja: pago mixto

- **Archivos:** `lib/features/cashier/models/payment_plan.dart` (reparto y validación pura), `cash_models.dart` (`Payment.breakdown`, `Payment.isMixed`, `CashSummary` con `mixedCount` y `countByMethod`), `cash_service.dart`, `firestore_cash_repository.dart`, `widgets/charge_dialog.dart`.
- **Reparto:** `PaymentPlan` guarda por método el importe **aplicado a la venta** (no lo entregado). Un método aparece una sola vez (máximo 4). Valida: al menos un método, importes enteros positivos, suma exactamente igual al total (muestra «Falta S/ X» o «Excede S/ X»), y, si hay efectivo, que lo recibido no sea menor al efectivo asignado. El **vuelto** sale solo del efectivo: `efectivo recibido − efectivo asignado`.
- **Pantalla:** chips Efectivo, Tarjeta, Yape, Plin y Mixto. En Mixto, filas «método + importe», botón «completar con lo que falta», quitar fila (mínimo 2) y «Agregar método». El botón «Confirmar cobro» queda deshabilitado mientras el reparto no cuadre.
- **Sin cobros duplicados (3 capas):** (1) el diálogo se bloquea mientras cobra; (2) `CashService` rechaza un segundo cobro simultáneo del mismo pedido; (3) el documento `pagos/{pedidoId}` usa el id del pedido y las reglas solo permiten crearlo una vez, en el mismo lote que cierra el pedido y libera la mesa.
- **Reportes y Caja:** cada pago mixto se **reparte** entre sus métodos. Ejemplo: venta de S/ 50 con S/ 30 Yape + S/ 20 efectivo ⇒ Yape 30, Efectivo 20, total vendido 50 (no hay un ingreso «mixto» adicional). Se muestran además: cantidad de operaciones por método, cantidad y total de operaciones mixtas (informativo, ya repartido), desglose de cada pago mixto y comprobantes solicitados. El efectivo esperado del cierre de caja usa solo la parte en efectivo (sin vuelto).
- **Cierre de caja:** sin cambios de esquema (`ventasEfectivo`, `ventasOtros`).

### J.3 Esquema de Firestore: `pagos/{pedidoId}` (cambio compatible)

Campos **nuevos y opcionales**; los pagos históricos no se modifican ni se migran.

| Campo | Tipo | Notas |
|---|---|---|
| `metodo` | string | ahora también `'mixto'` |
| `desglose` | mapa método → centavos | claves `efectivo`, `tarjeta`, `yape`, `plin`; cada importe entero > 0; suma = `total`; mixto ⇒ ≥ 2 claves; método único ⇒ 1 clave igual a `metodo` |
| `recibido` / `vuelto` | int | con `desglose`: `recibido = total + vuelto`; `vuelto > 0` solo si hay efectivo |
| `comprobante` | mapa | ver J.4 |

**Compatibilidad:** sin `desglose`, la regla antigua sigue vigente (`metodo` en los 4 métodos; efectivo con `recibido ≥ total`). La app lee un pago sin `desglose` como `{metodo: total}`. Un cliente antiguo seguirá pudiendo cobrar con la forma vieja. **Riesgo:** un pago nuevo (con `desglose` o `comprobante`) fallará con permiso denegado si las reglas no están desplegadas; no corrompe datos.

### J.4 Comprobantes: solicitud pendiente de emisión

- `comprobante` = `{tipo: 'boleta'|'factura', estado: 'pendienteEmision', …}`. Boleta: `documento` (DNI de 8 dígitos) y `nombre` opcionales. Factura: `documento` (RUC), `razonSocial` y `direccionFiscal` obligatorios.
- **RUC:** 11 dígitos, prefijo 10/15/16/17/20 y dígito verificador (módulo 11) en la app (`lib/core/validators/peru_ids.dart`); las reglas verifican el formato y el prefijo (no el dígito verificador). **No se consulta a la SUNAT:** que el RUC tenga forma válida no prueba que exista.
- La reglas rechazan cualquier estado distinto de `pendienteEmision` y cualquier clave extra (número, serie, QR…): **no se puede simular una emisión.**
- **Integración futura:** como el pago es inmutable, la emisión deberá guardarse en una colección aparte (p. ej. `comprobantesEmitidos/{pedidoId}`) escrita por el emisor autorizado, y se añadirán los estados correspondientes en `ReceiptStatus`. Debe decidirse con asesoría tributaria; este trabajo **no** la implementa.
- Una boleta a un cliente identificado y la obligación de identificar al cliente según el monto no se aplican automáticamente: queda a criterio del restaurante y de su contador.

### J.5 Utensilios: código de barras

- **Reutiliza** `BarcodeCode` (GTIN-13, EAN-8, UPC con dígito verificador), `BarcodeScanPage` y `barcodeReaderProvider` de insumos. Los **datos siguen separados**: índice propio `codigosBarrasUtensilios/{código}` (`{utensilioId, creadoEn}`) y campo opcional `codigoBarras` en `utensilios/{id}`. Un mismo código puede existir en un insumo y en un utensilio sin chocar.
- **Unicidad:** el id del documento del índice hace único el código; alta, cambio y retiro del código se hacen en una **transacción** con el utensilio y su auditoría (`campos` incluye solo el nombre `codigoBarras`).
- **Reglas:** solo Admin/Superadmin crean el índice y solo cuando el utensilio queda con ese código; el índice se borra solo si el utensilio ya no lo usa; no se puede «robar» el código de otro utensilio. Lectura: quien ve utensilios.
- **Pantalla:** campo «Código de barras (opcional)» con botón de escaneo en el diálogo de alta/edición, aviso de duplicado y de formato; en la lista, buscador por nombre o código y botón de escaneo que filtra al utensilio (o avisa «ningún utensilio tiene el código»). Los movimientos se registran desde la ficha encontrada.
- **Limitación:** exige un código GTIN válido. Los utensilios sin código de fábrica (p. ej. bandejas) pueden quedar sin código; no se generan códigos internos.

### J.6 Información comercial y web pública

- **Datos:** `negocio/perfil` (documento único) con RUC, razón social, descripción, dirección, teléfono, WhatsApp (canónico `+51…`), correo, horarios, enlaces (Facebook, Instagram, TikTok, YouTube, X) y textos opcionales de «Quiénes somos» (historia, misión, visión). **No existe campo de nombre comercial** (identidad fija). Solo se guardan los campos con valor; `ultimaAuditoriaId` es un identificador opaco (la auditoría solo la lee el Superadmin).
- **Logotipo:** `negocioLogo/actual` = JPEG ≤ 100 KB como bytes, igual que `cartaFotos`/`insumoFotos`. **Decisión:** Firebase Storage no está disponible en el plan Spark y no se cambió de plan. La app reduce cualquier PNG/JPG (las transparencias se pintan sobre blanco) hasta caber. Un logo de alta resolución perderá definición.
- **Reglas (`validBusiness`):** lectura **pública**; escritura solo Superadmin, con auditoría (`configurar_negocio`), claves cerradas (`hasOnly`), formatos (RUC, teléfono, WhatsApp, correo), enlaces `https://` del dominio de cada red y tamaños máximos. Nada interno se expone: las demás colecciones siguen cerradas al público (hay prueba).
- **Permisos:** hoy la matriz de permisos **no concede** este módulo al Admin, por lo que solo el Superadmin lo edita; los demás roles no ven la sección. No se modificó la matriz. Para habilitar al Admin habría que añadir el módulo a `PermissionService` y a `firestore.rules`.
- **Web pública:** `PublicFooter` (logotipo, descripción, RUC y razón social, dirección, horarios, teléfono, WhatsApp con enlace `wa.me`, correo, redes, «Quiénes somos» y «Carta digital») aparece en `/carta` y en `/quienes-somos` (ruta pública nueva, sin sesión). El encabezado de la carta muestra el logotipo y la descripción configurados. Todo se lee en vivo del documento: **al guardar en Configuración la web cambia sola, sin editar la web**. Lo no configurado **no se muestra**; sin datos, «Quiénes somos» solo indica que la información no está disponible. No hay textos de historia, misión ni visión predefinidos.
- **Estructura (`PublicPageShell`, `public_page_shell.dart`):** `/carta` y `/quienes-somos` comparten **encabezado** (ancho completo, logotipo y navegación Carta digital / Quiénes somos), **contenido** propio de cada página y **pie**. El conjunto mide al menos la altura de la ventana: con poco contenido el pie queda al fondo; con mucho, aparece después con el desplazamiento normal (sin `fixed` ni superposición).
- **Moneda pública:** dentro de `PublicPageShell` un `MoneyScope` propio fuerza **solo soles** (`S/ 15,00`, con el formato regional ya usado): la conversión a dólares/euros de Configuración no se aplica a la web pública. Lo guardado y los cálculos de ventas y reportes no cambian; el resto de la app conserva la moneda elegida.
- **Alcance de «web»:** la web pública es la propia aplicación Flutter compilada para web (`/carta`); **Firebase Hosting no está configurado ni desplegado**.

### J.7 Pruebas de esta sesión

**Automatizadas (locales):** `flutter test` completo: **758 pruebas pasan**. Nuevas o ampliadas: `cashier_test.dart` (pago mixto, vuelto, duplicados, comprobantes, resumen, lectura de pagos antiguos, diálogo), `reports_test.dart` (mixto repartido), `utensils_test.dart` (código canónico, búsqueda, duplicados, diálogo), `business_test.dart` (validación, permisos, Configuración, logo, footer, «Quiénes somos», actualización en vivo, enlaces, 360/768/1400 px). Reglas en el emulador local: suite completa **709 pruebas pasan**, con `caja_mixto.rules.test.js` (13), `utensilios_barcode.rules.test.js` (11) y `negocio.rules.test.js` (12) nuevas.

**No verificado (requiere dispositivos o servicios reales):** escaneo con cámara de un código real en Android/Windows/web; selección de archivo del logotipo en dispositivos reales; WhatsApp/teléfono/correo abriéndose en el sistema; aspecto en navegadores y móviles reales; reglas desplegadas en Firebase real; Firestore real con el cobro nuevo; flujo completo con el restaurante.

### J.8 Carta pública sin banner y dashboard con gráficos

- **Carta (`/carta`):** se eliminó el banner («Nuestra carta / Disfruta el mejor sabor…», degradado e imagen del plato). Queda un título simple («Nuestra carta») con su subtítulo, sin fondo ni imágenes, dentro del contenedor centrado y alineado con los filtros de categoría. `BrandBackdrop` y `assets/images/plato.png` siguen en uso en la pantalla de acceso, por eso no se borraron.
- **Dashboard (Admin/Superadmin):** usa `fl_chart` (**dependencia nueva**: `fl_chart ^1.3.2`).
  - KPIs: ventas de hoy, pedidos hoy, pedidos abiertos y mesas ocupadas, con «± % vs ayer» cuando hay base de comparación (si ayer no hubo datos no se muestra un porcentaje).
  - Gráficos: ventas de los últimos 7 días (área), pedidos de hoy por hora (barras), pedidos por estado de los últimos 7 días (dona, mismos colores que las etiquetas de la tabla) y top 5 de platos de la semana (barras horizontales). Cada uno tiene estado de carga, de error y vacío con mensaje.
  - Datos: `lib/features/admin/models/dashboard_data.dart` (agregaciones puras: `SalesSnapshot`, `OrderStats`), `controllers/dashboard_providers.dart` (`dashboardSalesProvider`, `refreshDashboard`), `widgets/dashboard_charts.dart`. Reutiliza `ReportsRepository.payments` y `soldItems`: **no se añadieron consultas ni cambios de esquema ni de reglas**.
  - Las ventas salen de los pagos cobrados: un pedido cancelado no tiene pago y no suma; un pago mixto cuenta una sola vez por su total.
  - Costo de lecturas (Spark): los platos del top se leen de los últimos 100 pedidos cobrados de la semana (en tandas de 10 en paralelo); si hubo más, el gráfico lo avisa. Ventas y top se leen al abrir y con el botón «Actualizar datos»; pedidos y mesas siguen en vivo.
  - Pruebas: `test/features/dashboard_test.dart` (agregaciones, estados vacío/carga/error, variación, layout 1 y 2 columnas). **Sin verificar:** aspecto en una ventana real, rendimiento con muchos pedidos y los tooltips con ratón/táctil en dispositivos reales.

### J.9 Paginación y búsqueda en Administración de la carta y Recetas

- **Componentes reutilizables:** `lib/core/widgets/search_bar_field.dart` (`SearchBarField`, retardo de 300 ms), `lib/core/widgets/pagination_bar.dart` (`PaginationBar`: anterior, números con «…», siguiente y «Mostrando 21-40 de 57»), `lib/core/paging/paging.dart` (`PageSlice`, `ListQuery`, `ListQueryController`), `lib/core/text/text_fold.dart` (minúsculas y sin tildes) y `lib/features/menu/services/dish_filter.dart` (`filterDishes`, común a ambas pantallas).
- **Pantallas:** Carta › Administración de la carta (buscador, filtro por categoría con desplegable y tocando la categoría, 20 platos por página) y Insumos › Recetas (buscador, filtro Todas / Con receta / Sin receta, 20 por página; también para Cocina, sin costos).
- **Estado conservado:** búsqueda, filtro y página viven en `menuAdminQueryProvider` y `recipesQueryProvider` (proveedores que no se destruyen), de modo que sobreviven a abrir y cerrar editores y a cambiar de pantalla. Buscar o filtrar vuelve a la página 1; una página fuera de rango se lleva a la última que exista.
- **Decisión sobre «paginar en la consulta»:** la carta y las recetas llegan desde Firestore como una suscripción en vivo a toda la colección (cientos de documentos como mucho), la misma que usa la carta pública y que se copia a SQLite para uso sin conexión. Firestore no ofrece `OFFSET`, `COUNT` barato ni búsqueda por subcadena sin tildes, y la copia SQLite es solo un espejo de respaldo. Por eso el filtrado y el recorte por página se hacen **en memoria sobre lo ya cargado** (no añade lecturas). Si la carta creciera a miles de platos habría que añadir un campo de búsqueda plegado y paginar con cursores; no se hizo por no ser necesario hoy.
- **Pruebas:** `test/features/paging_test.dart` (14): plegado de texto, páginas y rangos, números de página, debounce de 300 ms, búsqueda sin tildes, categoría, filtros de recetas, mensaje vacío y conservación de filtro y página. **Sin verificar:** uso con ratón en una ventana real y con cientos de platos.

### J.10 Eliminación de registros (`lib/features/removal`)

Acción «Eliminar» para categorías, platos, mesas, insumos, proveedores, compras, recetas y utensilios (Personal no la tiene: usa suspender/dar de baja).

- **Permisos**: solo Superadmin y Admin. `RecordRemovalService` lo valida en la capa de servicio, `DeleteIconButton` no se dibuja para otros roles y `firestore.rules` lo vuelve a exigir (`isAdmin()`).
- **Lógica vs física**: con historial se marca `eliminado`, `eliminadoEn`, `eliminadoPor` y `auditoriaEliminacion` (regla `softDelete`, que solo admite esas claves y exige la auditoría en el mismo lote); sin historial se borra el documento y sus índices (`codigosBarras`, `insumoFotos`, `costosInsumos`, `codigosBarrasUtensilios`, `costosUtensilios`). Los repositorios ocultan `eliminado == true` de listas y selectores; los documentos antiguos sin el campo cuentan como no eliminados (sin migración).
- **Criterios**: plato → siempre lógica (los pedidos lo referencian dentro de cada pedido y no se puede comprobar barato); categoría → bloqueada si tiene platos no eliminados (indica cuántos), lógica si solo tiene eliminados, física si nunca tuvo; mesa → bloqueada si está ocupada o unida, lógica si tiene pedidos/reservaciones; insumo/utensilio → lógica con movimientos, recetas, compras o asignaciones; proveedor → lógica con compras; compra → física si está pendiente, lógica si recibida/cancelada; receta → física.
- **Auditoría**: acciones `eliminar_*` en `AuditAction`, registradas en el mismo lote.
- **Límite**: las reglas no pueden contar relaciones; la comprobación de historial la hace el cliente. Pruebas: `test/features/removal_test.dart`, `tools/eliminacion.rules.test.js`.
