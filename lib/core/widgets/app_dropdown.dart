import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Desplegable estándar de la aplicación. Envuelve a
/// [DropdownButtonFormField] (misma validación y comportamiento) con el
/// aspecto de la marca: menú blanco de esquinas redondeadas con sombra azulada,
/// opciones de altura cómoda, y un chevron azul dentro de un círculo claro.
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.items,
    required this.onChanged,
    this.initialValue,
    this.validator,
    this.decoration = const InputDecoration(),
    this.isExpanded = true,
    this.hint,
    this.selectedItemBuilder,
    this.autovalidateMode,
  });

  final List<DropdownMenuItem<T>>? items;
  final ValueChanged<T?>? onChanged;
  final T? initialValue;
  final FormFieldValidator<T>? validator;
  final InputDecoration decoration;
  final bool isExpanded;
  final Widget? hint;
  final DropdownButtonBuilder? selectedItemBuilder;
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return Theme(
      data: Theme.of(context).copyWith(
        focusColor: AppColors.blueSoft,
        hoverColor: AppColors.blueSoft.withValues(alpha: .6),
        highlightColor: AppColors.blueSoft,
      ),
      child: DropdownButtonFormField<T>(
        initialValue: initialValue,
        items: items,
        onChanged: onChanged,
        validator: validator,
        decoration: decoration,
        isExpanded: isExpanded,
        hint: hint,
        selectedItemBuilder: selectedItemBuilder,
        autovalidateMode: autovalidateMode,
        borderRadius: BorderRadius.circular(16),
        dropdownColor: AppColors.surface,
        elevation: 8,
        menuMaxHeight: 340,
        itemHeight: null,
        focusColor: AppColors.blueSoft,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w500),
        icon: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: enabled ? AppColors.blueSoft : AppColors.blueMist,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 22,
            color: enabled ? AppColors.blue : AppColors.inkMuted,
          ),
        ),
      ),
    );
  }
}
