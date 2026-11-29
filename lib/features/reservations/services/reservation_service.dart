import '../../../core/error/app_failure.dart';
import '../../../core/time/lima_time.dart';
import '../../tables/models/restaurant_table.dart';
import '../models/reservation.dart';
import '../repositories/reservation_repository.dart';
import '../../../core/l10n/current_l10n.dart';

abstract final class ReservationValidation {
  static String? customer(String? value) {
    final length = (value ?? '').trim().length;
    return length < 2 || length > 80
        ? currentL10n.msgReservationNombreDe2A
        : null;
  }

  static String? phone(String? value) =>
      RegExp(r'^[0-9+ ]{7,20}$').hasMatch((value ?? '').trim())
      ? null
      : currentL10n.msgReservationTelefonoDe7A;

  static String? partySize(String? value) {
    final n = int.tryParse(value ?? '');
    return n == null || n < 1 || n > 50
        ? currentL10n.msgReservationEntre1Y50
        : null;
  }

  static String? notes(String? value) => (value ?? '').trim().length > 300
      ? currentL10n.msgReservationMaximo300Caracteres
      : null;

  static String? cancelReason(String? value) {
    final length = (value ?? '').trim().length;
    return length < 3 || length > 200
        ? currentL10n.msgOrderIndicaElMotivo3
        : null;
  }
}

/// Reglas de las reservaciones: validación de datos y horarios, cruce con otras
/// reservas de la mesa, confirmación, cancelación, inasistencia y sentado.
/// Persiste mediante [ReservationRepository].
class ReservationService {
  const ReservationService(this.repository);
  final ReservationRepository repository;

  /// Valida el borrador contra las mesas y las demás reservas abiertas. Las
  /// reglas no pueden comparar horarios entre documentos, así que el cruce de
  /// una misma mesa se avisa aquí (la última palabra sobre mesa activa,
  /// capacidad y fecha futura la tienen las reglas).
  ReservationDraft _checked(
    ReservationDraft draft, {
    required List<RestaurantTable> tables,
    required List<Reservation> existing,
    required DateTime now,
    String? ignoreId,
  }) {
    final error =
        ReservationValidation.customer(draft.customer) ??
        ReservationValidation.phone(draft.phone) ??
        ReservationValidation.partySize('${draft.partySize}') ??
        ReservationValidation.notes(draft.notes);
    if (error != null) throw AppFailure(error);
    final table = tables.where((t) => t.id == draft.tableId).firstOrNull;
    if (table == null || !table.active) {
      throw AppFailure(currentL10n.msgReservationEligeUnaMesaActiva);
    }
    if (draft.partySize > table.capacity) {
      throw AppFailure(
        currentL10n.msgReservationLaMesaEsPara(table.id, table.capacity),
      );
    }
    if (!draft.at.isAfter(now)) {
      throw AppFailure(currentL10n.msgReservationLaReservacionDebeSer);
    }
    final clash = existing
        .where(
          (r) =>
              r.id != ignoreId &&
              r.status.open &&
              r.tableId == draft.tableId &&
              r.overlaps(draft.at),
        )
        .firstOrNull;
    if (clash != null) {
      throw AppFailure(
        currentL10n.msgReservationLaMesaYaEsta(
          draft.tableId,
          LimaTime.formatTime(clash.at),
          Reservation.stay.inHours,
        ),
      );
    }
    return ReservationDraft(
      tableId: draft.tableId,
      customer: draft.customer.trim(),
      phone: draft.phone.trim(),
      partySize: draft.partySize,
      at: draft.at,
      notes: draft.notes.trim(),
    );
  }

  Future<void> create(
    ReservationDraft draft, {
    required String actorUid,
    required String actorName,
    required List<RestaurantTable> tables,
    required List<Reservation> existing,
    DateTime? now,
  }) async => repository.create(
    _checked(
      draft,
      tables: tables,
      existing: existing,
      now: now ?? DateTime.now(),
    ),
    actorUid: actorUid,
    actorName: actorName,
  );

  Future<void> edit(
    Reservation current,
    ReservationDraft draft, {
    required List<RestaurantTable> tables,
    required List<Reservation> existing,
    DateTime? now,
  }) async {
    if (!current.status.open) {
      throw AppFailure(currentL10n.msgReservationEstaReservacionYaNo);
    }
    return await repository.edit(
      current.id,
      _checked(
        draft,
        tables: tables,
        existing: existing,
        now: now ?? DateTime.now(),
        ignoreId: current.id,
      ),
      confirmed: current.status == ReservationStatus.confirmada,
    );
  }

  Future<void> confirm(Reservation r) async {
    if (r.status != ReservationStatus.pendiente) {
      throw AppFailure(currentL10n.msgReservationSoloSeConfirmanReservaciones);
    }
    return await repository.confirm(r.id);
  }

  Future<void> cancel(Reservation r, String reason) async {
    final error = ReservationValidation.cancelReason(reason);
    if (error != null) throw AppFailure(error);
    if (!r.status.open) {
      throw AppFailure(currentL10n.msgReservationEstaReservacionYaNo);
    }
    return await repository.cancel(r.id, reason.trim());
  }

  Future<void> markNoShow(Reservation r, {DateTime? now}) async {
    if (!r.status.open || (now ?? DateTime.now()).isBefore(r.at)) {
      throw AppFailure(currentL10n.msgReservationSoloSeMarcaNo);
    }
    return await repository.markNoShow(r.id);
  }

  /// Los clientes llegaron: abre el pedido de la mesa y deja la reserva como
  /// cumplida enlazada a él, **en una sola operación atómica**. Si la mesa
  /// está ocupada o algo falla, no se abre el pedido y la reserva sigue
  /// confirmada (nunca queda un pedido huérfano).
  Future<String> seat(Reservation r, {required String waiterUid}) async {
    if (r.status != ReservationStatus.confirmada) {
      throw AppFailure(currentL10n.msgReservationConfirmaLaReservacionAntes);
    }
    return repository.seatWithOrder(r.id, waiterUid: waiterUid);
  }
}
