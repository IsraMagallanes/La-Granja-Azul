// Reglas de gestión de personal, bajas, restricciones y auditoría.
const { test, before, after, beforeEach } = require('node:test');
const { assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, setDoc, getDoc, updateDoc, writeBatch, serverTimestamp } = require('firebase/firestore');
const { createEnv, staff } = require('./support');

let env;
before(async () => { env = await createEnv(); });
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'usuarios/super'), staff({ nombres: 'Sofia', rol: 'superadmin', numeroDocumento: '11111111' }));
    await setDoc(doc(db, 'usuarios/admin'), staff({ nombres: 'Adan', rol: 'admin', numeroDocumento: '22222222' }));
    await setDoc(doc(db, 'usuarios/admin2'), staff({ nombres: 'Alba', rol: 'admin', numeroDocumento: '33333333' }));
    await setDoc(doc(db, 'usuarios/mesero'), staff({ nombres: 'Mario', rol: 'mesero', numeroDocumento: '44444444' }));
    await setDoc(doc(db, 'usuarios/baja'), staff({ nombres: 'Bruno', rol: 'cocina', estado: 'baja', activo: false, numeroDocumento: '55555555' }));
    await setDoc(doc(db, 'documentos/44444444'), { uid: 'mesero' });
    await setDoc(doc(db, 'correos/mario@granja.pe'), { uid: 'mesero' });
    await setDoc(doc(db, 'documentos/55555555'), { uid: 'baja' });
    await setDoc(doc(db, 'correos/bruno@granja.pe'), { uid: 'baja' });
  });
});

const as = (uid) => env.authenticatedContext(uid, { email_verified: true }).firestore();

/** Alta completa: ficha + índices + auditoría en un solo lote. */
function altaBatch(db, actor, uid, overrides = {}) {
  const data = staff({ nombres: 'Nuevo', apellidos: 'Trabajador', numeroDocumento: '66666666', ...overrides });
  const b = writeBatch(db);
  b.set(doc(db, 'auditoria/a1'), {
    accion: 'crear_trabajador', actorUid: actor, actorNombre: 'X', objetivo: uid, campos: [], creadoEn: serverTimestamp(),
  });
  b.set(doc(db, `usuarios/${uid}`), {
    ...data, ultimaAuditoriaId: 'a1', creadoEn: serverTimestamp(), creadoPor: actor, actualizadoEn: serverTimestamp(),
  });
  b.set(doc(db, `documentos/${data.numeroDocumento}`), { uid, creadoEn: serverTimestamp() });
  b.set(doc(db, `correos/${data.email}`), { uid, creadoEn: serverTimestamp() });
  return b;
}

test('admin crea un trabajador operativo', () =>
  assertSucceeds(altaBatch(as('admin'), 'admin', 'nuevo').commit()));

test('admin no crea administradores; superadmin sí', async () => {
  await assertFails(altaBatch(as('admin'), 'admin', 'nuevo', { rol: 'admin' }).commit());
  await assertSucceeds(altaBatch(as('super'), 'super', 'nuevo', { rol: 'admin' }).commit());
});

test('nadie crea superadmins desde la app', () =>
  assertFails(altaBatch(as('super'), 'super', 'nuevo', { rol: 'superadmin' }).commit()));

test('mesero no crea trabajadores', () =>
  assertFails(altaBatch(as('mesero'), 'mesero', 'nuevo').commit()));

test('documento duplicado se rechaza, incluso de un trabajador dado de baja', async () => {
  await assertFails(altaBatch(as('admin'), 'admin', 'n1', { numeroDocumento: '44444444' }).commit());
  await assertFails(altaBatch(as('admin'), 'admin', 'n2', { numeroDocumento: '55555555' }).commit());
});

test('correo duplicado se rechaza, incluso de un trabajador dado de baja', async () => {
  await assertFails(altaBatch(as('admin'), 'admin', 'n1', { email: 'mario@granja.pe' }).commit());
  await assertFails(altaBatch(as('admin'), 'admin', 'n2', { email: 'bruno@granja.pe' }).commit());
});

test('formatos inválidos se rechazan', async () => {
  await assertFails(altaBatch(as('admin'), 'admin', 'n', { numeroDocumento: '1234567' }).commit());
  await assertFails(altaBatch(as('admin'), 'admin', 'n', { celular: '12345678' }).commit());
  await assertFails(altaBatch(as('admin'), 'admin', 'n', { celularAlterno: '123' }).commit());
  await assertFails(altaBatch(as('admin'), 'admin', 'n', { email: 'sin-arroba' }).commit());
  await assertFails(altaBatch(as('admin'), 'admin', 'n', { email: 'Mayus@granja.pe' }).commit());
  await assertFails(altaBatch(as('admin'), 'admin', 'n', { tipoDocumento: 'ce', numeroDocumento: '123' }).commit());
  await assertSucceeds(altaBatch(as('admin'), 'admin', 'n', { tipoDocumento: 'ce', numeroDocumento: 'ABC123456' }).commit());
});

test('el alta sin auditoría se rechaza', async () => {
  const db = as('admin');
  const data = staff({ numeroDocumento: '66666666', nombres: 'Nuevo' });
  const b = writeBatch(db);
  b.set(doc(db, 'usuarios/nuevo'), {
    ...data, ultimaAuditoriaId: 'inexistente', creadoEn: serverTimestamp(), creadoPor: 'admin', actualizadoEn: serverTimestamp(),
  });
  b.set(doc(db, 'documentos/66666666'), { uid: 'nuevo', creadoEn: serverTimestamp() });
  b.set(doc(db, `correos/${data.email}`), { uid: 'nuevo', creadoEn: serverTimestamp() });
  await assertFails(b.commit());
});

function editBatch(db, actor, uid, changes, auditId = 'e1') {
  const b = writeBatch(db);
  b.set(doc(db, `auditoria/${auditId}`), {
    accion: 'editar_trabajador', actorUid: actor, actorNombre: 'X', objetivo: uid, campos: Object.keys(changes), creadoEn: serverTimestamp(),
  });
  b.update(doc(db, `usuarios/${uid}`), { ...changes, actualizadoEn: serverTimestamp(), ultimaAuditoriaId: auditId });
  return b;
}

test('admin edita datos de un trabajador operativo', () =>
  assertSucceeds(editBatch(as('admin'), 'admin', 'mesero', { celular: '911111111' }).commit()));

test('admin no edita a otro admin ni a un superadmin', async () => {
  await assertFails(editBatch(as('admin'), 'admin', 'admin2', { celular: '911111111' }).commit());
  await assertFails(editBatch(as('admin'), 'admin', 'super', { celular: '911111111' }).commit());
});

test('no hay escalamiento de privilegios', async () => {
  await assertFails(editBatch(as('admin'), 'admin', 'mesero', { rol: 'admin' }).commit());
  await assertFails(editBatch(as('admin'), 'admin', 'admin', { rol: 'superadmin' }).commit());
  await assertFails(editBatch(as('super'), 'super', 'mesero', { rol: 'superadmin' }).commit());
  await assertSucceeds(editBatch(as('super'), 'super', 'mesero', { rol: 'admin' }).commit());
});

test('nadie se edita a sí mismo', async () => {
  await assertFails(editBatch(as('admin'), 'admin', 'admin', { celular: '911111111' }).commit());
  await assertFails(editBatch(as('super'), 'super', 'super', { celular: '911111111' }).commit());
  await assertFails(editBatch(as('mesero'), 'mesero', 'mesero', { celular: '911111111' }).commit());
});

test('el correo no se puede modificar', async () => {
  await assertFails(editBatch(as('admin'), 'admin', 'mesero', { email: 'otro@granja.pe' }).commit());
});

/** Corrección del documento: ficha + índice nuevo + liberación del anterior. */
function documentFix(db, actor, uid, { tipo = 'dni', numero, old, createIndex = true, release = true } = {}) {
  const b = writeBatch(db);
  b.set(doc(db, 'auditoria/d1'), {
    accion: 'editar_trabajador', actorUid: actor, actorNombre: 'X', objetivo: uid,
    campos: ['tipoDocumento', 'numeroDocumento'], creadoEn: serverTimestamp(),
  });
  b.update(doc(db, `usuarios/${uid}`), {
    tipoDocumento: tipo, numeroDocumento: numero, actualizadoEn: serverTimestamp(), ultimaAuditoriaId: 'd1',
  });
  if (createIndex) b.set(doc(db, `documentos/${numero}`), { uid, creadoEn: serverTimestamp() });
  if (release && old) b.delete(doc(db, `documentos/${old}`));
  return b;
}

test('corregir el documento: conserva el uid, crea el índice nuevo y libera el anterior', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'asistencias/a1'), { uid: 'mesero', entrada: new Date() });
  });
  await assertSucceeds(documentFix(as('admin'), 'admin', 'mesero', { numero: '70123456', old: '44444444' }).commit());
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const u = await getDoc(doc(db, 'usuarios/mesero'));
    if (u.data().numeroDocumento !== '70123456') throw new Error('documento no actualizado');
    if (!(await getDoc(doc(db, 'documentos/70123456'))).exists()) throw new Error('falta índice nuevo');
    if ((await getDoc(doc(db, 'documentos/44444444'))).exists()) throw new Error('índice anterior sin liberar');
    if ((await getDoc(doc(db, 'asistencias/a1'))).data().uid !== 'mesero') throw new Error('asistencia desligada');
  });
  // El número liberado puede usarse para otro trabajador.
  await assertSucceeds(altaBatch(as('admin'), 'admin', 'n9', { numeroDocumento: '44444444' }).commit());
});

test('corregir el documento: de DNI a carné de extranjería', () =>
  assertSucceeds(documentFix(as('admin'), 'admin', 'mesero', { tipo: 'ce', numero: 'X12345678', old: '44444444' }).commit()));

test('corregir el documento: número de otro trabajador (activo o de baja) se rechaza', async () => {
  await assertFails(documentFix(as('admin'), 'admin', 'mesero', { numero: '55555555', old: '44444444', createIndex: false }).commit());
  await assertFails(documentFix(as('admin'), 'admin', 'mesero', { numero: '55555555', old: '44444444' }).commit());
});

test('corregir el documento: formato inválido o sin índice nuevo se rechaza', async () => {
  await assertFails(documentFix(as('admin'), 'admin', 'mesero', { numero: '1234', old: '44444444' }).commit());
  await assertFails(documentFix(as('admin'), 'admin', 'mesero', { tipo: 'dni', numero: 'ABC12345', old: '44444444' }).commit());
  await assertFails(documentFix(as('admin'), 'admin', 'mesero', { numero: '70123456', old: '44444444', createIndex: false }).commit());
});

test('corregir el documento: el índice a nombre de otro trabajador no se puede robar', async () => {
  const db = as('admin');
  const b = documentFix(db, 'admin', 'mesero', { numero: '70123456', old: '44444444', createIndex: false });
  b.set(doc(db, 'documentos/70123456'), { uid: 'admin2', creadoEn: serverTimestamp() });
  await assertFails(b.commit());
});

test('el índice de un documento solo se libera al corregir al trabajador', async () => {
  const db = as('admin');
  const solo = writeBatch(db);
  solo.delete(doc(db, 'documentos/44444444'));
  await assertFails(solo.commit());
  const baja = writeBatch(db);
  baja.delete(doc(db, 'documentos/55555555'));
  await assertFails(baja.commit());
});

/** Restricción previa sobre el documento del mesero (44444444), creada con reglas desactivadas. */
async function seedRestriction(numero = '44444444', extra = {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `restricciones/${numero}`), {
      estado: 'activa', establecidaPor: 'otro-super', actualizadoEn: new Date(), revisarEn: '2027-01-01', ultimaAuditoriaId: 'x', ...extra,
    });
    await setDoc(doc(db, `restricciones/${numero}/privado/detalle`), {
      justificacion: 'Justificación original', actorUid: 'otro-super', actualizadoEn: new Date(),
    });
  });
}

/** Corrección con traslado de la restricción (solo Superadmin). */
function fixWithMove(db, actor, { uid = 'mesero', numero = '70123456', old = '44444444', move = true, mark = true } = {}) {
  const b = documentFix(db, actor, uid, { numero, old });
  if (move) {
    b.set(doc(db, 'auditoria/t1'), { accion: 'trasladar_restriccion', actorUid: actor, actorNombre: 'X', objetivo: numero, campos: ['migradaDesde'], creadoEn: serverTimestamp() });
    b.set(doc(db, `restricciones/${numero}`), {
      estado: 'activa', establecidaPor: actor, actualizadoEn: serverTimestamp(), revisarEn: '2027-01-01', migradaDesde: old, ultimaAuditoriaId: 't1',
    });
    b.set(doc(db, `restricciones/${numero}/privado/detalle`), { justificacion: 'Justificación original', actorUid: actor, actualizadoEn: serverTimestamp() });
  }
  if (mark) {
    b.set(doc(db, 'auditoria/t2'), { accion: 'trasladar_restriccion', actorUid: actor, actorNombre: 'X', objetivo: old, campos: ['reemplazadaPor'], creadoEn: serverTimestamp() });
    b.update(doc(db, `restricciones/${old}`), { reemplazadaPor: numero, actualizadoEn: serverTimestamp(), ultimaAuditoriaId: 't2' });
  }
  return b;
}

test('restricción: un Admin no corrige el documento de quien tiene restricción', async () => {
  await seedRestriction();
  await assertFails(documentFix(as('admin'), 'admin', 'mesero', { numero: '70123456', old: '44444444' }).commit());
});

test('restricción: el Superadmin corrige y la traslada; el historial se conserva', async () => {
  await seedRestriction();
  await assertSucceeds(fixWithMove(as('super'), 'super').commit());
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const old = (await getDoc(doc(db, 'restricciones/44444444'))).data();
    const nuevo = (await getDoc(doc(db, 'restricciones/70123456'))).data();
    if (old.reemplazadaPor !== '70123456') throw new Error('anterior sin marcar');
    if (old.establecidaPor !== 'otro-super') throw new Error('se perdió el autor original');
    if (old.estado !== 'activa') throw new Error('se alteró el estado histórico');
    if (nuevo.migradaDesde !== '44444444' || nuevo.estado !== 'activa') throw new Error('nueva restricción incorrecta');
    const detalle = (await getDoc(doc(db, 'restricciones/44444444/privado/detalle'))).data();
    if (detalle.justificacion !== 'Justificación original') throw new Error('justificación anterior alterada');
    const copia = (await getDoc(doc(db, 'restricciones/70123456/privado/detalle'))).data();
    if (copia.justificacion !== 'Justificación original') throw new Error('justificación no trasladada');
  });
});

test('restricción: el Superadmin no puede corregir sin trasladarla ni dejarla sin marcar', async () => {
  await seedRestriction();
  await assertFails(documentFix(as('super'), 'super', 'mesero', { numero: '70123456', old: '44444444' }).commit());
  await assertFails(fixWithMove(as('super'), 'super', { mark: false }).commit());
  await assertFails(fixWithMove(as('super'), 'super', { move: false }).commit());
});

test('restricción: no se duplica si el documento nuevo ya tiene la suya', async () => {
  await seedRestriction();
  await seedRestriction('70123456');
  await assertFails(fixWithMove(as('super'), 'super').commit());
});

test('restricción: un documento sin restricción se corrige sin tocar las ajenas', async () => {
  await seedRestriction('99999999');
  await assertSucceeds(documentFix(as('admin'), 'admin', 'mesero', { numero: '70123456', old: '44444444' }).commit());
  await env.withSecurityRulesDisabled(async (ctx) => {
    const r = (await getDoc(doc(ctx.firestore(), 'restricciones/99999999'))).data();
    if (r.reemplazadaPor !== undefined) throw new Error('restricción ajena alterada');
  });
});

test('restricción: un Admin no puede marcar una restricción como reemplazada', async () => {
  await seedRestriction();
  await assertFails(updateDoc(doc(as('admin'), 'restricciones/44444444'), { reemplazadaPor: '1', actualizadoEn: serverTimestamp(), ultimaAuditoriaId: 'x' }));
});

test('la edición del documento exige rol autorizado y respeta la jerarquía', async () => {
  await assertFails(documentFix(as('mesero'), 'mesero', 'mesero', { numero: '70123456', old: '44444444' }).commit());
  await assertSucceeds(documentFix(as('super'), 'super', 'admin2', { numero: '70123456', old: '33333333', release: false }).commit());
});

test('corregir el documento no permite tocar campos protegidos en el mismo lote', async () => {
  for (const extra of [{ estado: 'baja' }, { activo: false }, { email: 'otro@granja.pe' }, { creadoPor: 'admin' }, { uid: 'otro' }, { rol: 'admin' }]) {
    const db = as('admin');
    const b = documentFix(db, 'admin', 'mesero', { numero: '70123456', old: '44444444' });
    b.update(doc(db, 'usuarios/mesero'), extra);
    await assertFails(b.commit());
  }
});

test('un índice de documento no se puede reasignar a otro trabajador', async () => {
  await assertFails(setDoc(doc(as('admin'), 'documentos/44444444'), { uid: 'admin2', creadoEn: serverTimestamp() }));
  await assertFails(setDoc(doc(as('super'), 'documentos/44444444'), { uid: 'admin2', creadoEn: serverTimestamp() }));
});

test('corregir el documento: mismas restricciones de jerarquía que cualquier edición', async () => {
  await assertFails(documentFix(as('admin'), 'admin', 'admin2', { numero: '70123456', old: '33333333', release: false }).commit());
  await assertFails(documentFix(as('mesero'), 'mesero', 'mesero', { numero: '70123456', old: '44444444' }).commit());
});

test('la edición sin auditoría se rechaza', () =>
  assertFails(updateOnly(as('admin'), 'mesero', { celular: '911111111' })));

async function updateOnly(db, uid, changes) {
  const b = writeBatch(db);
  b.update(doc(db, `usuarios/${uid}`), { ...changes, actualizadoEn: serverTimestamp(), ultimaAuditoriaId: 'nada' });
  return b.commit();
}

test('solo el superadmin autoriza a un admin a regularizar', async () => {
  await assertFails(editBatch(as('admin'), 'admin', 'mesero', { puedeRegularizar: true }).commit());
  await assertFails(editBatch(as('super'), 'super', 'mesero', { puedeRegularizar: true }).commit());
  await assertSucceeds(editBatch(as('super'), 'super', 'admin2', { puedeRegularizar: true }).commit());
});

function estadoBatch(db, actor, uid, { estado, tipo, motivo = 'Motivo suficientemente largo', bajaTipo }) {
  const b = writeBatch(db);
  b.set(doc(db, 'movimientosPersonal/m1'), {
    uid, tipo, estadoNuevo: estado, motivo, actorUid: actor, creadoEn: serverTimestamp(),
  });
  b.set(doc(db, 'auditoria/s1'), {
    accion: 'cambiar_estado', actorUid: actor, actorNombre: 'X', objetivo: uid, campos: ['estado'], creadoEn: serverTimestamp(),
  });
  const change = {
    estado, activo: estado === 'activo', ultimoMovimientoId: 'm1', actualizadoEn: serverTimestamp(), ultimaAuditoriaId: 's1',
  };
  if (bajaTipo) change.bajaTipo = bajaTipo;
  b.update(doc(db, `usuarios/${uid}`), change);
  return b;
}

test('baja lógica: el trabajador queda inactivo, con motivo y auditoría', async () => {
  await assertSucceeds(
    estadoBatch(as('admin'), 'admin', 'mesero', { estado: 'baja', tipo: 'renuncia', bajaTipo: 'renuncia' }).commit(),
  );
  await env.withSecurityRulesDisabled(async (ctx) => {
    const snap = await getDoc(doc(ctx.firestore(), 'usuarios/mesero'));
    if (snap.data().activo !== false || snap.data().estado !== 'baja') throw new Error('no quedó de baja');
  });
});

test('la baja exige motivo escrito y tipo coherente', async () => {
  await assertFails(estadoBatch(as('admin'), 'admin', 'mesero', { estado: 'baja', tipo: 'despido', bajaTipo: 'despido', motivo: 'corto' }).commit());
  await assertFails(estadoBatch(as('admin'), 'admin', 'mesero', { estado: 'baja', tipo: 'despido', bajaTipo: 'otro' }).commit());
  await assertFails(estadoBatch(as('admin'), 'admin', 'mesero', { estado: 'suspendido', tipo: 'renuncia', bajaTipo: 'renuncia' }).commit());
});

test('no se puede cambiar el estado sin registrar el movimiento', async () => {
  const db = as('admin');
  const b = writeBatch(db);
  b.set(doc(db, 'auditoria/s1'), {
    accion: 'cambiar_estado', actorUid: 'admin', actorNombre: 'X', objetivo: 'mesero', campos: ['estado'], creadoEn: serverTimestamp(),
  });
  b.update(doc(db, 'usuarios/mesero'), {
    estado: 'baja', activo: false, bajaTipo: 'otro', ultimoMovimientoId: 'm1', actualizadoEn: serverTimestamp(), ultimaAuditoriaId: 's1',
  });
  await assertFails(b.commit());
});

test('reactivar a un trabajador de baja exige motivo y queda auditado', async () => {
  await assertSucceeds(estadoBatch(as('admin'), 'admin', 'baja', { estado: 'activo', tipo: 'reactivacion' }).commit());
});

test('admin no da de baja a otro admin; nadie se da de baja a sí mismo', async () => {
  await assertFails(estadoBatch(as('admin'), 'admin', 'admin2', { estado: 'baja', tipo: 'otro', bajaTipo: 'otro' }).commit());
  await assertFails(estadoBatch(as('super'), 'super', 'super', { estado: 'baja', tipo: 'otro', bajaTipo: 'otro' }).commit());
  await assertSucceeds(estadoBatch(as('super'), 'super', 'admin2', { estado: 'suspendido', tipo: 'suspension', bajaTipo: 'suspension' }).commit());
});

test('los motivos confidenciales solo los lee el superadmin', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'movimientosPersonal/x'), { uid: 'mesero', motivo: 'secreto largo' });
  });
  await assertSucceeds(getDoc(doc(as('super'), 'movimientosPersonal/x')));
  await assertFails(getDoc(doc(as('admin'), 'movimientosPersonal/x')));
  await assertFails(getDoc(doc(as('mesero'), 'movimientosPersonal/x')));
});

function restriccionBatch(db, actor, documento, { estado = 'activa', justificacion = 'Justificación suficiente', revisarEn = '2027-01-01' } = {}) {
  const b = writeBatch(db);
  b.set(doc(db, 'auditoria/r1'), {
    accion: 'crear_restriccion', actorUid: actor, actorNombre: 'X', objetivo: documento, campos: [], creadoEn: serverTimestamp(),
  });
  b.set(doc(db, `restricciones/${documento}`), {
    estado, establecidaPor: actor, actualizadoEn: serverTimestamp(), revisarEn, ultimaAuditoriaId: 'r1',
  });
  b.set(doc(db, `restricciones/${documento}/privado/detalle`), {
    justificacion, actorUid: actor, actualizadoEn: serverTimestamp(),
  });
  return b;
}

test('solo el superadmin establece restricciones, con justificación y revisión', async () => {
  await assertFails(restriccionBatch(as('admin'), 'admin', '55555555').commit());
  await assertFails(restriccionBatch(as('super'), 'super', '55555555', { justificacion: 'corta' }).commit());
  await assertFails(restriccionBatch(as('super'), 'super', '55555555', { revisarEn: 'mañana' }).commit());
  await assertSucceeds(restriccionBatch(as('super'), 'super', '55555555').commit());
});

test('el admin ve el aviso de restricción pero no su justificación', async () => {
  await restriccionBatch(as('super'), 'super', '55555555').commit();
  await assertSucceeds(getDoc(doc(as('admin'), 'restricciones/55555555')));
  await assertFails(getDoc(doc(as('admin'), 'restricciones/55555555/privado/detalle')));
  await assertSucceeds(getDoc(doc(as('super'), 'restricciones/55555555/privado/detalle')));
});

test('una restricción no bloquea automáticamente una contratación', async () => {
  await restriccionBatch(as('super'), 'super', '77777777').commit();
  await assertSucceeds(altaBatch(as('admin'), 'admin', 'nuevo', { numeroDocumento: '77777777' }).commit());
});

test('la auditoría es append-only y solo la lee el superadmin', async () => {
  await altaBatch(as('admin'), 'admin', 'nuevo').commit();
  await assertSucceeds(getDoc(doc(as('super'), 'auditoria/a1')));
  await assertFails(getDoc(doc(as('admin'), 'auditoria/a1')));
  await assertFails(setDoc(doc(as('admin'), 'auditoria/a1'), { accion: 'x' }));
});

test('no se puede falsear al responsable de la auditoría', async () => {
  const db = as('admin');
  await assertFails(setDoc(doc(db, 'auditoria/falsa'), {
    accion: 'x', actorUid: 'super', actorNombre: 'S', objetivo: 'mesero', campos: [], creadoEn: serverTimestamp(),
  }));
});

test('el superadmin de la Fase 2 (perfil mínimo) lista, da de alta y administra sin migrar', async () => {
  const { getDocs, collection, Timestamp } = require('firebase/firestore');
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'usuarios/legacy'), {
      activo: true, creadoEn: Timestamp.now(), email: 'sprad@granjaazul.com', nombre: 'AdGjAzul', rol: 'superadmin',
    });
  });
  await assertSucceeds(getDocs(collection(as('legacy'), 'usuarios')));
  await assertSucceeds(altaBatch(as('legacy'), 'legacy', 'nuevo', { rol: 'admin' }).commit());
  await assertSucceeds(editBatch(as('legacy'), 'legacy', 'mesero', { celular: '911111111' }, 'e9').commit());
});

// --- Verificación de correo y activación ---

const asUnverified = (uid) => env.authenticatedContext(uid, { email_verified: false }).firestore();

test('con el correo sin verificar no hay acceso a datos, aunque el perfil esté activo', async () => {
  const { getDocs, collection } = require('firebase/firestore');
  await assertFails(getDocs(collection(asUnverified('super'), 'usuarios')));
  await assertFails(altaBatch(asUnverified('admin'), 'admin', 'nuevo').commit());
  await assertFails(getDoc(doc(asUnverified('admin'), 'usuarios/mesero')));
  await assertFails(setDoc(doc(asUnverified('super'), `qrTokens/${'a'.repeat(32)}`), {
    generadorUid: 'super', generadorRol: 'superadmin', nombreMostrar: 'Sofia', creadoEn: serverTimestamp(),
  }));
});

test('sin verificar solo puede leer su propio perfil (para mostrar la pantalla de verificación)', async () => {
  await assertSucceeds(getDoc(doc(asUnverified('mesero'), 'usuarios/mesero')));
  await assertFails(getDoc(doc(asUnverified('mesero'), 'usuarios/admin')));
});

test('activación: el trabajador verificado registra activadoEn una sola vez', async () => {
  const { updateDoc } = require('firebase/firestore');
  await assertSucceeds(updateDoc(doc(as('mesero'), 'usuarios/mesero'), { activadoEn: serverTimestamp() }));
  await assertFails(updateDoc(doc(as('mesero'), 'usuarios/mesero'), { activadoEn: serverTimestamp() }));
});

test('activación: exige correo verificado, hora del servidor y solo ese campo', async () => {
  const { updateDoc, Timestamp } = require('firebase/firestore');
  await assertFails(updateDoc(doc(asUnverified('mesero'), 'usuarios/mesero'), { activadoEn: serverTimestamp() }));
  await assertFails(updateDoc(doc(as('mesero'), 'usuarios/mesero'), { activadoEn: Timestamp.fromMillis(1) }));
  await assertFails(updateDoc(doc(as('mesero'), 'usuarios/mesero'), { activadoEn: serverTimestamp(), rol: 'admin' }));
  await assertFails(updateDoc(doc(as('mesero'), 'usuarios/mesero'), { activadoEn: serverTimestamp(), estado: 'baja' }));
});

test('activación: nadie activa a otro y un inactivo no se activa', async () => {
  const { updateDoc } = require('firebase/firestore');
  await assertFails(updateDoc(doc(as('otro'), 'usuarios/mesero'), { activadoEn: serverTimestamp() }));
  await assertFails(updateDoc(doc(as('admin'), 'usuarios/mesero'), { activadoEn: serverTimestamp() }));
  await assertFails(updateDoc(doc(as('baja'), 'usuarios/baja'), { activadoEn: serverTimestamp() }));
});

// --- Preferencias personales (tema, idioma, país y moneda) ---

const prefs = (over = {}) => ({ tema: 'oscuro', idioma: 'en', pais: 'US', moneda: 'USD', ...over });

test('preferencias: cada cuenta guarda las suyas y las vuelve a leer', async () => {
  await assertSucceeds(updateDoc(doc(as('mesero'), 'usuarios/mesero'), { preferencias: prefs() }));
  const snap = await getDoc(doc(as('mesero'), 'usuarios/mesero'));
  require('node:assert').deepEqual(snap.data().preferencias, prefs());
  // Cambiarlas de nuevo también está permitido (no es de un solo uso).
  await assertSucceeds(updateDoc(doc(as('mesero'), 'usuarios/mesero'), { preferencias: prefs({ tema: 'claro' }) }));
});

test('preferencias: también las guardan admin y superadmin en su propio perfil', async () => {
  await assertSucceeds(updateDoc(doc(as('admin'), 'usuarios/admin'), { preferencias: prefs() }));
  await assertSucceeds(updateDoc(doc(as('super'), 'usuarios/super'), { preferencias: prefs() }));
});

test('preferencias: nadie modifica las de otra cuenta, ni siquiera un admin', async () => {
  await assertFails(updateDoc(doc(as('admin'), 'usuarios/mesero'), { preferencias: prefs() }));
  await assertFails(updateDoc(doc(as('super'), 'usuarios/mesero'), { preferencias: prefs() }));
  await assertFails(updateDoc(doc(as('mesero'), 'usuarios/admin'), { preferencias: prefs() }));
});

test('preferencias: valores y claves fuera del catálogo se rechazan', async () => {
  const upd = (p) => updateDoc(doc(as('mesero'), 'usuarios/mesero'), { preferencias: p });
  await assertFails(upd(prefs({ tema: 'neon' })));
  await assertFails(upd(prefs({ idioma: 'fr' })));
  await assertFails(upd(prefs({ pais: 'BR' })));
  await assertFails(upd(prefs({ moneda: 'BTC' })));
  await assertFails(upd(prefs({ extra: 'x' })));
  await assertFails(upd({ tema: 'claro' }));
  await assertFails(upd('claro'));
});

test('preferencias: no sirven para tocar rol, estado ni otros campos', async () => {
  const ref = () => doc(as('mesero'), 'usuarios/mesero');
  await assertFails(updateDoc(ref(), { preferencias: prefs(), rol: 'admin' }));
  await assertFails(updateDoc(ref(), { preferencias: prefs(), activo: true, estado: 'activo', puedeRegularizar: true }));
  await assertFails(updateDoc(ref(), { rol: 'admin' }));
});

test('preferencias: exigen correo verificado y perfil activo', async () => {
  await assertFails(updateDoc(doc(asUnverified('mesero'), 'usuarios/mesero'), { preferencias: prefs() }));
  await assertFails(updateDoc(doc(as('baja'), 'usuarios/baja'), { preferencias: prefs() }));
});

test('preferencias: quedan guardadas en el perfil del propio trabajador', async () => {
  await assertSucceeds(updateDoc(doc(as('mesero'), 'usuarios/mesero'), { preferencias: prefs() }));
  await env.withSecurityRulesDisabled(async (ctx) => {
    const snap = await getDoc(doc(ctx.firestore(), 'usuarios/mesero'));
    require('node:assert').ok(snap.data().preferencias);
  });
});
