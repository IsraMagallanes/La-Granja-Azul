import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum ThemePreference {
  light('claro', ThemeMode.light),
  dark('oscuro', ThemeMode.dark),
  system('automatico', ThemeMode.system);

  const ThemePreference(this.value, this.mode);
  final String value;
  final ThemeMode mode;

  static ThemePreference? tryParse(Object? raw) {
    for (final v in values) {
      if (v.value == raw) return v;
    }
    return null;
  }
}

enum AppLanguage {
  es('es'),
  en('en');

  const AppLanguage(this.value);
  final String value;
  Locale get locale => Locale(value);

  static AppLanguage? tryParse(Object? raw) {
    for (final v in values) {
      if (v.value == raw) return v;
    }
    return null;
  }
}

enum AppCurrency {
  pen('PEN', 'S/'),
  usd('USD', r'$'),
  eur('EUR', '€');

  const AppCurrency(this.code, this.symbol);
  final String code;
  final String symbol;

  static AppCurrency? tryParse(Object? raw) {
    for (final v in values) {
      if (v.code == raw) return v;
    }
    return null;
  }
}

enum AppCountry {
  pe('PE', AppCurrency.pen),
  us('US', AppCurrency.usd),
  eu('EU', AppCurrency.eur);

  const AppCountry(this.value, this.currency);
  final String value;

  /// Moneda sugerida al elegir el país (el usuario puede cambiarla).
  final AppCurrency currency;

  static AppCountry? tryParse(Object? raw) {
    for (final v in values) {
      if (v.value == raw) return v;
    }
    return null;
  }
}

/// Preferencias personales de una cuenta (`usuarios/{uid}.preferencias`).
/// No contienen datos del restaurante ni nada administrativo.
class UserPreferences extends Equatable {
  const UserPreferences({
    required this.theme,
    required this.language,
    required this.country,
    required this.currency,
  });

  final ThemePreference theme;
  final AppLanguage language;
  final AppCountry country;
  final AppCurrency currency;

  /// Valores predeterminados cuando no hay nada que sugerir.
  static const fallback = UserPreferences(
    theme: ThemePreference.system,
    language: AppLanguage.es,
    country: AppCountry.pe,
    currency: AppCurrency.pen,
  );

  UserPreferences copyWith({
    ThemePreference? theme,
    AppLanguage? language,
    AppCountry? country,
    AppCurrency? currency,
  }) => UserPreferences(
    theme: theme ?? this.theme,
    language: language ?? this.language,
    country: country ?? this.country,
    currency: currency ?? this.currency,
  );

  Map<String, Object> toMap() => {
    'tema': theme.value,
    'idioma': language.value,
    'pais': country.value,
    'moneda': currency.code,
  };

  /// Completa con [base] cualquier campo ausente o inválido; `null` si no hay
  /// mapa guardado.
  static UserPreferences? fromMap(Object? raw, UserPreferences base) {
    if (raw is! Map) return null;
    return UserPreferences(
      theme: ThemePreference.tryParse(raw['tema']) ?? base.theme,
      language: AppLanguage.tryParse(raw['idioma']) ?? base.language,
      country: AppCountry.tryParse(raw['pais']) ?? base.country,
      currency: AppCurrency.tryParse(raw['moneda']) ?? base.currency,
    );
  }

  @override
  List<Object?> get props => [theme, language, country, currency];
}
