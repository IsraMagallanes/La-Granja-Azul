import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/app.dart';
import 'package:granja_azul/core/widgets/form_kit.dart';
import 'package:granja_azul/core/widgets/page_scaffold.dart';
import 'package:granja_azul/core/widgets/ui_kit.dart';
import 'package:granja_azul/features/attendance/controllers/attendance_providers.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/orders/controllers/order_providers.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/settings/controllers/settings_providers.dart';
import 'package:granja_azul/features/tables/controllers/table_providers.dart';
import 'package:granja_azul/features/users/controllers/user_providers.dart';

import '../support/fakes.dart';
import '../support/order_fakes.dart';
import '../support/phase3_fakes.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  required Size size,
  required Locale locale,
  double textScale = 1,
  bool signedIn = true,
  UserRole role = UserRole.superadmin,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final users = FakeUserRepository()..users['u1'] = buildUser(role: role);
  final attendance = FakeWorkerAttendanceRepository()
    ..setShift('u1', open: true);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        deviceLocaleProvider.overrideWithValue(locale),
        tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
        orderRepositoryProvider.overrideWithValue(FakeOrderRepository()),
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(initialUid: signedIn ? 'u1' : null),
        ),
        userRepositoryProvider.overrideWithValue(users),
        workerAttendanceRepositoryProvider.overrideWithValue(attendance),
      ],
      child: const GranjaAzulApp(),
    ),
  );
  await tester.pumpAndSettle();
}

const phone = Size(360, 740);
const tablet = Size(800, 1100);
const desktop = Size(1400, 900);
const es = Locale('es', 'PE');
const en = Locale('en', 'US');

void main() {
  group('guías de accesibilidad de Flutter (pantalla de acceso)', () {
    for (final (name, size) in [('celular', phone), ('escritorio', desktop)]) {
      testWidgets('acceso en $name: objetivos táctiles y etiquetas', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpApp(tester, size: size, locale: es, signedIn: false);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }

    testWidgets('acceso: contraste del texto renderizado', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, size: phone, locale: es, signedIn: false);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });

  group('guías de accesibilidad (Dashboard)', () {
    testWidgets('Dashboard: etiquetas de los controles táctiles', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, size: desktop, locale: en);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('Dashboard: contraste del texto en claro', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, size: desktop, locale: es);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });

  group('escalado de texto sin desbordes', () {
    for (final scale in [1.5, 2.0]) {
      for (final (name, size) in [
        ('celular', phone),
        ('tablet', tablet),
        ('escritorio', desktop),
      ]) {
        for (final locale in [es, en]) {
          testWidgets('Dashboard x$scale en $name (${locale.languageCode})', (
            tester,
          ) async {
            await pumpApp(tester, size: size, locale: locale, textScale: scale);
            expect(tester.takeException(), isNull);
          });
        }
      }
    }

    testWidgets('acceso x2 en celular no desborda y se puede desplazar', (
      tester,
    ) async {
      await pumpApp(
        tester,
        size: phone,
        locale: es,
        textScale: 2,
        signedIn: false,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollable), findsWidgets);
    });
  });

  group('semántica de componentes compartidos', () {
    Future<void> pumpKit(WidgetTester tester, Widget child) =>
        tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: Center(child: child)),
          ),
        );

    testWidgets('StatCard se lee como «etiqueta valor»', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(
        tester,
        const StatCard(icon: Icons.receipt, label: 'Pedidos hoy', value: '12'),
      );
      expect(
        tester.getSemantics(find.byType(StatCard)),
        matchesSemantics(label: 'Pedidos hoy\n12'),
      );
      handle.dispose();
    });

    testWidgets('FilterPill expone botón y estado seleccionado', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpKit(
        tester,
        FilterPill(label: 'Todos', selected: true, onTap: () {}),
      );
      final data = tester.getSemantics(find.text('Todos')).getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isSelected, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('el aviso de error es una región en vivo', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(tester, const InfoBanner('Falló', danger: true));
      final data = tester.getSemantics(find.text('Falló')).getSemanticsData();
      expect(data.flagsCollection.isLiveRegion, isTrue);
      handle.dispose();
    });
  });

  group('adaptación de componentes', () {
    testWidgets('HeaderWithActions pasa a columna en celular con texto x2', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HeaderWithActions(
              header: const SectionHeader(
                title: 'Mesas',
                subtitle: 'Verde libre, rojo ocupada',
              ),
              actions: [
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.link),
                  label: const Text('Unir mesas'),
                ),
                FilledButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add),
                  label: const Text('Nueva mesa'),
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(Column), findsWidgets);
    });

    testWidgets('HeaderWithActions usa fila en escritorio', (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HeaderWithActions(
              header: const SectionHeader(title: 'Mesas'),
              actions: [
                FilledButton(onPressed: () {}, child: const Text('Nueva')),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(Wrap), findsNothing);
    });
  });

  group('teclado (Windows y Web)', () {
    testWidgets('Tab pasa del correo a la contraseña', (tester) async {
      await pumpApp(tester, size: desktop, locale: es, signedIn: false);
      await tester.tap(find.byType(TextFormField).at(0));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(TextFormField).at(1),
          matching: find.byWidgetPredicate(
            (w) => w is EditableText && w.focusNode.hasFocus,
          ),
        ),
        findsOneWidget,
        reason: 'el foco no llegó al campo de contraseña',
      );
    });
  });
}
