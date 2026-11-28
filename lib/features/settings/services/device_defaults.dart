import 'dart:ui';

import '../models/user_preferences.dart';

/// Sugerencia inicial a partir de la configuración regional del dispositivo.
/// Es solo una propuesta: el usuario puede cambiarla cuando quiera.
abstract final class DeviceDefaults {
  static const _eurozone = {
    'AT', 'BE', 'CY', 'DE', 'EE', 'ES', 'FI', 'FR', 'GR', 'HR', 'IE', 'IT',
    'LT', 'LU', 'LV', 'MT', 'NL', 'PT', 'SI', 'SK', //
  };

  static UserPreferences suggest(Locale locale) {
    final region = locale.countryCode?.toUpperCase();
    final country = switch (region) {
      'PE' => AppCountry.pe,
      'US' => AppCountry.us,
      final r? when _eurozone.contains(r) => AppCountry.eu,
      _ => null,
    };
    final language = locale.languageCode == 'en'
        ? AppLanguage.en
        : AppLanguage.es;
    // Sin región reconocida: el país sigue al idioma (inglés → EE. UU.).
    final resolved =
        country ?? (language == AppLanguage.en ? AppCountry.us : AppCountry.pe);
    return UserPreferences(
      theme: ThemePreference.system,
      language: language,
      country: resolved,
      currency: resolved.currency,
    );
  }
}
