import 'package:equatable/equatable.dart';

import '../../../core/time/lima_time.dart';
import '../../cashier/models/cash_models.dart';
import '../../orders/models/order_item.dart';
import '../../orders/models/restaurant_order.dart';

/// Variación porcentual entera de [current] frente a [previous]; null si no se
/// puede calcular (ayer sin datos) para no inventar un «+∞ %».
int? percentChange(num current, num previous) {
  if (previous <= 0) return null;
  return ((current - previous) / previous * 100).round();
}

/// Ventas de un día de Lima (céntimos de sol).
class DailySales extends Equatable {
  const DailySales(this.dateKey, this.total, this.count);
  final String dateKey;
  final int total;
  final int count;
  @override
  List<Object?> get props => [dateKey, total, count];
}

/// Producto con las unidades vendidas en la semana.
class TopProduct extends Equatable {
  const TopProduct(this.name, this.quantity);
  final String name;
  final int quantity;
  @override
  List<Object?> get props => [name, quantity];
}

/// Ventas de los últimos 7 días y platos más vendidos. Sale de los pagos
/// cobrados: un pedido cancelado nunca tiene pago, así que no suma. Un pago
/// mixto es una sola venta con su total (no se cuenta por método).
class SalesSnapshot extends Equatable {
  const SalesSnapshot({
    required this.days,
    required this.top,
    required this.analyzedOrders,
    required this.truncated,
  });

  /// De hace 6 días hasta hoy (siempre 7 entradas, con ceros si no hubo).
  final List<DailySales> days;
  final List<TopProduct> top;

  /// Pedidos cuyos platos se analizaron para [top].
  final int analyzedOrders;

  /// Había más pedidos cobrados que los analizados (límite de lecturas).
  final bool truncated;

  DailySales get today => days.last;
  DailySales get yesterday => days[days.length - 2];
  int get weekTotal => days.fold(0, (a, d) => a + d.total);
  bool get hasSales => days.any((d) => d.count > 0);
  int? get todayChange => percentChange(today.total, yesterday.total);

  /// Hace 6 días (inicio) hasta mañana 00:00 (fin, excluido) en hora de Lima.
  static ({DateTime from, DateTime to}) range(DateTime now) {
    final start = LimaTime.startOfDay(now);
    return (
      from: start.subtract(const Duration(days: 6)),
      to: start.add(const Duration(days: 1)),
    );
  }

  /// Pagos más recientes primero, hasta [limit]: sus pedidos se leen para el top.
  static List<Payment> latest(Iterable<Payment> payments, int limit) {
    final sorted = payments.toList()
      ..sort(
        (a, b) => (b.at ?? DateTime(1970)).compareTo(a.at ?? DateTime(1970)),
      );
    return sorted.take(limit).toList();
  }

  factory SalesSnapshot.build(
    Iterable<Payment> payments,
    Iterable<OrderItem> items, {
    required DateTime now,
    required int analyzedOrders,
    required bool truncated,
    int topCount = 5,
  }) {
    final start = LimaTime.startOfDay(now);
    final keys = [
      for (var i = 6; i >= 0; i--)
        LimaTime.dateKey(start.subtract(Duration(days: i))),
    ];
    final totals = {for (final k in keys) k: 0};
    final counts = {for (final k in keys) k: 0};
    for (final p in payments) {
      final at = p.at;
      if (at == null) continue;
      final key = LimaTime.dateKey(at);
      if (!totals.containsKey(key)) continue;
      totals[key] = totals[key]! + p.total;
      counts[key] = counts[key]! + 1;
    }
    final qty = <String, int>{};
    final names = <String, String>{};
    for (final i in items) {
      qty[i.dishId] = (qty[i.dishId] ?? 0) + i.quantity;
      names[i.dishId] = i.name;
    }
    final top =
        [for (final e in qty.entries) TopProduct(names[e.key]!, e.value)]
          ..sort((a, b) {
            final byQty = b.quantity.compareTo(a.quantity);
            return byQty != 0 ? byQty : a.name.compareTo(b.name);
          });
    return SalesSnapshot(
      days: [for (final k in keys) DailySales(k, totals[k]!, counts[k]!)],
      top: top.take(topCount).toList(),
      analyzedOrders: analyzedOrders,
      truncated: truncated,
    );
  }

  @override
  List<Object?> get props => [days, top, analyzedOrders, truncated];
}

/// Indicadores y distribuciones calculados con los pedidos ya cargados.
class OrderStats extends Equatable {
  const OrderStats({
    required this.today,
    required this.yesterday,
    required this.open,
    required this.byHour,
    required this.byStatus,
  });

  /// Pedidos creados hoy / ayer (todos los estados, como el indicador previo).
  final int today;
  final int yesterday;
  final int open;

  /// Pedidos creados hoy por hora de Lima (24 posiciones).
  final List<int> byHour;

  /// Pedidos de los últimos 7 días por estado (solo los que existen).
  final Map<OrderStatus, int> byStatus;

  int? get change => percentChange(today, yesterday);
  bool get hasToday => today > 0;
  bool get hasStatuses => byStatus.values.any((v) => v > 0);

  factory OrderStats.build(Iterable<RestaurantOrder> orders, DateTime now) {
    final start = LimaTime.startOfDay(now);
    final todayKey = LimaTime.dateKey(start);
    final yesterdayKey = LimaTime.dateKey(
      start.subtract(const Duration(days: 1)),
    );
    final weekFrom = start.subtract(const Duration(days: 6));
    var today = 0;
    var yesterday = 0;
    var open = 0;
    final byHour = List.filled(24, 0);
    final byStatus = <OrderStatus, int>{};
    for (final o in orders) {
      if (o.status == OrderStatus.abierto) open++;
      final at = o.createdAt;
      if (at == null) continue;
      final key = LimaTime.dateKey(at);
      if (key == todayKey) {
        today++;
        byHour[LimaTime.wall(at).hour]++;
      } else if (key == yesterdayKey) {
        yesterday++;
      }
      if (!at.isBefore(weekFrom)) {
        byStatus[o.status] = (byStatus[o.status] ?? 0) + 1;
      }
    }
    return OrderStats(
      today: today,
      yesterday: yesterday,
      open: open,
      byHour: byHour,
      byStatus: byStatus,
    );
  }

  @override
  List<Object?> get props => [today, yesterday, open, byHour, byStatus];
}
