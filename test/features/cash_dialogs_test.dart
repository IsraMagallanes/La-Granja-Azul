import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/core/error/app_failure.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/cashier/controllers/cash_providers.dart';
import 'package:granja_azul/features/cashier/models/cash_models.dart';
import 'package:granja_azul/features/cashier/screens/cashier_screen.dart';
import 'package:granja_azul/features/cashier/widgets/cash_dialogs.dart';
import 'package:granja_azul/features/orders/controllers/order_providers.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';

import '../support/fakes.dart';
import '../support/order_fakes.dart';
import 'cashier_test.dart' as base;

/// Caja que registra los movimientos y puede fallar, para comprobar lo que los
/// diálogos envían al repositorio (la lógica de montos ya la cubre
/// `cashier_test.dart`).
class RecordingCash extends base.FakeCashRepository {
  final movements = <(MovementType, int, String)>[];
  Object? failWith;

  @override
  Future<void> addMovement(
    String boxId,
    MovementType type,
    int cents,
    String concept, {
    required String actorUid,
  }) async {
    final error = failWith;
    if (error != null) throw error;
    movements.add((type, cents, concept));
  }
}

void main() {
  late RecordingCash cash;
  late FakeOrderRepository orders;

  setUp(() {
    cash = RecordingCash()..openStream = () => Stream.value(base.box);
    orders = FakeOrderRepository();
  });
  tearDown(() async {
    await orders.orders.close();
    await orders.items.close();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1300, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    orders.orders.add(const []);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderRepositoryProvider.overrideWithValue(orders),
          cashRepositoryProvider.overrideWithValue(cash),
          sessionProvider.overrideWith(
            (ref) => Stream.value(
              Authenticated(buildUser(uid: 'cash', role: UserRole.cajero)),
            ),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: CashierScreen())),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Caja').last);
    await tester.pumpAndSettle();
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  group('movimientos manuales', () {
    testWidgets('exige monto y concepto antes de enviar nada', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Registrar ingreso'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(find.byType(MovementDialog), findsOneWidget);
      expect(find.text('Concepto de 3 a 120 caracteres.'), findsOneWidget);
      expect(cash.movements, isEmpty);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('un ingreso válido se envía en centavos y cierra', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('Registrar ingreso'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), '25.50');
      await tester.enterText(find.byType(TextFormField).at(1), '  Sencillo ');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      await settle(tester);
      expect(cash.movements, [(MovementType.ingreso, 2550, 'Sencillo')]);
      expect(find.byType(MovementDialog), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('un egreso usa su propio tipo', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Registrar egreso'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), '10');
      await tester.enterText(find.byType(TextFormField).at(1), 'Hielo');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      await settle(tester);
      expect(cash.movements.single.$1, MovementType.egreso);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('si el servicio rechaza, el diálogo sigue con el motivo', (
      tester,
    ) async {
      cash.failWith = const AppFailure('Sin conexión.');
      await pump(tester);
      await tester.tap(find.text('Registrar ingreso'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), '5');
      await tester.enterText(find.byType(TextFormField).at(1), 'Propina');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      await settle(tester);
      expect(find.byType(MovementDialog), findsOneWidget);
      expect(find.text('Sin conexión.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('cierre de caja', () {
    Future<void> openClose(WidgetTester tester) async {
      await pump(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Cerrar caja'));
      await tester.pumpAndSettle();
      expect(find.byType(CloseBoxDialog), findsOneWidget);
    }

    Finder closeButton() => find.descendant(
      of: find.byType(CloseBoxDialog),
      matching: find.widgetWithText(FilledButton, 'Cerrar caja'),
    );

    testWidgets('muestra faltante y exige una nota si no cuadra', (
      tester,
    ) async {
      await openClose(tester);
      await tester.enterText(find.byType(TextField).first, '90');
      await tester.pump();
      expect(find.text('Faltan S/ 10.00'), findsOneWidget);
      await tester.tap(closeButton());
      await tester.pumpAndSettle();
      await settle(tester);
      expect(
        find.text(
          'Hay diferencia entre lo contado y lo esperado: explica el motivo.',
        ),
        findsOneWidget,
      );
      expect(cash.closed, isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('con nota cierra y envía lo contado en centavos', (
      tester,
    ) async {
      await openClose(tester);
      await tester.enterText(find.byType(TextField).first, '90');
      await tester.enterText(find.byType(TextField).last, 'Vuelto mal dado');
      await tester.pump();
      await tester.tap(closeButton());
      await tester.pumpAndSettle();
      await settle(tester);
      expect(cash.closed, (9000, 'Vuelto mal dado'));
      expect(find.byType(CloseBoxDialog), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('si cuadra exactamente no pide nota', (tester) async {
      await openClose(tester);
      await tester.enterText(find.byType(TextField).first, '100');
      await tester.pump();
      expect(find.text('Cuadra exactamente.'), findsOneWidget);
      await tester.tap(closeButton());
      await tester.pumpAndSettle();
      await settle(tester);
      expect(cash.closed, (10000, ''));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('sin importe contado no cierra', (tester) async {
      await openClose(tester);
      await tester.tap(closeButton());
      await tester.pumpAndSettle();
      expect(cash.closed, isNull);
      expect(find.byType(CloseBoxDialog), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
