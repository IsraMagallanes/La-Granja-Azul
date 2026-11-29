import '../../../core/config/firestore_paths.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/l10n/current_l10n.dart';
import '../../audit/models/audit_entry.dart';
import '../../inventory/models/inventory_models.dart';
import '../../menu/models/dish.dart';
import '../../menu/models/menu_category.dart';
import '../../roles/models/user_role.dart';
import '../../tables/models/restaurant_table.dart';
import '../../users/models/app_user.dart';
import '../../utensils/models/utensil_models.dart';
import '../models/removal_models.dart';
import '../repositories/removal_repository.dart';

/// Eliminación de registros maestros (categorías, platos, mesas, insumos,
/// proveedores, compras, recetas y utensilios).
///
/// - Sin historial relacionado: se borra de verdad (con sus índices y fotos).
/// - Con historial (pedidos, movimientos, compras…): eliminación **lógica**; el
///   registro se oculta de listas y selectores y el historial se conserva.
/// - Solo Superadmin y Admin: se valida aquí y de nuevo en las reglas de
///   Firestore, no solo ocultando el botón.
/// - Cada eliminación deja su registro de auditoría en el mismo lote.
class RecordRemovalService {
  RecordRemovalService(this._repository);
  final RemovalRepository _repository;

  /// Quién puede eliminar. La interfaz usa lo mismo para mostrar el botón.
  static bool canRemove(AppUser? user) =>
      user != null &&
      (user.role == UserRole.admin || user.role == UserRole.superadmin);

  void _guard(AppUser actor) {
    if (!canRemove(actor)) throw AppFailure(currentL10n.removalSoloAdmin);
  }

  Future<RemovalResult> _run(
    AppUser actor, {
    required String name,
    required String collection,
    required String id,
    required String action,
    required bool logical,
    List<RemovalExtra> extras = const [],
  }) async {
    await _repository.remove(
      actor,
      RemovalRequest(
        collection: collection,
        id: id,
        action: action,
        logical: logical,
        extras: logical ? const [] : extras,
      ),
    );
    return RemovalResult(name: name, logical: logical);
  }

  /// [activeDishes]: platos NO eliminados de la categoría. Con alguno, no se
  /// elimina. Si solo quedan platos eliminados lógicamente, la categoría también
  /// se elimina de forma lógica; sin ningún plato, de forma física.
  Future<RemovalResult> removeCategory(
    AppUser actor,
    MenuCategory category, {
    required int activeDishes,
  }) async {
    _guard(actor);
    if (activeDishes > 0) {
      throw AppFailure(
        currentL10n.removalCategoriaConPlatos(category.name, activeDishes),
      );
    }
    final everHadDishes = await _repository.hasReferences(
      FirestorePaths.carta,
      'categoriaId',
      category.id,
    );
    return _run(
      actor,
      name: category.name,
      collection: FirestorePaths.categorias,
      id: category.id,
      action: AuditAction.eliminarCategoria,
      logical: everHadDishes,
    );
  }

  /// Un plato siempre se elimina de forma lógica: los pedidos lo referencian por
  /// id dentro de cada pedido y no hay forma de comprobar que ninguno lo use sin
  /// leerlos todos. Así el historial de ventas queda intacto.
  Future<RemovalResult> removeDish(AppUser actor, Dish dish) async {
    _guard(actor);
    return _run(
      actor,
      name: dish.name,
      collection: FirestorePaths.carta,
      id: dish.id,
      action: AuditAction.eliminarPlato,
      logical: true,
    );
  }

  /// Una mesa ocupada o unida no se elimina. Con pedidos o reservaciones en su
  /// historial se elimina de forma lógica.
  Future<RemovalResult> removeTable(
    AppUser actor,
    RestaurantTable table,
  ) async {
    _guard(actor);
    if (table.occupied) {
      throw AppFailure(currentL10n.removalMesaOcupada(table.id));
    }
    if (table.inGroup) {
      throw AppFailure(currentL10n.removalMesaUnida(table.id));
    }
    final history =
        await _repository.hasReferences(
          FirestorePaths.pedidos,
          'mesaId',
          table.id,
        ) ||
        await _repository.hasReferences(
          FirestorePaths.reservaciones,
          'mesaId',
          table.id,
        );
    return _run(
      actor,
      name: currentL10n.tableMesa(table.id),
      collection: FirestorePaths.mesas,
      id: table.id,
      action: AuditAction.eliminarMesa,
      logical: history,
    );
  }

  /// [usedInRecipes] y [inPurchases] las calcula quien llama con lo ya cargado
  /// (recetas y compras en memoria); los movimientos se consultan aquí.
  Future<RemovalResult> removeSupply(
    AppUser actor,
    Supply supply, {
    required bool usedInRecipes,
    required bool inPurchases,
  }) async {
    _guard(actor);
    final history =
        usedInRecipes ||
        inPurchases ||
        await _repository.hasReferences(
          FirestorePaths.movimientosInventario,
          'insumoId',
          supply.id,
        );
    return _run(
      actor,
      name: supply.name,
      collection: FirestorePaths.insumos,
      id: supply.id,
      action: AuditAction.eliminarInsumo,
      logical: history,
      extras: [
        RemovalExtra('insumoFotos', supply.id),
        RemovalExtra(FirestorePaths.costosInsumos, supply.id),
        if (supply.barcode != null)
          RemovalExtra('codigosBarras', supply.barcode!),
      ],
    );
  }

  Future<RemovalResult> removeSupplier(AppUser actor, Supplier supplier) async {
    _guard(actor);
    final history = await _repository.hasReferences(
      'compras',
      'proveedorId',
      supplier.id,
    );
    return _run(
      actor,
      name: supplier.name,
      collection: 'proveedores',
      id: supplier.id,
      action: AuditAction.eliminarProveedor,
      logical: history,
    );
  }

  /// Una compra pendiente no tiene movimientos ni costos: se borra. Una recibida
  /// o cancelada es historial: eliminación lógica.
  Future<RemovalResult> removePurchase(AppUser actor, Purchase purchase) async {
    _guard(actor);
    return _run(
      actor,
      name: purchase.supplierName,
      collection: 'compras',
      id: purchase.id,
      action: AuditAction.eliminarCompra,
      logical: purchase.status != PurchaseStatus.pendiente,
    );
  }

  /// Nada depende de una receta (los descuentos pasados guardan sus cantidades):
  /// siempre se borra.
  Future<RemovalResult> removeRecipe(
    AppUser actor, {
    required String dishId,
    required String dishName,
  }) async {
    _guard(actor);
    return _run(
      actor,
      name: dishName,
      collection: FirestorePaths.recetas,
      id: dishId,
      action: AuditAction.eliminarReceta,
      logical: false,
    );
  }

  Future<RemovalResult> removeUtensil(AppUser actor, Utensil utensil) async {
    _guard(actor);
    final history =
        await _repository.hasReferences(
          FirestorePaths.movimientosUtensilios,
          'utensilioId',
          utensil.id,
        ) ||
        await _repository.hasReferences(
          FirestorePaths.asignacionesUtensilios,
          'utensilioId',
          utensil.id,
        );
    return _run(
      actor,
      name: utensil.name,
      collection: FirestorePaths.utensilios,
      id: utensil.id,
      action: AuditAction.eliminarUtensilio,
      logical: history,
      extras: [
        for (var v = 1; v <= utensil.costVersion; v++)
          RemovalExtra(FirestorePaths.costosUtensilios, '${utensil.id}_$v'),
        if (utensil.barcode != null)
          RemovalExtra('codigosBarrasUtensilios', utensil.barcode!),
      ],
    );
  }
}
