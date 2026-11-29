import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';

import '../models/dish.dart';
import '../models/menu_cache_status.dart';
import '../models/menu_category.dart';
import 'menu_local_store.dart';
import 'menu_repository.dart';

/// Decorador de [MenuRepository] que guarda la carta en SQLite.
///
/// - **Firestore manda:** cada envío de Firestore reemplaza la copia local
///   (una sola transacción, sin duplicados). Nada se escribe en Firestore desde
///   la copia local, y guardar categorías o platos va directo a [_remote].
/// - **Sin conexión:** al suscribirse emite de inmediato la última copia (si
///   existe) y, mientras Firestore no responda o falle, la sigue sirviendo.
///   Sin copia, el error de Firestore llega tal cual a la pantalla.
/// - **Fallos de SQLite** (lectura o escritura) nunca rompen la carta: se
///   ignoran y la app sigue con lo que entrega Firestore.
/// - Un envío vacío no sustituye una copia con datos: la carta no admite
///   borrados (reglas `delete: false`), así que un envío vacío solo puede ser
///   una lectura sin datos (p. ej. sin conexión y sin caché propia de Firestore).
class CachedMenuRepository implements MenuRepository {
  CachedMenuRepository({
    required MenuRepository remote,
    required MenuLocalStore local,
    DateTime Function()? now,
    this.staleAfter = const Duration(hours: 24),
  }) : _remote = remote,
       _local = local,
       _now = now ?? DateTime.now;

  final MenuRepository _remote;
  final MenuLocalStore _local;
  final DateTime Function() _now;

  /// Antigüedad a partir de la cual la copia se marca como desactualizada.
  final Duration staleAfter;

  final _status = BehaviorSubject<MenuCacheStatus>.seeded(
    MenuCacheStatus.unknown,
  );

  /// Estado de la caché, para avisar en pantalla.
  Stream<MenuCacheStatus> get status => _status.stream;

  /// Una sola suscripción a Firestore compartida por categorías y platos; cada
  /// envío conjunto se guarda en SQLite antes de entregarse.
  late final Stream<(List<MenuCategory>, List<Dish>)> _live = Rx.combineLatest2(
    _remote.watchCategories(),
    _remote.watchDishes(),
    (List<MenuCategory> c, List<Dish> d) => (c, d),
  ).asyncMap(_persist).publishReplay(maxSize: 1).refCount();

  Future<(List<MenuCategory>, List<Dish>)> _persist(
    (List<MenuCategory>, List<Dish>) data,
  ) async {
    final (categories, dishes) = data;
    final syncedAt = _now();
    try {
      final cached = await _local.read();
      // Las dos instantáneas llegan por separado, así que un envío puede traer
      // una lista vacía y la otra con datos: se ignora igual (si no, vaciar las
      // categorías borraría los platos en cascada).
      final emptied =
          cached != null &&
          ((categories.isEmpty && cached.categories.isNotEmpty) ||
              (dishes.isEmpty && cached.dishes.isNotEmpty));
      if (emptied) {
        debugPrint('Carta: envío vacío ignorado; se conserva la caché.');
      } else {
        await _local.replace(categories, dishes, syncedAt: syncedAt);
      }
    } catch (error) {
      debugPrint('Carta: no se pudo guardar la caché local ($error).');
    }
    _status.add(MenuCacheStatus(MenuDataSource.live, syncedAt: syncedAt));
    return data;
  }

  Future<MenuSnapshot?> _readCache() async {
    try {
      return await _local.read();
    } catch (error) {
      debugPrint('Carta: no se pudo leer la caché local ($error).');
      return null;
    }
  }

  void _publishCacheStatus(MenuSnapshot cached) => _status.add(
    MenuCacheStatus(
      MenuDataSource.cache,
      syncedAt: cached.syncedAt,
      stale: _now().difference(cached.syncedAt) > staleAfter,
    ),
  );

  Stream<List<T>> _serve<T>(
    List<T> Function(MenuSnapshot) fromCache,
    List<T> Function((List<MenuCategory>, List<Dish>)) fromRemote,
  ) {
    late StreamController<List<T>> controller;
    StreamSubscription<(List<MenuCategory>, List<Dish>)>? subscription;
    controller = StreamController<List<T>>(
      onListen: () {
        var delivered = false;
        subscription = _live.listen(
          (data) {
            delivered = true;
            controller.add(fromRemote(data));
          },
          onError: (Object error, StackTrace stack) async {
            final cached = await _readCache();
            if (controller.isClosed) return;
            if (cached == null) {
              controller.addError(error, stack);
            } else {
              _publishCacheStatus(cached);
              controller.add(fromCache(cached));
            }
          },
        );
        // Mientras Firestore responde se muestra lo último guardado.
        unawaited(() async {
          final cached = await _readCache();
          if (cached == null || delivered || controller.isClosed) return;
          _publishCacheStatus(cached);
          controller.add(fromCache(cached));
        }());
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  @override
  Stream<List<MenuCategory>> watchCategories() =>
      _serve((s) => s.categories, (r) => r.$1);

  @override
  Stream<List<Dish>> watchDishes() => _serve((s) => s.dishes, (r) => r.$2);

  @override
  Future<void> saveCategory(MenuCategory category) =>
      _remote.saveCategory(category);

  @override
  Future<void> saveDish(Dish dish) => _remote.saveDish(dish);
}
