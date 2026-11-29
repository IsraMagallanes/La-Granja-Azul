import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/time/lima_time.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../orders/controllers/order_providers.dart';
import '../../orders/models/restaurant_order.dart';
import '../../roles/controllers/role_providers.dart';
import '../../tables/controllers/table_providers.dart';
import '../../../core/l10n/l10n.dart';

/// Dashboard compartido por Superadmin y Admin. Los indicadores salen de los
/// pedidos y mesas reales; los de ventas y reservas aparecerán con sus módulos.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    if (session is! Authenticated) return const SizedBox.shrink();
    final user = session.user;
    final permissions = ref
        .watch(permissionServiceProvider)
        .permissionsOf(user.role);
    final orders = ref.watch(ordersProvider).value;
    final tables = ref.watch(tablesProvider).value;

    final today = LimaTime.dateKey(DateTime.now());
    final ordersToday = orders
        ?.where(
          (o) => o.createdAt != null && LimaTime.dateKey(o.createdAt!) == today,
        )
        .length;
    final open = orders?.where((o) => o.status == OrderStatus.abierto).length;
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

    return PageBody(
      child: ListView(
        children: [
          WelcomeBanner(
            title: context.l10n.adminBienvenido(user.nombre),
            subtitle: context.l10n.adminResumenGeneralDelRestaurante(
              user.role.label,
            ),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 560 ? 2 : 1);
              final w = (c.maxWidth - 16 * (cols - 1)) / cols;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: w,
                    child: StatCard(
                      icon: Icons.receipt_long,
                      label: context.l10n.adminPedidosHoy,
                      value: '${ordersToday ?? '—'}',
                    ),
                  ),
                  SizedBox(
                    width: w,
                    child: StatCard(
                      icon: Icons.pending_actions,
                      label: context.l10n.adminPedidosAbiertos,
                      value: '${open ?? '—'}',
                    ),
                  ),
                  SizedBox(
                    width: w,
                    child: StatCard(
                      icon: Icons.table_restaurant,
                      label: context.l10n.adminMesasOcupadas,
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
          PanelCard(
            title: context.l10n.adminUltimosPedidos,
            child: orders == null || orders.isEmpty
                ? Text(
                    context.l10n.orderAunNoHayPedidos,
                    style: TextStyle(color: AppColors.inkMuted),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: [
                        DataColumn(label: Text(context.l10n.adminLugar)),
                        DataColumn(label: Text(context.l10n.adminResponsable)),
                        DataColumn(
                          label: Text(context.l10n.adminProductos),
                          numeric: true,
                        ),
                        DataColumn(label: Text(context.l10n.adminEstado)),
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
          const SizedBox(height: 16),
          PanelCard(
            title: context.l10n.adminPermisosDelRol,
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
