import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tema de la aplicación: claro (azul y blanco) u oscuro (azul noche), con la
/// misma identidad de marca.
///
/// Toda la apariencia de formularios, diálogos, selectores, tablas y botones
/// sale de aquí: los módulos no deben redefinir estos estilos.
abstract final class AppTheme {
  static const double radius = 14;

  /// Radio de campos y botones; los diálogos y selectores usan [dialogRadius].
  static const double controlRadius = 12;
  static const double dialogRadius = 20;

  static ThemeData get light => build();

  static ThemeData get dark => build(palette: AppPalette.dark);

  /// `fontFamily` solo lo usan las pruebas visuales; en la app se usa la
  /// tipografía predeterminada de cada plataforma.
  static ThemeData build({
    String? fontFamily,
    AppPalette palette = AppPalette.light,
  }) {
    final p = palette;
    final dark = p.brightness == Brightness.dark;
    final base = Typography.material2021();
    final text = (dark ? base.white : base.black).apply(
      bodyColor: p.ink,
      displayColor: p.ink,
      fontFamily: fontFamily,
    );
    final scheme =
        ColorScheme.fromSeed(
          seedColor: p.blue,
          brightness: p.brightness,
        ).copyWith(
          primary: p.blue,
          onPrimary: AppColors.white,
          primaryContainer: p.blueSoft,
          onPrimaryContainer: p.blueDark,
          surface: p.surface,
          onSurface: p.ink,
          onSurfaceVariant: p.inkMuted,
          surfaceContainerLowest: p.surface,
          surfaceContainerLow: p.blueMist,
          surfaceContainer: p.blueMist,
          surfaceContainerHigh: p.blueSoft,
          outline: p.line,
          outlineVariant: p.line,
          error: p.dangerFg,
        );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(controlRadius),
    );
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    final dialogShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(dialogRadius),
    );
    OutlineInputBorder border(Color color, [double width = 1.2]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: color, width: width),
        );
    final buttonText = text.labelLarge!.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 15,
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 22, vertical: 14);
    final fieldBorder = p.fieldBorder;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.blueMist,
      canvasColor: p.surface,
      textTheme: text,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.blue,
        unselectedLabelColor: p.inkMuted,
        indicatorColor: p.blue,
        dividerColor: p.line,
        labelStyle: TextStyle(fontWeight: FontWeight.w700),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(p.blueMist),
        headingRowHeight: 48,
        dataRowMinHeight: 52,
        dataRowMaxHeight: 68,
        horizontalMargin: 16,
        columnSpacing: 28,
        headingTextStyle: TextStyle(
          color: p.inkMuted,
          fontWeight: FontWeight.w700,
          fontSize: 13,
          letterSpacing: .2,
        ),
        dataTextStyle: TextStyle(color: p.ink, fontSize: 14),
        dividerThickness: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.blue,
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.blue,
        foregroundColor: AppColors.white,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.navy,
        contentTextStyle: text.bodyMedium!.copyWith(color: AppColors.white),
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.all(16),
        shape: shape,
        actionTextColor: AppColors.accentYellow,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: cardShape.copyWith(side: BorderSide(color: p.line)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? p.blueMist : p.surface,
        ),
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        alignLabelWithHint: true,
        labelStyle: TextStyle(
          color: p.inkMuted,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (s) => TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: s.contains(WidgetState.error) ? p.dangerFg : p.blueDark,
          ),
        ),
        hintStyle: TextStyle(color: p.inkMuted.withValues(alpha: .7)),
        helperStyle: TextStyle(color: p.inkMuted, fontSize: 12.5, height: 1.3),
        helperMaxLines: 3,
        errorStyle: TextStyle(
          color: p.dangerFg,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        errorMaxLines: 3,
        counterStyle: TextStyle(color: p.inkMuted, fontSize: 12),
        prefixIconColor: p.inkMuted,
        suffixIconColor: p.inkMuted,
        border: border(fieldBorder),
        enabledBorder: border(fieldBorder),
        disabledBorder: border(p.line),
        focusedBorder: border(p.blue, 2),
        errorBorder: border(p.dangerFg),
        focusedErrorBorder: border(p.dangerFg, 2),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(p.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(shape),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: shape,
        textStyle: text.bodyMedium!.copyWith(fontSize: 14.5),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(p.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(shape),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.blue,
          foregroundColor: AppColors.white,
          minimumSize: const Size(64, 48),
          padding: buttonPadding,
          textStyle: buttonText,
          shape: shape,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.blue,
          foregroundColor: AppColors.white,
          minimumSize: const Size(64, 48),
          padding: buttonPadding,
          textStyle: buttonText,
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.blue,
          minimumSize: const Size(64, 48),
          padding: buttonPadding,
          textStyle: buttonText,
          side: BorderSide(color: p.blue, width: 1.4),
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.blue,
          textStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w600),
          shape: shape,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: p.inkMuted),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: p.blueSoft,
          selectedForegroundColor: p.blueDark,
          side: BorderSide(color: fieldBorder),
          shape: shape,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.blue : null,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: BorderSide(color: fieldBorder, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.blue : p.inkMuted,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? AppColors.white : p.inkMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.blue : p.neutralBg,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.blueSoft,
        side: BorderSide.none,
        labelStyle: TextStyle(color: p.blueDark, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: AppColors.navyDeep.withValues(alpha: .35),
        shape: dialogShape,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        titleTextStyle: text.titleLarge!.copyWith(
          color: p.heading,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          height: 1.25,
        ),
        contentTextStyle: text.bodyMedium!.copyWith(
          color: p.ink,
          fontSize: 15,
          height: 1.45,
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: AppColors.navy,
        headerForegroundColor: AppColors.white,
        shape: dialogShape,
        dividerColor: p.line,
        todayBorder: BorderSide(color: p.blue),
        confirmButtonStyle: TextButton.styleFrom(
          textStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: p.surface,
        shape: dialogShape,
        dialBackgroundColor: p.blueSoft,
        hourMinuteColor: p.blueSoft,
        hourMinuteTextColor: p.heading,
        dayPeriodColor: p.blueSoft,
        dialHandColor: p.blue,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: text.bodySmall!.copyWith(color: AppColors.white),
      ),
      dividerTheme: DividerThemeData(color: p.line, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.blue),
    );
  }
}
