// Reglas de la validación GPS de asistencia: configuración oficial, ubicación
// recalculada por el servidor, privacidad y depuración. Las coordenadas son de
// PRUEBA (no son las del restaurante).
const { test, before, after, beforeEach } = require('node:test');
const { assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, setDoc, getDoc, updateDoc, deleteField, writeBatch, serverTimestamp, Timestamp } = require('firebase/firestore');
const { createEnv, staff } = require('./support');

let env;
before(async () => { env = await createEnv(); });
after(() => env.cleanup());

const TOKEN = 'a'.repeat(32);
const TOKEN2 = 'b'.repeat(32);
const LAT = -12.05;
const LON = -77.05;
const COS = Math.cos((LAT * Math.PI) / 180);
const M = 111195;

const as = (uid) => env.authenticatedContext(uid, { email_verified: true }).firestore();

/** Mismo cálculo que la app y que las reglas. */
function distance(lat, lon) {
  const dy = (lat - LAT) * M;
  const dx = (lon - LON) * COS * M;
  return Math.sqrt(dx * dx + dy * dy);
}

/** Ubicación a [metrosNorte] del restaurante, evaluada como lo hace la app. */
function loc({ norte = 10, precisionM = 8, simulada = false, aproximada = false, radioM = 100, ...over } = {}) {
  const lat = LAT + norte / M;
  const d = distance(lat, LON);
  const reliable = !simulada && !aproximada && precisionM <= 50;
  const estado = !reliable ? 'precision' : d <= radioM ? 'dentro' : 'fuera';
  return {
    lat, lon: LON, precisionM, distanciaM: Math.round(d * 10) / 10, estado, radioM,
    capturadaEn: Timestamp.now(), simulada, aproximada, ...over,
  };
}

const configDoc = (over = {}) => ({
  latitud: LAT, longitud: LON, radioM: 100, precisionMaxM: 50, cosLat: COS,
  actualizadoEn: serverTimestamp(), ultimaAuditoriaId: 'aud1', ...over,
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'usuarios/super'), staff({ nombres: 'Sofia', rol: 'superadmin', numeroDocumento: '11111111' }));
    await setDoc(doc(db, 'usuarios/admin'), staff({ nombres: 'Adan', rol: 'admin', numeroDocumento: '22222222' }));
    await setDoc(doc(db, 'usuarios/mesero'), staff({ nombres: 'Mario', rol: 'mesero', numeroDocumento: '44444444' }));
    await setDoc(doc(db, 'usuarios/otro'), staff({ nombres: 'Olga', rol: 'cocina', numeroDocumento: '55555555' }));
    await setDoc(doc(db, `qrTokens/${TOKEN}`), {
      generadorUid: 'admin', generadorRol: 'admin', nombreMostrar: 'Adan', creadoEn: Timestamp.now(),
    });
    await setDoc(doc(db, `qrTokens/${TOKEN2}`), {
      generadorUid: 'admin', generadorRol: 'admin', nombreMostrar: 'Adan', creadoEn: Timestamp.now(),
    });
  });
});

async function seedConfig() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'configuracion/asistencia'), {
      latitud: LAT, longitud: LON, radioM: 100, precisionMaxM: 50, cosLat: COS, actualizadoEn: Timestamp.now(),
    });
  });
}

function entrada(db, uid, ubicacion, aid = 'asis1') {
  const b = writeBatch(db);
  b.set(doc(db, `asistencias/${aid}`), {
    uid, entrada: serverTimestamp(), salida: null, origen: 'qr', tokenId: TOKEN, regularizada: false,
    ...(ubicacion ? { ubicacionEntrada: ubicacion } : {}),
  });
  b.set(doc(db, `estadoAsistencia/${uid}`), { abierta: true, asistenciaId: aid, actualizadoEn: serverTimestamp(), tokenId: TOKEN });
  return b;
}

function salida(db, uid, ubicacion, aid = 'asis1') {
  const b = writeBatch(db);
  b.update(doc(db, `asistencias/${aid}`), {
    salida: serverTimestamp(), salidaTokenId: TOKEN2, ...(ubicacion ? { ubicacionSalida: ubicacion } : {}),
  });
  b.set(doc(db, `estadoAsistencia/${uid}`), { abierta: false, asistenciaId: aid, actualizadoEn: serverTimestamp(), tokenId: TOKEN2 });
  return b;
}

async function seedOpen(uid, ubicacion) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'asistencias/asis1'), {
      uid, entrada: Timestamp.fromMillis(Date.now() - 3600_000), salida: null, origen: 'qr',
      tokenId: 'old', regularizada: false, ...(ubicacion ? { ubicacionEntrada: ubicacion } : {}),
    });
    await setDoc(doc(db, `estadoAsistencia/${uid}`), { abierta: true, asistenciaId: 'asis1', actualizadoEn: Timestamp.now() });
  });
}

// --- Configuración oficial ---

test('Admin y Superadmin fijan la ubicación (con auditoría); otros no', async () => {
  for (const uid of ['admin', 'super']) {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'auditoria/aud1'), {
        accion: 'configurar_ubicacion', actorUid: uid, actorNombre: 'X', objetivo: 'ubicacion-asistencia',
        campos: [], creadoEn: Timestamp.now(),
      });
    });
    await assertSucceeds(setDoc(doc(as(uid), 'configuracion/asistencia'), configDoc()));
  }
  await assertFails(setDoc(doc(as('mesero'), 'configuracion/asistencia'), configDoc()));
});

test('la configuración exige auditoría, rangos válidos y un cosLat coherente', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'auditoria/aud1'), {
      accion: 'configurar_ubicacion', actorUid: 'admin', actorNombre: 'X', objetivo: 'ubicacion-asistencia',
      campos: [], creadoEn: Timestamp.now(),
    });
  });
  const db = as('admin');
  const ref = doc(db, 'configuracion/asistencia');
  await assertFails(setDoc(ref, configDoc({ ultimaAuditoriaId: 'nada' })));
  await assertFails(setDoc(ref, configDoc({ radioM: 5 })));
  await assertFails(setDoc(ref, configDoc({ radioM: 5000 })));
  await assertFails(setDoc(ref, configDoc({ latitud: 95 })));
  await assertFails(setDoc(ref, configDoc({ cosLat: 0.5 })));
  await assertFails(setDoc(doc(db, 'configuracion/otra'), configDoc()));
  await assertSucceeds(setDoc(ref, configDoc()));
});

test('la configuración la lee el personal con perfil activo, no quien no ha iniciado sesión', async () => {
  await seedConfig();
  await assertSucceeds(getDoc(doc(as('mesero'), 'configuracion/asistencia')));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'configuracion/asistencia')));
});

// --- Marcación con ubicación ---

test('con ubicación configurada, la entrada válida (dentro) se registra', async () => {
  await seedConfig();
  await assertSucceeds(entrada(as('mesero'), 'mesero', loc({ norte: 10 })).commit());
});

test('una marcación fuera del radio o con precisión insuficiente se guarda con ese estado', async () => {
  await seedConfig();
  await assertSucceeds(entrada(as('mesero'), 'mesero', loc({ norte: 500 })).commit());
  await assertSucceeds(entrada(as('otro'), 'otro', loc({ norte: 10, precisionM: 120 }), 'asis2').commit());
});

test('el estado y la distancia no pueden falsearse: el servidor los recalcula', async () => {
  await seedConfig();
  const db = as('mesero');
  const lejos = loc({ norte: 500 });
  await assertFails(entrada(db, 'mesero', { ...lejos, estado: 'dentro' }).commit());
  await assertFails(entrada(db, 'mesero', { ...lejos, distanciaM: 5 }).commit());
  const impreciso = loc({ norte: 10, precisionM: 120 });
  await assertFails(entrada(db, 'mesero', { ...impreciso, estado: 'dentro' }).commit());
  await assertFails(entrada(db, 'mesero', { ...loc({ norte: 10 }), precisionM: 8, simulada: true }).commit());
  await assertFails(entrada(db, 'mesero', { ...loc({ norte: 10 }), radioM: 5000 }).commit());
});

test('con ubicación configurada no se puede marcar sin ubicación ni con datos extra', async () => {
  await seedConfig();
  await assertFails(entrada(as('mesero'), 'mesero', null).commit());
  await assertFails(entrada(as('mesero'), 'mesero', { ...loc(), extra: 1 }).commit());
  await assertFails(entrada(as('mesero'), 'mesero', { ...loc(), lat: 'x' }).commit());
});

test('sin ubicación configurada la asistencia se registra sin ubicación y no admite una', async () => {
  await assertSucceeds(entrada(as('mesero'), 'mesero', null).commit());
  await assertFails(entrada(as('otro'), 'otro', loc(), 'asis2').commit());
});

test('la salida con ubicación válida se registra; la inconsistente o ausente, no', async () => {
  await seedConfig();
  await seedOpen('mesero', loc({ norte: 10 }));
  await assertFails(salida(as('mesero'), 'mesero', null).commit());
  await assertFails(salida(as('mesero'), 'mesero', { ...loc({ norte: 500 }), estado: 'dentro' }).commit());
  await assertSucceeds(salida(as('mesero'), 'mesero', loc({ norte: 15 })).commit());
  await env.withSecurityRulesDisabled(async (ctx) => {
    const d = (await getDoc(doc(ctx.firestore(), 'asistencias/asis1'))).data();
    if (!d.ubicacionEntrada || !d.ubicacionSalida) throw new Error('se conservan ambas ubicaciones');
  });
});

// --- Privacidad ---

test('cada trabajador lee solo sus registros; Admin y Superadmin leen todos', async () => {
  await seedConfig();
  await assertSucceeds(entrada(as('mesero'), 'mesero', loc()).commit());
  await assertSucceeds(getDoc(doc(as('mesero'), 'asistencias/asis1')));
  await assertFails(getDoc(doc(as('otro'), 'asistencias/asis1')));
  await assertSucceeds(getDoc(doc(as('admin'), 'asistencias/asis1')));
  await assertSucceeds(getDoc(doc(as('super'), 'asistencias/asis1')));
});

test('el trabajador no puede alterar luego su ubicación registrada', async () => {
  await seedConfig();
  await seedOpen('mesero', loc({ norte: 500 }));
  await assertFails(updateDoc(doc(as('mesero'), 'asistencias/asis1'), { ubicacionEntrada: loc({ norte: 10 }) }));
  await assertFails(updateDoc(doc(as('admin'), 'asistencias/asis1'), { ubicacionEntrada: loc({ norte: 10 }) }));
});

// --- Conservación ---

test('un Admin depura las coordenadas de marcaciones de más de 90 días; las recientes no', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const old = Timestamp.fromMillis(Date.now() - 100 * 86400_000);
    const recent = Timestamp.fromMillis(Date.now() - 10 * 86400_000);
    await setDoc(doc(db, 'asistencias/vieja'), { uid: 'mesero', entrada: old, salida: old, origen: 'qr', tokenId: 'x', regularizada: false, ubicacionEntrada: loc(), ubicacionSalida: loc() });
    await setDoc(doc(db, 'asistencias/reciente'), { uid: 'mesero', entrada: recent, salida: recent, origen: 'qr', tokenId: 'x', regularizada: false, ubicacionEntrada: loc() });
  });
  await assertFails(updateDoc(doc(as('admin'), 'asistencias/reciente'), { ubicacionEntrada: deleteField() }));
  await assertFails(updateDoc(doc(as('mesero'), 'asistencias/vieja'), { ubicacionEntrada: deleteField(), ubicacionSalida: deleteField() }));
  await assertFails(updateDoc(doc(as('admin'), 'asistencias/vieja'), { ubicacionEntrada: deleteField(), origen: 'regularizada' }));
  await assertSucceeds(updateDoc(doc(as('admin'), 'asistencias/vieja'), { ubicacionEntrada: deleteField(), ubicacionSalida: deleteField() }));
  await env.withSecurityRulesDisabled(async (ctx) => {
    const d = (await getDoc(doc(ctx.firestore(), 'asistencias/vieja'))).data();
    if (d.ubicacionEntrada || d.ubicacionSalida || d.uid !== 'mesero') throw new Error('solo se borran las coordenadas');
  });
});
