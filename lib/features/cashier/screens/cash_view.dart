import '../../../core/format/money.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/lima_time.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../orders/widgets/order_async_view.dart';
import '../controllers/cash_providers.dart';
import '../models/cash_models.dart';
import '../models/tip.dart';
import '../widgets/cash_dialogs.dart';
import '../../../core/l10n/l10n.dart';

/// Apertura, movimientos y cierre de la caja.
class CashView extends ConsumerWidget {
  const CashView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => OrderAsyncView(
    value: ref.watch(openBoxProvider),
    onRetry: () => ref.invalidate(openBoxProvider),
    builder: (box) => PageBody(
      child: box == null ? const _OpenBox() : _OpenBoxPanel(box: box),
    ),
  );
}

class _OpenBox extends ConsumerStatefulWidget {
  const _OpenBox();
  @override
  ConsumerState<_OpenBox> createState() => _OpenBoxState();
}

class _OpenBoxState extends ConsumerState<_OpenBox> {
  final _initial = TextEditingController(text: '0.00');
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _initial.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final session = ref.read(sessionProvider).value;
    final cents = Money.parse(_initial.text);
    if (session is! Authenticated) return;
    if (cents == null) {
      setState(() => _error = context.l10n.cashierEnterOpeningFloat);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(cashServiceProvider)
          .openBox(cents, actorUid: session.user.uid);
    } catch (e) {
      if (mounted) setState(() => _error = ErrorMapper.map(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      SectionHeader(
        title: context.l10n.navCashier,
        subtitle: context.l10n.cashierLaCajaEstaCerrada,
      ),
      PanelCard(
        title: context.l10n.cashierAbrirCaja,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _initial,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: context.l10n.cashierFondoInicialEnEfectivoS,
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: const Icon(Icons.lock_open),
              onPressed: _busy ? null : _open,
              label: Text(_busy ? 'Abriendo…' : context.l10n.cashierAbrirCaja),
            ),
          ],
        ),
      ),
    ],
  );
}

class _OpenBoxPanel extends ConsumerWidget {
  const _OpenBoxPanel({required this.box});
  final CashBox box;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = ref.watch(boxPaymentsProvider(box.id));
    final movements = ref.watch(boxMovementsProvider(box.id));
    final tips = ref.watch(boxTipsProvider(box.id));
    final tipList = tips.value ?? const <Tip>[];
    final paymentList = payments.value ?? const <Payment>[];
    final movementList = movements.value ?? const <CashMovement>[];
    final summary = CashSummary.from(
      initial: box.initial,
      payments: paymentList,
      movements: movementList,
      tips: tipList,
    );
    final loaded = payments.hasValue && movements.hasValue && tips.hasValue;
    final opened = box.openedAt == null
        ? ''
        : ' · ${context.l10n.cashierSince(LimaTime.formatDateTime(box.openedAt!))}';
    return ListView(
      children: [
        SectionHeader(
          title: context.l10n.cashierCajaAbierta,
          subtitle: context.l10n.cashierAbiertaPorHoraDe(
            box.openedByName,
            opened,
          ),
        ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (icon, label, value) in [
              (
                Icons.savings,
                context.l10n.cashierOpeningFloat,
                summary.initial,
              ),
              (
                Icons.payments,
                context.l10n.cashierCashSales,
                summary.cashSales,
              ),
              (
                Icons.credit_card,
                context.l10n.cashierOtherSalesLabel,
                summary.otherSales,
              ),
              (
                Icons.volunteer_activism,
                context.l10n.cashierPropinasEn(PaymentMethod.efectivo.label),
                summary.cashTips,
              ),
              (Icons.south_west, context.l10n.cashierIncome, summary.income),
              (
                Icons.north_east,
                context.l10n.cashierExpenses,
                summary.expenses,
              ),
              (
                Icons.account_balance_wallet,
                context.l10n.cashierExpectedCash,
                summary.expectedCash,
              ),
            ])
              SizedBox(
                width: 210,
                child: StatCard(
                  icon: icon,
                  label: label,
                  value: context.money(value),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.south_west),
              onPressed: () => showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) =>
                    MovementDialog(box: box, type: MovementType.ingreso),
              ),
              label: Text(context.l10n.cashierRegistrarIngreso),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.north_east),
              onPressed: () => showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) =>
                    MovementDialog(box: box, type: MovementType.egreso),
              ),
              label: Text(context.l10n.cashierRegistrarEgreso),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.lock),
              onPressed: loaded
                  ? () => showDialog<void>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => CloseBoxDialog(
                        box: box,
                        payments: paymentList,
                        movements: movementList,
                        tips: tipList,
                      ),
                    )
                  : null,
              label: Text(context.l10n.cashierCerrarCaja),
            ),
          ],
        ),
        const SizedBox(height: 16),
        PanelCard(
          title: context.l10n.cashierMovimientosDeLaCaja,
          child: movementList.isEmpty
              ? Text(context.l10n.cashierSinIngresosNiEgresosRegistrados)
              : Column(
                  children: [
                    for (final m in movementList)
                      ListTile(
                        dense: true,
                        leading: Icon(
                          m.type == MovementType.ingreso
                              ? Icons.south_west
                              : Icons.north_east,
                          color: m.type == MovementType.ingreso
                              ? AppColors.successFg
                              : AppColors.dangerFg,
                        ),
                        title: Text(m.concept),
                        subtitle: Text(
                          '${m.byName}${m.at == null ? '' : ' · ${LimaTime.formatTime(m.at!)}'}',
                        ),
                        trailing: Text(
                          '${m.type == MovementType.egreso ? '−' : '+'}${context.money(m.amount)}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
