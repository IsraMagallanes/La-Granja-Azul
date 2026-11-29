import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/core/error/app_failure.dart';
import 'package:granja_azul/core/local/app_database.dart';
import 'package:granja_azul/features/menu/models/dish.dart';
import 'package:granja_azul/features/menu/models/menu_cache_status.dart';
import 'package:granja_azul/features/menu/models/menu_category.dart';
import 'package:granja_azul/features/menu/repositories/cached_menu_repository.dart';
import 'package:granja_azul/features/menu/repositories/menu_local_store.dart';
import 'package:granja_azul/features/menu/repositories/menu_repository.dart';

/// Firestore simulado: el estado "sin conexión" es no emitir nada o fallar.
class FakeRemoteMenu implements MenuRepository {
  final categories = StreamController<List<MenuCategory>>.broadcast();
  final dishes = StreamController<List<Dish>>.broadcast();
  final saved = <String>[];

  void emit(List<MenuCategory> c, List<Dish> d) {
    categories.add(c);
    dishes.add(d);
  }

  void fail(Object error) {
    categories.addError(error);
    dishes.addError(error);
  }

  @override
  Stream<List<MenuCategory>> watchCategories() => categories.stream;
  @override
  Stream<List<Dish>> watchDishes() => dishes.stream;
  @override
  Future<void> saveCategory(MenuCategory category) async =>
      saved.add('cat:${category.id}');
  @override
  Future<void> saveDish(Dish dish) async => saved.add('dish:${dish.id}');
}

/// Almacén que siempre falla, para comprobar que la carta no se rompe.
class BrokenStore implements MenuLocalStore {
  @override
  Stream<MenuSnapshot?> watch() => Stream.error(StateError('SQLite roto'));
  @override
  Future<MenuSnapshot?> read() => Future.error(StateError('SQLite roto'));
  @override
  Future<void> replace(
    List<MenuCategory> categories,
    List<Dish> dishes, {
    required DateTime syncedAt,
  }) => Future.error(StateError('SQLite roto'));
}

MenuCategory cat(String id, [String name = 'Entradas']) =>
    MenuCategory(id: id, name: name);

Dish dish(
  String id,
  String categoryId, {
  String name = 'Ceviche',
  double price = 25,
  bool available = true,
}) => Dish(
  id: id,
  name: name,
  description: 'Fresco',
  categoryId: categoryId,
  price: price,
  imageUrl: '',
  available: available,
);

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 50));

void main() {
  late AppDatabase db;
  late DriftMenuLocalStore store;
  late FakeRemoteMenu remote;
  var clock = DateTime(2026, 11, 28, 12);

  CachedMenuRepository repo({MenuLocalStore? local}) => CachedMenuRepository(
    remote: remote,
    local: local ?? store,
    now: () => clock,
  );

  setUp(() {
    clock = DateTime(2026, 11, 28, 12);
    db = AppDatabase(NativeDatabase.memory());
    store = DriftMenuLocalStore(db);
    remote = FakeRemoteMenu();
  });
  tearDown(() => db.close());

  group('almacén SQLite de la carta', () {
    test('sin sincronizar nunca devuelve null', () async {
      expect(await store.read(), isNull);
    });

    test(
      'guarda y devuelve categorías y platos ordenados por nombre',
      () async {
        await store.replace(
          [cat('c2', 'Postres'), cat('c1', 'Entradas')],
          [
            dish('d2', 'c1', name: 'Tiradito'),
            dish('d1', 'c1', name: 'Ceviche'),
          ],
          syncedAt: clock,
        );
        final s = (await store.read())!;
        expect([for (final c in s.categories) c.name], ['Entradas', 'Postres']);
        expect([for (final d in s.dishes) d.name], ['Ceviche', 'Tiradito']);
        expect(s.syncedAt, clock);
      },
    );

    test('guarda todos los campos del plato y de la categoría', () async {
      await store.replace(
        [const MenuCategory(id: 'c1', name: 'Fondos', active: false)],
        [dish('d1', 'c1', price: 31.5, available: false)],
        syncedAt: clock,
      );
      final s = (await store.read())!;
      expect(s.categories.single.active, isFalse);
      expect(s.dishes.single.price, 31.5);
      expect(s.dishes.single.available, isFalse);
      expect(s.dishes.single.description, 'Fresco');
    });

    test('reemplazar actualiza por id y no duplica', () async {
      await store.replace([cat('c1')], [dish('d1', 'c1')], syncedAt: clock);
      await store.replace(
        [cat('c1', 'Entradas frías')],
        [dish('d1', 'c1', price: 30)],
        syncedAt: clock.add(const Duration(minutes: 1)),
      );
      final s = (await store.read())!;
      expect(s.categories, hasLength(1));
      expect(s.categories.single.name, 'Entradas frías');
      expect(s.dishes, hasLength(1));
      expect(s.dishes.single.price, 30);
    });

    test('ids repetidos en un mismo envío quedan en una sola fila', () async {
      await store.replace(
        [cat('c1'), cat('c1', 'Duplicada')],
        [dish('d1', 'c1'), dish('d1', 'c1', price: 99)],
        syncedAt: clock,
      );
      final s = (await store.read())!;
      expect(s.categories, hasLength(1));
      expect(s.dishes, hasLength(1));
    });

    test('lo que Firestore ya no entrega se retira de la copia', () async {
      await store.replace(
        [cat('c1'), cat('c2')],
        [dish('d1', 'c1'), dish('d2', 'c2')],
        syncedAt: clock,
      );
      await store.replace(
        [cat('c1')],
        [dish('d1', 'c1')],
        syncedAt: clock.add(const Duration(minutes: 1)),
      );
      final s = (await store.read())!;
      expect([for (final c in s.categories) c.id], ['c1']);
      expect([for (final d in s.dishes) d.id], ['d1']);
    });

    test(
      'un plato sin su categoría en el envío no se guarda ni inventa una',
      () async {
        await store.replace(
          [cat('c1')],
          [dish('d1', 'c1'), dish('huérfano', 'otra')],
          syncedAt: clock,
        );
        final s = (await store.read())!;
        expect([for (final d in s.dishes) d.id], ['d1']);
        expect([for (final c in s.categories) c.id], ['c1']);
      },
    );

    test('un plato huérfano con copia previa conserva esa copia', () async {
      await store.replace(
        [cat('c1')],
        [dish('d1', 'c1', price: 10)],
        syncedAt: clock,
      );
      // Llega la instantánea de platos con d1 en una categoría que aún no vino.
      await store.replace(
        [cat('c1')],
        [dish('d1', 'c2', price: 99)],
        syncedAt: clock,
      );
      final s = (await store.read())!;
      expect(s.dishes.single.id, 'd1');
      expect(s.dishes.single.categoryId, 'c1');
      expect(s.dishes.single.price, 10);
    });

    test('un reloj atrasado no impide guardar datos nuevos', () async {
      await store.replace(
        [cat('c1')],
        [dish('d1', 'c1', price: 40)],
        syncedAt: clock.add(const Duration(hours: 1)),
      );
      await store.replace(
        [cat('c1')],
        [dish('d1', 'c1', price: 10)],
        syncedAt: clock,
      );
      final s = (await store.read())!;
      expect(s.dishes.single.price, 10);
      expect(s.syncedAt, clock);
    });

    test('watch emite al guardar', () async {
      final seen = <MenuSnapshot?>[];
      final sub = store.watch().listen(seen.add);
      await settle();
      await store.replace([cat('c1')], [dish('d1', 'c1')], syncedAt: clock);
      await settle();
      await sub.cancel();
      expect(seen.first, isNull);
      expect(seen.last!.dishes.single.id, 'd1');
    });
  });

  group('carta con caché (sin conexión y al recuperarla)', () {
    test('sin conexión muestra la última carta guardada', () async {
      await store.replace([cat('c1')], [dish('d1', 'c1')], syncedAt: clock);
      final r = repo();
      final dishes = <List<Dish>>[];
      final sub = r.watchDishes().listen(dishes.add);
      final status = <MenuCacheStatus>[];
      final statusSub = r.status.listen(status.add);
      await settle(); // Firestore no responde: no emite nada
      expect(dishes.single.single.id, 'd1');
      expect(status.last.source, MenuDataSource.cache);
      expect(status.last.syncedAt, clock);
      expect(status.last.stale, isFalse);
      await sub.cancel();
      await statusSub.cancel();
    });

    test('una copia de más de 24 h se marca como desactualizada', () async {
      await store.replace([cat('c1')], [dish('d1', 'c1')], syncedAt: clock);
      clock = clock.add(const Duration(hours: 25));
      final r = repo();
      final status = <MenuCacheStatus>[];
      final s1 = r.watchDishes().listen((_) {});
      final s2 = r.status.listen(status.add);
      await settle();
      expect(status.last.source, MenuDataSource.cache);
      expect(status.last.stale, isTrue);
      await s1.cancel();
      await s2.cancel();
    });

    test('al llegar datos de Firestore se muestran y se guardan', () async {
      await store.replace(
        [cat('c1')],
        [dish('d1', 'c1', price: 20)],
        syncedAt: clock,
      );
      final r = repo();
      final dishes = <List<Dish>>[];
      final status = <MenuCacheStatus>[];
      final s1 = r.watchDishes().listen(dishes.add);
      final s2 = r.watchCategories().listen((_) {});
      final s3 = r.status.listen(status.add);
      await settle();

      clock = clock.add(const Duration(minutes: 5));
      remote.emit([cat('c1')], [dish('d1', 'c1', price: 28)]);
      await settle();

      expect(dishes.first.single.price, 20); // primero lo guardado
      expect(dishes.last.single.price, 28); // luego lo confirmado
      expect(status.last.source, MenuDataSource.live);
      final saved = (await store.read())!;
      expect(saved.dishes.single.price, 28);
      expect(saved.syncedAt, clock);
      await s1.cancel();
      await s2.cancel();
      await s3.cancel();
    });

    test('al recuperar la conexión la caché se actualiza sola', () async {
      final r = repo();
      final s1 = r.watchDishes().listen((_) {});
      final s2 = r.watchCategories().listen((_) {});
      await settle();
      expect(await store.read(), isNull);

      remote.emit([cat('c1')], [dish('d1', 'c1')]);
      await settle();
      expect((await store.read())!.dishes.single.id, 'd1');

      clock = clock.add(const Duration(minutes: 1));
      remote.emit(
        [cat('c1')],
        [dish('d1', 'c1'), dish('d2', 'c1', name: 'Nuevo')],
      );
      await settle();
      expect((await store.read())!.dishes, hasLength(2));
      await s1.cancel();
      await s2.cancel();
    });

    test('recibir lo mismo varias veces no crea duplicados', () async {
      final r = repo();
      final s1 = r.watchDishes().listen((_) {});
      final s2 = r.watchCategories().listen((_) {});
      for (var i = 0; i < 3; i++) {
        clock = clock.add(const Duration(seconds: 1));
        remote.emit([cat('c1')], [dish('d1', 'c1')]);
        await settle();
      }
      final s = (await store.read())!;
      expect(s.categories, hasLength(1));
      expect(s.dishes, hasLength(1));
      await s1.cancel();
      await s2.cancel();
    });

    test(
      'si Firestore falla y hay copia, se sigue sirviendo la copia',
      () async {
        await store.replace([cat('c1')], [dish('d1', 'c1')], syncedAt: clock);
        final r = repo();
        final dishes = <List<Dish>>[];
        final errors = <Object>[];
        final s1 = r.watchDishes().listen(dishes.add, onError: errors.add);
        final s2 = r.watchCategories().listen((_) {}, onError: errors.add);
        await settle();
        remote.fail(const AppFailure('sin red'));
        await settle();
        expect(errors, isEmpty);
        expect(dishes.last.single.id, 'd1');
        await s1.cancel();
        await s2.cancel();
      },
    );

    test(
      'si Firestore falla y no hay copia, el error llega a la pantalla',
      () async {
        final r = repo();
        final errors = <Object>[];
        final s1 = r.watchDishes().listen((_) {}, onError: errors.add);
        final s2 = r.watchCategories().listen((_) {}, onError: errors.add);
        await settle();
        remote.fail(const AppFailure('sin red'));
        await settle();
        expect(errors, isNotEmpty);
        expect(errors.first, isA<AppFailure>());
        await s1.cancel();
        await s2.cancel();
      },
    );

    test('un envío vacío no borra una copia con datos', () async {
      await store.replace([cat('c1')], [dish('d1', 'c1')], syncedAt: clock);
      final r = repo();
      final s1 = r.watchDishes().listen((_) {});
      final s2 = r.watchCategories().listen((_) {});
      await settle();
      clock = clock.add(const Duration(minutes: 1));
      remote.emit(const [], const []);
      await settle();
      expect((await store.read())!.dishes.single.id, 'd1');
      await s1.cancel();
      await s2.cancel();
    });

    test('listas vacías que llegan por separado no borran la copia', () async {
      final r = repo();
      final s1 = r.watchDishes().listen((_) {});
      final s2 = r.watchCategories().listen((_) {});
      await settle();
      remote.emit([cat('c1')], [dish('d1', 'c1')]);
      await settle();
      // Primero llegan categorías vacías (con los platos anteriores) y luego
      // los platos vacíos: ninguna de las dos mitades debe vaciar la copia.
      remote.categories.add(const []);
      await settle();
      expect((await store.read())!.dishes.single.id, 'd1');
      remote.dishes.add(const []);
      await settle();
      final s = (await store.read())!;
      expect(s.dishes.single.id, 'd1');
      expect(s.categories.single.id, 'c1');
      await s1.cancel();
      await s2.cancel();
    });

    test('con el reloj atrasado la carta nueva sí se guarda', () async {
      await store.replace(
        [cat('c1')],
        [dish('d1', 'c1', price: 50)],
        syncedAt: clock.add(const Duration(hours: 2)),
      );
      final r = repo(); // su reloj marca una hora anterior a lo guardado
      final s1 = r.watchDishes().listen((_) {});
      final s2 = r.watchCategories().listen((_) {});
      await settle();
      remote.emit([cat('c1')], [dish('d1', 'c1', price: 5)]);
      await settle();
      expect((await store.read())!.dishes.single.price, 5);
      await s1.cancel();
      await s2.cancel();
    });

    test('envíos seguidos: queda la última instantánea de Firestore', () async {
      final r = repo();
      final s1 = r.watchDishes().listen((_) {});
      final s2 = r.watchCategories().listen((_) {});
      await settle();
      for (var price = 1; price <= 5; price++) {
        remote.emit([cat('c1')], [dish('d1', 'c1', price: price.toDouble())]);
      }
      await settle();
      expect((await store.read())!.dishes.single.price, 5);
      await s1.cancel();
      await s2.cancel();
    });

    test('platos de una categoría nueva: no se pierde nada al llegar antes', () async {
      await store.replace([cat('c1')], [dish('d1', 'c1')], syncedAt: clock);
      final r = repo();
      final s1 = r.watchDishes().listen((_) {});
      final s2 = r.watchCategories().listen((_) {});
      await settle();
      // Firestore entrega primero los platos (con una categoría que todavía no
      // vino) y después las categorías.
      remote.dishes.add([dish('d1', 'c1'), dish('d2', 'c2', name: 'Nuevo')]);
      remote.dishes.add([dish('d1', 'c1'), dish('d2', 'c2', name: 'Nuevo')]);
      await settle();
      expect(
        [for (final d in (await store.read())!.dishes) d.id],
        ['d1'],
        reason: 'd2 aún no tiene categoría: no se guarda, d1 se conserva',
      );
      remote.categories.add([cat('c1'), cat('c2', 'Fondos')]);
      await settle();
      final s = (await store.read())!;
      expect([for (final d in s.dishes) d.id], ['d1', 'd2']);
      expect(s.categories, hasLength(2));
      await s1.cancel();
      await s2.cancel();
    });

    test('si SQLite falla la carta sigue funcionando con Firestore', () async {
      final r = repo(local: BrokenStore());
      final dishes = <List<Dish>>[];
      final errors = <Object>[];
      final s1 = r.watchDishes().listen(dishes.add, onError: errors.add);
      final s2 = r.watchCategories().listen((_) {}, onError: errors.add);
      await settle();
      remote.emit([cat('c1')], [dish('d1', 'c1')]);
      await settle();
      expect(errors, isEmpty);
      expect(dishes.single.single.id, 'd1');
      await s1.cancel();
      await s2.cancel();
    });

    test('guardar categorías y platos va a Firestore, no a la copia', () async {
      final r = repo();
      await r.saveCategory(cat('c9'));
      await r.saveDish(dish('d9', 'c9'));
      expect(remote.saved, ['cat:c9', 'dish:d9']);
      expect(await store.read(), isNull);
    });

    test('los datos sobreviven a reabrir el repositorio', () async {
      final first = repo();
      final s1 = first.watchDishes().listen((_) {});
      final s2 = first.watchCategories().listen((_) {});
      await settle();
      remote.emit([cat('c1')], [dish('d1', 'c1')]);
      await settle();
      await s1.cancel();
      await s2.cancel();

      final second = CachedMenuRepository(
        remote: FakeRemoteMenu(),
        local: DriftMenuLocalStore(db),
        now: () => clock,
      );
      final dishes = <List<Dish>>[];
      final sub = second.watchDishes().listen(dishes.add);
      await settle();
      expect(dishes.single.single.id, 'd1');
      await sub.cancel();
    });
  });
}
