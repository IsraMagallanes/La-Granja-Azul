import 'package:flutter/material.dart';

import '../../../core/format/money.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/paging/paging.dart';
import '../../../core/widgets/pagination_bar.dart';
import '../../../core/widgets/search_bar_field.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../roles/controllers/role_providers.dart';
import '../../roles/models/permission.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../removal/controllers/removal_providers.dart';
import '../../removal/widgets/delete_button.dart';
import '../controllers/menu_providers.dart';
import '../models/dish.dart';
import '../services/dish_filter.dart';
import '../widgets/dish_image.dart';
import '../widgets/menu_async_view.dart';
import '../widgets/menu_editor.dart';
import '../../../core/l10n/l10n.dart';

class MenuAdminScreen extends ConsumerWidget {
  const MenuAdminScreen({super.key});
  void _edit(BuildContext context, Widget editor) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => editor,
  );

  /// Disponibilidad al instante, sin abrir el editor (se agotó o volvió).
  Future<void> _setAvailable(
    BuildContext context,
    WidgetRef ref,
    Dish dish,
    bool available,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(menuServiceProvider)
          .saveDish(dish.copyWith(available: available));
    } catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(ErrorMapper.map(error).message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    if (session is! Authenticated ||
        !ref
            .watch(permissionServiceProvider)
            .can(session.user.role, Permission.manageMenu)) {
      return Center(
        child: Text(context.l10n.menuNoTienesPermisosParaAdministrar),
      );
    }
    final query = ref.watch(menuAdminQueryProvider);
    final controller = ref.read(menuAdminQueryProvider.notifier);
    return MenuAsyncView(
      builder: (catalog) {
        // Una categoría que ya no existe no debe dejar la lista vacía.
        final categoryId = catalog.categories.any((c) => c.id == query.filter)
            ? query.filter
            : null;
        final slice = PageSlice.of(
          filterDishes(
            catalog.dishes,
            text: query.text,
            categoryId: categoryId,
          ),
          query.page,
        );
        return PageBody(
          child: ListView(
            children: [
              SectionHeader(title: context.l10n.menuAdministracionDeLaCarta),
              Wrap(
                spacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: () =>
                        _edit(context, const MenuEditor.category()),
                    icon: const Icon(Icons.add),
                    label: Text(context.l10n.menuNuevaCategoria),
                  ),
                  FilledButton.icon(
                    onPressed: catalog.categories.any((c) => c.active)
                        ? () => _edit(
                            context,
                            MenuEditor.dish(categories: catalog.categories),
                          )
                        : null,
                    icon: const Icon(Icons.add),
                    label: Text(context.l10n.menuNuevoPlato),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.menuCategorias,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (catalog.categories.isEmpty)
                Text(context.l10n.menuCreaUnaCategoriaAntes),
              for (final category in catalog.categories)
                Card(
                  child: ListTile(
                    key: ValueKey('category-${category.id}'),
                    selected: category.id == categoryId,
                    // Tocar una categoría muestra solo sus platos (paginados);
                    // tocarla otra vez vuelve a todos.
                    onTap: () => controller.filter(
                      category.id == categoryId ? null : category.id,
                    ),
                    title: Text(category.name),
                    subtitle: Text(
                      '${category.active ? context.l10n.menuActiva : context.l10n.menuInactiva} · ${catalog.dishesFor(category.id).length} platos',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: context.l10n.menuEditarCategoria,
                          icon: const Icon(Icons.edit),
                          onPressed: () => _edit(
                            context,
                            MenuEditor.category(category: category),
                          ),
                        ),
                        DeleteIconButton(
                          key: ValueKey('delete-category-${category.id}'),
                          name: category.name,
                          onRemove: (actor) => ref
                              .read(removalServiceProvider)
                              .removeCategory(
                                actor,
                                category,
                                activeDishes: catalog
                                    .dishesFor(category.id)
                                    .length,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                context.l10n.menuPlatos,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 360,
                    child: SearchBarField(
                      key: const ValueKey('dish-search'),
                      initialText: query.text,
                      hint: context.l10n.dishSearchHint,
                      onChanged: controller.search,
                    ),
                  ),
                  SizedBox(
                    width: 260,
                    child: DropdownButtonFormField<String?>(
                      key: const ValueKey('dish-category-filter'),
                      initialValue: categoryId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.l10n.menuFiltroCategoria,
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(context.l10n.menuTodasLasCategorias),
                        ),
                        for (final c in catalog.categories)
                          DropdownMenuItem<String?>(
                            value: c.id,
                            child: Text(c.name),
                          ),
                      ],
                      onChanged: controller.filter,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (catalog.dishes.isEmpty)
                Text(context.l10n.menuAunNoHayPlatos)
              else if (slice.isEmpty)
                Padding(
                  key: const ValueKey('dish-empty'),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    query.text.trim().isEmpty
                        ? context.l10n.menuSinPlatosEnCategoria
                        : context.l10n.dishSearchNoResults(query.text.trim()),
                  ),
                ),
              for (final dish in slice.items)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: SizedBox(
                      width: 56,
                      height: 56,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: DishImage(dishId: dish.id, url: dish.imageUrl),
                      ),
                    ),
                    title: Text(dish.name),
                    subtitle: Text(
                      '${context.moneyValue(dish.price)} · ${dish.available ? context.l10n.menuDisponible : context.l10n.menuNoDisponible}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: dish.available,
                          onChanged: (v) =>
                              _setAvailable(context, ref, dish, v),
                        ),
                        DeleteIconButton(
                          key: ValueKey('delete-dish-${dish.id}'),
                          name: dish.name,
                          onRemove: (actor) => ref
                              .read(removalServiceProvider)
                              .removeDish(actor, dish),
                        ),
                        IconButton(
                          tooltip: context.l10n.menuEditarPlato,
                          icon: const Icon(Icons.edit),
                          onPressed: () => _edit(
                            context,
                            MenuEditor.dish(
                              dish: dish,
                              categories: catalog.categories,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              PaginationBar(slice: slice, onPage: controller.goTo),
            ],
          ),
        );
      },
    );
  }
}
