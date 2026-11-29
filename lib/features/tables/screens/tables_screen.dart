import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../../core/time/lima_time.dart';
import '../../orders/controllers/order_providers.dart';
import '../../orders/models/restaurant_order.dart';
import '../../orders/services/order_policy.dart';
import '../../orders/widgets/order_detail.dart';
import '../../orders/widgets/operation_button.dart';
import '../../orders/widgets/order_async_view.dart';
import '../../reservations/controllers/reservation_providers.dart';
import '../../reservations/models/reservation.dart';
import '../../roles/models/user_role.dart';
import '../../users/models/app_user.dart';
import '../../removal/controllers/removal_providers.dart';
import '../../removal/widgets/delete_button.dart';
import '../controllers/table_providers.dart';
import '../models/restaurant_table.dart';
import '../widgets/join_tables_dialog.dart';
import '../widgets/table_editor.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/current_l10n.dart';

class TablesScreen extends ConsumerWidget {
  const TablesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    if (session is! Authenticated) {
      return Center(child: Text(context.l10n.tableIniciaSesionParaConsultar));
    }
    final admin = OrderPolicy.admin(session.user);
    final canOpen = OrderPolicy.canOpen(session.user);
    // Las reservaciones solo adornan el mosaico: si no se pueden leer, se omiten.
    final reservations =
        ref.watch(reservationsProvider).whenOrNull(data: (v) => v) ??
        const <Reservation>[];
    // Pedidos del propio usuario: sirven para reconocer el pedido vacío que ya
    // abrió en una mesa libre (se reutiliza en vez de crear otro).
    final mine =
        ref.watch(ordersProvider).whenOrNull(data: (v) => v) ??
        const <RestaurantOrder>[];
    RestaurantOrder? emptyOrderFor(String tableId) => mine
        .where(
          (o) =>
              o.kind.hasTable &&
              o.tableId == tableId &&
              o.status == OrderStatus.abierto &&
              o.itemCount == 0 &&
              o.waiterId == session.user.uid,
        )
        .firstOrNull;
    final now = DateTime.now();
    Reservation? nextFor(String tableId) {
      final today = LimaTime.dateKey(now);
      return reservations
          .where(
            (r) =>
                r.tableId == tableId &&
                r.status.open &&
                LimaTime.dateKey(r.at) == today &&
                r.at.add(Reservation.stay).isAfter(now),
          )
          .firstOrNull;
    }

    return OrderAsyncView(
      value: ref.watch(tablesProvider),
      onRetry: () => ref.invalidate(tablesProvider),
      builder: (tables) {
        final byId = {for (final t in tables) t.id: t};
        return PageBody(
          child: ListView(
            children: [
              HeaderWithActions(
                header: SectionHeader(
                  title: context.l10n.navTables,
                  subtitle: context.l10n.tableVerdeLibreRojoOcupada,
                ),
                actions: [
                  if (canOpen)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.link),
                      label: Text(context.l10n.tableUnirMesas),
                      onPressed: () => showDialog<void>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => JoinTablesDialog(tables: tables),
                      ),
                    ),
                  if (admin)
                    FilledButton.icon(
                      icon: const Icon(Icons.add),
                      label: Text(context.l10n.tableNuevaMesa),
                      onPressed: () => showDialog<void>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => const TableEditor(),
                      ),
                    ),
                ],
              ),
              if (tables.isEmpty)
                StateMessage(
                  icon: Icons.table_restaurant,
                  title: context.l10n.tableAunNoHayMesas,
                ),
              LayoutBuilder(
                builder: (context, c) {
                  final cols = (c.maxWidth / 200).floor().clamp(1, 6);
                  final w = (c.maxWidth - 12 * (cols - 1)) / cols;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final table in tables)
                        SizedBox(
                          width: w,
                          child: _TableTile(
                            table: table,
                            // Las mesas unidas se atienden desde la principal.
                            leader: table.isJoined
                                ? byId[table.joinedTo] ?? table
                                : table,
                            admin: admin,
                            user: session.user,
                            reservation: nextFor(table.id),
                            emptyOrder: emptyOrderFor(
                              table.isJoined ? table.joinedTo! : table.id,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Mesero y estado del pedido que ocupa una mesa, para el mosaico.
String tableOrderSummary(RestaurantOrder? order) {
  if (order == null) return currentL10n.tableOrderOtherWaiter;
  final state = order.kitchen != null
      ? currentL10n.tableEnCocina(order.kitchen!.label)
      : order.status.label;
  return currentL10n.tableOrderSummary(order.waiterName, state);
}

class _TableTile extends ConsumerWidget {
  const _TableTile({
    required this.table,
    required this.leader,
    required this.admin,
    required this.user,
    this.reservation,
    this.emptyOrder,
  });

  final Reservation? reservation;

  /// Pedido vacío abierto por este mismo usuario en la mesa (o su principal).
  final RestaurantOrder? emptyOrder;
  final RestaurantTable table;

  /// Mesa que lleva el pedido: ella misma o, si está unida, la principal.
  final RestaurantTable leader;
  final bool admin;
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canOpen = OrderPolicy.canOpen(user);
    final occupied = leader.occupied;
    final orderId = leader.activeOrderId;
    // Un pedido que el usuario no puede leer (de otro mesero, ya registrado)
    // llega como error: se muestra sin detalle.
    final order = orderId == null
        ? null
        : ref.watch(orderProvider(orderId)).whenOrNull(data: (v) => v);
    final dark = AppColors.palette.brightness == Brightness.dark;
    final (bg, border, fg) = !table.active
        ? (AppColors.neutralBg, AppColors.line, AppColors.neutralFg)
        : occupied
        ? (
            AppColors.dangerBg,
            dark ? AppColors.dangerFg : const Color(0xFFF0A8A8),
            AppColors.dangerFg,
          )
        : (
            dark ? AppColors.successBg : const Color(0xFFE3F6E1),
            dark ? AppColors.successFg : const Color(0xFF9ED89A),
            AppColors.successFg,
          );
    final status = !table.active
        ? context.l10n.menuInactiva
        : occupied
        ? context.l10n.tableOcupada
        : context.l10n.tableLibre;
    final groupLabel = table.isLeader
        ? 'Grupo: ${[table.id, ...table.group].join(' + ')}'
        : table.isJoined
        ? context.l10n.tableUnidaALaMesa(table.joinedTo ?? '')
        : null;
    final isMesero = user.role == UserRole.mesero;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: table.inGroup ? AppColors.infoFg : border,
          width: table.inGroup ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Icon(table.inGroup ? Icons.link : Icons.table_restaurant, color: fg),
          const SizedBox(height: 4),
          Text(
            context.l10n.tableMesa(table.id),
            style: TextStyle(
              color: AppColors.ink,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          Text(
            '${table.capacity} personas',
            style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
          ),
          Text(
            status,
            style: TextStyle(color: fg, fontWeight: FontWeight.w700),
          ),
          if (groupLabel != null)
            Text(
              key: ValueKey('group-${table.id}'),
              groupLabel,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.infoFg,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          if (table.active && occupied)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                key: ValueKey('order-info-${table.id}'),
                tableOrderSummary(order),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.ink, fontSize: 12),
              ),
            ),
          if (table.active && order != null)
            TextButton(
              key: ValueKey('view-order-${table.id}'),
              onPressed: () => showOrderDetail(context, order.id),
              child: Text(context.l10n.reservationVerPedido),
            ),
          // Colaborar: otro mesero se suma al pedido sin quitarle el
          // responsable. Si el pedido ya se registró, se explica.
          if (table.active &&
              occupied &&
              isMesero &&
              order?.waiterId != user.uid)
            OperationButton(
              key: ValueKey('collaborate-${table.id}'),
              label: context.l10n.tableColaborar,
              onPressed: () async {
                // Sin leer el pedido (no es suyo): la colaboración es una
                // escritura que las reglas validan. Quien ya lo lee, solo lo abre.
                if (order != null && order.status != OrderStatus.abierto) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.tableEsePedidoYaFue)),
                  );
                  return;
                }
                final id = orderId!;
                if (order == null || OrderPolicy.canCollaborate(user, order)) {
                  await ref
                      .read(orderServiceProvider)
                      .collaborate(id, user.uid);
                  // La escucha que falló por permisos no se recupera sola.
                  ref.invalidate(orderProvider(id));
                  ref.invalidate(orderItemsProvider(id));
                }
                if (context.mounted) await showOrderDetail(context, id);
              },
            ),
          if (reservation != null && table.active)
            Text(
              context.l10n.tableReservada(
                LimaTime.formatTime(reservation!.at),
                reservation!.customer,
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.infoFg, fontSize: 12),
            ),
          if (admin)
            TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) => TableEditor(table: table),
              ),
              child: Text(context.l10n.tableEditarMesa),
            ),
          DeleteIconButton(
            key: ValueKey('delete-table-${table.id}'),
            name: context.l10n.tableMesa(table.id),
            onRemove: (actor) =>
                ref.read(removalServiceProvider).removeTable(actor, table),
          ),
          // Un pedido vacío ya abierto se muestra en vez de abrir otro.
          if (canOpen && table.active && !occupied && emptyOrder != null)
            TextButton(
              key: ValueKey('view-empty-${table.id}'),
              onPressed: () => showOrderDetail(context, emptyOrder!.id),
              child: Text(context.l10n.reservationVerPedido),
            ),
          if (canOpen && table.active && !occupied && emptyOrder == null)
            OperationButton(
              label: table.isJoined
                  ? context.l10n.tableAbrirPedidoDelGrupo
                  : context.l10n.tableAbrirPedido,
              onPressed: () async {
                final id = await ref
                    .read(orderServiceProvider)
                    .open(leader.id, user.uid);
                if (context.mounted) await showOrderDetail(context, id);
              },
            ),
          // Separar solo con el grupo libre; el pedido y su historial no se tocan.
          if (canOpen && table.inGroup && !leader.occupied)
            OperationButton(
              key: ValueKey('separate-${table.id}'),
              label: context.l10n.tableSepararMesas,
              onPressed: () =>
                  ref.read(tableServiceProvider).separate(leader.id, user.uid),
            ),
        ],
      ),
    );
  }
}
