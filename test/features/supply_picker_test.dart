import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/features/inventory/models/inventory_models.dart';
import 'package:granja_azul/features/inventory/services/supply_picker_query.dart';
import 'package:granja_azul/features/inventory/widgets/inventory_dialogs.dart';

Supply _s(
  int n, {
  int stock = 5000,
  int min = 1000,
  bool active = true,
  String? name,
}) => Supply(
  id: 'i$n',
  name: name ?? 'Insumo ${n.toString().padLeft(2, '0')}',
  unit: SupplyUnit.kg,
  stock: stock,
  minStock: min,
  active: active,
);

List<Supply> _many(int count) => [for (var i = 1; i <= count; i++) _s(i)];

void main() {
  group('SupplyPickerQuery', () {
    test('páginas de 20 en 20', () {
      final all = _many(45);
      final p0 = SupplyPickerQuery.page(all);
      expect(p0.items.length, 20);
      expect(p0.items.first.id, 'i1');
      expect(p0.items.last.id, 'i20');
      expect(p0.totalPages, 3);
      expect(p0.totalItems, 45);
      expect(p0.hasPrevious, isFalse);
      final p1 = SupplyPickerQuery.page(all, page: 1);
      expect([p1.items.first.id, p1.items.last.id], ['i21', 'i40']);
      final p2 = SupplyPickerQuery.page(all, page: 2);
      expect(p2.items.length, 5);
      expect(p2.hasNext, isFalse);
      expect(SupplyPickerQuery.page(all, page: 9).page, 2); // acotada
    });

    test('busca por nombre, filtra por stock y oculta inactivos', () {
      final all = [
        _s(1, name: 'Pollo'),
        _s(2, name: 'Arroz', stock: 0),
        _s(3, name: 'Papa', stock: 500),
        _s(4, name: 'Pollo viejo', active: false),
      ];
      expect(SupplyPickerQuery.page(all, text: ' pol ').items.length, 1);
      expect(
        SupplyPickerQuery.page(
          all,
          filter: SupplyStockFilter.out,
        ).items.single.name,
        'Arroz',
      );
      expect(
        SupplyPickerQuery.page(
          all,
          filter: SupplyStockFilter.low,
        ).items.single.name,
        'Papa',
      );
      expect(
        SupplyPickerQuery.page(
          all,
          filter: SupplyStockFilter.inStock,
        ).totalItems,
        2,
      );
      final none = SupplyPickerQuery.page(all, text: 'zzz');
      expect(none.items, isEmpty);
      expect(none.totalPages, 1);
    });
  });

  group('selector en la receta', () {
    final supplies = _many(45);

    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1100, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => RecipeDialog(
                      dishId: 'd',
                      dishName: 'Ceviche',
                      priceCents: 2500,
                      supplies: supplies,
                      costs: const {},
                      recipe: const Recipe('d', [
                        RecipeIngredient(
                          supplyId: 'i1',
                          name: 'Insumo 01',
                          qty: 1000,
                        ),
                      ]),
                    ),
                  ),
                  child: const Text('abrir'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
    }

    testWidgets('seleccionar no agrega; confirmar agrega entre páginas', (
      tester,
    ) async {
      await open(tester);
      final before = find.byType(TextFormField).evaluate().length;
      await tester.tap(find.text('Agregar insumo'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Página 1 de 3'), findsOneWidget);
      // El insumo que ya está en la receta aparece marcado y deshabilitado.
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const ValueKey('pick-i1')))
            .onChanged,
        isNull,
      );
      expect(find.textContaining('Ya está en la receta'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pick-i2')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('picker-next')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Página 2 de 3'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pick-i21')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('picker-prev')));
      await tester.pumpAndSettle();
      // La selección se conserva al volver.
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const ValueKey('pick-i2')))
            .value,
        isTrue,
      );
      // Aún no se agregó nada a la receta.
      expect(find.byType(TextFormField).evaluate().length, before);
      await tester.tap(find.byKey(const ValueKey('picker-confirm')));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField).evaluate().length, before + 2);
    });

    testWidgets('cancelar no modifica la receta', (tester) async {
      await open(tester);
      final before = find.byType(TextFormField).evaluate().length;
      await tester.tap(find.text('Agregar insumo'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pick-i3')));
      await tester.pump();
      await tester.tap(find.text('Cancelar').last);
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField).evaluate().length, before);
    });

    testWidgets('buscar vuelve a la primera página', (tester) async {
      await open(tester);
      await tester.tap(find.text('Agregar insumo'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('picker-next')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('picker-search')), '3');
      await tester.pumpAndSettle();
      expect(find.textContaining('Página 1 de 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
