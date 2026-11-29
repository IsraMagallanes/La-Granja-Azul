import 'package:flutter/material.dart';

import '../../../core/format/money.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../roles/controllers/role_providers.dart';
import '../../roles/models/permission.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../controllers/menu_providers.dart';
import '../models/dish.dart';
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
    return MenuAsyncView(
      builder: (catalog) => PageBody(
        child: ListView(
          children: [
            SectionHeader(title: context.l10n.menuAdministracionDeLaCarta),
            Wrap(
              spacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: () => _edit(context, const MenuEditor.category()),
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
                  title: Text(category.name),
                  subtitle: Text(
                    '${category.active ? context.l10n.menuActiva : context.l10n.menuInactiva} · ${catalog.dishesFor(category.id).length} platos',
                  ),
                  trailing: IconButton(
                    tooltip: context.l10n.menuEditarCategoria,
                    icon: const Icon(Icons.edit),
                    onPressed: () =>
                        _edit(context, MenuEditor.category(category: category)),
                  ),
                ),
              ),
            const SizedBox(height: 24),
            Text(
              context.l10n.menuPlatos,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (catalog.dishes.isEmpty) Text(context.l10n.menuAunNoHayPlatos),
            for (final dish in catalog.dishes)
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
                        onChanged: (v) => _setAvailable(context, ref, dish, v),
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
          ],
        ),
      ),
    );
  }
}
