// Reglas de eliminación de registros: solo Admin/Superadmin, lógica con auditoría en el
// mismo lote, física donde no hay historial. Emulador local.
const { test, before, after, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, setDoc, deleteDoc, writeBatch, serverTimestamp, Timestamp } = require('firebase/firestore');

let env;
const host = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8180').split(':');
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-la-granja-azul-eliminacion', firestore: {
    host: host[0], port: Number(host[1]),
    rules: fs.readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8') } });
});
after(async () => { await env?.cleanup(); });

const db = (uid) => env.authenticatedContext(uid, { email_verified: true }).firestore();

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const d = ctx.firestore();
    for (const [uid, rol] of Object.entries({ super: 'superadmin', admin: 'admin', w1: 'mesero', k: 'cocina', cash: 'cajero' })) {
      await setDoc(doc(d, 'usuarios', uid), { rol, nombre: `Usuario ${uid}`, activo: true });
    }
    for (const uid of ['w1', 'k', 'cash', 'admin', 'super']) await setDoc(doc(d, 'estadoAsistencia', uid), { abierta: true, asistenciaId: `a${uid}` });
    await setDoc(doc(d, 'categorias/c1'), { nombre: 'Sopas', activa: true });
    await setDoc(doc(d, 'carta/p1'), { nombre: 'Caldo', categoriaId: 'c1', precio: 10, disponible: true });
    await setDoc(doc(d, 'mesas/7'), { capacidad: 4, activa: true, pedidoActivo: null });
    await setDoc(doc(d, 'recetas/p1'), { ingredientes: [], actualizadoPor: 'admin', actualizadoEn: Timestamp.now() });
    await setDoc(doc(d, 'compras/b1'), { proveedorId: 's1', estado: 'pendiente', lineas: [] });
    await setDoc(doc(d, 'compras/b2'), { proveedorId: 's1', estado: 'recibida', lineas: [] });
  });
});

let n = 0;
// Eliminación lógica: marca el documento y crea la auditoría en el mismo lote.
function soft(uid, col, id, { skipAudit = false } = {}) {
  const d = db(uid);
  const b = writeBatch(d);
  const auditId = `au${++n}`;
  if (!skipAudit) b.set(doc(d, 'auditoria', auditId), { accion: 'eliminar', actorUid: uid, actorNombre: `Usuario ${uid}`,
    objetivo: id, campos: ['eliminado'], creadoEn: serverTimestamp() });
  b.update(doc(d, col, id), { eliminado: true, eliminadoEn: serverTimestamp(), eliminadoPor: uid, auditoriaEliminacion: auditId });
  return b.commit();
}

test('Admin y Superadmin eliminan lógicamente un plato; los demás roles no', async () => {
  await assertSucceeds(soft('admin', 'carta', 'p1'));
  await env.withSecurityRulesDisabled((c) => setDoc(doc(c.firestore(), 'carta/p2'), { nombre: 'Otro', categoriaId: 'c1', precio: 1, disponible: true }));
  await assertSucceeds(soft('super', 'carta', 'p2'));
  for (const uid of ['w1', 'k', 'cash']) await assertFails(soft(uid, 'carta', 'p1'));
});

test('sin auditoría en el lote no se elimina', async () => {
  await assertFails(soft('admin', 'carta', 'p1', { skipAudit: true }));
});

test('un plato no se borra físicamente, ni lo hace otro rol con una categoría', async () => {
  await assertFails(deleteDoc(doc(db('admin'), 'carta/p1')));
  await assertFails(deleteDoc(doc(db('w1'), 'categorias/c1')));
  await assertSucceeds(deleteDoc(doc(db('admin'), 'categorias/c1')));
});

test('la eliminación lógica no puede tocar otros campos', async () => {
  const d = db('admin');
  const b = writeBatch(d);
  b.set(doc(d, 'auditoria', 'auX'), { accion: 'eliminar', actorUid: 'admin', actorNombre: 'Usuario admin', objetivo: 'p1', campos: [], creadoEn: serverTimestamp() });
  b.update(doc(d, 'carta/p1'), { eliminado: true, eliminadoEn: serverTimestamp(), eliminadoPor: 'admin', auditoriaEliminacion: 'auX', precio: 99 });
  await assertFails(b.commit());
});

test('mesa libre se borra; una con pedido activo no', async () => {
  await assertSucceeds(deleteDoc(doc(db('admin'), 'mesas/7')));
  await env.withSecurityRulesDisabled((c) => setDoc(doc(c.firestore(), 'mesas/8'), { capacidad: 4, activa: true, pedidoActivo: 'o1' }));
  await assertFails(deleteDoc(doc(db('admin'), 'mesas/8')));
  await assertFails(soft('admin', 'mesas', '8'));
});

test('receta: se borra por Admin, no por Cocina', async () => {
  await assertFails(deleteDoc(doc(db('k'), 'recetas/p1')));
  await assertSucceeds(deleteDoc(doc(db('admin'), 'recetas/p1')));
});

test('compra: pendiente se borra, recibida solo lógica', async () => {
  await assertSucceeds(deleteDoc(doc(db('admin'), 'compras/b1')));
  await assertFails(deleteDoc(doc(db('admin'), 'compras/b2')));
  await assertSucceeds(soft('admin', 'compras', 'b2'));
});

test('un insumo con movimientos no se borra; con historial solo lógica', async () => {
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'insumos/i1'), { nombre: 'Sal', unidad: 'kg', stock: 0, stockMinimo: 0, activo: true, ultimoMovimiento: 'm1' });
    await setDoc(doc(c.firestore(), 'insumos/i2'), { nombre: 'Ajo', unidad: 'kg', stock: 0, stockMinimo: 0, activo: true });
  });
  await assertFails(deleteDoc(doc(db('admin'), 'insumos/i1')));
  await assertSucceeds(soft('admin', 'insumos', 'i1'));
  await assertSucceeds(deleteDoc(doc(db('admin'), 'insumos/i2')));
});

test('utensilio con movimientos solo lógica; sin ellos se borra; Mesero no', async () => {
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'utensilios/u1'), { nombre: 'Plato', disponible: 0, enUso: 0, stockMinimo: 0, activo: true, versionCosto: 0, ultimoMovimiento: 'm1' });
    await setDoc(doc(c.firestore(), 'utensilios/u2'), { nombre: 'Vaso', disponible: 0, enUso: 0, stockMinimo: 0, activo: true, versionCosto: 0 });
  });
  await assertFails(deleteDoc(doc(db('admin'), 'utensilios/u1')));
  await assertSucceeds(soft('admin', 'utensilios', 'u1'));
  await assertFails(deleteDoc(doc(db('w1'), 'utensilios/u2')));
  await assertSucceeds(deleteDoc(doc(db('admin'), 'utensilios/u2')));
});
