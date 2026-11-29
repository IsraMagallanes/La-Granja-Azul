import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/money.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../orders/controllers/order_providers.dart';
import '../../orders/models/restaurant_order.dart';
import '../../roles/controllers/role_providers.dart';
import '../../tables/controllers/table_providers.dart';
import '../controllers/dashboard_providers.dart';
import '../models/dashboard_data.dart';
import '../widgets/dashboard_charts.dart';

/// Dashboard compartido por Superadmin y Admin. Los indicadores salen de los
/// pedidos, mesas y pagos reales: nada de datos de relleno. Ventas y productos
/// se leen al abrir y con el botón de actualizar; pedidos y mesas van en vivo.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await refreshDashboard(ref);
    if (mounted) setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).value;
    if (session is! Authenticated) return const SizedBox.shrink();
    final user = session.user;
    final permissions = ref
        .watch(permissionServiceProvider)
        .permissionsOf(user.role);
    final ordersAsync = ref.watch(ordersProvider);
    final orders = ordersAsync.value;
    final tables = ref.watch(tablesProvider).value;
    final salesAsync = ref.watch(dashboardSalesProvider);
    final sales = salesAsync.value;
    final l = context.l10n;

    final stats = orders == null
        ? null
        : OrderStats.build(orders, DateTime.now());
    final active = tables?.where((t) => t.active).toList();
    // Una mesa unida cuenta como ocupada cuando lo está la principal de su grupo.
    final byId = {for (final t in tables ?? const []) t.id: t};
    final occupied = active
        ?.where(
          (t) =>
              t.occupied ||
              (t.isJoined && (byId[t.joinedTo]?.occupied ?? false)),
        )
        .length;

    String? vsYesterday(int? change) => change == null
        ? null
        : l.dashVsAyer('${change > 0 ? '+' : ''}$change%');

    ChartLoad loadOf(AsyncValue<Object?> a) => a.hasValue
        ? ChartLoad.ready
        : (a.hasError ? ChartLoad.error : ChartLoad.loading);
    final salesLoad = loadOf(salesAsync);
    final ordersLoad = loadOf(ordersAsync);

    return PageBody(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: WelcomeBanner(
                    title: l.adminBienvenido(user.nombre),
                    subtitle: l.adminResumenGeneralDelRestaurante(
                      user.role.label,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filledTonal(
                  tooltip: l.dashRefrescar,
                  key: const ValueKey('dashboard-refresh'),
                  onPressed: _refreshing ? null : _refresh,
                  icon: _refreshing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth >= 1000
                    ? 4
                    : (c.maxWidth >= 520 ? 2 : 1);
                final w = (c.maxWidth - 16 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: w,
                      child: StatCard(
                        icon: Icons.payments_outlined,
                        label: l.dashVentasHoy,
                        value: sales == null
                            ? '—'
                            : context.money(sales.today.total),
                        hint: sales == null
                            ? null
                            : vsYesterday(sales.todayChange),
                      ),
                    ),
                    SizedBox(
                      width: w,
                      child: StatCard(
                        icon: Icons.receipt_long,
                        label: l.adminPedidosHoy,
                        value: '${stats?.today ?? '—'}',
                        hint: stats == null ? null : vsYesterday(stats.change),
                      ),
                    ),
                    SizedBox(
                      width: w,
                      child: StatCard(
                        icon: Icons.pending_actions,
                        label: l.adminPedidosAbiertos,
                        value: '${stats?.open ?? '—'}',
                      ),
                    ),
                    SizedBox(
                      width: w,
                      child: StatCard(
                        icon: Icons.table_restaurant,
                        label: l.adminMesasOcupadas,
                        value: occupied == null
                            ? '—'
                            : '$occupied / ${active!.length}',
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth >= 900 ? 2 : 1;
                final w = (c.maxWidth - 16 * (cols - 1)) / cols;
                Widget cell(Widget child) => SizedBox(width: w, child: child);
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    cell(
                      ChartPanel(
                        title: l.dashVentas7Dias,
                        load: salesLoad,
                        isEmpty: sales != null && !sales.hasSales,
                        emptyMessage: l.dashSinVentasSemana,
                        footnote: sales == null
                            ? null
                            : l.dashTotalSemana(context.money(sales.weekTotal)),
                        builder: (_) => SalesLineChart(sales: sales!),
                      ),
                    ),
                    cell(
                      ChartPanel(
                        title: l.dashPedidosPorHora,
                        load: ordersLoad,
                        isEmpty: stats != null && !stats.hasToday,
                        emptyMessage: l.dashSinPedidosHoy,
                        builder: (_) => HourlyBarChart(stats: stats!),
                      ),
                    ),
                    cell(
                      ChartPanel(
                        title: l.dashPedidosPorEstado,
                        load: ordersLoad,
                        isEmpty: stats != null && !stats.hasStatuses,
                        emptyMessage: l.dashSinPedidosSemana,
                        builder: (_) => StatusDonut(
                          stats: stats!,
                          colorOf: (s) => orderTone(s).foreground,
                        ),
                      ),
                    ),
                    cell(
                      ChartPanel(
                        title: l.dashTopProductos,
                        load: salesLoad,
                        isEmpty: sales != null && sales.top.isEmpty,
                        emptyMessage: l.dashSinProductos,
                        footnote: sales != null && sales.truncated
                            ? l.dashTruncado(sales.analyzedOrders)
                            : null,
                        builder: (_) => TopProductsChart(sales: sales!),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: PanelCard(
                title: l.adminUltimosPedidos,
                child: orders == null || orders.isEmpty
                    ? Text(
                        l.orderAunNoHayPedidos,
                        style: TextStyle(color: AppColors.inkMuted),
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 520),
                          child: DataTable(
                            columns: [
                              DataColumn(label: Text(l.adminLugar)),
                              DataColumn(label: Text(l.adminResponsable)),
                              DataColumn(
                                label: Text(l.adminProductos),
                                numeric: true,
                              ),
                              DataColumn(label: Text(l.adminEstado)),
                            ],
                            rows: [
                              for (final o in orders.take(5))
                                DataRow(
                                  cells: [
                                    DataCell(Text(o.placeLabel)),
                                    DataCell(Text(o.waiterName)),
                                    DataCell(Text('${o.itemCount}')),
                                    DataCell(
                                      StatusPill(
                                        o.status.label,
                                        tone: orderTone(o.status),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            PanelCard(
              title: l.adminPermisosDelRol,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in permissions) Chip(label: Text(p.name)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Color de la etiqueta de un pedido según su estado.
StatusTone orderTone(OrderStatus status) => switch (status) {
  OrderStatus.abierto => StatusTone.warning,
  OrderStatus.registrado => StatusTone.success,
  OrderStatus.pagado => StatusTone.info,
  OrderStatus.cancelado => StatusTone.danger,
};
