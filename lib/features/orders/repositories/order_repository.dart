import '../models/order_item.dart';
import '../models/restaurant_order.dart';

/// Contrato de acceso a datos de los pedidos y sus platos. Lo implementa
/// [FirestoreOrderRepository].
abstract interface class OrderRepository {
  Stream<List<RestaurantOrder>> watchOrders({String? waiterId});
  Stream<RestaurantOrder?> watchOrder(String id);
  Stream<List<OrderItem>> watchItems(String orderId);

  /// Abre el pedido de una mesa; si el mesero ya tiene uno vacío en ella, lo
  /// reutiliza (nunca el de otro mesero). No ocupa la mesa hasta el primer plato.
  Future<String> openOrder(String tableId, String waiterId);

  /// Abre un pedido sin mesa o para llevar (no usa ni altera ninguna mesa); reutiliza
  /// el pedido vacío del mismo usuario y tipo.
  Future<String> openTakeaway(OrderKind kind, String userId);

  /// Crea un pedido sin mesa o para llevar SOLO al agregar su primer plato: nada se
  /// escribe si el plato no es válido. Devuelve el id del pedido.
  Future<String> openTakeawayWithItem(
    OrderKind kind,
    String userId,
    String dishId,
    int quantity,
    String notes,
  );

  /// Un segundo mesero se suma al pedido de una mesa: puede agregar platos, pero el
  /// responsable no cambia. Queda registrado en la auditoría.
  Future<void> collaborate(String orderId, String actorUid);
  Future<void> addItem(
    String orderId,
    String dishId,
    int quantity,
    String notes,
  );
  Future<void> updateItem(
    String orderId,
    String dishId,
    int quantity,
    String notes,
  );
  Future<void> removeItem(String orderId, String dishId);

  /// Registra el pedido (único cambio de estado sin motivo).
  Future<void> changeStatus(String orderId, OrderStatus status);

  /// Avanza un pedido registrado en cocina al estado siguiente ([to]).
  ///
  /// [forceReason]: solo Admin/Superadmin al pasar a «Listo» con stock
  /// insuficiente; descuenta lo disponible y deja una excepción auditada.
  Future<void> advanceKitchen(
    String orderId,
    KitchenStatus to,
    String actorUid, {
    String? forceReason,
  });

  /// Cancela el pedido y libera la mesa; guarda el motivo y quién canceló.
  Future<void> cancelOrder(String orderId, String reason, String actorUid);
}
