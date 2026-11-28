import 'package:equatable/equatable.dart';

import 'user_preferences.dart';

/// Tipos de cambio informativos, con el sol como base: `perPen[USD]` son los
/// dólares que equivalen a 1 PEN. Cada tasa lleva su propia fecha de
/// observación (la fuente publica cada moneda por separado).
class ExchangeRates extends Equatable {
  const ExchangeRates({
    required this.perPen,
    required this.dates,
    required this.fetchedAt,
  });

  final Map<AppCurrency, double> perPen;
  final Map<AppCurrency, DateTime> dates;

  /// Momento en que esta app consultó el servicio.
  final DateTime fetchedAt;

  double? _factor(AppCurrency c) => c == AppCurrency.pen ? 1 : perPen[c];

  bool supports(AppCurrency from, AppCurrency to) =>
      _factor(from) != null && _factor(to) != null;

  /// Unidades de [to] por 1 de [from]; `null` si falta algún dato.
  double? rate(AppCurrency from, AppCurrency to) {
    final f = _factor(from);
    final t = _factor(to);
    if (f == null || t == null || f == 0) return null;
    return t / f;
  }

  /// Fecha de la tasa entre dos monedas: la más antigua de las involucradas.
  DateTime? dateFor(AppCurrency from, AppCurrency to) {
    final ds = [
      for (final c in [from, to])
        if (c != AppCurrency.pen) dates[c],
    ];
    if (ds.isEmpty || ds.contains(null)) return null;
    return ds.cast<DateTime>().reduce((a, b) => a.isBefore(b) ? a : b);
  }

  Map<String, Object> toJson() => {
    'perPen': {for (final e in perPen.entries) e.key.code: e.value},
    'dates': {
      for (final e in dates.entries) e.key.code: e.value.toIso8601String(),
    },
    'fetchedAt': fetchedAt.toIso8601String(),
  };

  static ExchangeRates? fromJson(Object? raw) {
    if (raw is! Map) return null;
    try {
      final rates = <AppCurrency, double>{};
      final dates = <AppCurrency, DateTime>{};
      (raw['perPen'] as Map).forEach((k, v) {
        final c = AppCurrency.tryParse(k);
        if (c != null && v is num && v > 0) rates[c] = v.toDouble();
      });
      (raw['dates'] as Map).forEach((k, v) {
        final c = AppCurrency.tryParse(k);
        final d = DateTime.tryParse('$v');
        if (c != null && d != null) dates[c] = d;
      });
      final fetched = DateTime.tryParse('${raw['fetchedAt']}');
      if (rates.isEmpty || fetched == null) return null;
      return ExchangeRates(perPen: rates, dates: dates, fetchedAt: fetched);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [perPen, dates, fetchedAt];
}
