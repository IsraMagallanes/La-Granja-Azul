import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/features/menu/controllers/menu_providers.dart';
import 'package:granja_azul/features/menu/models/menu_cache_status.dart';
import 'package:granja_azul/features/menu/widgets/menu_async_view.dart';

Future<void> pump(WidgetTester tester, MenuCacheStatus status) =>
    tester.pumpWidget(
      ProviderScope(
        overrides: [
          menuCatalogProvider.overrideWith(
            (ref) => Stream.value(const MenuCatalog([], [])),
          ),
          menuCacheStatusProvider.overrideWith((ref) => Stream.value(status)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: MenuAsyncView(builder: (_) => const Text('CARTA')),
          ),
        ),
      ),
    );

void main() {
  testWidgets('con datos de Firestore no se muestra ningún aviso', (
    tester,
  ) async {
    await pump(
      tester,
      MenuCacheStatus(MenuDataSource.live, syncedAt: DateTime(2026, 11, 28)),
    );
    await tester.pump();
    expect(find.text('CARTA'), findsOneWidget);
    expect(find.textContaining('carta guardada'), findsNothing);
  });

  testWidgets('con la copia guardada avisa y sigue mostrando la carta', (
    tester,
  ) async {
    await pump(
      tester,
      MenuCacheStatus(MenuDataSource.cache, syncedAt: DateTime(2026, 11, 28)),
    );
    await tester.pump();
    expect(find.text('CARTA'), findsOneWidget);
    expect(find.textContaining('Mostrando la carta guardada'), findsOneWidget);
  });

  testWidgets('una copia antigua avisa de que puede estar desactualizada', (
    tester,
  ) async {
    await pump(
      tester,
      MenuCacheStatus(
        MenuDataSource.cache,
        syncedAt: DateTime(2026, 11, 20),
        stale: true,
      ),
    );
    await tester.pump();
    expect(find.textContaining('desactualizada'), findsOneWidget);
  });
}
