import '../../../core/format/money.dart';
import '../../../core/widgets/paged_items.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/paging/paging.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/pagination_bar.dart';
import '../../../core/widgets/search_bar_field.dart';
import '../../../core/time/lima_time.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../menu/controllers/menu_providers.dart';
import '../../menu/models/dish.dart';
import '../../menu/services/dish_filter.dart';
import '../../orders/widgets/order_async_view.dart';
import '../../removal/controllers/removal_providers.dart';
import '../../removal/widgets/delete_button.dart';
import '../controllers/inventory_providers.dart';
import '../models/inventory_models.dart';
import '../widgets/inventory_dialogs.dart';
import '../../../core/l10n/l10n.dart';

/// Insumos (cocina): existencias, movimientos y recetas. Lo usan Cocina, Admin y
/// Superadmin. Los costos solo los ven Admin y Superadmin: las pantallas que
/// observan `supplyCostsProvider` se construyen únicamente para ellos.
class SuppliesScreen extends StatelessWidget {
  const SuppliesScreen({super.key});

  static List<(String, IconData)> _tabsOf(BuildContext context) => [
    (context.l10n.inventoryTabSupplies, Icons.inventory_2),
    (context.l10n.inventoryTabMovements, Icons.swap_vert),
    (context.l10n.inventoryTabRecipes, Icons.menu_book),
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
          child: TabBarView(
            children: [SuppliesTab(), MovementsTab(), RecipesTab()],
          ),
        ),
      ],
    ),
  );
}

class SuppliesTab extends ConsumerStatefulWidget {
  const SuppliesTab({super.key});
  @override
  ConsumerState<SuppliesTab> createState() => _SuppliesTabState();
}

class _SuppliesTabState extends ConsumerState<SuppliesTab> {
  bool _onlyLow = false;

  @override
  Widget build(BuildContext context) => OrderAsyncView(
    value: ref.watch(suppliesProvider),
    onRetry: () => ref.invalidate(suppliesProvider),
    builder: (all) {
      final low = all.where((s) => s.isLow).length;
      final shown = _onlyLow ? all.where((s) => s.isLow).toList() : all;
      return PageBody(
        child: ListView(
          children: [
            SectionHeader(
              title: context.l10n.navSupplies,
              subtitle: context.l10n.inventoryStockActualElStockSolo,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.add),
                  onPressed: () =>
                      showActionDialog(context, const SupplyDialog()),
                  label: Text(context.l10n.inventoryNuevoInsumo),
                ),
                FilterPill(
                  label: context.l10n.inventoryTodos(all.length),
                  selected: !_onlyLow,
                  onTap: () => setState(() => _onlyLow = false),
                ),
                FilterPill(
                  label: context.l10n.inventoryStockBajo(low),
                  selected: _onlyLow,
                  onTap: () => setState(() => _onlyLow = true),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (shown.isEmpty)
              StateMessage(
                icon: Icons.inventory_2,
                title: context.l10n.inventoryNoHayInsumosParaMostrar,
              ),
            PagedItems(
              items: shown,
              resetKey: _onlyLow,
              itemBuilder: (context, s) => _SupplyCard(supply: s),
            ),
          ],
        ),
      );
    },
  );
}

class _SupplyCard extends ConsumerWidget {
  const _SupplyCard({required this.supply});
  final Supply supply;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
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
                  supply.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              if (!supply.active)
                StatusPill(
                  context.l10n.inventoryInactivo,
                  tone: StatusTone.neutral,
                )
              else if (supply.isOut)
                StatusPill(
                  context.l10n.inventoryAgotado,
                  tone: StatusTone.danger,
                )
              else if (supply.isLow)
                StatusPill(
                  context.l10n.inventoryStockBajo2,
                  tone: StatusTone.warning,
                ),
              IconButton(
                tooltip: context.l10n.inventoryEditar,
                icon: const Icon(Icons.edit),
                onPressed: () =>
                    showActionDialog(context, SupplyDialog(supply: supply)),
              ),
              DeleteIconButton(
                key: ValueKey('delete-supply-${supply.id}'),
                name: supply.name,
                onRemove: (actor) => ref
                    .read(removalServiceProvider)
                    .removeSupply(
                      actor,
                      supply,
                      usedInRecipes:
                          (ref.read(recipesProvider).value ?? const []).any(
                            (r) => r.ingredients.any(
                              (i) => i.supplyId == supply.id,
                            ),
                          ),
                      inPurchases:
                          (ref.read(purchasesProvider).value ?? const []).any(
                            (p) => p.lines.any((l) => l.supplyId == supply.id),
                          ),
                    ),
              ),
            ],
          ),
          Text(
            context.l10n.inventoryMinimo(
              supply.stockLabel,
              Qty.format(supply.minStock),
              supply.unit.label,
            ),
            style: TextStyle(color: AppColors.inkMuted),
          ),
          // El costo solo existe para la administración.
          if (actorIsAdminOf(ref)) _SupplyCostLine(supply: supply),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final k in [
                MovementKind.entrada,
                MovementKind.salida,
                MovementKind.merma,
                MovementKind.ajuste,
              ])
                OutlinedButton(
                  onPressed: supply.active
                      ? () => showActionDialog(
                          context,
                          StockMoveDialog(supply: supply, kind: k),
                        )
                      : null,
                  child: Text(k.label),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Costo del insumo y botón para fijarlo. Solo se construye para Admin y
/// Superadmin: es el único sitio de esta pantalla que lee `costosInsumos`.
class _SupplyCostLine extends ConsumerWidget {
  const _SupplyCostLine({required this.supply});
  final Supply supply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cost = ref.watch(supplyCostsProvider).value?[supply.id] ?? 0;
    return Row(
      children: [
        Expanded(
          child: Text(
            cost == 0
                ? context.l10n.inventoryCostoNoRegistrado
                : context.l10n.inventoryCostPerUnit(
                    context.money(cost),
                    supply.unit.label,
                  ),
            style: TextStyle(color: AppColors.inkMuted),
          ),
        ),
        TextButton(
          onPressed: () => showActionDialog(
            context,
            SupplyCostDialog(supply: supply, cost: cost),
          ),
          child: Text(context.l10n.inventoryCosto),
        ),
      ],
    );
  }
}

class MovementsTab extends ConsumerWidget {
  const MovementsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => OrderAsyncView(
    value: ref.watch(stockMovementsProvider),
    onRetry: () => ref.invalidate(stockMovementsProvider),
    builder: (moves) => PageBody(
      child: ListView(
        children: [
          SectionHeader(
            title: context.l10n.inventoryMovimientos,
            subtitle: context.l10n.inventoryLosUltimos100Son,
          ),
          if (moves.isEmpty)
            StateMessage(
              icon: Icons.swap_vert,
              title: context.l10n.inventoryAunNoHayMovimientos,
            ),
          PagedItems(
            items: moves,
            itemBuilder: (context, m) => Card(
              child: ListTile(
                leading: Icon(
                  m.delta > 0 ? Icons.south_west : Icons.north_east,
                  color: m.delta > 0 ? AppColors.successFg : AppColors.dangerFg,
                ),
                title: Text('${m.kind.label} · ${m.supplyName}'),
                subtitle: Text(
                  '${m.byName}${m.at == null ? '' : ' · ${LimaTime.formatDateTime(m.at!)}'}'
                  '${m.orderId == null ? '' : '\n${context.l10n.inventoryOrderRef(m.orderId!)}'}'
                  '${m.reason.isEmpty ? '' : '\n${m.reason}'}',
                ),
                isThreeLine: m.reason.isNotEmpty || m.orderId != null,
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${m.delta > 0 ? '+' : ''}${Qty.format(m.delta)}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '→ ${Qty.format(m.resulting)}',
                      style: const TextStyle(fontSize: 12),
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

class RecipesTab extends ConsumerWidget {
  const RecipesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(menuCatalogProvider);
    final supplies = ref.watch(suppliesProvider);
    final recipes = ref.watch(recipesProvider);
    return OrderAsyncView(
      value: catalog,
      onRetry: () => ref.invalidate(menuCatalogProvider),
      builder: (menu) => OrderAsyncView(
        value: supplies,
        onRetry: () => ref.invalidate(suppliesProvider),
        builder: (supplyList) {
          final byId = {for (final s in supplyList) s.id: s};
          final recipeById = {
            for (final r in recipes.value ?? const <Recipe>[]) r.dishId: r,
          };
          bool hasRecipe(Dish d) =>
              (recipeById[d.id]?.ingredients ?? const []).isNotEmpty;
          final query = ref.watch(recipesQueryProvider);
          final controller = ref.read(recipesQueryProvider.notifier);
          final slice = PageSlice.of([
            for (final d in filterDishes(menu.dishes, text: query.text))
              if (query.filter == null ||
                  (query.filter == recipeFilterWith) == hasRecipe(d))
                d,
          ], query.page);
          return PageBody(
            child: ListView(
              children: [
                SectionHeader(
                  title: context.l10n.inventoryRecetas,
                  subtitle: context.l10n.inventoryInsumosPorPorcionDe,
                ),
                if (menu.dishes.isEmpty)
                  StateMessage(
                    icon: Icons.menu_book,
                    title: context.l10n.inventoryNoHayPlatosEnLa,
                  )
                else ...[
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 360,
                        child: SearchBarField(
                          key: const ValueKey('recipe-search'),
                          initialText: query.text,
                          hint: context.l10n.dishSearchHint,
                          onChanged: controller.search,
                        ),
                      ),
                      FilterPill(
                        key: const ValueKey('recipe-filter-all'),
                        label: context.l10n.recipesFilterAll,
                        selected: query.filter == null,
                        onTap: () => controller.filter(null),
                      ),
                      FilterPill(
                        key: const ValueKey('recipe-filter-with'),
                        label: context.l10n.recipesFilterWith,
                        selected: query.filter == recipeFilterWith,
                        onTap: () => controller.filter(recipeFilterWith),
                      ),
                      FilterPill(
                        key: const ValueKey('recipe-filter-without'),
                        label: context.l10n.recipesFilterWithout,
                        selected: query.filter == recipeFilterWithout,
                        onTap: () => controller.filter(recipeFilterWithout),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (slice.isEmpty)
                    StateMessage(
                      key: const ValueKey('recipe-empty'),
                      icon: Icons.search_off,
                      title: query.text.trim().isEmpty
                          ? context.l10n.recipesNingunPlato
                          : context.l10n.dishSearchNoResults(query.text.trim()),
                    ),
                ],
                for (final d in slice.items)
                  if (actorIsAdminOf(ref))
                    _AdminRecipeRow(
                      dish: d,
                      recipe: recipeById[d.id],
                      supplies: byId,
                      supplyList: supplyList,
                    )
                  else
                    _RecipeRow(
                      dish: d.name,
                      recipe: recipeById[d.id],
                      supplies: byId,
                    ),
                PaginationBar(slice: slice, onPage: controller.goTo),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Receta para Cocina: ingredientes y cantidades, sin costos.
class _RecipeRow extends StatelessWidget {
  const _RecipeRow({
    required this.dish,
    required this.recipe,
    required this.supplies,
  });
  final String dish;
  final Recipe? recipe;
  final Map<String, Supply> supplies;

  @override
  Widget build(BuildContext context) {
    final r = recipe;
    final has = r != null && r.ingredients.isNotEmpty;
    return Card(
      child: ListTile(
        title: Text(dish, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(
          has
              ? [
                  for (final i in r.ingredients)
                    '${Qty.format(i.qty)} ${supplies[i.supplyId]?.unit.label ?? ''} ${i.name}',
                ].join(' · ')
              : context.l10n.inventorySinReceta,
        ),
      ),
    );
  }
}

/// Receta para la administración: costo por porción, margen y edición. Es el
/// único lugar de esta pantalla que lee los costos de los insumos.
class _AdminRecipeRow extends ConsumerWidget {
  const _AdminRecipeRow({
    required this.dish,
    required this.recipe,
    required this.supplies,
    required this.supplyList,
  });
  final Dish dish;
  final Recipe? recipe;
  final Map<String, Supply> supplies;
  final List<Supply> supplyList;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final costs = ref.watch(supplyCostsProvider).value ?? const <String, int>{};
    final price = (dish.price * 100).round();
    final r = recipe;
    final has = r != null && r.ingredients.isNotEmpty;
    final cost = has ? r.cost(costs) : 0;
    return Card(
      child: ListTile(
        title: Text(
          dish.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          has
              ? context.l10n.inventoryRecipeSummary(
                      r.ingredients.length,
                      context.money(cost),
                      context.money(price),
                      context.money(price - cost),
                    ) +
                    (r.hasMissing(supplies)
                        ? ' · ⚠ ${context.l10n.inventoryMissingSupply}'
                        : '')
              : context.l10n.inventorySinRecetaPrecio(context.money(price)),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () => showActionDialog(
                context,
                RecipeDialog(
                  dishId: dish.id,
                  dishName: dish.name,
                  priceCents: price,
                  supplies: supplyList,
                  costs: costs,
                  recipe: recipe,
                ),
              ),
              child: Text(
                has
                    ? context.l10n.inventoryEditar
                    : context.l10n.enumPermissionActionCreate,
              ),
            ),
            if (has)
              DeleteIconButton(
                key: ValueKey('delete-recipe-${dish.id}'),
                name: dish.name,
                onRemove: (actor) => ref
                    .read(removalServiceProvider)
                    .removeRecipe(actor, dishId: dish.id, dishName: dish.name),
              ),
          ],
        ),
      ),
    );
  }
}
