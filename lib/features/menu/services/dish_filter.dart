import '../../../core/text/text_fold.dart';
import '../models/dish.dart';

/// Platos cuyo nombre contiene [text] (sin distinguir mayúsculas ni tildes) y,
/// si se indica, que son de la categoría [categoryId]. Lo usan la
/// administración de la carta y las recetas, para no duplicar la lógica.
List<Dish> filterDishes(
  Iterable<Dish> dishes, {
  String text = '',
  String? categoryId,
}) {
  final needle = foldText(text);
  return [
    for (final d in dishes)
      if ((categoryId == null || d.categoryId == categoryId) &&
          (needle.isEmpty || foldText(d.name).contains(needle)))
        d,
  ];
}
