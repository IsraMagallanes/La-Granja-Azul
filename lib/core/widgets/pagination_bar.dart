import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../paging/paging.dart';
import '../theme/app_colors.dart';

/// Paginación en una sola fila compacta: «Mostrando 21-40 de 41» a la izquierda
/// y `<  2 / 3  >` a la derecha. Con una sola página solo queda el resumen; sin
/// resultados no muestra nada.
///
/// Los botones fijan su propio tamaño (`fixedSize`): así no heredan el
/// `minimumSize` de los botones del tema ni se estiran a lo ancho.
class PaginationBar extends StatelessWidget {
  const PaginationBar({super.key, required this.slice, required this.onPage});

  final PageSlice<Object?> slice;
  final ValueChanged<int> onPage;

  static const _buttonStyle = ButtonStyle(
    fixedSize: WidgetStatePropertyAll(Size(40, 40)),
    minimumSize: WidgetStatePropertyAll(Size(40, 40)),
    padding: WidgetStatePropertyAll(EdgeInsets.zero),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );

  @override
  Widget build(BuildContext context) {
    if (slice.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final summary = Text(
      l.pagingMostrando(slice.from, slice.to, slice.total),
      key: const ValueKey('paging-summary'),
      style: TextStyle(color: AppColors.inkMuted),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Expanded(child: summary),
          if (slice.pageCount > 1)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: const ValueKey('paging-prev'),
                  style: _buttonStyle,
                  tooltip: l.pagingAnterior,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: slice.hasPrevious
                      ? () => onPage(slice.page - 1)
                      : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '${slice.page} / ${slice.pageCount}',
                    key: const ValueKey('paging-position'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  key: const ValueKey('paging-next'),
                  style: _buttonStyle,
                  tooltip: l.pagingSiguiente,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: slice.hasNext
                      ? () => onPage(slice.page + 1)
                      : null,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
