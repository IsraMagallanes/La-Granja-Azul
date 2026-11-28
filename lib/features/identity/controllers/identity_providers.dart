import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../models/identity_models.dart';
import '../services/factiliza_proxy_provider.dart';
import '../services/identity_lookup_service.dart';

/// Token de sesión de Firebase del usuario actual (se sobrescribe en `main`).
final identitySessionTokenProvider = Provider<Future<String?> Function()>(
  (ref) =>
      () async => null,
);

/// Servicio de consulta de identidad. Sin URL del servidor intermedio no hay
/// proveedor: el formulario sigue funcionando en modo manual.
final identityLookupServiceProvider = Provider<IdentityLookupService>((ref) {
  const url = AppConfig.identityProxyUrl;
  // Sin URL, o sin HTTPS (el token de sesión viajaría en claro): sin consulta.
  if (!url.startsWith('https://')) return const IdentityLookupService({});
  final factiliza = FactilizaProxyProvider(
    baseUrl: url,
    readSessionToken: ref.watch(identitySessionTokenProvider),
  );
  return IdentityLookupService({
    IdentityKind.dni: factiliza,
    IdentityKind.ce: factiliza,
  });
});
