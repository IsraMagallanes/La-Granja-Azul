import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../admin/screens/dashboard_screen.dart' show orderTone;
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../controllers/order_providers.dart';
import '../models/restaurant_order.dart';
import '../services/order_policy.dart';
import '../widgets/operation_button.dart';
import '../widgets/order_async_view.dart';
import '../widgets/order_detail.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => OrderAsyncView(
    value: ref.watch(ordersProvider),
    onRetry: () => ref.invalidate(ordersProvider),
    builder: (orders) => PageBody(
      child: ListView(
        children: [
          const SectionHeader(
            title: 'Pedidos',
            subtitle: 'Toca un pedido para ver su detalle.',
          ),
          // Compras al momento y pedidos para recoger: no usan ninguna mesa.
          if (ref.watch(sessionProvider).value case final Authenticated s
              when OrderPolicy.canOpenTakeaway(s.user))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final kind in [OrderKind.sinMesa, OrderKind.paraLlevar])
                    OperationButton(
                      key: ValueKey('new-${kind.name}'),
                      label: kind.label,
                      onPressed: () async {
                        final id = await ref
                            .read(orderServiceProvider)
                            .openTakeaway(kind, s.user.uid);
                        if (context.mounted) await showOrderDetail(context, id);
                      },
                    ),
                ],
              ),
            ),
          if (orders.isEmpty)
            const StateMessage(
              icon: Icons.receipt_long,
              title: 'Aún no hay pedidos para mostrar.',
            ),
          for (final order in orders)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.blueSoft,
                    child: Icon(
                      order.kind.hasTable
                          ? Icons.receipt_long
                          : Icons.shopping_bag_outlined,
                      color: AppColors.blue,
                    ),
                  ),
                  title: Text(
                    order.placeLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${order.itemCount} productos · Responsable: ${order.waiterName}'
                    '${order.kitchen == null ? '' : ' · Cocina: ${order.kitchen!.label}'}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusPill(
                        order.status.label,
                        tone: orderTone(order.status),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () => showOrderDetail(context, order.id),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
