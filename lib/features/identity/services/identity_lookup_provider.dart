import '../models/identity_models.dart';

/// Origen de datos de identidad. Cambiar de proveedor consiste en registrar
/// otra implementación en [IdentityLookupService]; los formularios no cambian.
abstract interface class IdentityLookupProvider {
  Future<IdentityPerson> lookup(IdentityKind kind, String number);
}
