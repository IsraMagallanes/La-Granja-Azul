import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/error/error_mapper.dart';
import '../../audit/repositories/firestore_audit.dart';
import '../../users/models/app_user.dart';
import '../models/removal_models.dart';
import 'removal_repository.dart';

class FirestoreRemovalRepository implements RemovalRepository {
  FirestoreRemovalRepository(this._db);
  final FirebaseFirestore _db;

  @override
  Future<bool> hasReferences(
    String collection,
    String field,
    String value,
  ) async {
    try {
      final s = await _db
          .collection(collection)
          .where(field, isEqualTo: value)
          .limit(1)
          .get();
      return s.docs.isNotEmpty;
    } catch (error, stack) {
      Error.throwWithStackTrace(ErrorMapper.map(error), stack);
    }
  }

  @override
  Future<void> remove(AppUser actor, RemovalRequest request) async {
    try {
      final batch = _db.batch();
      final auditId = addAuditEntry(
        _db,
        batch,
        actor: actor,
        accion: request.action,
        objetivo: request.id,
        campos: [request.logical ? 'eliminado' : 'eliminado_definitivo'],
      );
      final ref = _db.collection(request.collection).doc(request.id);
      if (request.logical) {
        batch.update(ref, {
          'eliminado': true,
          'eliminadoEn': FieldValue.serverTimestamp(),
          'eliminadoPor': actor.uid,
          'auditoriaEliminacion': auditId,
        });
      } else {
        batch.delete(ref);
        for (final e in request.extras) {
          batch.delete(_db.collection(e.collection).doc(e.id));
        }
      }
      await batch.commit();
    } catch (error, stack) {
      Error.throwWithStackTrace(ErrorMapper.map(error), stack);
    }
  }
}
