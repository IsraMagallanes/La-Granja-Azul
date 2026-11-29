import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_config.dart';
import 'core/format/money.dart';
import 'core/l10n/l10n.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/l10n/current_l10n.dart';
import 'features/auth/controllers/auth_providers.dart';
import 'features/settings/controllers/settings_providers.dart';
import 'features/settings/models/user_preferences.dart';

class GranjaAzulApp extends ConsumerWidget {
  const GranjaAzulApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionProvider, (_, next) {
      ref.read(activationTrackerProvider).onSession(next.value);
    });
    // Preferencias de la cuenta con sesión (o las del dispositivo sin sesión).
    final prefs = ref.watch(preferencesProvider);
    // Solo se consultan los tipos de cambio si hay un equivalente que mostrar.
    final rates = prefs.currency == AppCurrency.pen
        ? null
        : ref.watch(exchangeRatesProvider).rates;
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: prefs.theme.mode,
      locale: prefs.language.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        // Validadores, servicios y errores (sin BuildContext) siguen el idioma activo.
        setCurrentL10n(AppLocalizations.of(context));
        setCurrentNumberLocale(_numberLocale(prefs));
        final brightness = Theme.of(context).brightness;
        AppColors.palette = brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light;
        return MoneyScope(
          formatter: MoneyFormatter(
            currency: prefs.currency,
            rates: rates,
            localeTag: _numberLocale(prefs),
          ),
          // Los widgets leen la paleta sin suscribirse al tema: al cambiar de
          // modo se reconstruye el árbol para que todos la tomen de nuevo.
          child: KeyedSubtree(
            key: ValueKey(brightness),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

/// Idioma y país para los separadores numéricos: el país elegido manda sobre
/// la región del idioma (Perú y EE. UU. usan coma de miles y punto decimal; zona euro → `es_ES` o `en_IE`).
String _numberLocale(UserPreferences prefs) {
  final lang = prefs.language.value;
  final region = switch (prefs.country) {
    AppCountry.pe => 'US',
    AppCountry.us => 'US',
    AppCountry.eu => lang == 'es' ? 'ES' : 'IE',
  };
  return '${lang}_$region';
}
