# La Granja Azul — Plan maestro de desarrollo

> Fuente principal de planificación y seguimiento. Cada fase se ejecuta al escribir **«Siguiente fase»**: se lee este archivo, se implementa solo la primera fase pendiente, se prueba lo modificado, se actualiza este README y se espera revisión. La guía de Git y las versiones del entorno están más abajo (sin cambios). Historial de las fases ya construidas: `docs/ESTADO_PROYECTO.md`, `docs/FASE_4.md`, `docs/FASE_5.md`.

**Última actualización:** 2026-11-27 · **Rama:** `Isra` · **Fases 0 a 8 y 8B completadas en código y pruebas automatizadas (Fase 1 pendiente de revisión visual; pruebas físicas de las fases 2 a 8 pendientes y bloqueadas por falta de dispositivo, cuentas y reglas desplegadas: `docs/CHECKLIST_FISICO_FASE_2.md` a `_8.md`) → Fase 8 en revisión del propietario; después viene la Fase 8B (descuento automático de inventario), sin iniciar**

## Reglas permanentes

- **Git/despliegue:** sin commit ni push; solo las reglas de Firestore se desplegaron (2026-11-27, con autorización); ningún otro servicio, sin Blaze ni Cloud Functions (Firebase Spark), sin exponer credenciales, sin borrar ni revertir cambios existentes.
- **Pruebas:** ejecutar solo las relacionadas con lo modificado; no repetir las que ya pasaron sin cambios relevantes; suite completa solo en cambios transversales o en la Fase 10; ampliar pruebas existentes antes de crear nuevas. Al cerrar cada fase informar qué se ejecutó y por qué, qué no se ejecutó y qué validación queda pendiente. Distinguir **prueba automatizada** de **prueba física real**.
- **«Terminado»:** un módulo no lo está por tener interfaz; requiere lógica, reglas Firestore, permisos, pruebas automatizadas y la prueba física que aplique.
- **Seguridad doble:** todo permiso se aplica en Flutter (`PermissionService`) y en `firestore.rules`, y ambos deben mantenerse alineados.
- **Datos:** conservar el histórico (asistencias, auditoría, pedidos); preferir baja lógica a borrado.
- **Carta pública:** `/carta` sin login, carrito, pagos ni pedidos públicos.
- **Identidad visual (todos los módulos; PC, tablet y celular):** **modelo obligatorio: `docs/referencias/diseno.jpeg`** (encabezados azul marino con logotipo blanco, panel lateral, tarjetas blancas, azul intenso en acciones, etiquetas de estado de colores suaves); azul y blanco; interfaz clara, moderna, limpia y gastronómica; fotografías reales de platos; sin interfaz predominantemente oscura; sin gallinas ni pollos como marca.

## Diagnóstico (Fase 0, 2026-11-12)

**Base técnica:** Flutter + Riverpod + go_router; Firebase Auth + Firestore (proyecto `la-granja-azul-app`, Spark). Arquitectura modular `lib/features/<módulo>/{models,repositories,services,controllers,screens,widgets}` con repositorios inyectados (los widgets no tocan Firebase). Unas 9.900 líneas Dart; 13 archivos de prueba Flutter y 6 de reglas/herramientas Node.

**Git:** (Fase 0) rama `Isra` con 8 archivos modificados y 4 sin seguimiento. A 2026-11-18 el trabajo de las fases 1 y 2 y la eliminación de terminales siguen **sin commit** (decisión del propietario: no hacer commit ni push hasta revisar la Fase 1). Últimos commits: fase 5 (mesas/pedidos), fase 4 (carta), fase 3 (personal/asistencia QR). La numeración de `docs/FASE_*.md` es la histórica anterior y **no** coincide con las fases de este plan.

**Pruebas:** no se ejecutaron en la Fase 0. Las cifras de `docs/ESTADO_PROYECTO.md` (142 pruebas Flutter, 77 de reglas) son de la fase 3 histórica y no están reverificadas.

**Hallazgos transversales**
- **Diseño (Fase 1 rehecha según la referencia):** ver registro de fases. Logotipo = `BrandWordmark` (tipográfico, punto amarillo); sin fotos reales en el repositorio todavía.
- **Permisos:** 18 permisos por módulo/pantalla en `PermissionService` (matriz rol → permisos) y `RoleNavigation`. **No hay** granularidad por acción (lectura/creación/edición/eliminación/especial); `RolesScreen` es placeholder.
- **Asistencia y acceso operativo:** *(resuelto en la Fase 2)* la asistencia ahora condiciona el acceso operativo en Flutter y en reglas; ver Decisión técnica 2.
- **Placeholders (`ModulePlaceholder`, ya con marca):** ya no queda ninguna pantalla con `ModulePlaceholder` (verificado en la Fase 8; el widget sigue existiendo sin uso). El dashboard muestra indicadores de pedidos y mesas, sin ingresos todavía.
- **Colecciones Firestore existentes:** `usuarios, documentos, correos, movimientosPersonal, restricciones, auditoria, horarios, qrTokens, estadoAsistencia, asistencias, correcciones, categorias, carta, mesas, pedidos(+detalles)`. La regla final `{document=**}` deniega el resto.

## Estado de los 15 módulos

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

## Hoja de ruta por fases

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
| **7** | **Inventario, recetas, costos, proveedores y compras** | ✅ 2026-11-19 · **aceptada por el propietario; validada automáticamente, pendiente de pruebas físicas y Firebase real** (`docs/CHECKLIST_FISICO_FASE_7.md`) |
| **8** | **Reportes y estadísticas** sobre datos reales de las fases 2–7 | ✅ 2026-11-19 (sin desplegar ni probar físicamente) |
| **8B** | **Descuento automático de inventario al marcar «Listo» en Cocina** (fase independiente, posterior a la 8; ver «Fase 8B» abajo) | ✅ hecha en código y pruebas automatizadas; sin desplegar ni prueba física |
| **9** | **Configuración y auditoría** transversal | ⏳ |
| **10** | **Integración y validación general:** suite completa, reglas completas, `flutter analyze`, revisión de identidad visual, pruebas físicas, preparación de despliegue | ⏳ |

## Decisiones técnicas

1. **Sistema antiguo de terminales retirado (2026-11-27):** el código de la app y las reglas locales ya no lo contienen. Quedan por eliminar, **solo tras auditoría y aprobación expresa del propietario**, los datos de `terminales`, `terminalClaves`, `terminalPruebas`, las solicitudes de eliminación, los residuos de `qrTokens` antiguos y las cuentas de Authentication exclusivas de terminales (ver `docs/RETIRO_CUENTAS_TERMINAL.md`; auditoría de solo lectura con `tools/inventory_terminal_accounts.js`). Las asistencias y la auditoría de trabajadores reales no se tocan. **Simulación de purga (2026-11-27, solo lectura, único modo):** `tools/purge_terminals_dryrun.js` verifica las 3 cuentas, los documentos de `terminales`/`terminalPruebas`, 8 `qrTokens` y 21 registros de auditoría autorizados y guarda el informe en `tools/informes/`; no existe modo de eliminación y la purga real fue autorizada y **ejecutada el 2026-11-27** (38 elementos eliminados; ver `docs/RETIRO_CUENTAS_TERMINAL.md`).
2. **Asistencia y acceso (decidido por el propietario, implementado en la Fase 2):** condición adicional al permiso del rol, verificada en reglas (`onShift()`: `estadoAsistencia/{uid}.abierta == true`) y reflejada en Flutter (`Authenticated.onShift`, `RoleNavigation`, `AuthRedirect`). **Superadmin y Admin están exentos.** Mesero, Cocina y Cajero necesitan la entrada registrada para sus módulos operativos (mesas, pedidos, mesero, cocina, caja, insumos, utensilios) y **pierden el acceso al registrar la salida**, en vivo. «Mi asistencia» siempre está disponible. Límite: no hay cierre automático de jornada; quien olvida marcar la salida conserva el acceso hasta que se regularice.
3. **Fotos de platos (decidido en la Fase 3):** Firebase Storage exige Blaze, así que la foto se guarda **como bytes en Firestore** (`cartaFotos/{platoId}`: `foto`, `tipo: image/jpeg`, `actualizadoEn`), ya reducida por la app a ≤ 90 KB (tope de 100 KB en las reglas, alineado con `DishPhotoCompressor`). La lista de la carta no las carga: cada foto se pide solo al mostrar el plato (`dishPhotoProvider`). `imagenUrl` pasa a ser **opcional** (prioridad: foto → URL → marcador) y se conserva como alternativa gratuita (p. ej. Firebase Hosting o una URL externa) si el tráfico de la carta pública llegara a pesar. Se descartaron los assets empaquetados (cada foto exigiría publicar una versión nueva de la app). El propietario puede vetar esta decisión: es la única que introduce un patrón nuevo (binarios en Firestore).
4. **Sin Cloud Functions:** la lógica va en cliente + reglas + transacciones; lo que no se pueda así se resuelve con herramientas locales de administración.
5. **Convenciones:** repositorio abstracto + implementación Firestore + fake de prueba (`test/support/*_fakes.dart`); rutas nuevas en `AppRoute`; colecciones nuevas en `FirestorePaths`; dinero en centavos.
6. **Permisos por acción:** `PermissionService` guarda la matriz rol → módulo → acciones (`read/create/update/delete/special`) y de ella se derivan los permisos de pantalla (`Permission`). `tools/fixtures/permission_matrix.json` se genera desde Dart (`UPDATE_PERMISSION_MATRIX=1 flutter test test/features/permission_service_test.dart`) y `tools/permissions.rules.test.js` ejecuta cada celda contra las reglas reales. La pantalla Roles es de **solo lectura** a propósito: la matriz está en código y reglas, y editarla desde la app las desalinearía.

## Riesgos y validaciones pendientes

- **Reglas desplegadas el 2026-11-27 (18:05 UTC)** en `la-granja-azul-app` (solo `firestore:rules`), con la autorización del propietario: ya no existen `isTerminal()` ni las colecciones de terminales. Lo publicado es idéntico al `firestore.rules` local. **Revisión final (2026-11-27):** la única diferencia local↔publicado es ese bloque; Firestore real ya no tiene colecciones de terminales; suite completa de reglas en emulador, **556/556 correctas** tras corregir el aislamiento de `terminal_purge_plan.test.js` (corrida inicial: 553 + 3 fallas de esa herramienta, no de las reglas). Detalle en `docs/ESTADO_PROYECTO.md`.
- Sin pruebas físicas (Android con QR, Firebase real) para las fases históricas 3–5 ni para la Fase 2 (`docs/CHECKLIST_FISICO_FASE_2.md`).
- Trabajo de las fases 1 y 2 y del retiro de terminales sin commit en la rama `Isra`.
- Matriz de permisos duplicada (Dart y reglas): mitigado con `permissions.rules.test.js`, que cubre las celdas con colección propia. Las celdas de Dashboard, Roles y Reportes (que leen con las reglas de cada módulo; ver `reportes.rules.test.js`) solo se aplican en Flutter hasta que tengan colecciones (el test falla si aparece una celda nueva sin clasificar).
- Jornada sin cierre automático (ver Decisión 2) y sin rate limiting ni App Check (límites de Spark).
- **Pruebas físicas (intento del 2026-11-19): 0 de 54 pasos ejecutados** (fase 2: 22, fase 3: 13, fase 4: 19; todos *bloqueados*). Motivo: sin dispositivo Android ni emulador, sin cuentas de prueba ni clave de servicio, y reglas sin desplegar (no autorizado). Solo se comprobaron las compilaciones: `flutter build web --release` y `flutter build apk --debug` aprobadas. Qué se necesita para desbloquear cada fase: al final de `docs/CHECKLIST_FISICO_FASE_2.md`, `_3.md` y `_4.md`.
- **Inventario (Fase 7), auditoría de seguridad del 2026-11-19: hallazgos corregidos el mismo día en reglas, modelos, repositorio y pruebas (ver «Corrección de seguridad de la Fase 7» en el registro de la Fase 7); verificación en Firebase real pendiente.** Los hallazgos eran: reescribir el stock con un movimiento histórico; usar la recepción de una compra para sumar/restar stock de cualquier insumo y fijar costos; recibir sin movimientos; compras con líneas basura; costo cambiado en entradas manuales; `proveedorNombre` falso; recepción por quien creó la compra. **Límites que siguen abiertos:** (a) el **máximo de 8 líneas por compra es provisional**: el emulador no aplica el límite de accesos a documentos de producción (10 por operación y 20 por lote/transacción), y una recepción de 8 líneas toca unos 20 documentos distintos (perfil, asistencia, compra, 8 movimientos y 8 insumos; estimación, no medida), justo en el tope de 20 por lote; hay que **probarla en Firebase real** y, si falla, bajar el máximo (`InventoryValidation.maxLines` y las reglas `validPurchase`/`purchaseFullyMoved`); (b) por el límite de **1000 expresiones por evaluación** de las reglas, al **crear** una compra no se consulta cada insumo: el insumo (existente, activo, mismo nombre en el movimiento) se exige **al recibir**, así que una compra con insumo inexistente puede crearse pero no recibirse (solo cancelarse); el `nombre` de la línea es informativo y no se contrasta; (c) una línea con cantidad > 10⁹ o costo > S/ 100 000 puede crearse pero no recibirse; (d) quien tenga Admin/Superadmin sigue pudiendo recibir su propia compra y cambiar costos de insumos a mano (por diseño).
- Inventario (Fases 7 y 8B): sin pruebas físicas ni Firebase real; el descuento automático (8B) **bloquea «Listo» si falta stock** (Admin y Superadmin pueden forzarlo con motivo; ver «Excepción de Admin»), y el máximo de 8 insumos distintos por pedido es provisional (ver Fase 8B).
- Cocina: la pantalla escucha todos los pedidos y filtra en la app (como el resto de las pantallas de pedidos); con mucho historial conviene una consulta por estado. No hay aviso sonoro ni impresión de tickets. Decisión a confirmar por el propietario: **Admin y Superadmin también operan la cocina** (módulo `kitchen` con ver y editar; antes solo Cocina), para poder destrabar un ticket; Cocina no entrega y el mesero no mueve la cocina.
- Reservaciones: las reglas no pueden consultar otras reservas, así que el cruce de horarios de una misma mesa (2 h por reserva) solo lo avisa la app; dos altas simultáneas podrían coincidir. Alternativa si hiciera falta: documento «candado» por mesa y bloque horario.
- Cancelaciones de pedido y de reserva guardan motivo y autor en el propio documento, no en `auditoria` (esa colección solo la escribe el Admin y solo la lee el Superadmin; ver Fase 9).
- Fotos en Firestore: cada visita a la carta descarga ~40–90 KB por plato mostrado; revisar el uso de Firestore (cuotas Spark) tras publicar (checklist de la Fase 3, paso 13). Una foto cambiada no se actualiza en una carta ya abierta hasta recargar.
- Cada comprobación de acceso operativo añade una lectura de `estadoAsistencia` por petición en las reglas (dentro del límite de 10/20 accesos por petición).

## Fase 8B — Descuento automático de inventario (hecha el 2026-11-19)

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
- Hay que **desplegar las reglas** (con autorización) y probar en Firebase real (checklist `docs/CHECKLIST_FISICO_FASE_8B.md`).

**Pendientes explícitos de la Fase 8B (la Fase queda aceptada solo a nivel de pruebas automáticas):**
1. **Validar la transacción desde la aplicación contra Firebase real.** `FirestoreOrderRepository.advanceKitchen` / `_deductInventory` (lecturas con `tx.get`, marcador, movimientos, stock, excepción y estado en una sola transacción) **no tiene prueba automática**: las pruebas cubren el planificador (`ConsumptionPlanner`), el servicio, el diálogo y las reglas por separado, pero nunca la app real contra Firestore real. Hay que ejecutar los pasos 1 a 19 del checklist con las reglas desplegadas (requiere autorización del propietario): descuento normal, concurrencia de dos cocineros, falta de stock, forzado con motivo y que los permisos de cada rol se comporten como en el emulador.
2. **Probar el límite de 8 insumos y de accesos por lote en Firebase real.** El emulador **no aplica** el tope de producción (10 accesos por operación, 20 por lote/transacción); un pedido de 8 insumos toca unos 20 documentos (un forzado con excepción, también ~20: 19 sin la asistencia de Admin + la excepción). Es una estimación, no una medida. Hay que probar en Firebase real un pedido de 8 insumos (normal y forzado) y uno de 9 (debe rechazarlo la app). Si falla con `permission-denied`, bajar `ConsumptionPlanner.maxSupplies` y las reglas (`consumptionDone`, `validShortages`, tope de `insumos` del marcador) y repetir; el mismo criterio vale para las líneas de compra de la Fase 7.
3. **Limitación de las reglas: no pueden verificar que cantidades y faltantes coincidan con la receta.** Recorrer recetas e insumos de cada plato excede el límite de accesos y de 1000 expresiones por evaluación, así que las reglas solo validan coherencia: stock = anterior + delta, nunca negativo, consumo solo resta, vínculo con el pedido, un descuento por pedido, y en la excepción `necesario = descontado + faltante`, motivo ≥ 10 caracteres, usuario y hora. Quien tenga rol Cocina/Admin con un cliente alterado podría descontar más o menos que la receta (dentro del stock), y un Admin podría registrar faltantes distintos de los reales o forzar sin marcar `forzado`. El descuento y la excepción son **auditoría con trazabilidad**, no un control preventivo; el cálculo correcto depende de la app. La contrapartida es revisar periódicamente los movimientos `consumo` y `excepcionesInventario`.

## Windows (escritorio) y Firebase — diagnóstico del 2026-11-27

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

## Consulta de identidad (DNI y carné de extranjería) y corrección de documentos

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

### Preparación para producción (2026-11-27)

Guía completa paso a paso (Cloudflare, Wrangler, token de Factiliza, URL,
compilación, tabla de errores, costos y pruebas reales pendientes):
[`tools/identity-proxy/README.md`](tools/identity-proxy/README.md).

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

## Configuración personal (tema, idioma, país y moneda) — 2026-11-28

Disponible para **toda cuenta autenticada** (cualquier rol, con o sin jornada abierta) en
`/app/configuracion` («Configuración» en el menú). Solo toca las preferencias de quien la
usa; no hay ninguna opción administrativa ni de datos del restaurante.

### Funcionalidades implementadas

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

### Decisiones a tener en cuenta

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

### Dependencias incorporadas

| Paquete | Uso | Costo |
|---------|-----|-------|
| `flutter_localizations` (SDK de Flutter) | Textos de Material/Cupertino y delegados de idioma | Gratuito |
| `intl` ^0.20.3 | Formato de fechas por idioma | Gratuito |

`http` y `shared_preferences` ya estaban en el proyecto. No se añadió ninguna dependencia
comercial, clave privada ni SDK de pago.

### Servicios externos y condiciones gratuitas

| Servicio | Uso | Verificación |
|----------|-----|--------------|
| Frankfurter API (`api.frankfurter.dev`, v2) | Tipos de cambio informativos | Su sitio (frankfurter.dev) la describe como API gratuita y de código abierto que no necesita API key. Se comprobó con `curl` (2026-11-28) que `/v2/rates?base=PEN&quotes=USD,EUR` responde 200 sin clave, cuenta ni tarjeta. No se encontró un límite de peticiones publicado; las respuestas llevan `cache-control` de ~11 h y la app consulta como máximo cada 6 h (más el botón «Actualizar»). No se leyeron la licencia ni los términos completos. |

Firebase se mantiene en el plan **Spark**: no se activó Blaze, no hay Cloud Functions ni
servicios con cargo por consumo, y no hay claves privadas en el código de Flutter. Si Frankfurter
dejara de ser gratuito o cambiara sus condiciones, las tasas son solo informativas: la app sigue
funcionando y mostraría el último dato guardado.

### Configuración necesaria

1. `flutter pub get` y, si se cambian los `.arb`, `flutter gen-l10n` (regenera `lib/l10n/generated/`).
2. **Desplegar `firestore.rules`** (no se desplegó). Hasta entonces las preferencias se aplican
   y guardan en el dispositivo, pero no se sincronizan y la pantalla avisa «no se pudieron
   sincronizar».
3. No hay claves ni variables de entorno nuevas.

### Pruebas ejecutadas (2026-11-28) y resultados reales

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

### Limitaciones pendientes

- **Traducción incompleta.** El idioma se aplica hoy al marco de la app (menú, nombres de
  módulos, roles, barra superior, cerrar sesión), inicio de sesión, recuperación de contraseña,
  verificación de correo, acceso denegado y la propia Configuración, además de los textos del
  sistema de Flutter (calendarios, relojes, diálogos). **El resto de las pantallas y diálogos
  (Dashboard, Mesero, Cocina, Caja, Insumos, Compras, Utensilios, Usuarios, Roles, Mesas, Carta,
  Pedidos, Reservaciones, Reportes, Asistencia, Restricciones, Auditoría, formularios de
  personal), los validadores de formularios, los mensajes de error de los servicios y las
  fechas de `LimaTime` siguen en español.** Son varios cientos de textos fijos en el código; el
  camino es añadir la clave a ambos `.arb` y usar `context.l10n.clave`.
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

## Validación GPS de asistencia y Mapa de asistencia — 2026-11-28

### Qué hace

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

### Arquitectura

| Pieza | Archivo |
|---|---|
| Modelos (config, ubicación, estados, conservación) | `lib/features/attendance/models/location_models.dart` |
| Distancia y evaluación (puro, probado) | `lib/features/attendance/services/geo.dart` |
| GPS (interfaz + `geolocator`) | `lib/features/attendance/services/device_locator.dart` |
| Flujo del escaneo | `services/attendance_services.dart`, `screens/qr_scan_screen.dart` |
| Puntos y filtros del mapa (puro) | `services/map_points.dart` |
| Pantalla del mapa | `screens/attendance_map_screen.dart` |
| Reglas y pruebas | `firestore.rules`, `tools/ubicacion.rules.test.js` |

### Confianza sin Cloud Functions

La distancia usa la aproximación equirectangular (difiere de Haversine < 0,5 % a esta escala).
Las reglas de Firestore **recalculan** la distancia y el estado con la misma fórmula (el coseno
de la latitud se guarda junto a la configuración y las reglas lo verifican con una serie de
Taylor) y rechazan el lote si lo declarado no coincide, si el radio no es el oficial o si falta
la ubicación cuando el restaurante la tiene configurada. Así un cliente modificado no puede
declararse «dentro» estando fuera. **Límite honesto:** el servidor no puede saber si el GPS del
teléfono está falsificado; se detecta la marca de ubicación simulada de Android, pero un
dispositivo con root puede ocultarla. Por eso los estados «fuera» y «precisión insuficiente»
quedan visibles para revisión del Admin y no bloquean el trabajo.

### Privacidad y conservación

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

### Dependencias y servicios gratuitos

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

### Configuración y permisos

- Android: `ACCESS_FINE_LOCATION` y `ACCESS_COARSE_LOCATION` en `AndroidManifest.xml`.
- **iOS no está configurado en este proyecto**; si se añade, hace falta
  `NSLocationWhenInUseUsageDescription` en `Info.plist`.
- Un Admin debe fijar la latitud/longitud del restaurante antes de que se valide la asistencia.
- **Desplegar `firestore.rules`** (no se desplegó nada en esta tarea): sin las reglas nuevas
  Firestore rechazaría el campo `ubicacionEntrada`.

### Pruebas (2026-11-28)

- Automáticas: ver el informe de resultados reales al final de esta tarea; archivos
  `test/features/attendance_location_test.dart` (distancia, estados, configuración, flujo de
  escaneo con GPS simulado, puntos/filtros, acceso, pantalla del mapa) y
  `tools/ubicacion.rules.test.js` (emulador: configuración, ubicación recalculada, falsificación,
  privacidad, depuración).
- **No se probaron (requieren comprobación física):** GPS real, diálogos de permisos de Android,
  ubicación aproximada real, carga de tiles OSM en un dispositivo, comportamiento sin
  conexión, ubicación simulada real y rendimiento del mapa en celular.

### Pendientes

- Comprobación física en dispositivo (arriba) y configuración de la ubicación real del restaurante.
- Definir el plazo de conservación y quién depura.
- Foto del trabajador en la tarjeta (no existe en el modelo de personal).
- Sin actualizar `docs/MANUAL_DE_USUARIO.md`; textos del mapa en español (sin ARB, salvo el nombre del menú).

## Registro de insumos por código de barras — 2026-11-28

### Qué hace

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

### Servicios gratuitos y sus condiciones (verificadas el 2026-11-28)

| Servicio | Uso | Límites y condiciones |
|---|---|---|
| **Open Food Facts** (`world.openfoodfacts.org/api/v3/product/{código}`) | Primera consulta | Sin clave. **15 lecturas por minuto por IP** (la app se limita a 10/min). Exige un **User-Agent propio** `Nombre/versión (contacto)`: la app envía `GranjaAzul/1.0 (pe.rgkingenieros.granja_azul)`; **conviene cambiar `lookupUserAgent` por un correo de contacto del negocio**. Datos bajo ODbL; **imágenes CC BY-SA** (la pantalla indica la procedencia; si las imágenes se redistribuyen hay que atribuir y compartir igual). Sin garantía de exactitud ni disponibilidad. |
| **UPCitemdb** (`api.upcitemdb.com/prod/trial/lookup`) | Respaldo | Plan FREE sin registro: **100 consultas combinadas por día** y por IP, con tope de ráfaga; la app se limita a 90/día y 1 cada 10 s, y respeta 429 / `EXCEED_LIMIT`. Servicio «tal cual», sin garantías. Los contadores locales viven en memoria (se reinician al cerrar la app): el límite real lo aplica el servidor. |

Si se alcanza un límite, **no se intenta evadir**: se avisa y se continúa en manual. Sin tarjeta, sin
claves, sin Blaze ni Cloud Functions. El resto de la identidad visual y los permisos (quien
gestiona insumos: Cocina, Admin, Superadmin) no cambian.

### Dependencias

Sin dependencias nuevas: `mobile_scanner`, `image_picker`, `image` y `http` ya estaban en el
proyecto.

### Archivos

`lib/features/inventory/barcode/` (`barcode_code.dart`, `product_lookup.dart`, `product_image.dart`,
`barcode_scan_page.dart`), `widgets/supply_dialog.dart`, proveedores en
`inventory_providers.dart`, repositorio de inventario (alta con código/foto, foto del insumo),
`firestore.rules` (`codigosBarras`, `insumoFotos`, campos opcionales del insumo),
`test/features/supply_barcode_test.dart`, `test/features/barcode_scan_page_test.dart`,
`tools/barcode.rules.test.js`.

### Pruebas y pendientes

Ver el informe de resultados reales de esta tarea. **No probado (requiere dispositivo y red
reales):** lectura con la cámara real, respuestas reales de las dos APIs (las pruebas usan
respuestas simuladas con la forma documentada), carga de imágenes reales, comportamiento del
límite diario de UPCitemdb, la cámara/galería del sistema. **Pendiente:** correo de contacto en el
User-Agent; desplegar `firestore.rules` (no se desplegó nada); los insumos creados antes no tienen
código (no se migran).

## Mesas ocupadas sin pedido real — corrección del 2026-11-28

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

### Revisión final de la corrección (2026-11-28)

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

## Mesas y pedidos: correcciones, pedidos sin mesa, colaboración y unión de mesas — 2026-11-28

Continúa la corrección de «mesas ocupadas sin pedido real» (secciones anteriores). Todo está **solo en el código local**: no se desplegó nada, no se tocaron datos reales y no hay commit.

### 1. Correcciones pendientes
| Tema | Qué se hizo |
|---|---|
| Mesa desactivada | Un pedido vacío se cancela aunque la mesa esté desactivada. La mesa activa solo se exige al **agregar el primer plato** (`orderTableLinks`, reglas; `_item`, app). Una mesa desactivada tampoco puede ocuparse. |
| Reservaciones | La regla de «sentar» exige `!exists(pedidos/{id})` (el pedido debe **crearse en el mismo lote**) y que `meseroId` sea quien opera. Ya no se puede enlazar un pedido existente, propio ni ajeno. |
| Pedidos vacíos duplicados | `openOrder` reutiliza el pedido vacío abierto **del mismo mesero** en esa mesa (consulta con `mesaId + meseroId + estado`), nunca el de otro. El mosaico de una mesa libre con pedido vacío propio muestra «Ver pedido» en vez de «Abrir pedido». |
| Cancelar entregados | Al cancelar un pedido registrado ya **entregado** aparece una confirmación especial («se perderá el registro de la venta» y «el stock no se repondrá automáticamente»), antes del motivo obligatorio. Sigue siendo solo Admin/Superadmin. |

### 2. Pedidos sin mesa y «Para llevar»
- Nuevo campo `tipo` en `pedidos`: `mesa` (por defecto, también para los antiguos), `sinMesa`, `paraLlevar`. Los dos últimos guardan `mesaId: ''`.
- **Quién**: Mesero, Cajero, Admin y Superadmin (Cocina no). El Cajero **nunca** abre pedidos de mesa. En la matriz de permisos es la acción `orders.especial` (así el Cajero no entra al panel del Mesero); fixture `tools/fixtures/permission_matrix.json` regenerado.
- **Pantalla Pedidos**: botones «Pedido sin mesa» y «Para llevar» (reutilizan el pedido vacío propio del mismo tipo). Listados, detalle, cocina, caja, ventas y tablero muestran «Para llevar» / «Pedido sin mesa» en lugar de «Mesa N» (`RestaurantOrder.placeLabel`; los pagos sin mesa figuran «Sin mesa»).
- **Flujo**: se llena, se **registra** (pasa a Cocina como cualquier pedido, y consume inventario al llegar a «Listo»), lo **entrega** quien lo creó (también el Cajero) o Admin, y **Caja lo cobra** sin exigir mesa (`pagos.mesaId == ''`).
- **No tocan mesas**: ni abrir, ni agregar platos, ni cancelar, ni cobrar leen o escriben una mesa; las reglas lo garantizan (una mesa solo se ocupa con un pedido cuyo `mesaId` es esa mesa).

### 3. Colaboración entre meseros
- Cada mesa ocupada muestra **«Colaborar»** a los demás meseros (también se muestra el mesero y el estado del pedido). Se suma al mapa `colaboradores {uid: nombre}` del pedido, con su **registro de auditoría** (`colaborar_pedido`) en el mismo lote. El **responsable (`meseroId`) nunca cambia**; el historial de colaboradores solo crece.
- El colaborador puede **agregar platos** y **editar o retirar solo los suyos**; no puede registrar, cancelar ni retirar platos ajenos. El responsable y el Admin gestionan todo.
- Cada plato guarda `agregadoPor`, `agregadoPorNombre` y `agregadoEn` (hora del servidor); el detalle muestra «Agregado por … · hora» y «Colaboran: …». Las reglas obligan a que el autor sea quien escribe.
- Solo en pedidos de mesa **abiertos**; con el pedido registrado ya no se agregan productos (si alguien toca «Colaborar» se le explica).
- Concurrencia: cada alta de plato es una transacción sobre el pedido (`revision + 1`, plato único por id); dos meseros que agregan a la vez no pisan datos, y reclamar la mesa sigue siendo exclusivo (solo un pedido ocupa la mesa).
- Lectura (ajustada en la revisión final, ver sección 8): un mesero **solo lee** los pedidos que son suyos o en los que ya colabora. Conocer el id de un pedido no da acceso; «Colaborar» es una **escritura** que las reglas validan, no una lectura.

### 4. Unir y separar mesas
- Botón **«Unir mesas»**: se eligen de 2 a 4 mesas **libres, activas y sin grupo**; la de menor número es la principal. Cada mesa del grupo se ve en azul con «Grupo: 1 + 2 + 3» / «Unida a la mesa 1».
- **Un solo pedido y una sola cuenta**: el pedido vive en la mesa principal (`mesaId`), se abre y se atiende desde cualquiera de las mesas del grupo («Abrir pedido del grupo»), se cobra una sola vez y las mesas unidas figuran ocupadas mientras lo esté la principal (también en el tablero). El detalle muestra «Mesas unidas: 1 + 2 + 3».
- **Pedidos independientes activos**: no se unen automáticamente; la operación se **impide** hasta cobrarlos o cancelarlos (así no se pierde ningún producto ni registro). Se explica qué mesa lo impide.
- **Separar**: «Separar mesas», solo con el grupo libre; no toca pedidos ni historial. Las mesas unidas no se pueden desactivar ni abrir pedido propio.
- Al cobrar o cancelar el pedido las mesas quedan libres **y el grupo se separa en la misma operación** (ver sección 8). «Separar mesas» queda para deshacer un grupo que nunca llegó a usarse.
- Modelo: la principal guarda `grupo: [ids]`, cada unida `unidaA: principal`. La unión y la separación se escriben en **un lote** con su auditoría (`unir_mesas` / `separar_mesas`).

### 5. Seguridad y auditoría
- `firestore.rules`: nuevas `canTakeAny`, `canPeekOrder`, `canManageOrder`, `canEditOrder` (con colaboradores), `auditEntry` (la auditoría debe crearse en el mismo lote, por quien actúa y sobre el objetivo), `validOrderJoin`, `validGroup*`, `orderTableLinks`; ajustes en `validOrderShape`, cobro, cancelación, ítems y reservaciones. `auditoria` ahora admite crear a Mesero solo `colaborar_pedido`, `unir_mesas` y `separar_mesas`.
- La app valida los mismos permisos (`OrderPolicy.canManage / canEdit / canEditItem / canCollaborate / canOpenTakeaway`, `KitchenPolicy.canDeliver`) y las reglas lo hacen cumplir de forma definitiva.
- **Límite de 1000 expresiones por regla**: se reordenaron las condiciones (estructura barata primero, comprobación de rol al final) para que las ramas que no aplican no gasten el presupuesto. El margen es **estrecho**: cualquier condición nueva en `pedidos` debe probarse con la suite de reglas (el emulador avisa con «maximum of 1000 expressions»).
- Inventario, ventas y reservaciones: sin cambios de comportamiento; los pedidos sin mesa descuentan stock al pasar a «Listo» como cualquier otro, y cancelar sigue sin reponerlo.

### 6. Pruebas (resultados reales)
- **Reglas con el emulador, suite completa** (`node --test --test-concurrency=1`): **668 / 668** pasan. Nuevas en `tools/mesas_ampliado.rules.test.js` (22: mesa desactivada, pedidos sin mesa/para llevar con todos los roles, no tocan mesas, entrega y cobro sin mesa, colaboración con sus negativas, autoría de platos, unión/separación, cobro del grupo), más ajustes en `orders`, `reservations` y `permissions` (nueva celda `orders.special` por rol, con y sin jornada).
- **`flutter test`**: **534 / 534** pasan. Nuevas en `test/features/mesas_pedidos_ampliado_test.dart` (27: modelos, permisos por rol, servicios, «Colaborar», pedido vacío propio vs. ajeno, grupos, «Unir mesas», pedidos sin mesa por rol, confirmación de cancelar entregados).
- `flutter analyze`: sin errores; quedan avisos previos ajenos a este cambio (imports sin usar en `cashier`, llaves en `if` de otros módulos).
- Dos pruebas de widgets ajenas (`login_flow`, `reports`) fallaron una vez de forma intermitente en una corrida completa y pasaron al repetirlas solas y en la corrida siguiente.
- **No probado contra Firebase real**: las transacciones de Dart (`_item`, `collaborate`, `joinTables`, `separateTables`, `openTakeaway`) no tienen prueba automática propia; su contraparte exacta está cubierta por las pruebas de reglas y su lógica de decisión por pruebas con fakes.

### 7. Pendientes antes de usarlo
1. **Desplegar `firestore.rules`** (sin ello la app nueva no puede ocupar mesas, colaborar, unir ni cobrar pedidos sin mesa). Se despliega solo, sin índices nuevos (las consultas de reutilización usan igualdades).
2. Pedidos antiguos: siguen funcionando (sin `tipo` = mesa); los vacíos que dejaron la mesa ocupada se cancelan desde la app.
3. Hacer las pruebas manuales de la sección 8.4 (dos usuarios y Firebase real).

### 8. Ajustes finales — separación automática y colaboración segura (2026-11-28)

#### 8.1 Separación automática al cobrar o cancelar
- **Cobrar** (`FirestoreCashRepository.charge`) o **cancelar** (`_close`, pedido abierto o registrado por Admin) el pedido de un grupo ahora, **en la misma transacción**: libera la mesa principal, borra `grupo`, suelta cada mesa unida (`unidaA: null`) y escribe la auditoría `separar_mesas` (`campos: ['automática: cobro' | 'automática: cancelación', …mesas]`, con quién lo hizo). Nada queda bloqueado y los pedidos, pagos y el historial no se tocan. Ayudante común: `lib/features/tables/repositories/group_dissolution.dart`.
- Solo se sueltan las mesas que **siguen unidas a esa principal**; si el dato estuviera inconsistente no se rompe el cobro.
- Si el pedido solo se **vacía** (se retira el último plato) o se cancela un pedido vacío que nunca ocupó la mesa, el grupo **no** se deshace: la mesa tampoco queda bloqueada y se separa con «Separar mesas».
- **Reglas**: `releaseShape` acepta liberar solo `pedidoActivo` (como antes) **o** liberar + disolver el grupo (`groupDissolved`: `grupo` vacío, auditoría `separar_mesas` del mismo lote, y cada mesa del grupo suelta en el mismo lote). Una mesa unida solo se suelta si su principal queda libre y sin ella en `grupo` (`validGroupMemberSeparation` ahora mira el estado **después** del lote, así vale también al cobrar). El **Cajero** puede soltar mesas unidas únicamente dentro de ese cobro, y crear solo la auditoría `separar_mesas`; por su cuenta no separa nada.

#### 8.2 Colaboración sin leer pedidos ajenos
- Se **quitó** la lectura `get` por id de pedidos abiertos para cualquier mesero (`canPeekOrder`), tanto en `pedidos` como en `detalles`. Ahora leen: responsable, colaboradores, Admin/Superadmin, Cocina y Cajero (según jornada), igual que el listado.
- **«Colaborar» es una escritura** (`FirestoreOrderRepository.collaborate`, lote con la auditoría) que **no lee el pedido**. `validOrderJoin` exige: pedido de mesa **abierto**, quien lo pide no es el responsable ni colaborador, mesero con jornada, su nombre real, la auditoría `colaborar_pedido` del mismo lote y, nuevo, que ese pedido **sea el que ocupa su mesa** (`mesas/{mesaId}.pedidoActivo == id`). Un pedido vacío, sin mesa, registrado o cancelado no admite colaborar aunque se conozca su id. Ya no se pide `revision` (el cliente no lee el pedido); las altas de plato siguen siendo transacciones, que se reintentan si el pedido cambia.
- En la app, el mosaico de una mesa ocupada por otro mesero muestra «Pedido de otro mesero» (no puede leerlo) y «Colaborar»; tras colaborar se refresca la escucha (que había fallado por permisos) y se abre el pedido. Si las reglas rechazan, se explica: «ya fue registrado, ya no está activo o ya colaboras en él».

#### 8.3 Reglas y límite de expresiones (evaluación final)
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

#### 8.4 Pruebas: qué está automatizado y qué requiere Firebase y dispositivos reales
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

### 9. Resultados de la revisión final (reales)
- **Reglas con el emulador** (suites relacionadas: `mesas_ampliado`, `orders`, `caja`, `reservations`, `permissions`, `rules`), **tras el ajuste de orden de condiciones de la revisión final**: **379 / 379**. Pruebas nuevas o cambiadas: cancelar un pedido de grupo (con auditoría, o a medias: sin auditoría / solo la principal / solo las unidas → rechazado); cancelar sin deshacer el grupo sigue válido; Admin cancela un registrado de grupo; cobro por el Cajero de un grupo de **4 mesas** (a medias, incluso soltando solo una, → rechazado; completo → libera todo); un Cajero no separa por su cuenta; conocer el id no da lectura ni permite colaborar en vacíos o sin mesa.
- **Medición de margen del límite de expresiones**: ver 8.3. Con relleno de 50 sobre cada `allow`: mesas/pedidos/caja/reservaciones 104/104 y permisos+reglas generales 275/275; con 75, solo falla la cancelación de un grupo de 4 mesas.
- **Flutter** (solo `mesas_pedidos_ampliado`, `orders`, `cashier`; sin cambios posteriores en lo que cubren): **56 / 56**, incluida la nueva «pedido ajeno ilegible: Colaborar lo pide y lo abre». `flutter analyze`: sin errores (solo los avisos previos).
- **No se repitieron** las suites completas (668 reglas / 534 Flutter) porque el cambio no toca permisos, asistencia, inventario ni reportes; quedan de la corrida anterior como referencia, no revalidadas con estos ajustes.
- **Sin prueba automática**: las transacciones de Dart (`charge`, `_close`, `GroupDissolution`, `collaborate`) no tienen prueba propia porque el proyecto no usa un Firestore simulado; su contraparte exacta está cubierta por las reglas y su ejecución real queda en las pruebas manuales 8.4.
- **Despliegue**: sigue pendiente desplegar `firestore.rules` (sin ello la app nueva no funciona). No se desplegó nada, no hay commit ni push.

### 10. Revisión técnica de transacciones de Dart (final)
Revisadas, sin datos reales:
- `charge` (cobro) y `_close` (cancelar): todas las lecturas (pedido, mesa, mesas del grupo, perfil) ocurren **antes** de cualquier escritura; las escrituras (pago/pedido/mesa principal/mesas unidas/auditoría) van en la **misma transacción**, así un fallo o reintento no deja un grupo a medias. El id de la auditoría se genera dentro del intento: si Firestore reintenta, solo se confirma el último. `GroupDissolution` suelta solo las mesas que siguen unidas a esa principal.
- `joinTables` / `separateTables`: lecturas primero, luego auditoría y escrituras; validan estado vigente dentro de la transacción (otro usuario que ocupe una mesa a la vez provoca un reintento o error claro).
- `collaborate`: lote de dos escrituras (auditoría + pedido). **Cambio**: si el commit ya se había aplicado y se repite (red caída), la regla lo rechaza por «ya colabora»; ahora se comprueba si ya puede leer el pedido y, en ese caso, se trata como éxito en vez de mostrar un error.
- Riesgo conocido: si los datos de un grupo quedaran inconsistentes (una mesa listada en `grupo` pero unida a otra principal), las reglas rechazarían el cobro; las propias reglas impiden crear esa situación, pero conviene vigilarlo en las pruebas manuales.
- No hay prueba automática de estas transacciones (el proyecto no usa un Firestore simulado); se comprueban con 8.4.

### 11. Estado final antes de desplegar
- Verificado: reglas (379/379 en suites relacionadas, margen medido), Flutter relacionado (56/56), `flutter analyze` sin errores.
- **No desplegado.** Pendiente de tu autorización: desplegar `firestore.rules` (solo reglas; sin índices nuevos) y ejecutar 8.4.
- No se modificaron datos de Firestore, cuentas de Authentication, Hosting ni Storage; no hubo migraciones, commit, push, merge ni rebase.

### 12. Compatibilidad del Pull Request #2 con las reglas desplegadas (2026-11-28)
- **Estado Git/PR:** `origin/main` = `339c2e9`; `Isra` = `8488605` (1 commit adelante, sin divergencia). PR #2 abierto, `mergeable: clean`, sin conflictos (`git merge-tree` también). Los cambios de esta sección están **solo en el árbol local, sin commit**.
- **Reglas publicadas = `firestore.rules` local**: se descargó el ruleset publicado (liberado 2026-11-28 17:06 UTC) y su contenido es idéntico al archivo (solo lectura).
- **Qué falla con el `main` actual** (evidencia: las pruebas de reglas de `main` ejecutadas contra las reglas nuevas en el emulador): 35 de 556 fallan; 2 son artefactos de la prueba (leen `lib/`, ausente en la copia) y ~33 son reales. Causas, todas **endurecimientos intencionales**: (1) agregar un plato sin `agregadoPor/agregadoPorNombre/agregadoEn`; (2) abrir un pedido ocupando la mesa al crearlo (ahora se ocupa con el primer plato); (3) sentar una reservación enlazando un pedido existente; (4) la celda `orders.create` de la matriz antigua. No se corrige en las reglas: hacer opcional la autoría o permitir el enlace de pedidos existentes **debilitaría** la seguridad (identidad de quien agrega, atomicidad de reservaciones).
- **Conclusión:** la incompatibilidad solo existe mientras `main` conserve la app antigua. **La versión que llega a `main` al fusionar `Isra` es compatible**; no se requiere ningún cambio en las reglas.
- **Revisión Dart ↔ reglas** (lectura de cada escritura de la app frente a `firestore.rules`): crear pedidos (mesa, sin mesa, desde reservación), agregar/editar/retirar platos (con autoría), registrar, cancelar y cobrar con separación del grupo, colaborar, unir y separar mesas y sus auditorías usan exactamente las claves y condiciones que exigen las reglas. Nuevo: prueba de reglas con **las consultas exactas** de la app (reutilizar pedido vacío de mesa y para llevar, mesero y cajero; un mesero no consulta por mesa ni por otro responsable ni siquiera siendo colaborador).
- **Corrección hallada:** sentar una reservación en una **mesa unida** fallaba con un error genérico de permisos (las reglas no permiten abrir pedido en una mesa unida). Ahora `seatWithOrder` lo detecta y explica que debe sentarse desde la mesa principal; la reservación sigue confirmada.
- **Aviso para el equipo:** hasta fusionar el PR, quien use la app de `main` no podrá agregar platos, abrir pedidos que ocupen mesa ni sentar reservaciones. No se desplegó nada nuevo en esta revisión.

## Registro de fases

| Fase | Completado | Pendiente | Pruebas |
|------|-----------|-----------|---------|
| 0 | Auditoría y este plan; sin cambios de código | — | No aplican (sin cambios de código) |
| 1 | **Rehecha (2026-11-12) siguiendo `docs/referencias/diseno.jpeg`.** *Sistema:* paleta de la referencia (`AppColors`: azul marino de encabezados, azul intenso `#1C5FD4` en acciones, fondo `#F3F6FB`, etiquetas de estado verde/amarillo/rojo suaves); tema único claro (`AppTheme.light`, sin tema oscuro); AppBar azul marino, pestañas con subrayado azul, tablas, campos y botones restilizados. *Marca:* logotipo tipográfico «LA GRANJA AZUL / RESTAURANTE» en blanco con punto amarillo (`BrandWordmark`) sobre degradado azul marino (`BrandBackdrop`, con el plato `assets/images/plato.png` (recorte de `docs/referencias/plato.png`) grande, saliendo por el borde derecho y difuminado hacia el azul marino, con animación (entrada, flotación suave y resplandor azul; respeta «reducir animaciones»; `core/widgets/motion.dart`: `Interactive` = crece al pasar el cursor y se hunde al presionar, usado en el botón «Ingresar», filtros y platos; `Reveal` = aparición escalonada de la tarjeta de acceso y los platos). Las animaciones aún no se aplican a mesas, pedidos ni indicadores); se retiró el plato dibujado de la primera versión. *Componentes (`core/widgets`):* `StatusPill`, `StatCard`, `PanelCard`, `FilterPill`, `PageBody`, `SectionHeader`, `StateMessage`. *Navegación (`StaffShell`):* panel lateral azul marino con logotipo, ítem activo en azul intenso y usuario al pie (escritorio ≥ 840 dp, extendido; tablet 600–839, solo iconos), barra superior blanca con título/usuario/salir; celular = encabezado azul marino con cajón. *Pantallas rehechas:* acceso y recuperación/verificación (`CenteredCard`: encabezado azul + tarjeta que lo solapa, «Iniciar sesión», botón «Ingresar»), dashboard (indicadores reales de pedidos y mesas + tabla «Últimos pedidos»), carta pública (encabezado «Nuestra Carta», filtros por categoría, platos con foto, precio azul y etiqueta de disponibilidad), mesas (mosaicos verde/rojo/gris), pedidos (tarjetas con etiqueta de estado), administración de carta (miniatura de foto), marcadores de módulos. Resto de pantallas (usuarios, personal, restricciones, asistencia, terminales, auditoría) heredan el tema pero **conservan su disposición anterior**. Sin cambios de lógica, rutas ni permisos. | **No hecho:** (a) fotografías reales de cada plato — solo está la foto del plato de marca en los encabezados; los platos de la carta muestran un marcador azul si su `imagenUrl` está vacía o no carga (decisión de fotos en Fase 3); (b) indicadores de ingresos/reservas, gráfico de ventas, pestañas Comedor/Terraza y estado «Reservada» de la referencia: dependen de datos que aún no existen (Caja, Reservaciones, zonas de mesa); (c) «Recordar sesión» del acceso: no hay lógica; (d) pantallas de usuarios, personal, asistencia, terminales, restricciones y auditoría sin rediseño de disposición (tablas/tarjetas como en la referencia); (e) pantalla de cámara de la terminal y vista de QR sin rediseño; (f) contraste y tamaños de texto sin auditoría de accesibilidad; (g) revisión visual real. | `flutter analyze lib` y `login_flow_test` (incluye prueba de navegación a 390/800/1280 px sin desbordes, actualizada al nuevo panel); `menu_test`, `activation_test`, `email_and_welcome_test`, `orders_test`, `session_and_reset_test`. La corrida detectó un desborde real en la tarjeta de plato; se corrigió y se repitieron solo `menu_test` y `activation_test` (pasan). **No ejecutadas:** suite completa, reglas Firestore, asistencia/personal (no se tocó su código). **Pendiente:** prueba física/visual en celular, tablet y PC y comparación con la referencia. |
| 2 | **Hecha el 2026-11-18** (decisión del propietario: Superadmin y Admin exentos de la asistencia; el resto necesita entrada y pierde el acceso con la salida). *Permisos:* `Permission` ahora equivale a (módulo, acción); `PermissionService` guarda la matriz rol → módulo → acciones (15 módulos, 5 acciones) y deriva de ella los permisos de pantalla sin cambiar ninguno (hay prueba). Nadie tiene `delete`: el histórico se conserva. *Pantalla Roles:* matriz de solo lectura por rol con su condición de asistencia (sustituye al marcador). *Asistencia como condición:* reglas `onShift()` (Admin/Super exentos; el resto con `estadoAsistencia.abierta`) aplicada a `mesas` y `pedidos`(+detalles); `sessionProvider` sigue `estadoAsistencia` en vivo (`Authenticated.onShift`, fallo = jornada cerrada); `AppRoute.requiresShift`, `RoleNavigation` y `AuthRedirect` esconden y bloquean los módulos operativos sin jornada; «Mi asistencia» siempre disponible, con aviso. `_accountSession` se reescribió con suscripciones manuales (el `switchMap` anidado no propagaba un cierre de sesión en las pruebas de widgets). *Eliminación de terminales:* solicitud desde la app (`solicitudesEliminacionTerminal`, regla, auditoría `solicitar_eliminacion_terminal`, estado y menú en Terminales; reactivar cancela) y `delete_terminal.js` con `--pendientes`, exigencia de solicitud y limpieza de la solicitud al terminar. *Documentación:* `docs/CHECKLIST_FISICO_FASE_2.md`. | **No hecho:** (a) despliegue de reglas (requiere su autorización); (b) prueba física con Firebase real y Android (checklist); (c) permisos por acción aplicados a pantallas distintas de las rutas (los botones de cada pantalla siguen controlados por rol/regla, no por la matriz); (d) edición de la matriz desde la app (descartado por diseño); (e) cierre automático de jornada; (f) editar documento/correo de un trabajador; (g) las celdas de Dashboard, Roles, Cocina, Caja, Inventario y Reportes no tienen colección en reglas todavía; (h) `ESTADO_PROYECTO.md` sigue siendo histórico y no refleja esta fase. | **Ejecutadas:** `flutter analyze` (completo, sin problemas); Flutter: `permission_service_test` (matriz, derivación, exención, fixture), `auth_redirect_test` (jornada), `login_flow_test` (ampliada: sin entrada, entrada y salida en vivo, exentos), `terminals_screen_test` (solicitud), `roles_screen_test` (nueva), `session_and_reset_test`, `activation_test`, `attendance_test`, `phase3_widgets_test`, `staff_test`, `orders_test` (por tocar sesión, navegación y fakes). Reglas y herramientas, **suite completa** (`npm run test:rules`, por tocar `firestore.rules`): **263 pruebas OK**, incluidas las nuevas `permissions.rules.test.js` (cada celda de la matriz × 6 roles contra las reglas, jornada abierta/cerrada/inexistente, salida en vivo, solicitud de eliminación) y 2 pruebas CLI + 1 de proceso en `delete_terminal.test.js`; `orders.rules.test.js` se actualizó para sembrar la jornada. **No ejecutadas:** `flutter test` completo (no se tocó menú, carta ni correos); `flutter build`. **Pendiente:** prueba física (checklist) y despliegue. |
| 3 | **Hecha el 2026-11-18.** *Fotos:* decisión 3 (bytes en Firestore, ver arriba). `DishPhotoCompressor` reduce cualquier foto (JPG/PNG/WebP) a un JPEG ≤ 90 KB probando lados 800→360 px y calidades 80→40, aplica la orientación EXIF y quita la transparencia; `DishPhotoPicker` (image_picker: galería en Android, selector de archivos en la web) está detrás de una interfaz; `DishPhotoRepository` + `FirestoreDishPhotoRepository` guardan, leen y quitan; `DishImage` muestra foto → URL → marcador. Editor de platos: elegir/cambiar/quitar foto con vista previa y aviso de proceso; el plato se guarda primero y luego la foto (las reglas exigen que exista), y si la foto falla el plato queda guardado y «Guardar» reintenta. Los platos nuevos reciben su id en el cliente (`MenuService.newDishId`) para poder asociar la foto. *Reglas:* `cartaFotos` (lectura pública; solo admin/superadmin activos escriben, solo JPEG ≤ 100 KB, campos exactos, hora del servidor, plato existente; borrar = quitar la foto) y `imagenUrl` opcional (vacía o HTTPS). *Disponibilidad:* interruptor en la lista de administración (guarda al instante), y en la carta pública los agotados van al final de su categoría, atenuados y con «No disponible». *Ficha del plato:* al tocar un plato de la carta pública se abre la ficha (foto grande, descripción completa, precio y disponibilidad). *Dependencias nuevas:* `image_picker`, `image`. *Documentación:* `docs/CHECKLIST_FISICO_FASE_3.md`. | **No hecho:** (a) prueba física con el selector real, Firebase real y Android (checklist); (b) despliegue de reglas (requiere su autorización); (c) fotos con actualización en vivo en cartas ya abiertas; (d) varias fotos por plato y recortado manual; (e) precio/costo enlazados a recetas (Fase 7); (f) auditoría de cambios de la carta (Fase 9); (g) medir el consumo real de Firestore con fotos. | **Ejecutadas:** `flutter analyze` (completo, sin problemas); `flutter build apk --debug` (compila con los plugins nuevos); Flutter: `dish_photos_test` (nueva: compresor, editor, administración, carta pública) y `menu_test` + `menu_repository_errors_test`; reglas: `rules.test.js` (25 OK, con 4 pruebas nuevas de `cartaFotos` y URL opcional). **No ejecutadas:** suite completa de Flutter y de reglas (no se tocaron sesión, permisos ni pedidos; los demás archivos de reglas no usan `carta`/`cartaFotos`); `flutter test` web. **Pendiente:** prueba física (checklist) y despliegue. |
| 4 | **Hecha el 2026-11-19.** *Revisión previa:* mesas, pedidos y su estructura (`docs/FASE_5.md` histórico) ya existían y se conservaron; no se duplicó nada. *Pedidos:* la cancelación exige motivo (3–200 caracteres) y deja `canceladoPor`; `OrderRepository.cancelOrder` separado de `changeStatus` (que solo registra); diálogo de motivo; el detalle muestra el motivo; reglas: los campos solo existen en pedidos cancelados y `canceladoPor` = quien cancela. *Reservaciones (nuevo):* `reservaciones/{id}` (mesa, cliente, teléfono, personas, fecha/hora, notas, estado, quién la registró, `pedidoId`/`motivoCancelacion` opcionales); estados pendiente → confirmada → cumplida (enlaza el pedido de esa mesa) / cancelada (motivo) / noAsistio (solo pasada la hora), finales inmutables, sin borrado; rol: Admin, Superadmin y Mesero con jornada abierta crean y gestionan, Caja solo consulta; reglas validan mesa activa, capacidad y fecha futura; la app valida formato, cruce de horario (2 h por mesa) y orquesta «Sentar y abrir pedido»; pantalla con vistas Hoy / Próximas / Historial, editor con fecha y hora de Lima, y «Reservada HH:mm» en el mosaico de la mesa. Nuevo módulo `AppModule.reservations`, permisos `viewReservations` y `manageReservations`, ruta `/app/reservaciones` (exige jornada abierta), matriz y fixture regenerados. *Documentación:* `docs/CHECKLIST_FISICO_FASE_4.md`. | **No hecho:** (a) bloqueo del cruce de horarios en reglas (límite de Firestore, ver riesgos); (b) avisos o recordatorios al cliente (WhatsApp/SMS); (c) reserva pública desde la carta (la carta sigue sin pedidos ni reservas públicas); (d) zonas Comedor/Terraza; (e) indicador de reservas en el dashboard; (f) motivo/autor de cancelaciones en `auditoria` (Fase 9); (g) prueba física y despliegue de reglas. | **Validación integral (2026-11-19):** `flutter analyze` completo: sin incidencias (corrida inicial: 3 avisos de estilo causados por mi `dart format lib`; se corrigieron con llaves y, tras la limpieza posterior, 2 de esos archivos se restauraron a `HEAD`); `flutter test` **completo: 261 aprobadas** (incluye 24 nuevas de `reservations_test`, 3 de cancelación en `orders_test`, matriz de permisos y todas las fases 1–3); reglas Firestore, suite **completa** con emulador (`npm run test:rules`: **320 pruebas**: reglas de carta/fotos, personal, asistencia, terminales, restricciones, pedidos y mesas, permisos por celda de la matriz, nuevas de reservaciones) — 319 aprobadas y 1 fallo en una prueba nueva mía de `orders.rules.test.js` (usaba dos instancias de Firestore en una transacción; error de la prueba, no de las reglas), corregida y repetida solo `orders.rules.test.js`: 18/18. Tras agregar las llaves se repitieron solo `attendance_test` y `phase3_widgets_test` (63 aprobadas). **No ejecutadas:** `flutter build` (esta fase no añade plugins ni cambia configuración nativa; el APK se compiló en la Fase 3); pruebas en dispositivo o navegador reales; Firebase real (producción). **Efecto colateral (resuelto el 2026-11-19):** por error ejecuté `dart format lib`, que reformateó archivos de otras fases. Análisis posterior (comparando cada archivo con `HEAD` ya formateado): 41 archivos eran solo formato y 2 solo llevaban las llaves que agregué (43 en total, sin ningún cambio funcional); con autorización del propietario se restauraron exactamente esos 43 con `git restore`. Los 49 archivos `.dart` con cambios funcionales de las fases 1–4 conservan sus cambios (un informe previo decía 51 porque contaba también los 2 de solo llaves); algunos llevan además formato mezclado, que no se puede separar sin riesgo y se dejó. No se tocó ningún archivo nuevo, recurso, regla ni prueba. Tras la limpieza se repitieron `flutter analyze` y las pruebas de asistencia y personal |
| 5 | **Hecha el 2026-11-19.** *Revisión previa:* pedidos, mesas, reservaciones, permisos y asistencia ya existían y se reutilizaron; `KitchenScreen` era un marcador. *Estados:* un pedido registrado entra a cocina como `pendiente` y avanza en línea `pendiente → preparando → listo → entregado`, sin saltos ni retrocesos; los pedidos abiertos o cancelados no entran; un pedido registrado antes de la fase (sin el campo) cuenta como pendiente. Cocina (y Admin/Superadmin) preparan y marcan listo; entrega el mesero responsable o la administración. Cada paso guarda su hora del servidor (`registradoEn`, `preparandoEn`, `listoEn`, `entregadoEn`) y `cocinaPor`. *Reglas:* `validKitchenUpdate` (solo cambia el estado de cocina y su hora, revisión +1, el pedido sigue inmutable en lo demás; cocina y mesero exigen jornada abierta, admin exento); registrar exige `estadoCocina: pendiente` y `registradoEn` = hora del servidor; los campos de cocina solo existen en pedidos registrados. *App:* `KitchenStatus` y `RestaurantOrder` (campos de cocina), `OrderRepository.advanceKitchen` (transacción que rechaza un paso ya dado por otro usuario), `OrderService.advanceKitchen`, `KitchenPolicy` (quién mueve, cola ordenada, minutos de espera, urgencia a los 15 y 30 min), `KitchenScreen` (3 columnas desde 720 px de ancho, una columna con filtros en celular, tickets con detalle y observaciones, reloj que se actualiza cada 30 s), «Cocina: …» y «Marcar entregado» en el detalle del pedido y en la lista de pedidos. Matriz de permisos y fixture regenerados (módulo `kitchen` para Admin y Superadmin). *Documentación:* `docs/CHECKLIST_FISICO_FASE_5.md`. | **No hecho:** (a) aviso sonoro y impresión de tickets; (b) consulta de Firestore por estado en vez de filtrar en la app; (c) tiempos de preparación promedio y reportes (Fase 8); (d) cancelar o devolver un ticket desde cocina; (e) prueba física en tablet y despliegue de reglas; (f) liberar la mesa al entregar (le corresponde a Caja, Fase 6). | **Ejecutadas:** `flutter analyze` completo: sin incidencias; `flutter test` **completo: 282 aprobadas** (21 nuevas de `kitchen_test`: modelo, política, servicio, pantalla ancha y angosta, entrega desde el detalle); reglas Firestore, suite **completa** (`npm run test:rules`): **343 aprobadas** (14 nuevas de cocina en `orders.rules.test.js`, celda `kitchen.update` contrastada contra la matriz y la condición de asistencia en `permissions.rules.test.js`). *Se corrigió:* (1) `OrderService.advanceKitchen` lanzaba el error de forma síncrona (la prueba lo detectó): ahora es `async`; (2) una prueba de reglas mía usaba un valor que no cambiaba nada (`detalleModificado`): se corrigió la prueba, no las reglas; (3) un error de escape en la pantalla de cocina recién escrita se corrigió antes de compilar. **No ejecutadas:** `flutter build` (la fase no añade plugins), tablet y Firebase real. **Pendiente:** prueba física (checklist) y despliegue de reglas. |
| 6 | **Hecha el 2026-11-19.** *Revisión previa:* pedidos, cocina, mesas, permisos y asistencia ya existían y se reutilizaron (el cobro entra por `OrderRepository`/`orderTotal`, sin duplicar); `CashierScreen` era un marcador. *Flujo:* mesero registra → cocina prepara/listo → mesero entrega → **Caja cobra → mesa libre**. Solo se cobra un pedido `registrado` con cocina `entregado`. Nuevo estado terminal `OrderStatus.pagado` (inmutable; conserva los datos de cocina). *Datos:* `pagos/{pedidoId}` (el id del pedido impide el doble cobro), `cajas/{id}`, `cajaActiva/actual` (candado: una sola caja abierta, se crea/borra en el mismo lote que abre/cierra la caja), `movimientosCaja/{id}` (ingresos y egresos). Todo en centavos enteros, con quién operó (uid y nombre) y hora del servidor; solo de agregar: pagos, movimientos y cajas cerradas no se editan ni borran. *Atomicidad:* `FirestoreCashRepository.charge` es una transacción (pago + pedido pagado con revisión +1 + mesa `pedidoActivo: null`); las reglas exigen los tres a la vez (`validPaymentUpdate`, `validTableRelease` con `getAfter/existsAfter`), así que un cobro fallido o interrumpido no libera la mesa y no queda pago suelto. *Reglas:* `canCash()` = cajero, admin o superadmin (jornada abierta salvo exentos); validan método (efectivo/tarjeta/Yape/Plin), vuelto (efectivo ≥ total; el resto exacto), caja abierta, identidad y nombre de quien cobra, hora del servidor, y en el cierre: diferencia = contado − esperado, nota obligatoria si no cuadra, solo quien abrió la caja o un administrador cierra. *App:* `CashService` (valida caja abierta, estado del pedido, efectivo suficiente), pantalla de Caja con **riel vertical propio** (barra inferior en celular): Cobrar, Caja (apertura, ingresos/egresos, cierre con diferencia), Ventas (Hoy / Caja actual / Todas, por método) e Historial de cajas; diálogo de cobro con vuelto en vivo que queda abierto con el motivo si falla. `AppModule.cashier` ahora con crear/actualizar para cajero, admin y superadmin (ven «Caja» en su menú). Dashboard y detalle conocen «Pagado». Matriz y fixture regenerados; `permissions.rules.test.js` ya no declara Caja «sin reglas». *Documentación:* `docs/CHECKLIST_FISICO_FASE_6.md`. | **No hecho:** (a) anular o devolver un cobro, y modificar operaciones cerradas con autorización y auditoría (hoy son inmutables por reglas; el flujo de excepción queda pendiente, la auditoría general es Fase 9); (b) el total del pago lo calcula el cliente: las reglas no pueden sumar subcolecciones, así que un cliente adulterado podría registrar otro total (valida método, vuelto, estado y mesa, no el importe); (c) comprobantes, propinas, división de cuenta, facturación; (d) varias cajas simultáneas; (e) estadísticas, ampliación de roles y planificación (excluidas por instrucción); (f) prueba física y despliegue de reglas. | **Ejecutadas:** `flutter analyze` completo: sin incidencias; `flutter test` **completo: 294 aprobadas** (con 12 de `cashier_test`) y después se añadieron 6 de pantalla a `cashier_test` (ahora **18 aprobadas**, repetido solo ese archivo); `permission_service_test` actualizado y fixture regenerado; reglas con emulador, suite **completa** (`--only firestore`): **370 pruebas, 369 aprobadas**; el único fallo fue `delete_terminal.test.js`, que requiere además el emulador de Auth: repetido con `firestore,auth`: **19/19**. Nuevas: `tools/caja.rules.test.js` (**21**: apertura única, cobro por método, doble cobro y concurrencia, cobros incompletos que no liberan la mesa, estados no cobrables, roles, jornada, inmutabilidad, movimientos, cierre cuadrado y con diferencia, cierre ajeno) y 3 celdas de Caja en `permissions.rules.test.js`. *Se corrigió:* errores de mis pruebas (valores `undefined` en Firestore, intentos lanzados en paralelo, instancias de Firestore mezcladas, depuración que pisó una línea) — ninguno era un defecto de las reglas ni de la app. **No ejecutadas:** `flutter build`, dispositivos y Firebase real. **Pendiente:** prueba física (checklist) y despliegue de reglas con su autorización. |
| 7 | **Hecha el 2026-11-19.** *Revisión previa:* `InventoryScreen` era un marcador; el módulo `AppModule.inventory` (Almacén, Admin y Superadmin con lectura/alta/edición) ya existía, así que **no cambió la matriz de permisos**; se reutilizaron `Money` (Caja), `ErrorMapper`, `OperationButton`, el catálogo de la carta y los componentes de interfaz. *Datos* (cantidades en milésimas de la unidad y costos en centavos, enteros): `insumos` (stock, mínimo, costo, activo; nunca se borran), `movimientosInventario` (solo de agregar: entrada, salida, merma, ajuste, compra, con motivo, stock resultante y autor), `proveedores`, `compras` (hasta 8 líneas tras la corrección de seguridad; pendiente → recibida o cancelada con motivo), `recetas/{platoId}` (ingredientes por porción). *Reglas:* `canStock()`; el stock solo cambia junto a su movimiento (`ultimoMovimiento` + `getAfter`), sin quedar negativo y, en movimientos manuales, con `stock = anterior + delta`; salida/merma/ajuste exigen motivo y signo correcto; recibir una compra exige pasar de pendiente a recibida en el mismo lote (no se recibe dos veces); identidad y hora del servidor en todo. *App:* `InventoryService` (validaciones, sin duplicados, sin stock negativo), `FirestoreInventoryRepository` (transacciones: movimiento de stock y recepción de compra con costo actualizado), pantalla con 5 pestañas (Insumos con filtro de stock bajo, Movimientos, Recetas con costo y margen, Proveedores, Compras). *Documentación:* `docs/CHECKLIST_FISICO_FASE_7.md`. | **No hecho:** (a) **descuento automático de stock al vender o preparar** (las recetas solo calculan costo; la salida por consumo se registra a mano). Hacerlo bien exige un lote por pedido que toque Caja/Cocina y reglas de otros módulos, y sin Cloud Functions recae en el cliente: queda como decisión del propietario; (b) *(resuelto después, ver «Corrección de seguridad de la Fase 7»: las reglas sí validan cada línea desenrollándolas por índice)*; (c) anular una compra ya recibida o revertir un movimiento (hoy se corrige con un ajuste con motivo); (d) pagos a proveedores, adjuntos, lotes y vencimientos; (e) reportes de inventario (Fase 8); (f) prueba física y despliegue de reglas. | **Ejecutadas:** `flutter analyze` completo: sin incidencias; `flutter test` **completo: 317 aprobadas** (17 nuevas de `inventory_test`: cantidades, costos de receta, movimientos, compras, recetas, permisos y pantalla ancha y angosta); reglas Firestore, suite **completa** con emulador de Firestore y Auth (`npm run test:rules`): **428 aprobadas** (16 nuevas de `inventario.rules.test.js` y 2 celdas de inventario en `permissions.rules.test.js`; `delete_terminal.test.js` incluido). *Se corrigió:* un identificador de movimiento reutilizado en una prueba mía, y dos métodos del servicio que lanzaban de forma síncrona (`receivePurchase`, `cancelPurchase`: ahora `async`); una prueba de pantalla necesitó mantener viva la sesión como lo hace el panel real. **No ejecutadas:** `flutter build`, dispositivos y Firebase real. **Pendiente:** prueba física (checklist) y despliegue de reglas con su autorización. |
| 7 (corrección de seguridad) | **Hecha el 2026-11-19, a raíz de la auditoría; sin desplegar.** *Reglas (`firestore.rules`, bloque Fase 7):* (1) **el stock solo cambia con un movimiento NUEVO del mismo lote**: el movimiento debe tener `creadoEn == request.time`, ser del mismo insumo, `stock_nuevo == stock_anterior + delta` y `stockResultante == stock_nuevo`; ya no sirve apuntar `ultimoMovimiento` a un movimiento histórico; el insumo debe estar activo; (2) el **costo del insumo** solo cambia con un movimiento «compra» y toma el costo de su línea; el catálogo solo lo cambia Admin/Superadmin; (3) los movimientos de compra tienen **id fijo `{compraId}_{línea}`**, campos `linea` y `costoUnitario`, y la regla los contrasta con `compras/{id}.lineas[línea]` (mismo insumo, misma cantidad, mismo costo) y con la compra pasando de pendiente a recibida en el mismo lote; el movimiento exige `insumoNombre` igual al del insumo; (4) **recibir exige que existan los movimientos de todas sus líneas** (`getAfter`), y no se puede recibir sin ellos; (5) **separación de funciones:** quien creó la compra no la recibe, salvo Admin y Superadmin; (6) **cada línea se valida** (desenrollada por índice, máximo 8): cantidad entera ≥ 1, costo entero ≥ 0, `subtotal` coherente con cantidad × costo (tolerancia de redondeo de 0,5 centavo), líneas ordenadas por `insumoId` (sin repetidos); el `total` **ya no se guarda** (es la suma de subtotales, derivada en el cliente); `proveedorNombre` debe ser el del proveedor; (7) **toda entrada manual exige motivo** (≥ 3 caracteres), igual que salida, merma y ajuste; (8) los ingredientes de una receta se validan (mapa con `insumoId`, `nombre`, `cantidad` entera ≥ 1). *Cliente:* `PurchaseLine.tryParse`/`RecipeIngredient.tryParse` y `Purchase.fromMap`/`Recipe.fromMap` **ya no lanzan** con datos alterados (descartan lo ilegible; `Purchase.invalidLines` impide recibir); `Purchase.total` es un getter; `createPurchase` ordena las líneas y escribe `subtotal`; `receivePurchase` crea los movimientos con id `{compra}_{n}` y `linea`/`costoUnitario`; `InventoryService.receivePurchase` rechaza al creador (salvo `isAdmin`) y `maxLines` baja a 8; el diálogo de movimiento exige motivo siempre; el costo de un insumo existente es de solo lectura para Almacén. *Pruebas:* los **17 intentos de la auditoría** (A, A2, B, B2, B3, B4, C, D, D2, E, E2, F, G, G2, H, H2 más A3) son pruebas de regresión en `tools/inventario.rules.test.js` (ahora 40 pruebas), con casos de línea inválida, límite de 8 líneas, separación de funciones, movimientos sin stock y viceversa, e ingredientes de receta. | **No hecho / límites:** ver «Inventario (Fase 7), auditoría» en Riesgos: (a) el máximo de 8 líneas y el consumo de accesos de una recepción **no están verificados en Firebase real** (el emulador no aplica el límite de 10/20); (b) el insumo de cada línea se valida al recibir, no al crear (límite de 1000 expresiones por evaluación: con las comprobaciones completas solo cabían 4–5 líneas); (c) sin despliegue ni pruebas físicas; (d) la Fase 8B sigue sin iniciar. | **Ejecutadas:** `flutter analyze lib test` sin errores (solo avisos de estilo ya existentes); Flutter `inventory_test` + `reports_test` (**32 aprobadas**; nuevas: separación de funciones, líneas ilegibles, lectura tolerante, entrada sin motivo, límite de 8 líneas); reglas, suite **completa** con Firestore y Auth (`npm run test:rules`): **456 aprobadas** (`inventario.rules.test.js` 40). **No ejecutadas:** suite completa de Flutter (no se tocó nada transversal), `flutter build`, Firebase real. **Pendiente:** verificaciones del checklist de la Fase 7 (ítems 17–21), despliegue de reglas con su autorización. |
| 8 | **Hecha el 2026-11-19.** *Revisión previa:* `ReportsScreen` era un marcador; el módulo `AppModule.reports` (solo lectura, **solo Admin y Superadmin**) ya existía, así que **no cambió la matriz de permisos ni `firestore.rules`**: los reportes leen con las reglas de Caja, Inventario, Asistencia y Pedidos. Se reutilizaron `Payment`, `Supply`/`Recipe`, `AttendanceRecord`, `staffListProvider`, `attendanceAdminRepositoryProvider` y los componentes de interfaz. *Periodos:* Hoy, 7 días, 30 días y mes actual, siempre por día de Lima (el fin es exclusivo). *Pestañas:* **Ventas** (total, n.º, ticket promedio, hora pico, por método, por día, por cajero), **Platos** (ranking por cantidad con ingreso, costo y margen estimados con la receta y el costo vigente; se calcula solo al pulsar «Analizar» y lee hasta 300 pedidos para cuidar la cuota), **Asistencia** (jornadas y horas por persona, abiertas y regularizadas; en vivo; no calcula pagos ni sanciones), **Inventario y costos** (valor del stock, compras recibidas y mermas del periodo, movimientos por tipo, stock bajo). *Modelos puros* (`report_models.dart`) separados de la lectura (`ReportsRepository`, consultas puntuales por rango de un solo campo, sin índices compuestos). `Purchase` ganó `receivedAt`. *Documentación:* `docs/CHECKLIST_FISICO_FASE_8.md`. | **No hecho:** (a) exportar a CSV/PDF; (b) comparar periodos y gráficos de línea (hay barras de proporción); (c) indicadores de ingresos y reservas en el dashboard (siguen pendientes de la Fase 1); (d) costo y margen **históricos** (se usa el costo vigente de los insumos y la receta de hoy); (e) puntualidad y tardanzas por periodo (el reporte diario de asistencia ya existía en Asistencia); (f) reportes de reservaciones y de cancelaciones; (g) los reportes no están en vivo (salvo Asistencia): se leen al abrir o al pulsar «Actualizar»; (h) un reporte de platos de más de 300 pedidos se trunca y lo avisa; (i) prueba física con datos reales y despliegue de reglas de las fases 6 y 7. | **Ejecutadas:** `flutter analyze` completo: sin incidencias; `reports_test` **12 aprobadas** (periodos incluido el cambio de día en UTC, ventas, platos con y sin receta, asistencia, inventario, permisos, pantalla ancha y angosta y el límite de 300 pedidos); por tocar `Purchase`, `main.dart` y la navegación se repitieron solo `inventory_test`, `login_flow_test` y `permission_service_test` (en total **55 aprobadas** con `reports_test`); reglas: solo el archivo nuevo `reportes.rules.test.js` (**4 aprobadas**: Admin y Superadmin ejecutan las consultas exactas por rango; mesero, cocina y almacén no leen ventas; mesero, cocina y caja no leen compras, movimientos ni asistencia; nadie corrige ventas desde reportes). **No ejecutadas:** `flutter test` y reglas completos (no se tocaron reglas, permisos ni lógica de otras fases), `flutter build`, dispositivos y Firebase real. **Pendiente:** prueba física (checklist) y despliegue de reglas con su autorización. |
| 8B | **Hecha el 2026-11-19; sin desplegar.** *Reglas:* `descuentosInventario/{pedido}` (solo creación), movimientos `consumo` (`validConsumeMovement`), `consumptionDone` en la transición preparando→listo, `canConsume` (Cocina con jornada, Admin, Superadmin) y lectura de `insumos`/`recetas` para Cocina. *App:* `MovementKind.consumo`, `StockMovement.orderId`, `ConsumptionPlanner` (cálculo puro), descuento dentro de `advanceKitchen` y paso de Movimientos con el pedido; `FirestorePaths` con las colecciones de inventario. *Excepción de Admin (mismo día):* `excepcionesInventario`, `forzado` en el marcador, `StockShortage`/`InsufficientStockFailure`, `allowShortage`, `forceReason` en `advanceKitchen` y `ForceReadyDialog`. *Documentación:* este apartado y `docs/CHECKLIST_FISICO_FASE_8B.md`. | **No hecho:** comprobar en reglas que la cantidad coincide con la receta (imposible por el límite de accesos); más de 8 insumos por pedido; devolución automática (descartada); prueba física y despliegue. | **Ejecutadas:** `flutter analyze lib test` sin errores; Flutter `consumption_test` (7), `force_ready_test` (nueva, 11: planificador con faltantes, servicio y diálogo), `kitchen_test`, `inventory_test`, `reports_test` (70 aprobadas); reglas, suite **completa** con Firestore y Auth: **483 aprobadas** (`descuento.rules.test.js` nueva con 27 pruebas, 12 de ellas de la excepción de Admin; las 15 base: descuento atómico, un único descuento, concurrencia, stock negativo, consumo inválido, marcador coherente, tope de 8, permisos de Cocina, sin reposición; `orders.rules.test.js` adaptada para que «listo» incluya el descuento; `inventario.rules.test.js` y `permissions.rules.test.js` ajustadas a la lectura de Cocina). **No ejecutadas:** el flujo real contra Firestore desde la app (la transacción de `advanceKitchen` no tiene prueba automática, solo el planificador y las reglas), suite completa de Flutter, `flutter build`, Firebase real. **Pendientes explícitos (ver «Fase 8B»):** (1) validar la transacción de la app contra Firebase real; (2) probar en Firebase real el límite de 8 insumos y de accesos por lote; (3) las reglas no pueden verificar que cantidades y faltantes coincidan con la receta (auditoría, no control). |
| UI/UX de formularios y diálogos | **Hecha el 2026-11-27 (en revisión visual del propietario; sin commit ni despliegue).** *Revisión previa:* `AppTheme` no definía relleno de campos, estilos de etiqueta/error/ayuda ni temas de selectores, fechas, hojas, tablas y diálogos; los 22 diálogos eran `AlertDialog` básicos con campos pegados. *Tema (`app_theme.dart`):* campos de 56 px con relleno 16×18, borde 1,2 px, etiqueta flotante azul, errores rojos visibles, estado deshabilitado; temas de diálogo (radio 20), selector de fecha y hora (encabezado azul marino), menús, hoja inferior, tabla de datos, segmentados, casillas, interruptores, botones y tooltips. *Componentes nuevos:* `core/widgets/app_dialog.dart` (`AppDialog`: encabezado con icono y subtítulo, tono normal/peligro, pie de acciones) y `core/widgets/form_kit.dart` (`FormSection`, `FormStack`, `FormRow` adaptable, `FieldColumn`, `PickerField`, `FormLegend`, `InfoBanner`). *Aplicado:* los 19 archivos con diálogos usan `AppDialog` con icono (los de baja, cancelación y falta de stock en tono de peligro) y separación uniforme entre campos; el alta/edición de personal se reorganizó en secciones (Datos personales, Contacto, Puesto) con filas de dos columnas en escritorio y una en celular. Sin cambios de lógica, permisos, autenticación, reglas ni Firebase; sin dependencias nuevas. | **Pendiente:** secciones y subtítulos en el resto de formularios (inventario, utensilios, carta, reservas, caja, asistencia), pulido de tablas/paginación y estados vacíos por módulo, y revisión de dashboard, reportes, QR y carta digital. **Sin revisión visual** (solo código): todas las pantallas salvo las capturas del formulario de personal (escritorio y celular) y del diálogo de baja (escritorio). | `flutter analyze lib` sin errores; `flutter test test/features`: 341 pruebas pasan. Ajuste de una prueba (`phase3_widgets_test`: `ensureVisible` antes de tocar la casilla, por la nueva altura del diálogo). Capturas con una prueba temporal ya eliminada. |
| Renovación visual (login, desplegables, panel) | **Hecha el 2026-11-27 (en revisión visual del propietario; sin commit ni despliegue).** *Login (referencia):* `CenteredCard` pasó a una composición dividida en pantallas ≥ 900 dp (panel azul marino a la izquierda con logotipo, mensaje, chips de módulos y el plato `assets/images/plato.png` como protagonista; formulario sobre superficie clara a la derecha) y, en pantallas pequeñas, encabezado con el plato y tarjeta flotando sobre azul marino. Etiquetas separadas del campo (`AuthFieldLabel`), iconos en los campos, errores en `InfoBanner` y botón principal de 54 px. Lo heredan recuperación de contraseña (rehecha sin barra superior), verificación de correo y acceso denegado. *Sistema:* `AppDropdown` (menú blanco redondeado con sombra, chevron en círculo azul claro, opción elegida en azul claro) reemplaza a todos los `DropdownButtonFormField`; `StatCard`, `PanelCard` y `StateMessage` rediseñados; nuevo `WelcomeBanner` en el dashboard; barra lateral con degradado, ítem activo con brillo y tarjeta de usuario. Sin cambios de lógica, autenticación, permisos, reglas ni Firebase; sin dependencias nuevas. | **Pendiente:** secciones y subtítulos en los demás formularios, tablas/paginación y estados vacíos por módulo, carta digital pública y fotos de platos, reportes, QR y asistencia, y revisión en la app real. **Sin revisión visual** (solo código): todo lo no listado en las pruebas de captura (login en 4 tamaños, recuperación, dashboard Superadmin en escritorio, desplegable abierto). El dashboard en celular y las vistas por rol (Mesero, Cocina, Caja…) no se revisaron. | `flutter analyze lib test` sin errores; `flutter test` (suite completa): 356 pruebas pasan. Capturas con una prueba temporal ya eliminada. |
| 9 | **Hecha el 2026-11-27 en local; sin desplegar, sin commit y sin tocar Firebase real.** *Inventarios separados y retiro del rol Almacén* (plan en `docs/PROPUESTA_ASISTENCIA_QR_E_INVENTARIOS.md` §8). **Insumos** (`/app/insumos`: Cocina, Admin, Superadmin) y **Compras** (`/app/compras`: solo Admin/Superadmin, máximo **5 líneas**). Los costos de insumos viven aparte en `costosInsumos/{id}` (solo Admin; Cocina nunca los lee) y la recepción valida el costo de cada línea con un `getAfter` (18 accesos con 5 líneas; ver `docs/LIMITES_FIRESTORE.md`). **Utensilios** (`/app/utensilios`: Mesero, Admin, Superadmin): catálogo solo Admin con auditoría, asignaciones por Mesero, movimientos inmutables y costos versionados en `costosUtensilios` (el Mesero nunca los lee). Almacén se retiró de roles, permisos, navegación, reglas, pruebas y documentación; el historial no se borra. *Pendiente:* `tools/migrate_supply_costs.js` contra Firebase real (requiere autorización), despliegue de reglas y la sonda de límites en un proyecto separado. *Entrega de utensilios:* el Mesero elige a cualquier mesero activo con el directorio mínimo `directorioMeseros` (solo nombre y estado). Checklist: `docs/CHECKLIST_FISICO_INVENTARIOS.md`. |

---

# Guía de Git y GitHub para el equipo

Repositorio: <https://github.com/IsraMagallanes/La-Granja-Azul>

## Reglas de oro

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

## 1. Clonar el proyecto y descargar dependencias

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

## 2. Actualizar `main` con `git pull`

Haz esto al comenzar cada día de trabajo y antes de crear una rama nueva.

```powershell
git switch main
git pull origin main
```

## 3. Crear una rama personal desde `main` actualizado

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

## 4. Guardar cambios con `git add` y `git commit`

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

## 5. Subir tu rama

**Primera vez** (la rama aún no existe en GitHub):

```powershell
git push -u origin feature/carta
```

**Siguientes veces** (la rama ya está enlazada):

```powershell
git push
```

## 6. Traer cambios recientes de `main` a tu rama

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

## 7. Pull Request: crear, revisar y fusionar

### Crear el PR

1. Sube tu rama (`git push`).
2. Entra a <https://github.com/IsraMagallanes/La-Granja-Azul>.
3. Pulsa **Compare & pull request** (o ve a la pestaña *Pull requests* → **New pull request**).
4. Configura: **base: `main`** ← **compare: `feature/carta`**.
5. Escribe un título claro y una descripción breve de qué cambia y cómo probarlo.
6. Pide la revisión de al menos un compañero en **Reviewers**.

### Revisar el PR

- Abre la pestaña **Files changed** y lee los cambios.
- Comenta líneas concretas si hay dudas.
- Usa **Review changes** → **Approve** o **Request changes**.
- Si piden cambios, haz los commits en tu misma rama y ejecuta `git push`; el PR se actualiza solo.

### Fusionar el PR

- Fusiona solo cuando esté aprobado y GitHub no muestre conflictos.
- Pulsa **Merge pull request** → **Confirm merge**.
- Opcional: pulsa **Delete branch** para borrar la rama en GitHub.

## 8. Actualizar el `main` local después de la fusión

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

## 9. Cambios locales sin guardar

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

## 10. Qué hacer si aparecen conflictos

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

## 11. Errores comunes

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

## 12. Recomendaciones para no sobrescribir el trabajo de otros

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

# Versiones y tecnologías del proyecto

Entorno diagnosticado el **26/10/2026**. Este bloque distingue dos cosas:

- **Requisitos del proyecto:** lo que el proyecto necesita realmente y que todos deben cumplir.
- **Equipo de referencia:** las versiones exactas de la computadora donde se hizo el diagnóstico. Sirven como referencia, no son obligatorias salvo donde se indica.

## Requisitos obligatorios para los compañeros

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

## Equipo de referencia (diagnóstico del 26/10/2026)

### Herramientas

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

### Dependencias principales de Flutter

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

## Comandos para consultar las versiones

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

## Seguridad: qué nunca se sube a GitHub

> ⚠️ **Nunca subas a GitHub claves privadas de Firebase Admin SDK, contraseñas, tokens ni ningún secreto.** Un repositorio, aunque luego se borre el archivo, conserva el historial. Si se sube un secreto por error, avisa de inmediato al responsable del proyecto: hay que **revocar y regenerar** la clave, no solo borrarla.

**No subir:**

- Archivos JSON de cuenta de servicio / clave privada del Firebase Admin SDK (por ejemplo `*-firebase-adminsdk-*.json`).
- Contraseñas, tokens de acceso, claves de API privadas.
- Archivos `.env` o similares con secretos.
- Archivos de firma de Android (`*.jks`, `*.keystore`) ni `key.properties`.

### Diferencia con `google-services.json` y `firebase_options.dart`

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

