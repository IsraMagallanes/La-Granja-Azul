import '../../users/models/app_user.dart';
import '../models/removal_models.dart';

/// Acceso a datos de la eliminación de registros.
abstract interface class RemovalRepository {
  /// ¿Algún documento de [collection] tiene [field] igual a [value]? (incluye
  /// los eliminados lógicamente: el historial cuenta).
  Future<bool> hasReferences(String collection, String field, String value);

  /// Elimina el registro y deja su auditoría en el mismo lote.
  Future<void> remove(AppUser actor, RemovalRequest request);
}
