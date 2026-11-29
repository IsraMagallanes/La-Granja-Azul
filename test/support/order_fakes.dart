import 'package:rxdart/rxdart.dart';
import 'package:granja_azul/core/error/app_failure.dart';
import 'package:granja_azul/features/orders/models/order_item.dart';
import 'package:granja_azul/features/orders/models/restaurant_order.dart';
import 'package:granja_azul/features/orders/repositories/order_repository.dart';
import 'package:granja_azul/features/tables/models/restaurant_table.dart';
import 'package:granja_azul/features/tables/repositories/table_repository.dart';

class FakeTableRepository implements TableRepository {
  final tables = BehaviorSubject<List<RestaurantTable>>.seeded([]);
  String? savedNumber;
  int? savedCapacity;
  bool? savedActive;
  final calls = <String>[];
  Object? failJoin;
  @override
  Stream<List<RestaurantTable>> watchTables() => tables.stream;
  @override
  Future<void> joinTables(
    String leaderId,
    List<String> memberIds,
    String actorUid,
  ) async {
    if (failJoin != null) throw failJoin!;
    calls.add('join:$leaderId:${memberIds.join(',')}:$actorUid');
  }

  @override
  Future<void> separateTables(String leaderId, String actorUid) async {
    calls.add('separate:$leaderId:$actorUid');
  }

  @override
  Future<void> saveTable(
    String number,
    int capacity,
    bool active, {
    required bool create,
  }) async {
    savedNumber = number;
    savedCapacity = capacity;
    savedActive = active;
  }
}

class FakeOrderRepository implements OrderRepository {
  final orders = BehaviorSubject<List<RestaurantOrder>>.seeded([]);
  final items = BehaviorSubject<List<OrderItem>>.seeded([]);
  String? queriedWaiter;
  String? openedTable;
  OrderKind? openedTakeaway;
  String? takeawayUser;
  String? collaboratedOrder;
  String? collaboratedBy;
  String? cancelReason;
  String? cancelActor;
  OrderStatus? changedTo;
  KitchenStatus? kitchenTo;
  String? kitchenOrder;
  String? kitchenActor;
  String? kitchenForceReason;
  int? savedQuantity;
  String? savedNotes;
  @override
  Stream<List<RestaurantOrder>> watchOrders({String? waiterId}) {
    queriedWaiter = waiterId;
    return orders.stream;
  }

  /// Simula las reglas: un pedido ajeno no se puede leer (la escucha falla) hasta
  /// que quien lo pide colabora en él.
  Set<String> unreadable = {};
  @override
  Stream<RestaurantOrder?> watchOrder(String id) => unreadable.contains(id)
      ? Stream.error(const AppFailure('permission-denied'))
      : orders.map((list) => list.where((o) => o.id == id).firstOrNull);
  @override
  Stream<List<OrderItem>> watchItems(String id) => items.stream;
  @override
  Future<String> openOrder(String tableId, String waiterId) async {
    openedTable = tableId;
    return 'order';
  }

  @override
  Future<String> openTakeaway(OrderKind kind, String userId) async {
    openedTakeaway = kind;
    takeawayUser = userId;
    return 'takeaway';
  }

  /// Pedidos creados con su primer plato (nada se crea antes).
  final createdWithItem = <OrderKind>[];
  Object? failFirstItem;
  @override
  Future<String> openTakeawayWithItem(
    OrderKind kind,
    String userId,
    String dishId,
    int quantity,
    String notes,
  ) async {
    if (failFirstItem != null) throw failFirstItem!;
    createdWithItem.add(kind);
    takeawayUser = userId;
    savedQuantity = quantity;
    savedNotes = notes;
    return 'takeaway';
  }

  @override
  Future<void> collaborate(String orderId, String actorUid) async {
    unreadable.remove(orderId);
    collaboratedOrder = orderId;
    collaboratedBy = actorUid;
  }

  @override
  Future<void> addItem(
    String orderId,
    String dishId,
    int quantity,
    String notes,
  ) async {
    savedQuantity = quantity;
    savedNotes = notes;
  }

  @override
  Future<void> updateItem(
    String orderId,
    String dishId,
    int quantity,
    String notes,
  ) => addItem(orderId, dishId, quantity, notes);
  @override
  Future<void> removeItem(String orderId, String dishId) async {}
  @override
  Future<void> changeStatus(String id, OrderStatus status) async {
    changedTo = status;
  }

  @override
  Future<void> advanceKitchen(
    String orderId,
    KitchenStatus to,
    String actorUid, {
    String? forceReason,
  }) async {
    kitchenForceReason = forceReason;
    kitchenOrder = orderId;
    kitchenTo = to;
    kitchenActor = actorUid;
  }

  @override
  Future<void> cancelOrder(String id, String reason, String actorUid) async {
    cancelReason = reason;
    cancelActor = actorUid;
  }
}
