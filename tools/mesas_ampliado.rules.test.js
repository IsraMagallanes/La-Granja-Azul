// Pedidos sin mesa / para llevar, colaboración entre meseros y unión de mesas.
// Se ejecuta contra el emulador de Firestore.
const { test, before, after, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, getDoc, getDocs, collection, setDoc, updateDoc, writeBatch, serverTimestamp, Timestamp, deleteField, query, where } = require('firebase/firestore');

let env;
const host = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8180').split(':');
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-la-granja-azul-ampliado', firestore: {
    host: host[0], port: Number(host[1]),
    rules: fs.readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8') } });
});
after(async () => { await env?.cleanup(); });

const ROLES = { w1: 'mesero', w2: 'mesero', w3: 'mesero', cash: 'cajero', cash2: 'cajero', k: 'cocina',
  admin: 'admin', super: 'superadmin', off: 'mesero' };
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const d = ctx.firestore();
    for (const [uid, rol] of Object.entries(ROLES)) await setDoc(doc(d, 'usuarios', uid), { rol, nombre: `Usuario ${uid}`, activo: true });
    for (const uid of ['w1', 'w2', 'w3', 'cash', 'cash2', 'k']) await setDoc(doc(d, 'estadoAsistencia', uid), { abierta: true, asistenciaId: `a${uid}` });
    await setDoc(doc(d, 'estadoAsistencia', 'off'), { abierta: false, asistenciaId: 'aoff' });
    await setDoc(doc(d, 'categorias/aves'), { nombre: 'Aves', activo: true });
    await setDoc(doc(d, 'carta/pollo'), { nombre: 'Pollo', descripcion: 'Brasa', categoriaId: 'aves', precio: 25.5, imagenUrl: '', disponible: true });
    await setDoc(doc(d, 'carta/chicha'), { nombre: 'Chicha', descripcion: 'Morada', categoriaId: 'aves', precio: 6, imagenUrl: '', disponible: true });
    for (const n of ['1', '2', '3', '4', '5']) await setDoc(doc(d, 'mesas', n), { numero: n, capacidad: 4, activo: true, pedidoActivo: null });
  });
});
const db = (uid) => { const d = env.authenticatedContext(uid, { email_verified: true }).firestore(); d.uid = uid; return d; };
const now = () => serverTimestamp();
const seed = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));
const tableOf = async (id) => (await getDoc(doc(db('admin'), 'mesas', id))).data();
const orderOf = async (id) => (await getDoc(doc(db('admin'), 'pedidos', id))).data();

function orderData(uid, extra = {}) {
  return { tipo: 'mesa', mesaId: '1', meseroId: uid, meseroNombre: `Usuario ${uid}`, estado: 'abierto', revision: 0,
    cantidadDetalles: 0, detalleModificado: '', creadoEn: now(), actualizadoEn: now(), ...extra };
}
const takeaway = (uid, tipo = 'paraLlevar', extra = {}) => orderData(uid, { tipo, mesaId: '', ...extra });
const openTable = (database, id, mesa = '1') => setDoc(doc(database, 'pedidos', id), orderData(database.uid, { mesaId: mesa }));
const openTakeaway = (database, id, tipo = 'paraLlevar') => setDoc(doc(database, 'pedidos', id), takeaway(database.uid, tipo));

/** Agrega (o edita/retira) un plato como lo hace la app: detalle + pedido (+ mesa) en una transacción. */
async function item(database, id, { dish = 'pollo', mode = 'add', quantity = 2, patch = {} } = {}) {
  const { runTransaction } = require('firebase/firestore');
  return runTransaction(database, async (tx) => {
    const ref = doc(database, 'pedidos', id);
    const order = (await tx.get(ref)).data();
    const table = order.mesaId ? doc(database, 'mesas', order.mesaId) : null;
    const linked = table ? (await tx.get(table)).data().pedidoActivo : null;
    const line = doc(database, 'pedidos', id, 'detalles', dish);
    const existing = (await tx.get(line)).data();
    const menu = (await tx.get(doc(database, 'carta', dish))).data();
    if (mode === 'add') {
      tx.set(line, { nombre: menu.nombre, precio: menu.precio, cantidad: quantity, observaciones: '',
        agregadoPor: database.uid, agregadoPorNombre: `Usuario ${database.uid}`, agregadoEn: now(), ...patch });
    } else if (mode === 'edit') tx.set(line, { ...existing, cantidad: quantity, ...patch });
    else tx.delete(line);
    const count = order.cantidadDetalles + (mode === 'add' ? 1 : mode === 'remove' ? -1 : 0);
    if (table) {
      if (mode === 'add' && order.cantidadDetalles === 0) { if (linked === null) tx.update(table, { pedidoActivo: id }); }
      else if (count === 0 && linked === id) tx.update(table, { pedidoActivo: null });
    }
    tx.update(ref, { revision: order.revision + 1, cantidadDetalles: count, detalleModificado: dish, actualizadoEn: now() });
  });
}
/** Cambia el estado del pedido (registrar/cancelar) y libera la mesa solo si es suya. */
async function setStatus(database, id, state, extra = {}, groupMode = 'full') {
  const { runTransaction } = require('firebase/firestore');
  return runTransaction(database, async (tx) => {
    const ref = doc(database, 'pedidos', id);
    const o = (await tx.get(ref)).data();
    const table = o.mesaId ? doc(database, 'mesas', o.mesaId) : null;
    const tableData = table ? (await tx.get(table)).data() : null;
    const linked = tableData ? tableData.pedidoActivo : null;
    const why = state === 'cancelado' ? { motivoCancelacion: 'Cliente se fue', canceladoPor: database.uid }
      : { estadoCocina: 'pendiente', registradoEn: now() };
    tx.update(ref, { estado: state, revision: o.revision + 1, actualizadoEn: now(), ...why, ...extra });
    if (state === 'cancelado' && table && linked === id) {
      const members = tableData.grupo || [];
      // Si era el pedido de un grupo, la misma operación lo separa (como la app).
      if (members.length && groupMode !== 'keep') {
        const audit = doc(collection(database, 'auditoria'));
        if (groupMode !== 'noAudit') tx.set(audit, { accion: 'separar_mesas', actorUid: database.uid, actorNombre: `Usuario ${database.uid}`,
          objetivo: o.mesaId, campos: ['automática: cancelación', ...members], creadoEn: now() });
        tx.update(table, { pedidoActivo: null, grupo: groupMode === 'membersOnly' ? members : [], ultimaAuditoriaId: audit.id });
        if (groupMode !== 'leaderOnly') for (const m of members) tx.update(doc(database, 'mesas', m), { unidaA: null });
      } else tx.update(table, { pedidoActivo: null });
    }
  });
}
/** Colaborar: escritura sin leer el pedido (conocer el id no da acceso), con su auditoría en el mismo lote. */
async function join(database, id, { accion = 'colaborar_pedido', name = `Usuario ${database.uid}`, skipAudit = false, extra = {} } = {}) {
  const batch = writeBatch(database);
  const audit = doc(collection(database, 'auditoria'));
  if (!skipAudit) batch.set(audit, { accion, actorUid: database.uid, actorNombre: name, objetivo: id, campos: [], creadoEn: now() });
  batch.update(doc(database, 'pedidos', id), { [`colaboradores.${database.uid}`]: name, ultimaAuditoriaId: audit.id,
    actualizadoEn: now(), ...extra });
  return batch.commit();
}
const kitchen = (id, to) => seed((d) => updateDoc(doc(d, 'pedidos', id), { estadoCocina: to }));

// ------------------------------------------------ Correcciones pendientes
test('un pedido vacío se cancela aunque la mesa esté desactivada; el primer plato exige mesa activa', async () => {
  await openTable(db('w1'), 'a');
  await updateDoc(doc(db('admin'), 'mesas/1'), { activo: false });
  await assertFails(item(db('w1'), 'a')); // no se ocupa una mesa desactivada
  await assertSucceeds(setStatus(db('w1'), 'a', 'cancelado'));
  assert.equal((await orderOf('a')).estado, 'cancelado');
});

// ------------------------------------------------ Pedidos sin mesa / para llevar
test('mesero, cajero, admin y superadmin crean pedidos sin mesa y para llevar; cocina no', async () => {
  for (const uid of ['w1', 'cash', 'admin', 'super']) {
    await assertSucceeds(openTakeaway(db(uid), `t-${uid}`, 'paraLlevar'));
    await assertSucceeds(openTakeaway(db(uid), `s-${uid}`, 'sinMesa'));
  }
  await assertFails(openTakeaway(db('k'), 'x'));
  await assertFails(openTakeaway(db('off'), 'x')); // sin jornada abierta
  assert.equal((await orderOf('t-cash')).mesaId, '');
});

test('un cajero no abre pedidos de mesa; un pedido sin mesa no admite mesa ni tipo inventado', async () => {
  await assertFails(openTable(db('cash'), 'a'));
  await assertFails(setDoc(doc(db('w1'), 'pedidos/x'), takeaway('w1', 'paraLlevar', { mesaId: '1' })));
  await assertFails(setDoc(doc(db('w1'), 'pedidos/y'), takeaway('w1', 'volando')));
  await assertFails(setDoc(doc(db('w1'), 'pedidos/z'), orderData('w1', { mesaId: '' })));
  await assertFails(setDoc(doc(db('w1'), 'pedidos/c'), takeaway('w1', 'paraLlevar', { colaboradores: { w2: 'Usuario w2' } })));
});

test('un pedido sin mesa no ocupa, libera ni altera ninguna mesa', async () => {
  await openTakeaway(db('cash'), 't');
  await assertSucceeds(item(db('cash'), 't'));
  assert.equal((await tableOf('1')).pedidoActivo, null);
  const d = db('cash');
  const batch = writeBatch(d);
  batch.update(doc(d, 'mesas/1'), { pedidoActivo: 't' });
  await assertFails(batch.commit());
  // Ni siquiera con el mesero responsable de una mesa ocupada: no libera la ajena.
  await openTable(db('w1'), 'a');
  await item(db('w1'), 'a');
  await assertSucceeds(setStatus(db('cash'), 't', 'cancelado'));
  assert.equal((await tableOf('1')).pedidoActivo, 'a');
});

test('el responsable (cajero) llena, registra y entrega su pedido; otro cajero o mesero no lo toca', async () => {
  await openTakeaway(db('cash'), 't', 'sinMesa');
  await assertSucceeds(item(db('cash'), 't'));
  await assertFails(item(db('cash2'), 't', { dish: 'chicha' }));
  await assertFails(item(db('w1'), 't', { dish: 'chicha' }));
  await assertFails(setStatus(db('cash2'), 't', 'registrado'));
  await assertSucceeds(setStatus(db('cash'), 't', 'registrado'));
  const deliver = (uid) => updateDoc(doc(db(uid), 'pedidos/t'), { estadoCocina: 'entregado', entregadoEn: now(), revision: 3, actualizadoEn: now() });
  await kitchen('t', 'listo');
  await assertFails(deliver('cash2'));
  await assertFails(deliver('w1'));
  await assertSucceeds(deliver('cash'));
});

test('cobrar un pedido sin mesa no exige ni toca mesa alguna', async () => {
  await seed(async (d) => {
    await setDoc(doc(d, 'pedidos/t'), takeaway('cash', 'paraLlevar', { estado: 'registrado', estadoCocina: 'entregado',
      revision: 5, cantidadDetalles: 1, detalleModificado: 'pollo', creadoEn: Timestamp.now(), registradoEn: Timestamp.now(),
      actualizadoEn: Timestamp.now() }));
    await setDoc(doc(d, 'cajas/c1'), { estado: 'abierta', montoInicial: 10000, abiertaPor: 'cash', abiertaPorNombre: 'Usuario cash', abiertaEn: Timestamp.now() });
    await setDoc(doc(d, 'cajaActiva/actual'), { cajaId: 'c1', montoInicial: 10000, abiertaPor: 'cash', abiertaPorNombre: 'Usuario cash', abiertaEn: Timestamp.now() });
  });
  const cash = db('cash');
  const batch = writeBatch(cash);
  batch.set(doc(cash, 'pagos/t'), { pedidoId: 't', mesaId: '', cajaId: 'c1', total: 2550, metodo: 'efectivo', recibido: 3000, vuelto: 450,
    cobradoPor: 'cash', cobradoPorNombre: 'Usuario cash', creadoEn: now() });
  batch.update(doc(cash, 'pedidos/t'), { estado: 'pagado', revision: 6, actualizadoEn: now() });
  await assertSucceeds(batch.commit());
  assert.equal((await orderOf('t')).estado, 'pagado');
});

test('cancelar: el responsable cancela un pedido sin mesa abierto; un registrado solo el admin', async () => {
  await openTakeaway(db('w1'), 't');
  await assertFails(setStatus(db('w2'), 't', 'cancelado'));
  await assertSucceeds(setStatus(db('w1'), 't', 'cancelado'));
  await openTakeaway(db('w1'), 'u');
  await item(db('w1'), 'u');
  await setStatus(db('w1'), 'u', 'registrado');
  await assertFails(setStatus(db('w1'), 'u', 'cancelado'));
  await assertSucceeds(setStatus(db('admin'), 'u', 'cancelado'));
});

// ------------------------------------------------ Colaboración entre meseros
test('colaborar: otro mesero se suma con su auditoría; el responsable no cambia', async () => {
  await openTable(db('w1'), 'a');
  await item(db('w1'), 'a');
  await assertSucceeds(join(db('w2'), 'a'));
  const o = await orderOf('a');
  assert.equal(o.meseroId, 'w1');
  assert.deepEqual(Object.keys(o.colaboradores), ['w2']);
  assert.equal(o.colaboradores.w2, 'Usuario w2');
  const audits = await getDocs(collection(db('super'), 'auditoria'));
  assert.equal(audits.docs.filter((x) => x.data().accion === 'colaborar_pedido' && x.data().objetivo === 'a').length, 1);
});

test('colaborar: sin auditoría, con otro nombre o acción, repetido, el responsable, otros roles o pedido registrado, no', async () => {
  await openTable(db('w1'), 'a');
  await item(db('w1'), 'a');
  await assertFails(join(db('w2'), 'a', { skipAudit: true }));
  await assertFails(join(db('w2'), 'a', { name: 'Otra persona' }));
  await assertFails(join(db('w2'), 'a', { accion: 'unir_mesas' }));
  await assertFails(join(db('w2'), 'a', { extra: { meseroId: 'w2' } }));
  await assertFails(join(db('w1'), 'a')); // el responsable ya lo es
  for (const uid of ['cash', 'k', 'off']) await assertFails(join(db(uid), 'a'));
  await assertSucceeds(join(db('w2'), 'a'));
  await assertFails(join(db('w2'), 'a')); // ya colabora
  await setStatus(db('w1'), 'a', 'registrado');
  await assertFails(join(db('w3'), 'a')); // ya no admite cambios
});

test('conocer el id de un pedido no da acceso: ni leerlo, ni sus platos, ni colaborar en uno vacío o sin mesa', async () => {
  await openTable(db('w1'), 'a');
  await openTable(db('w1'), 'e', '2'); // vacío: no ocupa mesa
  await item(db('w1'), 'a');
  await assertFails(getDoc(doc(db('w2'), 'pedidos/a')));
  await assertFails(getDoc(doc(db('w2'), 'pedidos/a/detalles/pollo')));
  await assertFails(getDocs(collection(db('w2'), 'pedidos/a/detalles')));
  await assertFails(item(db('w2'), 'a'));
  // Un pedido vacío (no ocupa su mesa) y uno sin mesa no admiten colaborar.
  await assertFails(join(db('w2'), 'e'));
  await openTakeaway(db('w1'), 't');
  await assertFails(join(db('w2'), 't'));
  // Colaborando por el flujo autorizado, sí lee su pedido (y solo ese).
  await assertSucceeds(join(db('w2'), 'a'));
  await assertSucceeds(getDoc(doc(db('w2'), 'pedidos/a')));
  await assertSucceeds(getDoc(doc(db('w2'), 'pedidos/a/detalles/pollo')));
  await assertFails(getDoc(doc(db('w2'), 'pedidos/e')));
  await assertFails(getDoc(doc(db('w3'), 'pedidos/a')));
});

test('las consultas exactas de la app (reutilizar pedido vacío / para llevar) están permitidas y no filtran pedidos ajenos', async () => {
  await openTable(db('w1'), 'a');
  await openTakeaway(db('cash'), 't');
  const mine = (d, ...f) => getDocs(query(collection(d, 'pedidos'), ...f));
  // FirestoreOrderRepository.openOrder: mesaId + meseroId + estado.
  await assertSucceeds(mine(db('w1'), where('mesaId', '==', '1'), where('meseroId', '==', 'w1'), where('estado', '==', 'abierto')));
  // openTakeaway: meseroId + estado + tipo (mesero y cajero).
  await assertSucceeds(mine(db('cash'), where('meseroId', '==', 'cash'), where('estado', '==', 'abierto'), where('tipo', '==', 'paraLlevar')));
  await assertSucceeds(mine(db('w1'), where('meseroId', '==', 'w1'), where('estado', '==', 'abierto'), where('tipo', '==', 'sinMesa')));
  // Un mesero no puede consultar por mesa ni por el responsable de otro.
  await assertFails(mine(db('w2'), where('mesaId', '==', '1'), where('estado', '==', 'abierto')));
  await assertFails(mine(db('w2'), where('meseroId', '==', 'w1')));
  // Colaborar no le abre el listado general, solo su propio pedido.
  await item(db('w1'), 'a');
  await join(db('w2'), 'a');
  await assertFails(mine(db('w2'), where('mesaId', '==', '1'), where('estado', '==', 'abierto')));
  await assertSucceeds(getDoc(doc(db('w2'), 'pedidos/a')));
});

test('colaborar: solo agrega, no quita ni reemplaza a otros', async () => {
  await openTable(db('w1'), 'a');
  await item(db('w1'), 'a');
  await join(db('w2'), 'a');
  const d = db('w3');
  const batch = writeBatch(d);
  const audit = doc(collection(d, 'auditoria'));
  batch.set(audit, { accion: 'colaborar_pedido', actorUid: 'w3', actorNombre: 'Usuario w3', objetivo: 'a', campos: [], creadoEn: now() });
  batch.update(doc(d, 'pedidos/a'), { colaboradores: { w3: 'Usuario w3' }, ultimaAuditoriaId: audit.id, revision: 4, actualizadoEn: now() });
  await assertFails(batch.commit()); // reemplaza a w2
  await assertFails(updateDoc(doc(db('w2'), 'pedidos/a'), { [`colaboradores.w2`]: deleteField(), revision: 3, actualizadoEn: now() }));
});

test('el colaborador agrega platos con su autoría; edita o retira solo los suyos', async () => {
  await openTable(db('w1'), 'a');
  await item(db('w1'), 'a'); // pollo, de w1
  await assertFails(item(db('w2'), 'a', { dish: 'chicha' })); // aún no colabora
  await join(db('w2'), 'a');
  await assertSucceeds(item(db('w2'), 'a', { dish: 'chicha' }));
  const line = (await getDoc(doc(db('admin'), 'pedidos/a/detalles/chicha'))).data();
  assert.equal(line.agregadoPor, 'w2');
  assert.equal(line.agregadoPorNombre, 'Usuario w2');
  assert.ok(line.agregadoEn);
  // No firma por otro ni inventa la autoría.
  await assertFails(item(db('w2'), 'a', { dish: 'pollo', mode: 'edit' })); // plato de w1
  await assertFails(item(db('w2'), 'a', { dish: 'pollo', mode: 'remove' }));
  // Edita y retira lo suyo; el responsable edita lo de todos.
  await assertSucceeds(item(db('w2'), 'a', { dish: 'chicha', mode: 'edit', quantity: 3 }));
  await assertSucceeds(item(db('w1'), 'a', { dish: 'chicha', mode: 'edit', quantity: 1 }));
  await assertSucceeds(item(db('w2'), 'a', { dish: 'chicha', mode: 'remove' }));
});

test('el colaborador no puede firmar a nombre de otro ni cambiar la fecha', async () => {
  await openTable(db('w1'), 'a');
  await item(db('w1'), 'a', { dish: 'chicha' });
  await join(db('w2'), 'a');
  await assertFails(item(db('w2'), 'a', { patch: { agregadoPor: 'w1', agregadoPorNombre: 'Usuario w1' } }));
  await assertFails(item(db('w2'), 'a', { patch: { agregadoPorNombre: 'Falso' } }));
  await assertFails(item(db('w2'), 'a', { patch: { agregadoEn: Timestamp.fromMillis(1000) } }));
  await assertSucceeds(item(db('w2'), 'a'));
});

test('el colaborador no cancela, no registra ni cambia nada administrativo', async () => {
  await openTable(db('w1'), 'a');
  await item(db('w1'), 'a');
  await join(db('w2'), 'a');
  await assertFails(setStatus(db('w2'), 'a', 'cancelado'));
  await assertFails(setStatus(db('w2'), 'a', 'registrado'));
  await assertFails(updateDoc(doc(db('w2'), 'pedidos/a'), { meseroId: 'w2', revision: 3, actualizadoEn: now() }));
  assert.equal((await tableOf('1')).pedidoActivo, 'a');
  // El responsable sí.
  await assertSucceeds(setStatus(db('w1'), 'a', 'registrado'));
});

test('quien retira el último plato libera la mesa, sea el responsable o el colaborador que lo agregó', async () => {
  await openTable(db('w1'), 'a');
  await item(db('w1'), 'a', { dish: 'chicha' });
  await join(db('w2'), 'a');
  await assertSucceeds(item(db('w1'), 'a', { dish: 'chicha', mode: 'remove' })); // el responsable retira el suyo: libera
  assert.equal((await tableOf('1')).pedidoActivo, null);
  await assertFails(join(db('w3'), 'a')); // ya no ocupa la mesa: no admite colaborar
  await item(db('w2'), 'a');
  assert.equal((await tableOf('1')).pedidoActivo, 'a');
  await assertSucceeds(item(db('w2'), 'a', { mode: 'remove' }));
  assert.equal((await tableOf('1')).pedidoActivo, null);
});

test('un mesero ajeno no lista pedidos de otros ni toca un pedido registrado', async () => {
  await openTable(db('w1'), 'a');
  await item(db('w1'), 'a');
  await assertFails(getDocs(collection(db('w2'), 'pedidos')));
  await join(db('w2'), 'a');
  await setStatus(db('w1'), 'a', 'registrado');
  await assertSucceeds(getDoc(doc(db('w2'), 'pedidos/a'))); // colaborador: sigue leyendo
  await assertFails(getDoc(doc(db('w3'), 'pedidos/a')));
  await assertFails(item(db('w2'), 'a', { dish: 'chicha' })); // registrado: inmutable
});

// ------------------------------------------------ Unir y separar mesas
/** Une `leader` con `members` en un lote, como la app, con su auditoría. */
function group(database, leader, members, { accion = 'unir_mesas', skipAudit = false, memberPatch = {}, only } = {}) {
  const batch = writeBatch(database);
  const audit = doc(collection(database, 'auditoria'));
  if (!skipAudit) batch.set(audit, { accion, actorUid: database.uid, actorNombre: `Usuario ${database.uid}`, objetivo: leader, campos: members, creadoEn: now() });
  if (only !== 'members') batch.update(doc(database, 'mesas', leader), { grupo: members, ultimaAuditoriaId: audit.id });
  if (only !== 'leader') for (const m of members) batch.update(doc(database, 'mesas', m), { unidaA: leader, ...memberPatch });
  return batch.commit();
}
function ungroup(database, leader, members, { accion = 'separar_mesas', only } = {}) {
  const batch = writeBatch(database);
  const audit = doc(collection(database, 'auditoria'));
  batch.set(audit, { accion, actorUid: database.uid, actorNombre: `Usuario ${database.uid}`, objetivo: leader, campos: members, creadoEn: now() });
  if (only !== 'members') batch.update(doc(database, 'mesas', leader), { grupo: [], ultimaAuditoriaId: audit.id });
  if (only !== 'leader') for (const m of members) batch.update(doc(database, 'mesas', m), { unidaA: null });
  return batch.commit();
}

test('unir mesas libres: mesero y admin; hasta 4 mesas; queda registrada en auditoría', async () => {
  await assertSucceeds(group(db('w1'), '1', ['2', '3', '4']));
  assert.deepEqual((await tableOf('1')).grupo, ['2', '3', '4']);
  for (const m of ['2', '3', '4']) assert.equal((await tableOf(m)).unidaA, '1');
  assert.equal((await tableOf('5')).unidaA, undefined);
  const audits = await getDocs(collection(db('super'), 'auditoria'));
  assert.ok(audits.docs.some((a) => a.data().accion === 'unir_mesas' && a.data().objetivo === '1'));
});

test('unir: no se une con cocina/caja, sin auditoría, con auditoría ajena, a medias ni con más de 4 mesas', async () => {
  for (const uid of ['k', 'cash']) await assertFails(group(db(uid), '1', ['2']));
  await assertFails(group(db('w1'), '1', ['2'], { skipAudit: true }));
  await assertFails(group(db('w1'), '1', ['2'], { accion: 'colaborar_pedido' }));
  await assertFails(group(db('w1'), '1', ['2'], { only: 'leader' }));
  await assertFails(group(db('w1'), '1', ['2'], { only: 'members' }));
  await assertFails(group(db('w1'), '1', ['1']));
  await assertFails(group(db('w1'), '1', ['2', '2']));
  await assertFails(group(db('w1'), '1', ['2', '3', '4', '5']));
  await assertFails(group(db('off'), '1', ['2']));
});

test('unir: una mesa con pedido activo no se une automáticamente; tampoco una ya unida', async () => {
  await openTable(db('w1'), 'a', '2');
  await item(db('w1'), 'a');
  await assertFails(group(db('w1'), '1', ['2'])); // la mesa 2 tiene pedido
  await assertFails(group(db('w1'), '2', ['1'])); // la principal tiene pedido
  assert.equal((await tableOf('1')).grupo, undefined);
  await group(db('w1'), '3', ['4']);
  await assertFails(group(db('w1'), '1', ['4'])); // ya unida a la 3
  await assertFails(group(db('w1'), '4', ['5'])); // una unida no puede ser principal
});

test('un pedido sin ocupar la mesa unida: se abre en la principal y la ocupa solo ella', async () => {
  await group(db('w1'), '1', ['2', '3']);
  await assertFails(openTable(db('w1'), 'x', '2')); // no se abre pedido en una mesa unida
  await openTable(db('w1'), 'a', '1');
  await assertSucceeds(item(db('w1'), 'a'));
  assert.equal((await tableOf('1')).pedidoActivo, 'a');
  assert.equal((await tableOf('2')).pedidoActivo, null);
  assert.equal((await tableOf('3')).pedidoActivo, null);
  // Ni forzando la mesa unida a nombre del pedido.
  const d = db('w1');
  const batch = writeBatch(d);
  batch.update(doc(d, 'mesas/2'), { pedidoActivo: 'a' });
  await assertFails(batch.commit());
});

test('con el pedido del grupo activo no se separa; al cancelar o cobrar, el grupo queda libre y se separa', async () => {
  await group(db('w1'), '1', ['2', '3', '4']);
  await openTable(db('w1'), 'a', '1');
  await item(db('w1'), 'a');
  await assertFails(ungroup(db('w1'), '1', ['2', '3', '4']));
  await assertFails(ungroup(db('w1'), '1', ['2', '3', '4'], { only: 'members' }));
  // Cancelar a medias no vale: sin auditoría, solo la principal o solo las unidas.
  for (const mode of ['noAudit', 'leaderOnly', 'membersOnly']) {
    await assertFails(setStatus(db('w1'), 'a', 'cancelado', {}, mode));
  }
  assert.equal((await orderOf('a')).estado, 'abierto');
  assert.equal((await tableOf('1')).pedidoActivo, 'a');
  // Cancelar el pedido del grupo libera TODAS las mesas y deshace la unión.
  await assertSucceeds(setStatus(db('w1'), 'a', 'cancelado'));
  assert.equal((await tableOf('1')).pedidoActivo, null);
  assert.deepEqual((await tableOf('1')).grupo, []);
  for (const m of ['2', '3', '4']) assert.equal((await tableOf(m)).unidaA, null);
  const audits = await getDocs(collection(db('super'), 'auditoria'));
  const sep = audits.docs.filter((a) => a.data().accion === 'separar_mesas' && a.data().objetivo === '1');
  assert.equal(sep.length, 1);
  assert.deepEqual(sep[0].data().campos, ['automática: cancelación', '2', '3', '4']);
  // El historial del pedido se conserva.
  assert.equal((await orderOf('a')).estado, 'cancelado');
  assert.equal((await getDoc(doc(db('admin'), 'pedidos/a/detalles/pollo'))).exists(), true);
  // Y las mesas pueden unirse de nuevo o abrir pedidos propios.
  await assertSucceeds(openTable(db('w1'), 'b', '2'));
});

test('cancelar un pedido de grupo sin deshacerlo también es válido (no bloquea las mesas)', async () => {
  await group(db('w1'), '1', ['2']);
  await openTable(db('w1'), 'a', '1');
  await item(db('w1'), 'a');
  await assertSucceeds(setStatus(db('w1'), 'a', 'cancelado', {}, 'keep'));
  assert.equal((await tableOf('1')).pedidoActivo, null);
  assert.deepEqual((await tableOf('1')).grupo, ['2']);
  await assertSucceeds(ungroup(db('w1'), '1', ['2'])); // sigue pudiéndose separar a mano
});

test('el admin cancela un pedido registrado de un grupo y lo separa; el mesero no', async () => {
  await group(db('w1'), '1', ['2']);
  await openTable(db('w1'), 'a', '1');
  await item(db('w1'), 'a');
  await setStatus(db('w1'), 'a', 'registrado');
  await assertFails(setStatus(db('w1'), 'a', 'cancelado')); // el mesero no cancela un registrado
  await assertSucceeds(setStatus(db('admin'), 'a', 'cancelado'));
  assert.equal((await tableOf('1')).pedidoActivo, null);
  assert.equal((await tableOf('2')).unidaA, null);
});

test('un cajero no separa mesas por su cuenta: solo al cobrar el pedido del grupo', async () => {
  await group(db('w1'), '1', ['2']);
  await assertFails(ungroup(db('cash'), '1', ['2']));
  await assertFails(updateDoc(doc(db('cash'), 'mesas/2'), { unidaA: null }));
});

test('cobrar el pedido de un grupo libera todas las mesas, separa el grupo y deja un solo pago', async () => {
  await group(db('w1'), '1', ['2', '3', '4']); // el grupo más grande: es el cobro más costoso para las reglas
  await seed(async (d) => {
    await setDoc(doc(d, 'mesas/1'), { numero: '1', capacidad: 4, activo: true, pedidoActivo: 'a', grupo: ['2', '3', '4'], ultimaAuditoriaId: 'x' });
    await setDoc(doc(d, 'pedidos/a'), orderData('w1', { estado: 'registrado', estadoCocina: 'entregado', revision: 5, cantidadDetalles: 1,
      detalleModificado: 'pollo', creadoEn: Timestamp.now(), registradoEn: Timestamp.now(), actualizadoEn: Timestamp.now() }));
    await setDoc(doc(d, 'cajas/c1'), { estado: 'abierta', montoInicial: 10000, abiertaPor: 'cash', abiertaPorNombre: 'Usuario cash', abiertaEn: Timestamp.now() });
    await setDoc(doc(d, 'cajaActiva/actual'), { cajaId: 'c1', montoInicial: 10000, abiertaPor: 'cash', abiertaPorNombre: 'Usuario cash', abiertaEn: Timestamp.now() });
  });
  const cash = db('cash');
  const pay = (mode = 'plain') => {
    const batch = writeBatch(cash);
    batch.set(doc(cash, 'pagos/a'), { pedidoId: 'a', mesaId: '1', cajaId: 'c1', total: 5100, metodo: 'efectivo', recibido: 6000, vuelto: 900,
      cobradoPor: 'cash', cobradoPorNombre: 'Usuario cash', creadoEn: now() });
    batch.update(doc(cash, 'pedidos/a'), { estado: 'pagado', revision: 6, actualizadoEn: now() });
    if (mode === 'plain') batch.update(doc(cash, 'mesas/1'), { pedidoActivo: null });
    else {
      const audit = doc(collection(cash, 'auditoria'));
      if (mode !== 'noAudit') batch.set(audit, { accion: 'separar_mesas', actorUid: 'cash', actorNombre: 'Usuario cash', objetivo: '1',
        campos: ['automática: cobro', '2', '3', '4'], creadoEn: now() });
      batch.update(doc(cash, 'mesas/1'), { pedidoActivo: null, grupo: mode === 'membersOnly' ? ['2', '3', '4'] : [], ultimaAuditoriaId: audit.id });
      if (mode === 'partial') batch.update(doc(cash, 'mesas/2'), { unidaA: null }); // suelta solo una: la 3 y la 4 quedarían atadas
      else if (mode !== 'leaderOnly') for (const m of ['2', '3', '4']) batch.update(doc(cash, `mesas/${m}`), { unidaA: null });
    }
    return batch.commit();
  };
  for (const mode of ['noAudit', 'leaderOnly', 'membersOnly', 'partial']) await assertFails(pay(mode));
  assert.equal((await orderOf('a')).estado, 'registrado');
  await assertSucceeds(pay('full'));
  // Cobrar libera la principal Y suelta la unida: nada queda bloqueado.
  assert.equal((await tableOf('1')).pedidoActivo, null);
  assert.deepEqual((await tableOf('1')).grupo, []);
  for (const m of ['2', '3', '4']) assert.equal((await tableOf(m)).unidaA, null);
  const audits = await getDocs(collection(db('super'), 'auditoria'));
  assert.ok(audits.docs.some((a) => a.data().accion === 'separar_mesas' && a.data().actorUid === 'cash'));
  await assertFails(pay('full')); // un pedido no se cobra dos veces
  await assertSucceeds(openTable(db('w1'), 'n', '2')); // la mesa 2 vuelve a atenderse sola
});

test('las mesas unidas no se desactivan ni se editan por fuera del procedimiento', async () => {
  await group(db('w1'), '1', ['2']);
  for (const m of ['1', '2']) await assertFails(updateDoc(doc(db('admin'), 'mesas', m), { activo: false }));
  await assertSucceeds(updateDoc(doc(db('admin'), 'mesas/1'), { capacidad: 8 }));
  await assertFails(updateDoc(doc(db('admin'), 'mesas/3'), { grupo: ['4'] }));
  await assertFails(updateDoc(doc(db('w1'), 'mesas/3'), { unidaA: '1' })); // sin pasar por la principal
  await assertFails(setDoc(doc(db('admin'), 'mesas/9'), { numero: '9', capacidad: 4, activo: true, pedidoActivo: null, grupo: ['1'] }));
});
