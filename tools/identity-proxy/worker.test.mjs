// Pruebas del Worker con firebase, Firestore y Factiliza simulados. No usan
// red ni emulador: `node --test identity-proxy/worker.test.mjs`.
import assert from 'node:assert/strict';
import { beforeEach, test } from 'node:test';

import worker, { resetState } from './worker.mjs';

const PROJECT = 'proyecto-demo';
const ENV = { FIREBASE_PROJECT_ID: PROJECT, FACTILIZA_TOKEN: 'token-secreto-factiliza' };

const { publicKey, privateKey } = await crypto.subtle.generateKey(
  { name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' },
  true,
  ['sign', 'verify'],
);
const jwk = { ...(await crypto.subtle.exportKey('jwk', publicKey)), kid: 'k1', alg: 'RS256', use: 'sig' };

const enc = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
async function sessionToken(overrides = {}, signWith = privateKey) {
  const now = Math.floor(Date.now() / 1000);
  const head = enc({ alg: 'RS256', kid: 'k1', typ: 'JWT' });
  const body = enc({
    aud: PROJECT, iss: `https://securetoken.google.com/${PROJECT}`, sub: 'uid-1',
    iat: now - 10, exp: now + 3000, email_verified: true, ...overrides,
  });
  const sig = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', signWith, new TextEncoder().encode(`${head}.${body}`));
  return `${head}.${body}.${Buffer.from(sig).toString('base64url')}`;
}

const profile = (rol, extra = {}) => ({
  fields: { rol: { stringValue: rol }, estado: { stringValue: 'activo' }, activo: { booleanValue: true }, ...extra },
});

let calls;
let profiles; // uid -> respuesta de Firestore
let factiliza;

beforeEach(() => {
  resetState();
  calls = { factiliza: [], firestore: [] };
  profiles = { 'uid-1': { status: 200, body: profile('admin') } };
  factiliza = { status: 200, body: { status: 200, data: { numero: '27427864', nombres: 'JOSE' } } };
  globalThis.fetch = async (url, init = {}) => {
    const u = String(url);
    if (u.includes('googleapis.com/service_accounts')) return Response.json({ keys: [jwk] });
    if (u.includes('firestore.googleapis.com')) {
      calls.firestore.push({ u, auth: init.headers?.Authorization });
      const uid = decodeURIComponent(u.split('/usuarios/')[1]);
      const p = profiles[uid] || { status: 404, body: {} };
      return Response.json(p.body, { status: p.status });
    }
    if (u.startsWith('https://api.factiliza.com')) {
      calls.factiliza.push({ u, auth: init.headers?.Authorization });
      return Response.json(factiliza.body, { status: factiliza.status });
    }
    throw new Error(`fetch inesperado: ${u}`);
  };
});

const call = async (path, token, env = ENV, method = 'GET') =>
  worker.fetch(new Request(`https://w.test${path}`, {
    method, headers: token ? { Authorization: `Bearer ${token}` } : {},
  }), env);

test('admin con sesión válida consulta DNI; el token de Factiliza solo sale hacia Factiliza', async () => {
  const res = await call('/dni/info/27427864', await sessionToken());
  assert.equal(res.status, 200);
  assert.equal(calls.factiliza.length, 1);
  assert.equal(calls.factiliza[0].u, 'https://api.factiliza.com/v1/dni/info/27427864');
  assert.equal(calls.factiliza[0].auth, 'Bearer token-secreto-factiliza');
  assert.ok(!(await res.text()).includes('token-secreto-factiliza'));
});

test('el rol se lee de Firestore con el token del usuario (no de la petición)', async () => {
  const token = await sessionToken();
  await call('/cee/info/001077238', token);
  assert.equal(calls.firestore.length, 1);
  assert.equal(calls.firestore[0].auth, `Bearer ${token}`);
  assert.ok(calls.firestore[0].u.endsWith('/documents/usuarios/uid-1'));
});

test('superadmin puede consultar; carné de extranjería va a /cee/info', async () => {
  profiles['uid-1'] = { status: 200, body: profile('superadmin') };
  const res = await call('/cee/info/001077238', await sessionToken());
  assert.equal(res.status, 200);
  assert.equal(calls.factiliza[0].u, 'https://api.factiliza.com/v1/cee/info/001077238');
});

test('mesero, cocina y cajero reciben 403 sin llegar a Factiliza', async () => {
  for (const rol of ['mesero', 'cocina', 'cajero']) {
    resetState();
    profiles['uid-1'] = { status: 200, body: profile(rol) };
    const res = await call('/dni/info/27427864', await sessionToken());
    assert.equal(res.status, 403, rol);
  }
  assert.equal(calls.factiliza.length, 0);
});

test('un admin dado de baja o inactivo no consulta', async () => {
  profiles['uid-1'] = { status: 200, body: profile('admin', { estado: { stringValue: 'baja' } }) };
  assert.equal((await call('/dni/info/27427864', await sessionToken())).status, 403);
  resetState();
  profiles['uid-1'] = { status: 200, body: profile('admin', { activo: { booleanValue: false } }) };
  assert.equal((await call('/dni/info/27427864', await sessionToken())).status, 403);
});

test('el Superadmin con perfil mínimo (sin estado) puede consultar', async () => {
  profiles['uid-1'] = { status: 200, body: { fields: { rol: { stringValue: 'superadmin' }, activo: { booleanValue: true } } } };
  assert.equal((await call('/dni/info/27427864', await sessionToken())).status, 200);
});

test('sin perfil o con Firestore denegando: 403; con Firestore caído: 503 (no se asume permiso)', async () => {
  profiles['uid-1'] = { status: 404, body: {} };
  assert.equal((await call('/dni/info/27427864', await sessionToken())).status, 403);
  resetState();
  profiles['uid-1'] = { status: 403, body: {} };
  assert.equal((await call('/dni/info/27427864', await sessionToken())).status, 403);
  resetState();
  profiles['uid-1'] = { status: 500, body: {} };
  assert.equal((await call('/dni/info/27427864', await sessionToken())).status, 503);
  assert.equal(calls.factiliza.length, 0);
});

test('un rol enviado por la app (cabecera o parámetro) no se considera', async () => {
  profiles['uid-1'] = { status: 200, body: profile('mesero') };
  const res = await worker.fetch(
    new Request('https://w.test/dni/info/27427864?rol=admin', {
      headers: { Authorization: `Bearer ${await sessionToken()}`, 'X-Rol': 'superadmin' },
    }),
    ENV,
  );
  assert.equal(res.status, 403); // el parámetro ?rol= se ignora
  const res2 = await worker.fetch(
    new Request('https://w.test/dni/info/27427864', {
      headers: { Authorization: `Bearer ${await sessionToken()}`, 'X-Rol': 'superadmin' },
    }),
    ENV,
  );
  assert.equal(res2.status, 403);
});

test('sin sesión, firma ajena, caducada, correo sin verificar o proyecto distinto: 401', async () => {
  const other = await crypto.subtle.generateKey(
    { name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' },
    true, ['sign', 'verify'],
  );
  const now = Math.floor(Date.now() / 1000);
  const cases = [
    null,
    'basura',
    await sessionToken({}, other.privateKey),
    await sessionToken({ exp: now - 5 }),
    await sessionToken({ email_verified: false }),
    await sessionToken({ aud: 'otro-proyecto' }),
    await sessionToken({ iss: 'https://evil.test' }),
  ];
  for (const t of cases) assert.equal((await call('/dni/info/27427864', t)).status, 401);
  assert.equal(calls.factiliza.length, 0);
  assert.equal(calls.firestore.length, 0);
});

test('formato inválido, ruta ajena y método distinto se rechazan sin consumir', async () => {
  const token = await sessionToken();
  assert.equal((await call('/dni/info/123', token)).status, 400);
  assert.equal((await call('/cee/info/AB', token)).status, 400);
  assert.equal((await call('/ruc/info/20552103816', token)).status, 404);
  assert.equal((await call('/dni/info/27427864', token, ENV, 'POST')).status, 405);
  assert.equal(calls.factiliza.length, 0);
});

test('límite por minuto por usuario: la consulta siguiente recibe 429', async () => {
  const token = await sessionToken();
  const env = { ...ENV, MAX_PER_MINUTE: '3' };
  for (let i = 0; i < 3; i++) assert.equal((await call('/dni/info/27427864', token, env)).status, 200);
  const res = await call('/dni/info/27427864', token, env);
  assert.equal(res.status, 429);
  assert.equal(calls.factiliza.length, 3);
});

test('límite diario por usuario y límite global', async () => {
  const env = { ...ENV, MAX_PER_MINUTE: '100', MAX_PER_DAY: '2' };
  const token = await sessionToken();
  assert.equal((await call('/dni/info/27427864', token, env)).status, 200);
  assert.equal((await call('/dni/info/27427864', token, env)).status, 200);
  assert.equal((await call('/dni/info/27427864', token, env)).status, 429);

  resetState();
  profiles['uid-2'] = { status: 200, body: profile('admin') };
  const global = { ...ENV, MAX_PER_MINUTE: '100', MAX_PER_DAY: '100', MAX_GLOBAL_PER_DAY: '2' };
  assert.equal((await call('/dni/info/27427864', await sessionToken(), global)).status, 200);
  assert.equal((await call('/dni/info/27427864', await sessionToken({ sub: 'uid-2' }), global)).status, 200);
  assert.equal((await call('/dni/info/27427864', await sessionToken(), global)).status, 429);
});

test('los errores de Factiliza se reenvían sin cabeceras del proveedor', async () => {
  factiliza = { status: 400, body: { status: 400, success: false, message: 'Bad Request' } };
  const res = await call('/dni/info/27427864', await sessionToken());
  assert.equal(res.status, 400);
  assert.equal(res.headers.get('content-type'), 'application/json; charset=utf-8');
});

test('sin secreto de Factiliza: 503 y no se llama al proveedor', async () => {
  const res = await call('/dni/info/27427864', await sessionToken(), { FIREBASE_PROJECT_ID: PROJECT });
  assert.equal(res.status, 503);
  assert.equal(calls.factiliza.length, 0);
});

test('Factiliza caído o sin responder: 503 en JSON, sin exponer el token', async () => {
  const base = globalThis.fetch;
  globalThis.fetch = async (url, init) => {
    if (String(url).startsWith('https://api.factiliza.com')) throw new Error('timeout');
    return base(url, init);
  };
  const res = await call('/dni/info/27427864', await sessionToken());
  assert.equal(res.status, 503);
  const text = await res.text();
  assert.ok(!text.includes('token-secreto-factiliza'));
  assert.ok(JSON.parse(text).message);
});
