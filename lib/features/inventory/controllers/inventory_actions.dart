import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_failure.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../models/inventory_models.dart';
import 'inventory_providers.dart';
import '../../../core/l10n/current_l10n.dart';

/// ViewModel de las acciones de escritura del inventario (patrón MVVM).
///
/// Los diálogos solo recogen y validan lo que el usuario escribe y llaman a
/// estos métodos; aquí se resuelve quién actúa y se coordinan el servicio, el
/// repositorio y la invalidación de los proveedores afectados. Las reglas de
/// negocio siguen en [InventoryService].
class InventoryActions {
  InventoryActions(this._ref);

  final Ref _ref;

  String _actorUid() {
    final session = _ref.read(sessionProvider).value;
    if (session is! Authenticated) {
      throw AppFailure(currentL10n.msgInventoryTuSesionYaNo);
    }
    return session.user.uid;
  }

  Future<void> createPurchase(
    Supplier? supplier,
    List<PurchaseLine> lines,
  ) async {
    final actorUid = _actorUid();
    await _ref
        .read(inventoryServiceProvider)
        .createPurchase(supplier, lines, actorUid: actorUid);
  }

  Future<void> saveRecipe(
    String dishId,
    List<RecipeIngredient> ingredients,
  ) async {
    final actorUid = _actorUid();
    await _ref
        .read(inventoryServiceProvider)
        .saveRecipe(dishId, ingredients, actorUid: actorUid);
  }

  Future<void> createSupply(
    String name,
    SupplyUnit unit,
    int minStock, {
    SupplyBarcodeData? barcode,
    Uint8List? photo,
  }) => _ref
      .read(inventoryServiceProvider)
      .createSupply(name, unit, minStock, barcode: barcode, photo: photo);

  /// Edita el insumo y, si [photoChanged], guarda o quita su foto (`null` la
  /// quita) y refresca la foto mostrada.
  Future<void> editSupply(
    Supply supply, {
    required String name,
    required int minStock,
    required bool active,
    bool photoChanged = false,
    Uint8List? photo,
  }) async {
    await _ref
        .read(inventoryServiceProvider)
        .editSupply(supply, name: name, minStock: minStock, active: active);
    if (!photoChanged) return;
    final repo = _ref.read(inventoryRepositoryProvider);
    if (photo == null) {
      await repo.removeSupplyPhoto(supply.id);
    } else {
      await repo.saveSupplyPhoto(supply.id, photo);
    }
    _ref.invalidate(supplyPhotoProvider(supply.id));
  }
}

final inventoryActionsProvider = Provider<InventoryActions>(
  InventoryActions.new,
);
