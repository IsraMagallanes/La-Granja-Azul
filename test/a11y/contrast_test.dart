import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/core/theme/app_colors.dart';

/// WCAG 2.2 AA (1.4.3 y 1.4.11): 4.5:1 para texto normal, 3:1 para texto grande
/// y componentes de interfaz.
double luminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final la = luminance(a), lb = luminance(b);
  final hi = math.max(la, lb), lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, p) in [
    ('claro', AppPalette.light),
    ('oscuro', AppPalette.dark),
  ]) {
    group('contraste AA, modo $name', () {
      final textPairs = <String, (Color, Color)>{
        'texto sobre tarjeta': (p.ink, p.surface),
        'texto sobre fondo de pantalla': (p.ink, p.blueMist),
        'título sobre fondo': (p.heading, p.blueMist),
        'título sobre tarjeta': (p.heading, p.surface),
        'texto secundario sobre tarjeta': (p.inkMuted, p.surface),
        'texto secundario sobre fondo': (p.inkMuted, p.blueMist),
        'texto azul (blueDark) sobre tarjeta': (p.blueDark, p.surface),
        'estado éxito': (p.successFg, p.successBg),
        'estado aviso': (p.warnFg, p.warnBg),
        'estado peligro': (p.dangerFg, p.dangerBg),
        'estado info': (p.infoFg, p.infoBg),
        'estado neutro': (p.neutralFg, p.neutralBg),
        'peligro sobre tarjeta (errores)': (p.dangerFg, p.surface),
        'azul oscuro sobre selección': (p.blueDark, p.blueSoft),
      };
      textPairs.forEach((label, pair) {
        test('$label ≥ 4.5:1', () {
          final r = contrast(pair.$1, pair.$2);
          expect(r, greaterThanOrEqualTo(4.5), reason: r.toStringAsFixed(2));
        });
      });

      test('azul de marca como icono/control sobre tarjeta ≥ 3:1 (1.4.11)', () {
        final r = contrast(p.blue, p.surface);
        expect(r, greaterThanOrEqualTo(3.0), reason: r.toStringAsFixed(2));
      });

      test('botón principal: blanco sobre azul ≥ 4.5:1', () {
        final r = contrast(AppColors.white, p.blue);
        expect(r, greaterThanOrEqualTo(4.5), reason: r.toStringAsFixed(2));
      });

      test('borde de campos sobre tarjeta ≥ 3:1 (1.4.11)', () {
        final r = contrast(p.fieldBorder, p.surface);
        expect(r, greaterThanOrEqualTo(3.0), reason: r.toStringAsFixed(2));
      });
    });
  }

  test('texto blanco sobre el encabezado de marca ≥ 4.5:1', () {
    for (final bg in [
      AppColors.navyDeep,
      AppColors.navy,
      const Color(0xFF1749B5),
    ]) {
      expect(contrast(AppColors.white, bg), greaterThanOrEqualTo(4.5));
    }
  });
}
