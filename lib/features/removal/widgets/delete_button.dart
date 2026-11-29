import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../controllers/removal_providers.dart';
import '../models/removal_models.dart';
import '../../users/models/app_user.dart';

/// Ícono de eliminar (junto al de editar). Solo se construye para Superadmin y
/// Admin; para los demás roles no deja nada en pantalla. Pide confirmación,
/// ejecuta [onRemove] y avisa del resultado con un SnackBar.
class DeleteIconButton extends ConsumerWidget {
  const DeleteIconButton({
    super.key,
    required this.name,
    required this.onRemove,
    this.tooltip,
  });

  /// Nombre del registro, para el diálogo y el aviso.
  final String name;

  /// Elimina el registro con el [AppUser] de la sesión (el servicio revisa el rol).
  final Future<RemovalResult> Function(AppUser actor) onRemove;
  final String? tooltip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(canRemoveProvider)) return const SizedBox.shrink();
    return IconButton(
      tooltip: tooltip ?? context.l10n.removalEliminar,
      icon: Icon(Icons.delete_outline, color: AppColors.dangerFg),
      onPressed: () => _confirmAndRemove(context, ref),
    );
  }

  Future<void> _confirmAndRemove(BuildContext context, WidgetRef ref) async {
    final session = ref.read(sessionProvider).value;
    if (session is! Authenticated) return;
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.removalConfirmTitulo(name)),
        content: Text(l.removalConfirmMensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.dangerFg),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.removalEliminar),
          ),
        ],
      ),
    );
    if (ok != true) return;
    String message;
    try {
      final result = await onRemove(session.user);
      message = result.logical
          ? l.removalEliminadoConHistorial(result.name)
          : l.removalEliminado(result.name);
    } catch (error) {
      message = ErrorMapper.map(error).message;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
