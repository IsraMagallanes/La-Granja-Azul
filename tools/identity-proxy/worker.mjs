// Servidor intermedio de consulta de identidad (Factiliza) para Cloudflare
// Workers. NO está desplegado: ver README.md de esta carpeta.
//
// - El token de Factiliza vive como secreto del Worker (FACTILIZA_TOKEN); nunca
//   llega a la app ni al repositorio.
// - La app envía el token de sesión de Firebase del usuario. El Worker lo
//   verifica (firma RS256, emisor, audiencia, vigencia, correo verificado).
// - El rol NO viene de la app: el Worker lee `usuarios/{uid}` en Firestore con
//   el propio token del usuario. Las reglas de Firestore impiden que alguien
//   modifique su propio rol, así que es información confiable. Solo
//   `admin` y `superadmin` activos pueden consultar.
// - Límites por usuario y globales contra consumo excesivo (ver LIMITS).
// - Solo reenvía GET /dni/info/{8 dígitos} y GET /cee/info/{9-12 alfanum.}.

const JWKS_URL =
  'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com';
const FACTILIZA = 'https://api.factiliza.com/v1';
const ALLOWED_ROLES = ['admin', 'superadmin'];
const ROLE_TTL_MS = 60 * 1000;
const UPSTREAM_TIMEOUT_MS = 8 * 1000;

const MINUTE = 60 * 1000;
const DAY = 24 * 60 * MINUTE;

// Contadores en memoria del Worker (por instancia): es un freno de mejor
// esfuerzo, no un límite exacto. El tope real de consultas lo fija el plan de
// Factiliza. Ajustables con variables MAX_PER_MINUTE, MAX_PER_DAY y
// MAX_GLOBAL_PER_DAY.
const state = {
  jwks: { keys: null, expires: 0 },
  roles: new Map(),
  hits: new Map(),
  global: [],
};

export function resetState() {
  state.jwks = { keys: null, expires: 0 };
  state.roles.clear();
  state.hits.clear();
  state.global = [];
}

const json = (status, body) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8' },
  });

const b64 = (s) =>
  Uint8Array.from(atob(s.replace(/-/g, '+').replace(/_/g, '/')), (c) =>
    c.charCodeAt(0),
  );

async function signingKeys() {
  if (state.jwks.keys && Date.now() < state.jwks.expires) return state.jwks.keys;
  const res = await fetch(JWKS_URL);
  if (!res.ok) throw new Error('jwks');
  const { keys } = await res.json();
  state.jwks = { keys, expires: Date.now() + 60 * MINUTE };
  return keys;
}

async function verifyFirebaseToken(token, projectId) {
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  const header = JSON.parse(new TextDecoder().decode(b64(parts[0])));
  const claims = JSON.parse(new TextDecoder().decode(b64(parts[1])));
  if (header.alg !== 'RS256') return null;
  const jwk = (await signingKeys()).find((k) => k.kid === header.kid);
  if (!jwk) return null;
  const key = await crypto.subtle.importKey(
    'jwk',
    jwk,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['verify'],
  );
  const ok = await crypto.subtle.verify(
    'RSASSA-PKCS1-v1_5',
    key,
    b64(parts[2]),
    new TextEncoder().encode(`${parts[0]}.${parts[1]}`),
  );
  const now = Math.floor(Date.now() / 1000);
  if (
    !ok ||
    claims.aud !== projectId ||
    claims.iss !== `https://securetoken.google.com/${projectId}` ||
    !claims.sub ||
    claims.exp <= now ||
    claims.iat > now + 60 ||
    claims.email_verified !== true
  ) {
    return null;
  }
  return claims;
}

/**
 * Lee el perfil del usuario en Firestore con SU token: las reglas solo
 * permiten leer el propio perfil (o a un admin leer cualquiera), y nadie puede
 * cambiarse el rol. Devuelve `true` si es admin/superadmin activo.
 * Lanza si Firestore no responde (se rechaza: nunca se asume permiso).
 */
async function isAuthorized(uid, sessionToken, projectId) {
  const cached = state.roles.get(uid);
  if (cached && Date.now() < cached.expires) return cached.allowed;
  const res = await fetch(
    `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents/usuarios/${encodeURIComponent(uid)}`,
    { headers: { Authorization: `Bearer ${sessionToken}` } },
  );
  if (res.status === 404 || res.status === 403) {
    state.roles.set(uid, { allowed: false, expires: Date.now() + ROLE_TTL_MS });
    return false;
  }
  if (!res.ok) throw new Error('firestore');
  const fields = (await res.json()).fields || {};
  const allowed =
    ALLOWED_ROLES.includes(fields.rol?.stringValue) &&
    fields.activo?.booleanValue === true &&
    // Perfiles antiguos (Superadmin de la Fase 2) no tienen `estado`.
    (fields.estado === undefined || fields.estado.stringValue === 'activo');
  state.roles.set(uid, { allowed, expires: Date.now() + ROLE_TTL_MS });
  return allowed;
}

function intVar(value, fallback) {
  const n = Number.parseInt(value, 10);
  return Number.isFinite(n) && n > 0 ? n : fallback;
}

/** Devuelve el motivo del rechazo o `null` si la consulta puede continuar. */
function overLimit(uid, env, now) {
  const perMinute = intVar(env.MAX_PER_MINUTE, 5);
  const perDay = intVar(env.MAX_PER_DAY, 30);
  const globalDay = intVar(env.MAX_GLOBAL_PER_DAY, 200);
  const mine = (state.hits.get(uid) || []).filter((t) => now - t < DAY);
  state.global = state.global.filter((t) => now - t < DAY);
  state.hits.set(uid, mine);
  if (mine.filter((t) => now - t < MINUTE).length >= perMinute) {
    return 'Demasiadas consultas seguidas. Espera un minuto.';
  }
  if (mine.length >= perDay) return 'Alcanzaste el límite diario de consultas.';
  if (state.global.length >= globalDay) {
    return 'Se alcanzó el límite diario de consultas del sistema.';
  }
  mine.push(now);
  state.global.push(now);
  return null;
}

export default {
  async fetch(request, env) {
    if (request.method !== 'GET') return json(405, { message: 'Método no permitido' });
    const match = new URL(request.url).pathname.match(
      /^\/(dni|cee)\/info\/([A-Za-z0-9]+)$/,
    );
    if (!match) return json(404, { message: 'Ruta no encontrada' });
    const [, kind, number] = match;
    const valid =
      kind === 'dni' ? /^[0-9]{8}$/.test(number) : /^[A-Za-z0-9]{9,12}$/.test(number);
    if (!valid) return json(400, { success: false, message: 'Número inválido' });

    const session = (request.headers.get('Authorization') || '').replace(/^Bearer /, '');
    let claims = null;
    try {
      claims = session ? await verifyFirebaseToken(session, env.FIREBASE_PROJECT_ID) : null;
    } catch {
      claims = null;
    }
    if (!claims) return json(401, { message: 'Sesión no válida' });

    let allowed = false;
    try {
      allowed = await isAuthorized(claims.sub, session, env.FIREBASE_PROJECT_ID);
    } catch {
      return json(503, { message: 'No se pudo verificar el permiso' });
    }
    if (!allowed) return json(403, { message: 'Sin permiso para consultar' });

    // Sin secreto configurado no se gasta cuota ni se llama a Factiliza.
    if (!env.FACTILIZA_TOKEN) return json(503, { message: 'Servicio no configurado' });

    const limited = overLimit(claims.sub, env, Date.now());
    if (limited) return json(429, { message: limited });

    // Cuerpo y estado de Factiliza, con tiempo máximo; una caída del proveedor
    // se informa como 503 en JSON (nunca una excepción sin controlar).
    try {
      const upstream = await fetch(`${FACTILIZA}/${kind}/info/${number.toUpperCase()}`, {
        headers: { Authorization: `Bearer ${env.FACTILIZA_TOKEN}` },
        signal: AbortSignal.timeout(UPSTREAM_TIMEOUT_MS),
      });
      // Se reenvía solo estado y cuerpo; nunca cabeceras del proveedor.
      return new Response(await upstream.text(), {
        status: upstream.status,
        headers: { 'content-type': 'application/json; charset=utf-8' },
      });
    } catch {
      return json(503, { message: 'El proveedor de consulta no respondió' });
    }
  },
};
