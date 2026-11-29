# Manual de usuario — La Granja Azul

Guía práctica para trabajadores y administradores del restaurante. No necesitas conocimientos de computación: cada tarea se explica paso a paso.

> **Versión del manual:** 2026-11-29. Describe lo que la aplicación hace hoy. Si algo de este manual no coincide con lo que ves en tu pantalla, avisa a la administración.

---

## Índice

1. [Cómo usar este manual](#1-cómo-usar-este-manual)
2. [Conceptos básicos](#2-conceptos-básicos)
3. [Qué funciona hoy y qué no](#3-qué-funciona-hoy-y-qué-no)
4. [Entrar y salir de la aplicación](#4-entrar-y-salir-de-la-aplicación)
5. [Asistencia con código QR](#5-asistencia-con-código-qr)
6. [Guía por rol](#6-guía-por-rol)
   - [6.1 Mesero](#61-mesero)
   - [6.2 Cocina](#62-cocina)
   - [6.3 Cajero](#63-cajero)
   - [6.4 Administrador](#64-administrador)
   - [6.5 Superadministrador](#65-superadministrador)
7. [Procedimientos por módulo](#7-procedimientos-por-módulo)
   - [7.1 Carta](#71-carta)
   - [7.2 Mesas](#72-mesas)
   - [7.3 Pedidos](#73-pedidos)
   - [7.4 Reservaciones](#74-reservaciones)
   - [7.5 Cocina](#75-cocina)
   - [7.6 Caja](#76-caja)
   - [7.7 Insumos](#77-insumos)
   - [7.8 Compras y proveedores](#78-compras-y-proveedores)
   - [7.9 Utensilios](#79-utensilios)
   - [7.10 Reportes](#710-reportes)
   - [7.11 Dashboard](#711-dashboard)
   - [7.12 Usuarios (personal)](#712-usuarios-personal)
   - [7.13 Asistencia (administración)](#713-asistencia-administración)
   - [7.14 Restricciones de recontratación](#714-restricciones-de-recontratación)
   - [7.15 Roles y permisos](#715-roles-y-permisos)
   - [7.16 Auditoría](#716-auditoría)
   - [7.17 Configuración personal](#717-configuración-personal)
8. [Un día de trabajo de principio a fin](#8-un-día-de-trabajo-de-principio-a-fin)
9. [Errores frecuentes y qué hacer](#9-errores-frecuentes-y-qué-hacer)
10. [Funcionalidades parciales, pendientes y propuestas futuras](#10-funcionalidades-parciales-pendientes-y-propuestas-futuras)
11. [Glosario](#11-glosario)
12. [Anexo: resumen de permisos por rol](#12-anexo-resumen-de-permisos-por-rol)

---

## 1. Cómo usar este manual

- Ve primero a **tu rol** (sección 6): ahí verás qué pantallas tienes y qué haces en el día.
- Cuando necesites el detalle de una tarea, la sección 6 te manda al procedimiento paso a paso (sección 7).
- Los nombres de botones y pantallas aparecen **en negrita**, tal como se ven en la aplicación.

**Marcas que verás en el manual**

| Marca | Significado |
|---|---|
| ✅ **Implementado** | Funciona completo. |
| 🟡 **Parcial** | Funciona, pero con límites que se explican. |
| ⏳ **Pendiente** | Todavía no existe. No lo busques en la aplicación. |

**Sobre las capturas.** Las imágenes de este manual son capturas **reales** de la aplicación (ventana de Windows). Solo se incluyeron pantallas que no muestran datos personales de trabajadores ni de clientes. Las pantallas sin captura se describen con texto; en esos casos se indica «Sin captura». Las capturas muestran datos de ejemplo del restaurante, por lo que tus números pueden ser distintos.

**Cómo se elaboró.** Este manual se escribió revisando las pantallas y reglas de la aplicación. No todas las tareas se han probado todavía en el restaurante con cada rol (ver sección 10). Si al seguir un paso ocurre algo distinto, avisa a la administración.

---

## 2. Conceptos básicos

### 2.1 Los cinco roles

| Rol | Para qué sirve |
|---|---|
| **Superadministrador** | Dueño o responsable del sistema. Ve y administra todo, incluido el personal de administración. |
| **Administrador** | Gestiona el restaurante en el día a día: carta, mesas, personal operativo, compras, reportes. |
| **Mesero** | Atiende mesas, toma pedidos, entrega y gestiona reservaciones. |
| **Cocina** | Prepara los pedidos y controla los insumos. |
| **Cajero** | Cobra pedidos y maneja la caja. |

Tu rol lo define la administración. **Solo verás las pantallas que le corresponden a tu rol.** Si falta una pantalla, es porque tu rol no la usa, no porque la aplicación esté fallando.

### 2.2 La «jornada» y por qué tienes que registrar tu entrada

- **Mesero, Cocina y Cajero** necesitan registrar su **entrada** (escaneando un QR) para usar sus pantallas de trabajo. Sin entrada solo verás **Mi asistencia** y **Escanear asistencia**.
- Al registrar tu **salida**, vuelves a perder el acceso a esas pantallas.
- **Administrador y Superadministrador** no necesitan registrar entrada: acceden a todo en cualquier momento.

### 2.3 Cómo se ve la aplicación

- **En pantalla grande (PC o tablet):** menú azul a la izquierda con tus pantallas y botón **Cerrar sesión** arriba a la derecha.
- **En celular:** arriba ves el nombre del restaurante y el título de la pantalla. El menú se abre con el ícono de las tres rayas, y **Cerrar sesión** es el ícono de la puerta arriba a la derecha.
- Las **horas** siempre son **hora de Lima**.
- Los **montos** están en **soles (S/)**. Escríbelos con punto o coma decimal (por ejemplo `12.50` o `12,50`).

### 2.4 Reglas que valen en todo el sistema

- **Nada se borra.** Pedidos, pagos, movimientos de inventario y cajas cerradas **no se pueden editar ni eliminar**. Si te equivocas, no hay botón «deshacer»: se corrige con un nuevo registro (por ejemplo, un ajuste con motivo) o avisando a la administración.
- Muchas acciones piden un **motivo**. Escríbelo con claridad: queda guardado con tu nombre y la hora.
- Mientras una acción se guarda, el botón muestra **Guardando…**. **No lo presiones otra vez**; espera el resultado.
- Si una acción falla, aparece un mensaje en rojo dentro de la ventana o en una barra negra abajo. Lee el mensaje: normalmente dice qué corregir.

---

## 3. Qué funciona hoy y qué no

| Módulo | Estado | Notas |
|---|---|---|
| Inicio y cierre de sesión | ✅ Implementado | Incluye recuperar contraseña y verificar correo. |
| Asistencia con QR | ✅ Implementado | El QR se escanea con el **celular**. En Windows no hay cámara QR. |
| Mi asistencia y correcciones | ✅ Implementado | |
| Carta (administración) | ✅ Implementado | Categorías, platos, fotos, disponibilidad. |
| Carta pública | 🟡 Parcial | Solo la ve el público desde la versión **web**. No permite pedir ni reservar. |
| Mesas | ✅ Implementado | |
| Pedidos | ✅ Implementado | |
| Reservaciones | ✅ Implementado | Sin recordatorios al cliente. |
| Cocina | ✅ Implementado | Sin aviso sonoro ni impresión de tickets. |
| Caja | 🟡 Parcial | Cobra y cierra caja. **No** permite anular ni devolver un cobro, ni emitir comprobantes. |
| Insumos y recetas | ✅ Implementado | El stock baja solo al marcar «Listo» en Cocina. |
| Compras y proveedores | ✅ Implementado | Máximo 5 insumos por compra. |
| Utensilios | ✅ Implementado | |
| Reportes | 🟡 Parcial | No se pueden exportar; el reporte de platos revisa hasta 300 pedidos. |
| Dashboard | 🟡 Parcial | Muestra pedidos y mesas; aún no muestra ingresos ni reservas. |
| Usuarios (personal) | ✅ Implementado | |
| Asistencia (administración) | ✅ Implementado | Informativo: no calcula pagos ni sanciones. |
| Restricciones de recontratación | ✅ Implementado | Solo Superadministrador. Es un aviso, no bloquea. |
| Roles y permisos | 🟡 Parcial | Solo consulta; no se pueden cambiar permisos desde la app. |
| Auditoría | ✅ Implementado | Solo Superadministrador, solo lectura. |
| Ubicación (GPS) en la asistencia y Mapa de asistencia | ✅ Implementado | Reciente: aún sin prueba en el restaurante. Solo en celular con GPS. |
| Código de barras en Insumos | ✅ Implementado | Reciente: aún sin prueba en el restaurante. Escanear solo en celular. |
| Pedido sin mesa, «Para llevar», colaborar y unir mesas | ✅ Implementado | Reciente: aún sin prueba en el restaurante. |
| Configuración personal (apariencia, idioma, país y moneda) | ✅ Implementado | Disponible para todos los roles. |

El detalle de lo pendiente está en la [sección 10](#10-funcionalidades-parciales-pendientes-y-propuestas-futuras).

---

## 4. Entrar y salir de la aplicación

### 4.1 Iniciar sesión ✅

**Quién:** todos.

![Pantalla de inicio de sesión](manual_imagenes/01_inicio_sesion.png)

1. Abre la aplicación. Verás **Iniciar sesión**.
2. En **Correo electrónico** escribe el correo con el que te registró la administración.
3. En **Contraseña** escribe tu contraseña. Con el ícono del ojo puedes **mostrarla u ocultarla**.
4. Presiona **Ingresar**.
5. **Resultado:** entras a tu pantalla de inicio.
   - Administrador y Superadministrador: **Dashboard**.
   - Mesero, Cocina y Cajero **con entrada registrada**: su pantalla de trabajo (Mesero, Cocina o Caja).
   - Mesero, Cocina y Cajero **sin entrada**: **Mi asistencia**.

**Si algo falla**

| Mensaje | Qué hacer |
|---|---|
| «Correo o contraseña incorrectos.» | Revisa mayúsculas y que el correo esté bien escrito. Si no recuerdas la contraseña, usa **¿Olvidaste tu contraseña?** |
| «Ingresa un correo válido.» | Falta el `@` o el `.com`. |
| «Mínimo 6 caracteres.» | La contraseña es más corta de lo permitido. |
| «Demasiados intentos. Espera unos minutos.» | Espera y vuelve a intentar. |
| «Sin conexión. Revisa tu red e intenta de nuevo.» | Revisa el internet del equipo. |
| «Esta cuenta ha sido deshabilitada.» | Habla con la administración. |
| «Tu cuenta no tiene un perfil asignado. Contacta al administrador.» | La administración no terminó de registrarte. |
| «Tu cuenta está desactivada. Contacta al administrador.» | Estás suspendido o dado de baja. Habla con la administración. |

### 4.2 Primer ingreso de un trabajador nuevo ✅

Cuando la administración te registra, **el sistema te envía dos correos**: uno para **crear tu contraseña** y otro para **verificar tu correo**. Mientras no hagas ambos, tu cuenta figura como **Pendiente de activación**.

1. Abre el correo para **crear tu contraseña** y elige una (mínimo 6 caracteres).
2. Abre el correo de **verificación** y presiona el enlace. (Revisa también la carpeta de **spam**.)
3. Inicia sesión como en 4.1.
4. **Resultado:** tu cuenta pasa a activa.

Si no te llegó el correo, pide a tu administrador que te **reenvíe el enlace de contraseña** (ver 7.12), o usa **¿Olvidaste tu contraseña?**

### 4.3 Verificar el correo ✅

Si inicias sesión y tu correo aún no está verificado, verás la pantalla **Verifica tu correo**.

1. Abre el enlace del correo que te enviamos.
2. Vuelve a la aplicación y presiona **Ya verifiqué**.
3. Si no te llegó el correo, presiona **Reenviar correo de verificación**. Espera unos minutos y revisa también el spam.
4. Si el sistema dice «Ya se solicitó hace poco. Podrás reintentar en…», espera ese tiempo antes de pedirlo otra vez.
5. Si te equivocaste de cuenta, presiona **Cerrar sesión**.

### 4.4 Recuperar la contraseña ✅

1. En **Iniciar sesión**, presiona **¿Olvidaste tu contraseña?**
2. En **Recuperar contraseña** escribe tu **Correo electrónico**.
3. Presiona **Enviar enlace**.
4. **Resultado:** aparece un aviso de que la solicitud fue aceptada. **Si el correo está registrado**, recibirás un enlace para crear una nueva contraseña (revisa el spam).
5. Para regresar presiona **Volver al inicio de sesión**.

> Por seguridad, el aviso es el mismo exista o no el correo. Si no llega nada en varios minutos, confirma con la administración que tu correo esté bien escrito en tu ficha.

### 4.5 Cerrar sesión ✅

1. Presiona **Cerrar sesión** (ícono de la puerta, arriba a la derecha).
2. **Resultado:** vuelves a la pantalla de inicio de sesión.

> ⚠️ **Cerrar sesión NO registra tu salida.** La salida se registra solo escaneando el QR de asistencia (sección 5). Si te vas sin escanear, tu jornada queda **abierta**. Si pasa, pide a la administración que la regularice (7.13).

### 4.6 Pantalla «Acceso denegado» ✅

Si tu cuenta no tiene perfil o está desactivada, verás un mensaje con un candado y el botón **Cerrar sesión**. No puedes hacer nada más desde ahí: contacta a la administración.

---

## 5. Asistencia con código QR

**Quién:** Mesero, Cocina y Cajero registran su asistencia. Administrador, Superadministrador y Cajero **muestran** el QR.

### 5.1 Cómo funciona (resumen)

1. Alguien autorizado abre **Generar QR** y deja la pantalla visible.
2. Tú abres **Escanear asistencia** en tu celular y apuntas la cámara al QR.
3. La aplicación decide sola si es tu **entrada** (si no tenías jornada abierta) o tu **salida** (si ya la tenías).
4. Al registrar la entrada, se desbloquean tus pantallas de trabajo.

### 5.2 Quién muestra el QR y quién puede escanear cuál

| Quien escanea | Puede usar el QR de… |
|---|---|
| Mesero | Administrador, Superadministrador o Cajero |
| Cocina | Administrador, Superadministrador o Cajero |
| Cajero | **Solo** Administrador o Superadministrador |

Además: **no puedes escanear tu propio QR**.

### 5.3 Mostrar el QR de asistencia ✅

**Quién:** Superadministrador, Administrador y Cajero.

1. Entra a **Generar QR** (menú). También puedes llegar desde **Mi asistencia** con el botón **Mostrar QR de asistencia**.
2. **Resultado:** aparece un código QR y un contador **Vence en … s**.
3. El QR **se renueva solo** cada 30 segundos y cada uno **vale 45 segundos**. No hace falta hacer nada.
4. Si quieres uno nuevo ya, presiona **Renovar ahora**.
5. Deja la pantalla abierta mientras el personal escanea.

### 5.4 Registrar entrada o salida ✅

**Quién:** Mesero, Cocina y Cajero. Usa tu **celular** con cámara.

1. Entra a **Escanear asistencia** (menú), o desde **Mi asistencia** con el botón **Escanear QR de asistencia**.
2. Permite el uso de la cámara si el celular lo pide.
3. Apunta al QR que muestra la persona autorizada. Verás el texto: «Escanea el QR de asistencia. Se registrará tu entrada (o salida) automáticamente.»
4. **Resultado correcto:** una pantalla **verde** con **Entrada registrada** (o **Salida registrada**) y la hora.
5. **Resultado con problema:** una pantalla **roja** con **No se pudo registrar** y el motivo.

**Si algo falla**

| Mensaje | Qué hacer |
|---|---|
| «El QR venció. Pide que se muestre uno nuevo.» | Espera al siguiente QR (se renueva solo) y vuelve a escanear. |
| «Ya usaste este QR. Espera a que se muestre uno nuevo.» | Cada QR sirve una sola vez por persona. Espera al siguiente. |
| «No puedes escanear tu propio QR.» | Pide a otra persona autorizada que muestre el suyo. |
| «Con tu rol solo puedes registrarte con un QR de Administración.» | Eres Cajero: usa el QR de un Administrador o Superadministrador. |
| «QR no válido.» | No es un QR de asistencia. Escanea el de la pantalla **Generar QR**. |
| «El servidor rechazó el QR: venció (45 s), no corresponde a tu rol o tu cuenta no está activa.» | Revisa las tres causas; si persiste, avisa a la administración. |
| «No se pudo usar la cámara» | Revisa el permiso de cámara del celular. |

> En **Windows** no hay lector de QR por cámara. La asistencia con QR está pensada para el **celular**.

#### Ubicación al registrar la asistencia ✅

Al escanear el QR la aplicación pide la **ubicación** del celular y la guarda junto con tu entrada o salida. Solo se toma en ese momento: no te siguen mientras trabajas.

1. Permite el uso de la **ubicación** si el celular lo pide y mantén el GPS encendido.
2. Espera unos segundos a que el celular fije su posición.
3. Verás si estás **dentro del radio** del restaurante, **fuera del radio** o con **precisión insuficiente**.

| Situación | Qué hacer |
|---|---|
| El GPS está apagado, no diste permiso o se agotó el tiempo | **No se registra nada.** Enciende el GPS o concede el permiso (la pantalla te lleva a los ajustes) y pulsa **Reintentar**. |
| Precisión insuficiente (mala señal o ubicación aproximada) | Pulsa **Reintentar** sin volver a escanear (mientras el QR siga vigente) o **Registrar como pendiente de revisión**; la administración lo revisará. |
| Fuera del radio | La asistencia se registra con ese estado y la administración puede verlo. |

> Si el restaurante todavía no tiene configurada su ubicación, la asistencia se registra sin ubicación.

### 5.5 Mi asistencia ✅

**Quién:** todos los roles.

1. Entra a **Mi asistencia**.
2. Arriba ves si tienes **Jornada en curso** o **Sin jornada abierta**, y tu turno (nombre y horas) si la administración te asignó uno.
3. Si aún no registraste entrada, el aviso dice: «Registra tu entrada para acceder a tus módulos de trabajo.»
4. Abajo ves **Mi historial** (tus entradas y salidas, con «en curso» si la jornada sigue abierta) y **Mis solicitudes**.

### 5.6 Pedir una corrección de asistencia ✅

Úsala si olvidaste escanear, o el sistema registró mal tu entrada o salida.

1. En **Mi asistencia** presiona **Solicitar corrección**.
2. Elige la **Fecha**.
3. En **Qué corregir** elige **Entrada**, **Salida** o **Entrada y salida**.
4. En **Motivo** explica qué pasó.
5. Presiona **Enviar**.
6. **Resultado:** aparece «Solicitud enviada.» y la ves en **Mis solicitudes**. Cuando la administración la responda, verás su **Respuesta**.

> Pedir la corrección **no cambia** tu asistencia por sí sola: la administración debe aprobarla (7.13).

---

## 6. Guía por rol

### 6.1 Mesero

**Pantallas de tu menú (con entrada registrada):** Mesero · Utensilios · Mesas · Pedidos · Reservaciones · Mi asistencia · Escanear asistencia.

**Sin entrada registrada** solo ves: Mi asistencia y Escanear asistencia.

**Qué puedes hacer**

| Tarea | Dónde | Procedimiento |
|---|---|---|
| Ver mesas libres y ocupadas | **Mesero** (pestaña **Mesas**) o **Mesas** | 7.2 |
| Abrir un pedido en una mesa libre | Botón **Abrir pedido** | 7.3.1 |
| Agregar, editar o retirar platos de **tus** pedidos | Detalle del pedido | 7.3.2 a 7.3.4 |
| Registrar el pedido para que pase a Cocina | **Registrar pedido** | 7.3.5 |
| Cancelar tu pedido | **Cancelar pedido** | 7.3.6 |
| Marcar entregado un pedido que Cocina dejó listo | **Marcar entregado** | 7.3.7 |
| Crear y gestionar reservaciones | **Reservaciones** | 7.4 |
| Entregar utensilios y registrar pérdidas o daños | **Utensilios** | 7.9 |

**Lo que NO puedes hacer:** crear o editar mesas, ver pedidos de otros meseros (en **Mis pedidos** y **Pedidos** solo ves los tuyos), cobrar, ver costos, ver reportes, ni administrar la carta.

**Tu rutina:** 1) registra tu entrada (sección 5.4); 2) revisa **Reservaciones** del día; 3) abre pedidos, regístralos y entrega cuando Cocina marque **Listo**; 4) al final registra tu salida.

### 6.2 Cocina

**Pantallas de tu menú (con entrada registrada):** Cocina · Insumos · Pedidos · Mi asistencia · Escanear asistencia.

**Qué puedes hacer**

| Tarea | Dónde | Procedimiento |
|---|---|---|
| Ver los pedidos por preparar | **Cocina** | 7.5 |
| Empezar a preparar y marcar **Listo** | Tarjeta del pedido | 7.5 |
| Consultar y mover el stock de insumos | **Insumos** | 7.7 |
| Crear insumos nuevos y editarlos | **Insumos** | 7.7 |
| Consultar las recetas | **Insumos → Recetas** | 7.7.5 |
| Consultar pedidos | **Pedidos** (solo lectura) | 7.3 |

**Lo que NO puedes hacer:** ver ni fijar **costos**, guardar o editar recetas (las administra la administración), comprar, abrir pedidos, cobrar.

**Importante:** al marcar un pedido como **Listo**, el sistema **descuenta de los insumos** lo que indica la receta de cada plato. Si falta stock, el sistema **no te deja** marcar Listo y avisa qué insumo falta (ver 7.5.3).

### 6.3 Cajero

**Pantallas de tu menú (con entrada registrada):** Caja · Mesas · Pedidos · Reservaciones · Mi asistencia · Generar QR · Escanear asistencia.

**Qué puedes hacer**

| Tarea | Dónde | Procedimiento |
|---|---|---|
| Abrir la caja con el fondo inicial | **Caja → Caja** | 7.6.1 |
| Cobrar pedidos entregados | **Caja → Cobrar** | 7.6.2 |
| Registrar ingresos y egresos de caja | **Caja → Caja** | 7.6.3 |
| Cerrar la caja con el conteo de efectivo | **Caja → Caja** | 7.6.5 |
| Ver ventas del día y cajas anteriores | **Caja → Ventas / Historial** | 7.6.4 y 7.6.6 |
| Mostrar el QR de asistencia al personal | **Generar QR** | 5.3 |
| Consultar mesas, pedidos y reservaciones | Mesas, Pedidos, Reservaciones | 7.2, 7.3, 7.4 |

**Lo que NO puedes hacer:** abrir pedidos, crear o gestionar reservaciones (solo las ves), anular un cobro, ver costos ni reportes.

**Detalle de cierre:** solo **quien abrió la caja** o un **Administrador/Superadministrador** puede cerrarla.

### 6.4 Administrador

**Pantallas de tu menú:** Dashboard · Mesero · Cocina · Caja · Insumos · Compras · Utensilios · Usuarios · Mesas · Carta · Pedidos · Reservaciones · Reportes · Asistencia · Mi asistencia · Generar QR.

No necesitas registrar entrada.

| Área | Qué haces | Procedimiento |
|---|---|---|
| Carta | Crear y editar categorías y platos, fotos, disponibilidad | 7.1 |
| Mesas | Crear y editar mesas | 7.2 |
| Pedidos y Mesero | Abrir y gestionar pedidos de cualquier mesa | 7.3 |
| Reservaciones | Crear y gestionar | 7.4 |
| Cocina | Supervisar; puedes **forzar «Listo»** si falta stock | 7.5.3 |
| Caja | Todo lo de Cajero; cierras cualquier caja | 7.6 |
| Insumos | Movimientos, **costos**, **recetas** | 7.7 |
| Compras | Proveedores, compras, recepción | 7.8 |
| Utensilios | Catálogo, costos, altas y ajustes | 7.9 |
| Reportes | Ventas, platos, asistencia, inventario | 7.10 |
| Usuarios | Registrar y administrar al personal **operativo** (Mesero, Cocina, Cajero) | 7.12 |
| Asistencia | Hoy, historial, horarios y correcciones | 7.13 |

**Lo que NO puedes hacer:** crear ni administrar a otros Administradores, ver Roles y permisos, Restricciones o Auditoría (son del Superadministrador), ni registrar tu propia entrada por QR. Puedes regularizar marcaciones **solo si el Superadministrador te lo autorizó**.

### 6.5 Superadministrador

**Pantallas de tu menú:** las del Administrador, más **Roles y permisos**, **Restricciones** y **Auditoría**. Orden del menú: Dashboard · Mesero · Cocina · Caja · Insumos · Compras · Utensilios · Usuarios · Roles y permisos · Mesas · Carta · Pedidos · Reservaciones · Reportes · Asistencia · Mi asistencia · Generar QR · Restricciones · Auditoría.

Además de lo del Administrador:

| Tarea | Procedimiento |
|---|---|
| Registrar y administrar **Administradores** | 7.12 |
| Autorizar a un Administrador a regularizar marcaciones | 7.12.5 |
| Ver los motivos confidenciales de suspensiones y bajas | 7.12.4 |
| Registrar y levantar **restricciones de recontratación** | 7.14 |
| Consultar la matriz de **Roles y permisos** | 7.15 |
| Revisar la **Auditoría** | 7.16 |
| Regularizar marcaciones de cualquier trabajador | 7.13 |

> No se puede crear un Superadministrador desde la aplicación.

---

## 7. Procedimientos por módulo

### 7.1 Carta

#### 7.1.1 Carta pública 🟡 Parcial

- Es la carta que ve un visitante **sin iniciar sesión**. Solo se muestra así en la versión **web**; en el celular y en Windows el visitante llega directo al inicio de sesión.
- Muestra **Nuestra Carta**, filtros por categoría (**Todos** y cada categoría), y cada plato con su foto, precio (**S/**) y etiqueta **Disponible** o **No disponible**.
- Al tocar un plato se abre su ficha con foto grande, descripción, precio y disponibilidad. Para volver presiona **Cerrar**.
- Los platos agotados aparecen al final de su categoría, atenuados.
- Una categoría **inactiva** no se muestra (ni sus platos).
- ⏳ No se puede pedir ni reservar desde la carta pública.

#### 7.1.2 Administración de la carta ✅

**Quién:** Administrador y Superadministrador. Menú **Carta**.

![Administración de la carta](manual_imagenes/09_carta_administracion.png)

**Crear una categoría**

1. Presiona **Nueva categoría**.
2. Escribe el **Nombre** de la categoría (por ejemplo «Platos de fondo»). Es el único dato que se pide.
3. Deja activado **Categoría activa**.
4. Presiona **Guardar**.
5. **Resultado:** la categoría aparece en la lista **Categorías** con «Activa · N platos».

**Crear un plato**

1. Primero debe existir al menos una categoría (si no, la pantalla dice «Crea una categoría antes de agregar platos.»).
2. Presiona **Nuevo plato**.
3. Completa **Nombre**, **Descripción** (obligatoria), elige la **Categoría**, y escribe el **Precio (S/)** (mayor que cero).
4. Para poner una foto presiona **Elegir foto** y selecciona una imagen JPG, PNG o WebP. La aplicación la reduce sola (máximo 100 KB). Verás «Procesando...» mientras lo hace. Con **Quitar foto** la sacas. Alternativamente puedes pegar una **URL HTTPS de la imagen**; si hay foto y URL, se usa la foto.
5. Deja activado **Disponible** si hay que venderlo.
6. Presiona **Guardar**.
7. **Resultado:** el plato aparece en **Platos** con su precio y «Disponible».

**Editar o desactivar**

1. En la lista, presiona el lápiz (**Editar categoría** o **Editar plato**).
2. Cambia lo que necesites. Para quitar un plato de la venta, apaga **Disponible**.
3. Presiona **Guardar**.

> ⚠️ **Al desactivar una categoría se ocultan todos sus platos** de la carta pública. Los platos conservan su categoría y reaparecen cuando reactivas la categoría.

> Los platos **no se pueden eliminar**: se desactivan.

**Errores frecuentes**

| Mensaje | Qué hacer |
|---|---|
| «Este campo es obligatorio.» | Completa el campo. |
| «Ingresa un precio mayor que cero y hasta S/ 1000000.» | Corrige el precio. |
| «No se pudo leer la imagen. Usa una foto JPG, PNG o WebP.» | Elige otra foto. |
| «No se pudo reducir la foto lo suficiente. Elige otra más simple.» | Usa una foto menos pesada o más simple. |
| «Ingresa una URL HTTPS de imagen (máximo 2048 caracteres).» | La URL debe empezar con `https://`. |

Si la foto falla pero el plato ya se guardó, el plato queda guardado: presiona **Guardar** otra vez para reintentar la foto.

#### 7.1.3 Aviso «carta guardada» (sin conexión) ✅

La carta (categorías y platos) se guarda en el propio dispositivo cada vez que se abre con conexión. Si después no hay internet, la aplicación **muestra la última carta guardada** en lugar de quedarse cargando o dar error.

**Cuándo aparece.** Una franja de aviso encima de la carta, en la **carta pública** y en la **administración de la carta**, mientras lo que ves es la copia guardada y todavía no se ha confirmado con el servidor:

- **«Mostrando la carta guardada el [fecha]. Se actualizará al recuperar la conexión.»** La copia es reciente (menos de 24 horas desde la última vez que se confirmó con el servidor). Los platos y precios son, con mucha probabilidad, los vigentes.
- **«Carta guardada el [fecha]: puede estar desactualizada. Se actualizará al recuperar la conexión.»** (franja de color de advertencia). La copia tiene **más de 24 horas**. Puede haber platos nuevos, precios cambiados o platos agotados que aquí no aparecen.

**Qué significa la fecha.** Es el momento (hora de Lima) en que el dispositivo confirmó la carta con el servidor por última vez. No es la fecha de los platos.

**Cómo interpretarlo.**
- Si **no ves ninguna franja**, la carta viene del servidor y está al día.
- Con la franja normal, puedes consultar la carta con confianza; ante una duda de precio o disponibilidad, confírmala con Cocina o con un administrador.
- Con la franja de «puede estar desactualizada», **no la uses para informar precios ni disponibilidad a un cliente** hasta que se actualice.
- Al recuperar la conexión, la carta **se actualiza sola** y la franja desaparece; no hay que hacer nada. Si no desaparece, revisa la conexión a internet y reabre la pantalla.

**Qué no hace.**
- **No guarda cambios sin conexión:** crear o editar categorías y platos requiere conexión. Si no hay, el guardado no se completa; intenta de nuevo cuando vuelva internet.
- **Solo la carta** se guarda en el dispositivo. Pedidos, caja, inventario y reservaciones siguen necesitando conexión.
- **Las fotos de los platos** no forman parte de la copia guardada: sin conexión puede verse el marcador de «imagen no disponible» en lugar de la foto.
- Si es la primera vez que se abre la aplicación y no hay conexión, no hay copia que mostrar y aparece el mensaje de error habitual con el botón **Reintentar**.
- Si el dispositivo no puede guardar la copia (poco espacio, por ejemplo), la carta se ve igual con conexión; solo se pierde la ayuda sin conexión.

### 7.1.9 Buscar y recorrer los platos ✅ (nuevo)

En **Carta › Administración de la carta** (y en **Insumos › Recetas**) la lista de platos se muestra de **20 en 20**.

- **Buscar:** escribe el nombre en la barra de búsqueda; no importan las mayúsculas ni las tildes («bufalo» encuentra «BÚFALO»). La lista se filtra medio segundo después de dejar de escribir y vuelve a la página 1. La **x** borra la búsqueda. Si no hay coincidencias verás «No se encontraron platos para '…'».
- **Categoría (Carta):** elige una en el desplegable o toca su tarjeta en la lista de categorías; tócala otra vez para volver a todas.
- **Recetas:** los botones **Todas / Con receta / Sin receta** filtran los platos.
- **Páginas:** al pie, flechas, números de página y el resumen «Mostrando 21-40 de 57».
- Tu búsqueda, filtro y página se **conservan** al editar un plato o una receta y al volver a la pantalla.

### 7.1.10 Eliminar registros ✅ (nuevo)

Solo Administrador y Superadministrador ven el ícono de papelera junto al de editar (carta, mesas, insumos, proveedores, compras, recetas y utensilios). Pide confirmación y avisa el resultado. Si el registro tiene historial se oculta pero el historial se conserva; si no, se borra. Una categoría con platos no se puede eliminar (se indica cuántos tiene) y una mesa ocupada o unida tampoco. Cada eliminación queda en la auditoría.

### 7.2 Mesas

**Quién ve:** Mesero, Cajero, Administrador y Superadministrador (menú **Mesas**; el Mesero también las ve en la pestaña **Mesas** de su pantalla **Mesero**). Cocina no tiene esta pantalla.

![Pantalla de mesas](manual_imagenes/08_mesas.png)

**Cómo leer las mesas**

| Color | Significa |
|---|---|
| Verde — **Libre** | Se puede abrir un pedido. |
| Rojo — **Ocupada** | Tiene un pedido activo. |
| Gris — **Inactiva** | No se usa. |

Cada mosaico muestra **Mesa N**, cuántas **personas** caben, su estado y, si tiene una reservación hoy, **Reservada HH:mm · nombre del cliente**.

#### 7.2.1 Crear una mesa ✅

**Quién:** Administrador y Superadministrador.

1. En **Mesas**, presiona **Nueva mesa**.
2. En **Número único de mesa** escribe un número del 1 al 9999, **sin ceros al inicio** (por ejemplo `5`, no `05`).
3. En **Capacidad** escribe cuántas personas caben (de 1 a 50).
4. Deja **Mesa activa** encendido.
5. Presiona **Guardar**.
6. **Resultado:** aparece la nueva mesa en verde, **Libre**.

**Errores:** «Número entre 1 y 9999, sin ceros iniciales.» · «Capacidad entre 1 y 50.» · si el número ya existe, el sistema lo rechaza.

#### 7.2.2 Editar o desactivar una mesa ✅

1. En el mosaico de la mesa presiona **Editar mesa**.
2. Puedes cambiar la **Capacidad** y el interruptor **Mesa activa**. El **número no se puede cambiar**.
3. Presiona **Guardar**.

> ⚠️ **No puedes desactivar una mesa ocupada.** Verás: «No se puede desactivar mientras tenga un pedido activo.»

#### 7.2.3 Unir y separar mesas ✅

**Quién:** quienes pueden operar las mesas (Mesero, Administrador y Superadministrador).

1. Presiona **Unir mesas**.
2. Elige de **2 a 4 mesas** que estén **libres, activas y sin grupo**. La de menor número es la **principal**.
3. Confirma. Las mesas del grupo se ven en **azul**: «Grupo: 1 + 2 + 3» y «Unida a la mesa 1».
4. Para atender al grupo usa **Abrir pedido del grupo** desde cualquiera de sus mesas: habrá **un solo pedido y una sola cuenta**, que se cobra una vez.
5. Al **cobrar o cancelar** el pedido, las mesas quedan libres y el grupo se separa solo.
6. Para deshacer un grupo que no se llegó a usar, presiona **Separar mesas** (solo con el grupo libre).

> ⚠️ No puedes unir una mesa que tiene un pedido activo: primero cóbralo o cancélalo. Las mesas unidas no se pueden desactivar ni abrirles un pedido propio. Una **reservación** de una mesa unida se sienta desde la mesa **principal**.

### 7.3 Pedidos

**Quién:** el **Mesero** (sus propios pedidos), el **Administrador** y el **Superadministrador** (todos) abren y gestionan. **Cocina** y **Cajero** solo consultan.

**Vida de un pedido**

| Estado | Qué significa |
|---|---|
| **Abierto** | Se está armando; se puede editar. |
| **Registrado** | Ya se envió a Cocina; **ya no se edita**. |
| **Pagado** | Caja lo cobró; la mesa quedó libre. |
| **Cancelado** | Se canceló con motivo; la mesa quedó libre. |

Una vez **Registrado**, Cocina lo lleva por: **Pendiente → En preparación → Listo → Entregado**.

**Dónde ver los pedidos:** menú **Pedidos** (o la pestaña **Mis pedidos** de la pantalla **Mesero**). Cada tarjeta muestra la mesa, los productos, el responsable, el estado de cocina y una etiqueta de estado. **Toca una tarjeta** para ver el detalle. El Mesero solo ve los suyos.

#### 7.3.1 Abrir un pedido ✅

1. Ve a **Mesas** (o a la pestaña **Mesas** de **Mesero**).
2. En una mesa **verde (Libre)** presiona **Abrir pedido**.
3. **Resultado:** se abre la ventana **Detalle del pedido** con «Aún no hay productos en este pedido.» La mesa pasa a **Ocupada**.

Solo las mesas activas y libres muestran el botón.

#### 7.3.2 Agregar un plato ✅

1. En **Detalle del pedido** presiona **Añadir plato**.
2. En **Plato** elige de la lista (solo salen platos **disponibles** de categorías **activas**). Si no hay, dice «No hay platos disponibles en categorías activas.»
3. En **Cantidad** escribe un número del 1 al 99.
4. En **Observaciones (opcional)** escribe indicaciones para Cocina (por ejemplo «sin ají»; máximo 500 caracteres).
5. Presiona **Guardar**.
6. **Resultado:** el plato aparece con su cantidad, precio, observaciones y subtotal; abajo se actualiza el **Total**.

Si no eliges plato verás «Selecciona un plato disponible.»

#### 7.3.3 Editar un plato del pedido ✅

1. En el plato presiona **Editar**.
2. Cambia **Cantidad** u **Observaciones**.
3. Presiona **Guardar**.

#### 7.3.4 Retirar un plato ✅

1. En el plato presiona **Retirar**.
2. Confirma en «¿Retirar …?» con **Confirmar** (o **Volver** para dejarlo).

Estas tres acciones (añadir, editar, retirar) solo están disponibles mientras el pedido está **Abierto**, y solo para el **mesero responsable** o la administración. Si ya no se puede editar, la ventana dice «Este pedido ya no admite cambios.»

#### 7.3.5 Registrar el pedido (enviarlo a Cocina) ✅

1. Revisa los platos y el **Total**.
2. Presiona **Registrar pedido**. (Está desactivado si el pedido no tiene platos.)
3. Aparece «¿Registrar el pedido? Ya no podrás editarlo.» Presiona **Confirmar**.
4. **Resultado:** el estado pasa a **Registrado** y Cocina lo ve como **Pendiente**.

> ⚠️ **Después de registrar ya no puedes cambiar el pedido.** Revisa bien antes de confirmar.

#### 7.3.6 Cancelar un pedido ✅

Solo mientras el pedido está **Abierto**.

1. En **Detalle del pedido** presiona **Cancelar pedido**.
2. En «¿Cancelar el pedido y liberar la mesa?» escribe el **Motivo de la cancelación** (de 3 a 200 caracteres).
3. Presiona **Cancelar pedido** (o **Volver**).
4. **Resultado:** el pedido queda **Cancelado**, la mesa se libera y el detalle muestra «Motivo de cancelación».

#### 7.3.7 Marcar entregado ✅

1. Cuando Cocina marca **Listo**, en el detalle del pedido aparece **Marcar entregado** (para el mesero responsable o la administración).
2. Llévalo a la mesa y presiona **Marcar entregado**.
3. **Resultado:** el pedido pasa a **Entregado** y **Caja** ya puede cobrarlo.

#### 7.3.8 Pedido sin mesa y «Para llevar» ✅

**Quién:** Mesero, Cajero, Administrador y Superadministrador (Cocina no). El Cajero nunca abre pedidos de mesa.

1. En **Pedidos** presiona **Pedido sin mesa** o **Para llevar**.
2. Se abre **Añadir plato**: elige el plato y la cantidad y presiona **Guardar**. El pedido se crea al guardar el primer plato; si cancelas, no se crea nada.
3. Agrega los demás platos, **regístralo** (pasa a Cocina como cualquier otro pedido) y **márcalo entregado**. Lo puede entregar quien lo creó (también el Cajero) o la administración.
4. **Caja** lo cobra sin pedir mesa. En las listas aparece como «Para llevar» o «Pedido sin mesa» en lugar de «Mesa N».

Estos pedidos **no ocupan ni liberan ninguna mesa**.

#### 7.3.9 Colaborar en el pedido de otro mesero ✅

**Quién:** Mesero.

1. En una mesa **ocupada** por otro mesero verás **Pedido de otro mesero** y el botón **Colaborar**. Púlsalo.
2. Se abre el pedido: puedes **agregar platos** y **editar o retirar solo los que tú agregaste**.
3. El responsable del pedido **no cambia**. El detalle muestra «Agregado por … · hora» y «Colaboran: …».

> Solo se puede colaborar mientras el pedido está **abierto**. Si ya fue registrado verás: «ya fue registrado, ya no está activo o ya colaboras en él».

> **Al cancelar un pedido ya entregado** (solo Administrador o Superadministrador) el sistema avisa que se pierde el registro de la venta y que el **stock no se repone solo**: corrígelo con un **Ajuste** o una merma en Insumos.

**Errores frecuentes**

| Situación | Qué hacer |
|---|---|
| No aparece **Abrir pedido** | La mesa está ocupada o inactiva, o tu rol no abre pedidos. |
| No aparecen **Añadir plato** / **Registrar pedido** | El pedido ya fue registrado, o no eres el mesero responsable. |
| «El pedido no existe.» | Cierra la ventana y recarga la lista. |
| «Cantidad entre 1 y 99.» | Corrige la cantidad. |
| «Indica el motivo (3 a 200 caracteres).» | Completa el motivo de cancelación. |
| «No tienes permisos para realizar esta acción.» | Tu rol no puede hacerlo, o no tienes la jornada abierta. |

Si una pantalla no carga, presiona **Reintentar**.

### 7.4 Reservaciones

**Quién gestiona:** Mesero, Administrador y Superadministrador. **Cajero** solo consulta. Menú **Reservaciones**. Sin captura.

**Reglas que debes conocer**

- Cada reservación **ocupa la mesa 2 horas**.
- Debe ser en una **fecha y hora futuras** (hora de Lima).
- El número de personas no puede superar la **capacidad** de la mesa.
- No se puede reservar una mesa en un horario que choca con otra reservación (te dice «La mesa N ya está reservada a las HH:mm…»).

**Estados**

| Estado | Significado |
|---|---|
| **Pendiente** | Recién creada. |
| **Confirmada** | Confirmada con el cliente. |
| **Cumplida** | El cliente llegó y se abrió su pedido. |
| **Cancelada** | Cancelada con motivo. |
| **No asistió** | Pasada la hora, el cliente no llegó. |

Las reservaciones **Cumplida**, **Cancelada** y **No asistió** ya no cambian.

#### 7.4.1 Ver reservaciones ✅

En la pantalla usa los filtros **Hoy**, **Próximas** e **Historial**. Cada tarjeta muestra la mesa, fecha y hora, cliente, personas, teléfono, notas y quién la registró.

#### 7.4.2 Crear una reservación ✅

1. Presiona **Nueva reservación**.
2. Elige la **Mesa** (aparece con su capacidad).
3. Escribe el **Nombre del cliente** (2 a 80 caracteres).
4. Escribe el **Teléfono** (7 a 20 dígitos; puede llevar `+` y espacios).
5. Escribe el **Número de personas** (1 a 50).
6. Elige la **fecha** y presiona **Elegir hora**.
7. Si quieres, agrega **Notas (opcional)** (hasta 300 caracteres).
8. Presiona **Guardar**.
9. **Resultado:** la reservación aparece **Pendiente**. La mesa mostrará «Reservada HH:mm» el día de la reserva.

#### 7.4.3 Confirmar, editar, sentar, cancelar ✅

Todo se hace desde la tarjeta de la reservación (mientras esté Pendiente o Confirmada):

| Botón | Cuándo | Qué hace |
|---|---|---|
| **Confirmar** | Pendiente | Pasa a Confirmada. |
| **Editar** | Pendiente o Confirmada | Abre el formulario para cambiar datos. |
| **Sentar y abrir pedido** | Confirmada | Abre el pedido de la mesa, deja la reservación **Cumplida** y muestra el detalle del pedido. |
| **No asistió** | Solo pasada la hora | Marca que el cliente no llegó. |
| **Cancelar** | Pendiente o Confirmada | Pide un **Motivo** y cancela. |

Si la reservación tiene pedido, aparece **Ver pedido**.

**Errores frecuentes**

| Mensaje | Qué hacer |
|---|---|
| «Elige la mesa y la hora.» | Completa mesa, fecha y hora. |
| «La reservación debe ser en una fecha y hora futuras.» | Elige una hora que aún no pasó. |
| «La mesa N es para X personas como máximo.» | Reduce las personas o elige otra mesa. |
| «Confirma la reservación antes de sentar a los clientes.» | Presiona primero **Confirmar**. |
| «Solo se marca «No asistió» pasada la hora.» | Espera a que pase la hora de la reservación. |
| Si la mesa está ocupada al sentar | El pedido no se abre y la reservación sigue Confirmada: libera la mesa y vuelve a intentar. |

### 7.5 Cocina

**Quién:** Cocina (prepara y marca listo), Administrador y Superadministrador (supervisan). Menú **Cocina**. Requiere jornada abierta (Cocina).

![Pantalla de Cocina](manual_imagenes/06_cocina.png)

#### 7.5.1 Entender la pantalla ✅

- Verás tres columnas: **Pendiente**, **En preparación** y **Listo**, cada una con la cantidad de pedidos.
- En pantallas angostas (celular) ves una columna a la vez y cambias con los botones **Pendiente (N)**, **En preparación (N)** y **Listo (N)**.
- Los pedidos se ordenan **del más antiguo al más reciente**.
- Cada **tarjeta** muestra: **Mesa N**, los **minutos** que lleva esperando, el mesero y la hora de registro, y los platos con su cantidad y observaciones (marcadas con ↳).
- **Colores de urgencia:** borde amarillo desde los **15 minutos** (atención) y rojo desde los **30 minutos** (atrasado).
- Solo aparecen pedidos **Registrados** (los pedidos abiertos aún no llegan a Cocina). Si no hay, dice «Sin pedidos aquí.»

#### 7.5.2 Preparar un pedido ✅

1. En la columna **Pendiente**, revisa la tarjeta y presiona **Empezar a preparar**.
2. **Resultado:** la tarjeta pasa a **En preparación**.
3. Cuando esté terminado, presiona **Marcar listo**.
4. **Resultado:** la tarjeta pasa a **Listo** y el sistema **descuenta los insumos** según la receta de cada plato.
5. En la columna **Listo** la tarjeta dice «Listo: espera al mesero.» El mesero lo entrega (7.3.7).

Solo se puede avanzar **un paso a la vez**; no se retrocede.

#### 7.5.3 Si falta stock al marcar «Listo» ✅

- **Cocina:** el pedido **no pasa a Listo** y ves un mensaje como «No hay stock suficiente: «Arroz» necesita 2 kg y hay 1 kg.» **Avisa a la administración** para que reponga el insumo (7.7) o decida.
- **Administrador / Superadministrador:** aparece la ventana **Falta stock** con la lista de faltantes. Puedes escribir un **Motivo** (de 10 a 200 caracteres) y presionar **Forzar «Listo»**. Se descuenta **solo lo disponible** (el stock nunca queda negativo) y la excepción queda registrada con tu nombre, el motivo y los faltantes.

#### 7.5.4 Otros avisos ✅

- Los platos **sin receta** no descuentan insumos.
- Si un pedido usa **más de 8 insumos distintos**, no se puede descontar de una vez: «El pedido usa más de 8 insumos distintos… Avisa a la administración.»
- ⏳ No hay aviso sonoro ni impresión de tickets.

### 7.6 Caja

**Quién:** Cajero, Administrador y Superadministrador. Menú **Caja**. Cajero requiere jornada abierta.

La pantalla tiene cuatro secciones (a la izquierda en pantalla grande; abajo en celular): **Cobrar**, **Caja**, **Ventas** e **Historial**. Un letrero indica si la **Caja abierta** o **Caja cerrada**.

![Caja: pantalla Cobrar](manual_imagenes/02_caja_cobrar.png)

**Regla de oro:** solo se puede cobrar con la **caja abierta**, y solo pedidos **Registrados** que ya fueron **Entregados** en la mesa.

#### 7.6.1 Abrir la caja ✅

1. Entra a **Caja → Caja**. Si está cerrada dice: «La caja está cerrada. Ábrela con el efectivo del fondo inicial.»
2. En **Fondo inicial en efectivo (S/)** escribe el dinero con el que empiezas (por ejemplo `100.00`).
3. Presiona **Abrir caja**.
4. **Resultado:** el letrero pasa a **Caja abierta** y verás un resumen: Fondo inicial, Ventas en efectivo, Tarjeta / Yape / Plin, Ingresos, Egresos y **Efectivo esperado**.

Solo puede haber **una caja abierta a la vez**.

**Errores:** «Indica el fondo inicial, p. ej. 100.00.» · «El fondo inicial no es válido.»

#### 7.6.2 Cobrar un pedido ✅

1. Entra a **Caja → Cobrar**. Si no hay nada, dice «No hay pedidos entregados por cobrar.»
2. Cada pedido entregado aparece con su mesa, platos, quién atendió y el total. Los pedidos que aún no se entregaron aparecen abajo en **Aún no entregados** (toca para ver el detalle).
3. Presiona **Cobrar** en el pedido.
4. Se abre **Cobrar · Mesa N**, con la lista de platos y el **Total**.
5. Elige el método de pago: **Efectivo**, **Tarjeta**, **Yape** o **Plin**.
6. Si es **Efectivo**, escribe el **Efectivo recibido (S/)**. Debajo ves el **Vuelto**, o «Falta S/ …» si no alcanza.
7. Presiona **Confirmar cobro**.
8. **Resultado:** aparece «Mesa N cobrada y liberada.» (con el vuelto si fue efectivo). El pedido queda **Pagado** y la mesa **Libre**. Todo se guarda a la vez: si falla, no queda cobrado a medias.

**Errores frecuentes**

| Mensaje | Qué hacer |
|---|---|
| «La caja está cerrada: ábrela para cobrar.» | Presiona **Ir a Caja** y ábrela. |
| «Abre la caja antes de cobrar.» | Igual. |
| «Indica el efectivo recibido, p. ej. 50.00.» | Escribe lo que entregó el cliente. |
| «El efectivo recibido no alcanza para el total.» | Pide el monto completo. |
| «Este pedido ya fue cobrado.» | Otra persona ya lo cobró; actualiza la lista. |
| «Solo se cobran pedidos registrados y ya entregados en la mesa.» | Espera que el mesero marque **Entregado**. |

> ⚠️ **No hay forma de anular o devolver un cobro desde la aplicación.** Revisa el total y el método antes de presionar **Confirmar cobro**. Si te equivocas, avisa a la administración (ver sección 10).

#### 7.6.3 Registrar un ingreso o un egreso de caja ✅

Para dinero que entra o sale de la caja fuera de las ventas (por ejemplo, un pago a un proveedor).

1. En **Caja → Caja** (con la caja abierta) presiona **Registrar ingreso** o **Registrar egreso**.
2. Escribe el **Monto (S/)**, mayor que cero.
3. Escribe el **Concepto** (de 3 a 120 caracteres), por ejemplo «Compra de hielo».
4. Presiona **Guardar**.
5. **Resultado:** el movimiento aparece en **Movimientos de la caja**, con quién lo hizo y la hora, y el **Efectivo esperado** se actualiza.

Los movimientos no se pueden editar ni borrar.

#### 7.6.4 Ver las ventas ✅

1. Entra a **Caja → Ventas**.
2. Elige el periodo: **Hoy**, **Caja actual** o **Todas**.
3. Verás el **Total vendido**, el número de **Ventas**, el desglose por método de pago y la lista de cobros (mesa, monto, método, quién cobró, hora y vuelto).

#### 7.6.5 Cerrar la caja ✅

Al terminar el turno de caja.

1. En **Caja → Caja** presiona **Cerrar caja**. (Solo puede quien **abrió** la caja, o un Administrador/Superadministrador.)
2. Se muestra el resumen: Fondo inicial, Ventas en efectivo, Ingresos, Egresos y **Efectivo esperado**, además de las ventas con tarjeta/Yape/Plin.
3. **Cuenta el dinero** que hay realmente en la caja y escríbelo en **Efectivo contado (S/)**.
4. El sistema te dice: **Cuadra exactamente**, **Sobran S/ …** o **Faltan S/ …**.
5. Si hay diferencia, el campo **Motivo de la diferencia (obligatorio)** debe completarse. Si cuadra, **Notas (opcional)**.
6. Presiona **Cerrar caja**.
7. **Resultado:** la caja queda cerrada y pasa al **Historial**. Para cobrar otra vez hay que abrir una caja nueva.

**Errores:** «Indica el efectivo contado, p. ej. 350.00.» · «Hay diferencia entre lo contado y lo esperado: explica el motivo.»

#### 7.6.6 Historial de cajas ✅

En **Caja → Historial** verás las últimas 60 cajas: quién la abrió y cuándo, si está **Abierta**, y de las cerradas el estado **Cuadra / Sobran / Faltan**, el resumen (fondo, efectivo, otros, ingresos, egresos, número de ventas), el esperado, el contado y la nota. Las cajas cerradas **no se modifican**.

### 7.6.9 Cobrar con varios métodos y pedir comprobante ✅ (nuevo)

**Quién:** Cajero, Admin y Superadmin, con la caja abierta.

1. En **Caja › Cobrar**, pulsa **Cobrar** en el pedido entregado.
2. Elige el método: **Efectivo, Tarjeta, Yape, Plin** o **Mixto**.
   - **Efectivo:** escribe lo que entrega el cliente; verás el vuelto o lo que falta.
   - **Mixto:** reparte el total entre dos a cuatro métodos. Ejemplo: total S/ 50 → Yape S/ 30 y Efectivo S/ 20. Con **Agregar método** añades otro; con el basurero lo quitas (mínimo dos); con la flecha hacia abajo se completa el importe con lo que falta.
   - El indicador dice **Falta S/ X**, **Excede S/ X** o **Pago completo**. **Confirmar cobro** solo se activa cuando la suma es exactamente el total. No se aceptan importes vacíos, en cero ni negativos.
   - Si en un pago mixto hay efectivo y el cliente entrega más, escribe el «Efectivo recibido» para ver el vuelto (vacío = justo).
3. **Comprobante** (opcional): «Sin comprobante», **Boleta** o **Factura**.
   - Boleta: DNI y nombre del cliente, ambos opcionales (si pones DNI, debe tener 8 dígitos).
   - Factura: **RUC**, **razón social** y **dirección fiscal**, obligatorios. El RUC se valida (11 dígitos y dígito verificador); eso **no** confirma que exista en la SUNAT.
4. Pulsa **Confirmar cobro**. Si falla, el diálogo queda abierto con el motivo y la mesa sigue ocupada. Un pedido no se puede cobrar dos veces.

> ⚠️ **Emisión electrónica pendiente.** El sistema **no emite** boletas ni facturas electrónicas: solo guarda la solicitud con los datos del cliente, marcada **«Pendiente de emisión»**. No hay número, serie, QR ni PDF; el comprobante oficial debe emitirse por el medio autorizado que use el restaurante.
>
> ⏳ **Propinas pendientes.** Todavía no se registran propinas; no afectan ventas ni reportes.

**Ventas, Historial y Reportes** reparten cada pago mixto en su método: S/ 30 en Yape y S/ 20 en Efectivo suman S/ 50 vendidos (no se cuenta un ingreso extra por «mixto»). Verás el total por método con su cantidad de operaciones, las operaciones mixtas, el desglose de cada una y los **comprobantes solicitados (pendientes de emisión)**. Los pagos anteriores se muestran igual que antes.

### 7.7 Insumos

**Quién:** Cocina, Administrador y Superadministrador. Menú **Insumos**. Cocina requiere jornada abierta.

Tiene tres pestañas: **Insumos**, **Movimientos** y **Recetas**.

![Pantalla de Insumos](manual_imagenes/07_insumos.png)

**Idea clave:** **el stock solo cambia con un movimiento** (entrada, salida, merma, ajuste, compra o consumo). No existe «editar el stock» directamente.

**Unidades:** `kg`, `g`, `l`, `ml`, `und`. Las cantidades pueden tener hasta **3 decimales** (por ejemplo `1.5`).

#### 7.7.1 Ver el stock ✅

1. En la pestaña **Insumos** verás una tarjeta por insumo con su stock, el mínimo y etiquetas: **Agotado** (rojo), **Stock bajo** (amarillo) o **Inactivo** (gris).
2. Usa los filtros **Todos (N)** y **Stock bajo (N)**.
3. **Costo:** el Administrador y el Superadministrador ven el costo por unidad («Costo no registrado» si no se ha fijado). **Cocina no ve costos.**

#### 7.7.2 Crear un insumo ✅

1. Presiona **Nuevo insumo**.
2. Escribe el **Nombre** (hasta 60 caracteres; no se repite).
3. Elige la **Unidad**. ⚠️ **La unidad no se puede cambiar después.**
4. Escribe el **Stock mínimo** (el nivel bajo el cual debe avisar «Stock bajo»; puede ser 0).
5. Presiona **Guardar**.
6. **Resultado:** el insumo aparece con **0** de stock. Para darle stock hay que registrar una **Entrada** o recibir una compra.

Para editar usa el lápiz de la tarjeta (**Editar**): puedes cambiar nombre, stock mínimo y el interruptor **Activo**. Un insumo **inactivo** no admite movimientos.

#### 7.7.2.1 Crear un insumo con código de barras ✅

**Quién:** quien gestiona insumos (Cocina, Administrador, Superadministrador).

1. En **Nuevo insumo** presiona **Escanear código de barras** y apunta la cámara del **celular** al código (en Windows no hay cámara: **escribe el código** a mano).
2. El sistema comprueba el código. Si es válido, busca el **nombre** y una **imagen** del producto en internet y los muestra con su procedencia.
3. Puedes **corregir el nombre**, **cambiar o quitar la imagen** (cámara o galería) y completar los demás datos como siempre.
4. Presiona **Guardar**. Hasta entonces no se guarda nada.

| Situación | Qué hacer |
|---|---|
| «Código inválido» | Revisa los números o vuelve a escanear. |
| Producto no encontrado, sin conexión o límite de consultas alcanzado | El sistema lo explica; **continúa a mano** con el formulario normal. |
| El código ya está registrado | Se muestra el insumo existente con un botón **Abrir**; no se puede guardar otro con el mismo código. |

> El código de un insumo **no se puede editar** después. Los insumos creados antes de esta función no tienen código.

#### 7.7.3 Registrar un movimiento de stock ✅

Cada tarjeta tiene cuatro botones: **Entrada**, **Salida**, **Merma** y **Ajuste**.

| Botón | Para qué | Efecto |
|---|---|---|
| **Entrada** | Llegó mercadería sin pasar por una compra | Suma |
| **Salida** | Se sacó insumo por otra razón | Resta |
| **Merma** | Se echó a perder, se derramó, venció | Resta |
| **Ajuste** | Corregir el stock según un conteo | Suma o resta (eliges **Sumar** o **Restar**) |

1. Presiona el botón que corresponda.
2. Verás «Stock actual: …».
3. Escribe la **Cantidad** (en la unidad del insumo).
4. En **Motivo** explica (de 3 a 120 caracteres; es obligatorio en todos los movimientos).
5. Presiona **Guardar**.
6. **Resultado:** el stock cambia y el movimiento queda en la pestaña **Movimientos**.

**Errores:** «No hay stock suficiente (…).» al restar más de lo que hay · «La cantidad no es válida.» · «Debe ser mayor que cero.» · «El insumo está desactivado.»

> Los movimientos **no se pueden editar ni borrar**. Si te equivocas, registra un **Ajuste** con motivo.

Los movimientos de tipo **Compra** los crea el sistema al recibir una compra (7.8), y los de **Consumo** los crea Cocina al marcar un pedido **Listo** (7.5). No se hacen a mano.

#### 7.7.4 Fijar el costo de un insumo ✅

**Quién:** solo Administrador y Superadministrador.

1. En la tarjeta del insumo presiona **Costo**.
2. Escribe el **Costo por [unidad] (S/)**. `0` significa «costo no registrado».
3. Presiona **Guardar**.

El costo también se actualiza solo al recibir una compra.

#### 7.7.5 Recetas ✅

La pestaña **Recetas** muestra cada plato de la carta con sus insumos por porción. Con la receta, el sistema calcula el **costo** y el **margen** de cada plato y sabe cuánto descontar al preparar.

- **Consultar (todos):** cada plato muestra «N insumos · costo … · precio … · margen …», o «Sin receta».
- ⚠️ Si aparece «⚠ falta un insumo», un insumo de la receta ya no existe o no está disponible: avisa a la administración.
- **Crear o editar:** solo **Administrador y Superadministrador**. Presiona **Crear** (o **Editar**) en el plato, agrega los insumos con **Agregar insumo**, escribe la **Cant.** de cada uno por porción y presiona **Guardar**. Verás el **Costo por porción**, el **Precio de venta** y el **Margen**.
  - Máximo 30 insumos por receta; un insumo no se repite; todas las cantidades mayores que cero.
- **Cocina** ve los botones pero el sistema **no le permite guardar**: es una tarea de administración.

#### 7.7.6 Movimientos ✅

La pestaña **Movimientos** muestra los últimos 100: tipo e insumo, quién, cuándo, el pedido relacionado (si fue consumo), el motivo, la variación y el stock resultante. Es solo lectura.

### 7.8 Compras y proveedores

**Quién:** solo **Administrador y Superadministrador**. Menú **Compras**, con pestañas **Compras** y **Proveedores**.

![Pantalla de Compras](manual_imagenes/03_compras.png)

#### 7.8.1 Registrar un proveedor ✅

1. Pestaña **Proveedores** → **Nuevo proveedor**.
2. Escribe **Nombre o razón social**; **RUC (opcional)** (11 dígitos); **Teléfono**; **Contacto**.
3. Deja **Activo** encendido.
4. Presiona **Guardar**.

Los proveedores **no se borran**: se desactivan (apagando **Activo** al editarlos) para conservar el historial.

#### 7.8.2 Crear una compra ✅

1. Pestaña **Compras** → **Nueva compra**.
2. Elige el **Proveedor** (solo activos).
3. En **Insumo 1** elige el insumo; escribe la **Cantidad** y el **Costo por [unidad] (S/)**.
4. Para otro insumo presiona **Agregar insumo**. Con **Quitar** eliminas una línea.
5. Revisa el **Total**.
6. Presiona **Guardar**.
7. **Resultado:** la compra aparece **Pendiente**. Todavía **no** cambió el stock.

Límites: **de 1 a 5 insumos** por compra, y un insumo no puede repetirse.

**Errores:** «Elige un proveedor activo.» · «Agrega al menos un insumo.» · «Una compra admite hasta 5 insumos.» · «Un insumo solo puede aparecer una vez en la compra.» · «Cantidad no válida en «…».»

#### 7.8.3 Recibir una compra ✅

Cuando llega la mercadería.

1. En la compra **Pendiente** presiona **Recibir compra**.
2. **Resultado:** el stock de cada insumo **sube**, el **costo** de cada insumo se actualiza, y la compra pasa a **Recibida**. En **Insumos → Movimientos** aparece un movimiento de tipo **Compra** por cada línea.

> ⚠️ Una compra **no se recibe dos veces** («Esta compra ya no está pendiente.»). Recíbela solo cuando la mercadería haya llegado de verdad: no hay botón para deshacer la recepción.

#### 7.8.4 Cancelar una compra ✅

1. En una compra **Pendiente** presiona **Cancelar**.
2. Escribe el **Motivo** (de 3 a 120 caracteres).
3. Presiona **Cancelar compra**.
4. **Resultado:** queda **Cancelada** con su motivo.

⏳ No se puede anular una compra **ya recibida**: se corrige con un **Ajuste** en Insumos.

### 7.9 Utensilios

**Quién:** Mesero, Administrador y Superadministrador. Menú **Utensilios**. Mesero requiere jornada abierta.

Pestañas: **Utensilios**, **Por mesero** y **Movimientos**.

![Pantalla de Utensilios](manual_imagenes/04_utensilios.png)

**Idea clave:** cada utensilio tiene **Total**, **Disponibles** y **En uso**. Las existencias solo cambian con un movimiento. Los utensilios **no tienen receta ni descuentan insumos**.

#### 7.9.1 Qué puede hacer cada rol

| Acción | Mesero | Admin / Super |
|---|---|---|
| Ver existencias, asignaciones y movimientos | ✅ | ✅ |
| **Entrega**, **Devolución**, **Pérdida**, **Daño**, **Deterioro** | ✅ | ✅ |
| **Alta de stock** y **Ajuste** | ❌ | ✅ |
| Crear y editar el catálogo; ver **costos** | ❌ | ✅ |

#### 7.9.2 Crear un utensilio (administración) ✅

1. **Nuevo utensilio**.
2. Escribe **Nombre** (2 a 60 caracteres), **Stock mínimo** (número entero, 0 o más) y **Costo por unidad (S/)** (`0` = no registrado; solo lo ve la administración).
3. **Activo** encendido → **Guardar**.
4. El utensilio aparece con 0 unidades. Para darle existencias, usa **Alta de stock**.

#### 7.9.3 Entregar un utensilio a un mesero ✅

1. En la tarjeta del utensilio presiona **Entrega**.
2. Elige el **Mesero**.
3. Escribe la **Cantidad** (no puede superar los **Disponibles**).
4. **Motivo** es opcional en esta acción.
5. Presiona **Guardar**.
6. **Resultado:** bajan los **Disponibles**, suben los **En uso**, y el mesero figura en **Por mesero**.

#### 7.9.4 Devolución, pérdida, daño y deterioro ✅

1. Presiona el botón que corresponda en la tarjeta.
2. Elige el **Mesero** (en **Devolución**, solo salen meseros con unidades en uso: «No hay meseros con unidades en uso.» si nadie tiene).
3. Escribe la **Cantidad**.
4. **Pérdida**, **Daño** y **Deterioro** exigen **Motivo** (de 3 a 120 caracteres).
5. Presiona **Guardar**.

| Acción | Efecto |
|---|---|
| **Devolución** | Las unidades vuelven a **Disponibles**. |
| **Pérdida / Daño / Deterioro** | Las unidades salen del **Total** (ya no existen). |

#### 7.9.5 Alta de stock y Ajuste (administración) ✅

- **Alta de stock:** suma unidades nuevas (compra de utensilios).
- **Ajuste:** corrige existencias; eliges **Sumar** o **Restar** y **Motivo** es obligatorio. No puedes restar más de los Disponibles.

#### 7.9.6 Por mesero y Movimientos ✅

- **Por mesero** muestra lo que cada mesero tiene en uso ahora («Nadie tiene utensilios en uso.» si ninguno).
- **Movimientos** muestra los últimos 100 (solo lectura), con quién, cuándo, el mesero y el motivo. La administración ve además el **Valor**.

**Errores:** «Solo hay N disponibles.» · «Elige al mesero.» · «Solo la administración registra altas y ajustes.» · «El utensilio está desactivado.»

### 7.9.9 Código de barras de utensilios ✅ (nuevo)

**Quién:** el Admin y el Superadmin registran y editan el código; el Mesero, el Admin y el Superadmin buscan y escanean.

- **Registrar o cambiar el código:** en **Nuevo utensilio** o **Editar**, campo **Código de barras (opcional)**: escríbelo o pulsa el icono del escáner (cámara, si el dispositivo lo permite). Se aceptan EAN-13, EAN-8 y UPC con dígito verificador correcto. Si otro utensilio ya tiene ese código, se avisa y no se guarda. Para quitarlo, borra el campo.
- **Buscar:** en la lista de utensilios, escribe parte del nombre o del código, o pulsa el escáner: la lista muestra el utensilio con ese código (o avisa que ninguno lo tiene). Quita el filtro con la **x** de la etiqueta «Código: …».
- Los códigos de utensilios y de insumos son **independientes**: sus inventarios y movimientos no se mezclan.
- Los utensilios sin código de fábrica pueden quedar sin código.
- 🟡 Escanear con la cámara de un dispositivo real **no se ha comprobado todavía**.

### 7.10 Reportes

**Quién:** solo Administrador y Superadministrador. Menú **Reportes**. Sin captura.

**Periodos:** **Hoy**, **Últimos 7 días**, **Últimos 30 días** y **Este mes** (siempre en día de Lima). Con el botón **Actualizar** (ícono de recarga) vuelves a leer los datos: los reportes no se actualizan solos (salvo Asistencia).

Pestañas:

| Pestaña | Qué muestra |
|---|---|
| **Ventas** | **Total vendido**, número de **Ventas**, **Ticket promedio**, **Hora pico**; desglose por **método de pago**, por **día** y por **cajero**. Solo cuenta pedidos cobrados en Caja. |
| **Platos** | Ranking de lo más vendido, con **ingreso**, y **costo y margen estimados** (según la receta y el costo vigente). Presiona **Analizar platos vendidos** para calcularlo. |
| **Asistencia** | **Personas**, **Jornadas** y **Horas** por trabajador, con jornadas abiertas y regularizadas. Solo informa: no calcula pagos ni sanciones. |
| **Inventario** | **Valor del stock**, compras recibidas del periodo, **mermas** (costo), movimientos por tipo, insumos con **stock bajo** y agotados. |

**Cosas que debes saber**

- 🟡 El reporte de **Platos** lee **hasta 300 pedidos** del periodo. Si hay más, avisa «Solo se analizaron los 300 pedidos más recientes del periodo.»
- Los platos **sin receta** no entran al margen y se avisa cuántos son.
- El costo y el margen usan el **costo vigente** de los insumos y la receta **de hoy**; no son costos históricos.
- ⏳ No se puede exportar a Excel ni PDF, ni comparar periodos.

### 7.11 Dashboard

**Quién:** Administrador y Superadministrador. Es tu pantalla de inicio. Sin captura (muestra el nombre de la persona que inició sesión).

Muestra:

- Saludo con tu nombre y tu rol.
- Cuatro indicadores: **Ventas de hoy**, **Pedidos hoy**, **Pedidos abiertos** y **Mesas ocupadas** (por ejemplo `3 / 8`). Ventas y pedidos de hoy muestran la variación frente a ayer (por ejemplo «+12% vs ayer») cuando ayer hubo datos.
- **Gráficos** (pasa el cursor o toca para ver el detalle): ventas de los últimos 7 días, pedidos de hoy por hora, pedidos por estado (7 días) y los 5 productos más vendidos de la semana. Si todavía no hay datos, cada gráfico lo dice (por ejemplo «Aún no hay ventas registradas esta semana»). Las ventas no incluyen pedidos cancelados.
- Botón **Actualizar datos** (arriba a la derecha) para volver a leer ventas y productos; pedidos y mesas se actualizan solos.
- **Últimos pedidos**: los 5 más recientes (mesa, responsable, productos, estado).
- **Permisos del rol**: etiquetas técnicas de lo que tu rol puede hacer. Son solo informativas.

🟡 Todavía **no** muestra reservas. El top de productos usa los últimos 100 pedidos cobrados de la semana.

### 7.12 Usuarios (personal)

**Quién:** Administrador (administra al personal **operativo**: Mesero, Cocina, Cajero) y Superadministrador (administra **también a Administradores**). Menú **Usuarios**. Sin captura (muestra datos personales).

**Reglas de jerarquía**

- Nadie puede administrarse a sí mismo.
- Un Administrador **no** toca a otro Administrador.
- No se puede crear un Superadministrador desde la aplicación.
- **El personal no se elimina**: se **suspende** o se **da de baja**, y el historial se conserva.

#### 7.12.1 Buscar y filtrar ✅

La lista muestra nombre, rol, documento y celular (parcialmente ocultos por privacidad). Usa el buscador (**Buscar por nombre, documento o correo**) y los filtros **Rol** y **Estado**. Abajo hay paginación (**Anterior** / **Siguiente**). Una ficha antigua incompleta aparece como «Ficha incompleta». Si no hay coincidencias: «Sin resultados.»

#### 7.12.2 Registrar un trabajador ✅

1. Presiona **Nuevo trabajador**.
2. Completa:
   - **Nombres** y **Apellidos**.
   - **Tipo de documento**: **DNI** (8 dígitos) o **Carné de extranjería** (9 a 12 letras o números).
   - **Documento**.
   - **Correo** (válido y único).
   - **Celular** (9 dígitos, empieza con 9; se muestra con +51).
   - **Celular alternativo / emergencia (opcional)**, distinto del principal.
   - **Rol** (solo los que tu rol puede asignar).
   - **Fecha de ingreso** (no puede ser futura).
3. Presiona **Guardar**. Espera: «Registrando trabajador y solicitando los correos a Firebase…»
4. **Resultado:** aparece **Trabajador registrado** con el estado **Pendiente de activación** y si Firebase aceptó el envío del **correo para crear contraseña** y del de **verificación**.
5. Si el envío del correo de contraseña no se confirmó, presiona **Reintentar envío**.
6. Opcional: **Enviar bienvenida por WhatsApp** abre WhatsApp con un mensaje; **tú lo envías manualmente**.
7. Presiona **Finalizar**.

Si el documento tenía una **restricción de recontratación** vigente, verás un aviso: «Consulta al Superadmin.» (Es solo un aviso; el registro se hace igual.)

**Errores:** «Ya existe un trabajador (activo o dado de baja) con ese documento.» · «…con ese correo.» · «El DNI debe tener 8 dígitos.» · «El celular debe tener 9 dígitos y empezar con 9.» · «El celular alternativo debe ser distinto al principal.» · «La fecha de ingreso no puede ser futura.» · «No puedes asignar ese rol.»

#### 7.12.3 Ver y editar la ficha ✅

1. Toca al trabajador en la lista. Se abre su ficha: correo, celular, rol, estado, fecha de activación, fecha de ingreso.
2. **Editar** abre el formulario (documento y datos de contacto, rol según tu jerarquía). **Guardar**.
3. **Horario asignado**: elige el turno del trabajador (o **Sin horario**). Se usa para detectar tardanzas.
4. **Reenviar enlace de contraseña**: reenvía el correo para crear contraseña (solo trabajadores activos).
5. **Enviar bienvenida por WhatsApp**: abre WhatsApp; tú envías el mensaje.

Si no tienes permiso sobre ese perfil, la ficha dice «No tienes permisos para modificar este perfil.»

#### 7.12.4 Suspender, dar de baja o reactivar ✅

1. En la ficha presiona **Suspender** o **Dar de baja** (para un trabajador activo), o **Reactivar** (para uno suspendido o de baja).
2. **Suspender / Dar de baja:** elige el **Tipo de motivo** (**Renuncia**, **Despido**, **Suspensión** u **Otro**), escribe el **Motivo (confidencial)** (mínimo 10 caracteres) y marca **Confirmo que deseo realizar esta acción.**
3. Presiona **Confirmar**.
4. **Resultado:** «Estado actualizado.» El trabajador **pierde el acceso**; su cuenta e historial se conservan. Con **Reactivar** recupera el acceso.

Reglas: una **Renuncia** es una baja, no una suspensión («Una renuncia es una baja, no una suspensión.»). El motivo **solo lo ve el Superadministrador**.

#### 7.12.5 Autorizar a un Administrador a regularizar marcaciones ✅

**Solo Superadministrador**, en la ficha de un **Administrador**: enciende **Puede regularizar marcaciones**. Aparece «Permiso actualizado.»

### 7.13 Asistencia (administración)

**Quién:** Administrador y Superadministrador. Menú **Asistencia**. Sin captura (muestra nombres de trabajadores). Pestañas: **Hoy**, **Historial**, **Horarios**, **Correcciones**.

> La asistencia es **informativa**: «no se aplican sanciones ni descuentos automáticos.»

#### 7.13.1 Hoy ✅

Muestra cuántos están **Presentes**, **Puntuales**, con **Tardanzas** y con **Ausencias**, y las listas: **Presentes ahora** (con hora de entrada), **Tardanzas** (minutos tarde y turno) y **Ausencias** (turno que debían cumplir).

#### 7.13.2 Historial ✅

1. Elige el rango de fechas, un **Trabajador** (o **Todos**) y el filtro **Todas / Tardanzas / Regularizadas / Jornadas abiertas**.
2. Cada registro muestra entrada → salida («en curso» si sigue abierta), minutos de tardanza y, si fue regularizado, el origen y el motivo.
3. Si no hay: «Sin registros.»

#### 7.13.3 Registrar o regularizar una marcación ✅

**Quién:** Superadministrador, y el Administrador **solo si fue autorizado** (7.12.5). Tú **no** puedes regularizar tu propia asistencia, y un Administrador solo puede hacerlo sobre personal operativo.

*Registrar una marcación faltante*

1. En **Historial** presiona **Registrar marcación**.
2. Elige el **Trabajador**.
3. Define **Entrada (hora de Lima)** y, si corresponde, **Salida (opcional)**; sin salida, la jornada queda abierta.
4. Si es para alguien sin celular, enciende **Marcación supervisada** (la realiza un responsable presente).
5. Escribe el **Motivo (obligatorio)**, mínimo 10 caracteres.
6. Presiona **Guardar**.
7. **Resultado:** «Marcación registrada y auditada.»

*Regularizar una existente:* en el registro presiona el ícono **Regularizar**, ajusta las horas y el motivo, y **Guardar**.

**Errores:** «La entrada no puede ser futura.» · «La salida debe ser posterior a la entrada.» · «No puedes regularizar tu propia asistencia.» · «No estás autorizado a regularizar marcaciones.»

#### 7.13.4 Horarios ✅

1. Pestaña **Horarios** → **Nuevo horario**.
2. Escribe el **Nombre del turno**, elige **Inicio** y **Fin**, y la **Tolerancia (minutos)** (por defecto 10).
3. Para turnos que terminan al día siguiente, el sistema lo marca como **nocturno**.
4. Elige los **Días en que inicia el turno** y deja **Activo** si corresponde.
5. **Guardar.**

Después asigna el horario a cada trabajador en su ficha (7.12.3).

#### 7.13.5 Correcciones (solicitudes del personal) ✅

1. Pestaña **Correcciones**: lista las solicitudes (trabajador, fecha, tipo).
2. Si puedes resolver (mismas condiciones que 7.13.3), usa **Aprobar** o **Rechazar**.
3. Escribe la **Respuesta al trabajador** (obligatoria) y presiona **Enviar**.
4. El trabajador ve tu respuesta en **Mis solicitudes**.

> Aprobar una solicitud **no corrige las horas por sí sola**: la corrección de las horas se hace con **Registrar / Regularizar marcación**.

#### 7.13.6 Mapa de asistencia y ubicación del restaurante ✅

**Quién:** Administrador y Superadministrador. Menú **Mapa de asistencia**.

1. El mapa muestra el **restaurante** con su radio y un marcador por cada trabajador con la jornada abierta: **verde** (dentro del radio), **rojo** (fuera) o **amarillo** (precisión insuficiente).
2. El panel lateral tiene tres pestañas: **Activos**, **Historial** (con filtros de fecha, trabajador, entrada o salida y estado) y **Ubicación**.
3. Al elegir un trabajador el mapa se centra en él y aparece una tarjeta con su hora, distancia, precisión y estado.
4. En **Ubicación** se fijan la **latitud, longitud y radio** del restaurante (el radio inicial es de 100 m). **Hasta que se configuren, la asistencia se registra sin ubicación.**
5. **Depurar ubicaciones antiguas** borra solo las coordenadas de marcaciones con más de 90 días; el registro de asistencia se conserva.

> El mapa muestra la **última ubicación registrada**; **no es en tiempo real** y no hay seguimiento. Los marcadores salen del mapa cuando el trabajador registra su salida; sus ubicaciones siguen en el historial.

### 7.14 Restricciones de recontratación

**Quién:** solo Superadministrador. Menú **Restricciones**. Sin captura.

Sirve para dejar anotado que **no se debe volver a contratar** a una persona (por su DNI o carné). Es **confidencial** y solo **informativa**: si se registra a un trabajador con un documento restringido, solo aparece el aviso (7.12.2); no se bloquea el registro.

**Crear una restricción**

1. Presiona **Nueva restricción**.
2. Escribe el **DNI o carné de extranjería**.
3. Escribe la **Justificación (confidencial)**.
4. Elige la **Fecha de revisión** (debe ser futura).
5. Presiona **Guardar**.

**Levantar una restricción**

1. Toca la restricción en la lista.
2. Lee la última justificación y escribe la **Justificación para levantarla**.
3. Presiona **Levantar**.

En la lista, una restricción vencida de revisar muestra **(REVISIÓN PENDIENTE)**. Las levantadas aparecen como **Levantada**. El Administrador no tiene esta pantalla.

### 7.15 Roles y permisos

**Quién:** solo Superadministrador. Menú **Roles y permisos**. 🟡 **Solo lectura.**

![Roles y permisos](manual_imagenes/05_roles_y_permisos.png)

1. Elige un rol arriba (**Superadministrador**, **Administrador**, **Mesero**, **Cocina**, **Cajero**).
2. **Acceso por asistencia** te dice si ese rol es **Exento** o **Requiere entrada**.
3. La tabla **Permisos de [rol]** muestra, por módulo, qué acciones tiene: **Ver**, **Crear**, **Editar**, **Eliminar**, **Especial** (✔ permitido, — sin permiso). **Nadie** tiene «Eliminar».

⏳ Los permisos **no se pueden cambiar desde la aplicación**; los define el equipo técnico.

### 7.16 Auditoría

**Quién:** solo Superadministrador. Menú **Auditoría**. Sin captura. Solo lectura.

Es el registro de actividad sensible: cada línea muestra la **acción**, quién la hizo, fecha y hora, el **objetivo** y los campos afectados. Si no hay: «Sin actividad registrada.» No se puede editar ni borrar.

---

### 7.17 Configuración personal

**Quién:** todos los roles, con o sin jornada abierta. Menú **Configuración**. Solo cambia **tus** preferencias; no hay opciones del restaurante.

| Opción | Qué hace |
|---|---|
| **Apariencia** | Claro, oscuro o automático (sigue al dispositivo). |
| **Idioma** | Español o inglés. Los nombres propios y los datos registrados no se traducen. |
| **País y moneda** | Perú (S/), Estados Unidos ($) o Zona euro (€). Al elegir un país se propone su moneda, que puedes cambiar. |

1. Cambia lo que quieras. Los cambios **se aplican al pulsar Guardar cambios** (no al tocar).
2. **Usar sugerencia** vuelve al idioma y región de tu dispositivo.
3. Tus preferencias se guardan **en tu cuenta**: no pasan a otra cuenta que use el mismo equipo.

**Tipos de cambio.** La pantalla muestra el cambio entre PEN, USD y EUR con la fecha de cada tasa. Pulsa **Actualizar** para consultarlo de nuevo. Si no hay internet, se muestra el **último dato guardado**, marcado como no actualizado.

> Los importes guardados siguen siendo en **soles** y no se convierten. Con USD o EUR cada importe muestra el valor original y, entre paréntesis, un **equivalente aproximado e informativo** (por ejemplo `S/ 100.00 (≈ $ 28.84)`). Los campos donde escribes precios o costos siguen en soles.

---

### 7.17.1 Información comercial de La Granja Azul ✅ (nuevo; solo Superadmin)

**Quién:** solo el **Superadministrador** (dueño). El Administrador y los demás roles **no** ven ni editan esta sección (la matriz de permisos actual no se la concede al Admin).

En **Configuración › Información comercial** puedes registrar: **logotipo**, **RUC**, **razón social**, **descripción**, **dirección**, **teléfono**, **WhatsApp**, **correo**, **horarios de atención**, enlaces de **Facebook, Instagram, TikTok, YouTube y X**, y los textos opcionales de **Quiénes somos** (historia, misión y visión). **No hay campo de nombre comercial:** el nombre «La Granja Azul» es fijo.

- Todo es **opcional**. Lo que dejes vacío **no aparece** en la web. El sistema **no inventa ni completa** nada.
- Validaciones: RUC (11 dígitos y dígito verificador), teléfono (6 a 15 dígitos), WhatsApp (celular de 9 dígitos que empieza con 9, o internacional con +; se guarda como +51…), correo, y enlaces que deben ser https:// del sitio de cada red.
- **Logotipo:** elige un PNG o JPG; la app lo reduce a un JPEG de hasta 100 KB (las transparencias quedan sobre fondo blanco) y lo guarda en Firestore, sin usar Firebase Storage. Un logotipo muy detallado puede perder definición.
- Pulsa **Guardar información comercial**. Queda registrado en la **Auditoría** (solo los nombres de los campos, no los valores).

### 7.18 Web pública: pie de página y «Quiénes somos» ✅ (nuevo)

Cualquier persona, sin iniciar sesión, ve:

- **Carta digital** (`/carta`): encabezado con el logotipo y la descripción configurados, y al final un **pie de página** con logotipo, descripción, RUC y razón social, dirección, horarios, teléfono, **WhatsApp** (abre una conversación), correo, redes sociales y los enlaces **Quiénes somos** y **Carta digital**.
- **Quiénes somos** (`/quienes-somos`): descripción, historia, misión y visión **solo si el dueño las completó**, más razón social, RUC, dirección y horarios disponibles. Sin datos, la página indica que la información aún no está disponible.

Ambas páginas comparten **encabezado** (logotipo y enlaces «Carta digital» / «Quiénes somos») y **pie de página** a todo el ancho; el pie queda al fondo de la pantalla aunque haya poco contenido. **Los precios de la web pública se muestran siempre en soles (S/)**, sin conversiones, aunque la persona haya elegido otra moneda en su Configuración.

Los cambios hechos en Configuración **aparecen solos** en la web: no hay que modificar la web. Se adapta a celular, tablet y escritorio. 🟡 Falta verificarlo en navegadores y móviles reales y que las reglas estén desplegadas en Firebase.

## 8. Un día de trabajo de principio a fin

**Ejemplo práctico:** el cliente de la mesa 3 pide un plato.

| Paso | Quién | Qué hace |
|---|---|---|
| 1 | Mesero, Cocina, Cajero | Escanean el QR de asistencia de un Administrador (o Cajero). Aparece **Entrada registrada** y se desbloquean sus pantallas. |
| 2 | Cajero | **Caja → Caja → Abrir caja** con el fondo inicial (por ejemplo `100.00`). |
| 3 | Mesero | **Mesas** → en **Mesa 3** (verde) presiona **Abrir pedido**. |
| 4 | Mesero | **Añadir plato** → elige «chaufita», cantidad `2`, observaciones «sin ají» → **Guardar**. |
| 5 | Mesero | **Registrar pedido** → **Confirmar**. Estado: **Registrado**. |
| 6 | Cocina | En **Cocina**, tarjeta «Mesa 3» en **Pendiente** → **Empezar a preparar**. |
| 7 | Cocina | Terminado → **Marcar listo**. Se descuentan los insumos de la receta. |
| 8 | Mesero | Lleva el plato y presiona **Marcar entregado** en el detalle del pedido. |
| 9 | Cajero | **Caja → Cobrar** → **Cobrar** en «Mesa 3» → elige **Efectivo**, recibido `50.00` → **Confirmar cobro**. Aparece «Mesa 3 cobrada y liberada. Vuelto: …». |
| 10 | Cajero | Al cerrar el turno: **Caja → Caja → Cerrar caja** → cuenta el efectivo → **Efectivo contado** → **Cerrar caja**. |
| 11 | Mesero, Cocina, Cajero | Escanean el QR de nuevo: **Salida registrada**. |

**Si el cliente cambió de idea antes del paso 5:** en el paso 4 puedes **Editar** o **Retirar** platos, o **Cancelar pedido** con un motivo.

**Si llega una reservación:** el Mesero abre **Reservaciones**, presiona **Confirmar** (si estaba Pendiente) y luego **Sentar y abrir pedido**; sigue desde el paso 4.

---

## 9. Errores frecuentes y qué hacer

| Situación | Causa probable | Qué hacer |
|---|---|---|
| No veo mis pantallas de trabajo, solo **Mi asistencia** | No registraste tu entrada | Escanea el QR de asistencia (5.4). |
| De pronto perdí acceso a Mesas, Cocina o Caja | Se registró tu salida | Registra tu entrada otra vez. |
| «No tienes permisos para realizar esta acción.» | Tu rol no puede hacerlo, o tu jornada está cerrada | Revisa tu rol y tu asistencia; si crees que es un error, avisa a la administración. |
| El botón dice **Guardando…** y no avanza | Conexión lenta | Espera unos segundos; no lo presiones varias veces. Revisa tu internet. |
| «Sin conexión. Revisa tu red e intenta de nuevo.» | Sin internet | Revisa el wifi o los datos y reintenta. |
| «Servicio no disponible. Intenta más tarde.» | Problema temporal del servicio | Espera unos minutos y reintenta. |
| «Ocurrió un error inesperado. Intenta nuevamente.» | Error no previsto | Reintenta; si se repite, anota qué hacías y avisa a la administración. |
| «No se recibió respuesta a tiempo…» | Tardó demasiado | Revisa tu conexión y reintenta. |
| Una pantalla no carga | Fallo de lectura | Presiona **Reintentar**. |
| No me llega el correo (contraseña o verificación) | Spam o demora | Revisa spam; usa **Reenviar…**; si no, que la administración reenvíe el enlace (7.12.3). |
| «Firebase alcanzó su límite de correos por hoy.» | Límite diario de envíos | Intenta mañana o avisa a la administración. |
| No puedo cobrar | Caja cerrada, o el pedido no fue entregado | Abre la caja (7.6.1) o pide al mesero que marque **Entregado**. |
| Me equivoqué en un pedido ya **Registrado** | Ya no se edita | Avisa a la administración. No hay botón para deshacer. |
| Me equivoqué en un cobro | No hay anulación | Avisa a la administración (ver sección 10). |
| La cámara no abre al escanear el QR | Falta permiso o el equipo no tiene cámara | Permite la cámara. En Windows no hay lector QR. |
| «Ya existe una cuenta de acceso con ese correo.» al registrar | Ese correo ya tuvo cuenta | Avisa al Superadministrador. |

---

## 10. Funcionalidades parciales, pendientes y propuestas futuras

### 10.1 Parciales 🟡

- **Carta pública:** solo se muestra al público en la versión web; no permite pedir ni reservar.
- **Caja:** cobra y cierra, pero **no anula ni devuelve cobros** y no emite comprobantes.
- **Reportes:** sin exportar; el de platos revisa hasta 300 pedidos; costos y márgenes según el costo vigente.
- **Dashboard:** sin ingresos ni reservas.
- **Roles y permisos:** solo consulta.
- **Escaneo QR de asistencia:** previsto para celular; en Windows no hay cámara QR.
- **Mensajes por WhatsApp:** el sistema abre WhatsApp, pero el envío lo haces tú.
- **Descuento de insumos:** hasta **8 insumos distintos por pedido**; los platos sin receta no descuentan.
- **Ubicación y mapa de asistencia:** solo en celular con GPS; el mapa no es en tiempo real y la ubicación del restaurante la debe configurar la administración.
- **Código de barras:** el escaneo es solo en celular; el nombre y la imagen dependen de servicios gratuitos de internet con límites de consultas.
- **Idiomas:** casi todos los textos están en español e inglés, pero algunos mensajes siguen solo en español.

### 10.2 Pendientes ⏳ (no existen todavía)

- ⏳ **Emisión electrónica de boletas y facturas** (SUNAT o proveedor autorizado): hoy solo se registra la solicitud «pendiente de emisión».
- ⏳ **Registro de propinas.**

- Anular o devolver un cobro; propinas; dividir la cuenta; comprobantes y facturación.
- Varias cajas abiertas a la vez.
- Anular una compra ya recibida o revertir un movimiento de inventario (hoy se corrige con un **Ajuste**).
- Pagos a proveedores, lotes y vencimientos.
- Exportar reportes a CSV o PDF; comparar periodos; gráficos de línea.
- Aviso sonoro e impresión de tickets en Cocina; cancelar o devolver un ticket desde Cocina.
- Avisos o recordatorios al cliente por reservación; reserva pública desde la carta.
- Cierre automático de jornada de asistencia.
- Editar los permisos de un rol desde la aplicación.

### 10.3 Lo que todavía falta verificar en el restaurante

Según el estado del proyecto, las funciones se probaron con pruebas automáticas, pero **faltan las pruebas físicas completas** con cada rol y con los datos reales del restaurante (los «checklists físicos» del proyecto). Algunas funciones recientes (inventario por insumos y compras, utensilios, asistencia con QR) dependen además de que la administración técnica haya **publicado las reglas de seguridad correspondientes**. Si una función de este manual te responde «No tienes permisos para realizar esta acción.» aun cuando tu rol debería poder hacerla, avisa a la administración.

### 10.4 Propuestas futuras (no aprobadas, no implementadas)

Existe la idea de unas **consolas compartidas de Caja y de Cocina**. **No están aprobadas ni implementadas.** No forman parte de este manual operativo y no debes esperar encontrarlas en la aplicación. Se mencionan aquí solo para que se sepa que son una propuesta.

---

## 11. Glosario

| Término | Significado |
|---|---|
| **Jornada** | El periodo entre tu entrada y tu salida. |
| **Entrada / Salida** | Marcas de asistencia, hechas con el QR. |
| **Regularizar** | Corregir o registrar una marcación de asistencia con un motivo. |
| **Pedido registrado** | Pedido enviado a Cocina que ya no se edita. |
| **Ticket** | La tarjeta de un pedido en la pantalla de Cocina. |
| **Insumo** | Ingrediente o materia prima (arroz, azúcar). |
| **Stock** | Cantidad disponible de un insumo. |
| **Stock mínimo** | Nivel bajo el cual se avisa «Stock bajo». |
| **Merma** | Pérdida de insumo (se echó a perder, se derramó). |
| **Ajuste** | Corrección del stock tras un conteo, con motivo. |
| **Receta** | Insumos que lleva una porción de un plato. |
| **Margen** | Precio de venta menos costo de la porción. |
| **Fondo inicial** | Efectivo con el que se abre la caja. |
| **Efectivo esperado** | Lo que debería haber en caja: fondo + ventas en efectivo + ingresos − egresos. |
| **Egreso / Ingreso** | Dinero que sale o entra de la caja fuera de las ventas. |
| **Utensilio** | Elemento de servicio (vasos, platos, cubiertos) controlado por unidades. |
| **Auditoría** | Registro de actividad sensible. |

---

## 12. Anexo: resumen de permisos por rol

Resumen de qué **pantallas** ve cada rol en su menú (✔ = la tiene; ◐ = solo consulta). «Req. entrada» indica las que exigen jornada abierta a Mesero, Cocina y Cajero.

| Pantalla | Req. entrada | Superadmin | Admin | Mesero | Cocina | Cajero |
|---|:-:|:-:|:-:|:-:|:-:|:-:|
| Dashboard | | ✔ | ✔ | | | |
| Mesero (Mesas + Mis pedidos) | Sí | ✔ | ✔ | ✔ | | |
| Cocina | Sí | ✔ | ✔ | | ✔ | |
| Caja | Sí | ✔ | ✔ | | | ✔ |
| Insumos | Sí | ✔ | ✔ | | ✔ | |
| Compras | Sí | ✔ | ✔ | | | |
| Utensilios | Sí | ✔ | ✔ | ✔ | | |
| Usuarios | | ✔ | ✔ | | | |
| Roles y permisos | | ✔ | | | | |
| Mesas | Sí | ✔ | ✔ | ✔ ◐ | | ✔ ◐ |
| Carta (administración) | | ✔ | ✔ | | | |
| Pedidos | Sí | ✔ | ✔ | ✔ (solo los suyos) | ◐ | ◐ |
| Reservaciones | Sí | ✔ | ✔ | ✔ | | ◐ |
| Reportes | | ✔ | ✔ | | | |
| Asistencia (administración) | | ✔ | ✔ | | | |
| Mi asistencia | | ✔ | ✔ | ✔ | ✔ | ✔ |
| Generar QR | | ✔ | ✔ | | | ✔ |
| Escanear asistencia | | | | ✔ | ✔ | ✔ |
| Restricciones | | ✔ | | | | |
| Auditoría | | ✔ | | | | |

**Lo que solo ve la administración (Admin y Superadmin):** costos de insumos, costos de utensilios, recetas editables, compras, reportes.

**Lo que nadie puede hacer en el sistema:** eliminar pedidos, pagos, movimientos, cajas cerradas, platos, insumos, proveedores ni personal.
