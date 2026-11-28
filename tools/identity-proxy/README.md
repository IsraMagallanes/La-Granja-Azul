# Consulta de identidad (Factiliza) — servidor intermedio y guía de puesta en marcha

Estado a 2026-11-28: **Worker desplegado** en
`https://granja-azul-identidad.identity-proxy.workers.dev` (cuenta
Horarioapps@gmail.com, versión `7109298b-f14d-44c6-aeb9-6c333440c92f`).
**Ninguna consulta real a Factiliza hecha.** El secreto `FACTILIZA_TOKEN` se
guarda aparte (paso 6); mientras falte, el Worker responde 503 a usuarios
autorizados sin llamar a Factiliza. Lo marcado «simulado» se probó con
respuestas falsas; lo marcado «real» se probó contra Cloudflare.

## Qué hace

La app Flutter llama a este Worker (Cloudflare Workers) y el Worker llama a
Factiliza. El token de Factiliza vive solo en el Worker, como secreto. Firebase
Spark no tiene Cloud Functions (exigen Blaze), por eso se usa Cloudflare.

```
App (sesión Firebase) ──HTTPS──▶ Worker ──Bearer <token Factiliza>──▶ api.factiliza.com
                                   │ verifica sesión y rol
                                   └──▶ Firestore usuarios/{uid} (con el token del usuario)
```

Endpoints (verificados el 2026-11-27 en `docs.factiliza.com`, páginas DNI y
«Carnet de extranjeria»; base `https://api.factiliza.com/v1`, autenticación
`Authorization: Bearer <token>`):

| Consulta | Worker (público para la app) | Factiliza |
|---|---|---|
| DNI | `GET /dni/info/{8 dígitos}` | `GET /v1/dni/info/{dni}` |
| Carné de extranjería | `GET /cee/info/{9-12 alfanuméricos}` | `GET /v1/cee/info/{cee}` |

## Guía paso a paso

Requisitos: Node.js y npm (la documentación de Wrangler no fija versión;
validé con Node 24 y Wrangler 4.169.0) y Windows 11, macOS 13.5+ o Linux
compatible. Los pasos 1 a 5 ya están hechos (ver Estado); queda el 6.

### 1. Cuenta de Cloudflare
1. Regístrate en <https://dash.cloudflare.com/sign-up> con tu correo.
   (No pude leer esa página: devuelve 403 a lectores automáticos. Sigue lo que
   te pida el sitio, incluida la verificación del correo.)
2. Elige el plan **Workers Free**. La documentación de precios y límites no
   menciona tarjeta para el plan gratuito; si el sitio te la pide, no la
   ingreses y avísame (no se contrata ningún plan de pago).

### 2. Wrangler
Desde la carpeta del Worker no hace falta instalar nada global:

```
cd tools/identity-proxy
npx wrangler --version
```

`npx` descarga la última versión. Cloudflare recomienda instalarlo local al
proyecto (`npm i -D wrangler@latest`), pero eso añadiría un `package.json` aquí;
no es necesario para desplegar.

### 3. Autenticar
```
npx wrangler login      # abre el navegador; autoriza
npx wrangler whoami     # debe mostrar tu cuenta
```
Si el navegador no abre: `npx wrangler login --device`.

### 4. Revisar la configuración (`wrangler.toml`)
Ya está: `name = "granja-azul-identidad"`, `main = "worker.mjs"`,
`FIREBASE_PROJECT_ID = "la-granja-azul-app"` (es el ID del proyecto, no un
secreto). El nombre solo admite letras, números y guiones (máx. 63 para el
subdominio `workers.dev`). Los frenos son opcionales: descomenta
`MAX_PER_MINUTE`, `MAX_PER_DAY`, `MAX_GLOBAL_PER_DAY` para cambiarlos
(por defecto 5, 30 y 200).

Validación sin desplegar (ya la ejecuté con éxito, sin cuenta):
```
npx wrangler deploy --dry-run --outdir .wrangler/dry-run
```

### 5. Desplegar y obtener la URL
```
npx wrangler deploy
```
En el primer despliegue Wrangler te pedirá registrar un **subdominio
`workers.dev`** (lo elige tu cuenta, una sola vez). Al terminar imprime la URL:

```
https://granja-azul-identidad.identity-proxy.workers.dev
```

URL real obtenida (el subdominio `identity-proxy` lo registró Wrangler en el primer despliegue; cambiarlo en el panel de Cloudflare cambiaría la URL). Es la que va en `IDENTITY_PROXY_URL` (no es un secreto). Si ves error
523 justo tras el primer despliegue, espera un minuto.

### 6. Guardar el token de Factiliza (después del despliegue)
Obtén el token en <https://app.factiliza.com> (regístrate o inicia sesión).
Según su web: «crea tu cuenta, copia tu token desde el panel»; el plan
gratuito incluye 100 consultas/mes y no pide tarjeta. (El panel es una
aplicación que no pude abrir, así que no puedo describir sus pantallas.)

```
npx wrangler secret put FACTILIZA_TOKEN
```
Pega el token cuando lo pida. Según
la documentación, `secret put` crea una versión nueva del Worker y la
despliega de inmediato; por eso conviene desplegar antes (paso 5).
Comprueba con `npx wrangler secret list` (muestra el nombre, no el valor).

Reglas: **nunca** escribas el token en `wrangler.toml`, `[vars]`, código,
README, capturas ni mensajes. Para pruebas locales con `wrangler dev` usa
`.dev.vars` (ya ignorado por git con `.dev.vars*` y `.env*`).

### 7. Compilar la app con la URL
Ver la sección siguiente.

### 8. Pruebas reales
Ver «Pruebas reales pendientes».

## Compilar Flutter con el Worker

```
flutter run -d windows --dart-define=IDENTITY_PROXY_URL=https://granja-azul-identidad.identity-proxy.workers.dev
flutter build apk --dart-define=IDENTITY_PROXY_URL=https://granja-azul-identidad.identity-proxy.workers.dev
flutter build windows --dart-define=IDENTITY_PROXY_URL=https://granja-azul-identidad.identity-proxy.workers.dev
```

Sin la variable, o con una URL que no empiece por `https://` (la sesión
viajaría en claro), la consulta queda desactivada y el formulario funciona en
modo manual. La versión web solo muestra la carta pública, así que no usa esta
consulta.

### Cómo responde la app (verificado con pruebas simuladas)

| Situación | Mensaje al usuario | Formulario |
|---|---|---|
| Worker no configurado | «La consulta automática no está disponible. Completa los datos manualmente.» (sin botón) | manual |
| Error de conexión / tiempo agotado (12 s) / 5xx / 503 | «No se pudo conectar…» o «tardó demasiado…» + «Puedes completar los datos manualmente.» | manual |
| Sesión no válida (401) | «Tu sesión no es válida. Vuelve a iniciar sesión.» | manual |
| Sin permiso (403) | «No tienes permiso para consultar documentos (solo Admin y Superadmin).» | manual |
| No encontrado (404 / 400 con cuerpo / datos vacíos) | «No se encontró un DNI/carné de extranjería con ese número.» | manual |
| Límite alcanzado (429, o mensaje de tope de Factiliza) | «Se alcanzó el límite de consultas del servicio.» | manual |
| Respuesta correcta | Rellena nombres y apellidos, editables: «Revísalos y corrígelos si hace falta.» | editable |

Ninguna falla bloquea el guardado del trabajador.

## Quién puede consultar y límites

- Solo `admin` y `superadmin` activos. El Worker verifica la sesión de Firebase
  (firma, emisor, audiencia, vigencia, correo verificado) y lee
  `usuarios/{uid}` en Firestore **con el token del propio usuario**: las reglas
  solo dejan leer el perfil propio y prohíben cambiarse el rol, así que el rol
  es confiable. 401 sesión no válida, 403 sin permiso, 503 si no puede
  verificar (nunca se asume permiso). El rol se cachea 60 s: una baja o cambio
  de rol puede tardar hasta 1 minuto en aplicarse.
- Frenos por usuario y globales (contadores en memoria de cada instancia del
  Worker: mejor esfuerzo, no un límite exacto ni persistente). El tope real lo
  fija el plan de Factiliza. Un tope estricto exigiría almacenamiento
  persistente (no implementado; su costo no está verificado).
- La app no repite la consulta de un documento ya resuelto en el mismo
  formulario.

## Costos conocidos (a 2026-11-27, según sus páginas oficiales)

| Servicio | Costo | Detalle |
|---|---|---|
| Firebase | Spark: **S/ 0** | Facturación deshabilitada en el proyecto (verificado). Publicar reglas no tiene costo. |
| Cloudflare Workers Free | **$0** | 100 000 peticiones/día, 10 ms de CPU por invocación, 50 subrequests por petición. Al exceder las peticiones: error 1027; al exceder la CPU: error 1102. El plan de pago empieza en $5/mes (no se contrata). |
| Factiliza Gratuito | **S/ 0** | 100 consultas/mes (no se acumulan). Al excederlas devuelve un error sin código documentado. |
| Factiliza de pago (si se necesita) | Básico S/ 15/mes (10 000), Plus S/ 25/mes (30 000), Premium S/ 45/mes (100 000), o anual S/ 150 / 250 / 450 | Sin IGV; pago por adelantado; sin reembolsos. **No se contrata nada.** |

Costos que la documentación no aclara: cuánto cuenta una consulta «no
encontrada» contra la cuota de Factiliza, el límite por segundo de Factiliza y
la caducidad del token.

## Limitaciones y riesgos

- **CPU de 10 ms (plan Free):** el Worker verifica una firma RSA y hace JSON;
  debería caber, pero **no lo medí en Cloudflare**. Si aparece el error 1102,
  habría que revisar el plan.
- Los datos de Factiliza son de fuentes públicas y «no garantizan precisión»;
  su ejemplo de CEE parece traer nombres y apellido paterno cruzados, por eso
  el formulario deja revisar y corregir antes de guardar.
- Los términos de Factiliza pueden cambiar «sin previo aviso». La Ley 29733
  obliga a quien guarda datos de personas naturales: los nombres se guardan en
  la ficha del trabajador; no se guarda ningún otro dato de la consulta.
- Las credenciales de Factiliza son de una sola cuenta: quien tenga acceso al
  panel de Cloudflare de esa cuenta puede administrar el Worker y sus secretos.
- El Worker no envía cabeceras CORS: está pensado para la app nativa
  (Windows/Android), no para navegador.

## Pruebas

**Reales contra Cloudflare (2026-11-28, sin consumir cuota de Factiliza):**

| Solicitud | Resultado |
|---|---|
| DNI y CE sin sesión | 401 `Sesión no válida` |
| Token basura | 401 |
| Ruta ajena | 404 |
| POST | 405 |
| DNI de 3 dígitos | 400 `Número inválido` |

Nota: tras el primer despliegue el certificado TLS tardó unos minutos.

**Simuladas (ya ejecutadas, con respuestas falsas; no prueban Cloudflare ni
Factiliza reales):**

| Qué | Dónde | Resultado |
|---|---|---|
| Worker: sesión (firma/vigencia/proyecto/correo), roles permitidos y denegados, perfil antiguo sin `estado`, Firestore caído, rol falsificado, límites, token solo hacia Factiliza | `node --test identity-proxy/worker.test.mjs` (desde `tools/`) | 15/15 (incluye Factiliza caído y secreto ausente → 503) |
| Cliente Flutter: cada fila de la tabla de errores, ruta DNI/CEE, enrutamiento | `flutter test test/features/identity_test.dart` | pasa |
| Formulario: consulta, fallo, formato inválido, sin servicio, no repetir | `flutter test test/features/staff_form_identity_test.dart` | pasa |
| Reglas de Firestore (edición de documento, restricciones) | emulador, `tools/personal.rules.test.js` | 48/48 |
| Configuración del Worker | `wrangler deploy --dry-run` | válida |

**Reales (PENDIENTES; requieren Worker desplegado, token y tu autorización):**

1. Consulta real de un DNI conocido → rellena nombres/apellidos y consume 1
   consulta de las 100 del plan gratuito.
2. Consulta real de un carné de extranjería → idem; **verificar si
   `nombres`/`apellido_paterno` vienen cruzados** como en el ejemplo oficial.
3. Usuario sin permiso (mesero/cocina/cajero) → 403 y mensaje de permiso.
   Sin sesión → 401. (No consume cuota de Factiliza.)
4. Límites: con `MAX_PER_MINUTE = "2"` temporal, hacer 3 consultas seguidas →
   la tercera debe recibir 429 (consume 2 consultas de cuota).
5. Corregir el documento de un trabajador real de prueba: conserva `uid`,
   asistencia, pagos y demás relaciones (requiere haber publicado las reglas).
6. Traslado de una restricción de recontratación al corregir el documento
   (Superadmin) y rechazo para un Admin.
7. Confirmar en Cloudflare que no se supera el límite de CPU (error 1102).

## Lanzar Flutter

`.vscode/launch.json` ya incluye la URL (no es secreto): elige «La Granja Azul
(Windows, con consulta de identidad)» en Ejecutar y depurar. La configuración
local de Android Studio (`.idea/`, no versionada) la lleva también. El token de
Factiliza nunca va en la app. Cambiar la URL exige recompilar (no basta
hot reload).
