import '../../../core/l10n/current_l10n.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/exchange_rates.dart';
import '../models/user_preferences.dart';

class RatesUnavailable implements Exception {
  const RatesUnavailable(this.reason);
  final String reason;

  @override
  String toString() => reason;
}

/// Cliente de Frankfurter (https://frankfurter.dev), API pública y gratuita
/// que no pide clave. Se usa la v2 porque la v1 solo publica las monedas del
/// BCE y no incluye el sol peruano.
class FrankfurterClient {
  FrankfurterClient({http.Client? client, DateTime Function()? now})
    : _client = client ?? http.Client(),
      _now = now ?? DateTime.now;

  static final _endpoint = Uri.https('api.frankfurter.dev', '/v2/rates', {
    'base': 'PEN',
    'quotes': 'USD,EUR',
  });

  final http.Client _client;
  final DateTime Function() _now;

  Future<ExchangeRates> fetch() async {
    final http.Response response;
    try {
      response = await _client
          .get(_endpoint, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      throw RatesUnavailable(currentL10n.ratesOffline('$e'));
    }
    if (response.statusCode != 200) {
      throw RatesUnavailable(currentL10n.ratesHttpStatus(response.statusCode));
    }
    return parse(response.body, _now());
  }

  /// Interpreta la respuesta `[{date, base, quote, rate}, …]`.
  static ExchangeRates parse(String body, DateTime fetchedAt) {
    final Object? json;
    try {
      json = jsonDecode(body);
    } on FormatException {
      throw RatesUnavailable(currentL10n.ratesInvalidResponse);
    }
    if (json is! List) {
      throw RatesUnavailable(currentL10n.ratesInvalidResponse);
    }
    final rates = <AppCurrency, double>{};
    final dates = <AppCurrency, DateTime>{};
    for (final row in json) {
      if (row is! Map || row['base'] != 'PEN') continue;
      final currency = AppCurrency.tryParse(row['quote']);
      final rate = row['rate'];
      final date = DateTime.tryParse('${row['date']}');
      if (currency == null || currency == AppCurrency.pen) continue;
      if (rate is! num || rate <= 0 || date == null) continue;
      rates[currency] = rate.toDouble();
      dates[currency] = date;
    }
    if (rates.isEmpty) {
      throw RatesUnavailable(currentL10n.ratesNoPenRates);
    }
    return ExchangeRates(perPen: rates, dates: dates, fetchedAt: fetchedAt);
  }

  void close() => _client.close();
}
