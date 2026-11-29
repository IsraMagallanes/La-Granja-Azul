import '../../../core/error/app_failure.dart';
import '../../inventory/barcode/barcode_code.dart';
import '../../users/models/app_user.dart';
import '../models/utensil_models.dart';
import '../repositories/utensil_repository.dart';
import '../../../core/l10n/current_l10n.dart';

abstract final class UtensilValidation {
  static const maxQuantity = 1000000;
  static const maxCost =
      10000000; // S/ 100,000.00 por unidad, igual que las reglas

  static String? name(String? v) {
    final t = (v ?? '').trim();
    return t.length < 2 || t.length > 60
        ? currentL10n.msgUtensilEntre2Y60
        : null;
  }

  /// Entero positivo (los utensilios se cuentan por unidades).
  static int? quantity(String? text) {
    final t = (text ?? '').trim();
    if (!RegExp(r'^\d{1,7}$').hasMatch(t)) return null;
    final n = int.parse(t);
    return n >= 1 && n <= maxQuantity ? n : null;
  }

  static String? quantityError(String? text) => quantity(text) == null
      ? currentL10n.msgUtensilNumeroEnteroEntre1(maxQuantity)
      : null;

  /// Código de barras opcional: vacío es válido; si se escribe debe ser un
  /// GTIN-13, EAN-8 o UPC válido (el mismo formato que los insumos).
  static String? barcode(String? v) =>
      (v ?? '').trim().isEmpty ? null : BarcodeCode.validate(v);

  static String? reason(String? v) =>
      (v ?? '').trim().length < 3 || (v ?? '').trim().length > 120
      ? currentL10n.msgInventoryMotivoDe3A
      : null;
}

/// Reglas de los utensilios: alta, edición y registro de movimientos y
/// asignaciones a meseros. Delega en [UtensilRepository].
class UtensilService {
  const UtensilService(this.repository);
  final UtensilRepository repository;

  Never _fail(String message) => throw AppFailure(message);

  bool _isAdmin(AppUser a) =>
      a.role.value == 'admin' || a.role.value == 'superadmin';

  /// Catálogo: solo Admin y Superadmin. [newUnitCost] = centavos; null = sin
  /// cambio de costo (0 al crear = sin costo registrado).
  Future<void> saveUtensil(
    AppUser actor, {
    Utensil? current,
    required String name,
    required int minStock,
    required bool active,
    int? newUnitCost,
    String? barcode,
  }) async {
    if (!_isAdmin(actor)) {
      _fail(currentL10n.msgUtensilSoloLaAdministracionGestiona);
    }
    final error = UtensilValidation.name(name);
    if (error != null) _fail(currentL10n.msgInventoryNombre(error));
    if (minStock < 0 || minStock > UtensilValidation.maxQuantity) {
      _fail(currentL10n.msgInventoryElStockMinimoNo);
    }
    if (newUnitCost != null &&
        (newUnitCost < 0 || newUnitCost > UtensilValidation.maxCost)) {
      _fail(currentL10n.msgInventoryElCostoNoEs);
    }
    final codeError = UtensilValidation.barcode(barcode);
    if (codeError != null) _fail(codeError);
    return repository.saveUtensil(
      actor,
      id: current?.id,
      name: name.trim(),
      minStock: minStock,
      active: current == null ? true : active,
      newUnitCost: newUnitCost,
      // Se guarda el código canónico: un UPC-A y su EAN-13 son el mismo producto.
      barcode: BarcodeCode.normalize(barcode),
    );
  }

  /// Utensilio que tiene [code] (leído o escrito), o null. Compara contra el
  /// catálogo en memoria y, si no está, contra el índice de Firestore.
  Future<Utensil?> findByBarcode(String code, List<Utensil> catalog) async {
    final canonical = BarcodeCode.normalize(code);
    if (canonical == null) return null;
    for (final u in catalog) {
      if (u.barcode == canonical) return u;
    }
    final id = await repository.utensilIdForBarcode(canonical);
    if (id == null) return null;
    for (final u in catalog) {
      if (u.id == id) return u;
    }
    return null;
  }

  /// Registra un movimiento. Mesero: entregas, devoluciones, pérdidas, daños y
  /// deterioros; alta y ajuste solo Admin/Superadmin. Las operaciones sobre un
  /// mesero exigen elegirlo (UID y nombre quedan en el movimiento).
  Future<void> register(
    AppUser actor,
    Utensil utensil,
    UtensilKind kind,
    int quantity,
    String reason, {
    WaiterRef? waiter,
    bool increase = true,
  }) async {
    if (kind.adminOnly && !_isAdmin(actor)) {
      _fail(currentL10n.msgUtensilSoloLaAdministracionRegistra);
    }
    if (!utensil.active) {
      _fail(currentL10n.msgUtensilElUtensilioEstaDesactivado);
    }
    if (quantity < 1 || quantity > UtensilValidation.maxQuantity) {
      _fail(currentL10n.msgInventoryLaCantidadNoEs);
    }
    if (kind.toWaiter && waiter == null) {
      _fail(currentL10n.msgUtensilEligeAlMesero);
    }
    if (!kind.toWaiter && waiter != null) {
      _fail(currentL10n.msgUtensilEsteMovimientoNoSe);
    }
    if (kind.needsReason) {
      final error = UtensilValidation.reason(reason);
      if (error != null) _fail(error);
    } else if (reason.trim().length > 120) {
      _fail(currentL10n.msgUtensilMotivoDe120Caracteres);
    }
    final sign = kind == UtensilKind.ajuste && !increase ? -1 : 1;
    if (kind == UtensilKind.entrega && quantity > utensil.available) {
      _fail(currentL10n.msgUtensilSoloHayDisponibles(utensil.available));
    }
    if (kind == UtensilKind.ajuste &&
        sign < 0 &&
        quantity > utensil.available) {
      _fail(currentL10n.msgUtensilSoloHayDisponibles(utensil.available));
    }
    return repository.registerMovement(
      actor,
      utensilId: utensil.id,
      kind: kind,
      quantity: quantity,
      reason: reason.trim(),
      waiter: waiter,
      sign: sign,
    );
  }
}
