import '../models/restaurant_table.dart';

/// Contrato de acceso a datos de las mesas, incluida la unión y separación.
/// Lo implementa [FirestoreTableRepository].
abstract interface class TableRepository {
  Stream<List<RestaurantTable>> watchTables();
  Future<void> saveTable(
    String number,
    int capacity,
    bool active, {
    required bool create,
  });

  /// Une [memberIds] a la mesa principal [leaderId] en un solo lote y con su
  /// registro de auditoría. Solo mesas activas, libres y sin grupo.
  Future<void> joinTables(
    String leaderId,
    List<String> memberIds,
    String actorUid,
  );

  /// Separa el grupo de [leaderId]; solo con el grupo libre (sin pedido activo).
  Future<void> separateTables(String leaderId, String actorUid);
}
