import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @commonCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get commonSave;

  /// No description provided for @commonRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get commonBack;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOut;

  /// No description provided for @navDashboard.
  ///
  /// In es, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navWaiter.
  ///
  /// In es, this message translates to:
  /// **'Mesero'**
  String get navWaiter;

  /// No description provided for @navKitchen.
  ///
  /// In es, this message translates to:
  /// **'Cocina'**
  String get navKitchen;

  /// No description provided for @navCashier.
  ///
  /// In es, this message translates to:
  /// **'Caja'**
  String get navCashier;

  /// No description provided for @navSupplies.
  ///
  /// In es, this message translates to:
  /// **'Insumos'**
  String get navSupplies;

  /// No description provided for @navPurchasing.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get navPurchasing;

  /// No description provided for @navUtensils.
  ///
  /// In es, this message translates to:
  /// **'Utensilios'**
  String get navUtensils;

  /// No description provided for @navUsers.
  ///
  /// In es, this message translates to:
  /// **'Usuarios'**
  String get navUsers;

  /// No description provided for @navRoles.
  ///
  /// In es, this message translates to:
  /// **'Roles y permisos'**
  String get navRoles;

  /// No description provided for @navTables.
  ///
  /// In es, this message translates to:
  /// **'Mesas'**
  String get navTables;

  /// No description provided for @navMenuAdmin.
  ///
  /// In es, this message translates to:
  /// **'Carta'**
  String get navMenuAdmin;

  /// No description provided for @navOrders.
  ///
  /// In es, this message translates to:
  /// **'Pedidos'**
  String get navOrders;

  /// No description provided for @navReservations.
  ///
  /// In es, this message translates to:
  /// **'Reservaciones'**
  String get navReservations;

  /// No description provided for @navReports.
  ///
  /// In es, this message translates to:
  /// **'Reportes'**
  String get navReports;

  /// No description provided for @navAttendanceAdmin.
  ///
  /// In es, this message translates to:
  /// **'Asistencia'**
  String get navAttendanceAdmin;

  /// No description provided for @navAttendanceMap.
  ///
  /// In es, this message translates to:
  /// **'Mapa de asistencia'**
  String get navAttendanceMap;

  /// No description provided for @navMyAttendance.
  ///
  /// In es, this message translates to:
  /// **'Mi asistencia'**
  String get navMyAttendance;

  /// No description provided for @navGenerateQr.
  ///
  /// In es, this message translates to:
  /// **'Generar QR'**
  String get navGenerateQr;

  /// No description provided for @navScanQr.
  ///
  /// In es, this message translates to:
  /// **'Escanear asistencia'**
  String get navScanQr;

  /// No description provided for @navRestrictions.
  ///
  /// In es, this message translates to:
  /// **'Restricciones'**
  String get navRestrictions;

  /// No description provided for @navAudit.
  ///
  /// In es, this message translates to:
  /// **'Auditoría'**
  String get navAudit;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get navSettings;

  /// No description provided for @roleSuperadmin.
  ///
  /// In es, this message translates to:
  /// **'Superadministrador'**
  String get roleSuperadmin;

  /// No description provided for @roleAdmin.
  ///
  /// In es, this message translates to:
  /// **'Administrador'**
  String get roleAdmin;

  /// No description provided for @roleMesero.
  ///
  /// In es, this message translates to:
  /// **'Mesero'**
  String get roleMesero;

  /// No description provided for @roleCocina.
  ///
  /// In es, this message translates to:
  /// **'Cocina'**
  String get roleCocina;

  /// No description provided for @roleCajero.
  ///
  /// In es, this message translates to:
  /// **'Cajero'**
  String get roleCajero;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ingresa con tu cuenta del personal.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In es, this message translates to:
  /// **'correo@ejemplo.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In es, this message translates to:
  /// **'Ingrese su contraseña'**
  String get passwordHint;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get hidePassword;

  /// No description provided for @loginButton.
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get loginButton;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPasswordLink;

  /// No description provided for @forgotSentTitle.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu correo'**
  String get forgotSentTitle;

  /// No description provided for @forgotSentSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Solicitud enviada.'**
  String get forgotSentSubtitle;

  /// No description provided for @forgotSentBody.
  ///
  /// In es, this message translates to:
  /// **'Firebase aceptó la solicitud. Si el correo está registrado, recibirás el enlace para definir tu contraseña en unos minutos (revisa también spam).'**
  String get forgotSentBody;

  /// No description provided for @backToLogin.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio de sesión'**
  String get backToLogin;

  /// No description provided for @forgotTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuperar contraseña'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Te enviaremos un enlace para definir una nueva.'**
  String get forgotSubtitle;

  /// No description provided for @sendLink.
  ///
  /// In es, this message translates to:
  /// **'Enviar enlace'**
  String get sendLink;

  /// No description provided for @verifyTitle.
  ///
  /// In es, this message translates to:
  /// **'Verifica tu correo'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In es, this message translates to:
  /// **'Para entrar necesitas verificar {email}. Abre el enlace que te enviamos (revisa también spam) y luego pulsa «Ya verifiqué».'**
  String verifyBody(String email);

  /// No description provided for @verifyDone.
  ///
  /// In es, this message translates to:
  /// **'Ya verifiqué'**
  String get verifyDone;

  /// No description provided for @verifyNotYet.
  ///
  /// In es, this message translates to:
  /// **'Aún no aparece verificado. Abre el enlace del correo.'**
  String get verifyNotYet;

  /// No description provided for @verifyResend.
  ///
  /// In es, this message translates to:
  /// **'Reenviar correo de verificación'**
  String get verifyResend;

  /// No description provided for @verifyResendPassword.
  ///
  /// In es, this message translates to:
  /// **'Reenviar enlace de contraseña'**
  String get verifyResendPassword;

  /// No description provided for @accessNoProfile.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta no tiene un perfil asignado. Contacta al administrador.'**
  String get accessNoProfile;

  /// No description provided for @accessInactive.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta está desactivada. Contacta al administrador.'**
  String get accessInactive;

  /// No description provided for @accessNoSection.
  ///
  /// In es, this message translates to:
  /// **'No tienes acceso a esta sección.'**
  String get accessNoSection;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Preferencias personales de tu cuenta. No afectan a otros usuarios ni a los datos del restaurante.'**
  String get settingsSubtitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceHint.
  ///
  /// In es, this message translates to:
  /// **'Elige cómo se ve la aplicación en este dispositivo y en tus próximos inicios de sesión.'**
  String get settingsAppearanceHint;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get themeSystem;

  /// No description provided for @themeSystemHint.
  ///
  /// In es, this message translates to:
  /// **'Sigue el modo del dispositivo'**
  String get themeSystemHint;

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageHint.
  ///
  /// In es, this message translates to:
  /// **'Idioma de la interfaz. Los nombres y datos registrados no se traducen.'**
  String get settingsLanguageHint;

  /// No description provided for @languageEs.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageEs;

  /// No description provided for @languageEn.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @settingsCountryCurrency.
  ///
  /// In es, this message translates to:
  /// **'País y moneda'**
  String get settingsCountryCurrency;

  /// No description provided for @settingsCountryCurrencyHint.
  ///
  /// In es, this message translates to:
  /// **'La moneda cambia solo la presentación de los importes: los precios guardados siguen en soles (S/).'**
  String get settingsCountryCurrencyHint;

  /// No description provided for @settingsCountry.
  ///
  /// In es, this message translates to:
  /// **'País'**
  String get settingsCountry;

  /// No description provided for @settingsCurrency.
  ///
  /// In es, this message translates to:
  /// **'Moneda de visualización'**
  String get settingsCurrency;

  /// No description provided for @countryPe.
  ///
  /// In es, this message translates to:
  /// **'Perú'**
  String get countryPe;

  /// No description provided for @countryUs.
  ///
  /// In es, this message translates to:
  /// **'Estados Unidos'**
  String get countryUs;

  /// No description provided for @countryEu.
  ///
  /// In es, this message translates to:
  /// **'Zona euro'**
  String get countryEu;

  /// No description provided for @currencyPen.
  ///
  /// In es, this message translates to:
  /// **'Sol peruano (S/)'**
  String get currencyPen;

  /// No description provided for @currencyUsd.
  ///
  /// In es, this message translates to:
  /// **'Dólar estadounidense (\$)'**
  String get currencyUsd;

  /// No description provided for @currencyEur.
  ///
  /// In es, this message translates to:
  /// **'Euro (€)'**
  String get currencyEur;

  /// No description provided for @settingsSuggestion.
  ///
  /// In es, this message translates to:
  /// **'Sugerido por tu dispositivo: {language}, {country}, {currency}.'**
  String settingsSuggestion(String language, String country, String currency);

  /// No description provided for @settingsUseSuggestion.
  ///
  /// In es, this message translates to:
  /// **'Usar sugerencia'**
  String get settingsUseSuggestion;

  /// No description provided for @settingsApproxNote.
  ///
  /// In es, this message translates to:
  /// **'Con una moneda distinta al sol, los importes muestran el valor original en S/ y, entre paréntesis, un equivalente aproximado e informativo.'**
  String get settingsApproxNote;

  /// No description provided for @settingsSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get settingsSave;

  /// No description provided for @settingsSaved.
  ///
  /// In es, this message translates to:
  /// **'Preferencias guardadas.'**
  String get settingsSaved;

  /// No description provided for @settingsSavedLocalOnly.
  ///
  /// In es, this message translates to:
  /// **'Se aplicaron en este dispositivo, pero no se pudieron sincronizar: {error}'**
  String settingsSavedLocalOnly(String error);

  /// No description provided for @settingsUnsaved.
  ///
  /// In es, this message translates to:
  /// **'Tienes cambios sin guardar.'**
  String get settingsUnsaved;

  /// No description provided for @settingsDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get settingsDiscard;

  /// No description provided for @ratesTitle.
  ///
  /// In es, this message translates to:
  /// **'Tipos de cambio'**
  String get ratesTitle;

  /// No description provided for @ratesHint.
  ///
  /// In es, this message translates to:
  /// **'Valores de referencia de Frankfurter (frankfurter.dev), de uso gratuito y sin clave. Son solo informativos: no modifican precios ni registros.'**
  String get ratesHint;

  /// No description provided for @ratesRefresh.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get ratesRefresh;

  /// No description provided for @ratesLoading.
  ///
  /// In es, this message translates to:
  /// **'Consultando tipos de cambio…'**
  String get ratesLoading;

  /// No description provided for @ratesOneUnit.
  ///
  /// In es, this message translates to:
  /// **'1 {from} equivale a'**
  String ratesOneUnit(String from);

  /// No description provided for @ratesAsOf.
  ///
  /// In es, this message translates to:
  /// **'Tasa del {date}'**
  String ratesAsOf(String date);

  /// No description provided for @ratesCheckedAt.
  ///
  /// In es, this message translates to:
  /// **'Consultado el {date}'**
  String ratesCheckedAt(String date);

  /// No description provided for @ratesStale.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar. Se muestra el último dato disponible.'**
  String get ratesStale;

  /// No description provided for @ratesUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Los tipos de cambio no están disponibles por ahora y no hay un dato guardado. La aplicación sigue funcionando con normalidad.'**
  String get ratesUnavailable;

  /// No description provided for @ratesUnavailableOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión o el servicio no responde.'**
  String get ratesUnavailableOffline;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
