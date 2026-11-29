// Verificación de SQLite + caché de la carta en una plataforma real.
//
// No usa Firebase: abre la base SQLite verdadera de la plataforma
// (`openAppDatabaseConnection`) y simula a Firestore con un origen propio. Así
// comprueba el almacenamiento, no a Firestore.
//
//   flutter run -d windows -t tool/sqlite_probe.dart
//   flutter run -d chrome  -t tool/sqlite_probe.dart
//   flutter run -d <android> -t tool/sqlite_probe.dart
//
// Hay que ejecutarla DOS veces en la misma instalación/perfil: en la segunda,
// «copia previa» debe mostrar los datos de la primera (persistencia entre
// sesiones) y la fase «sin conexión» debe servirlos. Las líneas útiles empiezan
// por `PROBE`.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:granja_azul/core/local/app_database.dart';
import 'package:granja_azul/core/local/database_connection.dart';
import 'package:granja_azul/features/menu/models/dish.dart';
import 'package:granja_azul/features/menu/models/menu_cache_status.dart';
import 'package:granja_azul/features/menu/models/menu_category.dart';
import 'package:granja_azul/features/menu/repositories/cached_menu_repository.dart';
import 'package:granja_azul/features/menu/repositories/menu_local_store.dart';
import 'package:granja_azul/features/menu/repositories/menu_repository.dart';

void main() => runApp(const _ProbeApp());

class _FakeRemote implements MenuRepository {
  final categories = StreamController<List<MenuCategory>>.broadcast();
  final dishes = StreamController<List<Dish>>.broadcast();
  @override
  Stream<List<MenuCategory>> watchCategories() => categories.stream;
  @override
  Stream<List<Dish>> watchDishes() => dishes.stream;
  @override
  Future<void> saveCategory(MenuCategory category) async {}
  @override
  Future<void> saveDish(Dish dish) async {}
}

class _BrokenStore implements MenuLocalStore {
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

class _ProbeApp extends StatefulWidget {
  const _ProbeApp();
  @override
  State<_ProbeApp> createState() => _ProbeAppState();
}

class _ProbeAppState extends State<_ProbeApp> {
  final lines = <String>[];

  @override
  void initState() {
    super.initState();
    _run();
  }

  void _log(String text) {
    debugPrint('PROBE $text');
    if (mounted) setState(() => lines.add(text));
  }

  var _ok = 0;
  var _failed = 0;
  void _check(String name, bool passed) {
    passed ? _ok++ : _failed++;
    _log('${passed ? 'ok  ' : 'FAIL'} $name');
  }

  Future<void> _wait([int ms = 400]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  Future<void> _run() async {
    final runId = DateTime.now().millisecondsSinceEpoch;
    final tag = 'run:$runId';
    List<MenuCategory> cats() => const [
      MenuCategory(id: 'c1', name: 'Entradas'),
      MenuCategory(id: 'c2', name: 'Fondos'),
    ];
    List<Dish> dishes() => [
      for (final (id, cat) in [('d1', 'c1'), ('d2', 'c1'), ('d3', 'c2')])
        Dish(
          id: id,
          name: 'Plato $id',
          description: tag,
          categoryId: cat,
          price: 20,
          imageUrl: '',
        ),
    ];

    try {
      _log(
        'plataforma: ${kIsWeb ? 'web' : defaultTargetPlatform.name} '
        '(release=$kReleaseMode)',
      );
      final db = AppDatabase(openAppDatabaseConnection());
      final store = DriftMenuLocalStore(db);
      final version = await db
          .customSelect('SELECT sqlite_version() AS v')
          .getSingle();
      _log('sqlite ${version.read<String>('v')}');
      final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
      _check('claves foráneas activas', fk.read<int>('foreign_keys') == 1);

      // 1. Copia que dejó una ejecución anterior.
      final previous = await store.read();
      final previousTag = previous?.dishes.firstOrNull?.description;
      _log(
        'copia previa: ${previous == null ? 'ninguna (primera ejecución)' : '${previous.categories.length} categorías, ${previous.dishes.length} platos, $previousTag, sincronizada ${previous.syncedAt}'}',
      );

      // 2. Sin conexión: Firestore falla y se sirve la copia.
      final offlineRemote = _FakeRemote();
      final offline = CachedMenuRepository(remote: offlineRemote, local: store);
      List<Dish>? servedDishes;
      MenuCacheStatus? status;
      final s1 = offline.watchDishes().listen(
        (d) => servedDishes = d,
        onError: (_) {},
      );
      final s2 = offline.watchCategories().listen((_) {}, onError: (_) {});
      final s3 = offline.status.listen((s) => status = s);
      await _wait();
      offlineRemote.categories.addError('sin conexión');
      offlineRemote.dishes.addError('sin conexión');
      await _wait();
      if (previous == null) {
        _check(
          'sin copia y sin conexión: no inventa datos',
          servedDishes == null,
        );
      } else {
        _check(
          'sin conexión sirve la copia de la ejecución anterior',
          servedDishes?.length == previous.dishes.length &&
              servedDishes!.first.description == previousTag,
        );
        _check(
          'avisa que muestra la copia guardada',
          status?.source == MenuDataSource.cache,
        );
      }
      await s1.cancel();
      await s2.cancel();
      await s3.cancel();

      // 3. Con conexión: llegan los datos y se guardan.
      final remote = _FakeRemote();
      final repo = CachedMenuRepository(remote: remote, local: store);
      MenuCacheStatus? live;
      final t1 = repo.watchDishes().listen((_) {});
      final t2 = repo.watchCategories().listen((_) {});
      final t3 = repo.status.listen((s) => live = s);
      await _wait();
      remote.categories.add(cats());
      remote.dishes.add(dishes());
      await _wait();
      var saved = await store.read();
      _check(
        'guarda categorías y platos en SQLite',
        saved?.categories.length == 2 && saved?.dishes.length == 3,
      );
      _check(
        'la copia es la de esta ejecución',
        saved?.dishes.first.description == tag,
      );
      _check(
        'estado en vivo tras llegar Firestore',
        live?.source == MenuDataSource.live,
      );

      // 4. Repeticiones: sin duplicados.
      for (var i = 0; i < 3; i++) {
        remote.categories.add(cats());
        remote.dishes.add(dishes());
        await _wait(200);
      }
      final count = await db
          .customSelect('SELECT COUNT(*) AS n FROM cached_dishes')
          .getSingle();
      _check('sin platos duplicados', count.read<int>('n') == 3);

      // 5. Envío vacío no borra.
      remote.categories.add(const []);
      remote.dishes.add(const []);
      await _wait();
      saved = await store.read();
      _check('un envío vacío conserva la copia', saved?.dishes.length == 3);

      // 6. Plato con categoría que aún no llegó.
      remote.dishes.add([
        ...dishes(),
        Dish(
          id: 'd9',
          name: 'Plato d9',
          description: tag,
          categoryId: 'c9',
          price: 1,
          imageUrl: '',
        ),
      ]);
      await _wait();
      saved = await store.read();
      _check(
        'plato sin categoría no se guarda y lo demás se conserva',
        saved?.dishes.length == 3 && saved!.dishes.every((d) => d.id != 'd9'),
      );
      remote.categories.add(cats());
      remote.dishes.add(dishes());
      await _wait();

      // 7. Integridad referencial en SQLite.
      var rejected = false;
      try {
        await db.customStatement(
          "INSERT INTO cached_dishes (id, name, description, category_id, price, image_url, available) VALUES ('x','x','x','no-existe',1,'',1)",
        );
      } catch (_) {
        rejected = true;
      }
      _check('SQLite rechaza un plato con categoría inexistente', rejected);

      await t1.cancel();
      await t2.cancel();
      await t3.cancel();

      // 8. SQLite roto: la carta sigue con Firestore.
      final brokenRemote = _FakeRemote();
      final broken = CachedMenuRepository(
        remote: brokenRemote,
        local: _BrokenStore(),
      );
      List<Dish>? fromRemote;
      final u1 = broken.watchDishes().listen((d) => fromRemote = d);
      final u2 = broken.watchCategories().listen((_) {});
      await _wait();
      brokenRemote.categories.add(cats());
      brokenRemote.dishes.add(dishes());
      await _wait();
      _check(
        'con SQLite roto la carta sigue llegando',
        fromRemote?.length == 3,
      );
      await u1.cancel();
      await u2.cancel();

      await db.close();
      _log(
        'RESULTADO: ${_failed == 0 ? 'PASS' : 'FAIL'} ($_ok correctas, $_failed fallidas) '
        'run=$runId',
      );
    } catch (error, stack) {
      _log('ERROR inesperado: $error');
      debugPrint('$stack');
      _log('RESULTADO: FAIL');
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('Verificación SQLite')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [for (final l in lines) Text(l)],
      ),
    ),
  );
}
