import 'package:flutter/material.dart';

/// Colores que cambian entre el modo claro y el oscuro.
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.blue,
    required this.blueDark,
    required this.blueSoft,
    required this.blueMist,
    required this.surface,
    required this.heading,
    required this.ink,
    required this.inkMuted,
    required this.line,
    required this.fieldBorder,
    required this.successBg,
    required this.successFg,
    required this.warnBg,
    required this.warnFg,
    required this.dangerBg,
    required this.dangerFg,
    required this.infoBg,
    required this.infoFg,
    required this.neutralBg,
    required this.neutralFg,
  });

  final Brightness brightness;
  final Color blue;
  final Color blueDark;
  final Color blueSoft;
  final Color blueMist;
  final Color surface;
  final Color heading;
  final Color ink;
  final Color inkMuted;
  final Color line;
  final Color fieldBorder;
  final Color successBg;
  final Color successFg;
  final Color warnBg;
  final Color warnFg;
  final Color dangerBg;
  final Color dangerFg;
  final Color infoBg;
  final Color infoFg;
  final Color neutralBg;
  final Color neutralFg;

  static const light = AppPalette(
    brightness: Brightness.light,
    blue: Color(0xFF1C5FD4),
    blueDark: Color(0xFF123F8F),
    blueSoft: Color(0xFFE3EDFD),
    blueMist: Color(0xFFF3F6FB),
    surface: Color(0xFFFFFFFF),
    heading: Color(0xFF0A2A66),
    ink: Color(0xFF0F1F3D),
    inkMuted: Color(0xFF56677E),
    line: Color(0xFFE2E8F2),
    fieldBorder: Color(0xFF7A8BA3),
    successBg: Color(0xFFD8F2D0),
    successFg: Color(0xFF1E6B2B),
    warnBg: Color(0xFFFFF0B3),
    warnFg: Color(0xFF8A6500),
    dangerBg: Color(0xFFFBD5D5),
    dangerFg: Color(0xFFB42318),
    infoBg: Color(0xFFD9E8FF),
    infoFg: Color(0xFF123F8F),
    neutralBg: Color(0xFFE9EDF3),
    neutralFg: Color(0xFF475569),
  );

  /// Mismo azul de marca sobre fondos azul noche; texto claro.
  static const dark = AppPalette(
    brightness: Brightness.dark,
    blue: Color(0xFF3570DC),
    blueDark: Color(0xFF9DBFFF),
    blueSoft: Color(0xFF1C2E4F),
    blueMist: Color(0xFF0A1322),
    surface: Color(0xFF121D31),
    heading: Color(0xFFC3D6FF),
    ink: Color(0xFFE8EEF9),
    inkMuted: Color(0xFF9AA9C0),
    line: Color(0xFF263650),
    fieldBorder: Color(0xFF66799A),
    successBg: Color(0xFF173A22),
    successFg: Color(0xFF8FDC9E),
    warnBg: Color(0xFF3F3410),
    warnFg: Color(0xFFF2CF63),
    dangerBg: Color(0xFF4A1E1E),
    dangerFg: Color(0xFFFF9C94),
    infoBg: Color(0xFF1C2E4F),
    infoFg: Color(0xFFA6C8FF),
    neutralBg: Color(0xFF243247),
    neutralFg: Color(0xFFB4C0D3),
  );
}

/// Paleta tomada de la referencia `docs/referencias/diseno.jpeg`: encabezados
/// azul marino, fondos blancos, azul intenso para acciones y estados en verde,
/// amarillo y rojo suaves. Única fuente de colores de la interfaz.
///
/// Los colores de marca fijos (`navy`, `navyDeep`, `white`, `accentYellow`) son
/// constantes; el resto sigue a [palette], que `GranjaAzulApp` fija según el
/// modo activo (claro u oscuro) y que reconstruye la interfaz al cambiarlo.
abstract final class AppColors {
  /// Paleta en uso por los widgets (la fija la raíz de la app).
  static AppPalette palette = AppPalette.light;

  // Fijos: fondos de marca y texto sobre ellos.
  static const navyDeep = Color(0xFF061B45);
  static const navy = Color(0xFF0A2A66);
  static const white = Color(0xFFFFFFFF);
  static const accentYellow = Color(0xFFF5B82E); // punto del logotipo

  // Dependen del modo.
  static Color get blue => palette.blue; // botones y acciones principales
  static Color get blueDark => palette.blueDark;
  static Color get blueSoft => palette.blueSoft;
  static Color get blueMist => palette.blueMist; // fondo de pantalla
  static Color get surface => palette.surface; // tarjetas y paneles
  static Color get heading => palette.heading; // títulos sobre el fondo
  static Color get ink => palette.ink;
  static Color get inkMuted => palette.inkMuted;
  static Color get line => palette.line;

  // Estados (fondo suave + texto oscuro, como las etiquetas de la referencia).
  static Color get successBg => palette.successBg;
  static Color get successFg => palette.successFg;
  static Color get warnBg => palette.warnBg;
  static Color get warnFg => palette.warnFg;
  static Color get dangerBg => palette.dangerBg;
  static Color get dangerFg => palette.dangerFg;
  static Color get infoBg => palette.infoBg;
  static Color get infoFg => palette.infoFg;
  static Color get neutralBg => palette.neutralBg;
  static Color get neutralFg => palette.neutralFg;

  /// Degradado de encabezados: azul marino a la izquierda, más vivo a la derecha.
  static const headerGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [navyDeep, navy, Color(0xFF1749B5)],
  );
}
