import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../auth/controllers/auth_providers.dart';
import '../controllers/staff_providers.dart';
import '../models/staff_draft.dart';
import '../services/staff_service.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/l10n/l10n.dart';

/// Resumen del alta: qué correos de activación aceptó Firebase, aviso de
/// restricción y botón para enviar la bienvenida por WhatsApp (envío manual).
/// Solo se cierra con «Finalizar», para no perder estas opciones por un toque
/// accidental fuera del diálogo.
class CreatedStaffDialog extends ConsumerStatefulWidget {
  const CreatedStaffDialog({
    super.key,
    required this.draft,
    required this.result,
  });

  final StaffDraft draft;
  final CreateStaffResult result;

  @override
  ConsumerState<CreatedStaffDialog> createState() => _CreatedStaffDialogState();
}

class _CreatedStaffDialogState extends ConsumerState<CreatedStaffDialog> {
  late bool _resetOk = widget.result.resetEmailSent;
  bool _retrying = false;
  String? _retryMessage;

  Future<void> _retryReset() async {
    setState(() {
      _retrying = true;
      _retryMessage = null;
    });
    final outcome = await ref
        .read(emailRequesterProvider)
        .sendPasswordReset(widget.draft.emailNormalizado);
    if (!mounted) return;
    setState(() {
      _retrying = false;
      _resetOk = _resetOk || outcome.ok;
      _retryMessage = outcome.message;
    });
  }

  Future<void> _openWhatsApp() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(whatsAppInviteProvider)
          .send(celular: widget.draft.celular, nombres: widget.draft.nombres);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ErrorMapper.map(e).message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    Widget line(bool ok, String okText, String failText, {Widget? action}) =>
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            ok ? Icons.mark_email_read : Icons.error_outline,
            color: ok ? null : error,
          ),
          title: Text(ok ? okText : failText),
          subtitle: ok ? null : action,
        );
    final draft = widget.draft;
    return AppDialog(
      icon: Icons.check_circle_outline,
      title: Text(context.l10n.staffTrabajadorRegistrado),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${draft.nombres} ${draft.apellidos}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(context.l10n.staffEstadoPendienteDeActivacion),
            const SizedBox(height: 8),
            line(
              _resetOk,
              context.l10n.staffCorreoParaCrearContrasena,
              context.l10n.staffNoSeConfirmoEl,
              action: Align(
                alignment: Alignment.centerLeft,
                child: _retrying
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : TextButton(
                        onPressed: _retryReset,
                        child: Text(context.l10n.staffReintentarEnvio),
                      ),
              ),
            ),
            line(
              widget.result.verificationSent,
              context.l10n.staffCorreoDeVerificacionFirebase,
              context.l10n.staffNoSeConfirmoLa,
            ),
            if (_retryMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(_retryMessage!),
              ),
            if (widget.result.restriction != null)
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(context.l10n.staffAvisoEsteDocumentoTiene),
              ),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          icon: const Icon(Icons.chat),
          label: Text(context.l10n.staffEnviarBienvenidaPorWhatsapp),
          onPressed: _openWhatsApp,
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.staffFinalizar),
        ),
      ],
    );
  }
}
