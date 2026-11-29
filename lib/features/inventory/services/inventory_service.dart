import 'dart:typed_data';

import '../../../core/error/app_failure.dart';
import '../barcode/barcode_code.dart';
import '../models/inventory_models.dart';
import '../repositories/inventory_repository.dart';
import '../../../core/l10n/current_l10n.dart';

abstract final class InventoryValidation {
  static const maxCost =
      10000000; // S/ 100,000.00 por unidad, igual que las reglas
  // Máximo por compra: con 5 líneas la recepción usa ≈ 18 de los 20 accesos
  // que Firestore permite por lote (ver docs/LIMITES_FIRESTORE.md).
  static const maxLines = 5;
  static const maxIngredients = 30;

  static String? name(String? v, {int min = 2, int max = 60}) {
    final t = (v ?? '').trim();
    return t.length < min || t.length > max
        ? currentL10n.msgInventoryEntreYCaracteres(min, max)
        : null;
  }

  static String? ruc(String? v) {
    final t = (v ?? '').trim();
    return t.isEmpty || RegExp(r'^\d{11}$').hasMatch(t)
        ? null
        : currentL10n.msgInventoryElRucTiene11;
  }

  static String? reason(String? v) =>
      (v ?? '').trim().length < 3 || (v ?? '').trim().length > 120
      ? currentL10n.msgInventoryMotivoDe3A
      : null;
}

/// Reglas del inventario: insumos, costos, movimientos de stock, proveedores,
/// compras y recetas. Valida y delega la persistencia en [InventoryRepository].
class InventoryService {
  const InventoryService(this.repository);
  final InventoryRepository repository;

  Never _fail(String message) => throw AppFailure(message);

  Future<void> createSupply(
    String name,
    SupplyUnit unit,
    int minStock, {
    SupplyBarcodeData? barcode,
    Uint8List? photo,
  }) async {
    final error = InventoryValidation.name(name);
    if (error != null) _fail(currentL10n.msgInventoryNombre(error));
    _checkMin(minStock);
    if (barcode != null &&
        BarcodeCode.normalize(barcode.code) != barcode.code) {
      _fail(currentL10n.msgInventoryElCodigoDeBarras);
    }
    return repository.createSupply(
      name.trim(),
      unit,
      minStock,
      barcode: barcode,
      photo: photo,
    );
  }

  Future<void> editSupply(
    Supply supply, {
    required String name,
    required int minStock,
    required bool active,
  }) async {
    final error = InventoryValidation.name(name);
    if (error != null) _fail(currentL10n.msgInventoryNombre(error));
    _checkMin(minStock);
    return repository.editSupply(
      supply.id,
      name: name.trim(),
      minStock: minStock,
      active: active,
    );
  }

  void _checkMin(int minStock) {
    if (minStock < 0 || minStock > Qty.max) {
      _fail(currentL10n.msgInventoryElStockMinimoNo);
    }
  }

  /// Costo de un insumo (centavos por unidad entera). Solo la administración.
  Future<void> setSupplyCost(
    Supply supply,
    int unitCost, {
    required String actorUid,
  }) async {
    if (unitCost < 0 || unitCost > InventoryValidation.maxCost) {
      _fail(currentL10n.msgInventoryElCostoNoEs);
    }
    return repository.setSupplyCost(supply.id, unitCost, actorUid: actorUid);
  }

  /// [quantity] siempre positiva: el tipo decide el signo. En un ajuste, el
  /// signo lo da [increase].
  Future<void> moveStock(
    Supply supply,
    MovementKind kind,
    int quantity,
    String reason, {
    bool increase = true,
    required String actorUid,
  }) async {
    if (kind == MovementKind.compra) {
      _fail(currentL10n.msgInventoryLasComprasSeRegistran);
    }
    if (quantity <= 0 || quantity > Qty.max) {
      _fail(currentL10n.msgInventoryLaCantidadNoEs);
    }
    if (!supply.active) _fail(currentL10n.msgInventoryElInsumoEstaDesactivado);
    final error = InventoryValidation.reason(reason);
    if (error != null) _fail(error);
    final sign = kind == MovementKind.ajuste ? (increase ? 1 : -1) : kind.sign;
    final delta = sign * quantity;
    if (supply.stock + delta < 0) {
      _fail(currentL10n.msgInventoryNoHayStockSuficiente2(supply.stockLabel));
    }
    if (supply.stock + delta > Qty.max) {
      _fail(currentL10n.msgInventoryElStockResultanteEs);
    }
    return repository.moveStock(
      supply.id,
      kind,
      delta,
      reason.trim(),
      actorUid: actorUid,
    );
  }

  Future<void> saveSupplier(
    Supplier? current, {
    required String name,
    required String ruc,
    required String phone,
    required String contact,
    required bool active,
  }) async {
    final error =
        InventoryValidation.name(name, max: 80) ?? InventoryValidation.ruc(ruc);
    if (error != null) _fail(error);
    if (phone.trim().length > 20 || contact.trim().length > 80) {
      _fail(currentL10n.msgInventoryTelefono20OContacto);
    }
    return repository.saveSupplier(
      current?.id,
      name: name.trim(),
      ruc: ruc.trim(),
      phone: phone.trim(),
      contact: contact.trim(),
      active: active,
    );
  }

  Future<void> createPurchase(
    Supplier? supplier,
    List<PurchaseLine> lines, {
    required String actorUid,
  }) async {
    if (supplier == null || !supplier.active) {
      _fail(currentL10n.msgInventoryEligeUnProveedorActivo);
    }
    if (lines.isEmpty) _fail(currentL10n.msgInventoryAgregaAlMenosUn);
    if (lines.length > InventoryValidation.maxLines) {
      _fail(
        currentL10n.msgInventoryUnaCompraAdmiteHasta(
          InventoryValidation.maxLines,
        ),
      );
    }
    if (lines.map((l) => l.supplyId).toSet().length != lines.length) {
      _fail(currentL10n.msgInventoryUnInsumoSoloPuede2);
    }
    for (final l in lines) {
      if (l.qty <= 0 || l.qty > Qty.max) {
        _fail(currentL10n.msgInventoryCantidadNoValidaEn(l.name));
      }
      if (l.unitCost < 0 || l.unitCost > InventoryValidation.maxCost) {
        _fail(currentL10n.msgInventoryCostoNoValidoEn(l.name));
      }
    }
    return repository.createPurchase(supplier, lines, actorUid: actorUid);
  }

  /// Quien creó la compra no la recibe, salvo Admin y Superadmin ([isAdmin]).
  Future<void> receivePurchase(
    Purchase purchase, {
    required String actorUid,
    bool isAdmin = false,
  }) async {
    if (purchase.status != PurchaseStatus.pendiente) {
      _fail(currentL10n.msgInventoryEstaCompraYaNo);
    }
    if (purchase.invalidLines > 0) {
      _fail(currentL10n.msgInventoryLaCompraTieneLineas);
    }
    if (!isAdmin && purchase.createdBy == actorUid) {
      _fail(currentL10n.msgInventoryLaCompraDebeRecibirla);
    }
    return repository.receivePurchase(purchase.id, actorUid: actorUid);
  }

  Future<void> cancelPurchase(
    Purchase purchase,
    String reason, {
    required String actorUid,
  }) async {
    if (purchase.status != PurchaseStatus.pendiente) {
      _fail(currentL10n.msgInventoryEstaCompraYaNo);
    }
    final error = InventoryValidation.reason(reason);
    if (error != null) _fail(error);
    return repository.cancelPurchase(
      purchase.id,
      reason.trim(),
      actorUid: actorUid,
    );
  }

  Future<void> saveRecipe(
    String dishId,
    List<RecipeIngredient> ingredients, {
    required String actorUid,
  }) async {
    if (ingredients.length > InventoryValidation.maxIngredients) {
      _fail(
        currentL10n.msgInventoryUnaRecetaAdmiteHasta(
          InventoryValidation.maxIngredients,
        ),
      );
    }
    if (ingredients.map((i) => i.supplyId).toSet().length !=
        ingredients.length) {
      _fail(currentL10n.msgInventoryUnInsumoSoloPuede);
    }
    if (ingredients.any((i) => i.qty <= 0 || i.qty > Qty.max)) {
      _fail(currentL10n.msgInventoryTodasLasCantidadesDeben);
    }
    return repository.saveRecipe(dishId, ingredients, actorUid: actorUid);
  }
}
