import '../../../core/format/money.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/time/lima_time.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../orders/widgets/order_async_view.dart';
import '../../orders/widgets/order_detail.dart';
import '../controllers/cash_providers.dart';
import '../models/cash_models.dart';
import '../models/tip.dart';
import '../widgets/payment_text.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/current_l10n.dart';

enum _Range {
  today,
  current,
  all;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    today => currentL10n.enumRangeToday,
    current => currentL10n.enumRangeCurrent,
    all => currentL10n.enumRangeAll,
  };
}

/// Ventas cobradas, con total por método de pago.
class SalesView extends ConsumerStatefulWidget {
  const SalesView({super.key});
  @override
  ConsumerState<SalesView> createState() => _SalesViewState();
}

class _SalesViewState extends ConsumerState<SalesView> {
  _Range _range = _Range.today;

  @override
  Widget build(BuildContext context) {
    final box = ref.watch(openBoxProvider).value;
    final value = switch (_range) {
      _Range.today => ref.watch(todayPaymentsProvider),
      _Range.current =>
        box == null
            ? const AsyncData(<Payment>[])
            : ref.watch(boxPaymentsProvider(box.id)),
      _Range.all => ref.watch(allPaymentsProvider),
    };
    return OrderAsyncView(
      value: value,
      onRetry: () => ref.invalidate(todayPaymentsProvider),
      builder: (payments) {
        final summary = CashSummary.from(
          initial: 0,
          payments: payments,
          movements: const [],
        );
        return PageBody(
          child: ListView(
            children: [
              SectionHeader(
                title: context.l10n.cashierVentas,
                subtitle: context.l10n.cashierPedidosCobradosHorasDeLima,
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final r in _Range.values)
                    FilterPill(
                      label: r.label,
                      selected: r == _range,
                      onTap: () => setState(() => _range = r),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 210,
                    child: StatCard(
                      icon: Icons.attach_money,
                      label: context.l10n.cashierTotalVendido,
                      value: context.money(summary.totalSales),
                    ),
                  ),
                  SizedBox(
                    width: 210,
                    child: StatCard(
                      icon: Icons.receipt_long,
                      label: context.l10n.cashierVentas,
                      value: '${summary.salesCount}',
                    ),
                  ),
                  for (final m in PaymentMethod.values)
                    SizedBox(
                      width: 210,
                      child: StatCard(
                        icon: m.isCash ? Icons.payments : Icons.credit_card,
                        label: m.label,
                        value: context.money(summary.byMethod[m]!),
                        hint: context.l10n.cashierOperaciones(
                          summary.countByMethod[m] ?? 0,
                        ),
                      ),
                    ),
                  SizedBox(
                    width: 210,
                    child: StatCard(
                      icon: Icons.call_split,
                      label: context.l10n.cashierMixto,
                      value: '${summary.mixedCount}',
                      hint: context.l10n.cashierOperacionesMixtas,
                    ),
                  ),
                  SizedBox(
                    width: 210,
                    child: StatCard(
                      icon: Icons.request_page,
                      label: context.l10n.receiptPendientesDeEmision,
                      value:
                          '${payments.where((p) => p.receipt != null).length}',
                      hint: context.l10n.receiptNoEmitidosAun,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (payments.isEmpty)
                StateMessage(
                  icon: Icons.bar_chart,
                  title: context.l10n.cashierNoHayVentasEnEste,
                ),
              for (final p in payments)
                Card(
                  child: ListTile(
                    leading: Icon(Icons.receipt, color: AppColors.blue),
                    title: Text('${p.placeLabel} · ${context.money(p.total)}'),
                    isThreeLine: p.isMixed || p.receipt != null,
                    subtitle: Text(
                      '${p.methodLabel} · ${p.byName}'
                      '${p.at == null ? '' : ' · ${LimaTime.formatDateTime(p.at!)}'}'
                      '${p.isMixed ? '\n${paymentBreakdownText(context, p)}' : ''}'
                      '${p.receipt == null ? '' : '\n${receiptSummaryText(context, p.receipt!)}'}',
                    ),
                    trailing: p.change > 0
                        ? Text(
                            context.l10n.cashierVuelto(context.money(p.change)),
                          )
                        : null,
                    onTap: () => showOrderDetail(context, p.orderId),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Cajas abiertas y cerradas, con sus totales y diferencias.
class HistoryView extends ConsumerWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => OrderAsyncView(
    value: ref.watch(boxesProvider),
    onRetry: () => ref.invalidate(boxesProvider),
    builder: (boxes) => PageBody(
      child: ListView(
        children: [
          SectionHeader(
            title: context.l10n.cashierHistorialDeCajas,
            subtitle: context.l10n.cashierLasUltimas60Cajas,
          ),
          if (boxes.isEmpty)
            StateMessage(
              icon: Icons.history,
              title: context.l10n.cashierAunNoHayCajas,
            ),
          for (final b in boxes) _BoxCard(box: b),
        ],
      ),
    ),
  );
}

class _BoxCard extends StatelessWidget {
  const _BoxCard({required this.box});
  final CashBox box;

  @override
  Widget build(BuildContext context) {
    final diff = box.difference;
    final opened = box.openedAt == null
        ? '—'
        : LimaTime.formatDateTime(box.openedAt!);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.cashierAbiertaPor(opened, box.openedByName),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                if (!box.closed)
                  StatusPill(context.l10n.cashierAbierta, tone: StatusTone.info)
                else
                  StatusPill(
                    diff == 0
                        ? context.l10n.cashierCuadra
                        : diff! > 0
                        ? context.l10n.cashierSobran(context.money(diff))
                        : context.l10n.cashierFaltan(context.money(-diff)),
                    tone: diff == 0 ? StatusTone.success : StatusTone.danger,
                  ),
              ],
            ),
            if (box.closed) ...[
              Text(
                'Cerrada ${box.closedAt == null ? '' : LimaTime.formatDateTime(box.closedAt!)} por ${box.closedByName ?? '—'}',
                style: TextStyle(color: AppColors.inkMuted),
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.cashierFondoEfectivoOtrosIngresos(
                  context.money(box.initial),
                  context.money(box.cashSales ?? 0),
                  context.money(box.otherSales ?? 0),
                  context.money(box.income ?? 0),
                  context.money(box.expenses ?? 0),
                  box.salesCount ?? 0,
                ),
              ),
              if (box.tips.isNotEmpty)
                Text(
                  context.l10n.cashierPropinasCaja(
                    [
                      for (final m in TipValidation.methods)
                        '${m.label} ${context.money(box.tips[m] ?? 0)}',
                    ].join(' · '),
                  ),
                ),
              Text(
                context.l10n.cashierEsperadoContado(
                  context.money(box.expected ?? 0),
                  context.money(box.counted ?? 0),
                ),
              ),
              if (box.closeNotes.isNotEmpty)
                Text(context.l10n.cashierNota(box.closeNotes)),
            ],
          ],
        ),
      ),
    );
  }
}
