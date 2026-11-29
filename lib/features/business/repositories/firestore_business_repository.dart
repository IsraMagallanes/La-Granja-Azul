import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../audit/models/audit_entry.dart';
import '../../audit/repositories/firestore_audit.dart';
import '../../users/models/app_user.dart';
import '../models/business_profile.dart';
import 'business_repository.dart';

class FirestoreBusinessRepository implements BusinessRepository {
  FirestoreBusinessRepository(this._db);
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _profile =>
      _db.collection('negocio').doc('perfil');
  DocumentReference<Map<String, dynamic>> get _logo =>
      _db.collection('negocioLogo').doc('actual');

  @override
  Stream<BusinessProfile> watchProfile() =>
      _profile.snapshots().map((s) => BusinessProfile.fromMap(s.data()));

  @override
  Stream<Uint8List?> watchLogo() => _logo.snapshots().map((s) {
    final photo = s.data()?['foto'];
    return photo is Blob ? photo.bytes : null;
  });

  @override
  Future<void> save(
    AppUser actor,
    BusinessProfile profile, {
    Uint8List? logo,
    bool removeLogo = false,
  }) async {
    final batch = _db.batch();
    final fields = profile.toMap().keys.toList()..sort();
    final auditId = addAuditEntry(
      _db,
      batch,
      actor: actor,
      accion: AuditAction.configurarNegocio,
      objetivo: 'negocio',
      // Solo los nombres de los campos, nunca los valores.
      campos: [...fields, if (logo != null) 'logo', if (removeLogo) '-logo'],
    );
    // `set` sin merge: un campo que el dueño vació desaparece del documento.
    batch.set(_profile, {
      ...profile.toMap(),
      'actualizadoEn': FieldValue.serverTimestamp(),
      'ultimaAuditoriaId': auditId,
    });
    if (logo != null) {
      batch.set(_logo, {
        'foto': Blob(logo),
        'tipo': 'image/jpeg',
        'actualizadoEn': FieldValue.serverTimestamp(),
        'ultimaAuditoriaId': auditId,
      });
    } else if (removeLogo) {
      batch.delete(_logo);
    }
    await batch.commit();
  }
}
