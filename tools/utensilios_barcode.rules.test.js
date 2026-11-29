// Reglas del código de barras de utensilios: índice propio (codigosBarrasUtensilios),
// código único, alta/edición/retiro solo Admin y separación de los insumos.
const { test, before, after, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc, writeBatch, serverTimestamp, Timestamp, deleteField } = require('firebase/firestore');

let env;
const host = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8180').split(':');
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-la-granja-azul-utbarcode', firestore: {
    host: host[0], port: Number(host[1]),
    rules: fs.readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8') } });
});
after(async () => { await env?.cleanup(); });

const db = (uid) => env.authenticatedContext(uid, { email_verified: true }).firestore();
const now = () => serverTimestamp();
const CODE_A = '5901234123457';
const CODE_B = '4006381333931';

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const d = ctx.firestore();
    for (const [uid, rol] of Object.entries({ admin: 'admin', super: 'superadmin', w1: 'mesero', k: 'cocina' })) {
      await setDoc(doc(d, 'usuarios', uid), { rol, nombre: `Usuario ${uid}`, activo: true });
    }
    for (const uid of ['w1', 'k']) await setDoc(doc(d, 'estadoAsistencia', uid), { abierta: true, asistenciaId: `a${uid}` });
    const base = { disponible: 5, enUso: 0, stockMinimo: 0, activo: true, versionCosto: 0, ultimaAuditoriaId: 'seed',
      creadoEn: Timestamp.now(), actualizadoEn: Timestamp.now() };
    await setDoc(doc(d, 'utensilios/u1'), { nombre: 'Bandeja', ...base });
    await setDoc(doc(d, 'utensilios/u2'), { nombre: 'Pinza', ...base, codigoBarras: CODE_A });
    await setDoc(doc(d, `codigosBarrasUtensilios/${CODE_A}`), { utensilioId: 'u2', creadoEn: Timestamp.now() });
    // Un insumo con el mismo código que se usará en un utensilio: son índices separados.
    await setDoc(doc(d, `codigosBarras/${CODE_B}`), { insumoId: 'i1', creadoEn: Timestamp.now() });
  });
});

let n = 0;
function audit(database, batch, uid, target) {
  const id = `au${++n}`;
  batch.set(doc(database, 'auditoria', id), { accion: 'editar_utensilio', actorUid: uid, actorNombre: `Usuario ${uid}`,
    objetivo: target, campos: ['codigoBarras'], creadoEn: now() });
  return id;
}
const newUtensil = (auditId, code) => ({ nombre: 'Taza', disponible: 0, enUso: 0, stockMinimo: 0, activo: true, versionCosto: 0,
  ultimaAuditoriaId: auditId, creadoEn: now(), actualizadoEn: now(), ...(code ? { codigoBarras: code } : {}) });

// ---------------------------------------------------------------------- alta
test('el Admin da de alta un utensilio con código y su índice en el mismo lote', async () => {
  const d = db('admin');
  const b = writeBatch(d);
  const a = audit(d, b, 'admin', 'n1');
  b.set(doc(d, 'utensilios/n1'), newUtensil(a, CODE_B));
  b.set(doc(d, `codigosBarrasUtensilios/${CODE_B}`), { utensilioId: 'n1', creadoEn: now() });
  await assertSucceeds(b.commit());
  assert.equal((await getDoc(doc(db('super'), `codigosBarrasUtensilios/${CODE_B}`))).data().utensilioId, 'n1');
});

test('alta sin índice, con índice ajeno, formato inválido o por un Mesero se rechaza', async () => {
  const d = db('admin');
  let b = writeBatch(d);
  b.set(doc(d, 'utensilios/n1'), newUtensil(audit(d, b, 'admin', 'n1'), CODE_B)); // sin índice
  await assertFails(b.commit());
  b = writeBatch(d);
  b.set(doc(d, 'utensilios/n1'), newUtensil(audit(d, b, 'admin', 'n1'), CODE_B));
  b.set(doc(d, `codigosBarrasUtensilios/${CODE_B}`), { utensilioId: 'u1', creadoEn: now() }); // índice de otro
  await assertFails(b.commit());
  b = writeBatch(d);
  b.set(doc(d, 'utensilios/n1'), newUtensil(audit(d, b, 'admin', 'n1'), '123'));
  b.set(doc(d, 'codigosBarrasUtensilios/123'), { utensilioId: 'n1', creadoEn: now() });
  await assertFails(b.commit());
  const w = db('w1');
  b = writeBatch(w);
  b.set(doc(w, 'utensilios/n1'), newUtensil('x', CODE_B));
  b.set(doc(w, `codigosBarrasUtensilios/${CODE_B}`), { utensilioId: 'n1', creadoEn: now() });
  await assertFails(b.commit());
});

test('un código ya usado por otro utensilio no se puede registrar de nuevo', async () => {
  const d = db('admin');
  const b = writeBatch(d);
  b.set(doc(d, 'utensilios/n1'), newUtensil(audit(d, b, 'admin', 'n1'), CODE_A));
  b.set(doc(d, `codigosBarrasUtensilios/${CODE_A}`), { utensilioId: 'n1', creadoEn: now() });
  await assertFails(b.commit());
});

test('el código de un insumo no bloquea el mismo código en un utensilio (inventarios separados)', async () => {
  const d = db('admin');
  const b = writeBatch(d);
  b.set(doc(d, 'utensilios/n1'), newUtensil(audit(d, b, 'admin', 'n1'), CODE_B));
  b.set(doc(d, `codigosBarrasUtensilios/${CODE_B}`), { utensilioId: 'n1', creadoEn: now() });
  await assertSucceeds(b.commit());
  // y el índice de insumos sigue intacto
  await env.withSecurityRulesDisabled(async (ctx) => {
    assert.equal((await getDoc(doc(ctx.firestore(), `codigosBarras/${CODE_B}`))).data().insumoId, 'i1');
  });
});

// ------------------------------------------------------------------- edición
test('asignar un código a un utensilio que no lo tenía', async () => {
  const d = db('admin');
  const b = writeBatch(d);
  const a = audit(d, b, 'admin', 'u1');
  b.update(doc(d, 'utensilios/u1'), { codigoBarras: CODE_B, ultimaAuditoriaId: a, actualizadoEn: now() });
  b.set(doc(d, `codigosBarrasUtensilios/${CODE_B}`), { utensilioId: 'u1', creadoEn: now() });
  await assertSucceeds(b.commit());
});

test('cambiar el código libera el anterior y reserva el nuevo', async () => {
  const d = db('admin');
  const b = writeBatch(d);
  const a = audit(d, b, 'admin', 'u2');
  b.update(doc(d, 'utensilios/u2'), { codigoBarras: CODE_B, ultimaAuditoriaId: a, actualizadoEn: now() });
  b.set(doc(d, `codigosBarrasUtensilios/${CODE_B}`), { utensilioId: 'u2', creadoEn: now() });
  b.delete(doc(d, `codigosBarrasUtensilios/${CODE_A}`));
  await assertSucceeds(b.commit());
  assert.equal((await getDoc(doc(d, `codigosBarrasUtensilios/${CODE_A}`))).exists(), false);
});

test('quitar el código libera el índice', async () => {
  const d = db('admin');
  const b = writeBatch(d);
  const a = audit(d, b, 'admin', 'u2');
  b.update(doc(d, 'utensilios/u2'), { codigoBarras: deleteField(), ultimaAuditoriaId: a, actualizadoEn: now() });
  b.delete(doc(d, `codigosBarrasUtensilios/${CODE_A}`));
  await assertSucceeds(b.commit());
});

test('no se puede quedar con el código de otro utensilio ni liberarlo sin quitarlo', async () => {
  const d = db('admin');
  let b = writeBatch(d);
  let a = audit(d, b, 'admin', 'u1');
  b.update(doc(d, 'utensilios/u1'), { codigoBarras: CODE_A, ultimaAuditoriaId: a, actualizadoEn: now() }); // robo
  await assertFails(b.commit());
  b = writeBatch(d);
  a = audit(d, b, 'admin', 'u1');
  b.update(doc(d, 'utensilios/u1'), { codigoBarras: CODE_A, ultimaAuditoriaId: a, actualizadoEn: now() });
  b.delete(doc(d, `codigosBarrasUtensilios/${CODE_A}`));
  b.set(doc(d, `codigosBarrasUtensilios/${CODE_A}`), { utensilioId: 'u1', creadoEn: now() });
  await assertFails(b.commit());
  await assertFails(writeBatch(d).delete(doc(d, `codigosBarrasUtensilios/${CODE_A}`)).commit()); // borrar el índice solo
});

test('el índice no se edita y un Mesero no lo escribe', async () => {
  await assertFails(setDoc(doc(db('admin'), `codigosBarrasUtensilios/${CODE_A}`), { utensilioId: 'u1', creadoEn: now() }));
  const w = db('w1');
  const b = writeBatch(w);
  b.update(doc(w, 'utensilios/u1'), { codigoBarras: CODE_B, ultimaAuditoriaId: 'x', actualizadoEn: now() });
  b.set(doc(w, `codigosBarrasUtensilios/${CODE_B}`), { utensilioId: 'u1', creadoEn: now() });
  await assertFails(b.commit());
});

// ------------------------------------------------------------------- lectura
test('lee el índice quien ve utensilios (Mesero con jornada, Admin); Cocina y anónimo no', async () => {
  const path = `codigosBarrasUtensilios/${CODE_A}`;
  await assertSucceeds(getDoc(doc(db('w1'), path)));
  await assertSucceeds(getDoc(doc(db('admin'), path)));
  await assertFails(getDoc(doc(db('k'), path)));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), path)));
});

test('un movimiento de stock no toca el código ni su índice', async () => {
  // Sin tocar `codigoBarras` el flujo de existencias sigue como antes: la regla de
  // edición solo evalúa el código cuando cambia.
  const d = db('admin');
  const b = writeBatch(d);
  const a = audit(d, b, 'admin', 'u2');
  b.update(doc(d, 'utensilios/u2'), { nombre: 'Pinza grande', ultimaAuditoriaId: a, actualizadoEn: now() });
  await assertSucceeds(b.commit());
});
