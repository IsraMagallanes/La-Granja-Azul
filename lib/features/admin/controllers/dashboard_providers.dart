import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../orders/controllers/order_providers.dart';
import '../../reports/controllers/report_providers.dart';
import '../../tables/controllers/table_providers.dart';
import '../models/dashboard_data.dart';

/// Pedidos cobrados cuyos platos se leen para el «top» (cada pedido cuesta una
/// lectura de sus detalles: cuota diaria de Spark).
const dashboardMaxOrders = 100;

/// Lecturas de detalles que se lanzan a la vez.
const _chunk = 10;

/// Ventas de los últimos 7 días y platos más vendidos. Lee los pagos de la
/// semana y, en paralelo por tandas, los detalles de los pedidos cobrados.
/// No se actualiza sola: el botón de refrescar del dashboard la invalida.
final dashboardSalesProvider = FutureProvider.autoDispose<SalesSnapshot>((
  ref,
) async {
  final repository = ref.watch(reportsRepositoryProvider);
  final now = DateTime.now();
  final r = SalesSnapshot.range(now);
  final payments = await repository.payments(r.from, r.to);
  final used = SalesSnapshot.latest(payments, dashboardMaxOrders);
  final ids = [for (final p in used) p.orderId];
  final batches = await Future.wait([
    for (var i = 0; i < ids.length; i += _chunk)
      repository.soldItems(ids.sublist(i, (i + _chunk).clamp(0, ids.length))),
  ]);
  return SalesSnapshot.build(
    payments,
    [for (final b in batches) ...b],
    now: now,
    analyzedOrders: used.length,
    truncated: payments.length > used.length,
  );
}, retry: (_, _) => null);

/// Vuelve a cargar los pedidos, las mesas y las ventas a la vez y espera a que
/// terminen.
Future<void> refreshDashboard(WidgetRef ref) {
  ref
    ..invalidate(ordersProvider)
    ..invalidate(tablesProvider)
    ..invalidate(dashboardSalesProvider);
  return Future.wait([
    ref.read(ordersProvider.future),
    ref.read(tablesProvider.future),
    ref.read(dashboardSalesProvider.future),
  ]).then((_) {}, onError: (_) {});
}
