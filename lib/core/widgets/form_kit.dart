import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../../core/l10n/l10n.dart';

/// Separación vertical estándar entre campos de un formulario.
const double kFieldGap = 16;

/// Separación vertical entre secciones de un formulario.
const double kSectionGap = 26;

/// Sección de un formulario: título con marca azul, subtítulo opcional y sus
/// campos con separación uniforme. Agrupa datos relacionados (identidad,
/// contacto, acceso…) para que un formulario largo se pueda recorrer.
class FormSection extends StatelessWidget {
  const FormSection({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.blue,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: text.titleSmall?.copyWith(
                  color: AppColors.heading,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(left: 14, top: 4),
            child: Text(
              subtitle!,
              style: text.bodySmall?.copyWith(
                color: AppColors.inkMuted,
                height: 1.35,
              ),
            ),
          ),
        const SizedBox(height: 14),
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: kFieldGap),
          children[i],
        ],
      ],
    );
  }
}

/// Pila de secciones con la separación estándar entre ellas.
class FormStack extends StatelessWidget {
  const FormStack({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) const SizedBox(height: kSectionGap),
        children[i],
      ],
    ],
  );
}

/// Campos en una misma fila cuando hay ancho (escritorio, tablet) y apilados
/// cuando no (celular).
class FormRow extends StatelessWidget {
  const FormRow({
    super.key,
    required this.children,
    this.breakpoint = 440,
    this.flex,
  });

  final List<Widget> children;

  /// Ancho disponible a partir del cual los campos van lado a lado.
  final double breakpoint;

  /// Proporción de cada columna (por defecto, iguales).
  final List<int>? flex;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      if (c.maxWidth < breakpoint) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: kFieldGap),
              children[i],
            ],
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 14),
            Expanded(flex: flex?[i] ?? 1, child: children[i]),
          ],
        ],
      );
    },
  );
}

/// Aviso breve sobre qué campos son obligatorios.
class FormLegend extends StatelessWidget {
  const FormLegend({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: EdgeInsets.only(top: 1),
        child: Icon(Icons.info_outline, size: 16, color: AppColors.inkMuted),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          message ?? context.l10n.commonTodosLosCamposSon,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.inkMuted),
        ),
      ),
    ],
  );
}

/// Campo de solo lectura que abre un selector (fecha, hora…) al tocarlo, con
/// el mismo aspecto que los demás campos del formulario.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.icon = Icons.calendar_today_outlined,
    this.helper,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final IconData icon;
  final String? helper;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: InputDecorator(
      isEmpty: false,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        suffixIcon: Icon(icon, size: 20, color: AppColors.blue),
        enabled: onTap != null,
      ),
      child: Text(value),
    ),
  );
}

/// Recuadro informativo dentro de un formulario o diálogo (avisos, resúmenes).
class InfoBanner extends StatelessWidget {
  const InfoBanner(
    this.message, {
    super.key,
    this.icon = Icons.info_outline,
    this.danger = false,
  });

  final String message;
  final IconData icon;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fg = danger ? AppColors.dangerFg : AppColors.blueDark;
    return Semantics(
      liveRegion: danger,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: danger ? AppColors.dangerBg : AppColors.blueSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: Icon(icon, size: 20, color: fg)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: fg, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Columna de campos con la separación estándar ([kFieldGap]) entre hijos.
/// Los `SizedBox` de solo altura se respetan como separadores propios y no
/// reciben espacio adicional.
class FieldColumn extends StatelessWidget {
  const FieldColumn({
    super.key,
    required this.children,
    this.mainAxisSize = MainAxisSize.max,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  final List<Widget> children;
  final MainAxisSize mainAxisSize;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;

  static bool _spacer(Widget w) =>
      w is SizedBox && w.child == null && w.width == null;

  @override
  Widget build(BuildContext context) {
    final spaced = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0 && !_spacer(children[i]) && !_spacer(children[i - 1])) {
        spaced.add(const SizedBox(height: kFieldGap));
      }
      spaced.add(children[i]);
    }
    return Column(
      mainAxisSize: mainAxisSize,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: spaced,
    );
  }
}
