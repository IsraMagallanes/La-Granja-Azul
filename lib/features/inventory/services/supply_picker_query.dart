import '../models/inventory_models.dart';
import '../../../core/l10n/current_l10n.dart';

enum SupplyStockFilter {
  all,
  inStock,
  low,
  out;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    all => currentL10n.enumSupplyStockFilterAll,
    inStock => currentL10n.enumSupplyStockFilterInStock,
    low => currentL10n.enumSupplyStockFilterLow,
    out => currentL10n.enumSupplyStockFilterOut,
  };

  bool matches(Supply s) => switch (this) {
    all => true,
    inStock => !s.isOut,
    low => s.isLow && !s.isOut,
    out => s.isOut,
  };
}

/// Una página del selector de insumos (índice base 0).
class SupplyPage {
  const SupplyPage(this.items, this.page, this.totalPages, this.totalItems);
  final List<Supply> items;
  final int page;
  final int totalPages;
  final int totalItems;
  bool get hasPrevious => page > 0;
  bool get hasNext => page < totalPages - 1;
}

/// Búsqueda, filtro y paginación del selector de insumos de una receta. Solo
/// ofrece insumos activos; no toca stock ni Firestore.
abstract final class SupplyPickerQuery {
  static const pageSize = 20;

  static SupplyPage page(
    List<Supply> supplies, {
    String text = '',
    SupplyStockFilter filter = SupplyStockFilter.all,
    int page = 0,
  }) {
    final q = text.trim().toLowerCase();
    final found = [
      for (final s in supplies)
        if (s.active && filter.matches(s) && s.name.toLowerCase().contains(q))
          s,
    ];
    final pages = found.isEmpty ? 1 : (found.length / pageSize).ceil();
    final current = page.clamp(0, pages - 1);
    return SupplyPage(
      found.skip(current * pageSize).take(pageSize).toList(),
      current,
      pages,
      found.length,
    );
  }
}
