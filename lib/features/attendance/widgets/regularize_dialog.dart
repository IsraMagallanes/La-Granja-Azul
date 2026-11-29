import 'package:flutter/material.dart';

import '../../../core/time/lima_time.dart';
import '../../../core/validators/validators.dart';
import '../../staff/models/staff_member.dart';
import '../models/attendance_models.dart';
import 'pickers.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../../../core/l10n/l10n.dart';

class RegularizeInput {
  const RegularizeInput({
    required this.member,
    required this.entrada,
    required this.salida,
    required this.motivo,
    required this.supervised,
  });

  final StaffMember member;
  final DateTime entrada;
  final DateTime? salida;
  final String motivo;
  final bool supervised;
}

/// Regularización de marcaciones: motivo obligatorio. Sirve también para la
/// marcación supervisada de trabajadores sin celular.
class RegularizeDialog extends StatefulWidget {
  const RegularizeDialog({
    super.key,
    required this.candidates,
    this.record,
    this.initialMember,
  });

  /// Trabajadores sobre los que quien regulariza tiene permiso.
  final List<StaffMember> candidates;

  /// Registro a corregir; `null` crea uno nuevo.
  final AttendanceRecord? record;
  final StaffMember? initialMember;

  static Future<RegularizeInput?> show(
    BuildContext context, {
    required List<StaffMember> candidates,
    AttendanceRecord? record,
    StaffMember? initialMember,
  }) => showDialog<RegularizeInput>(
    context: context,
    builder: (_) => RegularizeDialog(
      candidates: candidates,
      record: record,
      initialMember: initialMember,
    ),
  );

  @override
  State<RegularizeDialog> createState() => _RegularizeDialogState();
}

class _RegularizeDialogState extends State<RegularizeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _motivo = TextEditingController();
  late StaffMember? _member =
      widget.initialMember ??
      widget.candidates.where((m) => m.uid == widget.record?.uid).firstOrNull;
  late DateTime? _entrada = widget.record?.entrada;
  late DateTime? _salida = widget.record?.salida;
  bool _supervised = false;
  String? _error;

  bool get _editing => widget.record != null;

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_member == null || _entrada == null) {
      setState(() => _error = context.l10n.attendanceSeleccionaElTrabajadorY);
      return;
    }
    Navigator.pop(
      context,
      RegularizeInput(
        member: _member!,
        entrada: _entrada!,
        salida: _salida,
        motivo: _motivo.text.trim(),
        supervised: _supervised,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      icon: Icons.history_toggle_off,
      title: Text(
        _editing
            ? context.l10n.attendanceRegularizarMarcacion
            : context.l10n.attendanceRegistrarMarcacion,
      ),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: FieldColumn(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppDropdown<StaffMember>(
                  initialValue: _member,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: context.l10n.attendanceTrabajador,
                  ),
                  items: [
                    for (final m in widget.candidates)
                      DropdownMenuItem(value: m, child: Text(m.nombreCompleto)),
                  ],
                  onChanged: _editing
                      ? null
                      : (v) => setState(() => _member = v),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.attendanceEntradaHoraDeLima),
                  subtitle: Text(
                    _entrada == null
                        ? context.l10n.attendanceSinDefinir
                        : LimaTime.formatDateTime(_entrada!),
                  ),
                  trailing: const Icon(Icons.schedule),
                  onTap: () async {
                    final v = await pickLimaDateTime(
                      context,
                      initial: _entrada,
                    );
                    if (v != null) setState(() => _entrada = v);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.attendanceSalidaOpcional),
                  subtitle: Text(
                    _salida == null
                        ? context.l10n.attendanceSinSalidaJornadaAbierta
                        : LimaTime.formatDateTime(_salida!),
                  ),
                  trailing: _salida == null
                      ? const Icon(Icons.schedule)
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() => _salida = null),
                        ),
                  onTap: () async {
                    final v = await pickLimaDateTime(
                      context,
                      initial: _salida ?? _entrada,
                    );
                    if (v != null) setState(() => _salida = v);
                  },
                ),
                if (!_editing)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _supervised,
                    onChanged: (v) => setState(() => _supervised = v ?? false),
                    title: Text(context.l10n.attendanceMarcacionSupervisada),
                    subtitle: Text(context.l10n.attendanceParaQuienNoTiene),
                  ),
                TextFormField(
                  controller: _motivo,
                  maxLines: 3,
                  maxLength: 500,
                  decoration: InputDecoration(
                    labelText: context.l10n.attendanceMotivoObligatorio,
                  ),
                  validator: Validators.motivo,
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
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(context.l10n.commonSave)),
      ],
    );
  }
}
