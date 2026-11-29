import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_failure.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../tables/controllers/table_providers.dart';
import '../models/reservation.dart';
import 'reservation_providers.dart';
import '../../../core/l10n/current_l10n.dart';

/// ViewModel de la edición de reservaciones (patrón MVVM).
///
/// Reúne lo que el formulario necesitaba leer por su cuenta (quién actúa, las
/// mesas y las reservaciones vigentes) y decide entre crear y editar. Las
/// reglas de negocio (cruces de horario, aforo) siguen en [ReservationService].
class ReservationActions {
  ReservationActions(this._ref);

  final Ref _ref;

  /// Crea la reservación, o edita [current] si no es `null`.
  Future<void> save(ReservationDraft draft, {Reservation? current}) async {
    final session = _ref.read(sessionProvider).value;
    if (session is! Authenticated) {
      throw AppFailure(currentL10n.msgInventoryTuSesionYaNo);
    }
    final service = _ref.read(reservationServiceProvider);
    final tables = _ref.read(tablesProvider).value ?? const [];
    final existing = _ref.read(reservationsProvider).value ?? const [];
    if (current == null) {
      await service.create(
        draft,
        actorUid: session.user.uid,
        actorName: session.user.nombre,
        tables: tables,
        existing: existing,
      );
      return;
    }
    await service.edit(current, draft, tables: tables, existing: existing);
  }
}

final reservationActionsProvider = Provider<ReservationActions>(
  ReservationActions.new,
);
