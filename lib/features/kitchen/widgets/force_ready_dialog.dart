import 'package:flutter/material.dart';

import '../../inventory/models/inventory_models.dart';
import '../../inventory/services/consumption_planner.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/l10n/l10n.dart';

/// Pide a un administrador el motivo para marcar «Listo» un pedido al que le
/// falta stock. Devuelve el motivo, o null si cancela.
class ForceReadyDialog extends StatefulWidget {
  const ForceReadyDialog({super.key, required this.shortages});
  final List<StockShortage> shortages;

  static const minReason = 10;

  static String? validate(String? v) {
    final length = (v ?? '').trim().length;
    return length < minReason || length > 200
        ? 'Motivo de $minReason a 200 caracteres.'
        : null;
  }

  @override
  State<ForceReadyDialog> createState() => _ForceReadyDialogState();
}

class _ForceReadyDialogState extends State<ForceReadyDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppDialog(
    icon: Icons.warning_amber_rounded,
    tone: AppDialogTone.danger,
    title: Text(context.l10n.kitchenFaltaStock),
    content: SingleChildScrollView(
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.kitchenSiFuerzasElListo),
            const SizedBox(height: 8),
            for (final s in widget.shortages)
              Text(
                context.l10n.kitchenNecesitaHayFaltan(
                  s.supply.name,
                  Qty.format(s.needed),
                  s.supply.unit.label,
                  s.supply.stockLabel,
                  Qty.format(s.missing),
                ),
              ),
            TextFormField(
              controller: _reason,
              autofocus: true,
              maxLength: 200,
              decoration: InputDecoration(
                labelText: context.l10n.attendanceMotivo,
              ),
              validator: ForceReadyDialog.validate,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.commonCancel),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, _reason.text.trim());
          }
        },
        child: Text(context.l10n.kitchenForzarListo),
      ),
    ],
  );
}
