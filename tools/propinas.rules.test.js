// Reglas de la propina: registro propio (no es venta), creado en el lote del cobro
// con su auditoría; solo Admin/Superadmin editan o eliminan (con auditoría).
// Se ejecuta contra el emulador de Firestore; no toca el proyecto real.
const { test, before, after, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc, deleteDoc, writeBatch, serverTimestamp, Timestamp } = require('firebase/firestore');

let env;
const host = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8180').split(':');
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-la-granja-azul-propinas', firestore: {
    host: host[0], port: Number(host[1]),
    rules: fs.readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8') } });
});
after(async () => { await env?.cleanup(); });

const db = (uid) => env.authenticatedContext(uid, { email_verified: true }).firestore();
const now = () => serverTimestamp();

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const d = ctx.firestore();
    const roles = { cash: 'cajero', w1: 'mesero', admin: 'admin', super: 'superadmin', k: 'cocina' };
    for (const [uid, rol] of Object.entries(roles)) {
      await setDoc(doc(d, 'usuarios', uid), { rol, nombre: `Usuario ${uid}`, activo: true });
    }
    for (const uid of ['cash', 'w1', 'k']) await setDoc(doc(d, 'estadoAsistencia', uid), { abierta: true, asistenciaId: `a${uid}` });
    await setDoc(doc(d, 'mesas/1'), { numero: '1', capacidad: 4, activo: true, pedidoActivo: 'a' });
    await setDoc(doc(d, 'pedidos/a'), { mesaId: '1', meseroId: 'w1', meseroNombre: 'Usuario w1', estado: 'registrado',
      estadoCocina: 'entregado', revision: 5, cantidadDetalles: 1, detalleModificado: 'pollo', creadoEn: Timestamp.now(),
      registradoEn: Timestamp.now(), actualizadoEn: Timestamp.now() });
  });
  const c = db('cash');
  const b = writeBatch(c);
  b.set(doc(c, 'cajas', 'c1'), { estado: 'abierta', montoInicial: 10000, abiertaPor: 'cash',
    abiertaPorNombre: 'Usuario cash', abiertaEn: now() });
  b.set(doc(c, 'cajaActiva', 'actual'), { cajaId: 'c1', montoInicial: 10000, abiertaPor: 'cash',
    abiertaPorNombre: 'Usuario cash', abiertaEn: now() });
  await b.commit();
});

let n = 0;
const payment = (extra = {}) => ({ pedidoId: 'a', mesaId: '1', cajaId: 'c1', total: 5000, metodo: 'efectivo', recibido: 5000,
  vuelto: 0, desglose: { efectivo: 5000 }, cobradoPor: 'cash', cobradoPorNombre: 'Usuario cash', creadoEn: now(), ...extra });
const tipDoc = (auditId, extra = {}) => ({ pedidoId: 'a', mesaId: '1', cajaId: 'c1', monto: 500, metodo: 'efectivo',
  meseroId: 'w1', meseroNombre: 'Usuario w1', cobradoPor: 'cash', cobradoPorNombre: 'Usuario cash',
  auditoriaId: auditId, creadoEn: now(), ...extra });
const audit = (uid, accion, objetivo = 'a') => ({ accion, actorUid: uid, actorNombre: `Usuario ${uid}`, objetivo,
  campos: ['monto', 'metodo'], creadoEn: now() });

/** Cobro del pedido «a» con propina opcional (mismo lote que el pago). */
function charge({ uid = 'cash', pay = {}, tip, tipAudit = 'registrar_propina', skipAudit = false, tipUid = uid } = {}) {
  const d = db(uid);
  const b = writeBatch(d);
  const auditId = `au${++n}`;
  b.set(doc(d, 'pagos', 'a'), payment({ cobradoPor: uid, cobradoPorNombre: `Usuario ${uid}`, ...pay }));
  b.update(doc(d, 'pedidos', 'a'), { estado: 'pagado', revision: 6, actualizadoEn: now() });
  b.update(doc(d, 'mesas', '1'), { pedidoActivo: null });
  if (tip !== undefined) {
    if (!skipAudit) b.set(doc(d, 'auditoria', auditId), audit(uid, tipAudit));
    b.set(doc(d, 'propinas', 'a'), tipDoc(auditId, { cobradoPor: tipUid, cobradoPorNombre: `Usuario ${tipUid}`, ...tip }));
  }
  return b.commit();
}

test('el cajero cobra con propina en efectivo, Yape o Plin: pago, propina y auditoría en un lote', async () => {
  await assertSucceeds(charge({ tip: {} }));
  const t = (await getDoc(doc(db('admin'), 'propinas/a'))).data();
  assert.equal(t.monto, 500);
  assert.equal(t.metodo, 'efectivo');
  assert.equal(t.meseroId, 'w1');
  assert.equal(t.cajaId, 'c1');
  const p = (await getDoc(doc(db('admin'), 'pagos/a'))).data();
  assert.equal(p.total, 5000); // la propina no entra en la venta
  assert.equal(p.propina, undefined);
});

for (const metodo of ['yape', 'plin']) {
  test(`propina por ${metodo} con una venta distinta`, async () => {
    await assertSucceeds(charge({ pay: { metodo: 'tarjeta', desglose: { tarjeta: 5000 } }, tip: { metodo } }));
  });
}

test('Admin y Superadmin también pueden cobrar con propina', async () => {
  await assertSucceeds(charge({ uid: 'admin', tip: {} }));
});

test('un cobro sin propina sigue siendo válido', async () => {
  await assertSucceeds(charge());
});

test('la propina no admite Tarjeta, mixto ni otro método', async () => {
  for (const metodo of ['tarjeta', 'mixto', 'cheque', '']) await assertFails(charge({ tip: { metodo } }));
});

test('monto inválido: cero, negativo, decimal, texto o sobre el tope', async () => {
  for (const monto of [0, -100, 10.5, '500', 10000001, null]) await assertFails(charge({ tip: { monto } }));
});

test('no admite campos de más', async () => {
  await assertFails(charge({ tip: { extra: 1 } }));
});

test('mesero y mesa deben ser los del pedido', async () => {
  await assertFails(charge({ tip: { meseroId: 'k' } }));
  await assertFails(charge({ tip: { meseroNombre: 'Otro' } }));
  await assertFails(charge({ tip: { mesaId: '2' } }));
});

test('la propina debe ir en la caja abierta y a nombre de quien cobra', async () => {
  await assertFails(charge({ tip: { cajaId: 'c9' } }));
  await assertFails(charge({ tip: { cobradoPorNombre: 'Alguien' } }));
  await assertFails(charge({ tip: {}, tipUid: 'admin' }));
});

test('sin auditoría en el lote no se registra la propina', async () => {
  await assertFails(charge({ tip: {}, skipAudit: true }));
  await assertFails(charge({ tip: {}, tipAudit: 'otra_accion' }));
});

test('la propina no puede crearse sola ni después del pago', async () => {
  const c = db('cash');
  const b = writeBatch(c);
  b.set(doc(c, 'auditoria', 'solo'), audit('cash', 'registrar_propina'));
  b.set(doc(c, 'propinas', 'a'), tipDoc('solo'));
  await assertFails(b.commit()); // sin pago en el lote
  await assertSucceeds(charge());
  const late = writeBatch(c);
  late.set(doc(c, 'auditoria', 'tarde'), audit('cash', 'registrar_propina'));
  late.set(doc(c, 'propinas', 'a'), tipDoc('tarde'));
  await assertFails(late.commit()); // el pago ya existía
});

test('mesero, cocina y usuarios sin sesión no crean ni leen propinas', async () => {
  await assertSucceeds(charge({ tip: {} }));
  for (const uid of ['w1', 'k']) await assertFails(getDoc(doc(db(uid), 'propinas/a')));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'propinas/a')));
  await assertSucceeds(getDoc(doc(db('cash'), 'propinas/a')));
  await assertSucceeds(getDoc(doc(db('super'), 'propinas/a')));
  const w = db('w1');
  const b = writeBatch(w);
  b.set(doc(w, 'auditoria', 'w'), audit('w1', 'registrar_propina'));
  b.set(doc(w, 'propinas', 'z'), tipDoc('w', { pedidoId: 'z', cobradoPor: 'w1', cobradoPorNombre: 'Usuario w1' }));
  await assertFails(b.commit());
});

test('el cajero no puede auditar otras acciones', async () => {
  await assertFails(setDoc(doc(db('cash'), 'auditoria', 'x'), audit('cash', 'editar_trabajador')));
});

// ------------------------------------------------------------- edición y borrado

function edit(uid, changes, { auditAction = 'editar_propina', skipAudit = false } = {}) {
  const d = db(uid);
  const b = writeBatch(d);
  const auditId = `ed${++n}`;
  if (!skipAudit) b.set(doc(d, 'auditoria', auditId), audit(uid, auditAction));
  b.update(doc(d, 'propinas', 'a'), { auditoriaId: auditId, editadoPor: uid, editadoEn: now(), ...changes });
  return b.commit();
}

function remove(uid, { skipAudit = false } = {}) {
  const d = db(uid);
  const b = writeBatch(d);
  const auditId = `rm${++n}`;
  if (!skipAudit) b.set(doc(d, 'auditoria', auditId), audit(uid, 'eliminar_propina'));
  b.update(doc(d, 'propinas', 'a'), { eliminado: true, eliminadoEn: now(), eliminadoPor: uid, auditoriaEliminacion: auditId });
  return b.commit();
}

test('Admin y Superadmin editan monto y método con auditoría', async () => {
  await assertSucceeds(charge({ tip: {} }));
  await assertSucceeds(edit('admin', { monto: 800 }));
  await assertSucceeds(edit('super', { metodo: 'yape' }));
  const t = (await getDoc(doc(db('admin'), 'propinas/a'))).data();
  assert.equal(t.monto, 800);
  assert.equal(t.metodo, 'yape');
});

test('editar exige auditoría, solo toca monto y método y valida el nuevo valor', async () => {
  await assertSucceeds(charge({ tip: {} }));
  await assertFails(edit('admin', { monto: 800 }, { skipAudit: true }));
  await assertFails(edit('admin', { monto: 800 }, { auditAction: 'otra' }));
  await assertFails(edit('admin', { monto: 0 }));
  await assertFails(edit('admin', { metodo: 'tarjeta' }));
  await assertFails(edit('admin', { meseroId: 'k' }));
  await assertFails(edit('admin', { cajaId: 'c9' }));
  await assertFails(edit('admin', { cobradoPor: 'admin' }));
});

test('cajero, mesero y cocina no editan ni eliminan la propina', async () => {
  await assertSucceeds(charge({ tip: {} }));
  for (const uid of ['cash', 'w1', 'k']) {
    await assertFails(edit(uid, { monto: 800 }));
    await assertFails(remove(uid));
  }
});

test('Admin y Superadmin eliminan (lógico) con auditoría; no hay borrado físico', async () => {
  await assertSucceeds(charge({ tip: {} }));
  await assertFails(remove('admin', { skipAudit: true }));
  await assertSucceeds(remove('admin'));
  assert.equal((await getDoc(doc(db('admin'), 'propinas/a'))).data().eliminado, true);
  await assertFails(edit('admin', { monto: 900 })); // eliminada: ya no se edita
  await assertFails(deleteDoc(doc(db('admin'), 'propinas/a')));
  await assertFails(deleteDoc(doc(db('super'), 'propinas/a')));
  await assertFails(deleteDoc(doc(db('cash'), 'propinas/a')));
});

test('Superadmin elimina la propina', async () => {
  await assertSucceeds(charge({ tip: {} }));
  await assertSucceeds(remove('super'));
});

// ------------------------------------------------------------------ cierre de caja

function close(extra = {}) {
  const d = db('cash');
  const b = writeBatch(d);
  b.update(doc(d, 'cajas', 'c1'), { estado: 'cerrada', cerradaPor: 'cash', cerradaPorNombre: 'Usuario cash', cerradaEn: now(),
    esperadoEfectivo: 15500, montoContado: 15500, diferencia: 0, ventasEfectivo: 5000, ventasOtros: 0, ingresos: 0, egresos: 0,
    cantidadVentas: 1, notasCierre: '', ...extra });
  b.delete(doc(d, 'cajaActiva', 'actual'));
  return b.commit();
}

test('el cierre guarda las propinas por método y sigue valiendo sin ellas', async () => {
  await assertSucceeds(close({ propinas: { efectivo: 500, yape: 300, plin: 0 } }));
  const c = (await getDoc(doc(db('admin'), 'cajas/c1'))).data();
  assert.deepEqual(c.propinas, { efectivo: 500, yape: 300, plin: 0 });
});

test('el cierre sin propinas (cajas anteriores) sigue siendo válido', async () => {
  await assertSucceeds(close());
});

test('propinas del cierre inválidas: método desconocido, faltante, negativo o no entero', async () => {
  for (const propinas of [{ efectivo: 500, yape: 0 }, { efectivo: 500, yape: 0, plin: 0, tarjeta: 1 },
    { efectivo: -1, yape: 0, plin: 0 }, { efectivo: 1.5, yape: 0, plin: 0 }, [500], 'x']) {
    await assertFails(close({ propinas }));
  }
});
