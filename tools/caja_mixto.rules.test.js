// Reglas del pago con desglose (pago mixto) y de la solicitud de comprobante.
// Se ejecuta contra el emulador de Firestore; no toca el proyecto real.
const { test, before, after, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc, writeBatch, serverTimestamp, Timestamp } = require('firebase/firestore');

let env;
const host = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8180').split(':');
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-la-granja-azul-mixto', firestore: {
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
    for (const [uid, rol] of Object.entries({ cash: 'cajero', w1: 'mesero', admin: 'admin' })) {
      await setDoc(doc(d, 'usuarios', uid), { rol, nombre: `Usuario ${uid}`, activo: true });
    }
    for (const uid of ['cash', 'w1']) await setDoc(doc(d, 'estadoAsistencia', uid), { abierta: true, asistenciaId: `a${uid}` });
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

// Pago de S/ 50.00 (5000 centavos) con los campos que se indiquen.
function payment(extra = {}) {
  return { pedidoId: 'a', mesaId: '1', cajaId: 'c1', total: 5000, metodo: 'mixto', recibido: 5000, vuelto: 0,
    desglose: { yape: 3000, efectivo: 2000 }, cobradoPor: 'cash', cobradoPorNombre: 'Usuario cash', creadoEn: now(), ...extra };
}
function charge(pay) {
  const database = db('cash');
  const batch = writeBatch(database);
  batch.set(doc(database, 'pagos', 'a'), pay);
  batch.update(doc(database, 'pedidos', 'a'), { estado: 'pagado', revision: 6, actualizadoEn: now() });
  batch.update(doc(database, 'mesas', '1'), { pedidoActivo: null });
  return batch.commit();
}

test('pago mixto Yape + efectivo: se guarda el desglose y el pedido queda pagado', async () => {
  await assertSucceeds(charge(payment()));
  const p = (await getDoc(doc(db('admin'), 'pagos/a'))).data();
  assert.equal(p.metodo, 'mixto');
  assert.deepEqual(p.desglose, { yape: 3000, efectivo: 2000 });
  assert.equal(p.total, 5000);
});

test('pago mixto con vuelto solo si hay efectivo y recibido = total + vuelto', async () => {
  await assertSucceeds(charge(payment({ recibido: 6000, vuelto: 1000 })));
});

test('pago mixto sin efectivo no admite vuelto', async () => {
  await assertFails(charge(payment({ desglose: { yape: 3000, tarjeta: 2000 }, recibido: 5500, vuelto: 500 })));
  await assertSucceeds(charge(payment({ desglose: { yape: 3000, tarjeta: 2000 } })));
});

test('tres y cuatro métodos son válidos; el total debe cuadrar exacto', async () => {
  await assertSucceeds(charge(payment({ desglose: { efectivo: 1000, tarjeta: 1000, yape: 1000, plin: 2000 } })));
});

test('desglose inválido: suma distinta, importes no positivos, métodos repetidos o desconocidos', async () => {
  const bad = [
    { desglose: { yape: 3000, efectivo: 1999 } }, // falta 1 centavo
    { desglose: { yape: 3000, efectivo: 2001 } }, // sobra 1 centavo
    { desglose: { yape: 5000, efectivo: 0 } }, // importe cero
    { desglose: { yape: 6000, efectivo: -1000 } }, // negativo
    { desglose: { yape: 2500.5, efectivo: 2499.5 } }, // no entero
    { desglose: { yape: 3000, cheque: 2000 } }, // método desconocido
    { desglose: { yape: 5000 } }, // «mixto» con un solo método
    { desglose: {} }, // vacío
    { desglose: [3000, 2000] }, // no es un mapa
    { desglose: { yape: '3000', efectivo: 2000 } }, // texto
    { metodo: 'cheque' },
    { metodo: 'yape' }, // método único pero con dos importes
    { recibido: 5001 }, // recibido sin vuelto que lo explique
  ];
  for (const extra of bad) await assertFails(charge(payment(extra)));
});

test('un pago de un solo método con desglose debe coincidir con su método y total', async () => {
  await assertSucceeds(charge(payment({ metodo: 'yape', desglose: { yape: 5000 } })));
});

test('un método único no puede traer el desglose de otro', async () => {
  await assertFails(charge(payment({ metodo: 'yape', desglose: { efectivo: 5000 } })));
  await assertFails(charge(payment({ metodo: 'efectivo', desglose: { yape: 5000 } })));
});

test('los pagos anteriores (sin desglose) siguen siendo válidos y «mixto» exige desglose', async () => {
  const legacy = payment();
  delete legacy.desglose;
  await assertFails(charge({ ...legacy })); // metodo mixto sin desglose
  await assertSucceeds(charge({ ...legacy, metodo: 'efectivo', recibido: 6000, vuelto: 1000 }));
});

test('solicitud de comprobante: boleta con y sin datos, y factura completa', async () => {
  await assertSucceeds(charge(payment({ comprobante: { tipo: 'boleta', estado: 'pendienteEmision' } })));
});

test('boleta con DNI y nombre', async () => {
  await assertSucceeds(charge(payment({ comprobante: { tipo: 'boleta', estado: 'pendienteEmision', documento: '12345678', nombre: 'Ana Pérez' } })));
});

test('factura con RUC, razón social y dirección fiscal', async () => {
  const comprobante = { tipo: 'factura', estado: 'pendienteEmision', documento: '20123456789',
    razonSocial: 'Empresa SAC', direccionFiscal: 'Av. Principal 123, Chincha' };
  await assertSucceeds(charge(payment({ comprobante })));
  const stored = (await getDoc(doc(db('admin'), 'pagos/a'))).data().comprobante;
  assert.equal(stored.estado, 'pendienteEmision');
  assert.equal(stored.numero, undefined); // nunca hay número oficial
});

test('comprobante inválido o que simule una emisión se rechaza', async () => {
  const factura = { tipo: 'factura', estado: 'pendienteEmision', documento: '20123456789',
    razonSocial: 'Empresa SAC', direccionFiscal: 'Av. Principal 123, Chincha' };
  const bad = [
    { ...factura, estado: 'emitido' }, // no se puede declarar emitido
    { ...factura, numero: 'F001-1' }, // sin números de comprobante
    { ...factura, qr: 'x' },
    { ...factura, documento: '1234' },
    { ...factura, documento: '30123456789' }, // prefijo inexistente
    { ...factura, razonSocial: '' },
    { ...factura, direccionFiscal: '' },
    { tipo: 'factura', estado: 'pendienteEmision' }, // factura sin datos
    { tipo: 'boleta', estado: 'pendienteEmision', documento: '123' },
    { tipo: 'boleta', estado: 'pendienteEmision', razonSocial: 'X SAC' },
    { tipo: 'nota', estado: 'pendienteEmision' },
    'factura',
  ];
  for (const comprobante of bad) await assertFails(charge(payment({ comprobante })));
});

test('un cobro no puede sustituir el pago ya registrado', async () => {
  await assertSucceeds(charge(payment()));
  await assertFails(setDoc(doc(db('cash'), 'pagos', 'a'), payment({ metodo: 'yape', desglose: { yape: 5000 } })));
});
