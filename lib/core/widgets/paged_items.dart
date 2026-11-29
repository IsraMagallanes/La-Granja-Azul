import 'package:flutter/material.dart';

import '../paging/paging.dart';
import 'pagination_bar.dart';

/// Muestra [items] de [defaultPageSize] en [defaultPageSize] con [PaginationBar]
/// debajo. Devuelve una columna de filas más los controles, para usarla como un
/// hijo más de la lista de la pantalla.
///
/// [resetKey] identifica la búsqueda o el filtro vigente: al cambiar, vuelve a la
/// página 1. Si la lista se acorta (por ejemplo al eliminar), la página se ajusta
/// sola a la última que exista.
class PagedItems<T> extends StatefulWidget {
  const PagedItems({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.resetKey,
    this.pageSize = defaultPageSize,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Object? resetKey;
  final int pageSize;

  @override
  State<PagedItems<T>> createState() => _PagedItemsState<T>();
}

class _PagedItemsState<T> extends State<PagedItems<T>> {
  int _page = 1;

  @override
  void didUpdateWidget(PagedItems<T> old) {
    super.didUpdateWidget(old);
    if (old.resetKey != widget.resetKey) _page = 1;
  }

  @override
  Widget build(BuildContext context) {
    final slice = PageSlice.of(widget.items, _page, pageSize: widget.pageSize);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in slice.items) widget.itemBuilder(context, item),
        PaginationBar(slice: slice, onPage: (p) => setState(() => _page = p)),
      ],
    );
  }
}
