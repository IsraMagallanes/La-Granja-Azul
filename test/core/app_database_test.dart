import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/core/local/app_database.dart';

CachedCategoriesCompanion _cat(String id, [String name = 'Entradas']) =>
    CachedCategoriesCompanion.insert(id: id, name: name, active: true);

CachedDishesCompanion _dish(
  String id,
  String categoryId, {
  double price = 10,
}) => CachedDishesCompanion.insert(
  id: id,
  name: 'Plato $id',
  description: 'Descripción',
  categoryId: categoryId,
  price: price,
  imageUrl: '',
  available: true,
);

Future<int> _userVersion(AppDatabase db) async =>
    (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
      'user_version',
    );

void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('granja_sqlite_');
    file = File('${dir.path}/granja.sqlite');
  });
  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  group('SQLite nativo en esta plataforma (${Platform.operatingSystem})', () {
    test('la biblioteca SQLite está disponible', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final row = await db
          .customSelect('SELECT sqlite_version() AS v')
          .getSingle();
      expect(row.read<String>('v'), isNotEmpty);
    });
  });

  group('creación', () {
    test('crea las tablas, el índice y la versión del esquema', () async {
      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final objects = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type IN ('table','index')",
          )
          .get();
      final names = {for (final o in objects) o.read<String>('name')};
      expect(
        names,
        containsAll([
          'cached_categories',
          'cached_dishes',
          'sync_states',
          'idx_cached_dishes_category',
        ]),
      );
      expect(await _userVersion(db), AppDatabase.currentSchemaVersion);
      expect(file.existsSync(), isTrue);
    });

    test('activa las claves foráneas en cada conexión', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(row.read<int>('foreign_keys'), 1);
    });
  });

  group('inserción, consulta, actualización y borrado', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('inserta y consulta un plato con su categoría', () async {
      await db.into(db.cachedCategories).insert(_cat('c1'));
      await db.into(db.cachedDishes).insert(_dish('d1', 'c1', price: 12.5));
      final dishes = await db.select(db.cachedDishes).get();
      expect(dishes, hasLength(1));
      expect(dishes.single.price, 12.5);
      expect(dishes.single.categoryId, 'c1');
    });

    test('actualiza por clave primaria sin duplicar filas', () async {
      await db.into(db.cachedCategories).insert(_cat('c1'));
      await db.into(db.cachedDishes).insert(_dish('d1', 'c1', price: 10));
      await db
          .into(db.cachedDishes)
          .insertOnConflictUpdate(_dish('d1', 'c1', price: 15));
      final dishes = await db.select(db.cachedDishes).get();
      expect(dishes, hasLength(1));
      expect(dishes.single.price, 15);
    });

    test('rechaza un id repetido con un insert simple', () async {
      await db.into(db.cachedCategories).insert(_cat('c1'));
      await expectLater(
        db.into(db.cachedCategories).insert(_cat('c1')),
        throwsA(isA<Exception>()),
      );
    });

    test('rechaza un plato de una categoría que no existe', () async {
      await expectLater(
        db.into(db.cachedDishes).insert(_dish('d1', 'no-existe')),
        throwsA(isA<Exception>()),
      );
    });

    test('al borrar una categoría se borran sus platos', () async {
      await db.into(db.cachedCategories).insert(_cat('c1'));
      await db.into(db.cachedCategories).insert(_cat('c2', 'Fondos'));
      await db.into(db.cachedDishes).insert(_dish('d1', 'c1'));
      await db.into(db.cachedDishes).insert(_dish('d2', 'c2'));
      await (db.delete(
        db.cachedCategories,
      )..where((c) => c.id.equals('c1'))).go();
      final left = await db.select(db.cachedDishes).get();
      expect([for (final d in left) d.id], ['d2']);
    });

    test('una transacción fallida no deja datos a medias', () async {
      await expectLater(
        db.transaction(() async {
          await db.into(db.cachedCategories).insert(_cat('c1'));
          await db.into(db.cachedDishes).insert(_dish('d1', 'no-existe'));
        }),
        throwsA(isA<Exception>()),
      );
      expect(await db.select(db.cachedCategories).get(), isEmpty);
    });
  });

  group('persistencia al cerrar y abrir', () {
    test('los datos sobreviven a cerrar y volver a abrir el archivo', () async {
      var db = AppDatabase(NativeDatabase(file));
      await db.into(db.cachedCategories).insert(_cat('c1'));
      await db.into(db.cachedDishes).insert(_dish('d1', 'c1', price: 9.9));
      await db.close();

      db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final dishes = await db.select(db.cachedDishes).get();
      expect(dishes.single.id, 'd1');
      expect(dishes.single.price, 9.9);
      expect(await _userVersion(db), AppDatabase.currentSchemaVersion);
    });
  });

  group('migraciones', () {
    Future<void> seedV1() async {
      final db = AppDatabase(NativeDatabase(file));
      await db.into(db.cachedCategories).insert(_cat('c1'));
      await db.into(db.cachedDishes).insert(_dish('d1', 'c1'));
      await db.close();
    }

    test(
      'de la versión 1 a la 2 ejecuta el paso y conserva los datos',
      () async {
        await seedV1();
        final ran = <int>[];
        final db = AppDatabase(
          NativeDatabase(file),
          version: 2,
          migrationSteps: {
            2: (m, db) async {
              ran.add(2);
              await db.customStatement(
                'ALTER TABLE cached_dishes ADD COLUMN note TEXT',
              );
            },
          },
        );
        addTearDown(db.close);

        expect((await db.select(db.cachedDishes).get()).single.id, 'd1');
        expect(ran, [2]);
        expect(await _userVersion(db), 2);
        final cols = await db
            .customSelect('PRAGMA table_info(cached_dishes)')
            .get();
        expect(cols.map((c) => c.read<String>('name')), contains('note'));
      },
    );

    test('salta varias versiones ejecutando los pasos en orden', () async {
      await seedV1();
      final ran = <int>[];
      MigrationStep step(int v) => (m, db) async {
        ran.add(v);
      };
      final db = AppDatabase(
        NativeDatabase(file),
        version: 4,
        migrationSteps: {2: step(2), 3: step(3), 4: step(4)},
      );
      addTearDown(db.close);
      await db.select(db.cachedDishes).get();
      expect(ran, [2, 3, 4]);
      expect(await _userVersion(db), 4);
    });

    test('si falta un paso la migración falla y conserva la versión', () async {
      await seedV1();
      final db = AppDatabase(
        NativeDatabase(file),
        version: 3,
        migrationSteps: {3: (m, db) async {}},
      );
      await expectLater(db.select(db.cachedDishes).get(), throwsA(anything));
      await db.close();

      final back = AppDatabase(NativeDatabase(file));
      addTearDown(back.close);
      expect(await _userVersion(back), 1);
      expect((await back.select(back.cachedDishes).get()).single.id, 'd1');
    });

    test('una base nueva se crea directamente en la versión actual', () async {
      final db = AppDatabase(
        NativeDatabase(file),
        version: 2,
        migrationSteps: {2: (m, db) async => fail('no debe migrar')},
      );
      addTearDown(db.close);
      await db.select(db.cachedDishes).get();
      expect(await _userVersion(db), 2);
    });
  });
}
