import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/app.dart';
import 'package:granja_azul/core/error/app_failure.dart';
import 'package:granja_azul/core/error/error_mapper.dart';
import 'package:granja_azul/core/l10n/current_l10n.dart';
import 'package:granja_azul/core/time/lima_time.dart';
import 'package:granja_azul/core/validators/validators.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/cashier/models/cash_models.dart';
import 'package:granja_azul/features/inventory/models/inventory_models.dart';
import 'package:granja_azul/features/menu/controllers/menu_providers.dart';
import 'package:granja_azul/features/menu/models/menu_cache_status.dart';
import 'package:granja_azul/features/menu/widgets/menu_async_view.dart';
import 'package:granja_azul/features/orders/models/restaurant_order.dart';
import 'package:granja_azul/features/roles/models/permission.dart';
import 'package:granja_azul/features/settings/controllers/settings_providers.dart';
import 'package:granja_azul/features/users/controllers/user_providers.dart';
import 'package:granja_azul/l10n/generated/app_localizations.dart';
import 'package:granja_azul/l10n/generated/app_localizations_en.dart';
import 'package:granja_azul/l10n/generated/app_localizations_es.dart';

import '../support/fakes.dart';

/// Mensajes que se generan fuera de los widgets (validadores, errores,
/// etiquetas de enumerados, fechas) siguen el idioma activo de la app.
void withLanguage(AppLocalizations l10n, void Function() body) {
  setCurrentL10n(l10n);
  try {
    body();
  } finally {
    setCurrentL10n(AppLocalizationsEs());
  }
}

void main() {
  tearDown(() => setCurrentL10n(AppLocalizationsEs()));

  group('validadores y errores', () {
    test('en español por defecto', () {
      expect(Validators.required(''), 'Este campo es obligatorio.');
      expect(Validators.email('x'), 'Ingresa un correo válido.');
      expect(Validators.password('123'), 'Mínimo 6 caracteres.');
      expect(
        ErrorMapper.map(const AppFailure('ya traducido')).message,
        'ya traducido',
      );
    });

    test('en inglés cuando el idioma activo es inglés', () {
      withLanguage(AppLocalizationsEn(), () {
        expect(Validators.required(''), 'This field is required.');
        expect(Validators.email('x'), 'Enter a valid email.');
        expect(Validators.password('123'), 'At least 6 characters.');
        expect(Validators.dni('123'), 'The national ID must have 8 digits.');
        expect(
          Validators.motivo('corto'),
          'Describe the reason (at least 10 characters).',
        );
      });
    });

    test('los códigos de Firebase se traducen y conservan su código', () {
      final es = ErrorMapper.map(_Coded('wrong-password'));
      expect(es.message, 'Correo o contraseña incorrectos.');
      withLanguage(AppLocalizationsEn(), () {
        final en = ErrorMapper.map(_Coded('wrong-password'));
        expect(en.message, 'Incorrect email or password.');
        expect(en.code, 'wrong-password');
        expect(
          ErrorMapper.map(_Coded('desconocido')).message,
          'An unexpected error occurred. Please try again.',
        );
        expect(
          ErrorMapper.map(Exception('x')).message,
          'An unexpected error occurred. Please try again.',
        );
      });
    });
  });

  group('etiquetas de enumerados', () {
    test('cambian con el idioma, sin cambiar el valor guardado', () {
      expect(OrderStatus.pagado.label, 'Pagado');
      expect(PaymentMethod.efectivo.label, 'Efectivo');
      expect(SupplyUnit.und.label, 'und');
      expect(AppModule.cashier.label, 'Caja');
      withLanguage(AppLocalizationsEn(), () {
        expect(OrderStatus.pagado.label, 'Paid');
        expect(KitchenStatus.preparando.label, 'Preparing');
        expect(PaymentMethod.efectivo.label, 'Cash');
        expect(SupplyUnit.und.label, 'unit');
        expect(AppModule.cashier.label, 'Cashier');
      });
      // Lo que se guarda en Firestore es el nombre interno, no la etiqueta.
      expect(OrderStatus.pagado.name, 'pagado');
    });
  });

  group('fechas y horas de Lima', () {
    final at = DateTime.utc(2026, 11, 29, 19, 30); // 14:30 en Lima

    test('español: 24 h y fecha ISO', () {
      expect(LimaTime.formatTime(at), '14:30');
      expect(LimaTime.formatDateTime(at), '2026-11-29 14:30');
    });

    test('inglés: 12 h y mes abreviado; la clave interna no cambia', () {
      withLanguage(AppLocalizationsEn(), () {
        expect(LimaTime.formatTime(at), contains('2:30'));
        expect(LimaTime.formatTime(at), contains('PM'));
        expect(LimaTime.formatDateTime(at), contains('Nov 29, 2026'));
        expect(LimaTime.dateKey(at), '2026-11-29');
      });
    });
  });

  group('textos con parámetros y plurales', () {
    test('se interpolan en ambos idiomas', () {
      expect(
        AppLocalizationsEs().errUnexpected,
        'Ocurrió un error inesperado. Intenta nuevamente.',
      );
      expect(
        AppLocalizationsEn().menuCacheStaleAt('2026-11-29 14:30'),
        contains('2026-11-29 14:30'),
      );
      expect(
        AppLocalizationsEs().menuCacheShowingAt('hoy'),
        'Mostrando la carta guardada el hoy. Se actualizará al recuperar la conexión.',
      );
    });
  });

  group('aviso de carta guardada', () {
    Future<void> pumpBanner(WidgetTester tester, Locale locale) {
      return tester.pumpWidget(
        ProviderScope(
          overrides: [
            menuCatalogProvider.overrideWith(
              (ref) => Stream.value(const MenuCatalog([], [])),
            ),
            menuCacheStatusProvider.overrideWith(
              (ref) => Stream.value(
                MenuCacheStatus(
                  MenuDataSource.cache,
                  stale: true,
                  syncedAt: DateTime.utc(2026, 11, 29, 19, 30),
                ),
              ),
            ),
          ],
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: MenuAsyncView(builder: (_) => const Text('CARTA')),
            ),
          ),
        ),
      );
    }

    testWidgets('en inglés se muestra en inglés', (tester) async {
      await pumpBanner(tester, const Locale('en'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Saved menu from'), findsOneWidget);
      expect(find.textContaining('Carta guardada'), findsNothing);
    });

    testWidgets('en español se muestra en español', (tester) async {
      await pumpBanner(tester, const Locale('es'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Carta guardada el'), findsOneWidget);
    });
  });

  group('aplicación completa', () {
    Future<void> pumpApp(WidgetTester tester, Locale device) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final users = FakeUserRepository()..users['u1'] = buildUser();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            deviceLocaleProvider.overrideWithValue(device),
            authRepositoryProvider.overrideWithValue(
              FakeAuthRepository(initialUid: 'u1'),
            ),
            userRepositoryProvider.overrideWithValue(users),
          ],
          child: const GranjaAzulApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('dashboard en inglés: tarjetas, tabla y estados vacíos', (
      tester,
    ) async {
      await pumpApp(tester, const Locale('en', 'US'));
      expect(find.text('Orders today'), findsOneWidget);
      expect(find.text('Open orders'), findsOneWidget);
      expect(find.text('Occupied tables'), findsOneWidget);
      expect(find.text('Latest orders'), findsOneWidget);
      expect(find.text('No orders to show yet.'), findsOneWidget);
      expect(find.text('Role permissions'), findsOneWidget);
      expect(find.text('Pedidos hoy'), findsNothing);
      // La raíz de la app fija el idioma para validadores y servicios.
      expect(currentL10n.localeName, 'en');
      expect(Validators.required(''), 'This field is required.');
    });

    testWidgets('dashboard en español: mismos elementos', (tester) async {
      await pumpApp(tester, const Locale('es', 'PE'));
      expect(find.text('Pedidos hoy'), findsOneWidget);
      expect(find.text('Últimos pedidos'), findsOneWidget);
      expect(find.text('Aún no hay pedidos para mostrar.'), findsOneWidget);
      expect(find.text('Orders today'), findsNothing);
    });
  });
}

/// Excepción con `code`, como las de Firebase.
class _Coded implements Exception {
  _Coded(this.code);
  final String code;
}
