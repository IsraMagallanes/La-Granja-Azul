import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Tono de un diálogo: `danger` para bajas, suspensiones y cancelaciones.
enum AppDialogTone { normal, danger }

/// Diálogo estándar de la aplicación. Sustituye al `AlertDialog` básico con el
/// mismo contrato (`title`, `content`, `actions`) y le añade un encabezado con
/// icono y subtítulo opcionales, separación clara entre secciones y un pie de
/// acciones con el botón secundario enmarcado.
///
/// Sigue construyendo un `AlertDialog`, de modo que el comportamiento (foco,
/// cierre, desplazamiento) es el de siempre.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    this.content,
    this.actions,
    this.icon,
    this.subtitle,
    this.tone = AppDialogTone.normal,
    this.contentPadding,
  });

  final Widget title;
  final Widget? content;
  final List<Widget>? actions;

  /// Icono del encabezado; por defecto, ninguno.
  final IconData? icon;

  /// Frase breve bajo el título que explica para qué sirve la ventana.
  final String? subtitle;
  final AppDialogTone tone;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final danger = tone == AppDialogTone.danger;
    final accent = danger ? AppColors.dangerFg : AppColors.blue;
    final soft = danger ? AppColors.dangerBg : AppColors.blueSoft;
    final theme = Theme.of(context);
    final secondary = theme.copyWith(
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size(88, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
          side: BorderSide(color: AppColors.palette.fieldBorder, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
    return AlertDialog(
      clipBehavior: Clip.antiAlias,
      titlePadding: EdgeInsets.zero,
      title: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DefaultTextStyle.merge(
                    style: TextStyle(
                      color: danger ? accent : AppColors.heading,
                    ),
                    child: title,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      contentPadding:
          contentPadding ?? const EdgeInsets.fromLTRB(24, 22, 24, 8),
      content: content,
      actionsPadding: const EdgeInsets.fromLTRB(24, 16, 24, 22),
      buttonPadding: const EdgeInsets.symmetric(horizontal: 4),
      actionsOverflowButtonSpacing: 10,
      actions: actions == null
          ? null
          : [for (final a in actions!) Theme(data: secondary, child: a)],
    );
  }
}
