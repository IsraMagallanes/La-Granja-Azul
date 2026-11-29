import '../../../core/error/app_failure.dart';
import '../models/restaurant_order.dart';
import '../repositories/order_repository.dart';
import '../../../core/l10n/current_l10n.dart';

abstract final class OrderValidation {
  /// Motivo mínimo para forzar «Listo» con stock insuficiente (Fase 8B).
  static const forceReasonMin = 10;

  static String? quantity(String? value) {
    final n = int.tryParse(value ?? '');
    return n == null || n < 1 || n > 99
        ? currentL10n.msgOrderCantidadEntre1Y
        : null;
  }

  static String? notes(String? value) => (value ?? '').trim().length > 500
      ? currentL10n.msgOrderMaximo500Caracteres
      : null;

  static String? cancelReason(String? value) {
    final length = (value ?? '').trim().length;
    return length < 3 || length > 200
        ? currentL10n.msgOrderIndicaElMotivo3
        : null;
  }
}

/// Reglas de los pedidos: apertura (con mesa, sin mesa o para llevar),
/// colaboración, platos, avance de cocina y cancelación. Valida y delega en
/// [OrderRepository].
class OrderService {
  const OrderService(this.repository);
  final OrderRepository repository;
  void _validate(int quantity, String notes) {
    final error =
        OrderValidation.quantity('$quantity') ?? OrderValidation.notes(notes);
    if (error != null) throw AppFailure(error);
  }

  Future<String> open(String tableId, String waiterId) =>
      repository.openOrder(tableId, waiterId);

  /// Pedido sin mesa o para llevar: no usa ninguna mesa.
  Future<String> openTakeaway(OrderKind kind, String userId) =>
      repository.openTakeaway(kind, userId);

  /// Primer plato de un pedido sin mesa o para llevar: el pedido se crea aquí y no
  /// antes, así que cancelar el formulario no deja ningún pedido vacío.
  Future<String> openWithFirstItem(
    OrderKind kind,
    String userId,
    String dishId,
    int quantity,
    String notes,
  ) {
    _validate(quantity, notes);
    return repository.openTakeawayWithItem(
      kind,
      userId,
      dishId,
      quantity,
      notes.trim(),
    );
  }

  /// Un segundo mesero se suma al pedido de una mesa.
  Future<void> collaborate(String orderId, String actorUid) =>
      repository.collaborate(orderId, actorUid);
  Future<void> add(String orderId, String dishId, int quantity, String notes) {
    _validate(quantity, notes);
    return repository.addItem(orderId, dishId, quantity, notes.trim());
  }

  Future<void> update(
    String orderId,
    String dishId,
    int quantity,
    String notes,
  ) {
    _validate(quantity, notes);
    return repository.updateItem(orderId, dishId, quantity, notes.trim());
  }

  Future<void> remove(String orderId, String dishId) =>
      repository.removeItem(orderId, dishId);
  Future<void> status(String id, OrderStatus status) =>
      repository.changeStatus(id, status);

  /// Mueve un pedido registrado al siguiente paso de cocina. La política
  /// (quién puede) se aplica en la interfaz y, de forma definitiva, en las reglas.
  Future<void> advanceKitchen(
    RestaurantOrder order,
    KitchenStatus to,
    String actorUid, {
    String? forceReason,
  }) async {
    if (order.status != OrderStatus.registrado || order.kitchen?.next != to) {
      throw AppFailure(currentL10n.msgOrderEseCambioDeEstado);
    }
    if (forceReason != null) {
      if (to != KitchenStatus.listo) {
        throw AppFailure(currentL10n.msgOrderSoloSeFuerzaEl);
      }
      if (forceReason.trim().length < OrderValidation.forceReasonMin ||
          forceReason.trim().length > 200) {
        throw AppFailure(currentL10n.msgOrderElMotivoDebeTener);
      }
    }
    return await repository.advanceKitchen(
      order.id,
      to,
      actorUid,
      forceReason: forceReason?.trim(),
    );
  }

  Future<void> cancel(String id, String reason, String actorUid) {
    final error = OrderValidation.cancelReason(reason);
    if (error != null) throw AppFailure(error);
    return repository.cancelOrder(id, reason.trim(), actorUid);
  }
}
