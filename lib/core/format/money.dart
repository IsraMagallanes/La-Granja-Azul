import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../features/settings/models/exchange_rates.dart';
import '../../features/settings/models/user_preferences.dart';

/// Presenta importes. Los valores guardados están SIEMPRE en soles: con otra
/// moneda de visualización se muestra el importe original y, entre paréntesis,
/// un equivalente aproximado calculado con el último tipo de cambio conocido.
/// Nunca se reemplaza el precio real ni se escribe nada en Firestore.
class MoneyFormatter {
  const MoneyFormatter({
    this.currency = AppCurrency.pen,
    this.rates,
    this.localeTag = 'en_US',
  });

  final AppCurrency currency;
  final ExchangeRates? rates;

  /// Idioma y país para los separadores de miles y decimales (p. ej. `es_PE`).
  final String localeTag;

  /// Número con dos decimales y los separadores de [localeTag]; si el sistema
  /// no conoce la combinación se usa el formato inglés.
  String number(double value) {
    try {
      return NumberFormat('#,##0.00', localeTag).format(value);
    } on ArgumentError {
      return NumberFormat('#,##0.00', 'en_US').format(value);
    }
  }

  String format(int cents) => formatValue(cents / 100);

  String formatValue(double pen) {
    final original = 'S/ ${number(pen)}';
    if (currency == AppCurrency.pen) return original;
    final rate = rates?.rate(AppCurrency.pen, currency);
    if (rate == null) return original;
    return '$original (≈ ${currency.symbol} ${number(pen * rate)})';
  }
}

class MoneyScope extends InheritedWidget {
  const MoneyScope({super.key, required this.formatter, required super.child});

  final MoneyFormatter formatter;

  static MoneyFormatter of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MoneyScope>()?.formatter ??
      const MoneyFormatter();

  @override
  bool updateShouldNotify(MoneyScope old) =>
      old.formatter.currency != formatter.currency ||
      old.formatter.rates != formatter.rates ||
      old.formatter.localeTag != formatter.localeTag;
}

extension MoneyContext on BuildContext {
  /// Importe en céntimos de sol, según la moneda de visualización.
  String money(int cents) => MoneyScope.of(this).format(cents);

  /// Importe en soles con decimales (precios de la carta).
  String moneyValue(double pen) => MoneyScope.of(this).formatValue(pen);
}
