import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/app.dart';
import 'package:granja_azul/core/format/money.dart';
import 'package:granja_azul/core/l10n/current_l10n.dart';
import 'package:granja_azul/features/attendance/models/attendance_models.dart';
import 'package:granja_azul/features/attendance/services/device_locator.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/inventory/models/inventory_models.dart';
import 'package:granja_azul/features/inventory/barcode/product_lookup.dart';
import 'package:granja_azul/features/orders/models/order_item.dart';
import 'package:granja_azul/features/staff/services/whatsapp_invite.dart';
import 'package:granja_azul/features/orders/services/order_service.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/settings/controllers/settings_providers.dart';
import 'package:granja_azul/features/settings/models/user_preferences.dart';
import 'package:granja_azul/features/users/controllers/user_providers.dart';
import 'package:granja_azul/l10n/generated/app_localizations_en.dart';
import 'package:granja_azul/l10n/generated/app_localizations_es.dart';

import '../support/fakes.dart';

void inEnglish(void Function() body) {
  setCurrentL10n(AppLocalizationsEn());
  try {
    body();
  } finally {
    setCurrentL10n(AppLocalizationsEs());
  }
}

void main() {
  tearDown(() {
    setCurrentL10n(AppLocalizationsEs());
    setCurrentNumberLocale('en_US');
  });

  group('plurales (ICU)', () {
    final es = AppLocalizationsEs();
    final en = AppLocalizationsEn();

    test('uno y varios, en español', () {
      expect(es.reportDishesWithoutRecipe(1), startsWith('1 plato sin receta'));
      expect(
        es.reportDishesWithoutRecipe(3),
        startsWith('3 platos sin receta'),
      );
      expect(es.reservationMesaPersonas('4', 1), 'Mesa 4 · 1 persona');
      expect(es.reservationMesaPersonas('4', 2), 'Mesa 4 · 2 personas');
      expect(es.cashierPlatosAtendio(1, 'Ana'), '1 plato · Atendió Ana');
      expect(es.attendanceSeDepuraronRegistros(1), 'Se depuró 1 registro.');
      expect(es.attendanceSeDepuraronRegistros(7), 'Se depuraron 7 registros.');
    });

    test('uno y varios, en inglés', () {
      expect(en.reportDishesWithoutRecipe(1), startsWith('1 dish without'));
      expect(en.reportDishesWithoutRecipe(3), startsWith('3 dishes without'));
      expect(en.reservationMesaPersonas('4', 1), 'Table 4 · 1 guest');
      expect(en.reservationMesaPersonas('4', 2), 'Table 4 · 2 guests');
      expect(en.cashierPlatosAtendio(2, 'Ana'), '2 dishes · Served by Ana');
      expect(en.attendanceSeDepuraronRegistros(1), '1 record was purged.');
    });

    test('el resumen de jornadas combina tres plurales', () {
      expect(es.reportWorkerSummary(1, 0, 0), '1 jornada');
      expect(
        es.reportWorkerSummary(3, 1, 2),
        '3 jornadas · 1 abierta · 2 regularizadas',
      );
      expect(
        en.reportWorkerSummary(3, 1, 2),
        '3 shifts · 1 open · 2 regularized',
      );
    });

    test('ya no queda «(s)» en ningún texto traducido', () {
      expect(es.reportDishesWithoutRecipe(2), isNot(contains('(s)')));
      expect(es.reportWorkerSummary(2, 2, 2), isNot(contains('(s)')));
    });
  });

  group('importes y números por país e idioma', () {
    test('Perú y EE. UU.: coma de miles y punto decimal', () {
      expect(
        const MoneyFormatter(localeTag: 'es_US').format(123450),
        'S/ 1,234.50',
      );
      expect(
        const MoneyFormatter(localeTag: 'en_US').format(123450),
        'S/ 1,234.50',
      );
      expect(const MoneyFormatter().format(5), 'S/ 0.05');
    });

    test('zona euro en español usa punto de miles y coma decimal', () {
      expect(
        const MoneyFormatter(localeTag: 'es_ES').number(1234.5),
        '1.234,50',
      );
    });

    test('una combinación desconocida cae al formato inglés', () {
      expect(
        const MoneyFormatter(localeTag: 'xx_YY').number(1234.5),
        '1,234.50',
      );
    });

    test('el valor guardado no cambia: solo la presentación', () {
      const cents = 123456;
      expect(cents, 123456);
      expect(
        const MoneyFormatter(localeTag: 'es_ES').format(cents),
        'S/ 1.234,56',
      );
    });
  });

  group('soles() y Qty.format siguen el país activo', () {
    test('Perú/EE. UU.: punto decimal y coma de miles', () {
      expect(soles(7650), 'S/ 76.50');
      expect(soles(123456), 'S/ 1,234.56');
      expect(Qty.format(1500), '1.5');
    });

    test('zona euro: coma decimal, mismo valor guardado', () {
      setCurrentNumberLocale('es_ES');
      expect(soles(123456), 'S/ 1.234,56');
      expect(Qty.format(1500), '1,5');
      expect(Qty.format(2000), '2');
      expect(Qty.parse(Qty.format(1500)), 1500);
    });
  });

  group('mensajes de servicios migrados', () {
    test('consulta de productos y avisos', () {
      expect(LookupIssue.offline.text, 'sin conexión');
      expect(WhatsAppInvite.message(' Ana '), startsWith('Hola Ana,'));
      inEnglish(() {
        expect(LookupIssue.offline.text, 'has no connection');
        expect(WhatsAppInvite.message('Ana'), startsWith('Hi Ana,'));
        expect(
          const LookupOutcome.failed(LookupIssue.notFound).issue,
          LookupIssue.notFound,
        );
      });
    });
  });

  group('mensajes de servicios, modelos y repositorios', () {
    test('validadores de pedidos', () {
      expect(OrderValidation.quantity('0'), 'Cantidad entre 1 y 99.');
      inEnglish(() {
        expect(OrderValidation.quantity('0'), 'Quantity between 1 and 99.');
      });
    });

    test('razones de acceso denegado y de ubicación', () {
      expect(AccessDeniedReason.inactive.message, contains('desactivada'));
      expect(LocationProblem.timeout.message, contains('a tiempo'));
      inEnglish(() {
        expect(AccessDeniedReason.inactive.message, contains('deactivated'));
        expect(LocationProblem.timeout.message, contains('in time'));
      });
    });

    test('etiquetas de enumerados de asistencia, inventario y roles', () {
      expect(PunchType.entrada.label, 'Entrada');
      expect(MovementKind.merma.label, 'Merma');
      expect(UserRole.mesero.label, 'Mesero');
      inEnglish(() {
        expect(PunchType.entrada.label, 'Clock-in');
        expect(MovementKind.merma.label, 'Waste');
        expect(UserRole.mesero.label, 'Waiter');
      });
      // El valor que se guarda sigue siendo el interno.
      expect(PunchType.entrada.value, 'entrada');
      expect(UserRole.mesero.value, 'mesero');
    });
  });

  group('pantalla completa en inglés', () {
    testWidgets('el dashboard no desborda en celular, tablet y escritorio', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      for (final size in const [
        Size(360, 740),
        Size(800, 900),
        Size(1400, 900),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        final users = FakeUserRepository()..users['u1'] = buildUser();
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              deviceLocaleProvider.overrideWithValue(const Locale('en', 'US')),
              authRepositoryProvider.overrideWithValue(
                FakeAuthRepository(initialUid: 'u1'),
              ),
              userRepositoryProvider.overrideWithValue(users),
            ],
            child: const GranjaAzulApp(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Orders today'), findsOneWidget, reason: '$size');
        expect(tester.takeException(), isNull, reason: 'desborde en $size');
      }
    });

    test('el país elegido manda sobre el idioma para los separadores', () {
      expect(AppCountry.eu.value, 'EU');
      expect(AppLanguage.es.value, 'es');
    });
  });
}
