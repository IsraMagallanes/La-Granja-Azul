import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../repositories/removal_repository.dart';
import '../services/removal_service.dart';

final removalRepositoryProvider = Provider<RemovalRepository>(
  (ref) => throw UnimplementedError('removalRepositoryProvider sin override'),
);

final removalServiceProvider = Provider<RecordRemovalService>(
  (ref) => RecordRemovalService(ref.watch(removalRepositoryProvider)),
);

/// ¿La sesión actual puede eliminar registros? (Superadmin o Admin). Es lo que
/// decide si el ícono de eliminar se muestra; el servicio y las reglas de
/// Firestore lo vuelven a comprobar.
final canRemoveProvider = Provider<bool>((ref) {
  final session = ref.watch(sessionProvider).value;
  return session is Authenticated &&
      RecordRemovalService.canRemove(session.user);
});
