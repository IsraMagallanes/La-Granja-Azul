import '../../../core/format/money.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/lima_time.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../tables/controllers/table_providers.dart';
import '../controllers/order_providers.dart';
import '../models/order_item.dart';
import '../models/restaurant_order.dart';
import '../../kitchen/services/kitchen_policy.dart';
import '../services/order_policy.dart';
import '../services/order_service.dart' show OrderValidation;
import 'operation_button.dart';
import 'order_async_view.dart';
import 'item_editor.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/l10n/l10n.dart';

Future<void> showOrderDetail(BuildContext context, String id) =>
    showDialog<void>(
      context: context,
      builder: (_) => OrderDetail(orderId: id),
    );

class OrderDetail extends ConsumerWidget {
  const OrderDetail({super.key, required this.orderId});
  final String orderId;
  Future<bool> _confirm(BuildContext context, String text) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AppDialog(
          icon: Icons.help_outline,
          title: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(context.l10n.commonBack),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(context.l10n.orderConfirmar),
            ),
          ],
        ),
      ) ??
      false;

  /// Cancelar un pedido ya entregado y sin cobrar: se pierde la venta y el stock
  /// consumido no se repone solo.
  Future<bool> _confirmDelivered(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AppDialog(
          icon: Icons.warning_amber_rounded,
          title: Text(context.l10n.orderCancelarUnPedidoYaEntregado),
          content: Text(context.l10n.orderEstePedidoYaFue),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(context.l10n.commonBack),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(context.l10n.orderEntiendoContinuar),
            ),
          ],
        ),
      ) ??
      false;
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppDialog(
    icon: Icons.receipt_long_outlined,
    title: Text(context.l10n.orderDetalleDelPedido),
    content: SizedBox(
      width: 700,
      child: OrderAsyncView(
        value: ref.watch(orderProvider(orderId)),
        onRetry: () => ref.invalidate(orderProvider(orderId)),
        builder: (order) {
          if (order == null) return Text(context.l10n.orderElPedidoNoExiste);
          final session = ref.watch(sessionProvider).value;
          final editable =
              session is Authenticated &&
              OrderPolicy.canEdit(session.user, order);
          // Registrar y cancelar: solo el responsable o la administración.
          final manage =
              session is Authenticated &&
              OrderPolicy.canManage(session.user, order);
          // Mesas unidas al grupo de este pedido (si hay lectura de mesas).
          final group = order.kind.hasTable
              ? (ref
                        .watch(tablesProvider)
                        .value
                        ?.where((t) => t.id == order.tableId)
                        .firstOrNull
                        ?.group ??
                    const <String>[])
              : const <String>[];
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${order.placeLabel} · ${order.status.label}'),
                if (group.isNotEmpty)
                  Text(
                    context.l10n.orderJoinedTables(
                      [order.tableId, ...group].join(' + '),
                    ),
                  ),
                SelectableText(context.l10n.orderResponsable(order.waiterName)),
                if (order.collaborators.isNotEmpty)
                  Text(
                    context.l10n.orderCollaborators(
                      order.collaborators.values.join(', '),
                    ),
                  ),
                Text(
                  context.l10n.orderCreatedLima(
                    order.createdAt == null
                        ? context.l10n.orderPendienteDeConfirmar
                        : LimaTime.formatDateTime(order.createdAt!),
                  ),
                ),
                Text(
                  context.l10n.orderUpdatedLima(
                    order.updatedAt == null
                        ? context.l10n.orderPendienteDeConfirmar
                        : LimaTime.formatDateTime(order.updatedAt!),
                  ),
                ),
                if (!order.editable)
                  Text(context.l10n.orderEstePedidoYaNoAdmite),
                if (order.kitchen != null)
                  Text(
                    '${context.l10n.orderKitchenLine(order.kitchen!.label)}'
                    '${order.readyAt != null && order.kitchen == KitchenStatus.listo ? ' ${context.l10n.orderSinceTime(LimaTime.formatTime(order.readyAt!))}' : ''}',
                  ),
                if (order.cancelReason != null)
                  SelectableText(
                    context.l10n.orderCancelReasonLine(order.cancelReason!),
                  ),
                OrderAsyncView(
                  value: ref.watch(orderItemsProvider(orderId)),
                  onRetry: () => ref.invalidate(orderItemsProvider(orderId)),
                  builder: (items) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (items.isEmpty)
                        Text(context.l10n.orderAunNoHayProductos),
                      for (final item in items)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item.quantity} × ${item.name} · ${context.money(item.unitCents)}',
                                ),
                                if (item.notes.isNotEmpty) Text(item.notes),
                                if (item.addedByName != null)
                                  Text(
                                    '${context.l10n.orderAddedBy(item.addedByName!)}'
                                    '${item.addedAt == null ? '' : ' · ${LimaTime.formatTime(item.addedAt!)}'}',
                                  ),
                                Text(
                                  context.l10n.orderSubtotal(
                                    context.money(item.subtotalCents),
                                  ),
                                ),
                                if (session is Authenticated &&
                                    OrderPolicy.canEditItem(
                                      session.user,
                                      order,
                                      item,
                                    ))
                                  Wrap(
                                    children: [
                                      TextButton(
                                        onPressed: () => showDialog<void>(
                                          context: context,
                                          barrierDismissible: false,
                                          builder: (_) => ItemEditor(
                                            orderId: orderId,
                                            item: item,
                                          ),
                                        ),
                                        child: Text(
                                          context.l10n.inventoryEditar,
                                        ),
                                      ),
                                      OperationButton(
                                        label: context.l10n.orderRetirar,
                                        onPressed: () async {
                                          if (await _confirm(
                                            context,
                                            context.l10n.orderRemoveItemQ(
                                              item.name,
                                            ),
                                          )) {
                                            await ref
                                                .read(orderServiceProvider)
                                                .remove(orderId, item.dishId);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                      Text(
                        context.l10n.orderTotal(
                          context.money(orderTotal(items)),
                        ),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
                if (session is Authenticated &&
                    KitchenPolicy.canAdvance(
                      session.user,
                      order,
                      KitchenStatus.entregado,
                    ))
                  OperationButton(
                    label: context.l10n.orderMarcarEntregado,
                    onPressed: () => ref
                        .read(orderServiceProvider)
                        .advanceKitchen(
                          order,
                          KitchenStatus.entregado,
                          session.user.uid,
                        ),
                  ),
                if (!editable &&
                    order.status == OrderStatus.registrado &&
                    session is Authenticated &&
                    OrderPolicy.admin(session.user))
                  Wrap(
                    children: [
                      OperationButton(
                        label: context.l10n.orderCancelarPedido,
                        onPressed: () async {
                          if (order.kitchen == KitchenStatus.entregado &&
                              !await _confirmDelivered(context)) {
                            return;
                          }
                          if (!context.mounted) return;
                          final reason = await showDialog<String>(
                            context: context,
                            builder: (_) => const _CancelReasonDialog(),
                          );
                          if (reason != null) {
                            await ref
                                .read(orderServiceProvider)
                                .cancel(orderId, reason, session.user.uid);
                          }
                        },
                      ),
                    ],
                  ),
                if (editable)
                  Wrap(
                    children: [
                      TextButton(
                        onPressed: () => showDialog<void>(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => ItemEditor(orderId: orderId),
                        ),
                        child: Text(context.l10n.orderAnadirPlato),
                      ),
                      if (manage)
                        OperationButton(
                          label: context.l10n.orderRegistrarPedido,
                          onPressed: order.itemCount == 0
                              ? null
                              : () async {
                                  if (await _confirm(
                                    context,
                                    context.l10n.orderConfirmPlaceOrder,
                                  )) {
                                    await ref
                                        .read(orderServiceProvider)
                                        .status(
                                          orderId,
                                          OrderStatus.registrado,
                                        );
                                  }
                                },
                        ),
                      if (manage)
                        OperationButton(
                          label: context.l10n.orderCancelarPedido,
                          onPressed: () async {
                            final reason = await showDialog<String>(
                              context: context,
                              builder: (_) => const _CancelReasonDialog(),
                            );
                            if (reason != null) {
                              await ref
                                  .read(orderServiceProvider)
                                  .cancel(orderId, reason, session.user.uid);
                            }
                          },
                        ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.attendanceCerrar),
      ),
    ],
  );
}

/// Pide el motivo de la cancelación; devuelve el texto o null si se vuelve.
class _CancelReasonDialog extends StatefulWidget {
  const _CancelReasonDialog();
  @override
  State<_CancelReasonDialog> createState() => _CancelReasonDialogState();
}

class _CancelReasonDialogState extends State<_CancelReasonDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppDialog(
    icon: Icons.warning_amber_rounded,
    tone: AppDialogTone.danger,
    title: Text(context.l10n.orderCancelarElPedidoY),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _reason,
        autofocus: true,
        maxLength: 200,
        decoration: InputDecoration(
          labelText: context.l10n.orderMotivoDeLaCancelacion,
        ),
        validator: OrderValidation.cancelReason,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.commonBack),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, _reason.text.trim());
          }
        },
        child: Text(context.l10n.orderCancelarPedido),
      ),
    ],
  );
}
