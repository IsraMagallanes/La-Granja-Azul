import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/business_profile.dart';
import '../repositories/business_repository.dart';
import '../services/business_service.dart';

/// Sin repositorio (pruebas, o antes de configurar Firebase) la web se muestra
/// sin datos comerciales: nunca se inventan.
final businessRepositoryProvider = Provider<BusinessRepository?>((ref) => null);

final businessServiceProvider = Provider<BusinessService?>((ref) {
  final repo = ref.watch(businessRepositoryProvider);
  return repo == null ? null : BusinessService(repo);
});

/// Perfil comercial en vivo: lo que el dueño guarda aparece al instante en la
/// web pública, sin tocar la web.
final businessProfileProvider = StreamProvider<BusinessProfile>((ref) {
  final repo = ref.watch(businessRepositoryProvider);
  if (repo == null) return Stream.value(BusinessProfile.empty);
  return repo.watchProfile();
});

final businessLogoProvider = StreamProvider<Uint8List?>((ref) {
  final repo = ref.watch(businessRepositoryProvider);
  if (repo == null) return Stream.value(null);
  return repo.watchLogo();
});
