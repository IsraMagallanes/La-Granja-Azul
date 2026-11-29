import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../models/inventory_models.dart';
import '../services/supply_picker_query.dart';
import '../../../core/l10n/l10n.dart';

/// Selector de insumos para una receta: búsqueda, filtro de stock y páginas de
/// 20. La selección se conserva entre páginas y solo se entrega al confirmar;
/// cancelar devuelve null y no cambia nada.
class SupplyPickerDialog extends StatefulWidget {
  const SupplyPickerDialog({
    super.key,
    required this.supplies,
    required this.usedIds,
    required this.maxSelectable,
    this.target = 'la receta',
  });

  /// Destino de la selección para los textos: «la receta», «la compra».
  final String target;

  final List<Supply> supplies;

  /// Insumos que la receta ya contiene (se muestran como agregados).
  final Set<String> usedIds;

  /// Cuántos insumos más admite la receta.
  final int maxSelectable;

  @override
  State<SupplyPickerDialog> createState() => _SupplyPickerDialogState();
}

class _SupplyPickerDialogState extends State<SupplyPickerDialog> {
  final _selected = <String, Supply>{};
  String _text = '';
  SupplyStockFilter _filter = SupplyStockFilter.all;
  int _page = 0;

  String _subtitle(Supply s, bool used) {
    if (used) return 'Ya está en ${widget.target} · ${s.unit.label}';
    final state = s.isOut ? ' (agotado)' : (s.isLow ? ' (bajo)' : '');
    return 'Unidad: ${s.unit.label} · Stock: ${s.stockLabel}$state';
  }

  @override
  Widget build(BuildContext context) {
    final result = SupplyPickerQuery.page(
      widget.supplies,
      text: _text,
      filter: _filter,
      page: _page,
    );
    final full = _selected.length >= widget.maxSelectable;
    final tall = MediaQuery.sizeOf(context).height >= 700;
    return AppDialog(
      icon: Icons.inventory_2_outlined,
      title: Text(context.l10n.inventoryAgregarInsumos),
      subtitle: context.l10n.inventoryMarcaLosInsumosY(widget.target),
      content: SizedBox(
        width: 560,
        height: tall ? 460 : 360,
        child: Column(
          children: [
            TextField(
              key: const ValueKey('picker-search'),
              decoration: InputDecoration(
                labelText: context.l10n.inventoryBuscarPorNombre,
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() {
                _text = v;
                _page = 0;
              }),
            ),
            const SizedBox(height: 10),
            AppDropdown<SupplyStockFilter>(
              key: const ValueKey('picker-filter'),
              initialValue: _filter,
              decoration: InputDecoration(
                labelText: context.l10n.inventoryDisponibilidad,
              ),
              items: [
                for (final f in SupplyStockFilter.values)
                  DropdownMenuItem(value: f, child: Text(f.label)),
              ],
              onChanged: (f) => setState(() {
                _filter = f ?? SupplyStockFilter.all;
                _page = 0;
              }),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: result.items.isEmpty
                  ? Center(
                      child: Text(
                        context.l10n.inventoryNoHayInsumosQue,
                        style: TextStyle(color: AppColors.inkMuted),
                      ),
                    )
                  : ListView.builder(
                      itemCount: result.items.length,
                      itemBuilder: (_, i) {
                        final s = result.items[i];
                        final used = widget.usedIds.contains(s.id);
                        final checked = _selected.containsKey(s.id);
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          child: CheckboxListTile(
                            key: ValueKey('pick-${s.id}'),
                            value: used || checked,
                            onChanged: used || (full && !checked)
                                ? null
                                : (v) => setState(() {
                                    if (v == true) {
                                      _selected[s.id] = s;
                                    } else {
                                      _selected.remove(s.id);
                                    }
                                  }),
                            title: Text(
                              s.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(_subtitle(s, used)),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                OutlinedButton(
                  key: const ValueKey('picker-prev'),
                  onPressed: result.hasPrevious
                      ? () => setState(() => _page = result.page - 1)
                      : null,
                  child: Text(context.l10n.inventoryAnterior),
                ),
                Expanded(
                  child: Text(
                    context.l10n.inventoryPaginaDeInsumos(
                      result.page + 1,
                      result.totalPages,
                      result.totalItems,
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.inkMuted, fontSize: 13),
                  ),
                ),
                OutlinedButton(
                  key: const ValueKey('picker-next'),
                  onPressed: result.hasNext
                      ? () => setState(() => _page = result.page + 1)
                      : null,
                  child: Text(context.l10n.inventorySiguiente),
                ),
              ],
            ),
            if (full)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  context.l10n.inventoryLaRecetaAdmiteComo(
                    widget.maxSelectable,
                  ),
                  style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('picker-confirm'),
          onPressed: _selected.isEmpty
              ? null
              : () => Navigator.pop(context, _selected.values.toList()),
          child: Text(
            _selected.isEmpty
                ? context.l10n.inventoryAgregarSeleccionados2
                : context.l10n.inventoryAgregarSeleccionados(_selected.length),
          ),
        ),
      ],
    );
  }
}
