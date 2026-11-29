import '../../../core/format/money.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../controllers/cash_providers.dart';
import '../models/cash_models.dart';
import '../models/tip.dart';
import '../services/cash_service.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/l10n/l10n.dart';

/// Ingreso o egreso de efectivo de la caja abierta (con su concepto).
class MovementDialog extends ConsumerStatefulWidget {
  const MovementDialog({super.key, required this.box, required this.type});
  final CashBox box;
  final MovementType type;
  @override
  ConsumerState<MovementDialog> createState() => _MovementDialogState();
}

class _MovementDialogState extends ConsumerState<MovementDialog> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _concept = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _concept.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final session = ref.read(sessionProvider).value;
    if (session is! Authenticated) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(cashServiceProvider)
          .addMovement(
            widget.box,
            widget.type,
            Money.parse(_amount.text)!,
            _concept.text,
            actorUid: session.user.uid,
          );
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
      icon: Icons.payments_outlined,
      title: Text(
        context.l10n.cashierRegistrar(widget.type.label.toLowerCase()),
      ),
      content: Form(
        key: _form,
        child: FieldColumn(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: context.l10n.cashierMontoS,
              ),
              validator: Money.validate,
            ),
            TextFormField(
              controller: _concept,
              maxLength: 120,
              decoration: InputDecoration(
                labelText: context.l10n.cashierConcepto,
              ),
              validator: CashValidation.concept,
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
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

/// Cierre de caja: efectivo contado contra el esperado. Si no cuadra, exige
/// una nota. El cierre es definitivo.
class CloseBoxDialog extends ConsumerStatefulWidget {
  const CloseBoxDialog({
    super.key,
    required this.box,
    required this.payments,
    required this.movements,
    this.tips = const [],
  });
  final CashBox box;
  final List<Payment> payments;
  final List<CashMovement> movements;
  final List<Tip> tips;
  @override
  ConsumerState<CloseBoxDialog> createState() => _CloseBoxDialogState();
}

class _CloseBoxDialogState extends ConsumerState<CloseBoxDialog> {
  final _counted = TextEditingController();
  final _notes = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _counted.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _close(CashSummary summary) async {
    final session = ref.read(sessionProvider).value;
    final counted = Money.parse(_counted.text);
    if (session is! Authenticated) return;
    if (counted == null) {
      setState(() => _error = context.l10n.cashierEnterCountedCash);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(cashServiceProvider)
          .closeBox(
            widget.box,
            countedCents: counted,
            payments: widget.payments,
            movements: widget.movements,
            tips: widget.tips,
            notes: _notes.text,
            actorUid: session.user.uid,
          );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = ErrorMapper.map(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = CashSummary.from(
      initial: widget.box.initial,
      payments: widget.payments,
      movements: widget.movements,
      tips: widget.tips,
    );
    final counted = Money.parse(_counted.text);
    final difference = counted == null ? null : counted - summary.expectedCash;
    Widget line(String label, int cents, {bool bold = false}) => Row(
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
    return PopScope(
      canPop: !_busy,
      child: AppDialog(
        icon: Icons.lock_outline,
        title: Text(context.l10n.cashierCerrarCaja),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: FieldColumn(
              mainAxisSize: MainAxisSize.min,
              children: [
                line(context.l10n.cashierOpeningFloat, summary.initial),
                line(context.l10n.cashierCashSales, summary.cashSales),
                line(
                  context.l10n.cashierPropinasEn(PaymentMethod.efectivo.label),
                  summary.cashTips,
                ),
                line(context.l10n.cashierIncome, summary.income),
                line(context.l10n.cashierExpenses, -summary.expenses),
                const Divider(),
                line(
                  context.l10n.cashierExpectedCash,
                  summary.expectedCash,
                  bold: true,
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.cashierOtrasVentasTarjetaYape(
                    context.money(summary.otherSales),
                    summary.salesCount,
                  ),
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 8),
                // Propinas por método: no son ventas. La de efectivo ya está en
                // el esperado; Yape y Plin no pasan por el cajón.
                for (final m in TipValidation.methods)
                  if (!m.isCash)
                    line(
                      context.l10n.cashierPropinasEn(m.label),
                      summary.tipsByMethod[m] ?? 0,
                    ),
                Text(
                  context.l10n.cashierPropinasCierreNota,
                  style: const TextStyle(fontSize: 12),
                ),
                TextField(
                  controller: _counted,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: context.l10n.cashierEfectivoContadoS,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 6),
                Text(
                  difference == null
                      ? context.l10n.cashierDifferenceNone
                      : difference == 0
                      ? context.l10n.cashierCuadraExactamente
                      : difference > 0
                      ? context.l10n.cashierSobran(context.money(difference))
                      : context.l10n.cashierFaltan(context.money(-difference)),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: difference == null || difference == 0
                        ? null
                        : Theme.of(context).colorScheme.error,
                  ),
                ),
                TextField(
                  controller: _notes,
                  maxLength: 200,
                  decoration: InputDecoration(
                    labelText: difference != null && difference != 0
                        ? context.l10n.cashierMotivoDeLaDiferencia
                        : context.l10n.reservationNotasOpcional,
                  ),
                ),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: Text(context.l10n.commonBack),
          ),
          FilledButton(
            onPressed: _busy ? null : () => _close(summary),
            child: Text(_busy ? 'Cerrando…' : context.l10n.cashierCerrarCaja),
          ),
        ],
      ),
    );
  }
}
