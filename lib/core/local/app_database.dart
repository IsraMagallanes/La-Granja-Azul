import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Categorías de la carta guardadas localmente (copia de Firestore).
@DataClassName('CategoryRow')
class CachedCategories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get active => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Platos de la carta guardados localmente. Pertenecen a una categoría: si la
/// categoría desaparece de la caché, sus platos desaparecen con ella.
@DataClassName('DishRow')
@TableIndex(name: 'idx_cached_dishes_category', columns: {#categoryId})
class CachedDishes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get categoryId =>
      text().references(CachedCategories, #id, onDelete: KeyAction.cascade)();
  RealColumn get price => real()();
  TextColumn get imageUrl => text()();
  BoolColumn get available => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cuándo se sincronizó cada conjunto de datos con Firestore. Una fila por
/// `scope` (hoy solo `menu`); permite saber si la caché está desactualizada y
/// rechazar escrituras más antiguas que lo ya guardado.
@DataClassName('SyncStateRow')
class SyncStates extends Table {
  TextColumn get scope => text()();
  IntColumn get syncedAtMs => integer()();
  IntColumn get itemCount => integer()();

  @override
  Set<Column> get primaryKey => {scope};
}

/// Un paso de migración: lleva la base de la versión anterior a la que lo
/// registra.
typedef MigrationStep = Future<void> Function(Migrator m, AppDatabase db);

/// Base SQLite local de la app (Drift). Firestore sigue siendo la fuente de
/// verdad; esta base solo guarda copias de lectura para trabajar sin conexión.
///
/// **Migraciones:** [schemaVersion] sube en 1 por cada cambio de esquema y se
/// añade el paso correspondiente en [migrationSteps]. `onUpgrade` ejecuta, en
/// orden, todos los pasos entre la versión guardada y la actual, dentro de la
/// transacción de Drift. [migrationSteps] y [version] son parámetros para poder
/// probar el mecanismo; en la app se usan los valores por defecto.
@DriftDatabase(tables: [CachedCategories, CachedDishes, SyncStates])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e, {int? version, Map<int, MigrationStep>? migrationSteps})
    : _version = version ?? currentSchemaVersion,
      _steps = migrationSteps ?? steps;

  /// Versión actual del esquema.
  static const currentSchemaVersion = 1;

  /// Pasos de migración por versión de destino (vacío mientras solo existe la 1).
  static final Map<int, MigrationStep> steps = {};

  final int _version;
  final Map<int, MigrationStep> _steps;

  @override
  int get schemaVersion => _version;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      for (var v = from + 1; v <= to; v++) {
        final step = _steps[v];
        if (step == null) {
          throw StateError('Falta el paso de migración a la versión $v.');
        }
        await step(m, this);
      }
    },
    beforeOpen: (details) async {
      // SQLite no aplica las claves foráneas salvo que se pida en cada conexión.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
