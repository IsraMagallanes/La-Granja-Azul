import '../../../core/format/money.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../orders/controllers/order_providers.dart';
import '../../orders/models/order_item.dart';
import '../../orders/models/restaurant_order.dart';
import '../../orders/widgets/order_async_view.dart';
import '../../orders/widgets/order_detail.dart';
import '../controllers/cash_providers.dart';
import '../widgets/charge_dialog.dart';
import 'cash_view.dart';
import 'sales_views.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/current_l10n.dart';

enum CashSection {
  charge(Icons.point_of_sale),
  box(Icons.account_balance_wallet),
  sales(Icons.bar_chart),
  history(Icons.history);

  const CashSection(this.icon);

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    charge => currentL10n.enumCashSectionCharge,
    box => currentL10n.enumCashSectionBox,
    sales => currentL10n.enumCashSectionSales,
    history => currentL10n.enumCashSectionHistory,
  };
  final IconData icon;
}

/// Área de Caja. Tiene su propia navegación vertical (riel lateral; barra
/// inferior en celular) con Cobrar, Caja, Ventas e Historial. Cajeros, Admin y
/// Superadmin entran por «Caja» del panel principal.
class CashierScreen extends ConsumerStatefulWidget {
  const CashierScreen({super.key, this.initial = CashSection.charge});
  final CashSection initial;
  @override
  ConsumerState<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends ConsumerState<CashierScreen> {
  late CashSection _section = widget.initial;

  Widget _body() => switch (_section) {
    CashSection.charge => ChargeView(
      onOpenBox: () => setState(() => _section = CashSection.box),
    ),
    CashSection.box => const CashView(),
    CashSection.sales => const SalesView(),
    CashSection.history => const HistoryView(),
  };

  @override
  Widget build(BuildContext context) {
    final box = ref.watch(openBoxProvider).value;
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 720;
        final destinations = [for (final s in CashSection.values) s];
        if (wide) {
          return Row(
            children: [
              NavigationRail(
                backgroundColor: AppColors.surface,
                selectedIndex: destinations.indexOf(_section),
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: StatusPill(
                    box == null
                        ? context.l10n.cashierCajaCerrada
                        : context.l10n.cashierCajaAbierta,
                    tone: box == null ? StatusTone.neutral : StatusTone.success,
                  ),
                ),
                onDestinationSelected: (i) =>
                    setState(() => _section = destinations[i]),
                destinations: [
                  for (final s in destinations)
                    NavigationRailDestination(
                      icon: Icon(s.icon),
                      label: Text(s.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: _body()),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: _body()),
            NavigationBar(
              selectedIndex: destinations.indexOf(_section),
              onDestinationSelected: (i) =>
                  setState(() => _section = destinations[i]),
              destinations: [
                for (final s in destinations)
                  NavigationDestination(icon: Icon(s.icon), label: s.label),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Pedidos entregados en mesa, listos para cobrar.
class ChargeView extends ConsumerWidget {
  const ChargeView({super.key, required this.onOpenBox});
  final VoidCallback onOpenBox;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    if (session is! Authenticated) return const SizedBox();
    final box = ref.watch(openBoxProvider);
    return OrderAsyncView(
      value: ref.watch(ordersProvider),
      onRetry: () => ref.invalidate(ordersProvider),
      builder: (orders) {
        bool registered(RestaurantOrder o) =>
            o.status == OrderStatus.registrado;
        final ready =
            [
              for (final o in orders)
                if (registered(o) && o.kitchen == KitchenStatus.entregado) o,
            ]..sort(
              (a, b) => (a.updatedAt ?? DateTime(1970)).compareTo(
                b.updatedAt ?? DateTime(1970),
              ),
            );
        final inProgress = [
          for (final o in orders)
            if (registered(o) && o.kitchen != KitchenStatus.entregado) o,
        ];
        return PageBody(
          child: ListView(
            children: [
              SectionHeader(
                title: context.l10n.cashierCobrar,
                subtitle: context.l10n.cashierPedidosEntregadosEnMesaAl,
              ),
              if (box.value == null)
                Card(
                  color: AppColors.warnBg,
                  child: ListTile(
                    leading: Icon(Icons.lock, color: AppColors.warnFg),
                    title: Text(context.l10n.cashierLaCajaEstaCerrada2),
                    trailing: TextButton(
                      onPressed: onOpenBox,
                      child: Text(context.l10n.cashierIrACaja),
                    ),
                  ),
                ),
              if (ready.isEmpty)
                StateMessage(
                  icon: Icons.point_of_sale,
                  title: context.l10n.cashierNoHayPedidosEntregadosPor,
                ),
              for (final o in ready)
                _ChargeRow(order: o, canCharge: box.value != null),
              if (inProgress.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  context.l10n.cashierAunNoEntregados,
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                for (final o in inProgress)
                  ListTile(
                    leading: const Icon(Icons.hourglass_bottom),
                    title: Text('${o.placeLabel} · ${o.waiterName}'),
                    subtitle: Text(
                      context.l10n.orderKitchenLine(o.kitchen?.label ?? '—'),
                    ),
                    onTap: () => showOrderDetail(context, o.id),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ChargeRow extends ConsumerWidget {
  const _ChargeRow({required this.order, required this.canCharge});
  final RestaurantOrder order;
  final bool canCharge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(orderItemsProvider(order.id)).value;
    final narrow =
        MediaQuery.sizeOf(context).width < 600 ||
        MediaQuery.textScalerOf(context).scale(14) > 19;
    final actions = <Widget>[
      Text(
        items == null ? '…' : context.money(orderTotal(items)),
        style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.blue),
      ),
      const SizedBox(width: 12),
      FilledButton(
        onPressed: canCharge
            ? () => showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) => ChargeDialog(order: order),
              )
            : null,
        child: Text(context.l10n.cashierCobrar),
      ),
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: AppColors.blueSoft,
          child: Icon(
            order.kind.hasTable
                ? Icons.table_restaurant
                : Icons.shopping_bag_outlined,
            color: AppColors.blue,
          ),
        ),
        title: Text(
          order.placeLabel,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.cashierPlatosAtendio(
                      order.itemCount,
                      order.waiterName,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: actions,
                  ),
                ],
              )
            : Text(
                context.l10n.cashierPlatosAtendio(
                  order.itemCount,
                  order.waiterName,
                ),
              ),
        trailing: narrow
            ? null
            : Row(mainAxisSize: MainAxisSize.min, children: actions),
        isThreeLine: narrow,
        onTap: () => showOrderDetail(context, order.id),
      ),
    );
  }
}
