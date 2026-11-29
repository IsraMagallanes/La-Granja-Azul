import '../../l10n/generated/app_localizations.dart';
import '../../l10n/generated/app_localizations_es.dart';

AppLocalizations _current = AppLocalizationsEs();

/// Traducciones del idioma activo para código sin [BuildContext] (validadores,
/// servicios y mapeo de errores). `GranjaAzulApp` la actualiza al cambiar el
/// idioma; antes de montar la app, y en pruebas unitarias, es español.
AppLocalizations get currentL10n => _current;

/// Fija las traducciones activas; solo debe llamarlo la raíz de la app.
void setCurrentL10n(AppLocalizations l10n) => _current = l10n;

String _numberLocale = 'en_US';

/// Idioma_país de los separadores numéricos activos (p. ej. `es_ES`) para código
/// sin [BuildContext] (`soles()`, `Qty.format`). Lo fija `GranjaAzulApp`.
String get currentNumberLocale => _numberLocale;

void setCurrentNumberLocale(String tag) => _numberLocale = tag;
