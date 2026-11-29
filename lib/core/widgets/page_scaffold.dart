import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Contenido de un módulo: ancho máximo y márgenes que se adaptan a celular,
/// tablet y escritorio. Los módulos nuevos deben envolverse en este widget.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child, this.maxWidth = 1100});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = width < 600 ? 16.0 : 24.0;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 16),
          child: child,
        ),
      ),
    );
  }
}

/// Título de sección con subtítulo opcional.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: text.headlineSmall?.copyWith(
                color: AppColors.heading,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
        ],
      ),
    );
  }
}

/// Estado vacío o de error con la marca: icono sobre círculo azul claro.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.blueMist,
                  border: Border.all(color: AppColors.blueSoft, width: 8),
                ),
                child: ExcludeSemantics(
                  child: Icon(icon, size: 38, color: AppColors.blue),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(
                  color: AppColors.blueDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ],
              if (action != null) ...[const SizedBox(height: 16), action!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Título de pantalla con sus acciones: en fila cuando hay espacio y en
/// columna (acciones que saltan de línea) en celulares o con texto grande.
class HeaderWithActions extends StatelessWidget {
  const HeaderWithActions({
    super.key,
    required this.header,
    required this.actions,
  });

  final Widget header;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return header;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 560 || scale > 1.3) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header,
              Wrap(spacing: 8, runSpacing: 8, children: actions),
              const SizedBox(height: 12),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: header),
            for (final a in actions) ...[a, const SizedBox(width: 8)],
          ],
        );
      },
    );
  }
}
