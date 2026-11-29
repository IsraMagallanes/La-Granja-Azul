import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../../core/local/app_database.dart';
import '../models/dish.dart';
import '../models/menu_category.dart';

/// Copia de la carta guardada localmente, con el momento en que se sincronizó.
class MenuSnapshot {
  const MenuSnapshot(this.categories, this.dishes, this.syncedAt);
  final List<MenuCategory> categories;
  final List<Dish> dishes;
  final DateTime syncedAt;
}

/// Contrato del almacén local de la carta. Lo implementa [DriftMenuLocalStore]
/// (SQLite); las pruebas pueden sustituirlo.
abstract interface class MenuLocalStore {
  /// Emite la copia guardada (o `null` si nunca se sincronizó) y vuelve a
  /// emitir cuando cambia.
  Stream<MenuSnapshot?> watch();

  /// Lee la copia guardada una vez.
  Future<MenuSnapshot?> read();

  /// Reemplaza la copia por lo que entregó Firestore, en una sola transacción.
  /// [syncedAt] solo informa cuándo se sincronizó (para avisar de copias
  /// antiguas); no se usa para decidir qué dato gana: el orden lo da Firestore.
  Future<void> replace(
    List<MenuCategory> categories,
    List<Dish> dishes, {
    required DateTime syncedAt,
  });
}

/// Almacén de la carta sobre SQLite (Drift).
///
/// Un plato solo se guarda si su categoría viene en el mismo envío (lo exige la
/// clave foránea); si no, se conserva su copia anterior, si existe. Los envíos
/// de categorías y platos de Firestore son instantáneas independientes, así que
/// esa diferencia es transitoria y se corrige sola con la siguiente instantánea
/// (ver `CachedMenuRepository`).
class DriftMenuLocalStore implements MenuLocalStore {
  DriftMenuLocalStore(this._db);

  final AppDatabase _db;
  static const _scope = 'menu';

  @override
  Stream<MenuSnapshot?> watch() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.cachedCategories, _db.cachedDishes, _db.syncStates},
      )
      .watch()
      .asyncMap((_) => read());

  @override
  Future<MenuSnapshot?> read() async {
    final state = await (_db.select(
      _db.syncStates,
    )..where((s) => s.scope.equals(_scope))).getSingleOrNull();
    if (state == null) return null;
    final categories = await (_db.select(
      _db.cachedCategories,
    )..orderBy([(c) => OrderingTerm.asc(c.name)])).get();
    final dishes = await (_db.select(
      _db.cachedDishes,
    )..orderBy([(d) => OrderingTerm.asc(d.name)])).get();
    return MenuSnapshot(
      [
        for (final c in categories)
          MenuCategory(id: c.id, name: c.name, active: c.active),
      ],
      [
        for (final d in dishes)
          Dish(
            id: d.id,
            name: d.name,
            description: d.description,
            categoryId: d.categoryId,
            price: d.price,
            imageUrl: d.imageUrl,
            available: d.available,
          ),
      ],
      DateTime.fromMillisecondsSinceEpoch(state.syncedAtMs),
    );
  }

  @override
  Future<void> replace(
    List<MenuCategory> categories,
    List<Dish> dishes, {
    required DateTime syncedAt,
  }) => _db.transaction(() async {
    final at = syncedAt.millisecondsSinceEpoch;
    final categoryIds = {for (final c in categories) c.id};
    final kept = [
      for (final d in dishes)
        if (categoryIds.contains(d.categoryId)) d,
    ];
    // Un plato cuya categoría no viene en este envío (p. ej. la instantánea de
    // platos llegó antes que la de categorías) no se puede guardar sin romper la
    // clave foránea y no se inventa una categoría. Si ya había una copia suya, se
    // conserva tal cual hasta que llegue un envío consistente.
    final orphanIds = {
      for (final d in dishes)
        if (!categoryIds.contains(d.categoryId)) d.id,
    };
    final preserved = orphanIds.isEmpty
        ? <String>{}
        : {
            for (final row in await (_db.select(
              _db.cachedDishes,
            )..where((d) => d.id.isIn(orphanIds))).get())
              row.id,
          };
    if (orphanIds.isNotEmpty) {
      debugPrint(
        'Carta en caché: ${orphanIds.length} plato(s) sin su categoría en el '
        'envío (${preserved.length} conservados con su copia anterior).',
      );
    }

    // Se retira lo que Firestore ya no entrega y se actualiza el resto por id:
    // nunca quedan filas duplicadas.
    final keepIds = {for (final d in kept) d.id, ...preserved};
    await (_db.delete(
      _db.cachedDishes,
    )..where((d) => d.id.isNotIn(keepIds))).go();
    await (_db.delete(
      _db.cachedCategories,
    )..where((c) => c.id.isNotIn(categoryIds))).go();
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(_db.cachedCategories, [
        for (final c in categories)
          CachedCategoriesCompanion.insert(
            id: c.id,
            name: c.name,
            active: c.active,
          ),
      ]);
      b.insertAllOnConflictUpdate(_db.cachedDishes, [
        for (final d in kept)
          CachedDishesCompanion.insert(
            id: d.id,
            name: d.name,
            description: d.description,
            categoryId: d.categoryId,
            price: d.price,
            imageUrl: d.imageUrl,
            available: d.available,
          ),
      ]);
      b.insert(
        _db.syncStates,
        SyncStatesCompanion.insert(
          scope: _scope,
          syncedAtMs: at,
          itemCount: keepIds.length,
        ),
        mode: InsertMode.insertOrReplace,
      );
    });
  });
}
