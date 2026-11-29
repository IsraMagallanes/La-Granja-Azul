import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ítems por página en las listas administrativas.
const defaultPageSize = 20;

/// Una página de resultados ya recortada, con lo necesario para pintar los
/// controles («Mostrando 21-40 de 57»).
class PageSlice<T> {
  const PageSlice({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;

  /// Página mostrada (empieza en 1; ya ajustada al rango real).
  final int page;
  final int pageSize;

  /// Total de resultados (todas las páginas).
  final int total;

  int get pageCount => total == 0 ? 1 : (total + pageSize - 1) ~/ pageSize;
  bool get isEmpty => total == 0;
  bool get hasPrevious => page > 1;
  bool get hasNext => page < pageCount;

  /// Posición (desde 1) del primer y último ítem mostrados; 0 si no hay.
  int get from => total == 0 ? 0 : (page - 1) * pageSize + 1;
  int get to => total == 0 ? 0 : from + items.length - 1;

  /// Recorta [all] a la página [page]. Una página fuera de rango (por ejemplo
  /// tras filtrar o borrar) se lleva a la última que exista.
  static PageSlice<T> of<T>(
    List<T> all,
    int page, {
    int pageSize = defaultPageSize,
  }) {
    final count = all.isEmpty ? 1 : (all.length + pageSize - 1) ~/ pageSize;
    final p = page.clamp(1, count);
    final start = (p - 1) * pageSize;
    return PageSlice(
      items: all.skip(start).take(pageSize).toList(),
      page: p,
      pageSize: pageSize,
      total: all.length,
    );
  }
}

/// Búsqueda, filtro y página de una lista. Se guarda en un proveedor para que
/// sobreviva a abrir y cerrar los diálogos de edición y a cambiar de pantalla.
class ListQuery extends Equatable {
  const ListQuery({this.text = '', this.page = 1, this.filter});

  final String text;
  final int page;

  /// Filtro propio de cada lista (id de categoría, «con receta»…); null = todos.
  final String? filter;

  @override
  List<Object?> get props => [text, page, filter];
}

/// Controlador del estado de una lista. Buscar o filtrar vuelve a la página 1.
class ListQueryController extends Notifier<ListQuery> {
  @override
  ListQuery build() => const ListQuery();

  void search(String text) {
    if (text == state.text) return;
    state = ListQuery(text: text, filter: state.filter);
  }

  void filter(String? value) {
    if (value == state.filter) return;
    state = ListQuery(text: state.text, filter: value);
  }

  void goTo(int page) {
    if (page == state.page) return;
    state = ListQuery(text: state.text, page: page, filter: state.filter);
  }
}
