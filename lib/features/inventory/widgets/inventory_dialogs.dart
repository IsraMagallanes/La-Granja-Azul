import 'package:flutter/material.dart';

import '../../../core/format/money.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/error/error_mapper.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../cashier/models/cash_models.dart';
import '../../roles/models/user_role.dart';
import '../controllers/inventory_actions.dart';
import '../controllers/inventory_providers.dart';
import '../models/inventory_models.dart';
import '../services/inventory_service.dart';
import 'supply_picker_dialog.dart';
export 'supply_dialog.dart' show SupplyDialog;
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../../../core/l10n/l10n.dart';

bool actorIsAdminOf(WidgetRef ref) {
  final session = ref.read(sessionProvider).value;
  return session is Authenticated &&
      (session.user.role == UserRole.admin ||
          session.user.role == UserRole.superadmin);
}

String actorUidOf(WidgetRef ref) {
  final session = ref.read(sessionProvider).value;
  if (session is! Authenticated) {
    throw const AppFailure('Tu sesión ya no está activa.');
  }
  return session.user.uid;
}

/// Marco común de los diálogos del inventario: bloquea mientras guarda, deja el
/// diálogo abierto con el motivo si falla y se cierra solo si salió bien.
class ActionDialog extends StatefulWidget {
  const ActionDialog({
    super.key,
    required this.title,
    required this.content,
    required this.onSubmit,
    this.submitLabel,
    this.validate,
    this.subtitle,
  });
  final String title;
  final String? subtitle;
  final Widget content;
  final String? submitLabel;
  final Future<void> Function() onSubmit;
  final bool Function()? validate;
  @override
  State<ActionDialog> createState() => _ActionDialogState();
}

class _ActionDialogState extends State<ActionDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    if (widget.validate != null && !widget.validate!()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit();
      if (mounted) Navigator.pop(context, true);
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
      icon: Icons.inventory_2_outlined,
      title: Text(widget.title),
      subtitle: widget.subtitle,
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: FieldColumn(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              widget.content,
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(
            _busy
                ? 'Guardando…'
                : widget.submitLabel ?? context.l10n.commonSave,
          ),
        ),
      ],
    ),
  );
}

Future<bool?> showActionDialog(BuildContext context, Widget dialog) =>
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => dialog,
    );

/// Costo de un insumo. Solo Admin y Superadmin (el costo vive aparte, en
/// `costosInsumos`; Cocina no lo lee). 0 = costo no registrado.
class SupplyCostDialog extends ConsumerStatefulWidget {
  const SupplyCostDialog({super.key, required this.supply, required this.cost});
  final Supply supply;
  final int cost;
  @override
  ConsumerState<SupplyCostDialog> createState() => _SupplyCostDialogState();
}

class _SupplyCostDialogState extends ConsumerState<SupplyCostDialog> {
  final _form = GlobalKey<FormState>();
  late final _cost = TextEditingController(
    text: (widget.cost / 100).toStringAsFixed(2),
  );

  @override
  void dispose() {
    _cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ActionDialog(
    title: context.l10n.inventoryCosto2(widget.supply.name),
    validate: () => _form.currentState!.validate(),
    onSubmit: () => ref
        .read(inventoryServiceProvider)
        .setSupplyCost(
          widget.supply,
          Money.parse(_cost.text)!,
          actorUid: actorUidOf(ref),
        ),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _cost,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: context.l10n.inventoryCostoPorS(widget.supply.unit.label),
          helperText: context.l10n.inventoryT0CostoNoRegistrado,
        ),
        validator: (v) => Money.validate(v, allowZero: true),
      ),
    ),
  );
}

/// Entrada, salida, merma o ajuste de stock de un insumo.
class StockMoveDialog extends ConsumerStatefulWidget {
  const StockMoveDialog({super.key, required this.supply, required this.kind});
  final Supply supply;
  final MovementKind kind;
  @override
  ConsumerState<StockMoveDialog> createState() => _StockMoveDialogState();
}

class _StockMoveDialogState extends ConsumerState<StockMoveDialog> {
  final _form = GlobalKey<FormState>();
  final _qty = TextEditingController();
  final _reason = TextEditingController();
  bool _increase = true;

  @override
  void dispose() {
    _qty.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ActionDialog(
      title: '${widget.kind.label} · ${widget.supply.name}',
      validate: () => _form.currentState!.validate(),
      onSubmit: () => ref
          .read(inventoryServiceProvider)
          .moveStock(
            widget.supply,
            widget.kind,
            Qty.parse(_qty.text)!,
            _reason.text,
            increase: _increase,
            actorUid: actorUidOf(ref),
          ),
      content: Form(
        key: _form,
        child: FieldColumn(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.inventoryStockActual(widget.supply.stockLabel)),
            if (widget.kind == MovementKind.ajuste)
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    label: Text(context.l10n.inventorySumar),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text(context.l10n.inventoryRestar),
                  ),
                ],
                selected: {_increase},
                onSelectionChanged: (s) => setState(() => _increase = s.first),
              ),
            TextFormField(
              controller: _qty,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: context.l10n.inventoryCantidad(
                  widget.supply.unit.label,
                ),
              ),
              validator: Qty.validate,
            ),
            TextFormField(
              controller: _reason,
              maxLength: 120,
              decoration: InputDecoration(
                labelText: context.l10n.attendanceMotivo,
              ),
              validator: InventoryValidation.reason,
            ),
          ],
        ),
      ),
    );
  }
}

/// Alta o edición de un proveedor.
class SupplierDialog extends ConsumerStatefulWidget {
  const SupplierDialog({super.key, this.supplier});
  final Supplier? supplier;
  @override
  ConsumerState<SupplierDialog> createState() => _SupplierDialogState();
}

class _SupplierDialogState extends ConsumerState<SupplierDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.supplier?.name);
  late final _ruc = TextEditingController(text: widget.supplier?.ruc);
  late final _phone = TextEditingController(text: widget.supplier?.phone);
  late final _contact = TextEditingController(text: widget.supplier?.contact);
  late bool _active = widget.supplier?.active ?? true;

  @override
  void dispose() {
    for (final c in [_name, _ruc, _phone, _contact]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ActionDialog(
    title: widget.supplier == null
        ? context.l10n.inventoryNuevoProveedor
        : context.l10n.inventoryEditarProveedor,
    validate: () => _form.currentState!.validate(),
    onSubmit: () => ref
        .read(inventoryServiceProvider)
        .saveSupplier(
          widget.supplier,
          name: _name.text,
          ruc: _ruc.text,
          phone: _phone.text,
          contact: _contact.text,
          active: _active,
        ),
    content: Form(
      key: _form,
      child: FieldColumn(
        children: [
          TextFormField(
            controller: _name,
            autofocus: true,
            maxLength: 80,
            decoration: InputDecoration(
              labelText: context.l10n.inventoryNombreORazonSocial,
            ),
            validator: (v) => InventoryValidation.name(v, max: 80),
          ),
          TextFormField(
            controller: _ruc,
            keyboardType: TextInputType.number,
            maxLength: 11,
            decoration: InputDecoration(
              labelText: context.l10n.inventoryRucOpcional,
            ),
            validator: InventoryValidation.ruc,
          ),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            maxLength: 20,
            decoration: InputDecoration(
              labelText: context.l10n.inventoryTelefono,
            ),
          ),
          TextFormField(
            controller: _contact,
            maxLength: 80,
            decoration: InputDecoration(
              labelText: context.l10n.inventoryContacto,
            ),
          ),
          if (widget.supplier != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.attendanceActivo),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
        ],
      ),
    ),
  );
}

/// Editor de líneas (insumo + cantidad + costo) compartido por compras; las
/// recetas usan el mismo con costo oculto.
class LineDraft {
  LineDraft(this.supply, {String qty = '', String cost = ''})
    : qty = TextEditingController(text: qty),
      cost = TextEditingController(text: cost);
  Supply supply;
  final TextEditingController qty;
  final TextEditingController cost;
  void dispose() {
    qty.dispose();
    cost.dispose();
  }
}

/// Nueva compra a un proveedor (queda pendiente hasta recibirla).
///
/// Observa por sí mismo los proveedores y los insumos: son proveedores
/// `autoDispose` y una copia tomada al abrir el diálogo llegaba vacía.
class PurchaseDialog extends ConsumerStatefulWidget {
  const PurchaseDialog({super.key});
  @override
  ConsumerState<PurchaseDialog> createState() => _PurchaseDialogState();
}

class _PurchaseDialogState extends ConsumerState<PurchaseDialog> {
  final _form = GlobalKey<FormState>();
  String? _supplierId;
  final _lines = <LineDraft>[];
  String? _notice;

  @override
  void dispose() {
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  Future<void> _add(List<Supply> supplies) async {
    if (!supplies.any((s) => s.active)) {
      setState(() => _notice = context.l10n.inventoryAunNoHayInsumos);
      return;
    }
    final picked = await showDialog<List<Supply>>(
      context: context,
      builder: (_) => SupplyPickerDialog(
        supplies: supplies,
        usedIds: {for (final l in _lines) l.supply.id},
        maxSelectable: InventoryValidation.maxLines - _lines.length,
        target: 'la compra',
      ),
    );
    if (picked == null || !mounted) return;
    final costs = ref.read(supplyCostsProvider).value;
    final used = {for (final l in _lines) l.supply.id};
    setState(() {
      _notice = null;
      for (final s in picked) {
        if (_lines.length < InventoryValidation.maxLines && used.add(s.id)) {
          final known = costs?[s.id] ?? 0;
          _lines.add(LineDraft(s, cost: (known / 100).toStringAsFixed(2)));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(
      supplyCostsProvider,
    ); // mantiene vivo el costo vigente (solo Admin)
    final suppliersAsync = ref.watch(suppliersProvider);
    final suppliesAsync = ref.watch(suppliesProvider);
    final suppliers = (suppliersAsync.value ?? const <Supplier>[])
        .where((s) => s.active)
        .toList();
    final supplies = suppliesAsync.value ?? const <Supply>[];
    final loading = suppliersAsync.isLoading || suppliesAsync.isLoading;
    final failed = suppliersAsync.hasError || suppliesAsync.hasError;
    Supplier? supplier;
    for (final s in suppliers) {
      if (s.id == _supplierId) supplier = s;
    }
    final total = _lines.fold<int>(0, (sum, l) {
      final q = Qty.parse(l.qty.text);
      final c = Money.parse(l.cost.text);
      return q == null || c == null ? sum : sum + Qty.cost(q, c);
    });
    return ActionDialog(
      title: context.l10n.inventoryNuevaCompra,
      subtitle: context.l10n.inventoryEligeElProveedorYLos,
      validate: () {
        if (_lines.isEmpty) {
          setState(() => _notice = context.l10n.inventoryAgregaAlMenosUn);
          return false;
        }
        return _form.currentState!.validate();
      },
      onSubmit: () =>
          ref.read(inventoryActionsProvider).createPurchase(supplier, [
            for (final l in _lines)
              PurchaseLine(
                supplyId: l.supply.id,
                name: l.supply.name,
                qty: Qty.parse(l.qty.text)!,
                unitCost: Money.parse(l.cost.text)!,
              ),
          ]),
      content: Form(
        key: _form,
        child: FieldColumn(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (failed)
              InfoBanner(
                context.l10n.inventoryNoSePudieronCargar,
                icon: Icons.error_outline,
                danger: true,
              )
            else if (loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                ),
              ),
            FormSection(
              title: context.l10n.inventoryProveedor,
              children: [
                if (!loading && !failed && suppliers.isEmpty)
                  InfoBanner(context.l10n.inventoryNoHayProveedoresActivos),
                AppDropdown<String>(
                  key: ValueKey('proveedor-${suppliers.length}'),
                  initialValue: supplier?.id,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: context.l10n.inventoryProveedor,
                  ),
                  items: [
                    for (final s in suppliers)
                      DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ],
                  onChanged: (id) => setState(() => _supplierId = id),
                  validator: (v) =>
                      v == null ? context.l10n.inventoryEligeUnProveedor : null,
                ),
              ],
            ),
            FormSection(
              title: context.l10n.navSupplies,
              subtitle: context.l10n.inventoryCantidadYCostoPorUnidad,
              children: [
                for (final (i, l) in _lines.indexed)
                  _LineCard(
                    index: i,
                    child: FieldColumn(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppDropdown<String>(
                                initialValue: l.supply.id,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: context.l10n.inventoryInsumo2(
                                    i + 1,
                                  ),
                                ),
                                items: [
                                  for (final s in supplies.where(
                                    (s) =>
                                        s.active &&
                                        (s.id == l.supply.id ||
                                            !_lines.any(
                                              (o) => o.supply.id == s.id,
                                            )),
                                  ))
                                    DropdownMenuItem(
                                      value: s.id,
                                      child: Text(
                                        '${s.name} (${s.unit.label})',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: (id) => setState(
                                  () => l.supply = supplies.firstWhere(
                                    (s) => s.id == id,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: context.l10n.inventoryQuitar,
                              icon: const Icon(Icons.close),
                              onPressed: () =>
                                  setState(() => _lines.removeAt(i).dispose()),
                            ),
                          ],
                        ),
                        FormRow(
                          breakpoint: 340,
                          children: [
                            TextFormField(
                              controller: l.qty,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: context.l10n.inventoryCantidad(
                                  l.supply.unit.label,
                                ),
                              ),
                              validator: Qty.validate,
                              onChanged: (_) => setState(() {}),
                            ),
                            TextFormField(
                              controller: l.cost,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText:
                                    'Costo por ${l.supply.unit.label} (S/)',
                              ),
                              validator: (v) =>
                                  Money.validate(v, allowZero: true),
                              onChanged: (_) => setState(() {}),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                if (_lines.length < InventoryValidation.maxLines)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.add),
                      onPressed: loading || failed
                          ? null
                          : () => _add(supplies),
                      label: Text(context.l10n.inventoryAgregarInsumo),
                    ),
                  ),
                if (_notice != null) InfoBanner(_notice!, danger: true),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.blueSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    context.l10n.inventoryTotalDeLaCompra,
                    style: TextStyle(color: AppColors.blueDark),
                  ),
                  const Spacer(),
                  Text(
                    context.money(total),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: AppColors.heading,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Recuadro de una línea de compra (insumo, cantidad y costo).
class _LineCard extends StatelessWidget {
  const _LineCard({required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
    decoration: BoxDecoration(
      color: AppColors.blueMist,
      border: Border.all(color: AppColors.line),
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );
}

class CancelPurchaseDialog extends ConsumerStatefulWidget {
  const CancelPurchaseDialog({super.key, required this.purchase});
  final Purchase purchase;
  @override
  ConsumerState<CancelPurchaseDialog> createState() =>
      _CancelPurchaseDialogState();
}

class _CancelPurchaseDialogState extends ConsumerState<CancelPurchaseDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ActionDialog(
    title: context.l10n.inventoryCancelarCompra,
    submitLabel: context.l10n.inventoryCancelarCompra,
    validate: () => _form.currentState!.validate(),
    onSubmit: () => ref
        .read(inventoryServiceProvider)
        .cancelPurchase(
          widget.purchase,
          _reason.text,
          actorUid: actorUidOf(ref),
        ),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _reason,
        autofocus: true,
        maxLength: 120,
        decoration: InputDecoration(labelText: context.l10n.attendanceMotivo),
        validator: InventoryValidation.reason,
      ),
    ),
  );
}

/// Receta de un plato: insumos y cantidad por porción, con el costo resultante.
class RecipeDialog extends ConsumerStatefulWidget {
  const RecipeDialog({
    super.key,
    required this.dishId,
    required this.dishName,
    required this.priceCents,
    required this.supplies,
    required this.costs,
    this.recipe,
  });
  final String dishId;
  final String dishName;
  final int priceCents;
  final List<Supply> supplies;

  /// Costos vigentes (`costosInsumos`); solo la administración abre este diálogo.
  final Map<String, int> costs;
  final Recipe? recipe;
  @override
  ConsumerState<RecipeDialog> createState() => _RecipeDialogState();
}

class _RecipeDialogState extends ConsumerState<RecipeDialog> {
  final _form = GlobalKey<FormState>();
  late final List<LineDraft> _lines = [
    for (final i in widget.recipe?.ingredients ?? const <RecipeIngredient>[])
      if (widget.supplies.any((s) => s.id == i.supplyId))
        LineDraft(
          widget.supplies.firstWhere((s) => s.id == i.supplyId),
          qty: Qty.format(i.qty),
        ),
  ];

  @override
  void dispose() {
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  Future<void> _add() async {
    final picked = await showDialog<List<Supply>>(
      context: context,
      builder: (_) => SupplyPickerDialog(
        supplies: widget.supplies,
        usedIds: {for (final l in _lines) l.supply.id},
        maxSelectable: InventoryValidation.maxIngredients - _lines.length,
      ),
    );
    if (picked == null || !mounted) return;
    final used = {for (final l in _lines) l.supply.id};
    setState(() {
      for (final s in picked) {
        if (_lines.length < InventoryValidation.maxIngredients &&
            used.add(s.id)) {
          _lines.add(LineDraft(s));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cost = _lines.fold<int>(0, (sum, l) {
      final q = Qty.parse(l.qty.text);
      return q == null
          ? sum
          : sum + Qty.cost(q, widget.costs[l.supply.id] ?? 0);
    });
    final margin = widget.priceCents - cost;
    return ActionDialog(
      title: context.l10n.inventoryReceta(widget.dishName),
      validate: () => _form.currentState!.validate(),
      onSubmit: () =>
          ref.read(inventoryActionsProvider).saveRecipe(widget.dishId, [
            for (final l in _lines)
              RecipeIngredient(
                supplyId: l.supply.id,
                name: l.supply.name,
                qty: Qty.parse(l.qty.text)!,
              ),
          ]),
      content: Form(
        key: _form,
        child: FieldColumn(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.inventoryCantidadDeCadaInsumo),
            for (final (i, l) in _lines.indexed)
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: AppDropdown<Supply>(
                      initialValue: l.supply,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.l10n.inventoryInsumo,
                      ),
                      items: [
                        for (final s in widget.supplies.where(
                          (s) =>
                              s.active &&
                              (s.id == l.supply.id ||
                                  !_lines.any((o) => o.supply.id == s.id)),
                        ))
                          DropdownMenuItem(
                            value: s,
                            child: Text('${s.name} (${s.unit.label})'),
                          ),
                      ],
                      onChanged: (s) => setState(() => l.supply = s!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: l.qty,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: context.l10n.inventoryCant(
                          l.supply.unit.label,
                        ),
                      ),
                      validator: Qty.validate,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.inventoryQuitar,
                    icon: const Icon(Icons.close),
                    onPressed: () =>
                        setState(() => _lines.removeAt(i).dispose()),
                  ),
                ],
              ),
            if (_lines.length < InventoryValidation.maxIngredients)
              TextButton.icon(
                icon: const Icon(Icons.add),
                onPressed: _add,
                label: Text(context.l10n.inventoryAgregarInsumo),
              ),
            const Divider(),
            Text(
              context.l10n.inventoryCostoPorPorcionS(
                (cost / 100).toStringAsFixed(2),
              ),
            ),
            Text(
              context.l10n.inventoryPrecioDeVenta(
                context.money(widget.priceCents),
              ),
            ),
            Text(
              context.l10n.inventoryMargen(context.money(margin)),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: margin < 0 ? Theme.of(context).colorScheme.error : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
