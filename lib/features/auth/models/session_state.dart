import '../../../core/l10n/current_l10n.dart';
import '../../users/models/app_user.dart';

enum AccessDeniedReason {
  noProfile,
  inactive;

  /// Mensaje en el idioma activo.
  String get message => switch (this) {
    noProfile => currentL10n.msgAuthTuCuentaNoTiene,
    inactive => currentL10n.msgAuthTuCuentaEstaDesactivada,
  };
}

sealed class SessionState {
  const SessionState();
}

class Unauthenticated extends SessionState {
  const Unauthenticated();
}

class Authenticated extends SessionState {
  const Authenticated(this.user, {this.onShift = true});
  final AppUser user;

  /// Jornada abierta (entrada registrada y sin salida). Los módulos operativos
  /// la exigen salvo a Superadmin y Admin; la fija `sessionProvider` y, si
  /// falta el dato, queda cerrada para los roles que la requieren.
  final bool onShift;
}

/// Perfil activo, pero el correo aún no fue verificado: sin acceso al
/// dashboard hasta verificarlo.
class EmailUnverified extends SessionState {
  const EmailUnverified(this.user);
  final AppUser user;
}

/// Hay sesión de Firebase pero el perfil no permite acceder.
class AccessDenied extends SessionState {
  const AccessDenied(this.reason);
  final AccessDeniedReason reason;
}
