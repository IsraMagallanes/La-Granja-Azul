import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/core/paging/paging.dart';
import 'package:granja_azul/core/text/text_fold.dart';
import 'package:granja_azul/core/widgets/pagination_bar.dart';
import 'package:granja_azul/core/widgets/paged_items.dart';
import 'package:granja_azul/l10n/generated/app_localizations.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/inventory/controllers/inventory_providers.dart';
import 'package:granja_azul/features/inventory/models/inventory_models.dart';
import 'package:granja_azul/features/inventory/screens/supplies_screen.dart';
import 'package:granja_azul/features/menu/controllers/menu_providers.dart';
import 'package:granja_azul/features/menu/models/dish.dart';
import 'package:granja_azul/features/menu/models/menu_category.dart';
import 'package:granja_azul/features/menu/screens/menu_admin_screen.dart';
import 'package:granja_azul/features/menu/services/dish_filter.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';

import '../support/fakes.dart';
import 'inventory_test.dart' show FakeInventoryRepository;
import 'menu_test.dart' show FakeMenuRepository;

const aves = MenuCategory(id: 'aves', name: 'Aves');
const postres = MenuCategory(id: 'postres', name: 'Postres');

Dish dish(int i, {String? name, String category = 'aves'}) => Dish(
  id: 'd$i',
  name: name ?? 'Plato ${i.toString().padLeft(2, '0')}',
  description: '',
  categoryId: category,
  price: 10,
  imageUrl: '',
);

/// 57 platos: 50 de Aves, 7 de Postres (incluye «BÚFALO»).
List<Dish> catalog57() => [
  for (var i = 1; i <= 50; i++) dish(i),
  dish(51, name: 'BÚFALO crujiente', category: 'postres'),
  for (var i = 52; i <= 57; i++) dish(i, category: 'postres'),
];

void main() {
  pagedItemsTests();
  group('texto y páginas', () {
    test('sin mayúsculas ni tildes: «bufalo» encuentra «BÚFALO»', () {
      expect(foldText('BÚFALO'), 'bufalo');
      expect(foldedContains('Ají de GALLINA', 'aji'), isTrue);
      expect(foldedContains('Piña colada', 'PINA'), isTrue);
      expect(foldedContains('Pollo', 'cerdo'), isFalse);
      expect(foldText('  Café '), 'cafe');
    });

    test('filtro de platos por nombre y categoría', () {
      final all = catalog57();
      expect(filterDishes(all, text: 'bufalo'), hasLength(1));
      expect(filterDishes(all, categoryId: 'postres'), hasLength(7));
      expect(
        filterDishes(all, text: 'plato 0', categoryId: 'aves'),
        hasLength(9),
      );
      expect(filterDishes(all, text: 'zzz'), isEmpty);
      expect(filterDishes(all), hasLength(57));
    });

    test('paginación de 20: rangos, última página y página fuera de rango', () {
      final all = List.generate(57, (i) => i);
      final p1 = PageSlice.of(all, 1);
      expect((p1.from, p1.to, p1.total, p1.pageCount), (1, 20, 57, 3));
      final p2 = PageSlice.of(all, 2);
      expect((p2.from, p2.to), (21, 40));
      final p3 = PageSlice.of(all, 3);
      expect((p3.from, p3.to, p3.items.length), (41, 57, 17));
      expect(p3.hasNext, isFalse);
      expect(PageSlice.of(all, 9).page, 3);
      expect(PageSlice.of(all, 0).page, 1);
      final none = PageSlice.of(<int>[], 4);
      expect((none.page, none.from, none.to, none.isEmpty), (1, 0, 0, true));
    });

    test(
      'buscar o filtrar vuelve a la página 1; cambiar de página no pierde nada',
      () {
        final c = ProviderContainer();
        addTearDown(c.dispose);
        final n = c.read(menuAdminQueryProvider.notifier);
        n.goTo(3);
        expect(c.read(menuAdminQueryProvider).page, 3);
        n.search('pollo');
        expect(c.read(menuAdminQueryProvider).page, 1);
        n.goTo(2);
        n.filter('aves');
        expect(c.read(menuAdminQueryProvider).page, 1);
        expect(c.read(menuAdminQueryProvider).text, 'pollo');
        n.goTo(2);
        expect(c.read(menuAdminQueryProvider).filter, 'aves');
      },
    );
  });

  group('Administración de la carta', () {
    late FakeMenuRepository repo;
    late ProviderContainer container;
    setUp(() {
      repo = FakeMenuRepository();
    });
    tearDown(() async {
      await repo.close();
    });

    Future<void> pumpMenu(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      container = ProviderContainer(
        overrides: [
          menuRepositoryProvider.overrideWithValue(repo),
          sessionProvider.overrideWith(
            (ref) =>
                Stream.value(Authenticated(buildUser(role: UserRole.admin))),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: Scaffold(body: MenuAdminScreen())),
        ),
      );
      await tester.pump();
      await tester.pump();
      repo.categories.add([aves, postres]);
      repo.dishes.add(catalog57());
      await tester.pump();
      await tester.pump();
    }

    String summary(WidgetTester t) =>
        (t.widget(find.byKey(const ValueKey('paging-summary'))) as Text).data!;

    testWidgets('20 por página y controles al pie', (tester) async {
      await pumpMenu(tester);
      expect(find.text('Plato 01'), findsOneWidget);
      expect(find.text('Plato 20'), findsOneWidget);
      expect(find.text('Plato 21'), findsNothing);
      expect(summary(tester), 'Mostrando 1-20 de 57');
      await tester.tap(find.byKey(const ValueKey('paging-next')));
      await tester.pump();
      expect(summary(tester), 'Mostrando 21-40 de 57');
      expect(find.text('Plato 21'), findsOneWidget);
      expect(find.text('Plato 20'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('paging-next')));
      await tester.pump();
      expect(summary(tester), 'Mostrando 41-57 de 57');
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('paging-next')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const ValueKey('paging-prev')));
      await tester.pump();
      expect(summary(tester), 'Mostrando 21-40 de 57');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'búsqueda con retardo de 300 ms, sin tildes y vuelve a la página 1',
      (tester) async {
        await pumpMenu(tester);
        await tester.tap(find.byKey(const ValueKey('paging-next')));
        await tester.pump();
        expect(summary(tester), 'Mostrando 21-40 de 57');
        await tester.enterText(
          find.byKey(const ValueKey('dish-search')),
          'bufalo',
        );
        await tester.pump(const Duration(milliseconds: 250));
        expect(summary(tester), 'Mostrando 21-40 de 57'); // aún no filtra
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('BÚFALO crujiente'), findsOneWidget);
        expect(summary(tester), 'Mostrando 1-1 de 1');
        expect(container.read(menuAdminQueryProvider).page, 1);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('sin resultados: mensaje con lo buscado', (tester) async {
      await pumpMenu(tester);
      await tester.enterText(find.byKey(const ValueKey('dish-search')), 'xyz');
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text("No se encontraron platos para 'xyz'"), findsOneWidget);
      expect(find.byKey(const ValueKey('paging-summary')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('tocar una categoría muestra solo sus platos, paginados', (
      tester,
    ) async {
      await pumpMenu(tester);
      await tester.tap(find.byKey(const ValueKey('category-aves')));
      await tester.pump();
      expect(summary(tester), 'Mostrando 1-20 de 50');
      await tester.tap(find.byKey(const ValueKey('paging-next')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('paging-next')));
      await tester.pump();
      expect(summary(tester), 'Mostrando 41-50 de 50');
      await tester.tap(find.byKey(const ValueKey('category-postres')));
      await tester.pump();
      expect(summary(tester), 'Mostrando 1-7 de 7');
      expect(find.text('BÚFALO crujiente'), findsOneWidget);
      // otra vez la misma: vuelve a todos
      await tester.tap(find.byKey(const ValueKey('category-postres')));
      await tester.pump();
      expect(summary(tester), 'Mostrando 1-20 de 57');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('el desplegable de categoría filtra junto con la búsqueda', (
      tester,
    ) async {
      await pumpMenu(tester);
      await tester.tap(find.byKey(const ValueKey('dish-category-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Postres').last);
      await tester.pumpAndSettle();
      expect(summary(tester), 'Mostrando 1-7 de 7');
      await tester.enterText(
        find.byKey(const ValueKey('dish-search')),
        'plato 5',
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(summary(tester), 'Mostrando 1-6 de 6'); // platos 52 a 57
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'al volver (editar y reabrir la pantalla) se conservan filtro y página',
      (tester) async {
        await pumpMenu(tester);
        await tester.tap(find.byKey(const ValueKey('category-aves')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('paging-next')));
        await tester.pump();
        // Abre el editor de un plato y lo cierra.
        await tester.tap(find.byTooltip('Editar plato').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        expect(summary(tester), 'Mostrando 21-40 de 50');
        // Cambia de pantalla y vuelve.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: MenuAdminScreen())),
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(summary(tester), 'Mostrando 21-40 de 50');
        await tester.pumpWidget(const SizedBox());
      },
    );
  });

  group('Recetas', () {
    late _RecipesRepo inventory;
    setUp(() => inventory = _RecipesRepo());

    Future<void> pumpRecipes(
      WidgetTester tester, {
      UserRole role = UserRole.admin,
    }) async {
      tester.view.physicalSize = const Size(1200, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            inventoryRepositoryProvider.overrideWithValue(inventory),
            menuCatalogProvider.overrideWith(
              (ref) => Stream.value(MenuCatalog(const [aves], catalog57())),
            ),
            sessionProvider.overrideWith(
              (ref) => Stream.value(Authenticated(buildUser(role: role))),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) {
                  ref.watch(sessionProvider);
                  return const RecipesTab();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    String summary(WidgetTester t) =>
        (t.widget(find.byKey(const ValueKey('paging-summary'))) as Text).data!;

    testWidgets('paginación, búsqueda sin tildes y mensaje vacío', (
      tester,
    ) async {
      await pumpRecipes(tester);
      expect(summary(tester), 'Mostrando 1-20 de 57');
      await tester.tap(find.byKey(const ValueKey('paging-next')));
      await tester.pumpAndSettle();
      expect(summary(tester), 'Mostrando 21-40 de 57');
      await tester.enterText(
        find.byKey(const ValueKey('recipe-search')),
        'bufalo',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.text('BÚFALO crujiente'), findsOneWidget);
      expect(summary(tester), 'Mostrando 1-1 de 1');
      await tester.enterText(
        find.byKey(const ValueKey('recipe-search')),
        'nada',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.text("No se encontraron platos para 'nada'"), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('filtro Todas / Con receta / Sin receta', (tester) async {
      await pumpRecipes(tester);
      await tester.tap(find.byKey(const ValueKey('recipe-filter-with')));
      await tester.pumpAndSettle();
      expect(summary(tester), 'Mostrando 1-3 de 3'); // d1, d2, d3 con receta
      await tester.tap(find.byKey(const ValueKey('recipe-filter-without')));
      await tester.pumpAndSettle();
      expect(summary(tester), 'Mostrando 1-20 de 54');
      await tester.tap(find.byKey(const ValueKey('recipe-filter-all')));
      await tester.pumpAndSettle();
      expect(summary(tester), 'Mostrando 1-20 de 57');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Cocina (sin costos) también pagina y busca', (tester) async {
      await pumpRecipes(tester, role: UserRole.cocina);
      expect(summary(tester), 'Mostrando 1-20 de 57');
      expect(find.byKey(const ValueKey('recipe-search')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}

class _RecipesRepo extends FakeInventoryRepository {
  _RecipesRepo() {
    supplies.add([
      Supply(
        id: 'i1',
        name: 'Pollo',
        unit: SupplyUnit.kg,
        stock: 10000,
        minStock: 1000,
        active: true,
      ),
    ]);
  }
  @override
  Stream<List<Recipe>> watchRecipes() => Stream.value([
    for (var i = 1; i <= 3; i++)
      Recipe('d$i', [
        const RecipeIngredient(supplyId: 'i1', name: 'Pollo', qty: 500),
      ]),
  ]);
}

void pagedItemsTests() {
  group('PaginationBar compacta y PagedItems', () {
    Widget host(Widget child, {double width = 800}) => MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    );

    testWidgets('una sola fila: resumen a la izquierda y «2 / 3» con flechas', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          PaginationBar(
            slice: PageSlice.of(List.generate(41, (i) => i), 2),
            onPage: (_) {},
          ),
        ),
      );
      expect(find.text('Mostrando 21-40 de 41'), findsOneWidget);
      expect(find.text('2 / 3'), findsOneWidget);
      final summary = tester.getTopLeft(
        find.byKey(const ValueKey('paging-summary')),
      );
      final next = tester.getTopLeft(find.byKey(const ValueKey('paging-next')));
      expect(next.dy, closeTo(summary.dy, 20));
      expect(
        tester.getSize(find.byKey(const ValueKey('paging-next'))).width,
        40,
      );
    });

    testWidgets(
      'una página oculta los controles; flechas deshabilitadas en los extremos',
      (tester) async {
        await tester.pumpWidget(
          host(
            PaginationBar(slice: PageSlice.of([1, 2, 3], 1), onPage: (_) {}),
          ),
        );
        expect(find.byKey(const ValueKey('paging-next')), findsNothing);
        await tester.pumpWidget(
          host(
            PaginationBar(
              slice: PageSlice.of(List.generate(41, (i) => i), 1),
              onPage: (_) {},
            ),
          ),
        );
        expect(
          tester
              .widget<IconButton>(find.byKey(const ValueKey('paging-prev')))
              .onPressed,
          isNull,
        );
      },
    );

    testWidgets(
      'PagedItems pagina de 20 en 20 y vuelve a la 1 al cambiar resetKey',
      (tester) async {
        Widget app(String key) => host(
          PagedItems<int>(
            items: List.generate(45, (i) => i + 1),
            resetKey: key,
            itemBuilder: (_, i) => Text('Fila $i'),
          ),
        );
        await tester.pumpWidget(app('a'));
        expect(find.text('Fila 20'), findsOneWidget);
        expect(find.text('Fila 21'), findsNothing);
        await tester.tap(find.byKey(const ValueKey('paging-next')));
        await tester.pump();
        expect(find.text('Fila 21'), findsOneWidget);
        await tester.pumpWidget(app('b'));
        expect(find.text('Fila 1'), findsOneWidget);
      },
    );
  });
}
