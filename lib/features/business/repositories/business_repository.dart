import 'dart:typed_data';

import '../../users/models/app_user.dart';
import '../models/business_profile.dart';

/// Acceso a la información comercial pública (`negocio/perfil`) y al
/// logotipo (`negocioLogo/actual`). Lo implementa [FirestoreBusinessRepository].
abstract interface class BusinessRepository {
  /// Perfil actual; vacío si el dueño aún no configuró nada. Se actualiza solo.
  Stream<BusinessProfile> watchProfile();

  /// Bytes del logotipo (JPEG), o null si no hay.
  Stream<Uint8List?> watchLogo();

  /// Guarda el perfil con su auditoría. [logo] (JPEG ya reducido) lo reemplaza;
  /// [removeLogo] lo quita. Sin ninguno de los dos el logotipo no cambia.
  Future<void> save(
    AppUser actor,
    BusinessProfile profile, {
    Uint8List? logo,
    bool removeLogo = false,
  });
}
