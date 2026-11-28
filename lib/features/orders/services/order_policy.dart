import '../../users/models/app_user.dart';
import '../../roles/models/user_role.dart';
import '../models/order_item.dart';
import '../models/restaurant_order.dart';

abstract final class OrderPolicy {
  static bool admin(AppUser user) =>
      user.activo &&
      (user.role == UserRole.admin || user.role == UserRole.superadmin);
  static bool canOpen(AppUser user) =>
      user.activo && (admin(user) || user.role == UserRole.mesero);

  /// Pedidos sin mesa y para llevar: además los toma el Cajero.
  static bool canOpenTakeaway(AppUser user) =>
      user.activo && (canOpen(user) || user.role == UserRole.cajero);

  static bool isCollaborator(AppUser user, RestaurantOrder order) =>
      order.collaborators.containsKey(user.uid);

  /// Registrar, cancelar y retirar cualquier plato: el responsable o la
  /// administración. El colaborador NO.
  static bool canManage(AppUser user, RestaurantOrder order) =>
      order.editable &&
      (order.kind.hasTable ? canOpen(user) : canOpenTakeaway(user)) &&
      (admin(user) || order.waiterId == user.uid);

  /// Agregar platos: quien gestiona el pedido y, en pedidos de mesa, los
  /// meseros que colaboran.
  static bool canEdit(AppUser user, RestaurantOrder order) =>
      canManage(user, order) ||
      (order.editable &&
          order.kind.hasTable &&
          user.activo &&
          user.role == UserRole.mesero &&
          isCollaborator(user, order));

  /// Cambiar o retirar un plato: el que gestiona, o el colaborador que lo agregó.
  static bool canEditItem(
    AppUser user,
    RestaurantOrder order,
    OrderItem item,
  ) =>
      canManage(user, order) ||
      (canEdit(user, order) && item.addedById == user.uid);

  /// «Colaborar»: otro mesero, en un pedido de mesa todavía abierto.
  static bool canCollaborate(AppUser user, RestaurantOrder order) =>
      user.activo &&
      user.role == UserRole.mesero &&
      order.kind.hasTable &&
      order.editable &&
      order.waiterId != user.uid &&
      !isCollaborator(user, order);
}
