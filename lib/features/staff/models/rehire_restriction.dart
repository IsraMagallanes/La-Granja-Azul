import 'package:equatable/equatable.dart';

/// Restricción de recontratación por documento (`restricciones/{documento}`).
/// Es informativa: nunca bloquea automáticamente una contratación.
class RehireRestriction extends Equatable {
  const RehireRestriction({
    required this.documento,
    required this.activa,
    required this.revisarEn,
    required this.establecidaPor,
    this.reemplazadaPor,
    this.migradaDesde,
  });

  final String documento;
  final bool activa;

  /// Fecha (`yyyy-MM-dd`) en que debe revisarse la restricción.
  final String revisarEn;
  final String establecidaPor;

  /// Documento al que se trasladó esta restricción tras corregir el documento
  /// del trabajador. La restricción original se conserva como historial.
  final String? reemplazadaPor;

  /// Documento anterior del que proviene esta restricción trasladada.
  final String? migradaDesde;

  static RehireRestriction fromMap(String documento, Map<String, dynamic> d) =>
      RehireRestriction(
        documento: documento,
        // Una restricción trasladada deja de estar vigente en el documento
        // anterior: sigue vigente en el nuevo.
        activa: d['estado'] == 'activa' && d['reemplazadaPor'] == null,
        revisarEn: (d['revisarEn'] as String?) ?? '',
        establecidaPor: (d['establecidaPor'] as String?) ?? '',
        reemplazadaPor: d['reemplazadaPor'] as String?,
        migradaDesde: d['migradaDesde'] as String?,
      );

  /// `true` si ya venció la fecha de revisión.
  bool needsReview(DateTime today) {
    final due = DateTime.tryParse(revisarEn);
    return activa && due != null && !due.isAfter(today);
  }

  @override
  List<Object?> get props => [
    documento,
    activa,
    revisarEn,
    establecidaPor,
    reemplazadaPor,
    migradaDesde,
  ];
}
