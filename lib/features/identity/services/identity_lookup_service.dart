import '../../../core/l10n/current_l10n.dart';
import '../../../core/validators/validators.dart';
import '../models/identity_models.dart';
import 'identity_lookup_provider.dart';

/// Punto único de consulta de identidad (Personal hoy; Caja después).
///
/// Valida el formato antes de consultar y delega en el proveedor registrado
/// para cada tipo de documento. Hoy ambos usan Factiliza; si el proveedor de
/// un tipo cambia, solo cambia el registro en `identity_providers.dart`.
class IdentityLookupService {
  const IdentityLookupService(this._providers);

  final Map<IdentityKind, IdentityLookupProvider> _providers;

  /// `false` si no hay proveedor para ese tipo (servicio sin configurar).
  bool isAvailable(IdentityKind kind) => _providers.containsKey(kind);

  Future<IdentityPerson> lookup(IdentityKind kind, String number) async {
    final clean = kind == IdentityKind.ce
        ? number.trim().toUpperCase()
        : number.trim();
    final error = kind == IdentityKind.dni
        ? Validators.dni(clean)
        : Validators.carnetExtranjeria(clean);
    if (error != null) {
      throw IdentityLookupException(IdentityFailureKind.invalidNumber, error);
    }
    final provider = _providers[kind];
    if (provider == null) {
      throw IdentityLookupException(
        IdentityFailureKind.notConfigured,
        currentL10n.msgIdentityNotConfigured,
      );
    }
    return provider.lookup(kind, clean);
  }
}
