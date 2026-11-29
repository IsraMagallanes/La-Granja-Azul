import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/cashier/controllers/cash_providers.dart';
import 'package:granja_azul/features/cashier/screens/cashier_screen.dart';
import 'package:granja_azul/features/orders/controllers/order_providers.dart';
import 'package:granja_azul/core/error/app_failure.dart';
import 'package:granja_azul/features/cashier/models/cash_models.dart';
import 'package:granja_azul/core/validators/peru_ids.dart';
import 'package:granja_azul/features/cashier/models/payment_plan.dart';
import 'package:granja_azul/features/cashier/models/receipt_request.dart';
import 'package:granja_azul/features/cashier/models/tip.dart';
import 'package:granja_azul/features/cashier/repositories/cash_repository.dart';
import 'package:granja_azul/features/cashier/services/cash_service.dart';
import 'package:granja_azul/features/orders/models/order_item.dart';
import 'package:granja_azul/features/orders/models/restaurant_order.dart';
import 'package:granja_azul/features/roles/models/permission.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/roles/services/permission_service.dart';

import '../support/fakes.dart';
import '../support/order_fakes.dart';

/// Simula la transacción del cobro: o se aplica todo (pago, pedido pagado,
/// mesa libre) o nada.
class FakeCashRepository implements CashRepository {
  final payments = <String, Map<String, Object?>>{};
  final tableOwner = <String, String?>{'1': 'o1'};
  final orderState = <String, String>{'o1': 'registrado'};
  bool failNext = false;
  int chargeCalls = 0;
  Object? closed;

  @override
  Future<void> charge({
    required String orderId,
    required PaymentPlan plan,
    required String actorUid,
    ReceiptRequest? receipt,
  }) async {
    chargeCalls++;
    if (failNext) {
      failNext = false;
      throw const AppFailure('Sin conexión.');
    }
    if (payments.containsKey(orderId)) {
      throw const AppFailure('Este pedido ya fue cobrado.');
    }
    payments[orderId] = {
      'total': plan.total,
      'metodo': plan.single,
      'desglose': plan.lines,
      'vuelto': plan.change,
      'comprobante': receipt,
      'propina': plan.tip,
      'por': actorUid,
    };
    orderState[orderId] = 'pagado';
    tableOwner['1'] = null;
  }

  @override
  Future<void> closeBox(
    String boxId, {
    required int countedCents,
    required CashSummary summary,
    required String notes,
    required String actorUid,
  }) async => closed = (countedCents, notes);
  @override
  Future<String> openBox(int initialCents, {required String actorUid}) async =>
      'c1';
  @override
  Future<void> addMovement(
    String boxId,
    MovementType type,
    int cents,
    String concept, {
    required String actorUid,
  }) async {}
  Stream<CashBox?> Function() openStream = () => Stream.value(null);
  @override
  Stream<CashBox?> watchOpenBox() => openStream();
  @override
  Stream<List<CashBox>> watchBoxes() => Stream.value(const []);
  @override
  Stream<List<Payment>> watchPayments({String? boxId, DateTime? since}) =>
      Stream.value(const []);
  @override
  Stream<List<CashMovement>> watchMovements(String boxId) =>
      Stream.value(const []);
  @override
  Stream<List<Tip>> watchTips({String? boxId, DateTime? since}) =>
      Stream.value(const []);
}

RestaurantOrder order({
  String id = 'o1',
  String table = '1',
  OrderStatus status = OrderStatus.registrado,
  KitchenStatus? kitchen = KitchenStatus.entregado,
}) => RestaurantOrder(
  id: id,
  tableId: table,
  waiterId: 'w1',
  waiterName: 'Ana',
  status: status,
  revision: 3,
  itemCount: 2,
  kitchen: kitchen,
);

const box = CashBox(
  id: 'c1',
  openedBy: 'cash',
  openedByName: 'Caja',
  initial: 10000,
  closed: false,
);

Payment pay(PaymentMethod m, int total) => Payment(
  orderId: 'p$total',
  tableId: '1',
  boxId: 'c1',
  total: total,
  method: m,
  received: total,
  change: 0,
  byName: 'Caja',
  breakdown: {m: total},
);

void main() {
  late FakeCashRepository cash;
  late FakeOrderRepository orders;
  late CashService service;

  setUp(() {
    cash = FakeCashRepository();
    orders = FakeOrderRepository();
    orders.items.add(const [
      OrderItem(
        dishId: 'a',
        name: 'Pollo',
        price: 25.5,
        quantity: 2,
        notes: '',
      ),
    ]); // 51.00
    service = CashService(cash, orders);
  });
  tearDown(() async {
    await orders.orders.close();
    await orders.items.close();
  });

  group('montos', () {
    test('Money.parse acepta soles con hasta 2 decimales', () {
      expect(Money.parse('12'), 1200);
      expect(Money.parse('12.5'), 1250);
      expect(Money.parse('12,50'), 1250);
      expect(Money.parse(' 0.05 '), 5);
      for (final bad in ['', 'abc', '-1', '1.234', '1..2', '12345678', null]) {
        expect(Money.parse(bad), isNull, reason: '$bad');
      }
      expect(Money.validate('0'), isNotNull);
      expect(Money.validate('0', allowZero: true), isNull);
    });
  });

  group('cobro', () {
    test(
      'en efectivo calcula el vuelto, libera la mesa y cierra el pedido',
      () async {
        final change = await service.charge(
          order: order(),
          box: box,
          planFor: (t) => PaymentPlan(
            total: t,
            lines: {PaymentMethod.efectivo: t},
            cashReceived: 6000,
          ),
          actorUid: 'cash',
        );
        expect(change, 900);
        expect(cash.payments['o1']!['total'], 5100);
        expect(cash.payments['o1']!['por'], 'cash');
        expect(cash.orderState['o1'], 'pagado');
        expect(cash.tableOwner['1'], isNull);
      },
    );

    test('con tarjeta, Yape o Plin cobra el total exacto sin vuelto', () async {
      for (final m in [
        PaymentMethod.tarjeta,
        PaymentMethod.yape,
        PaymentMethod.plin,
      ]) {
        final repo = FakeCashRepository();
        final change = await CashService(repo, orders).charge(
          order: order(),
          box: box,
          planFor: (t) =>
              PaymentPlan(total: t, lines: {m: t}, cashReceived: 99999),
          actorUid: 'cash',
        );
        expect(change, 0);
        expect(repo.payments['o1']!['total'], 5100);
      }
    });

    test('efectivo insuficiente: no cobra ni libera', () async {
      await expectLater(
        service.charge(
          order: order(),
          box: box,
          planFor: (t) => PaymentPlan(
            total: t,
            lines: {PaymentMethod.efectivo: t},
            cashReceived: 5000,
          ),
          actorUid: 'cash',
        ),
        throwsA(isA<AppFailure>()),
      );
      expect(cash.chargeCalls, 0);
      expect(cash.tableOwner['1'], 'o1');
    });

    test(
      'si el cobro falla la mesa sigue ocupada y se puede reintentar',
      () async {
        cash.failNext = true;
        await expectLater(
          service.charge(
            order: order(),
            box: box,
            planFor: (t) => PaymentPlan(
              total: t,
              lines: {PaymentMethod.efectivo: t},
              cashReceived: 6000,
            ),
            actorUid: 'cash',
          ),
          throwsA(isA<AppFailure>()),
        );
        expect(cash.payments, isEmpty);
        expect(cash.orderState['o1'], 'registrado');
        expect(cash.tableOwner['1'], 'o1');
        await service.charge(
          order: order(),
          box: box,
          planFor: (t) => PaymentPlan(
            total: t,
            lines: {PaymentMethod.efectivo: t},
            cashReceived: 6000,
          ),
          actorUid: 'cash',
        );
        expect(cash.tableOwner['1'], isNull);
        expect(cash.payments, hasLength(1));
      },
    );

    test('el mismo pedido no se cobra dos veces', () async {
      await service.charge(
        order: order(),
        box: box,
        planFor: (t) => PaymentPlan(
          total: t,
          lines: {PaymentMethod.efectivo: t},
          cashReceived: 6000,
        ),
        actorUid: 'cash',
      );
      await expectLater(
        service.charge(
          order: order(status: OrderStatus.pagado),
          box: box,
          planFor: (t) => PaymentPlan(
            total: t,
            lines: {PaymentMethod.efectivo: t},
            cashReceived: 6000,
          ),
          actorUid: 'cash',
        ),
        throwsA(isA<AppFailure>()),
      );
      // aunque el cliente tenga el pedido desactualizado, el repositorio lo rechaza
      await expectLater(
        service.charge(
          order: order(),
          box: box,
          planFor: (t) => PaymentPlan(
            total: t,
            lines: {PaymentMethod.efectivo: t},
            cashReceived: 6000,
          ),
          actorUid: 'cash2',
        ),
        throwsA(isA<AppFailure>()),
      );
      expect(cash.payments, hasLength(1));
      expect(cash.payments['o1']!['por'], 'cash');
    });

    test('exige caja abierta y pedido registrado y entregado', () async {
      Future<void> attempt(RestaurantOrder o, CashBox? b) => service.charge(
        order: o,
        box: b,
        planFor: (t) => PaymentPlan(
          total: t,
          lines: {PaymentMethod.efectivo: t},
          cashReceived: 6000,
        ),
        actorUid: 'cash',
      );
      await expectLater(attempt(order(), null), throwsA(isA<AppFailure>()));
      for (final o in [
        order(kitchen: KitchenStatus.listo),
        order(kitchen: KitchenStatus.pendiente),
        order(status: OrderStatus.abierto, kitchen: null),
        order(status: OrderStatus.cancelado, kitchen: null),
      ]) {
        await expectLater(attempt(o, box), throwsA(isA<AppFailure>()));
      }
      expect(cash.chargeCalls, 0);
    });

    test('un pedido sin total no se cobra', () async {
      orders.items.add(const []);
      await expectLater(
        service.charge(
          order: order(),
          box: box,
          planFor: (t) => PaymentPlan(
            total: t,
            lines: {PaymentMethod.tarjeta: t},
            cashReceived: 0,
          ),
          actorUid: 'cash',
        ),
        throwsA(isA<AppFailure>()),
      );
    });
  });

  group('caja', () {
    test('resumen: esperado = fondo + efectivo + ingresos − egresos', () {
      final s = CashSummary.from(
        initial: 10000,
        payments: [
          pay(PaymentMethod.efectivo, 5100),
          pay(PaymentMethod.yape, 3000),
          pay(PaymentMethod.tarjeta, 2000),
        ],
        movements: const [
          CashMovement(
            id: 'm1',
            boxId: 'c1',
            type: MovementType.ingreso,
            amount: 500,
            concept: 'Sencillo',
            byName: 'x',
          ),
          CashMovement(
            id: 'm2',
            boxId: 'c1',
            type: MovementType.egreso,
            amount: 2000,
            concept: 'Hielo',
            byName: 'x',
          ),
        ],
      );
      expect(s.cashSales, 5100);
      expect(s.otherSales, 5000);
      expect(s.totalSales, 10100);
      expect(s.salesCount, 3);
      expect(s.expectedCash, 10000 + 5100 + 500 - 2000);
      expect(s.byMethod[PaymentMethod.yape], 3000);
    });

    test('el fondo inicial y los movimientos se validan', () async {
      await expectLater(
        service.openBox(-1, actorUid: 'cash'),
        throwsA(isA<AppFailure>()),
      );
      await expectLater(
        service.openBox(10000001, actorUid: 'cash'),
        throwsA(isA<AppFailure>()),
      );
      expect(await service.openBox(0, actorUid: 'cash'), 'c1');
      for (final (amount, concept) in [
        (0, 'Hielo'),
        (10000001, 'Hielo'),
        (100, 'ab'),
        (100, '  '),
      ]) {
        await expectLater(
          service.addMovement(
            box,
            MovementType.egreso,
            amount,
            concept,
            actorUid: 'cash',
          ),
          throwsA(isA<AppFailure>()),
        );
      }
      await service.addMovement(
        box,
        MovementType.egreso,
        100,
        'Hielo',
        actorUid: 'cash',
      );
    });

    test('cierre cuadrado no exige nota; con diferencia sí', () async {
      final payments = [pay(PaymentMethod.efectivo, 5100)];
      await expectLater(
        service.closeBox(
          box,
          countedCents: 15000,
          payments: payments,
          movements: const [],
          notes: '',
          actorUid: 'cash',
        ),
        throwsA(isA<AppFailure>()),
      );
      expect(cash.closed, isNull);
      await service.closeBox(
        box,
        countedCents: 15100,
        payments: payments,
        movements: const [],
        notes: '',
        actorUid: 'cash',
      );
      expect(cash.closed, (15100, ''));
      await service.closeBox(
        box,
        countedCents: 15000,
        payments: payments,
        movements: const [],
        notes: 'Faltó sencillo',
        actorUid: 'cash',
      );
      expect(cash.closed, (15000, 'Faltó sencillo'));
    });
  });

  group('pago mixto', () {
    PaymentPlan plan(
      Map<PaymentMethod, int> lines, {
      int total = 5100,
      int? cash,
    }) => PaymentPlan(total: total, lines: lines, cashReceived: cash);

    test('Yape 30 + efectivo 20 de una venta de 50 cuadra sin vuelto', () {
      final p = plan({
        PaymentMethod.yape: 3000,
        PaymentMethod.efectivo: 2000,
      }, total: 5000);
      expect(p.error, isNull);
      expect(p.isMixed, isTrue);
      expect(p.change, 0);
    });

    test('falta, excede, ceros, negativos y vacío se rechazan', () {
      expect(
        plan({PaymentMethod.yape: 3000, PaymentMethod.efectivo: 2000}).error,
        isNotNull,
      ); // falta 1.00
      expect(
        plan({PaymentMethod.yape: 3000, PaymentMethod.efectivo: 2200}).error,
        isNotNull,
      ); // excede
      expect(
        plan({PaymentMethod.yape: 5100, PaymentMethod.efectivo: 0}).error,
        isNotNull,
      );
      expect(plan({}).error, isNotNull);
      expect(
        plan({PaymentMethod.yape: -100, PaymentMethod.efectivo: 5200}).error,
        isNotNull,
      );
    });

    test('el vuelto sale solo del efectivo del reparto', () {
      final p = plan({
        PaymentMethod.yape: 3000,
        PaymentMethod.efectivo: 2100,
      }, cash: 3000);
      expect(p.change, 900);
      expect(p.receivedTotal, 6000);
      expect(
        plan({
          PaymentMethod.yape: 3000,
          PaymentMethod.efectivo: 2100,
        }, cash: 2000).error,
        isNotNull,
      );
      expect(
        plan({
          PaymentMethod.yape: 2500,
          PaymentMethod.tarjeta: 2600,
        }, cash: 9999).change,
        0,
      );
    });

    test('cuatro métodos a la vez son válidos', () {
      expect(
        plan({
          PaymentMethod.efectivo: 1000,
          PaymentMethod.tarjeta: 1100,
          PaymentMethod.yape: 1000,
          PaymentMethod.plin: 2000,
        }).error,
        isNull,
      );
    });

    test(
      'el servicio guarda desglose y comprobante y devuelve el vuelto',
      () async {
        const request = ReceiptRequest(
          type: ReceiptType.boleta,
          document: '12345678',
        );
        final change = await service.charge(
          order: order(),
          box: box,
          planFor: (t) => plan(
            {PaymentMethod.yape: 3000, PaymentMethod.efectivo: 2100},
            total: t,
            cash: 3000,
          ),
          receipt: request,
          actorUid: 'cash',
        );
        expect(change, 900);
        final saved = cash.payments['o1']!;
        expect(saved['metodo'], isNull); // mixto: no hay método único
        expect(saved['desglose'], {
          PaymentMethod.yape: 3000,
          PaymentMethod.efectivo: 2100,
        });
        expect(saved['comprobante'], request);
      },
    );

    test('un reparto incorrecto no llega al repositorio', () async {
      await expectLater(
        service.charge(
          order: order(),
          box: box,
          planFor: (t) => plan({
            PaymentMethod.yape: 3000,
            PaymentMethod.efectivo: 2000,
          }, total: t),
          actorUid: 'cash',
        ),
        throwsA(isA<AppFailure>()),
      );
      await expectLater(
        service.charge(
          order: order(),
          box: box,
          planFor: (t) => plan({PaymentMethod.yape: t}, total: t + 1),
          actorUid: 'cash',
        ),
        throwsA(isA<AppFailure>()),
      );
      expect(cash.chargeCalls, 0);
    });

    test(
      'dos cobros simultáneos del mismo pedido: el segundo se rechaza',
      () async {
        final first = service.charge(
          order: order(),
          box: box,
          planFor: (t) => plan({PaymentMethod.yape: t}, total: t),
          actorUid: 'cash',
        );
        final second = service.charge(
          order: order(),
          box: box,
          planFor: (t) => plan({PaymentMethod.yape: t}, total: t),
          actorUid: 'cash',
        );
        await expectLater(second, throwsA(isA<AppFailure>()));
        await first;
        expect(cash.chargeCalls, 1);
      },
    );

    test('un comprobante inválido se rechaza antes de cobrar', () async {
      for (final bad in const [
        ReceiptRequest(
          type: ReceiptType.factura,
          document: '20123456780',
          businessName: 'X SAC',
          fiscalAddress: 'Av. 123',
        ),
        ReceiptRequest(
          type: ReceiptType.factura,
          document: '20123456786',
          businessName: '',
          fiscalAddress: 'Av. 123',
        ),
        ReceiptRequest(
          type: ReceiptType.factura,
          document: '20123456786',
          businessName: 'X SAC',
          fiscalAddress: '',
        ),
        ReceiptRequest(type: ReceiptType.boleta, document: '123'),
      ]) {
        await expectLater(
          service.charge(
            order: order(),
            box: box,
            planFor: (t) => plan({PaymentMethod.yape: t}, total: t),
            receipt: bad,
            actorUid: 'cash',
          ),
          throwsA(isA<AppFailure>()),
        );
      }
      expect(cash.chargeCalls, 0);
    });

    test('validación de RUC y DNI', () {
      expect(PeruIds.isRuc('20123456786'), isTrue);
      expect(PeruIds.isRuc('10123456781'), isTrue);
      expect(PeruIds.isRuc('20123456785'), isFalse); // dígito verificador
      expect(PeruIds.isRuc('30123456786'), isFalse); // prefijo
      expect(PeruIds.isRuc('2012345678'), isFalse);
      expect(PeruIds.isDni('12345678'), isTrue);
      expect(PeruIds.isDni('1234567'), isFalse);
    });

    test(
      'el resumen reparte el mixto: 30 Yape + 20 efectivo = 50 sin duplicar',
      () {
        final mixed = Payment(
          orderId: 'm',
          tableId: '1',
          boxId: 'c1',
          total: 5000,
          method: null,
          received: 5000,
          change: 0,
          byName: 'Caja',
          breakdown: {PaymentMethod.yape: 3000, PaymentMethod.efectivo: 2000},
        );
        final s = CashSummary.from(
          initial: 10000,
          payments: [mixed, pay(PaymentMethod.tarjeta, 1000)],
          movements: const [],
        );
        expect(s.byMethod[PaymentMethod.yape], 3000);
        expect(s.byMethod[PaymentMethod.efectivo], 2000);
        expect(s.totalSales, 6000);
        expect(s.cashSales, 2000);
        expect(s.expectedCash, 12000);
        expect(s.salesCount, 2);
        expect(s.mixedCount, 1);
        expect(s.countByMethod[PaymentMethod.yape], 1);
      },
    );

    test('los pagos antiguos (sin desglose) se leen con su método único', () {
      final p = Payment.fromMap('o1', {
        'mesaId': '1',
        'cajaId': 'c1',
        'total': 5100,
        'metodo': 'yape',
        'recibido': 5100,
        'vuelto': 0,
      });
      expect(p.breakdown, {PaymentMethod.yape: 5100});
      expect(p.isMixed, isFalse);
      expect(p.receipt, isNull);
      final m = Payment.fromMap('o2', {
        'mesaId': '',
        'cajaId': 'c1',
        'total': 5000,
        'metodo': 'mixto',
        'desglose': {'yape': 3000, 'efectivo': 2000},
        'recibido': 5000,
        'vuelto': 0,
        'comprobante': {
          'tipo': 'factura',
          'estado': 'pendienteEmision',
          'documento': '20123456786',
          'razonSocial': 'X SAC',
          'direccionFiscal': 'Av. 1',
        },
      });
      expect(m.isMixed, isTrue);
      expect(m.receipt!.status, ReceiptStatus.pendienteEmision);
      expect(m.receipt!.isInvoice, isTrue);
    });
  });

  group('pantalla', () {
    Future<void> pump(
      WidgetTester tester, {
      bool open = true,
      Size size = const Size(1300, 900),
      UserRole role = UserRole.cajero,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      if (open) cash.openStream = () => Stream.value(box);
      orders.orders.add([
        order(),
        order(id: 'o2', table: '2', kitchen: KitchenStatus.listo),
      ]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            orderRepositoryProvider.overrideWithValue(orders),
            cashRepositoryProvider.overrideWithValue(cash),
            sessionProvider.overrideWith(
              (ref) => Stream.value(
                Authenticated(buildUser(uid: 'cash', role: role)),
              ),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: CashierScreen())),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('navegación vertical propia en pantallas anchas', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byType(NavigationRail), findsOneWidget);
      for (final l in ['Cobrar', 'Caja', 'Ventas', 'Historial']) {
        expect(find.text(l), findsWidgets);
      }
      await tester.tap(find.text('Historial'));
      await tester.pumpAndSettle();
      expect(find.text('Aún no hay cajas registradas.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('en celular usa barra inferior y no se desborda', (
      tester,
    ) async {
      await pump(tester, size: const Size(390, 800));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      for (final l in ['Caja', 'Ventas', 'Historial']) {
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(l),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: l);
      }
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('lista solo los pedidos entregados para cobrar', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Mesa 1'), findsWidgets);
      expect(find.text('Cobrar'), findsWidgets);
      expect(find.text('Aún no entregados'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('con la caja cerrada no deja cobrar y ofrece abrirla', (
      tester,
    ) async {
      await pump(tester, open: false);
      expect(
        find.text('La caja está cerrada: ábrela para cobrar.'),
        findsOneWidget,
      );
      final charge = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Cobrar'),
      );
      expect(charge.onPressed, isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('cobrar en efectivo muestra el vuelto y confirma', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Cobrar'));
      await tester.pumpAndSettle();
      expect(find.text('Cobrar · Mesa 1'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '60');
      await tester.pump();
      expect(find.text('Vuelto: S/ 9.00'), findsOneWidget);
      await tester.tap(find.text('Confirmar cobro'));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(cash.payments['o1']!['total'], 5100);
      expect(find.textContaining('cobrada y liberada'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('si el cobro falla el diálogo sigue abierto con el motivo', (
      tester,
    ) async {
      await pump(tester);
      cash.failNext = true;
      await tester.tap(find.widgetWithText(FilledButton, 'Cobrar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '60');
      await tester.tap(find.text('Confirmar cobro'));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cobrar · Mesa 1'), findsOneWidget);
      expect(cash.payments, isEmpty);
      expect(cash.tableOwner['1'], 'o1');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('pago mixto: muestra lo que falta y cobra con el desglose', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Cobrar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('method-mixto')));
      await tester.pumpAndSettle();
      final amounts = find.byType(TextField);
      await tester.enterText(amounts.at(0), '21');
      await tester.enterText(amounts.at(1), '20');
      await tester.pump();
      expect(find.text('Falta S/ 10.00'), findsWidgets);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Confirmar cobro'),
            )
            .onPressed,
        isNull,
      );
      await tester.enterText(amounts.at(1), '30');
      await tester.pump();
      expect(find.text('Pago completo'), findsOneWidget);
      await tester.tap(find.text('Confirmar cobro'));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(cash.payments['o1']!['desglose'], {
        PaymentMethod.efectivo: 2100,
        PaymentMethod.yape: 3000,
      });
      expect(cash.payments['o1']!['comprobante'], isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('un importe que excede avisa y no deja cobrar', (tester) async {
      await pump(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Cobrar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('method-mixto')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '40');
      await tester.enterText(find.byType(TextField).at(1), '20');
      await tester.pump();
      expect(find.text('Excede S/ 9.00'), findsWidgets);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Confirmar cobro'),
            )
            .onPressed,
        isNull,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('factura: valida el RUC y registra la solicitud pendiente', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Cobrar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Tarjeta'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('receipt-factura')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('receipt-ruc')));
      await tester.enterText(
        find.byKey(const ValueKey('receipt-ruc')),
        '20123456785',
      );
      await tester.enterText(
        find.byKey(const ValueKey('receipt-business')),
        'Empresa SAC',
      );
      await tester.enterText(
        find.byKey(const ValueKey('receipt-address')),
        'Av. Principal 123',
      );
      await tester.tap(find.text('Confirmar cobro'));
      await tester.pumpAndSettle();
      expect(cash.chargeCalls, 0); // RUC con dígito verificador incorrecto
      await tester.enterText(
        find.byKey(const ValueKey('receipt-ruc')),
        '20123456786',
      );
      await tester.tap(find.text('Confirmar cobro'));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      final request = cash.payments['o1']!['comprobante']! as ReceiptRequest;
      expect(request.type, ReceiptType.factura);
      expect(request.status, ReceiptStatus.pendienteEmision);
      expect(request.document, '20123456786');
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('propina', () {
    const cashLines = {PaymentMethod.efectivo: 5100};

    test('el vuelto se calcula sobre consumo + propina en efectivo', () {
      const tip = TipDraft(amount: 500, method: PaymentMethod.efectivo);
      final plan = PaymentPlan(
        total: 5100,
        lines: cashLines,
        cashReceived: 6000,
        tip: tip,
      );
      expect(plan.cashDue, 5600);
      expect(plan.change, 400);
      expect(plan.totalWithTip, 5600);
      expect(plan.total, 5100); // la propina no es venta
      expect(plan.error, isNull);
      // lo recibido aplicado a la venta sigue cuadrando con el pago
      expect(plan.receivedTotal, 5100 + 400);
    });

    test('efectivo que no alcanza para consumo + propina no se cobra', () {
      final plan = PaymentPlan(
        total: 5100,
        lines: cashLines,
        cashReceived: 5500,
        tip: const TipDraft(amount: 500, method: PaymentMethod.efectivo),
      );
      expect(plan.error, isNotNull);
    });

    test('propina por Yape o Plin no altera el efectivo ni el vuelto', () {
      for (final m in [PaymentMethod.yape, PaymentMethod.plin]) {
        final plan = PaymentPlan(
          total: 5100,
          lines: cashLines,
          cashReceived: 6000,
          tip: TipDraft(amount: 500, method: m),
        );
        expect(plan.cashDue, 5100);
        expect(plan.change, 900);
        expect(plan.totalWithTip, 5600);
      }
    });

    test(
      'venta sin efectivo con propina en efectivo: vuelto solo de la propina',
      () {
        final plan = PaymentPlan(
          total: 5100,
          lines: const {PaymentMethod.tarjeta: 5100},
          cashReceived: 1000,
          tip: const TipDraft(amount: 500, method: PaymentMethod.efectivo),
        );
        expect(plan.error, isNull);
        expect(plan.change, 500);
        expect(plan.saleChange, 0); // el pago de tarjeta no lleva vuelto
        expect(plan.receivedTotal, 5100);
      },
    );

    test('propina inválida o con método no permitido se rechaza', () {
      for (final tip in [
        const TipDraft(amount: 0, method: PaymentMethod.efectivo),
        const TipDraft(amount: -5, method: PaymentMethod.yape),
        const TipDraft(amount: 10000001, method: PaymentMethod.plin),
        const TipDraft(amount: 500, method: PaymentMethod.tarjeta),
      ]) {
        expect(
          PaymentPlan(total: 5100, lines: cashLines, tip: tip).error,
          isNotNull,
          reason: '${tip.amount} ${tip.method}',
        );
      }
      expect(TipValidation.methods, [
        PaymentMethod.efectivo,
        PaymentMethod.yape,
        PaymentMethod.plin,
      ]);
    });

    test(
      'el servicio cobra con propina y la guarda aparte del total',
      () async {
        await service.charge(
          order: order(),
          box: box,
          planFor: (t) => PaymentPlan(
            total: t,
            lines: {PaymentMethod.yape: t},
            tip: const TipDraft(amount: 700, method: PaymentMethod.plin),
          ),
          actorUid: 'cash',
        );
        expect(cash.payments['o1']!['total'], 5100);
        final tip = cash.payments['o1']!['propina']! as TipDraft;
        expect(tip.amount, 700);
        expect(tip.method, PaymentMethod.plin);
      },
    );

    test('el servicio no cobra si la propina es inválida', () async {
      await expectLater(
        service.charge(
          order: order(),
          box: box,
          planFor: (t) => PaymentPlan(
            total: t,
            lines: {PaymentMethod.yape: t},
            tip: const TipDraft(amount: 0, method: PaymentMethod.yape),
          ),
          actorUid: 'cash',
        ),
        throwsA(isA<AppFailure>()),
      );
      expect(cash.chargeCalls, 0);
    });

    Tip tip(PaymentMethod m, int amount) => Tip(
      orderId: 'o$amount',
      tableId: '1',
      boxId: 'c1',
      amount: amount,
      method: m,
      waiterId: 'w1',
      waiterName: 'Ana',
      byName: 'Caja',
    );

    test(
      'el cierre: la propina en efectivo suma al esperado, las demás no',
      () {
        final summary = CashSummary.from(
          initial: 10000,
          payments: [pay(PaymentMethod.efectivo, 5100)],
          movements: const [],
          tips: [
            tip(PaymentMethod.efectivo, 500),
            tip(PaymentMethod.efectivo, 200),
            tip(PaymentMethod.yape, 300),
            tip(PaymentMethod.plin, 100),
          ],
        );
        expect(summary.cashSales, 5100);
        expect(summary.cashTips, 700);
        expect(summary.otherTips, 400);
        expect(summary.tipsTotal, 1100);
        expect(summary.tipsCount, 4);
        expect(summary.tipsByMethod[PaymentMethod.yape], 300);
        expect(summary.expectedCash, 10000 + 5100 + 700);
        // las propinas no son venta
        expect(summary.totalSales, 5100);
        expect(summary.salesCount, 1);
        expect(summary.otherSales, 0);
      },
    );

    test('sin propinas el esperado es el de siempre', () {
      final summary = CashSummary.from(
        initial: 10000,
        payments: [pay(PaymentMethod.efectivo, 5100)],
        movements: const [],
      );
      expect(summary.expectedCash, 15100);
      expect(summary.tipsTotal, 0);
    });

    test('Tip.fromMap lee mesero y cajero; las eliminadas se reconocen', () {
      final t = Tip.fromMap('o1', {
        'mesaId': '3',
        'cajaId': 'c1',
        'monto': 500,
        'metodo': 'plin',
        'meseroId': 'w1',
        'meseroNombre': 'Ana',
        'cobradoPorNombre': 'Caja',
      });
      expect(t.method, PaymentMethod.plin);
      expect(t.waiterName, 'Ana');
      expect(t.byName, 'Caja');
      expect(Tip.isDeleted({'eliminado': true}), isTrue);
      expect(Tip.isDeleted({'monto': 1}), isFalse);
    });

    Future<void> openCharge(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1300, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      cash.openStream = () => Stream.value(box);
      orders.orders.add([order()]);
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
      await tester.tap(find.widgetWithText(FilledButton, 'Cobrar'));
      await tester.pumpAndSettle();
    }

    Future<void> confirm(WidgetTester tester) async {
      await tester.tap(find.text('Confirmar cobro'));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('apagada por defecto; al activarla pide monto y método', (
      tester,
    ) async {
      await openCharge(tester);
      final switchTile = tester.widget<SwitchListTile>(
        find.byKey(const ValueKey('tip-switch')),
      );
      expect(switchTile.value, isFalse);
      expect(find.byKey(const ValueKey('tip-amount')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('tip-switch')));
      await tester.pumpAndSettle();
      expect(find.text('Monto de propina (S/)'), findsOneWidget);
      for (final m in ['efectivo', 'yape', 'plin']) {
        expect(find.byKey(ValueKey('tip-method-$m')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('tip-method-tarjeta')), findsNothing);
      expect(find.byKey(const ValueKey('tip-method-mixto')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('resumen y vuelto sobre consumo + propina en efectivo', (
      tester,
    ) async {
      await openCharge(tester);
      await tester.tap(find.byKey(const ValueKey('tip-switch')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('tip-amount')), '5');
      await tester.enterText(find.byType(TextField).first, '60');
      await tester.pump();
      expect(find.text('Total consumo'), findsOneWidget);
      expect(find.text('Propina'), findsOneWidget);
      expect(find.text('Total a recibir'), findsOneWidget);
      expect(find.text('S/ 56.00'), findsOneWidget);
      expect(find.text('Vuelto: S/ 4.00'), findsOneWidget);
      await confirm(tester);
      expect(cash.payments['o1']!['total'], 5100);
      final tip = cash.payments['o1']!['propina']! as TipDraft;
      expect(tip.amount, 500);
      expect(tip.method, PaymentMethod.efectivo);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('monto en cero o con más de 2 decimales bloquea el cobro', (
      tester,
    ) async {
      await openCharge(tester);
      await tester.tap(find.byKey(const ValueKey('tip-switch')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '60');
      FilledButton button() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Confirmar cobro'),
      );
      for (final bad in ['', '0', '5.123', 'abc']) {
        await tester.enterText(find.byKey(const ValueKey('tip-amount')), bad);
        await tester.pump();
        expect(button().onPressed, isNull, reason: bad);
      }
      await tester.enterText(find.byKey(const ValueKey('tip-amount')), '2.50');
      await tester.pump();
      expect(button().onPressed, isNotNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('propina por Yape con venta en tarjeta: no pide efectivo', (
      tester,
    ) async {
      await openCharge(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Tarjeta'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tip-switch')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tip-method-yape')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('tip-amount')), '3');
      await tester.pump();
      expect(find.byKey(const ValueKey('tip-cash-received')), findsNothing);
      await confirm(tester);
      final tip = cash.payments['o1']!['propina']! as TipDraft;
      expect((tip.amount, tip.method), (300, PaymentMethod.yape));
      expect(cash.payments['o1']!['desglose'], {PaymentMethod.tarjeta: 5100});
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('sin activar la propina el cobro no la incluye', (
      tester,
    ) async {
      await openCharge(tester);
      await tester.enterText(find.byType(TextField).first, '60');
      await tester.pump();
      await confirm(tester);
      expect(cash.payments['o1']!['propina'], isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('permisos', () {
    const permissions = PermissionService();
    test('Caja, Admin y Superadmin cobran; mesero, cocina y almacén no', () {
      for (final role in UserRole.values) {
        final allowed = [
          UserRole.cajero,
          UserRole.admin,
          UserRole.superadmin,
        ].contains(role);
        for (final action in [
          PermissionAction.read,
          PermissionAction.create,
          PermissionAction.update,
        ]) {
          expect(
            permissions.canDo(role, AppModule.cashier, action),
            allowed,
            reason: '${role.name}.${action.name}',
          );
        }
      }
    });
  });
}
