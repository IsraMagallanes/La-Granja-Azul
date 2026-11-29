import '../models/audit_entry.dart';

/// Contrato de lectura de la bitácora de auditoría (solo Superadmin).
/// Lo implementa [FirestoreAuditRepository].
abstract interface class AuditRepository {
  /// Últimas acciones (solo Superadmin puede leerlas).
  Stream<List<AuditEntry>> watchRecent({int limit = 100});
}
