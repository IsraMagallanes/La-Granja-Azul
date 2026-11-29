import '../../../core/format/money.dart';
import '../../../core/widgets/paged_items.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/time/lima_time.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../orders/widgets/operation_button.dart';
import '../../orders/widgets/order_async_view.dart';
import '../../removal/controllers/removal_providers.dart';
import '../../removal/widgets/delete_button.dart';
import '../controllers/inventory_providers.dart';
import '../models/inventory_models.dart';
import '../widgets/inventory_dialogs.dart';
import '../../../core/l10n/l10n.dart';

/// Proveedores y compras. Solo Admin y Superadmin (ruta `/app/compras`).
class PurchasingScreen extends StatelessWidget {
  const PurchasingScreen({super.key});

  static List<(String, IconData)> _tabsOf(BuildContext context) => [
    (context.l10n.purchasingTabPurchases, Icons.shopping_cart),
    (context.l10n.purchasingTabSuppliers, Icons.local_shipping),
  ];

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: _tabsOf(context).length,
    child: Column(
      children: [
        Material(
          color: AppColors.surface,
          child: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final t in _tabsOf(context))
                Tab(icon: Icon(t.$2), text: t.$1),
            ],
          ),
        ),
        const Expanded(
          child: TabBarView(children: [PurchasesTab(), SuppliersTab()]),
        ),
      ],
    ),
  );
}

class SuppliersTab extends ConsumerWidget {
  const SuppliersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => OrderAsyncView(
    value: ref.watch(suppliersProvider),
    onRetry: () => ref.invalidate(suppliersProvider),
    builder: (list) => PageBody(
      child: ListView(
        children: [
          SectionHeader(
            title: context.l10n.inventoryProveedores,
            subtitle: context.l10n.inventoryNoSeBorranSeDesactivan,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              onPressed: () =>
                  showActionDialog(context, const SupplierDialog()),
              label: Text(context.l10n.inventoryNuevoProveedor),
            ),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            StateMessage(
              icon: Icons.local_shipping,
              title: context.l10n.inventoryAunNoHayProveedores,
            ),
          PagedItems(
            items: list,
            itemBuilder: (context, s) => Card(
              child: ListTile(
                title: Text(
                  s.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  [
                    if (s.ruc.isNotEmpty) 'RUC ${s.ruc}',
                    if (s.phone.isNotEmpty) s.phone,
                    if (s.contact.isNotEmpty) s.contact,
                  ].join(' · '),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!s.active)
                      StatusPill(
                        context.l10n.inventoryInactivo,
                        tone: StatusTone.neutral,
                      ),
                    IconButton(
                      tooltip: context.l10n.inventoryEditar,
                      icon: const Icon(Icons.edit),
                      onPressed: () => showActionDialog(
                        context,
                        SupplierDialog(supplier: s),
                      ),
                    ),
                    DeleteIconButton(
                      key: ValueKey('delete-supplier-${s.id}'),
                      name: s.name,
                      onRemove: (actor) => ref
                          .read(removalServiceProvider)
                          .removeSupplier(actor, s),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class PurchasesTab extends ConsumerWidget {
  const PurchasesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => OrderAsyncView(
    value: ref.watch(purchasesProvider),
    onRetry: () => ref.invalidate(purchasesProvider),
    builder: (list) => PageBody(
      child: ListView(
        children: [
          SectionHeader(
            title: context.l10n.navPurchasing,
            subtitle: context.l10n.inventoryAlRecibirUnaCompraEl,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              icon: const Icon(Icons.add_shopping_cart),
              onPressed: () =>
                  showActionDialog(context, const PurchaseDialog()),
              label: Text(context.l10n.inventoryNuevaCompra),
            ),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            StateMessage(
              icon: Icons.shopping_cart,
              title: context.l10n.inventoryAunNoHayCompras,
            ),
          PagedItems(
            items: list,
            itemBuilder: (context, p) => _PurchaseCard(purchase: p),
          ),
        ],
      ),
    ),
  );
}

class _PurchaseCard extends ConsumerWidget {
  const _PurchaseCard({required this.purchase});
  final Purchase purchase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = purchase;
    final tone = switch (p.status) {
      PurchaseStatus.pendiente => StatusTone.warning,
      PurchaseStatus.recibida => StatusTone.success,
      PurchaseStatus.cancelada => StatusTone.danger,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${p.supplierName} · ${context.money(p.total)}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                StatusPill(p.status.label, tone: tone),
                DeleteIconButton(
                  key: ValueKey('delete-purchase-${p.id}'),
                  name: p.supplierName,
                  onRemove: (actor) =>
                      ref.read(removalServiceProvider).removePurchase(actor, p),
                ),
              ],
            ),
            Text(
              '${p.byName}${p.at == null ? '' : ' · ${LimaTime.formatDateTime(p.at!)}'}',
              style: TextStyle(color: AppColors.inkMuted),
            ),
            for (final l in p.lines)
              Text(
                '• ${Qty.format(l.qty)} ${l.name} × ${context.money(l.unitCost)}',
              ),
            if (p.cancelReason != null)
              Text(context.l10n.inventoryMotivo(p.cancelReason!)),
            if (p.status == PurchaseStatus.pendiente)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  children: [
                    OperationButton(
                      label: context.l10n.inventoryRecibirCompra,
                      onPressed: () => ref
                          .read(inventoryServiceProvider)
                          .receivePurchase(
                            p,
                            actorUid: actorUidOf(ref),
                            isAdmin: actorIsAdminOf(ref),
                          ),
                    ),
                    OutlinedButton(
                      onPressed: () => showActionDialog(
                        context,
                        CancelPurchaseDialog(purchase: p),
                      ),
                      child: Text(context.l10n.commonCancel),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
