import 'package:flutter/material.dart';

import '../../../core/format/money.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../menu/controllers/menu_providers.dart';
import '../controllers/order_providers.dart';
import '../models/order_item.dart';
import '../models/restaurant_order.dart' show OrderKind;
import '../services/order_service.dart';
import 'order_async_view.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../../../core/l10n/l10n.dart';

class ItemEditor extends ConsumerStatefulWidget {
  const ItemEditor({
    super.key,
    this.orderId,
    this.item,
    this.newKind,
    this.userId,
  }) : assert(orderId != null || (newKind != null && userId != null));

  /// Pedido existente; null al iniciar uno sin mesa o para llevar (se crea al
  /// guardar el primer plato y el diálogo devuelve su id).
  final String? orderId;
  final OrderItem? item;
  final OrderKind? newKind;
  final String? userId;
  @override
  ConsumerState<ItemEditor> createState() => _ItemEditorState();
}

class _ItemEditorState extends ConsumerState<ItemEditor> {
  final _form = GlobalKey<FormState>();
  late final _quantity = TextEditingController(
    text: '${widget.item?.quantity ?? 1}',
  );
  late final _notes = TextEditingController(text: widget.item?.notes ?? '');
  String? _dish;
  String? _error;
  bool _busy = false;
  @override
  void dispose() {
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (widget.item == null && _dish == null) {
      setState(() => _error = context.l10n.orderSeleccionaUnPlatoDisponible);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final service = ref.read(orderServiceProvider);
      if (widget.orderId == null) {
        final id = await service.openWithFirstItem(
          widget.newKind!,
          widget.userId!,
          _dish!,
          int.parse(_quantity.text),
          _notes.text,
        );
        if (mounted) Navigator.pop(context, id);
        return;
      }
      if (widget.item == null) {
        await service.add(
          widget.orderId!,
          _dish!,
          int.parse(_quantity.text),
          _notes.text,
        );
      } else {
        await service.update(
          widget.orderId!,
          widget.item!.dishId,
          int.parse(_quantity.text),
          _notes.text,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = ErrorMapper.map(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AppDialog(
      icon: Icons.add_shopping_cart,
      title: Text(widget.item?.name ?? context.l10n.orderAnadirPlato),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: FieldColumn(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.item == null)
                  OrderAsyncView(
                    value: ref.watch(menuCatalogProvider),
                    onRetry: () => ref.invalidate(menuCatalogProvider),
                    builder: (catalog) {
                      final active = catalog.categories
                          .where((c) => c.active)
                          .map((c) => c.id)
                          .toSet();
                      final dishes = catalog.dishes
                          .where(
                            (d) => d.available && active.contains(d.categoryId),
                          )
                          .toList();
                      return Column(
                        children: [
                          if (dishes.isEmpty)
                            Text(context.l10n.orderNoHayPlatosDisponibles),
                          AppDropdown<String>(
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: context.l10n.orderPlato,
                            ),
                            items: [
                              for (final d in dishes)
                                DropdownMenuItem(
                                  value: d.id,
                                  child: Text(
                                    '${d.name} · ${context.moneyValue(d.price)}',
                                  ),
                                ),
                            ],
                            onChanged: (v) => _dish = v,
                            validator: (v) =>
                                v == null || !dishes.any((d) => d.id == v)
                                ? context.l10n.orderSeleccionaUnPlatoDisponible
                                : null,
                          ),
                        ],
                      );
                    },
                  ),
                TextFormField(
                  controller: _quantity,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.l10n.orderCantidad,
                  ),
                  validator: OrderValidation.quantity,
                ),
                TextFormField(
                  controller: _notes,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: context.l10n.orderObservacionesOpcional,
                  ),
                  validator: OrderValidation.notes,
                ),
                if (_error != null) Text(_error!),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(_busy ? 'Guardando…' : context.l10n.commonSave),
        ),
      ],
    ),
  );
}
