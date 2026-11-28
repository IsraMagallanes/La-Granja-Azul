import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/config/firestore_paths.dart';
import '../../../core/error/app_failure.dart';
import '../../audit/models/audit_entry.dart';
import '../models/restaurant_table.dart';
import 'table_repository.dart';

class FirestoreTableRepository implements TableRepository {
  FirestoreTableRepository(this._db);
  final FirebaseFirestore _db;
  @override
  Stream<List<RestaurantTable>> watchTables() => _db
      .collection(FirestorePaths.mesas)
      .snapshots()
      .map(
        (s) =>
            s.docs.map((d) => RestaurantTable.fromMap(d.id, d.data())).toList()
              ..sort((a, b) => int.parse(a.id).compareTo(int.parse(b.id))),
      );
  @override
  Future<void> saveTable(
    String number,
    int capacity,
    bool active, {
    required bool create,
  }) => _db.runTransaction((tx) async {
    final ref = _db.collection(FirestorePaths.mesas).doc(number);
    final snapshot = await tx.get(ref);
    if (create && snapshot.exists) {
      throw const AppFailure('Ya existe una mesa con ese número.');
    }
    if (!create && !snapshot.exists) {
      throw const AppFailure('La mesa ya no existe.');
    }
    final current = snapshot.data();
    if (!active && current?['pedidoActivo'] != null) {
      throw const AppFailure(
        'No puedes desactivar una mesa con pedido activo.',
      );
    }
    if (!active && (current?['unidaA'] != null || _hasGroup(current))) {
      throw const AppFailure(
        'No puedes desactivar una mesa unida: sepárala primero.',
      );
    }
    tx.set(ref, {
      'numero': number,
      'capacidad': capacity,
      'activo': active,
      'pedidoActivo': current?['pedidoActivo'],
      // La unión de mesas se conserva al editar capacidad o estado.
      if (current?['grupo'] != null) 'grupo': current!['grupo'],
      if (current?['unidaA'] != null) 'unidaA': current!['unidaA'],
      if (current?['ultimaAuditoriaId'] != null)
        'ultimaAuditoriaId': current!['ultimaAuditoriaId'],
    });
  });

  static bool _hasGroup(Map<String, dynamic>? table) =>
      ((table?['grupo'] as List?) ?? const []).isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _tables =>
      _db.collection(FirestorePaths.mesas);

  /// Agrega el registro de auditoría (mismo lote) y devuelve su id.
  Future<String> _audit(
    Transaction tx,
    String actorUid,
    String action,
    String target,
    List<String> fields,
  ) async {
    final actor = (await tx.get(
      _db.collection(FirestorePaths.usuarios).doc(actorUid),
    )).data();
    if (actor == null) throw const AppFailure('No se encontró tu perfil.');
    final ref = _db.collection(FirestorePaths.auditoria).doc();
    tx.set(ref, {
      'accion': action,
      'actorUid': actorUid,
      'actorNombre': actor['nombre'],
      'objetivo': target,
      'campos': fields,
      'creadoEn': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  @override
  Future<void> joinTables(
    String leaderId,
    List<String> memberIds,
    String actorUid,
  ) => _db.runTransaction((tx) async {
    final ids = [leaderId, ...memberIds];
    final snapshots = <String, Map<String, dynamic>?>{};
    for (final id in ids) {
      snapshots[id] = (await tx.get(_tables.doc(id))).data();
    }
    final problems = <String>[];
    for (final id in ids) {
      final t = snapshots[id];
      if (t == null) {
        problems.add('La mesa $id ya no existe.');
      } else if (t['activo'] != true) {
        problems.add('La mesa $id está inactiva.');
      } else if (t['pedidoActivo'] != null) {
        problems.add(
          'La mesa $id tiene un pedido activo: cóbralo o cancélalo antes de '
          'unirla.',
        );
      } else if (t['unidaA'] != null || _hasGroup(t)) {
        problems.add('La mesa $id ya forma parte de un grupo.');
      }
    }
    if (problems.isNotEmpty) throw AppFailure(problems.join(' '));
    final audit = await _audit(
      tx,
      actorUid,
      AuditAction.unirMesas,
      leaderId,
      memberIds,
    );
    tx.update(_tables.doc(leaderId), {
      'grupo': memberIds,
      'ultimaAuditoriaId': audit,
    });
    for (final id in memberIds) {
      tx.update(_tables.doc(id), {'unidaA': leaderId});
    }
  });

  @override
  Future<void> separateTables(String leaderId, String actorUid) =>
      _db.runTransaction((tx) async {
        final leader = (await tx.get(_tables.doc(leaderId))).data();
        final members = [
          for (final m in (leader?['grupo'] as List?) ?? const []) '$m',
        ];
        if (leader == null || members.isEmpty) {
          throw const AppFailure('Esta mesa no tiene un grupo.');
        }
        if (leader['pedidoActivo'] != null) {
          throw const AppFailure(
            'El grupo tiene un pedido activo: cóbralo o cancélalo antes de '
            'separar las mesas.',
          );
        }
        final audit = await _audit(
          tx,
          actorUid,
          AuditAction.separarMesas,
          leaderId,
          members,
        );
        tx.update(_tables.doc(leaderId), {
          'grupo': <String>[],
          'ultimaAuditoriaId': audit,
        });
        for (final id in members) {
          tx.update(_tables.doc(id), {'unidaA': null});
        }
      });
}
