import 'package:flutter/material.dart';
import 'package:granja_azul/core/widgets/brand_mark.dart';
import 'package:granja_azul/core/widgets/ui_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:granja_azul/core/format/money.dart';
import 'package:granja_azul/features/business/controllers/business_providers.dart';
import 'package:granja_azul/features/business/screens/about_screen.dart';
import 'package:granja_azul/features/business/widgets/public_footer.dart';
import 'package:granja_azul/features/business/widgets/public_page_shell.dart';
import 'package:granja_azul/features/menu/controllers/menu_providers.dart';
import 'package:granja_azul/features/menu/models/dish.dart';
import 'package:granja_azul/features/menu/models/menu_category.dart';
import 'package:granja_azul/features/menu/screens/public_menu_screen.dart';
import 'package:granja_azul/features/settings/models/exchange_rates.dart';
import 'package:granja_azul/features/settings/models/user_preferences.dart';

import 'business_test.dart' show FakeBusinessRepository, full;
import 'menu_test.dart' show FakeMenuRepository;

void main() {
  late FakeBusinessRepository business;
  late FakeMenuRepository menu;
  setUp(() {
    business = FakeBusinessRepository();
    menu = FakeMenuRepository();
  });
  tearDown(() async {
    await business.profile.close();
    await business.logo.close();
    await menu.close();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    required String location,
    Size size = const Size(1200, 800),
    MoneyFormatter? money,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: '/carta', builder: (_, _) => const PublicMenuScreen()),
        GoRoute(path: '/quienes-somos', builder: (_, _) => const AboutScreen()),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          businessRepositoryProvider.overrideWithValue(business),
          menuRepositoryProvider.overrideWithValue(menu),
          linkOpenerProvider.overrideWithValue((_) async {}),
        ],
        child: MoneyScope(
          formatter: money ?? const MoneyFormatter(localeTag: 'es_PE'),
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );
    menu.categories.add([const MenuCategory(id: 'aves', name: 'Aves')]);
    menu.dishes.add([
      for (var i = 0; i < _dishCount; i++)
        Dish(
          id: 'd$i',
          name: 'Plato $i',
          description: 'Rico',
          categoryId: 'aves',
          price: 15,
          imageUrl: '',
        ),
    ]);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }

  double top(WidgetTester t, Finder f) => t.getTopLeft(f).dy;
  double bottom(WidgetTester t, Finder f) => t.getBottomLeft(f).dy;

  for (final route in ['/carta', '/quienes-somos']) {
    group('estructura $route', () {
      testWidgets('contenido corto: el pie queda al fondo de la pantalla', (
        tester,
      ) async {
        _dishCount = 1;
        await pumpApp(tester, location: route);
        expect(tester.takeException(), isNull);
        final header = find.byType(PublicFooter).evaluate().isEmpty
            ? null
            : find.byKey(const ValueKey('header-menu'));
        expect(header, isNotNull);
        final footer = find.byType(PublicFooter);
        expect(footer, findsOneWidget);
        // Ancho completo y pegado al borde inferior de la ventana (800).
        expect(tester.getSize(footer).width, 1200);
        expect(bottom(tester, footer), closeTo(800, 1));
        expect(tester.getBottomLeft(footer).dx, 0);
        // El encabezado arriba y a todo el ancho.
        final bar = find.byType(PublicHeader);
        expect(tester.getTopLeft(bar), Offset.zero);
        expect(tester.getSize(bar).width, 1200);
        // Sin solaparse: el pie empieza donde no hay contenido.
        expect(top(tester, footer), greaterThan(bottom(tester, bar)));
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets(
        'contenido largo: el pie va después y se llega al hacer scroll',
        (tester) async {
          _dishCount = 40;
          business.profile.add(full);
          await pumpApp(tester, location: route, size: const Size(800, 600));
          final footer = find.byType(PublicFooter);
          if (route == '/carta') {
            expect(top(tester, footer), greaterThan(600)); // fuera de pantalla
          }
          await tester.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -20000),
          );
          await tester.pump();
          expect(bottom(tester, footer), closeTo(600, 1));
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        },
      );

      for (final (name, size) in [
        ('celular', const Size(360, 740)),
        ('tablet', const Size(768, 1024)),
        ('escritorio', const Size(1440, 900)),
      ]) {
        testWidgets('se adapta a $name', (tester) async {
          _dishCount = 3;
          business.profile.add(full);
          await pumpApp(tester, location: route, size: size);
          expect(tester.takeException(), isNull);
          expect(tester.getSize(find.byType(PublicHeader)).width, size.width);
          expect(tester.getSize(find.byType(PublicFooter)).width, size.width);
          await tester.pumpWidget(const SizedBox());
        });
      }
    });
  }

  testWidgets(
    'la carta no tiene banner: solo título simple alineado con los filtros',
    (tester) async {
      _dishCount = 2;
      await pumpApp(tester, location: '/carta');
      expect(find.byType(BrandBackdrop), findsNothing);
      expect(find.byType(Image), findsNothing);
      final title = find.text('Nuestra carta');
      expect(title, findsOneWidget);
      final pill = find.byType(FilterPill).first;
      expect(tester.getTopLeft(title).dx, tester.getTopLeft(pill).dx);
      // No queda pegado al encabezado.
      expect(
        tester.getTopLeft(title).dy -
            tester.getBottomLeft(find.byType(PublicHeader)).dy,
        greaterThanOrEqualTo(24),
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('el encabezado navega entre carta y Quiénes somos', (
    tester,
  ) async {
    _dishCount = 1;
    await pumpApp(tester, location: '/carta');
    await tester.tap(find.byKey(const ValueKey('header-about')));
    await tester.pumpAndSettle();
    expect(find.byType(AboutScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('header-menu')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PublicMenuScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'los precios públicos van solo en soles aunque la app use otra moneda',
    (tester) async {
      _dishCount = 2;
      final rates = ExchangeRates(
        perPen: const {AppCurrency.usd: .28, AppCurrency.eur: .26},
        dates: const {},
        fetchedAt: DateTime(2026, 11, 29),
      );
      await pumpApp(
        tester,
        location: '/carta',
        money: MoneyFormatter(
          currency: AppCurrency.eur,
          rates: rates,
          localeTag: 'es_PE',
        ),
      );
      expect(find.text('S/ 15,00'), findsNWidgets(2));
      expect(find.textContaining('≈'), findsNothing);
      expect(find.textContaining('€'), findsNothing);
      expect(find.textContaining(r'$'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );
}

int _dishCount = 1;
