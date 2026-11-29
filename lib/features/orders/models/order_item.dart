import '../../../core/format/money.dart';
import '../../../core/l10n/current_l10n.dart';
import '../../users/models/app_user.dart';

class OrderItem {
  const OrderItem({
    required this.dishId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.notes,
    this.addedById,
    this.addedByName,
    this.addedAt,
  });
  final String dishId;
  final String name;
  final double price;
  final int quantity;
  final String notes;

  /// Quién agregó el plato y cuándo (los platos antiguos no lo tienen).
  final String? addedById;
  final String? addedByName;
  final DateTime? addedAt;
  int get unitCents => (price * 100).round();
  int get subtotalCents => unitCents * quantity;
  factory OrderItem.fromMap(String id, Map<String, dynamic> d) => OrderItem(
    dishId: id,
    name: d['nombre'] as String,
    price: (d['precio'] as num).toDouble(),
    quantity: d['cantidad'] as int,
    notes: d['observaciones'] as String,
    addedById: d['agregadoPor'] as String?,
    addedByName: d['agregadoPorNombre'] as String?,
    addedAt: toDateOrNull(d['agregadoEn']),
  );
}

/// Importe en soles con los separadores del país activo (solo presentación).
String soles(int cents) =>
    MoneyFormatter(localeTag: currentNumberLocale).format(cents);
int orderTotal(Iterable<OrderItem> items) =>
    items.fold(0, (total, item) => total + item.subtotalCents);
