import '../../../core/format/money.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/time/lima_time.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../cashier/models/cash_models.dart';
import '../../cashier/models/tip.dart';
import '../../cashier/widgets/payment_text.dart';
import '../../inventory/models/inventory_models.dart';
import '../../orders/widgets/order_async_view.dart';
import '../controllers/report_providers.dart';
import '../models/report_models.dart';
import '../../../core/l10n/l10n.dart';

/// Reportes y estadísticas de Admin y Superadmin: ventas, platos, asistencia
/// e inventario, por periodo (días de Lima). Solo lectura.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.today;

  static const _tabIcons = [
    Icons.attach_money,
    Icons.restaurant_menu,
    Icons.access_time,
    Icons.inventory_2,
  ];

  List<String> _tabLabels(BuildContext context) => [
    context.l10n.reportTabSales,
    context.l10n.reportTabDishes,
    context.l10n.reportTabAttendance,
    context.l10n.reportTabInventory,
  ];

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: _tabIcons.length,
    child: Column(
      children: [
        Material(
          color: AppColors.surface,
          child: Column(
            children: [
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  for (var i = 0; i < _tabIcons.length; i++)
                    Tab(icon: Icon(_tabIcons[i]), text: _tabLabels(context)[i]),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final p in ReportPeriod.values)
                        FilterPill(
                          label: p.label,
                          selected: p == _period,
                          onTap: () => setState(() => _period = p),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            children: [
              SalesTab(period: _period),
              DishesTab(period: _period),
              AttendanceTab(period: _period),
              InventoryTab(period: _period),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _stat(IconData icon, String label, String value) => SizedBox(
  width: 210,
  child: StatCard(icon: icon, label: label, value: value),
);

/// Barra horizontal proporcional a [fraction] (0–1).
Widget _bar(double fraction, {Color? color}) => ClipRRect(
  borderRadius: BorderRadius.circular(4),
  child: LinearProgressIndicator(
    value: fraction.clamp(0, 1).toDouble(),
    minHeight: 8,
    color: color,
    backgroundColor: AppColors.blueSoft,
  ),
);

class _RefreshHeader extends StatelessWidget {
  const _RefreshHeader({
    required this.title,
    required this.subtitle,
    this.onRefresh,
  });
  final String title;
  final String subtitle;
  final VoidCallback? onRefresh;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: SectionHeader(title: title, subtitle: subtitle),
      ),
      if (onRefresh != null)
        IconButton(
          tooltip: context.l10n.ratesRefresh,
          icon: const Icon(Icons.refresh),
          onPressed: onRefresh,
        ),
    ],
  );
}

class SalesTab extends ConsumerWidget {
  const SalesTab({super.key, required this.period});
  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) => OrderAsyncView(
    value: ref.watch(salesReportProvider(period)),
    onRetry: () => ref.invalidate(salesReportProvider(period)),
    builder: (r) {
      final maxDay = r.byDay.fold(0, (a, d) => d.total > a ? d.total : a);
      return PageBody(
        child: ListView(
          children: [
            _RefreshHeader(
              title: context.l10n.reportVentas(period.label),
              subtitle: context.l10n.reportPedidosCobradosEnCajaHoras,
              onRefresh: () => ref.invalidate(salesReportProvider(period)),
            ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _stat(
                  Icons.attach_money,
                  context.l10n.reportTotalSold,
                  context.money(r.total),
                ),
                _stat(
                  Icons.receipt_long,
                  context.l10n.reportTabSales,
                  '${r.count}',
                ),
                _stat(
                  Icons.trending_up,
                  context.l10n.reportAverageTicket,
                  context.money(r.average),
                ),
                _stat(
                  Icons.schedule,
                  context.l10n.reportPeakHour,
                  r.peakHour == null
                      ? '—'
                      : '${r.peakHour.toString().padLeft(2, '0')}:00',
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (r.count == 0)
              StateMessage(
                icon: Icons.bar_chart,
                title: context.l10n.cashierNoHayVentasEnEste,
              )
            else ...[
              PanelCard(
                title: context.l10n.reportPorMetodoDePago,
                child: Column(
                  children: [
                    for (final m in PaymentMethod.values)
                      _line(
                        m.label,
                        '${context.money(r.byMethod[m]!)} · ${context.l10n.cashierOperaciones(r.countByMethod[m] ?? 0)}',
                        r.total == 0 ? 0 : r.byMethod[m]! / r.total,
                      ),
                    const Divider(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.reportOperacionesMixtas(
                              r.mixedPayments.length,
                              context.money(r.mixedTotal),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      context.l10n.reportMixtasYaRepartidas,
                      style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _TipsPanel(tips: r.tips),
              if (r.mixedPayments.isNotEmpty) ...[
                const SizedBox(height: 12),
                PanelCard(
                  title: context.l10n.reportDesglosePagosMixtos,
                  child: Column(
                    children: [
                      for (final p in r.mixedPayments.take(30))
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${p.placeLabel} · ${context.money(p.total)}',
                          ),
                          subtitle: Text(paymentBreakdownText(context, p)),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              PanelCard(
                title: context.l10n.reportComprobantesSolicitados,
                child: r.receiptRequests.isEmpty
                    ? Text(context.l10n.reportSinComprobantes)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.reportComprobantesResumen(
                              r.boletaCount,
                              r.invoiceCount,
                            ),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            context.l10n.receiptNoEmitidosAun,
                            style: TextStyle(
                              color: AppColors.inkMuted,
                              fontSize: 12,
                            ),
                          ),
                          for (final p in r.receiptRequests.take(30))
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                '${p.placeLabel} · ${context.money(p.total)}',
                              ),
                              subtitle: Text(
                                receiptSummaryText(context, p.receipt!),
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              PanelCard(
                title: context.l10n.reportPorDia,
                child: Column(
                  children: [
                    for (final d in r.byDay)
                      _line(
                        d.dateKey,
                        '${context.money(d.total)} · ${d.count}',
                        maxDay == 0 ? 0 : d.total / maxDay,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PanelCard(
                title: context.l10n.reportPorCajero,
                child: Column(
                  children: [
                    for (final c in r.byCashier)
                      _line(
                        c.name,
                        '${context.money(c.total)} · ${c.count}',
                        r.total == 0 ? 0 : c.total / r.total,
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}

/// Propinas del periodo, aparte de las ventas: total, por método y por mesero.
class _TipsPanel extends StatelessWidget {
  const _TipsPanel({required this.tips});
  final TipsReport tips;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final maxWaiter = tips.byWaiter.fold(
      0,
      (a, w) => w.total > a ? w.total : a,
    );
    return PanelCard(
      title: l.reportPropinas,
      child: tips.count == 0
          ? Text(l.reportSinPropinas)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.reportPropinasTotal(
                    context.money(tips.total),
                    l.cashierOperaciones(tips.count),
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  l.reportPropinasPorMetodo,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                for (final m in TipValidation.methods)
                  _line(
                    m.label,
                    '${context.money(tips.byMethod[m] ?? 0)} · ${l.cashierOperaciones(tips.countByMethod[m] ?? 0)}',
                    tips.total == 0 ? 0 : (tips.byMethod[m] ?? 0) / tips.total,
                  ),
                const Divider(),
                Text(
                  l.reportPropinasPorMesero,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                for (final w in tips.byWaiter)
                  _line(
                    w.name,
                    '${context.money(w.total)} · ${l.cashierOperaciones(w.count)}',
                    maxWaiter == 0 ? 0 : w.total / maxWaiter,
                  ),
                const SizedBox(height: 4),
                Text(
                  l.reportPropinasNota,
                  style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
                ),
              ],
            ),
    );
  }
}

Widget _line(String label, String value, double fraction) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
      const SizedBox(height: 3),
      _bar(fraction),
    ],
  ),
);

class DishesTab extends ConsumerStatefulWidget {
  const DishesTab({super.key, required this.period});
  final ReportPeriod period;
  @override
  ConsumerState<DishesTab> createState() => _DishesTabState();
}

class _DishesTabState extends ConsumerState<DishesTab> {
  ReportPeriod? _requested;

  @override
  Widget build(BuildContext context) {
    final period = widget.period;
    final header = SectionHeader(
      title: context.l10n.reportPlatos(period.label),
      subtitle: context.l10n.reportLoMasVendidoCon(maxDishOrders),
    );
    if (_requested != period) {
      return PageBody(
        child: ListView(
          children: [
            header,
            FilledButton.icon(
              icon: const Icon(Icons.analytics),
              onPressed: () => setState(() => _requested = period),
              label: Text(context.l10n.reportAnalizarPlatosVendidos),
            ),
          ],
        ),
      );
    }
    return OrderAsyncView(
      value: ref.watch(dishReportProvider(period)),
      onRetry: () => ref.invalidate(dishReportProvider(period)),
      builder: (r) => PageBody(
        child: ListView(
          children: [
            _RefreshHeader(
              title: context.l10n.reportPlatos(period.label),
              subtitle: context.l10n.reportCostoYMargenEstimadosCon,
              onRefresh: () => ref.invalidate(dishReportProvider(period)),
            ),
            if (r.truncated)
              Card(
                color: AppColors.warnBg,
                child: ListTile(
                  leading: Icon(Icons.info, color: AppColors.warnFg),
                  title: Text(
                    context.l10n.reportSoloSeAnalizaronLos(maxDishOrders),
                  ),
                ),
              ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _stat(
                  Icons.restaurant_menu,
                  context.l10n.reportDishesSold,
                  '${r.units}',
                ),
                _stat(
                  Icons.attach_money,
                  context.l10n.reportRevenue,
                  context.money(r.revenue),
                ),
                _stat(
                  Icons.receipt_long,
                  context.l10n.reportOrders,
                  '${r.orders}',
                ),
                _stat(
                  Icons.trending_up,
                  context.l10n.reportEstimatedMargin,
                  r.coveredRevenue == 0
                      ? '—'
                      : context.money(r.coveredRevenue - r.coveredCost),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (r.withoutRecipe > 0 && r.rows.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  context.l10n.reportDishesWithoutRecipe(r.withoutRecipe),
                  style: TextStyle(color: AppColors.inkMuted),
                ),
              ),
            if (r.rows.isEmpty)
              StateMessage(
                icon: Icons.restaurant_menu,
                title: context.l10n.reportNoHayPlatosVendidosEn,
              ),
            for (final (i, d) in r.rows.indexed)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.blueSoft,
                    child: Text('${i + 1}'),
                  ),
                  title: Text(
                    d.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    d.cost == null
                        ? context.l10n.reportIngresoSinReceta(
                            context.money(d.revenue),
                          )
                        : context.l10n.reportIngresoCostoMargen(
                            context.money(d.revenue),
                            context.money(d.cost!),
                            context.money(d.margin!),
                          ),
                  ),
                  trailing: Text(
                    '× ${d.quantity}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AttendanceTab extends ConsumerWidget {
  const AttendanceTab({super.key, required this.period});
  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) => OrderAsyncView(
    value: ref.watch(attendanceSummaryProvider(period)),
    onRetry: () => ref.invalidate(attendanceSummaryProvider(period)),
    builder: (r) => PageBody(
      child: ListView(
        children: [
          SectionHeader(
            title: context.l10n.reportAsistencia(period.label),
            subtitle: context.l10n.reportJornadasYHorasPorPersona,
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _stat(
                Icons.people,
                context.l10n.reportPeople,
                '${r.workers.length}',
              ),
              _stat(
                Icons.event_available,
                context.l10n.reportShifts,
                '${r.shifts}',
              ),
              _stat(
                Icons.schedule,
                context.l10n.reportHours,
                (r.minutes / 60).toStringAsFixed(1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (r.workers.isEmpty)
            StateMessage(
              icon: Icons.access_time,
              title: context.l10n.reportNoHayAsistenciasEnEste,
            ),
          for (final w in r.workers)
            Card(
              child: ListTile(
                title: Text(
                  w.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  context.l10n.reportWorkerSummary(
                    w.shifts,
                    w.open,
                    w.regularized,
                  ),
                ),
                trailing: Text(
                  context.l10n.reportHoursValue(w.hours.toStringAsFixed(1)),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class InventoryTab extends ConsumerWidget {
  const InventoryTab({super.key, required this.period});
  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) => OrderAsyncView(
    value: ref.watch(inventoryReportProvider(period)),
    onRetry: () => ref.invalidate(inventoryReportProvider(period)),
    builder: (r) => PageBody(
      child: ListView(
        children: [
          _RefreshHeader(
            title: context.l10n.reportInventarioYCostos(period.label),
            subtitle: context.l10n.reportValorDelStockActualCompras,
            onRefresh: () => ref.invalidate(inventoryReportProvider(period)),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _stat(
                Icons.inventory_2,
                context.l10n.reportStockValue,
                context.money(r.valuation),
              ),
              _stat(
                Icons.shopping_cart,
                context.l10n.reportPurchasesReceived,
                context.money(r.purchased),
              ),
              _stat(
                Icons.local_shipping,
                context.l10n.reportPurchaseCount,
                '${r.purchases}',
              ),
              _stat(
                Icons.delete_outline,
                context.l10n.reportWasteCost,
                context.money(r.wasteCost),
              ),
              _stat(
                Icons.warning_amber,
                context.l10n.reportLowStock,
                '${r.low.length}',
              ),
              _stat(
                Icons.remove_shopping_cart,
                context.l10n.reportOutOfStock,
                '${r.out}',
              ),
            ],
          ),
          const SizedBox(height: 12),
          PanelCard(
            title: context.l10n.reportMovimientosDelPeriodo,
            child: Column(
              children: [
                for (final k in MovementKind.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Expanded(child: Text(k.label)),
                        Text(
                          '${r.movementsByKind[k]}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PanelCard(
            title: context.l10n.reportInsumosConStockBajo,
            child: r.low.isEmpty
                ? Text(context.l10n.reportNinguno)
                : Column(
                    children: [
                      for (final s in r.low)
                        ListTile(
                          dense: true,
                          title: Text(s.name),
                          subtitle: Text(
                            context.l10n.reportMinimo(
                              Qty.format(s.minStock),
                              s.unit.label,
                            ),
                          ),
                          trailing: Text(
                            s.stockLabel,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: s.isOut ? AppColors.dangerFg : null,
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              context.l10n.reportGeneradoHoraDeLima(
                LimaTime.formatDateTime(DateTime.now()),
              ),
              style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
            ),
          ),
        ],
      ),
    ),
  );
}
