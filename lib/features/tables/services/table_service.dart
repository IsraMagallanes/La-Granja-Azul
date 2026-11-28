import '../../../core/error/app_failure.dart';
import '../repositories/table_repository.dart';

abstract final class TableValidation {
  static String? number(String? value) =>
      RegExp(r'^[1-9][0-9]{0,3}$').hasMatch(value ?? '')
      ? null
      : 'Número entre 1 y 9999, sin ceros iniciales.';
  static String? capacity(String? value) {
    final n = int.tryParse(value ?? '');
    return n == null || n < 1 || n > 50 ? 'Capacidad entre 1 y 50.' : null;
  }
}

class TableService {
  const TableService(this.repository);
  final TableRepository repository;
  Future<void> save(
    String number,
    int capacity,
    bool active, {
    required bool create,
  }) {
    final error =
        TableValidation.number(number) ?? TableValidation.capacity('$capacity');
    if (error != null) throw AppFailure(error);
    return repository.saveTable(number, capacity, active, create: create);
  }

  /// Máximo de mesas unidas a la principal (el grupo completo es de 4 mesas).
  static const maxJoined = 3;

  Future<void> join(String leaderId, List<String> memberIds, String actorUid) {
    final members = memberIds.toSet().toList();
    if (members.isEmpty) {
      throw const AppFailure('Elige al menos dos mesas para unir.');
    }
    if (members.length > maxJoined) {
      throw const AppFailure('Se pueden unir hasta 4 mesas en un grupo.');
    }
    if (members.contains(leaderId)) {
      throw const AppFailure('La mesa principal no puede unirse a sí misma.');
    }
    return repository.joinTables(leaderId, members, actorUid);
  }

  Future<void> separate(String leaderId, String actorUid) =>
      repository.separateTables(leaderId, actorUid);
}
