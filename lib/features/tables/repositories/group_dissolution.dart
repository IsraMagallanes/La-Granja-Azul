import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/config/firestore_paths.dart';
import '../../../core/error/app_failure.dart';
import '../../audit/models/audit_entry.dart';
import '../../../core/l10n/current_l10n.dart';

/// Separación automática de un grupo de mesas al cobrar o cancelar su pedido.
///
/// Se prepara con las lecturas de la transacción (antes de cualquier escritura) y se
/// aplica junto con la liberación de la mesa principal: la principal queda sin
/// `grupo`, cada mesa unida sin `unidaA` y se guarda la auditoría `separar_mesas`.
/// Todo en la misma transacción, así ninguna mesa queda bloqueada.
class GroupDissolution {
  GroupDissolution._(
    this._db,
    this._leader,
    this._members,
    this._all,
    this._audit,
    this._actorUid,
    this._actorName,
    this._reason,
  );

  final FirebaseFirestore _db;
  final DocumentReference<Map<String, dynamic>> _leader;

  /// Mesas que siguen unidas a la principal (las que hay que soltar).
  final List<String> _members;

  /// Todas las del grupo, para el historial.
  final List<String> _all;
  final DocumentReference<Map<String, dynamic>> _audit;
  final String _actorUid;
  final String _actorName;
  final String _reason;

  /// Devuelve null si la mesa no tiene grupo.
  static Future<GroupDissolution?> prepare(
    Transaction tx,
    FirebaseFirestore db, {
    required String leaderId,
    required Map<String, dynamic>? leader,
    required String actorUid,
    required String reason,
  }) async {
    final all = [for (final m in (leader?['grupo'] as List?) ?? const []) '$m'];
    if (all.isEmpty) return null;
    final tables = db.collection(FirestorePaths.mesas);
    // Solo se sueltan las que siguen unidas a esta principal.
    final members = <String>[];
    for (final id in all) {
      final unidaA = (await tx.get(tables.doc(id))).data()?['unidaA'];
      if (unidaA == leaderId) members.add(id);
    }
    final actor = (await tx.get(
      db.collection(FirestorePaths.usuarios).doc(actorUid),
    )).data();
    if (actor == null) throw AppFailure(currentL10n.msgCashierNoSeEncontroTu);
    final audit = db.collection(FirestorePaths.auditoria).doc();
    return GroupDissolution._(
      db,
      tables.doc(leaderId),
      members,
      all,
      audit,
      actorUid,
      actor['nombre'] as String,
      reason,
    );
  }

  /// Datos para fusionar en la mesa principal junto con `pedidoActivo: null`.
  Map<String, dynamic> get leaderFields => {
    'grupo': <String>[],
    'ultimaAuditoriaId': _audit.id,
  };

  /// Escribe el historial y suelta las mesas unidas (la principal la actualiza
  /// quien llama, con [leaderFields]).
  void apply(Transaction tx) {
    tx.set(_audit, {
      'accion': AuditAction.separarMesas,
      'actorUid': _actorUid,
      'actorNombre': _actorName,
      'objetivo': _leader.id,
      'campos': ['automática: $_reason', ..._all],
      'creadoEn': FieldValue.serverTimestamp(),
    });
    for (final id in _members) {
      tx.update(_db.collection(FirestorePaths.mesas).doc(id), {'unidaA': null});
    }
  }
}
