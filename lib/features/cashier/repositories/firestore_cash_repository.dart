import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/config/firestore_paths.dart';
import '../../../core/error/app_failure.dart';
import '../../audit/models/audit_entry.dart';
import '../../tables/repositories/group_dissolution.dart';
import '../models/cash_models.dart';
import '../models/payment_plan.dart';
import '../models/receipt_request.dart';
import '../models/tip.dart';
import 'cash_repository.dart';
import '../../../core/l10n/current_l10n.dart';

class FirestoreCashRepository implements CashRepository {
  FirestoreCashRepository(this._db);
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _lock =>
      _db.collection(FirestorePaths.cajaActiva).doc('actual');
  CollectionReference<Map<String, dynamic>> get _boxes =>
      _db.collection(FirestorePaths.cajas);

  Future<String> _nameOf(Transaction tx, String uid) async {
    final profile = (await tx.get(
      _db.collection(FirestorePaths.usuarios).doc(uid),
    )).data();
    if (profile == null) {
      throw AppFailure(currentL10n.msgCashierNoSeEncontroTu);
    }
    return profile['nombre'] as String;
  }

  @override
  Stream<CashBox?> watchOpenBox() => _lock.snapshots().map((s) {
    final d = s.data();
    if (d == null) return null;
    return CashBox.fromMap(d['cajaId'] as String, {...d, 'estado': 'abierta'});
  });

  @override
  Stream<List<CashBox>> watchBoxes() => _boxes
      .orderBy('abiertaEn', descending: true)
      .limit(60)
      .snapshots()
      .map((s) => [for (final d in s.docs) CashBox.fromMap(d.id, d.data())]);

  @override
  Stream<List<Payment>> watchPayments({String? boxId, DateTime? since}) {
    Query<Map<String, dynamic>> query = _db.collection(FirestorePaths.pagos);
    if (boxId != null) query = query.where('cajaId', isEqualTo: boxId);
    if (since != null) {
      query = query.where(
        'creadoEn',
        isGreaterThanOrEqualTo: Timestamp.fromDate(since),
      );
    }
    return query.snapshots().map(
      (s) => [for (final d in s.docs) Payment.fromMap(d.id, d.data())]
        ..sort(
          (a, b) => (b.at ?? DateTime(1970)).compareTo(a.at ?? DateTime(1970)),
        ),
    );
  }

  @override
  Stream<List<Tip>> watchTips({String? boxId, DateTime? since}) {
    Query<Map<String, dynamic>> query = _db.collection(FirestorePaths.propinas);
    if (boxId != null) query = query.where('cajaId', isEqualTo: boxId);
    if (since != null) {
      query = query.where(
        'creadoEn',
        isGreaterThanOrEqualTo: Timestamp.fromDate(since),
      );
    }
    return query.snapshots().map(
      (s) => [
        for (final d in s.docs)
          if (!Tip.isDeleted(d.data())) Tip.fromMap(d.id, d.data()),
      ],
    );
  }

  @override
  Stream<List<CashMovement>> watchMovements(String boxId) => _db
      .collection(FirestorePaths.movimientosCaja)
      .where('cajaId', isEqualTo: boxId)
      .snapshots()
      .map(
        (s) => [for (final d in s.docs) CashMovement.fromMap(d.id, d.data())]
          ..sort(
            (a, b) =>
                (b.at ?? DateTime(1970)).compareTo(a.at ?? DateTime(1970)),
          ),
      );

  @override
  Future<String> openBox(int initialCents, {required String actorUid}) async {
    final ref = _boxes.doc();
    await _db.runTransaction((tx) async {
      if ((await tx.get(_lock)).exists) {
        throw AppFailure(currentL10n.msgCashierYaHayUnaCaja);
      }
      final name = await _nameOf(tx, actorUid);
      tx.set(ref, {
        'estado': 'abierta',
        'montoInicial': initialCents,
        'abiertaPor': actorUid,
        'abiertaPorNombre': name,
        'abiertaEn': FieldValue.serverTimestamp(),
      });
      tx.set(_lock, {
        'cajaId': ref.id,
        'montoInicial': initialCents,
        'abiertaPor': actorUid,
        'abiertaPorNombre': name,
        'abiertaEn': FieldValue.serverTimestamp(),
      });
    });
    return ref.id;
  }

  @override
  Future<void> addMovement(
    String boxId,
    MovementType type,
    int cents,
    String concept, {
    required String actorUid,
  }) => _db.runTransaction((tx) async {
    final lock = (await tx.get(_lock)).data();
    if (lock == null || lock['cajaId'] != boxId) {
      throw AppFailure(currentL10n.msgCashierLaCajaYaNo);
    }
    tx.set(_db.collection(FirestorePaths.movimientosCaja).doc(), {
      'cajaId': boxId,
      'tipo': type.name,
      'monto': cents,
      'concepto': concept,
      'creadoPor': actorUid,
      'creadoPorNombre': await _nameOf(tx, actorUid),
      'creadoEn': FieldValue.serverTimestamp(),
    });
  });

  @override
  Future<void> charge({
    required String orderId,
    required PaymentPlan plan,
    required String actorUid,
    ReceiptRequest? receipt,
  }) => _db.runTransaction((tx) async {
    final orderRef = _db.collection(FirestorePaths.pedidos).doc(orderId);
    final payRef = _db.collection(FirestorePaths.pagos).doc(orderId);
    final lock = (await tx.get(_lock)).data();
    if (lock == null) {
      throw AppFailure(currentL10n.msgCashierAbreLaCajaAntes);
    }
    if ((await tx.get(payRef)).exists) {
      throw AppFailure(currentL10n.msgCashierEstePedidoYaFue);
    }
    final order = (await tx.get(orderRef)).data();
    if (order == null || order['estado'] != 'registrado') {
      throw AppFailure(currentL10n.msgCashierElPedidoYaNo);
    }
    if (order['estadoCocina'] != 'entregado') {
      throw AppFailure(currentL10n.msgCashierElPedidoAunNo);
    }
    // Un pedido sin mesa (mesaId vacío) se cobra sin leer ni liberar ninguna mesa.
    final tableId = order['mesaId'] as String;
    final tableRef = tableId.isEmpty
        ? null
        : _db.collection(FirestorePaths.mesas).doc(tableId);
    final table = tableRef == null ? null : (await tx.get(tableRef)).data();
    if (tableRef != null && table?['pedidoActivo'] != orderId) {
      throw AppFailure(currentL10n.msgCashierLaMesaNoEsta);
    }
    // Cobrar el pedido de un grupo de mesas también lo separa.
    final group = tableRef == null
        ? null
        : await GroupDissolution.prepare(
            tx,
            _db,
            leaderId: tableId,
            leader: table,
            actorUid: actorUid,
            reason: 'cobro',
          );
    final name = await _nameOf(tx, actorUid);
    tx.set(payRef, {
      'pedidoId': orderId,
      'mesaId': order['mesaId'],
      'cajaId': lock['cajaId'],
      'total': plan.total,
      'metodo': plan.single?.name ?? 'mixto',
      'desglose': {for (final e in plan.lines.entries) e.key.name: e.value},
      'recibido': plan.receivedTotal,
      'vuelto': plan.saleChange,
      if (receipt != null) 'comprobante': receipt.toMap(),
      'cobradoPor': actorUid,
      'cobradoPorNombre': name,
      'creadoEn': FieldValue.serverTimestamp(),
    });
    final tip = plan.tip;
    if (tip != null) {
      // La propina no es venta: va en su propio documento (id = pedido), con su
      // auditoría en el mismo lote. Mesero = quien atendió el pedido.
      final auditRef = _db.collection(FirestorePaths.auditoria).doc();
      tx.set(auditRef, {
        'accion': AuditAction.registrarPropina,
        'actorUid': actorUid,
        'actorNombre': name,
        'objetivo': orderId,
        'campos': ['monto', 'metodo'],
        'creadoEn': FieldValue.serverTimestamp(),
      });
      tx.set(_db.collection(FirestorePaths.propinas).doc(orderId), {
        'pedidoId': orderId,
        'mesaId': order['mesaId'],
        'cajaId': lock['cajaId'],
        'monto': tip.amount,
        'metodo': tip.method.name,
        'meseroId': order['meseroId'],
        'meseroNombre': order['meseroNombre'],
        'cobradoPor': actorUid,
        'cobradoPorNombre': name,
        'auditoriaId': auditRef.id,
        'creadoEn': FieldValue.serverTimestamp(),
      });
    }
    tx.update(orderRef, {
      'estado': 'pagado',
      'revision': (order['revision'] as int) + 1,
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    if (tableRef != null) {
      tx.update(tableRef, {'pedidoActivo': null, ...?group?.leaderFields});
      group?.apply(tx);
    }
  });

  @override
  Future<void> closeBox(
    String boxId, {
    required int countedCents,
    required CashSummary summary,
    required String notes,
    required String actorUid,
  }) => _db.runTransaction((tx) async {
    final lock = (await tx.get(_lock)).data();
    if (lock == null || lock['cajaId'] != boxId) {
      throw AppFailure(currentL10n.msgCashierEstaCajaYaFue);
    }
    final boxRef = _boxes.doc(boxId);
    final expected = summary.expectedCash;
    tx.update(boxRef, {
      'estado': 'cerrada',
      'cerradaPor': actorUid,
      'cerradaPorNombre': await _nameOf(tx, actorUid),
      'cerradaEn': FieldValue.serverTimestamp(),
      'esperadoEfectivo': expected,
      'montoContado': countedCents,
      'diferencia': countedCents - expected,
      'ventasEfectivo': summary.cashSales,
      'ventasOtros': summary.otherSales,
      // Propinas por método; la de efectivo ya está dentro de esperadoEfectivo.
      'propinas': {
        for (final m in TipValidation.methods) m.name: summary.tipsByMethod[m]!,
      },
      'ingresos': summary.income,
      'egresos': summary.expenses,
      'cantidadVentas': summary.salesCount,
      'notasCierre': notes,
    });
    tx.delete(_lock);
  });
}
