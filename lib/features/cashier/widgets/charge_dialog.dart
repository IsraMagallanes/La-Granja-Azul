import '../../../core/format/money.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../orders/controllers/order_providers.dart';
import '../../orders/models/order_item.dart';
import '../../orders/models/restaurant_order.dart';
import '../controllers/cash_providers.dart';
import '../models/cash_models.dart';
import '../models/payment_plan.dart';
import '../models/tip.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../../../core/l10n/l10n.dart';
import 'receipt_section.dart';

/// Una fila del pago mixto: un método y el importe que se cobra con él.
class _Line {
  _Line(this.method) : amount = TextEditingController();
  PaymentMethod method;
  final TextEditingController amount;
}

/// Cobro de un pedido entregado: detalle, total, método de pago (único o
/// mixto) y los datos del comprobante que pide el cliente. Si el cobro falla el
/// diálogo se queda abierto con el motivo y la mesa sigue ocupada.
class ChargeDialog extends ConsumerStatefulWidget {
  const ChargeDialog({super.key, required this.order});
  final RestaurantOrder order;
  @override
  ConsumerState<ChargeDialog> createState() => _ChargeDialogState();
}

class _ChargeDialogState extends ConsumerState<ChargeDialog> {
  /// Un renglón por método: efectivo, tarjeta, Yape y Plin.
  static const _maxLines = 4;

  final _form = GlobalKey<FormState>();
  PaymentMethod _method = PaymentMethod.efectivo;
  bool _mixed = false;
  final _received = TextEditingController();
  final _cashReceivedMixed = TextEditingController();
  final _lines = <_Line>[];
  final _receipt = ReceiptDraft();

  // Propina: opcional y fuera de la venta (no va en el total ni en el comprobante).
  bool _tipOn = false;
  PaymentMethod _tipMethod = PaymentMethod.efectivo;
  final _tipAmount = TextEditingController();
  final _tipCashReceived = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _received.dispose();
    _cashReceivedMixed.dispose();
    _tipAmount.dispose();
    _tipCashReceived.dispose();
    for (final l in _lines) {
      l.amount.dispose();
    }
    _receipt.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- reparto

  void _startMixed() {
    for (final l in _lines) {
      l.amount.dispose();
    }
    _lines
      ..clear()
      ..add(_Line(PaymentMethod.efectivo))
      ..add(_Line(PaymentMethod.yape));
    setState(() {
      _mixed = true;
      _error = null;
    });
  }

  Set<PaymentMethod> get _used => {for (final l in _lines) l.method};

  void _addLine() {
    final free = PaymentMethod.values.where((m) => !_used.contains(m));
    if (free.isEmpty) return;
    setState(() => _lines.add(_Line(free.first)));
  }

  void _removeLine(_Line line) => setState(() {
    _lines.remove(line);
    line.amount.dispose();
  });

  /// Pone en la fila lo que falta para completar el total.
  void _fillRemaining(_Line line, int total) {
    final others = _lines
        .where((l) => l != line)
        .fold<int>(0, (a, l) => a + (Money.parse(l.amount.text) ?? 0));
    final left = total - others;
    if (left <= 0) return;
    setState(() => line.amount.text = (left / 100).toStringAsFixed(2));
  }

  /// La propina digitada; `null` si está apagada o el monto no es válido.
  TipDraft? _tipDraft() {
    if (!_tipOn) return null;
    final cents = Money.parse(_tipAmount.text);
    if (cents == null || cents <= 0) return null;
    return TipDraft(amount: cents, method: _tipMethod);
  }

  /// Propina encendida pero con un monto que no se puede registrar.
  bool get _tipInvalid => _tipOn && _tipDraft() == null;

  /// Propina en efectivo ya válida (suma al efectivo que entrega el cliente).
  int get _cashTip {
    final tip = _tipDraft();
    return tip != null && tip.isCash ? tip.amount : 0;
  }

  bool get _saleHasCash =>
      _mixed ? _used.contains(PaymentMethod.efectivo) : _method.isCash;

  /// El campo de efectivo entregado que aplica: el del cobro en efectivo o, si
  /// la venta no tiene efectivo, el de la propina en efectivo.
  TextEditingController get _handedField => !_saleHasCash
      ? _tipCashReceived
      : _mixed
      ? _cashReceivedMixed
      : _received;

  /// El reparto con lo digitado; `null` si algún importe no es válido.
  PaymentPlan? _plan(int total) {
    final tip = _tipDraft();
    if (!_mixed) {
      final text = _handedField.text.trim();
      final received = _saleHasCash || _cashTip > 0
          ? (text.isEmpty ? null : Money.parse(text))
          : null;
      if (!_saleHasCash && text.isNotEmpty && received == null) return null;
      return PaymentPlan(
        total: total,
        lines: {_method: total},
        cashReceived: received,
        tip: tip,
      );
    }
    final lines = <PaymentMethod, int>{};
    for (final l in _lines) {
      final cents = Money.parse(l.amount.text);
      if (cents == null) return null;
      lines[l.method] = cents;
    }
    final cashText = _handedField.text.trim();
    final received = cashText.isEmpty ? null : Money.parse(cashText);
    if (cashText.isNotEmpty && received == null) return null;
    return PaymentPlan(
      total: total,
      lines: lines,
      cashReceived: received,
      tip: tip,
    );
  }

  /// Motivo por el que todavía no se puede cobrar, o `null`.
  String? _blocker(int total) {
    final l = context.l10n;
    if (_tipInvalid) return l.cashierPropinaInvalida;
    if (!_mixed) {
      if (_method.isCash && Money.parse(_received.text) == null) {
        return l.cashierEnterReceivedCash;
      }
      final plan = _plan(total);
      return plan == null ? l.cashierImporteInvalido : plan.error;
    }
    if (_lines.length < 2) return l.cashierMixtoMinimoDos;
    final plan = _plan(total);
    if (plan == null) return l.cashierImporteInvalido;
    return plan.error;
  }

  // ------------------------------------------------------------------ cobro

  Future<void> _charge() async {
    final session = ref.read(sessionProvider).value;
    if (session is! Authenticated || _busy) return;
    if (!(_form.currentState?.validate() ?? false)) return;
    final request = _receipt.toRequest();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      PaymentPlan? built;
      final change = await ref
          .read(cashServiceProvider)
          .charge(
            order: widget.order,
            box: ref.read(openBoxProvider).value,
            planFor: (total) {
              final blocker = _blocker(total);
              if (blocker != null) throw _Invalid(blocker);
              return built = _plan(total)!;
            },
            receipt: request,
            actorUid: session.user.uid,
          );
      if (!mounted) return;
      final shown = built?.cashDue != 0 ? change : 0;
      final place = widget.order.placeLabel;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${widget.order.kind.hasTable ? '$place cobrada y liberada.' : '$place cobrado.'}'
            '${shown > 0 ? ' ${l.cashierVuelto2(_moneyOf(shown))}' : ''}'
            '${request == null ? '' : ' ${l.receiptSolicitudRegistrada(request.type.label)}'}',
          ),
        ),
      );
    } catch (e) {
      final message = e is _Invalid ? e.message : ErrorMapper.map(e).message;
      if (mounted) setState(() => _error = message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _moneyOf(int cents) => context.money(cents);

  // ------------------------------------------------------------------ vista

  Widget _singleDetail(BuildContext context, int? total) {
    if (!_method.isCash) return const SizedBox.shrink();
    final received = Money.parse(_received.text);
    // Con propina en efectivo el cliente entrega consumo + propina.
    final due = total == null ? null : total + _cashTip;
    final change = due != null && received != null && received >= due
        ? received - due
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _received,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: context.l10n.cashierEfectivoRecibidoS,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 6),
        Text(
          change != null
              ? context.l10n.cashierVuelto2(context.money(change))
              : received != null && due != null
              ? context.l10n.cashierFalta(context.money(due - received))
              : context.l10n.cashierChangeNone,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _mixedDetail(BuildContext context, int? total) {
    final l = context.l10n;
    final plan = total == null ? null : _plan(total);
    final assigned = _lines.fold<int>(
      0,
      (a, line) => a + (Money.parse(line.amount.text) ?? 0),
    );
    final remaining = total == null ? null : total - assigned;
    final hasCash = _used.contains(PaymentMethod.efectivo);
    final color = remaining == null
        ? AppColors.inkMuted
        : remaining == 0
        ? AppColors.successFg
        : remaining > 0
        ? AppColors.warnFg
        : AppColors.dangerFg;
    final status = remaining == null
        ? ''
        : remaining == 0
        ? l.cashierPagoCompleto
        : remaining > 0
        ? l.cashierFalta(context.money(remaining))
        : l.cashierExcede(context.money(-remaining));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, line) in _lines.indexed)
          Padding(
            key: ValueKey('mixed-line-$i'),
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: AppDropdown<PaymentMethod>(
                    key: ObjectKey(line),
                    initialValue: line.method,
                    items: [
                      for (final m in PaymentMethod.values)
                        if (m == line.method || !_used.contains(m))
                          DropdownMenuItem(value: m, child: Text(m.label)),
                    ],
                    onChanged: _busy
                        ? null
                        : (m) => setState(() => line.method = m ?? line.method),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 5,
                  child: TextField(
                    controller: line.amount,
                    enabled: !_busy,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: l.cashierImporteS),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                IconButton(
                  tooltip: l.cashierCompletarImporte,
                  icon: const Icon(Icons.vertical_align_bottom),
                  onPressed: _busy || total == null
                      ? null
                      : () => _fillRemaining(line, total),
                ),
                IconButton(
                  tooltip: l.cashierQuitarMetodo,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _busy || _lines.length <= 2
                      ? null
                      : () => _removeLine(line),
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            onPressed: _busy || _lines.length >= _maxLines ? null : _addLine,
            label: Text(l.cashierAgregarMetodo),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(child: Text(l.cashierAsignado(context.money(assigned)))),
            Text(
              status,
              key: const ValueKey('mixed-status'),
              style: TextStyle(fontWeight: FontWeight.w800, color: color),
            ),
          ],
        ),
        if (hasCash) ...[
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('mixed-cash-received'),
            controller: _cashReceivedMixed,
            enabled: !_busy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l.cashierEfectivoRecibidoOpcional,
              helperText: l.cashierEfectivoRecibidoAyuda,
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (plan != null && plan.change > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l.cashierVuelto2(context.money(plan.change)),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ],
    );
  }

  Widget _tipSection(BuildContext context, int? total) {
    final l = context.l10n;
    final tip = _tipDraft();
    final amountText = _tipAmount.text.trim();
    Widget row(String label, int cents, {bool bold = false}) => Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontWeight: bold ? FontWeight.w800 : null),
          ),
        ),
        Text(
          context.money(cents),
          style: TextStyle(fontWeight: bold ? FontWeight.w800 : null),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          key: const ValueKey('tip-switch'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.cashierAgregarPropina),
          value: _tipOn,
          onChanged: _busy
              ? null
              : (v) => setState(() {
                  _tipOn = v;
                  _error = null;
                }),
        ),
        if (_tipOn) ...[
          TextField(
            key: const ValueKey('tip-amount'),
            controller: _tipAmount,
            enabled: !_busy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l.cashierMontoPropinaS,
              errorText: amountText.isNotEmpty && tip == null
                  ? l.cashierPropinaInvalida
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Text(
            l.cashierMetodoPropina,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final m in TipValidation.methods)
                ChoiceChip(
                  key: ValueKey('tip-method-${m.name}'),
                  label: Text(m.label),
                  selected: m == _tipMethod,
                  onSelected: _busy
                      ? null
                      : (_) => setState(() {
                          _tipMethod = m;
                          if (!m.isCash) _tipCashReceived.clear();
                        }),
                ),
            ],
          ),
          // Sin efectivo en la venta, el efectivo de la propina se entrega aparte.
          if (_tipMethod.isCash && !_saleHasCash) ...[
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('tip-cash-received'),
              controller: _tipCashReceived,
              enabled: !_busy,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l.cashierEfectivoRecibidoOpcional,
                helperText: l.cashierEfectivoRecibidoAyuda,
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (total != null && tip != null)
              Builder(
                builder: (_) {
                  final handed = Money.parse(_tipCashReceived.text);
                  if (handed == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      handed < tip.amount
                          ? l.cashierFalta(context.money(tip.amount - handed))
                          : l.cashierVuelto2(
                              context.money(handed - tip.amount),
                            ),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  );
                },
              ),
          ],
          if (total != null && tip != null) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 6),
            row(l.cashierTotalConsumo, total),
            row(l.cashierPropina, tip.amount),
            row(l.cashierTotalARecibir, total + tip.amount, bold: true),
            const SizedBox(height: 4),
            Text(
              l.cashierPropinaNoEsVenta,
              style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
            ),
          ],
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(orderItemsProvider(widget.order.id));
    final total = items.value == null ? null : orderTotal(items.value!);
    final blocker = total == null ? null : _blocker(total);
    // En pago mixto el motivo se muestra siempre; en pago único, solo el error
    // devuelto por el intento de cobro.
    final shownError = _error ?? (_mixed ? blocker : null);
    return PopScope(
      canPop: !_busy,
      child: AppDialog(
        icon: Icons.point_of_sale,
        title: Text(context.l10n.cashierCobrar2(widget.order.placeLabel)),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.cashierAtendio(widget.order.waiterName)),
                  const SizedBox(height: 8),
                  items.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (e, _) => Text(ErrorMapper.map(e).message),
                    data: (list) => Column(
                      children: [
                        for (final item in list)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.quantity} × ${item.name}',
                                  ),
                                ),
                                Text(context.money(item.subtotalCents)),
                              ],
                            ),
                          ),
                        const Divider(),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                context.l10n.cashierTotal,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            Text(
                              context.money(orderTotal(list)),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: AppColors.blue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.cashierMetodoDePago,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final m in PaymentMethod.values)
                        ChoiceChip(
                          label: Text(m.label),
                          selected: !_mixed && m == _method,
                          onSelected: _busy
                              ? null
                              : (_) => setState(() {
                                  _mixed = false;
                                  _method = m;
                                  _error = null;
                                }),
                        ),
                      ChoiceChip(
                        key: const ValueKey('method-mixto'),
                        label: Text(context.l10n.cashierMixto),
                        selected: _mixed,
                        onSelected: _busy || _mixed
                            ? null
                            : (_) => _startMixed(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_mixed)
                    _mixedDetail(context, total)
                  else
                    _singleDetail(context, total),
                  const SizedBox(height: 12),
                  ReceiptSection(
                    draft: _receipt,
                    enabled: !_busy,
                    onChanged: () => setState(() {}),
                  ),
                  const SizedBox(height: 4),
                  _tipSection(context, total),
                  if (shownError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        shownError,
                        key: const ValueKey('charge-error'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: Text(context.l10n.commonBack),
          ),
          FilledButton(
            onPressed: _busy || total == null || blocker != null
                ? null
                : _charge,
            child: Text(
              _busy ? 'Cobrando…' : context.l10n.cashierConfirmarCobro,
            ),
          ),
        ],
      ),
    );
  }
}

/// Un reparto que no se puede cobrar (se muestra tal cual, sin mapearlo).
class _Invalid implements Exception {
  const _Invalid(this.message);
  final String message;
}
