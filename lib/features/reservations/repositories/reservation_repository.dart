import '../models/reservation.dart';

/// Contrato de acceso a datos de las reservaciones. Lo implementa
/// [FirestoreReservationRepository].
abstract interface class ReservationRepository {
  Stream<List<Reservation>> watchReservations();
  Future<void> create(
    ReservationDraft draft, {
    required String actorUid,
    required String actorName,
  });

  /// Edita los datos; [confirmed] conserva el estado confirmada.
  Future<void> edit(
    String id,
    ReservationDraft draft, {
    required bool confirmed,
  });
  Future<void> confirm(String id);
  Future<void> cancel(String id, String reason);
  Future<void> markNoShow(String id);

  /// Los clientes llegaron: en UNA sola transacción abre el pedido de la mesa
  /// y deja la reserva como cumplida enlazada a él. Si algo falla no se crea
  /// el pedido ni cambia la reserva. Devuelve el id del pedido.
  Future<String> seatWithOrder(String id, {required String waiterUid});
}
