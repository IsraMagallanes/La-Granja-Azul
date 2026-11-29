import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/breakpoints.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../business/widgets/business_profile_section.dart';
import '../controllers/settings_providers.dart';
import '../models/exchange_rates.dart';
import '../models/user_preferences.dart';

/// Configuración personal: apariencia, idioma, país y moneda. Disponible para
/// toda cuenta; solo toca las preferencias de quien la usa.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late UserPreferences _draft = ref.read(preferencesProvider);
  bool _saving = false;

  Future<void> _save() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final error = await ref.read(preferencesProvider.notifier).save(_draft);
    if (!mounted) return;
    setState(() => _saving = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          error == null ? l.settingsSaved : l.settingsSavedLocalOnly(error),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Si las preferencias cambian desde fuera (otra sesión de la misma cuenta)
    // y no hay ediciones pendientes, el borrador las sigue.
    ref.listen(preferencesProvider, (previous, next) {
      if (previous != null && _draft == previous) {
        setState(() => _draft = next);
      }
    });
    final saved = ref.watch(preferencesProvider);
    final dirty = _draft != saved;
    final device = ref.watch(deviceDefaultsProvider);

    return PageBody(
      maxWidth: 900,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: l.settingsTitle, subtitle: l.settingsSubtitle),
            // Solo el Superadmin (dueño); para los demás roles no se construye.
            const BusinessProfileSection(),
            PanelCard(
              title: l.settingsAppearance,
              child: _Section(
                hint: l.settingsAppearanceHint,
                child: _Options<ThemePreference>(
                  value: _draft.theme,
                  onChanged: (v) =>
                      setState(() => _draft = _draft.copyWith(theme: v)),
                  options: [
                    _Option(
                      ThemePreference.light,
                      Icons.light_mode_outlined,
                      l.themeLight,
                    ),
                    _Option(
                      ThemePreference.dark,
                      Icons.dark_mode_outlined,
                      l.themeDark,
                    ),
                    _Option(
                      ThemePreference.system,
                      Icons.brightness_auto_outlined,
                      l.themeSystem,
                      detail: l.themeSystemHint,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            PanelCard(
              title: l.settingsLanguage,
              child: _Section(
                hint: l.settingsLanguageHint,
                child: _Options<AppLanguage>(
                  value: _draft.language,
                  onChanged: (v) =>
                      setState(() => _draft = _draft.copyWith(language: v)),
                  options: [
                    _Option(AppLanguage.es, Icons.translate, l.languageEs),
                    _Option(AppLanguage.en, Icons.translate, l.languageEn),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            PanelCard(
              title: l.settingsCountryCurrency,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.settingsCountryCurrencyHint,
                    style: TextStyle(color: AppColors.inkMuted, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  _Label(l.settingsCountry),
                  _Options<AppCountry>(
                    value: _draft.country,
                    // Elegir un país propone su moneda; se puede cambiar abajo.
                    onChanged: (v) => setState(
                      () => _draft = _draft.copyWith(
                        country: v,
                        currency: v.currency,
                      ),
                    ),
                    options: [
                      for (final c in AppCountry.values)
                        _Option(c, Icons.public, _countryName(l, c)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _Label(l.settingsCurrency),
                  _Options<AppCurrency>(
                    value: _draft.currency,
                    onChanged: (v) =>
                        setState(() => _draft = _draft.copyWith(currency: v)),
                    options: [
                      for (final c in AppCurrency.values)
                        _Option(
                          c,
                          Icons.payments_outlined,
                          _currencyName(l, c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InfoBanner(l.settingsApproxNote),
                  if (_draft.language != device.language ||
                      _draft.country != device.country ||
                      _draft.currency != device.currency) ...[
                    const SizedBox(height: 12),
                    _Suggestion(
                      text: l.settingsSuggestion(
                        _languageName(l, device.language),
                        _countryName(l, device.country),
                        _currencyName(l, device.currency),
                      ),
                      action: l.settingsUseSuggestion,
                      onUse: () => setState(
                        () => _draft = _draft.copyWith(
                          language: device.language,
                          country: device.country,
                          currency: device.currency,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            const _RatesPanel(),
            const SizedBox(height: 16),
            _SaveBar(
              dirty: dirty,
              saving: _saving,
              message: l.settingsUnsaved,
              discard: l.settingsDiscard,
              save: l.settingsSave,
              onDiscard: () => setState(() => _draft = saved),
              onSave: _save,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

String _languageName(AppLocalizations l, AppLanguage v) =>
    v == AppLanguage.es ? l.languageEs : l.languageEn;

String _countryName(AppLocalizations l, AppCountry v) => switch (v) {
  AppCountry.pe => l.countryPe,
  AppCountry.us => l.countryUs,
  AppCountry.eu => l.countryEu,
};

String _currencyName(AppLocalizations l, AppCurrency v) => switch (v) {
  AppCurrency.pen => l.currencyPen,
  AppCurrency.usd => l.currencyUsd,
  AppCurrency.eur => l.currencyEur,
};

class _Section extends StatelessWidget {
  const _Section({required this.hint, required this.child});

  final String hint;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(hint, style: TextStyle(color: AppColors.inkMuted, height: 1.4)),
      const SizedBox(height: 16),
      child,
    ],
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
    ),
  );
}

class _Option<T> {
  const _Option(this.value, this.icon, this.label, {this.detail});

  final T value;
  final IconData icon;
  final String label;
  final String? detail;
}

/// Opciones excluyentes en tarjetas: la elegida se resalta en azul y con una
/// marca. Se acomodan en filas según el ancho (móvil, tablet y escritorio).
class _Options<T> extends StatelessWidget {
  const _Options({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final List<_Option<T>> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 12.0;
      final perRow = constraints.maxWidth >= Breakpoints.medium
          ? options.length.clamp(1, 3)
          : 1;
      final width = (constraints.maxWidth - gap * (perRow - 1)) / perRow;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final o in options)
            SizedBox(
              width: width,
              child: _OptionTile(
                option: o,
                selected: o.value == value,
                onTap: () => onChanged(o.value),
              ),
            ),
        ],
      );
    },
  );
}

class _OptionTile<T> extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _Option<T> option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: option.label,
    child: Material(
      color: selected ? AppColors.blueSoft : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? AppColors.blue : AppColors.line,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(
                option.icon,
                color: selected ? AppColors.blue : AppColors.inkMuted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selected ? AppColors.blueDark : AppColors.ink,
                      ),
                    ),
                    if (option.detail != null)
                      Text(
                        option.detail!,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: AppColors.blue),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({
    required this.text,
    required this.action,
    required this.onUse,
  });

  final String text;
  final String action;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [
      Icon(Icons.my_location, size: 18, color: AppColors.inkMuted),
      Text(text, style: TextStyle(color: AppColors.inkMuted)),
      TextButton(onPressed: onUse, child: Text(action)),
    ],
  );
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({
    required this.dirty,
    required this.saving,
    required this.message,
    required this.discard,
    required this.save,
    required this.onDiscard,
    required this.onSave,
  });

  final bool dirty;
  final bool saving;
  final String message;
  final String discard;
  final String save;
  final VoidCallback onDiscard;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.end,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 8,
    children: [
      if (dirty) Text(message, style: TextStyle(color: AppColors.inkMuted)),
      if (dirty)
        TextButton(onPressed: saving ? null : onDiscard, child: Text(discard)),
      FilledButton.icon(
        onPressed: dirty && !saving ? onSave : null,
        icon: saving
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.save_outlined),
        label: Text(save),
      ),
    ],
  );
}

/// Tipos de cambio informativos (Frankfurter). Independientes de la moneda de
/// visualización: siempre se pueden consultar.
class _RatesPanel extends ConsumerWidget {
  const _RatesPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(exchangeRatesProvider);
    final rates = state.rates;
    return PanelCard(
      title: l.ratesTitle,
      trailing: TextButton.icon(
        onPressed: state.loading
            ? null
            : () => ref.read(exchangeRatesProvider.notifier).refresh(),
        icon: const Icon(Icons.refresh, size: 18),
        label: Text(l.ratesRefresh),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.ratesHint,
            style: TextStyle(color: AppColors.inkMuted, height: 1.4),
          ),
          const SizedBox(height: 14),
          if (state.loading && rates == null)
            Row(
              children: [
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(l.ratesLoading)),
              ],
            )
          else if (rates == null)
            InfoBanner(
              '${l.ratesUnavailable} (${l.ratesUnavailableOffline})',
              icon: Icons.cloud_off_outlined,
              danger: true,
            )
          else ...[
            if (state.isStale) ...[
              InfoBanner(l.ratesStale, icon: Icons.history, danger: true),
              const SizedBox(height: 12),
            ],
            for (final (from, to) in _pairs)
              if (rates.supports(from, to))
                _RateRow(rates: rates, from: from, to: to),
            const SizedBox(height: 8),
            Text(
              l.ratesCheckedAt(_dateTime(context, rates.fetchedAt)),
              style: TextStyle(fontSize: 12.5, color: AppColors.inkMuted),
            ),
          ],
        ],
      ),
    );
  }

  static const _pairs = [
    (AppCurrency.pen, AppCurrency.usd),
    (AppCurrency.pen, AppCurrency.eur),
    (AppCurrency.usd, AppCurrency.pen),
    (AppCurrency.eur, AppCurrency.pen),
    (AppCurrency.usd, AppCurrency.eur),
    (AppCurrency.eur, AppCurrency.usd),
  ];
}

class _RateRow extends StatelessWidget {
  const _RateRow({required this.rates, required this.from, required this.to});

  final ExchangeRates rates;
  final AppCurrency from;
  final AppCurrency to;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final date = rates.dateFor(from, to);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l.ratesOneUnit(from.code),
              style: TextStyle(color: AppColors.ink),
            ),
          ),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${rates.rate(from, to)!.toStringAsFixed(4)} ${to.code}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                if (date != null)
                  Text(
                    l.ratesAsOf(_date(context, date)),
                    style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _date(BuildContext context, DateTime d) => _format(
  context,
  d,
  (locale) => DateFormat.yMMMd(locale),
  DateFormat('yyyy-MM-dd'),
);

String _dateTime(BuildContext context, DateTime d) => _format(
  context,
  d,
  (locale) => DateFormat.yMMMd(locale).add_Hm(),
  DateFormat('yyyy-MM-dd HH:mm'),
);

/// Formato con el idioma activo; si sus datos de fecha no están cargados (p. ej.
/// en un widget aislado) cae a un formato numérico.
String _format(
  BuildContext context,
  DateTime d,
  DateFormat Function(String locale) localized,
  DateFormat fallback,
) {
  try {
    return localized(Localizations.localeOf(context).toString()).format(d);
  } catch (_) {
    return fallback.format(d);
  }
}
