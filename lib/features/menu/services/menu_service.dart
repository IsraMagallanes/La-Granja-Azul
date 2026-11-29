import 'dart:math';

import '../../../core/error/app_failure.dart';
import '../models/dish.dart';
import '../models/menu_category.dart';
import '../repositories/menu_repository.dart';
import '../../../core/l10n/current_l10n.dart';

abstract final class MenuValidation {
  static String? requiredText(String? value, {int max = 120}) =>
      value == null || value.trim().isEmpty
      ? currentL10n.msgMenuEsteCampoEsObligatorio
      : value.trim().length > max
      ? currentL10n.msgMenuMaximoCaracteres(max)
      : null;
  static double? parsePrice(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));
  static String? price(String? value) {
    final number = parsePrice(value ?? '');
    return number == null || !number.isFinite || number <= 0 || number > 1000000
        ? currentL10n.msgMenuIngresaUnPrecioMayor
        : null;
  }

  /// La URL es opcional (el plato puede tener solo foto): vacía es válida.
  static String? optionalImageUrl(String? value) =>
      value == null || value.trim().isEmpty ? null : imageUrl(value);

  static String? imageUrl(String? value) {
    final uri = Uri.tryParse(value?.trim() ?? '');
    return uri == null ||
            uri.scheme != 'https' ||
            uri.host.isEmpty ||
            value!.trim().length > 2048
        ? currentL10n.msgMenuIngresaUnaUrlHttps
        : null;
  }
}

/// Reglas de la carta: valida categorías y platos antes de guardarlos en
/// [MenuRepository].
class MenuService {
  const MenuService(this._repository);
  final MenuRepository _repository;

  /// Id para un plato nuevo, generado en el cliente (como `doc().id`): la foto
  /// necesita conocerlo antes de que el plato exista.
  static String newDishId() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();
    return String.fromCharCodes(
      List.generate(20, (_) => chars.codeUnitAt(random.nextInt(chars.length))),
    );
  }

  Future<void> saveCategory(MenuCategory category) {
    final error = MenuValidation.requiredText(category.name);
    if (error != null) throw AppFailure(error);
    return _repository.saveCategory(
      MenuCategory(
        id: category.id,
        name: category.name.trim(),
        active: category.active,
      ),
    );
  }

  Future<void> saveDish(Dish dish) {
    final error =
        MenuValidation.requiredText(dish.name) ??
        MenuValidation.requiredText(dish.description, max: 2000) ??
        MenuValidation.requiredText(dish.categoryId, max: 1500) ??
        MenuValidation.price(dish.price.toString()) ??
        MenuValidation.optionalImageUrl(dish.imageUrl);
    if (error != null) throw AppFailure(error);
    return _repository.saveDish(
      Dish(
        id: dish.id,
        name: dish.name.trim(),
        description: dish.description.trim(),
        categoryId: dish.categoryId,
        price: dish.price,
        imageUrl: dish.imageUrl.trim(),
        available: dish.available,
      ),
    );
  }
}
