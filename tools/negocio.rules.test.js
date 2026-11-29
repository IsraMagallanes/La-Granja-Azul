// Reglas de la información comercial pública: lectura sin sesión, escritura solo del
// Superadmin con auditoría, claves cerradas y formatos válidos. Emulador local.
const { test, before, after, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc, updateDoc, deleteDoc, writeBatch, serverTimestamp, Timestamp, Bytes } = require('firebase/firestore');

let env;
const host = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8180').split(':');
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-la-granja-azul-negocio', firestore: {
    host: host[0], port: Number(host[1]),
    rules: fs.readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8') } });
});
after(async () => { await env?.cleanup(); });

const db = (uid) => env.authenticatedContext(uid, { email_verified: true }).firestore();
const anon = () => env.unauthenticatedContext().firestore();
const now = () => serverTimestamp();

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const d = ctx.firestore();
    for (const [uid, rol] of Object.entries({ super: 'superadmin', admin: 'admin', w1: 'mesero', k: 'cocina', cash: 'cajero' })) {
      await setDoc(doc(d, 'usuarios', uid), { rol, nombre: `Usuario ${uid}`, activo: true });
    }
    for (const uid of ['w1', 'k', 'cash']) await setDoc(doc(d, 'estadoAsistencia', uid), { abierta: true, asistenciaId: `a${uid}` });
    await setDoc(doc(d, 'negocio/perfil'), { razonSocial: 'Granja Azul SAC', actualizadoEn: Timestamp.now(), ultimaAuditoriaId: 'seed' });
  });
});

let n = 0;
// Guarda el perfil y, si se pide, el logo, con su auditoría en el mismo lote.
function save(uid, data, { logo, removeLogo, target = 'negocio', skipAudit = false } = {}) {
  const d = db(uid);
  const b = writeBatch(d);
  const auditId = `au${++n}`;
  if (!skipAudit) b.set(doc(d, 'auditoria', auditId), { accion: 'configurar_negocio', actorUid: uid, actorNombre: `Usuario ${uid}`,
    objetivo: target, campos: ['ruc'], creadoEn: now() });
  b.set(doc(d, 'negocio/perfil'), { ...data, actualizadoEn: now(), ultimaAuditoriaId: auditId });
  if (logo) b.set(doc(d, 'negocioLogo/actual'), { foto: logo.foto ?? Bytes.fromUint8Array(new Uint8Array(1000)), tipo: logo.tipo ?? 'image/jpeg',
    actualizadoEn: now(), ultimaAuditoriaId: auditId, ...(logo.extra || {}) });
  if (removeLogo) b.delete(doc(d, 'negocioLogo/actual'));
  return b.commit();
}

const FULL = { ruc: '20123456786', razonSocial: 'Granja Azul SAC', descripcion: 'Restaurante campestre.',
  direccion: 'Av. Principal 123', telefono: '056 123 456', whatsapp: '+51987654321', correo: 'hola@granja.pe',
  horarios: 'Lun a Dom 11:00 - 18:00', facebook: 'https://facebook.com/granjaazul',
  instagram: 'https://www.instagram.com/granjaazul', tiktok: 'https://www.tiktok.com/@granjaazul',
  youtube: 'https://youtu.be/abc', x: 'https://x.com/granjaazul', historia: 'Nació en el campo.', mision: 'Servir.', vision: 'Crecer.' };

// ------------------------------------------------------------------- lectura
test('la información comercial y el logotipo se leen sin iniciar sesión', async () => {
  await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'negocioLogo/actual'),
    { foto: Bytes.fromUint8Array(new Uint8Array(10)), tipo: 'image/jpeg', actualizadoEn: Timestamp.now(), ultimaAuditoriaId: 'seed' }));
  await assertSucceeds(getDoc(doc(anon(), 'negocio/perfil')));
  await assertSucceeds(getDoc(doc(anon(), 'negocioLogo/actual')));
  await assertSucceeds(getDoc(doc(db('w1'), 'negocio/perfil')));
});

// ----------------------------------------------------------------- escritura
test('el Superadmin guarda el perfil completo con auditoría', async () => {
  await assertSucceeds(save('super', FULL));
  assert.equal((await getDoc(doc(anon(), 'negocio/perfil'))).data().ruc, '20123456786');
});

test('los campos son opcionales: un perfil con un solo dato o vacío es válido', async () => {
  await assertSucceeds(save('super', { telefono: '056123456' }));
  await assertSucceeds(save('super', {}));
});

test('Admin, Mesero, Cocina, Cajero y anónimo no pueden escribir', async () => {
  for (const uid of ['admin', 'w1', 'k', 'cash']) await assertFails(save(uid, { telefono: '056123456' }));
  await assertFails(setDoc(doc(anon(), 'negocio/perfil'), { actualizadoEn: now(), ultimaAuditoriaId: 'x' }));
  await assertFails(updateDoc(doc(db('admin'), 'negocio/perfil'), { telefono: '056123456' }));
  await assertFails(deleteDoc(doc(db('super'), 'negocio/perfil'))); // nunca se borra
});

test('sin auditoría o con la de otro objetivo se rechaza', async () => {
  await assertFails(save('super', { telefono: '056123456' }, { skipAudit: true }));
  await assertFails(save('super', { telefono: '056123456' }, { target: 'otra-cosa' }));
});

test('no hay campo para el nombre comercial ni claves ajenas', async () => {
  for (const extra of [{ nombre: 'Otro Nombre' }, { nombreComercial: 'X' }, { empleados: 5 }, { admin: true }]) {
    await assertFails(save('super', extra));
  }
});

test('RUC, teléfono, WhatsApp y correo con formato inválido se rechazan', async () => {
  for (const bad of [{ ruc: '123' }, { ruc: '30123456786' }, { ruc: '2012345678a' },
    { telefono: 'hola' }, { telefono: '12' }, { whatsapp: '987654321' }, { whatsapp: '+51 987' },
    { correo: 'sin-arroba' }, { correo: 'a b@c.pe' }]) {
    await assertFails(save('super', bad));
  }
});

test('enlaces: https y el dominio de la red; nada de javascript: ni dominios parecidos', async () => {
  for (const bad of [{ facebook: 'http://facebook.com/x' }, { facebook: 'https://instagram.com/x' },
    { facebook: 'https://facebook.com.evil.com/x' }, { facebook: 'https://evilfacebook.com/x' },
    { instagram: 'javascript:alert(1)' }, { tiktok: 'https://tiktok.org/x' }, { youtube: 'https://vimeo.com/x' },
    { x: 'https://example.com/x' }, { facebook: 'https://facebook.com/a b' }]) {
    await assertFails(save('super', bad));
  }
});

test('textos vacíos, demasiado largos o de tipo incorrecto se rechazan', async () => {
  for (const bad of [{ razonSocial: '' }, { razonSocial: '   ' }, { razonSocial: 'x'.repeat(121) },
    { descripcion: 'x'.repeat(601) }, { horarios: 'x'.repeat(401) }, { historia: 'x'.repeat(1501) },
    { razonSocial: 5 }, { direccion: ['a'] }]) {
    await assertFails(save('super', bad));
  }
});

// ------------------------------------------------------------------- logotipo
test('el Superadmin guarda y quita el logotipo; el resto no', async () => {
  await assertSucceeds(save('super', { telefono: '056123456' }, { logo: {} }));
  assert.ok((await getDoc(doc(anon(), 'negocioLogo/actual'))).exists());
  await assertSucceeds(save('super', { telefono: '056123456' }, { removeLogo: true }));
  assert.equal((await getDoc(doc(anon(), 'negocioLogo/actual'))).exists(), false);
  await assertFails(save('admin', { telefono: '056123456' }, { logo: {} }));
});

test('logotipo: tope de 100 KB, solo JPEG, sin claves ajenas y documento «actual»', async () => {
  await assertFails(save('super', {}, { logo: { foto: Bytes.fromUint8Array(new Uint8Array(100001)) } }));
  await assertSucceeds(save('super', {}, { logo: { foto: Bytes.fromUint8Array(new Uint8Array(100000)) } }));
  await assertFails(save('super', {}, { logo: { tipo: 'image/png' } }));
  await assertFails(save('super', {}, { logo: { foto: Bytes.fromUint8Array(new Uint8Array(0)) } }));
  await assertFails(save('super', {}, { logo: { extra: { extra: 1 } } }));
  await assertFails(setDoc(doc(db('super'), 'negocioLogo/otro'), { foto: Bytes.fromUint8Array(new Uint8Array(10)), tipo: 'image/jpeg',
    actualizadoEn: now(), ultimaAuditoriaId: 'x' }));
});

test('no se exponen datos internos: otras colecciones siguen cerradas al público', async () => {
  for (const p of ['usuarios/super', 'auditoria/x', 'pagos/x', 'asistencias/x', 'insumos/x', 'utensilios/x', 'configuracion/asistencia']) {
    await assertFails(getDoc(doc(anon(), p)));
  }
});
