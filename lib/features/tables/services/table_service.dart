import '../../../core/error/app_failure.dart';
import '../repositories/table_repository.dart';
import '../../../core/l10n/current_l10n.dart';

abstract final class TableValidation {
  static String? number(String? value) =>
      RegExp(r'^[1-9][0-9]{0,3}$').hasMatch(value ?? '')
      ? null
      : currentL10n.msgTableNumeroEntre1Y;
  static String? capacity(String? value) {
    final n = int.tryParse(value ?? '');
    return n == null || n < 1 || n > 50
        ? currentL10n.msgTableCapacidadEntre1Y
        : null;
  }
}

/// Reglas de las mesas: alta y edición, unión y separación de mesas. Delega en
/// [TableRepository].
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
      throw AppFailure(currentL10n.msgTableEligeAlMenosDos);
    }
    if (members.length > maxJoined) {
      throw AppFailure(currentL10n.msgTableSePuedenUnirHasta);
    }
    if (members.contains(leaderId)) {
      throw AppFailure(currentL10n.msgTableLaMesaPrincipalNo);
    }
    return repository.joinTables(leaderId, members, actorUid);
  }

  Future<void> separate(String leaderId, String actorUid) =>
      repository.separateTables(leaderId, actorUid);
}
