import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/core/error/app_failure.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/kitchen/services/kitchen_policy.dart';
import 'package:granja_azul/features/menu/controllers/menu_providers.dart';
import 'package:granja_azul/features/menu/models/dish.dart';
import 'package:granja_azul/features/menu/models/menu_category.dart';
import 'package:granja_azul/features/orders/controllers/order_providers.dart';
import 'package:granja_azul/features/orders/models/order_item.dart';
import 'package:granja_azul/features/orders/models/restaurant_order.dart';
import 'package:granja_azul/features/orders/screens/orders_screen.dart';
import 'package:granja_azul/features/orders/services/order_policy.dart';
import 'package:granja_azul/features/orders/services/order_service.dart';
import 'package:granja_azul/features/orders/widgets/order_detail.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/tables/controllers/table_providers.dart';
import 'package:granja_azul/features/tables/models/restaurant_table.dart';
import 'package:granja_azul/features/tables/screens/tables_screen.dart';
import 'package:granja_azul/features/tables/services/table_service.dart';
import 'package:granja_azul/features/users/models/app_user.dart';

import '../support/fakes.dart';
import '../support/order_fakes.dart';

RestaurantOrder _order({
  String id = 'o',
  String waiter = 'w1',
  OrderKind kind = OrderKind.mesa,
  OrderStatus status = OrderStatus.abierto,
  KitchenStatus? kitchen,
  Map<String, String> collaborators = const {},
  int count = 1,
  String table = '1',
}) => RestaurantOrder(
  id: id,
  tableId: kind.hasTable ? table : '',
  kind: kind,
  waiterId: waiter,
  waiterName: 'Usuario $waiter',
  status: status,
  revision: 1,
  itemCount: count,
  kitchen: kitchen,
  collaborators: collaborators,
  createdAt: DateTime.utc(2026, 11, 28, 17),
);

AppUser _user(String uid, UserRole role) => buildUser(uid: uid, role: role);

OrderItem _item(String by) => OrderItem(
  dishId: 'pollo',
  name: 'Pollo',
  price: 25.5,
  quantity: 1,
  notes: '',
  addedById: by,
  addedByName: 'Usuario $by',
);

Widget _app(
  Widget home, {
  required AppUser user,
  FakeOrderRepository? orders,
  FakeTableRepository? tables,
}) => ProviderScope(
  overrides: [
    if (orders != null) orderRepositoryProvider.overrideWithValue(orders),
    if (tables != null) tableRepositoryProvider.overrideWithValue(tables),
    sessionProvider.overrideWith((ref) => Stream.value(Authenticated(user))),
    menuCatalogProvider.overrideWith(
      (ref) => Stream.value(
        const MenuCatalog(
          [MenuCategory(id: 'c', name: 'Platos')],
          [
            Dish(
              id: 'd1',
              name: 'Ceviche',
              description: '',
              categoryId: 'c',
              price: 25,
              imageUrl: '',
            ),
          ],
        ),
      ),
    ),
  ],
  child: MaterialApp(home: Scaffold(body: home)),
);

void main() {
  group('modelos', () {
    test('un pedido antiguo sin tipo es de mesa; los demás no tienen mesa', () {
      final legacy = RestaurantOrder.fromMap('a', {
        'mesaId': '4',
        'meseroId': 'w1',
        'meseroNombre': 'Ana',
        'estado': 'abierto',
        'revision': 0,
        'cantidadDetalles': 0,
      });
      expect(legacy.kind, OrderKind.mesa);
      expect(legacy.placeLabel, 'Mesa 4');
      expect(legacy.collaborators, isEmpty);
      final takeaway = RestaurantOrder.fromMap('b', {
        'tipo': 'paraLlevar',
        'mesaId': '',
        'meseroId': 'c1',
        'meseroNombre': 'Caja',
        'estado': 'abierto',
        'revision': 0,
        'cantidadDetalles': 0,
        'colaboradores': {'w2': 'Beto'},
      });
      expect(takeaway.kind, OrderKind.paraLlevar);
      expect(takeaway.kind.hasTable, isFalse);
      expect(takeaway.placeLabel, 'Para llevar');
      expect(takeaway.collaborators, {'w2': 'Beto'});
      expect(OrderKind.sinMesa.label, 'Pedido sin mesa');
    });

    test('cada plato guarda quién lo agregó', () {
      final item = OrderItem.fromMap('pollo', {
        'nombre': 'Pollo',
        'precio': 25.5,
        'cantidad': 1,
        'observaciones': '',
        'agregadoPor': 'w2',
        'agregadoPorNombre': 'Beto',
      });
      expect(item.addedById, 'w2');
      expect(item.addedByName, 'Beto');
      // Los platos anteriores a la colaboración no tienen autor.
      final old = OrderItem.fromMap('x', {
        'nombre': 'X',
        'precio': 1,
        'cantidad': 1,
        'observaciones': '',
      });
      expect(old.addedById, isNull);
    });

    test('las mesas conocen su grupo y a qué mesa están unidas', () {
      final leader = RestaurantTable.fromMap('1', {
        'capacidad': 4,
        'activo': true,
        'pedidoActivo': null,
        'grupo': ['2', '3'],
      });
      final joined = RestaurantTable.fromMap('2', {
        'capacidad': 4,
        'activo': true,
        'unidaA': '1',
      });
      expect(leader.isLeader, isTrue);
      expect(leader.group, ['2', '3']);
      expect(joined.isJoined, isTrue);
      expect(joined.joinedTo, '1');
      expect(
        RestaurantTable.fromMap('5', {'capacidad': 2, 'activo': true}).inGroup,
        isFalse,
      );
    });
  });

  group('permisos de pedidos (Flutter)', () {
    final w1 = _user('w1', UserRole.mesero);
    final w2 = _user('w2', UserRole.mesero);
    final admin = _user('a', UserRole.admin);
    final cash = _user('c1', UserRole.cajero);
    final cash2 = _user('c2', UserRole.cajero);
    final kitchen = _user('k', UserRole.cocina);

    test('el responsable gestiona; otro mesero solo puede colaborar', () {
      final o = _order();
      expect(OrderPolicy.canManage(w1, o), isTrue);
      expect(OrderPolicy.canEdit(w1, o), isTrue);
      expect(OrderPolicy.canManage(w2, o), isFalse);
      expect(OrderPolicy.canEdit(w2, o), isFalse);
      expect(OrderPolicy.canCollaborate(w2, o), isTrue);
      expect(OrderPolicy.canCollaborate(w1, o), isFalse);
      expect(OrderPolicy.canCollaborate(admin, o), isFalse);
    });

    test('el colaborador agrega platos y solo toca los suyos; no gestiona', () {
      final o = _order(collaborators: {'w2': 'Usuario w2'});
      expect(OrderPolicy.canEdit(w2, o), isTrue);
      expect(OrderPolicy.canManage(w2, o), isFalse);
      expect(OrderPolicy.canCollaborate(w2, o), isFalse);
      expect(OrderPolicy.canEditItem(w2, o, _item('w2')), isTrue);
      expect(OrderPolicy.canEditItem(w2, o, _item('w1')), isFalse);
      expect(OrderPolicy.canEditItem(w1, o, _item('w2')), isTrue);
      expect(OrderPolicy.canEditItem(admin, o, _item('w2')), isTrue);
    });

    test('no se colabora en pedidos registrados ni sin mesa', () {
      expect(
        OrderPolicy.canCollaborate(
          w2,
          _order(status: OrderStatus.registrado, kitchen: KitchenStatus.listo),
        ),
        isFalse,
      );
      expect(
        OrderPolicy.canCollaborate(w2, _order(kind: OrderKind.paraLlevar)),
        isFalse,
      );
    });

    test('Cajero: abre y gestiona los suyos sin mesa, nunca los de mesa', () {
      expect(OrderPolicy.canOpenTakeaway(cash), isTrue);
      expect(OrderPolicy.canOpenTakeaway(w1), isTrue);
      expect(OrderPolicy.canOpenTakeaway(admin), isTrue);
      expect(OrderPolicy.canOpenTakeaway(kitchen), isFalse);
      expect(OrderPolicy.canOpen(cash), isFalse);
      final own = _order(kind: OrderKind.paraLlevar, waiter: 'c1');
      expect(OrderPolicy.canManage(cash, own), isTrue);
      expect(OrderPolicy.canEdit(cash, own), isTrue);
      expect(OrderPolicy.canManage(cash2, own), isFalse);
      expect(OrderPolicy.canManage(admin, own), isTrue);
      expect(OrderPolicy.canManage(cash, _order(waiter: 'c1')), isFalse);
    });

    test('el cajero responsable entrega su pedido para llevar', () {
      final o = _order(
        kind: OrderKind.sinMesa,
        waiter: 'c1',
        status: OrderStatus.registrado,
        kitchen: KitchenStatus.listo,
      );
      expect(
        KitchenPolicy.canAdvance(cash, o, KitchenStatus.entregado),
        isTrue,
      );
      expect(
        KitchenPolicy.canAdvance(cash2, o, KitchenStatus.entregado),
        isFalse,
      );
      expect(KitchenPolicy.canAdvance(w1, o, KitchenStatus.entregado), isFalse);
    });
  });

  group('servicios', () {
    test('pedido sin mesa y para llevar no usan ninguna mesa', () async {
      final repo = FakeOrderRepository();
      final service = OrderService(repo);
      expect(
        await service.openTakeaway(OrderKind.paraLlevar, 'c1'),
        'takeaway',
      );
      expect(
        await service.openWithFirstItem(
          OrderKind.sinMesa,
          'c1',
          'd1',
          2,
          ' sin ají ',
        ),
        'takeaway',
      );
      expect(repo.createdWithItem, [OrderKind.sinMesa]);
      expect(repo.savedQuantity, 2);
      expect(repo.savedNotes, 'sin ají');
      expect(
        () =>
            service.openWithFirstItem(OrderKind.paraLlevar, 'c1', 'd1', 0, ''),
        throwsA(isA<AppFailure>()),
      );
      expect(repo.createdWithItem, [OrderKind.sinMesa]);
      expect(repo.openedTakeaway, OrderKind.paraLlevar);
      expect(repo.takeawayUser, 'c1');
      expect(repo.openedTable, isNull);
      await service.collaborate('o', 'w2');
      expect(repo.collaboratedOrder, 'o');
      expect(repo.collaboratedBy, 'w2');
      await repo.orders.close();
      await repo.items.close();
    });

    test(
      'unir mesas: de 2 a 4, sin repetir y sin unir la principal consigo',
      () async {
        final repo = FakeTableRepository();
        final service = TableService(repo);
        expect(() => service.join('1', [], 'w1'), throwsA(isA<AppFailure>()));
        expect(
          () => service.join('1', ['1'], 'w1'),
          throwsA(isA<AppFailure>()),
        );
        expect(
          () => service.join('1', ['2', '3', '4', '5'], 'w1'),
          throwsA(isA<AppFailure>()),
        );
        expect(repo.calls, isEmpty);
        await service.join('1', ['2', '2', '3'], 'w1');
        expect(repo.calls, ['join:1:2,3:w1']);
        await service.separate('1', 'w1');
        expect(repo.calls.last, 'separate:1:w1');
        await repo.tables.close();
      },
    );
  });

  group('mesas', () {
    late FakeOrderRepository orders;
    late FakeTableRepository tables;
    setUp(() {
      orders = FakeOrderRepository();
      tables = FakeTableRepository();
    });
    tearDown(() async {
      await orders.orders.close();
      await orders.items.close();
      await tables.tables.close();
    });

    testWidgets('una mesa ocupada ofrece «Colaborar» a otro mesero', (
      tester,
    ) async {
      tables.tables.add([
        const RestaurantTable(
          id: '1',
          capacity: 4,
          active: true,
          activeOrderId: 'o',
        ),
      ]);
      orders.orders.add([_order()]);
      await tester.pumpWidget(
        _app(
          const TablesScreen(),
          user: _user('w2', UserRole.mesero),
          orders: orders,
          tables: tables,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Colaborar'), findsOneWidget);
      expect(find.textContaining('Mesero: Usuario w1'), findsOneWidget);
      await tester.tap(find.text('Colaborar'));
      await tester.pumpAndSettle();
      // Se suma sin cambiar al responsable y se abre el pedido.
      expect(orders.collaboratedOrder, 'o');
      expect(orders.collaboratedBy, 'w2');
      expect(find.text('Detalle del pedido'), findsOneWidget);
      // El colaborador no ve cancelar ni registrar.
      expect(find.text('Cancelar pedido'), findsNothing);
      expect(find.text('Registrar pedido'), findsNothing);
    });

    testWidgets(
      'un pedido ajeno que no se puede leer: «Colaborar» lo pide y lo abre sin leerlo antes',
      (tester) async {
        tables.tables.add([
          const RestaurantTable(
            id: '1',
            capacity: 4,
            active: true,
            activeOrderId: 'o',
          ),
        ]);
        orders.orders.add([_order()]);
        orders.unreadable = {'o'}; // las reglas no dejan leerlo por su id
        await tester.pumpWidget(
          _app(
            const TablesScreen(),
            user: _user('w2', UserRole.mesero),
            orders: orders,
            tables: tables,
          ),
        );
        await tester.pumpAndSettle();
        // Sin detalle del pedido ni acceso a él: solo se ofrece colaborar.
        expect(find.text('Pedido de otro mesero'), findsOneWidget);
        expect(find.text('Ver pedido'), findsNothing);
        expect(find.text('Colaborar'), findsOneWidget);
        await tester.tap(find.text('Colaborar'));
        await tester.pumpAndSettle();
        expect(orders.collaboratedOrder, 'o');
        expect(orders.collaboratedBy, 'w2');
        // Ya colaborando, el pedido se lee y se abre.
        expect(find.text('Detalle del pedido'), findsOneWidget);
      },
    );

    testWidgets('el responsable no ve «Colaborar» en su mesa', (tester) async {
      tables.tables.add([
        const RestaurantTable(
          id: '1',
          capacity: 4,
          active: true,
          activeOrderId: 'o',
        ),
      ]);
      orders.orders.add([_order()]);
      await tester.pumpWidget(
        _app(
          const TablesScreen(),
          user: _user('w1', UserRole.mesero),
          orders: orders,
          tables: tables,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Colaborar'), findsNothing);
      expect(find.text('Ver pedido'), findsOneWidget);
    });

    testWidgets(
      'si el pedido ya se registró, «Colaborar» lo explica y no se suma',
      (tester) async {
        tables.tables.add([
          const RestaurantTable(
            id: '1',
            capacity: 4,
            active: true,
            activeOrderId: 'o',
          ),
        ]);
        orders.orders.add([
          _order(
            status: OrderStatus.registrado,
            kitchen: KitchenStatus.pendiente,
          ),
        ]);
        await tester.pumpWidget(
          _app(
            const TablesScreen(),
            user: _user('w2', UserRole.mesero),
            orders: orders,
            tables: tables,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Colaborar'));
        await tester.pumpAndSettle();
        expect(find.textContaining('ya fue registrado'), findsOneWidget);
        expect(orders.collaboratedOrder, isNull);
      },
    );

    testWidgets(
      'una mesa libre con pedido vacío propio muestra «Ver pedido» y no abre otro',
      (tester) async {
        tables.tables.add([
          const RestaurantTable(id: '1', capacity: 4, active: true),
        ]);
        orders.orders.add([_order(count: 0)]);
        await tester.pumpWidget(
          _app(
            const TablesScreen(),
            user: _user('w1', UserRole.mesero),
            orders: orders,
            tables: tables,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Libre'), findsOneWidget);
        expect(find.text('Ver pedido'), findsOneWidget);
        expect(find.text('Abrir pedido'), findsNothing);
      },
    );

    testWidgets('el pedido vacío de otro mesero no se ofrece ni se reutiliza', (
      tester,
    ) async {
      tables.tables.add([
        const RestaurantTable(id: '1', capacity: 4, active: true),
      ]);
      orders.orders.add([_order(count: 0)]); // del mesero w1
      await tester.pumpWidget(
        _app(
          const TablesScreen(),
          user: _user('w2', UserRole.mesero),
          orders: orders,
          tables: tables,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ver pedido'), findsNothing);
      expect(find.text('Abrir pedido'), findsOneWidget);
    });

    testWidgets(
      'mesas unidas: se ven en grupo, comparten ocupación y se separan',
      (tester) async {
        tables.tables.add([
          const RestaurantTable(
            id: '1',
            capacity: 4,
            active: true,
            group: ['2'],
          ),
          const RestaurantTable(
            id: '2',
            capacity: 4,
            active: true,
            joinedTo: '1',
          ),
          const RestaurantTable(id: '3', capacity: 4, active: true),
        ]);
        await tester.pumpWidget(
          _app(
            const TablesScreen(),
            user: _user('w1', UserRole.mesero),
            orders: orders,
            tables: tables,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Grupo: 1 + 2'), findsOneWidget);
        expect(find.text('Unida a la mesa 1'), findsOneWidget);
        expect(find.text('Abrir pedido del grupo'), findsOneWidget);
        expect(find.text('Separar mesas'), findsNWidgets(2));
        await tester.tap(find.text('Separar mesas').first);
        await tester.pumpAndSettle();
        expect(tables.calls, ['separate:1:w1']);
      },
    );

    testWidgets(
      'con el pedido del grupo activo no se separa y todas figuran ocupadas',
      (tester) async {
        tables.tables.add([
          const RestaurantTable(
            id: '1',
            capacity: 4,
            active: true,
            activeOrderId: 'o',
            group: ['2'],
          ),
          const RestaurantTable(
            id: '2',
            capacity: 4,
            active: true,
            joinedTo: '1',
          ),
        ]);
        orders.orders.add([_order()]);
        await tester.pumpWidget(
          _app(
            const TablesScreen(),
            user: _user('w1', UserRole.mesero),
            orders: orders,
            tables: tables,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Ocupada'), findsNWidgets(2));
        expect(find.text('Separar mesas'), findsNothing);
        expect(find.text('Abrir pedido del grupo'), findsNothing);
      },
    );

    testWidgets(
      '«Unir mesas» solo ofrece mesas libres y une con la menor como principal',
      (tester) async {
        tables.tables.add([
          const RestaurantTable(id: '1', capacity: 4, active: true),
          const RestaurantTable(id: '2', capacity: 4, active: true),
          const RestaurantTable(
            id: '3',
            capacity: 4,
            active: true,
            activeOrderId: 'x',
          ),
          const RestaurantTable(id: '4', capacity: 4, active: true),
        ]);
        await tester.pumpWidget(
          _app(
            const TablesScreen(),
            user: _user('w1', UserRole.mesero),
            orders: orders,
            tables: tables,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Unir mesas'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('join-3')), findsNothing);
        expect(
          find.textContaining('Mesa 3'),
          findsWidgets,
        ); // listada como no disponible
        // Con una sola mesa no se puede unir.
        await tester.tap(find.byKey(const ValueKey('join-4')));
        await tester.pump();
        expect(
          tester
              .widget<FilledButton>(find.byKey(const ValueKey('join-confirm')))
              .onPressed,
          isNull,
        );
        await tester.tap(find.byKey(const ValueKey('join-1')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('join-confirm')));
        await tester.pumpAndSettle();
        expect(tables.calls, ['join:1:4:w1']);
      },
    );
  });

  group('pedidos sin mesa', () {
    late FakeOrderRepository orders;
    setUp(() => orders = FakeOrderRepository());
    tearDown(() async {
      await orders.orders.close();
      await orders.items.close();
    });

    for (final role in [UserRole.cajero, UserRole.mesero, UserRole.admin]) {
      testWidgets('${role.name} ve «Pedido sin mesa» y «Para llevar»', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(const OrdersScreen(), user: _user('u', role), orders: orders),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('new-sinMesa')), findsOneWidget);
        expect(find.byKey(const ValueKey('new-paraLlevar')), findsOneWidget);
      });
    }

    testWidgets('cocina no los crea', (tester) async {
      await tester.pumpWidget(
        _app(
          const OrdersScreen(),
          user: _user('k', UserRole.cocina),
          orders: orders,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('new-sinMesa')), findsNothing);
      expect(find.byKey(const ValueKey('new-paraLlevar')), findsNothing);
    });

    testWidgets(
      '«Para llevar» abre el pedido sin mesa y se diferencia en el listado',
      (tester) async {
        orders.orders.add([
          _order(kind: OrderKind.paraLlevar, waiter: 'c1', id: 't'),
          _order(id: 'm'),
        ]);
        await tester.pumpWidget(
          _app(
            const OrdersScreen(),
            user: _user('c1', UserRole.cajero),
            orders: orders,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Mesa 1'), findsOneWidget);
        expect(find.text('Para llevar'), findsNWidgets(2)); // botón y pedido
        await tester.tap(find.byKey(const ValueKey('new-paraLlevar')));
        await tester.pumpAndSettle();
        // Solo se abre el formulario: no se ha creado ningún pedido.
        expect(find.text('Añadir plato'), findsOneWidget);
        expect(orders.openedTakeaway, isNull);
        expect(orders.createdWithItem, isEmpty);
        expect(orders.openedTable, isNull);
      },
    );

    for (final kind in [OrderKind.sinMesa, OrderKind.paraLlevar]) {
      testWidgets(
        '«${kind.label}»: cancelar el formulario no crea ningún pedido',
        (tester) async {
          await tester.pumpWidget(
            _app(
              const OrdersScreen(),
              user: _user('c1', UserRole.cajero),
              orders: orders,
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(ValueKey('new-${kind.name}')));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Cancelar'));
          await tester.pumpAndSettle();
          expect(orders.openedTakeaway, isNull);
          expect(orders.createdWithItem, isEmpty);
          expect(find.text('Detalle del pedido'), findsNothing);
        },
      );

      testWidgets('«${kind.label}»: el pedido nace con el primer plato', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            const OrdersScreen(),
            user: _user('c1', UserRole.cajero),
            orders: orders,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('new-${kind.name}')));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('Ceviche').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Guardar'));
        await tester.pumpAndSettle();
        expect(orders.createdWithItem, [kind]);
        expect(orders.takeawayUser, 'c1');
        expect(orders.savedQuantity, 1);
        expect(find.text('Detalle del pedido'), findsOneWidget);
      });
    }

    testWidgets('un error al guardar el primer plato no abre ni crea nada', (
      tester,
    ) async {
      orders.failFirstItem = const AppFailure(
        'El plato ya no está disponible.',
      );
      await tester.pumpWidget(
        _app(
          const OrdersScreen(),
          user: _user('c1', UserRole.cajero),
          orders: orders,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('new-sinMesa')));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Ceviche').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(orders.createdWithItem, isEmpty);
      expect(find.text('El plato ya no está disponible.'), findsOneWidget);
      expect(find.text('Detalle del pedido'), findsNothing);
    });

    testWidgets('un pedido sin mesa vacío residual no aparece en el listado', (
      tester,
    ) async {
      orders.orders.add([
        _order(kind: OrderKind.sinMesa, id: 'e', count: 0),
        _order(kind: OrderKind.paraLlevar, id: 't', waiter: 'c1'),
      ]);
      await tester.pumpWidget(
        _app(
          const OrdersScreen(),
          user: _user('c1', UserRole.cajero),
          orders: orders,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('0 productos'), findsNothing);
      expect(find.textContaining('1 productos'), findsOneWidget);
    });

    testWidgets('el detalle de un pedido para llevar no menciona mesa', (
      tester,
    ) async {
      orders.orders.add([_order(kind: OrderKind.paraLlevar, waiter: 'c1')]);
      await tester.pumpWidget(
        _app(
          const OrderDetail(orderId: 'o'),
          user: _user('c1', UserRole.cajero),
          orders: orders,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Para llevar · Abierto'), findsOneWidget);
      expect(find.textContaining('Mesa'), findsNothing);
      expect(find.text('Registrar pedido'), findsOneWidget);
    });
  });

  group('cancelar un pedido entregado', () {
    late FakeOrderRepository orders;
    setUp(() => orders = FakeOrderRepository());
    tearDown(() async {
      await orders.orders.close();
      await orders.items.close();
    });

    testWidgets('pide una confirmación especial y luego el motivo', (
      tester,
    ) async {
      orders.orders.add([
        _order(
          status: OrderStatus.registrado,
          kitchen: KitchenStatus.entregado,
        ),
      ]);
      await tester.pumpWidget(
        _app(
          const OrderDetail(orderId: 'o'),
          user: _user('a', UserRole.admin),
          orders: orders,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar pedido'));
      await tester.pumpAndSettle();
      expect(find.text('Cancelar un pedido ya entregado'), findsOneWidget);
      expect(
        find.textContaining('se perderá el registro de la venta'),
        findsOneWidget,
      );
      expect(
        find.textContaining('NO se repondrá automáticamente'),
        findsOneWidget,
      );
      // «Volver» no cancela nada.
      await tester.tap(find.text('Volver'));
      await tester.pumpAndSettle();
      expect(orders.cancelReason, isNull);
      expect(find.byType(TextFormField), findsNothing);
      // Al continuar se exige el motivo.
      await tester.tap(find.text('Cancelar pedido'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entiendo, continuar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Cliente se fue');
      await tester.tap(find.text('Cancelar pedido').last);
      await tester.pumpAndSettle();
      expect(orders.cancelReason, 'Cliente se fue');
      expect(orders.cancelActor, 'a');
    });

    testWidgets(
      'un registrado aún en cocina no pide la confirmación especial',
      (tester) async {
        orders.orders.add([
          _order(
            status: OrderStatus.registrado,
            kitchen: KitchenStatus.preparando,
          ),
        ]);
        await tester.pumpWidget(
          _app(
            const OrderDetail(orderId: 'o'),
            user: _user('a', UserRole.admin),
            orders: orders,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancelar pedido'));
        await tester.pumpAndSettle();
        expect(find.text('Cancelar un pedido ya entregado'), findsNothing);
        expect(find.byType(TextFormField), findsOneWidget);
      },
    );

    testWidgets('un mesero no puede cancelar un pedido registrado', (
      tester,
    ) async {
      orders.orders.add([
        _order(
          status: OrderStatus.registrado,
          kitchen: KitchenStatus.entregado,
        ),
      ]);
      await tester.pumpWidget(
        _app(
          const OrderDetail(orderId: 'o'),
          user: _user('w1', UserRole.mesero),
          orders: orders,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cancelar pedido'), findsNothing);
    });
  });
}
