import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/features/orders/models/restaurant_order.dart';
import 'package:granja_azul/features/tables/screens/tables_screen.dart';

RestaurantOrder _order(OrderStatus status, {KitchenStatus? kitchen}) =>
    RestaurantOrder(
      id: 'o1',
      tableId: '1',
      waiterId: 'w1',
      waiterName: 'Ana',
      status: status,
      revision: 1,
      itemCount: 1,
      kitchen: kitchen,
      createdAt: DateTime.utc(2026, 11, 28),
      updatedAt: DateTime.utc(2026, 11, 28),
    );

void main() {
  group('resumen del pedido en la mesa ocupada', () {
    test('muestra mesero y estado del pedido', () {
      final text = tableOrderSummary(_order(OrderStatus.abierto));
      expect(text, contains('Mesero: Ana'));
      expect(text, contains('Abierto'));
    });
    test('un pedido en cocina muestra el estado de cocina', () {
      final text = tableOrderSummary(
        _order(OrderStatus.registrado, kitchen: KitchenStatus.preparando),
      );
      expect(text, contains('En preparación'));
    });
    test('si el pedido no es legible lo indica sin inventar datos', () {
      expect(tableOrderSummary(null), 'Pedido de otro mesero');
    });
  });
}
