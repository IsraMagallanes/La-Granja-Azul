import 'package:flutter/material.dart';

import '../../../core/validators/validators.dart';
import '../models/staff_member.dart';
import '../models/staff_status.dart';
import '../models/status_change.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../../../core/l10n/l10n.dart';

/// Modal obligatorio para suspender, dar de baja o reactivar: exige el tipo de
/// motivo, el motivo escrito y una confirmación explícita.
class StatusChangeDialog extends StatefulWidget {
  const StatusChangeDialog({
    super.key,
    required this.member,
    required this.target,
  });

  final StaffMember member;
  final StaffStatus target;

  static Future<StatusChange?> show(
    BuildContext context, {
    required StaffMember member,
    required StaffStatus target,
  }) => showDialog<StatusChange>(
    context: context,
    barrierDismissible: false,
    builder: (_) => StatusChangeDialog(member: member, target: target),
  );

  @override
  State<StatusChangeDialog> createState() => _StatusChangeDialogState();
}

class _StatusChangeDialogState extends State<StatusChangeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _detail = TextEditingController();
  LeaveReason? _reason;
  bool _confirmed = false;

  bool get _reactivating => widget.target == StaffStatus.activo;

  List<LeaveReason> get _options => widget.target == StaffStatus.suspendido
      ? const [LeaveReason.suspension, LeaveReason.otro]
      : const [LeaveReason.renuncia, LeaveReason.despido, LeaveReason.otro];

  String get _title => switch (widget.target) {
    StaffStatus.activo => 'Reactivar trabajador',
    StaffStatus.suspendido => 'Suspender trabajador',
    StaffStatus.baja => 'Dar de baja',
  };

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || !_confirmed) return;
    Navigator.pop(
      context,
      StatusChange(
        newStatus: widget.target,
        reason: _reactivating ? null : _reason,
        detail: _detail.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      icon: Icons.person_off_outlined,
      tone: _reactivating ? AppDialogTone.normal : AppDialogTone.danger,
      title: Text(_title),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: FieldColumn(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.member.nombreCompleto,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  _reactivating
                      ? context.l10n.staffRecuperaElAccesoA
                      : context.l10n.staffBloqueaElAccesoA,
                ),
                const SizedBox(height: 16),
                if (!_reactivating)
                  AppDropdown<LeaveReason>(
                    initialValue: _reason,
                    decoration: InputDecoration(
                      labelText: context.l10n.staffTipoDeMotivo,
                    ),
                    items: [
                      for (final r in _options)
                        DropdownMenuItem(value: r, child: Text(r.label)),
                    ],
                    validator: (v) =>
                        v == null ? context.l10n.staffSeleccionaUnMotivo : null,
                    onChanged: (v) => setState(() => _reason = v),
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _detail,
                  maxLines: 4,
                  maxLength: 1000,
                  decoration: InputDecoration(
                    labelText: context.l10n.staffMotivoConfidencial,
                    helperText: context.l10n.staffSoloLoVeraEl,
                  ),
                  validator: Validators.motivo,
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _confirmed,
                  onChanged: (v) => setState(() => _confirmed = v ?? false),
                  title: Text(context.l10n.staffConfirmoQueDeseoRealizar),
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
        FilledButton(
          onPressed: _confirmed ? _submit : null,
          child: Text(
            _reactivating
                ? context.l10n.staffReactivar
                : context.l10n.orderConfirmar,
          ),
        ),
      ],
    );
  }
}
