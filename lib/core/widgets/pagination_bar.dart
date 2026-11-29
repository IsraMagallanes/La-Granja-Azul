import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../paging/paging.dart';
import '../theme/app_colors.dart';

/// Controles de paginación: anterior, números de página, siguiente y «Mostrando
/// 21-40 de 57». Con una sola página solo muestra el resumen; sin resultados
/// no muestra nada.
class PaginationBar extends StatelessWidget {
  const PaginationBar({super.key, required this.slice, required this.onPage});

  final PageSlice<Object?> slice;
  final ValueChanged<int> onPage;

  /// Números a mostrar: siempre la primera, la última y la vecindad de la
  /// actual; `null` marca un salto («…»).
  static List<int?> numbers(int page, int count) {
    if (count <= 7) return [for (var i = 1; i <= count; i++) i];
    final shown = <int>{1, count, page - 1, page, page + 1};
    if (page <= 3) shown.addAll([2, 3, 4]);
    if (page >= count - 2) shown.addAll([count - 3, count - 2, count - 1]);
    final sorted = shown.where((n) => n >= 1 && n <= count).toList()..sort();
    final out = <int?>[];
    for (final (i, n) in sorted.indexed) {
      if (i > 0 && n - sorted[i - 1] > 1) out.add(null);
      out.add(n);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    if (slice.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final summary = Text(
      l.pagingMostrando(slice.from, slice.to, slice.total),
      key: const ValueKey('paging-summary'),
      style: TextStyle(color: AppColors.inkMuted),
    );
    if (slice.pageCount == 1) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Align(alignment: Alignment.centerLeft, child: summary),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 8,
        spacing: 16,
        children: [
          summary,
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                key: const ValueKey('paging-prev'),
                tooltip: l.pagingAnterior,
                icon: const Icon(Icons.chevron_left),
                onPressed: slice.hasPrevious
                    ? () => onPage(slice.page - 1)
                    : null,
              ),
              for (final n in numbers(slice.page, slice.pageCount))
                n == null
                    ? const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Text('…'),
                      )
                    : _PageButton(
                        number: n,
                        current: n == slice.page,
                        onTap: () => onPage(n),
                      ),
              IconButton(
                key: const ValueKey('paging-next'),
                tooltip: l.pagingSiguiente,
                icon: const Icon(Icons.chevron_right),
                onPressed: slice.hasNext ? () => onPage(slice.page + 1) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.number,
    required this.current,
    required this.onTap,
  });
  final int number;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: current,
    label: context.l10n.pagingPagina(number),
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: current ? AppColors.blue : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          key: ValueKey('paging-page-$number'),
          borderRadius: BorderRadius.circular(10),
          onTap: current ? null : onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$number',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: current ? AppColors.white : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
