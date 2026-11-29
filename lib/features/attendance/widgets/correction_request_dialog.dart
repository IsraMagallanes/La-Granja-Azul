import 'package:flutter/material.dart';

import '../../../core/time/lima_time.dart';
import '../../../core/validators/validators.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../../../core/l10n/l10n.dart';

class CorrectionInput {
  const CorrectionInput(this.fecha, this.tipo, this.motivo);

  final String fecha;
  final String tipo;
  final String motivo;
}

/// Solicitud de corrección del trabajador (no modifica la asistencia: la
/// resuelve quien está autorizado a regularizar).
class CorrectionRequestDialog extends StatefulWidget {
  const CorrectionRequestDialog({super.key});

  static Future<CorrectionInput?> show(BuildContext context) =>
      showDialog<CorrectionInput>(
        context: context,
        builder: (_) => const CorrectionRequestDialog(),
      );

  @override
  State<CorrectionRequestDialog> createState() =>
      _CorrectionRequestDialogState();
}

class _CorrectionRequestDialogState extends State<CorrectionRequestDialog> {
  final _formKey = GlobalKey<FormState>();
  final _motivo = TextEditingController();
  DateTime _date = DateTime.now();
  String _tipo = 'entrada';

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      icon: Icons.edit_calendar_outlined,
      title: Text(context.l10n.attendanceSolicitarCorreccion),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: FieldColumn(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.attendanceFecha),
                subtitle: Text(LimaTime.dateKey(_date)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime.now().subtract(
                      const Duration(days: 60),
                    ),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              AppDropdown<String>(
                initialValue: _tipo,
                decoration: InputDecoration(
                  labelText: context.l10n.attendanceQueCorregir,
                ),
                items: [
                  DropdownMenuItem(
                    value: 'entrada',
                    child: Text(context.l10n.attendanceEntrada),
                  ),
                  DropdownMenuItem(
                    value: 'salida',
                    child: Text(context.l10n.attendanceSalida),
                  ),
                  DropdownMenuItem(
                    value: 'ambas',
                    child: Text(context.l10n.attendanceEntradaYSalida),
                  ),
                ],
                onChanged: (v) => setState(() => _tipo = v!),
              ),
              TextFormField(
                controller: _motivo,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(
                  labelText: context.l10n.attendanceMotivo,
                ),
                validator: Validators.motivo,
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
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              CorrectionInput(
                '${_date.year.toString().padLeft(4, '0')}-'
                '${_date.month.toString().padLeft(2, '0')}-'
                '${_date.day.toString().padLeft(2, '0')}',
                _tipo,
                _motivo.text.trim(),
              ),
            );
          },
          child: Text(context.l10n.attendanceEnviar),
        ),
      ],
    );
  }
}
