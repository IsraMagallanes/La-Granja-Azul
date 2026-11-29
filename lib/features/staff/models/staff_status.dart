import '../../../core/l10n/current_l10n.dart';

/// Estado laboral. Solo `activo` permite ingresar a la aplicación.
enum StaffStatus {
  activo('activo'),
  suspendido('suspendido'),
  baja('baja');

  const StaffStatus(this.value);

  final String value;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    activo => currentL10n.enumStaffStatusActivo,
    suspendido => currentL10n.enumStaffStatusSuspendido,
    baja => currentL10n.enumStaffStatusBaja,
  };

  bool get canAccess => this == activo;

  static StaffStatus? tryParse(Object? raw) {
    for (final status in values) {
      if (status.value == raw) return status;
    }
    return null;
  }
}

/// Motivo obligatorio al suspender o dar de baja.
enum LeaveReason {
  renuncia('renuncia'),
  despido('despido'),
  suspension('suspension'),
  otro('otro');

  const LeaveReason(this.value);

  final String value;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    renuncia => currentL10n.enumLeaveReasonRenuncia,
    despido => currentL10n.enumLeaveReasonDespido,
    suspension => currentL10n.enumLeaveReasonSuspension,
    otro => currentL10n.enumLeaveReasonOtro,
  };

  static LeaveReason? tryParse(Object? raw) {
    for (final reason in values) {
      if (reason.value == raw) return reason;
    }
    return null;
  }
}
