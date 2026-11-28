// Reglas del registro de insumos con código de barras: código único y fijo,
// origen de los datos y foto del insumo (≤ 100 KB, sin Storage).
const { test, before, after, beforeEach } = require('node:test');
const fs = require('node:fs');
const path = require('node:path');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc, updateDoc, deleteDoc, writeBatch, serverTimestamp, Timestamp, Bytes } = require('firebase/firestore');

let env;
const host = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8180').split(':');
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-la-granja-azul-barras', firestore: {
    host: host[0], port: Number(host[1]),
    rules: fs.readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8') } });
});
after(async () => { await env?.cleanup(); });

const db = (uid) => env.authenticatedContext(uid, { email_verified: true }).firestore();
const now = () => serverTimestamp();
// 7501055363056 es un EAN-13 válido de ejemplo (solo cadena de prueba).
const CODE = '7501055363056';
const CODE2 = '5449000000996';

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const d = ctx.firestore();
    for (const [uid, rol] of Object.entries({ k: 'cocina', w1: 'mesero', admin: 'admin', super: 'superadmin' })) {
      await setDoc(doc(d, 'usuarios', uid), { rol, nombre: `Usuario ${uid}`, activo: true });
      await setDoc(doc(d, 'estadoAsistencia', uid), { abierta: true, asistenciaId: `a${uid}` });
    }
  });
});

const supply = (extra = {}) => ({
  nombre: 'Aceite', unidad: 'l', stock: 0, stockMinimo: 1000, activo: true,
  creadoEn: now(), actualizadoEn: now(), ...extra,
});

/** Insumo + reserva del código (+ foto) en un solo lote, como hace la app. */
function createBatch(d, id, code, { photo, extra = {}, codeDoc = {} } = {}) {
  const b = writeBatch(d);
  b.set(doc(d, 'insumos', id), supply(code ? {
    codigoBarras: code, origenNombre: 'openfoodfacts', origenImagen: 'openfoodfacts', ...extra,
  } : extra));
  if (code) b.set(doc(d, 'codigosBarras', code), { insumoId: id, creadoEn: now(), ...codeDoc });
  if (photo) b.set(doc(d, 'insumoFotos', id), photo);
  return b;
}

const photoDoc = (bytes = 5000, over = {}) => ({
  foto: Bytes.fromUint8Array(new Uint8Array(bytes)), tipo: 'image/jpeg', actualizadoEn: now(), ...over,
});

test('cocina, admin y superadmin crean un insumo con código de barras y foto', async () => {
  await assertSucceeds(createBatch(db('k'), 'n1', CODE, { photo: photoDoc() }).commit());
  await assertSucceeds(createBatch(db('admin'), 'n2', CODE2).commit());
  await env.withSecurityRulesDisabled(async (c) => {
    const stored = await getDoc(doc(c.firestore(), 'insumos/n1'));
    if (stored.data().codigoBarras !== CODE) throw new Error('el código se guarda en el insumo');
  });
});

test('un insumo manual (sin código) sigue creándose igual que antes', async () => {
  await assertSucceeds(createBatch(db('k'), 'm1', null).commit());
});

test('no se registran dos insumos con el mismo código', async () => {
  await assertSucceeds(createBatch(db('k'), 'n1', CODE).commit());
  await assertFails(createBatch(db('admin'), 'n2', CODE).commit());
});

test('el código debe ser un GTIN-13 o EAN-8 y estar reservado en el mismo lote', async () => {
  await assertFails(createBatch(db('k'), 'x', '12345').commit());
  await assertFails(createBatch(db('k'), 'x', 'ABCDEFGHIJKLM').commit());
  // Sin reservar el código:
  const dk = db('k');
  const b = writeBatch(dk);
  b.set(doc(dk, 'insumos', 'x'), supply({ codigoBarras: CODE, origenNombre: 'manual' }));
  await assertFails(b.commit());
  // Reserva apuntando a otro insumo:
  await assertFails(createBatch(db('k'), 'x', CODE, { codeDoc: { insumoId: 'otro' } }).commit());
});

test('el origen del nombre y de la imagen solo admite valores conocidos', async () => {
  await assertFails(createBatch(db('k'), 'x', CODE, { extra: { origenNombre: 'google' } }).commit());
  await assertFails(createBatch(db('k'), 'x', CODE, { extra: { origenImagen: 'http://x' } }).commit());
  await assertSucceeds(createBatch(db('k'), 'y', CODE, { extra: { origenNombre: 'manual', origenImagen: 'camara' } }).commit());
});

test('no hay origen sin código de barras', async () => {
  await assertFails(setDoc(doc(db('k'), 'insumos', 'x'), supply({ origenNombre: 'manual' })));
});

test('el código ni su reserva se pueden cambiar ni borrar después', async () => {
  await assertSucceeds(createBatch(db('k'), 'n1', CODE).commit());
  await assertFails(updateDoc(doc(db('k'), 'insumos', 'n1'), { codigoBarras: CODE2, actualizadoEn: now() }));
  await assertFails(deleteDoc(doc(db('admin'), 'codigosBarras', CODE)));
  await assertFails(updateDoc(doc(db('admin'), 'codigosBarras', CODE), { insumoId: 'otro' }));
  // Editar el nombre sí se puede y no toca el código.
  await assertSucceeds(updateDoc(doc(db('k'), 'insumos', 'n1'), { nombre: 'Aceite vegetal', actualizadoEn: now() }));
});

test('el código solo lo lee el personal de inventario', async () => {
  await assertSucceeds(createBatch(db('k'), 'n1', CODE).commit());
  await assertSucceeds(getDoc(doc(db('admin'), 'codigosBarras', CODE)));
  await assertFails(getDoc(doc(db('w1'), 'codigosBarras', CODE)));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'codigosBarras', CODE)));
});

test('mesero no crea insumos con código', async () => {
  await assertFails(createBatch(db('w1'), 'n1', CODE).commit());
});

test('foto del insumo: JPEG de hasta 100 KB, de un insumo existente', async () => {
  await assertSucceeds(createBatch(db('k'), 'n1', null).commit());
  await assertSucceeds(setDoc(doc(db('k'), 'insumoFotos', 'n1'), photoDoc(99000)));
  await assertFails(setDoc(doc(db('k'), 'insumoFotos', 'n1'), photoDoc(100001)));
  await assertFails(setDoc(doc(db('k'), 'insumoFotos', 'n1'), photoDoc(0)));
  await assertFails(setDoc(doc(db('k'), 'insumoFotos', 'n1'), photoDoc(500, { tipo: 'image/png' })));
  await assertFails(setDoc(doc(db('k'), 'insumoFotos', 'n1'), photoDoc(500, { extra: 1 })));
  await assertFails(setDoc(doc(db('k'), 'insumoFotos', 'fantasma'), photoDoc(500)));
});

test('foto del insumo: leen y gestionan inventario; mesero y anónimo no', async () => {
  await assertSucceeds(createBatch(db('k'), 'n1', null, { photo: photoDoc() }).commit());
  await assertSucceeds(getDoc(doc(db('admin'), 'insumoFotos', 'n1')));
  await assertFails(getDoc(doc(db('w1'), 'insumoFotos', 'n1')));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'insumoFotos', 'n1')));
  await assertFails(setDoc(doc(db('w1'), 'insumoFotos', 'n1'), photoDoc()));
  await assertSucceeds(deleteDoc(doc(db('k'), 'insumoFotos', 'n1')));
});
