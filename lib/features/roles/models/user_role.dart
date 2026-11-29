import '../../../core/l10n/current_l10n.dart';

enum UserRole {
  superadmin('superadmin'),
  admin('admin'),
  mesero('mesero'),
  cocina('cocina'),
  cajero('cajero');

  const UserRole(this.value);

  /// Valor almacenado en Firestore (`usuarios/{uid}.rol`).
  final String value;

  /// Nombre del rol en el idioma activo.
  String get label => switch (this) {
    superadmin => currentL10n.roleSuperadmin,
    admin => currentL10n.roleAdmin,
    mesero => currentL10n.roleMesero,
    cocina => currentL10n.roleCocina,
    cajero => currentL10n.roleCajero,
  };

  static UserRole? tryParse(Object? raw) {
    for (final role in values) {
      if (role.value == raw) return role;
    }
    return null;
  }
}
