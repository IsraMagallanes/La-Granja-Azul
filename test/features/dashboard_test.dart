import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/core/format/money.dart';
import 'package:granja_azul/core/time/lima_time.dart';
import 'package:granja_azul/features/admin/models/dashboard_data.dart';
import 'package:granja_azul/features/admin/screens/dashboard_screen.dart';
import 'package:granja_azul/features/admin/widgets/dashboard_charts.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/cashier/models/cash_models.dart';
import 'package:granja_azul/features/orders/controllers/order_providers.dart';
import 'package:granja_azul/features/orders/models/order_item.dart';
import 'package:granja_azul/features/orders/models/restaurant_order.dart';
import 'package:granja_azul/features/reports/controllers/report_providers.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/tables/controllers/table_providers.dart';
import 'package:granja_azul/features/tables/models/restaurant_table.dart';

import '../support/fakes.dart';
import '../support/order_fakes.dart';
import 'reports_test.dart' show FakeReportsRepository;

// «Ahora»: 12:30 en Lima del día 2026-11-29 (17:30 UTC).
final now = DateTime.utc(2026, 11, 29, 17, 30);
DateTime limaAt(int dayOffset, int hour) =>
    LimaTime.startOfDay(now).add(Duration(days: dayOffset, hours: hour));

Payment pay(String id, int total, DateTime at, {bool mixed = false}) => Payment(
  orderId: id,
  tableId: '1',
  boxId: 'c1',
  total: total,
  method: mixed ? null : PaymentMethod.efectivo,
  received: total,
  change: 0,
  byName: 'Caja',
  breakdown: mixed
      ? {
          PaymentMethod.yape: total ~/ 2,
          PaymentMethod.efectivo: total - total ~/ 2,
        }
      : {PaymentMethod.efectivo: total},
  at: at,
);

OrderItem item(String id, String name, int qty) =>
    OrderItem(dishId: id, name: name, price: 10, quantity: qty, notes: '');

RestaurantOrder order(
  String id,
  OrderStatus status,
  DateTime at, {
  String table = '1',
}) => RestaurantOrder(
  id: id,
  tableId: table,
  waiterId: 'w',
  waiterName: 'Ana',
  status: status,
  revision: 1,
  itemCount: 2,
  createdAt: at,
);

void main() {
  group('agregaciones', () {
    test('variación: sin base de comparación no se inventa un porcentaje', () {
      expect(percentChange(112, 100), 12);
      expect(percentChange(50, 100), -50);
      expect(percentChange(5, 0), isNull);
      expect(percentChange(0, 0), isNull);
    });

    test('ventas: 7 días con ceros, pago mixto cuenta una sola vez, fuera de rango ignorado', () {
      final s = SalesSnapshot.build(
        [
          pay('a', 5000, limaAt(0, 10), mixed: true),
          pay('b', 2000, limaAt(0, 15)),
          pay('c', 4000, limaAt(-1, 12)),
          pay('d', 9999, limaAt(-9, 12)), // fuera de los 7 días
          pay('e', 7777, limaAt(1, 12)), // mañana
        ],
        const [],
        now: now,
        analyzedOrders: 3,
        truncated: false,
      );
      expect(s.days, hasLength(7));
      expect(s.days.last.dateKey, LimaTime.dateKey(now));
      expect(s.today.total, 7000);
      expect(s.today.count, 2);
      expect(s.yesterday.total, 4000);
      expect(s.weekTotal, 11000);
      expect(s.days.where((d) => d.total == 0), hasLength(5));
      expect(s.todayChange, 75);
      expect(s.hasSales, isTrue);
    });

    test('sin ventas: vacío y sin variación', () {
      final s = SalesSnapshot.build(
        const [],
        const [],
        now: now,
        analyzedOrders: 0,
        truncated: false,
      );
      expect(s.hasSales, isFalse);
      expect(s.todayChange, isNull);
      expect(s.top, isEmpty);
    });

    test(
      'top 5: suma por plato, ordena por unidades y desempata por nombre',
      () {
        final s = SalesSnapshot.build(
          const [],
          [
            item('a', 'Arroz', 2),
            item('a', 'Arroz', 3),
            item('b', 'Brasa', 5),
            item('c', 'Ceviche', 9),
            item('d', 'Dulce', 1),
            item('e', 'Entrada', 4),
            item('f', 'Flan', 2),
          ],
          now: now,
          analyzedOrders: 3,
          truncated: false,
        );
        expect(s.top.map((p) => p.name), [
          'Ceviche',
          'Arroz',
          'Brasa',
          'Entrada',
          'Flan',
        ]);
        expect(s.top.first.quantity, 9);
        expect(s.top[1].quantity, 5);
      },
    );

    test('rango: de hace 6 días a mañana 00:00 de Lima', () {
      final r = SalesSnapshot.range(now);
      expect(
        r.to.difference(r.from),
        const Duration(days: 8) - const Duration(days: 1),
      );
      expect(LimaTime.dateKey(r.from), '2026-11-23');
      expect(LimaTime.dateKey(r.to), '2026-11-30');
    });

    test('pedidos: hoy, ayer, abiertos, por hora y por estado (7 días)', () {
      final stats = OrderStats.build([
        order('1', OrderStatus.abierto, limaAt(0, 9)),
        order('2', OrderStatus.pagado, limaAt(0, 9)),
        order('3', OrderStatus.cancelado, limaAt(0, 12)),
        order('4', OrderStatus.pagado, limaAt(-1, 13)),
        order('5', OrderStatus.registrado, limaAt(-3, 13)),
        order('6', OrderStatus.pagado, limaAt(-20, 13)), // fuera de 7 días
      ], now);
      expect(stats.today, 3);
      expect(stats.yesterday, 1);
      expect(stats.change, 200);
      expect(stats.open, 1);
      expect(stats.byHour[9], 2);
      expect(stats.byHour[12], 1);
      expect(stats.byHour.fold<int>(0, (a, b) => a + b), 3);
      expect(stats.byStatus[OrderStatus.pagado], 2);
      expect(stats.byStatus[OrderStatus.cancelado], 1);
      expect(stats.byStatus[OrderStatus.registrado], 1);
      expect(stats.hasToday, isTrue);
    });
  });

  group('pantalla', () {
    late FakeReportsRepository reports;
    late FakeOrderRepository orders;
    late FakeTableRepository tables;

    setUp(() {
      reports = FakeReportsRepository();
      orders = FakeOrderRepository();
      tables = FakeTableRepository();
    });
    tearDown(() async {
      await orders.orders.close();
      await orders.items.close();
      await tables.tables.close();
    });

    Future<void> pumpDash(
      WidgetTester tester, {
      Size size = const Size(1280, 3000),
      MoneyFormatter? money,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reportsRepositoryProvider.overrideWithValue(reports),
            orderRepositoryProvider.overrideWithValue(orders),
            tableRepositoryProvider.overrideWithValue(tables),
            sessionProvider.overrideWith(
              (ref) =>
                  Stream.value(Authenticated(buildUser(role: UserRole.admin))),
            ),
          ],
          child: MoneyScope(
            formatter: money ?? const MoneyFormatter(localeTag: 'es_PE'),
            child: const MaterialApp(home: Scaffold(body: DashboardScreen())),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets(
      'sin datos: estados vacíos con mensaje y sin datos inventados',
      (tester) async {
        await pumpDash(tester);
        expect(
          find.text('Aún no hay ventas registradas esta semana'),
          findsOneWidget,
        );
        expect(find.text('Aún no hay pedidos hoy'), findsOneWidget);
        expect(
          find.text('Aún no hay pedidos en los últimos 7 días'),
          findsOneWidget,
        );
        expect(
          find.text('Aún no hay productos vendidos esta semana'),
          findsOneWidget,
        );
        expect(find.byType(LineChart), findsNothing);
        expect(find.text('Ventas de hoy'), findsOneWidget);
        expect(find.text('Pedidos hoy'), findsOneWidget);
        expect(find.text('Pedidos abiertos'), findsOneWidget);
        expect(find.text('Mesas ocupadas'), findsOneWidget);
        expect(find.textContaining('vs ayer'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('con datos: KPIs con variación y los cuatro gráficos', (
      tester,
    ) async {
      final today = DateTime.now();
      DateTime t(int days, int hour) =>
          LimaTime.startOfDay(today).add(Duration(days: days, hours: hour));
      reports.paymentList = [
        pay('p1', 5000, t(0, 0).add(const Duration(minutes: 1))),
        pay('p2', 2500, t(-1, 12), mixed: true),
      ];
      reports.itemList = [item('a', 'Pollo', 4), item('b', 'Chicha', 2)];
      orders.orders.add([
        order(
          '1',
          OrderStatus.abierto,
          t(0, 0).add(const Duration(minutes: 5)),
        ),
        order('2', OrderStatus.pagado, t(0, 0).add(const Duration(minutes: 9))),
        order('3', OrderStatus.cancelado, t(-1, 12)),
      ]);
      tables.tables.add([
        const RestaurantTable(
          id: '1',
          capacity: 4,
          active: true,
          activeOrderId: 'x',
        ),
        const RestaurantTable(id: '2', capacity: 4, active: true),
      ]);
      await pumpDash(tester);
      expect(find.byType(LineChart), findsOneWidget);
      expect(find.byType(BarChart), findsWidgets);
      expect(find.byType(PieChart), findsOneWidget);
      expect(find.text('S/ 50,00'), findsWidgets); // KPI (y eje)
      expect(find.text('+100% vs ayer'), findsNWidgets(2)); // ventas y pedidos
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('Pollo'), findsOneWidget);
      expect(find.text('4 uds.'), findsOneWidget);
      expect(find.byKey(const ValueKey('legend-cancelado')), findsOneWidget);
      expect(find.byKey(const ValueKey('legend-abierto')), findsOneWidget);
      expect(
        find.text('Aún no hay ventas registradas esta semana'),
        findsNothing,
      );
      expect(
        find.textContaining('Total de la semana: S/ 75,00'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('los pedidos cancelados no suman ventas (solo los pagos)', (
      tester,
    ) async {
      orders.orders.add([order('c', OrderStatus.cancelado, DateTime.now())]);
      await pumpDash(tester);
      expect(find.text('S/ 0,00'), findsOneWidget);
      expect(
        find.text('Aún no hay ventas registradas esta semana'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('el botón de actualizar vuelve a leer ventas y productos', (
      tester,
    ) async {
      await pumpDash(tester);
      expect(reports.paymentCalls, 1);
      await tester.tap(find.byKey(const ValueKey('dashboard-refresh')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(reports.paymentCalls, 2);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('si las ventas fallan, el gráfico lo dice y no inventa nada', (
      tester,
    ) async {
      final failing = _FailingReports();
      tester.view.physicalSize = const Size(1280, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reportsRepositoryProvider.overrideWithValue(failing),
            orderRepositoryProvider.overrideWithValue(orders),
            tableRepositoryProvider.overrideWithValue(tables),
            sessionProvider.overrideWith(
              (ref) => Stream.value(Authenticated(buildUser())),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: DashboardScreen())),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('chart-error')), findsNWidgets(2));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('cargando: indicador por gráfico hasta que llegan los datos', (
      tester,
    ) async {
      final gate = Completer<void>();
      reports = _SlowReports(gate.future);
      tester.view.physicalSize = const Size(1280, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reportsRepositoryProvider.overrideWithValue(reports),
            orderRepositoryProvider.overrideWithValue(orders),
            tableRepositoryProvider.overrideWithValue(tables),
            sessionProvider.overrideWith(
              (ref) => Stream.value(Authenticated(buildUser())),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: DashboardScreen())),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('chart-loading')), findsNWidgets(2));
      gate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('chart-loading')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    for (final (name, size, cols) in [
      ('escritorio', const Size(1400, 3000), 2),
      ('tablet', const Size(800, 3600), 1),
      ('celular', const Size(360, 5200), 1),
    ]) {
      testWidgets('layout $name: $cols columna(s) de gráficos, sin desbordes', (
        tester,
      ) async {
        orders.orders.add([order('1', OrderStatus.abierto, DateTime.now())]);
        await pumpDash(tester, size: size);
        expect(tester.takeException(), isNull);
        final a = tester.getTopLeft(find.text('Pedidos por hora (hoy)')).dx;
        final b = tester
            .getTopLeft(find.text('Pedidos por estado (7 días)'))
            .dx;
        // En 2 columnas las tarjetas 2 y 3 están en columnas distintas.
        expect(cols == 2 ? a != b : a == b, isTrue);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets(
      'el gráfico de ventas muestra soles con 2 decimales y horas con formato',
      (tester) async {
        expect(hourLabel(8), '08:00');
        expect(dayLabel('2026-11-29'), '29/11');
        // La conversión a otra moneda no altera los ejes (solo soles).
        final sales = SalesSnapshot.build(
          [pay('p', 12345, DateTime.now())],
          const [],
          now: DateTime.now(),
          analyzedOrders: 1,
          truncated: false,
        );
        await tester.pumpWidget(
          MaterialApp(
            home: MoneyScope(
              formatter: const MoneyFormatter(localeTag: 'es_PE'),
              child: Scaffold(
                body: SizedBox(
                  width: 600,
                  height: 300,
                  child: SalesLineChart(sales: sales),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.textContaining('S/ '), findsWidgets);
        expect(find.textContaining('≈'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      },
    );
  });
}

class _FailingReports extends FakeReportsRepository {
  @override
  Future<List<Payment>> payments(DateTime from, DateTime to) =>
      Future.error(StateError('sin conexión'));
}

class _SlowReports extends FakeReportsRepository {
  _SlowReports(this.gate);
  final Future<void> gate;
  @override
  Future<List<Payment>> payments(DateTime from, DateTime to) async {
    await gate;
    return super.payments(from, to);
  }
}
