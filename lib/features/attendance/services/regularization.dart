import '../../../core/error/app_failure.dart';
import '../../roles/models/user_role.dart';
import '../../staff/services/staff_policy.dart';
import '../../users/models/app_user.dart';
import '../models/attendance_models.dart';
import '../../../core/l10n/current_l10n.dart';

/// Quién puede regularizar marcaciones y con qué datos.
class Regularization {
  const Regularization({this.policy = const StaffPolicy()});

  final StaffPolicy policy;

  /// Superadmin siempre; Admin solo si el Superadmin lo autorizó.
  bool canRegularize(AppUser actor) =>
      actor.role == UserRole.superadmin ||
      (actor.role == UserRole.admin && actor.puedeRegularizar);

  /// Lanza [AppFailure] con el primer problema encontrado.
  void validate({
    required AppUser actor,
    required UserRole targetRole,
    required String targetUid,
    required DateTime entrada,
    required DateTime? salida,
    required String motivo,
    required DateTime now,
  }) {
    if (!canRegularize(actor)) {
      throw AppFailure(currentL10n.msgAttendanceNoEstasAutorizadoA2);
    }
    if (targetUid == actor.uid) {
      throw AppFailure(currentL10n.msgAttendanceNoPuedesRegularizarTu);
    }
    if (!policy.canAssign(actor.role, targetRole)) {
      throw AppFailure(currentL10n.msgAttendanceNoTienesPermisoSobre);
    }
    if (motivo.trim().length < 10) {
      throw AppFailure(currentL10n.msgAttendanceDescribeElMotivoMinimo);
    }
    if (entrada.isAfter(now)) {
      throw AppFailure(currentL10n.msgAttendanceLaEntradaNoPuede);
    }
    if (salida != null) {
      if (!salida.isAfter(entrada)) {
        throw AppFailure(currentL10n.msgAttendanceLaSalidaDebeSer);
      }
      if (salida.isAfter(now)) {
        throw AppFailure(currentL10n.msgAttendanceLaSalidaNoPuede);
      }
    }
  }

  /// Origen del registro: `supervisada` para trabajadores sin celular que
  /// marcan con un responsable; `regularizada` para correcciones.
  AttendanceOrigin originFor({required bool supervised}) =>
      supervised ? AttendanceOrigin.supervisada : AttendanceOrigin.regularizada;
}
