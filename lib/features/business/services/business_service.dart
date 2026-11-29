import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../../core/error/app_failure.dart';
import '../../../core/l10n/current_l10n.dart';
import '../../menu/services/dish_photo_compressor.dart';
import '../../users/models/app_user.dart';
import '../models/business_profile.dart';
import '../repositories/business_repository.dart';

/// Reglas de la información comercial: quién la edita, validación y logotipo.
class BusinessService {
  const BusinessService(this.repository);
  final BusinessRepository repository;

  /// Hoy la matriz de permisos no concede la gestión de este módulo al Admin:
  /// solo el Superadmin (dueño) puede editarla.
  static bool canEdit(AppUser user) => user.role.value == 'superadmin';

  /// Valida, normaliza (WhatsApp, enlaces) y guarda. Lanza [AppFailure] con el
  /// motivo si algo no es válido o el usuario no puede editar.
  Future<BusinessProfile> save(
    AppUser actor,
    BusinessProfile draft, {
    Uint8List? logo,
    bool removeLogo = false,
  }) async {
    if (!canEdit(actor)) throw AppFailure(currentL10n.businessSoloDueno);
    final error = BusinessValidation.check(draft);
    if (error != null) throw AppFailure(error);
    final clean = BusinessProfile(
      ruc: draft.ruc.trim(),
      legalName: draft.legalName.trim(),
      description: draft.description.trim(),
      address: draft.address.trim(),
      phone: draft.phone.trim(),
      whatsapp: BusinessValidation.normalizeWhatsapp(draft.whatsapp) ?? '',
      email: draft.email.trim(),
      hours: draft.hours.trim(),
      social: {
        for (final e in draft.social.entries)
          if (BusinessValidation.normalizeSocial(e.key, e.value) != null)
            e.key: BusinessValidation.normalizeSocial(e.key, e.value)!,
      },
      story: draft.story.trim(),
      mission: draft.mission.trim(),
      vision: draft.vision.trim(),
    );
    await repository.save(
      actor,
      clean,
      logo: logo == null ? null : prepareLogo(logo),
      removeLogo: removeLogo && logo == null,
    );
    return clean;
  }

  /// Reduce el logotipo a un JPEG ≤ 100 KB (límite de las reglas). Las
  /// transparencias se pintan sobre blanco: JPEG no las admite.
  static Uint8List prepareLogo(Uint8List original) {
    final decoded = original.isEmpty ? null : img.decodeImage(original);
    if (decoded == null) throw AppFailure(currentL10n.msgMenuNoSePudoLeer);
    final upright = img.bakeOrientation(decoded);
    final flat = img.Image(
      width: upright.width,
      height: upright.height,
      numChannels: 3,
    )..clear(img.ColorRgb8(255, 255, 255));
    img.compositeImage(flat, upright);
    return DishPhotoCompressor.fit(
      Uint8List.fromList(img.encodeJpg(flat, quality: 95)),
    );
  }
}
