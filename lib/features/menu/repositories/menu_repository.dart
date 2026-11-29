import '../models/dish.dart';
import '../models/menu_category.dart';

/// Contrato de acceso a datos de la carta (categorías y platos).
/// Lo implementa [FirestoreMenuRepository].
abstract interface class MenuRepository {
  Stream<List<MenuCategory>> watchCategories();
  Stream<List<Dish>> watchDishes();
  Future<void> saveCategory(MenuCategory category);
  Future<void> saveDish(Dish dish);
}
