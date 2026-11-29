import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/config/firestore_paths.dart';
import '../../../core/error/app_failure.dart';
import '../models/reservation.dart';
import 'reservation_repository.dart';
import '../../../core/l10n/current_l10n.dart';

class FirestoreReservationRepository implements ReservationRepository {
  FirestoreReservationRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.reservaciones);

  Map<String, dynamic> _fields(ReservationDraft d) => {
    'mesaId': d.tableId,
    'cliente': d.customer,
    'telefono': d.phone,
    'personas': d.partySize,
    'fechaHora': Timestamp.fromDate(d.at),
    'notas': d.notes,
  };

  @override
  Stream<List<Reservation>> watchReservations() => _col.snapshots().map(
    (s) =>
        [for (final d in s.docs) Reservation.fromMap(d.id, d.data())]
          ..sort((a, b) => a.at.compareTo(b.at)),
  );

  @override
  Future<void> create(
    ReservationDraft draft, {
    required String actorUid,
    required String actorName,
  }) => _col.add({
    ..._fields(draft),
    'estado': 'pendiente',
    'creadoPor': actorUid,
    'creadoPorNombre': actorName,
    'creadoEn': FieldValue.serverTimestamp(),
    'actualizadoEn': FieldValue.serverTimestamp(),
  });

  @override
  Future<void> edit(
    String id,
    ReservationDraft draft, {
    required bool confirmed,
  }) => _col.doc(id).update({
    ..._fields(draft),
    'estado': confirmed ? 'confirmada' : 'pendiente',
    'actualizadoEn': FieldValue.serverTimestamp(),
  });

  Future<void> _change(String id, Map<String, dynamic> fields) => _col
      .doc(id)
      .update({...fields, 'actualizadoEn': FieldValue.serverTimestamp()});

  @override
  Future<void> confirm(String id) => _change(id, {'estado': 'confirmada'});
  @override
  Future<void> cancel(String id, String reason) =>
      _change(id, {'estado': 'cancelada', 'motivoCancelacion': reason});
  @override
  Future<void> markNoShow(String id) => _change(id, {'estado': 'noAsistio'});
  @override
  Future<String> seatWithOrder(String id, {required String waiterUid}) {
    final reservation = _col.doc(id);
    final order = _db.collection(FirestorePaths.pedidos).doc();
    return _db.runTransaction((tx) async {
      final r = (await tx.get(reservation)).data();
      if (r == null || r['estado'] != 'confirmada') {
        throw AppFailure(currentL10n.msgReservationLaReservacionYaNo);
      }
      final tableId = r['mesaId'] as String;
      final table = (await tx.get(
        _db.collection(FirestorePaths.mesas).doc(tableId),
      )).data();
      if (table == null || table['activo'] != true) {
        throw AppFailure(currentL10n.msgOrderLaMesaNoEsta);
      }
      if (table['unidaA'] != null) {
        throw AppFailure(
          'La mesa $tableId está unida a la mesa ${table['unidaA']}: siéntalos '
          'desde la mesa principal. La reservación sigue confirmada.',
        );
      }
      if (table['pedidoActivo'] != null) {
        throw AppFailure(currentL10n.msgReservationLaMesaEstaOcupada(tableId));
      }
      final waiter = (await tx.get(
        _db.collection(FirestorePaths.usuarios).doc(waiterUid),
      )).data();
      if (waiter == null) {
        throw AppFailure(currentL10n.msgOrderNoSeEncontroEl);
      }
      tx.set(order, {
        'tipo': 'mesa',
        'mesaId': tableId,
        'meseroId': waiterUid,
        'meseroNombre': waiter['nombre'],
        'estado': 'abierto',
        'creadoEn': FieldValue.serverTimestamp(),
        'actualizadoEn': FieldValue.serverTimestamp(),
        'revision': 0,
        'cantidadDetalles': 0,
        'detalleModificado': '',
      });
      tx.update(reservation, {
        'estado': 'cumplida',
        'pedidoId': order.id,
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
      return order.id;
    });
  }
}
