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

  /// No description provided for @navSectionHome.
  ///
  /// In es, this message translates to:
  /// **'INICIO'**
  String get navSectionHome;

  /// No description provided for @navSectionOperations.
  ///
  /// In es, this message translates to:
  /// **'OPERACIONES'**
  String get navSectionOperations;

  /// No description provided for @navSectionAdministration.
  ///
  /// In es, this message translates to:
  /// **'ADMINISTRACIÓN'**
  String get navSectionAdministration;

  /// No description provided for @navSectionInformation.
  ///
  /// In es, this message translates to:
  /// **'INFORMACIÓN'**
  String get navSectionInformation;

  /// No description provided for @navSectionSystem.
  ///
  /// In es, this message translates to:
  /// **'SISTEMA'**
  String get navSectionSystem;

  /// No description provided for @navSectionMyWork.
  ///
  /// In es, this message translates to:
  /// **'MI TRABAJO'**
  String get navSectionMyWork;

  /// No description provided for @navSectionMyAccount.
  ///
  /// In es, this message translates to:
  /// **'MI CUENTA'**
  String get navSectionMyAccount;

  /// No description provided for @navGroupService.
  ///
  /// In es, this message translates to:
  /// **'Servicio y cocina'**
  String get navGroupService;

  /// No description provided for @navGroupInventory.
  ///
  /// In es, this message translates to:
  /// **'Inventario y abastecimiento'**
  String get navGroupInventory;

  /// No description provided for @navGroupPeople.
  ///
  /// In es, this message translates to:
  /// **'Personal y permisos'**
  String get navGroupPeople;

  /// No description provided for @navGroupAttendance.
  ///
  /// In es, this message translates to:
  /// **'Asistencia y terminales'**
  String get navGroupAttendance;

  /// No description provided for @navGroupSecurity.
  ///
  /// In es, this message translates to:
  /// **'Seguridad y auditoría'**
  String get navGroupSecurity;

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

  /// No description provided for @adminPedidosHoy.
  ///
  /// In es, this message translates to:
  /// **'Pedidos hoy'**
  String get adminPedidosHoy;

  /// No description provided for @adminPedidosAbiertos.
  ///
  /// In es, this message translates to:
  /// **'Pedidos abiertos'**
  String get adminPedidosAbiertos;

  /// No description provided for @adminMesasOcupadas.
  ///
  /// In es, this message translates to:
  /// **'Mesas ocupadas'**
  String get adminMesasOcupadas;

  /// No description provided for @adminLugar.
  ///
  /// In es, this message translates to:
  /// **'Lugar'**
  String get adminLugar;

  /// No description provided for @adminResponsable.
  ///
  /// In es, this message translates to:
  /// **'Responsable'**
  String get adminResponsable;

  /// No description provided for @adminProductos.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get adminProductos;

  /// No description provided for @adminEstado.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get adminEstado;

  /// No description provided for @adminPermisosDelRol.
  ///
  /// In es, this message translates to:
  /// **'Permisos del rol'**
  String get adminPermisosDelRol;

  /// No description provided for @attendanceHoy.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get attendanceHoy;

  /// No description provided for @attendanceHistorial.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get attendanceHistorial;

  /// No description provided for @attendanceHorarios.
  ///
  /// In es, this message translates to:
  /// **'Horarios'**
  String get attendanceHorarios;

  /// No description provided for @attendanceCorrecciones.
  ///
  /// In es, this message translates to:
  /// **'Correcciones'**
  String get attendanceCorrecciones;

  /// No description provided for @attendanceTrabajador.
  ///
  /// In es, this message translates to:
  /// **'Trabajador'**
  String get attendanceTrabajador;

  /// No description provided for @attendanceTodos.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get attendanceTodos;

  /// No description provided for @attendanceTodas.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get attendanceTodas;

  /// No description provided for @attendanceTardanzas.
  ///
  /// In es, this message translates to:
  /// **'Tardanzas'**
  String get attendanceTardanzas;

  /// No description provided for @attendanceRegularizadas.
  ///
  /// In es, this message translates to:
  /// **'Regularizadas'**
  String get attendanceRegularizadas;

  /// No description provided for @attendanceJornadasAbiertas.
  ///
  /// In es, this message translates to:
  /// **'Jornadas abiertas'**
  String get attendanceJornadasAbiertas;

  /// No description provided for @attendanceSinRegistros.
  ///
  /// In es, this message translates to:
  /// **'Sin registros.'**
  String get attendanceSinRegistros;

  /// No description provided for @attendanceRegularizar.
  ///
  /// In es, this message translates to:
  /// **'Regularizar'**
  String get attendanceRegularizar;

  /// No description provided for @attendanceNuevoHorario.
  ///
  /// In es, this message translates to:
  /// **'Nuevo horario'**
  String get attendanceNuevoHorario;

  /// No description provided for @attendanceNoHayHorariosConfigurados.
  ///
  /// In es, this message translates to:
  /// **'No hay horarios configurados.'**
  String get attendanceNoHayHorariosConfigurados;

  /// No description provided for @attendanceRespuestaAlTrabajador.
  ///
  /// In es, this message translates to:
  /// **'Respuesta al trabajador'**
  String get attendanceRespuestaAlTrabajador;

  /// No description provided for @attendanceEnviar.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get attendanceEnviar;

  /// No description provided for @attendanceSinSolicitudes.
  ///
  /// In es, this message translates to:
  /// **'Sin solicitudes.'**
  String get attendanceSinSolicitudes;

  /// No description provided for @attendanceAprobar.
  ///
  /// In es, this message translates to:
  /// **'Aprobar'**
  String get attendanceAprobar;

  /// No description provided for @attendanceRechazar.
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get attendanceRechazar;

  /// No description provided for @attendanceRestaurante.
  ///
  /// In es, this message translates to:
  /// **'Restaurante'**
  String get attendanceRestaurante;

  /// No description provided for @attendanceCerrar.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get attendanceCerrar;

  /// No description provided for @attendanceEntrada.
  ///
  /// In es, this message translates to:
  /// **'Entrada'**
  String get attendanceEntrada;

  /// No description provided for @attendanceSalida.
  ///
  /// In es, this message translates to:
  /// **'Salida'**
  String get attendanceSalida;

  /// No description provided for @attendanceTodasLasFechas.
  ///
  /// In es, this message translates to:
  /// **'Todas las fechas'**
  String get attendanceTodasLasFechas;

  /// No description provided for @attendanceDepurarUbicaciones.
  ///
  /// In es, this message translates to:
  /// **'Depurar ubicaciones'**
  String get attendanceDepurarUbicaciones;

  /// No description provided for @attendanceDepurar.
  ///
  /// In es, this message translates to:
  /// **'Depurar'**
  String get attendanceDepurar;

  /// No description provided for @attendanceLatitud.
  ///
  /// In es, this message translates to:
  /// **'Latitud'**
  String get attendanceLatitud;

  /// No description provided for @attendanceLongitud.
  ///
  /// In es, this message translates to:
  /// **'Longitud'**
  String get attendanceLongitud;

  /// No description provided for @attendanceRadioMetros.
  ///
  /// In es, this message translates to:
  /// **'Radio (metros)'**
  String get attendanceRadioMetros;

  /// No description provided for @attendancePrivacidad.
  ///
  /// In es, this message translates to:
  /// **'Privacidad'**
  String get attendancePrivacidad;

  /// No description provided for @attendanceDepurarUbicacionesAntiguas.
  ///
  /// In es, this message translates to:
  /// **'Depurar ubicaciones antiguas'**
  String get attendanceDepurarUbicacionesAntiguas;

  /// No description provided for @attendanceEscanearQrDeAsistencia.
  ///
  /// In es, this message translates to:
  /// **'Escanear QR de asistencia'**
  String get attendanceEscanearQrDeAsistencia;

  /// No description provided for @attendanceMostrarQrDeAsistencia.
  ///
  /// In es, this message translates to:
  /// **'Mostrar QR de asistencia'**
  String get attendanceMostrarQrDeAsistencia;

  /// No description provided for @attendanceTuRolNoPuedeGenerar.
  ///
  /// In es, this message translates to:
  /// **'Tu rol no puede generar el QR de asistencia.'**
  String get attendanceTuRolNoPuedeGenerar;

  /// No description provided for @attendanceRenovarAhora.
  ///
  /// In es, this message translates to:
  /// **'Renovar ahora'**
  String get attendanceRenovarAhora;

  /// No description provided for @attendanceTuRolNoRegistraAsistencia.
  ///
  /// In es, this message translates to:
  /// **'Tu rol no registra asistencia con QR.'**
  String get attendanceTuRolNoRegistraAsistencia;

  /// No description provided for @attendanceAbrirAjustes.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get attendanceAbrirAjustes;

  /// No description provided for @attendanceFecha.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get attendanceFecha;

  /// No description provided for @attendanceEntradaYSalida.
  ///
  /// In es, this message translates to:
  /// **'Entrada y salida'**
  String get attendanceEntradaYSalida;

  /// No description provided for @attendanceMotivo.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get attendanceMotivo;

  /// No description provided for @attendanceEntradaHoraDeLima.
  ///
  /// In es, this message translates to:
  /// **'Entrada (hora de Lima)'**
  String get attendanceEntradaHoraDeLima;

  /// No description provided for @attendanceSalidaOpcional.
  ///
  /// In es, this message translates to:
  /// **'Salida (opcional)'**
  String get attendanceSalidaOpcional;

  /// No description provided for @attendanceMotivoObligatorio.
  ///
  /// In es, this message translates to:
  /// **'Motivo (obligatorio)'**
  String get attendanceMotivoObligatorio;

  /// No description provided for @attendanceNombreDelTurno.
  ///
  /// In es, this message translates to:
  /// **'Nombre del turno'**
  String get attendanceNombreDelTurno;

  /// No description provided for @attendanceInicio.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get attendanceInicio;

  /// No description provided for @attendanceFin.
  ///
  /// In es, this message translates to:
  /// **'Fin'**
  String get attendanceFin;

  /// No description provided for @attendanceToleranciaMinutos.
  ///
  /// In es, this message translates to:
  /// **'Tolerancia (minutos)'**
  String get attendanceToleranciaMinutos;

  /// No description provided for @attendanceActivo.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get attendanceActivo;

  /// No description provided for @attendanceHorarioAsignado.
  ///
  /// In es, this message translates to:
  /// **'Horario asignado'**
  String get attendanceHorarioAsignado;

  /// No description provided for @attendanceSinHorario.
  ///
  /// In es, this message translates to:
  /// **'Sin horario'**
  String get attendanceSinHorario;

  /// No description provided for @auditSinActividadRegistrada.
  ///
  /// In es, this message translates to:
  /// **'Sin actividad registrada.'**
  String get auditSinActividadRegistrada;

  /// No description provided for @cashierAbrirCaja.
  ///
  /// In es, this message translates to:
  /// **'Abrir caja'**
  String get cashierAbrirCaja;

  /// No description provided for @cashierFondoInicialEnEfectivoS.
  ///
  /// In es, this message translates to:
  /// **'Fondo inicial en efectivo (S/)'**
  String get cashierFondoInicialEnEfectivoS;

  /// No description provided for @cashierCajaAbierta.
  ///
  /// In es, this message translates to:
  /// **'Caja abierta'**
  String get cashierCajaAbierta;

  /// No description provided for @cashierRegistrarIngreso.
  ///
  /// In es, this message translates to:
  /// **'Registrar ingreso'**
  String get cashierRegistrarIngreso;

  /// No description provided for @cashierRegistrarEgreso.
  ///
  /// In es, this message translates to:
  /// **'Registrar egreso'**
  String get cashierRegistrarEgreso;

  /// No description provided for @cashierCerrarCaja.
  ///
  /// In es, this message translates to:
  /// **'Cerrar caja'**
  String get cashierCerrarCaja;

  /// No description provided for @cashierMovimientosDeLaCaja.
  ///
  /// In es, this message translates to:
  /// **'Movimientos de la caja'**
  String get cashierMovimientosDeLaCaja;

  /// No description provided for @cashierSinIngresosNiEgresosRegistrados.
  ///
  /// In es, this message translates to:
  /// **'Sin ingresos ni egresos registrados.'**
  String get cashierSinIngresosNiEgresosRegistrados;

  /// No description provided for @cashierCobrar.
  ///
  /// In es, this message translates to:
  /// **'Cobrar'**
  String get cashierCobrar;

  /// No description provided for @cashierPedidosEntregadosEnMesaAl.
  ///
  /// In es, this message translates to:
  /// **'Pedidos entregados en mesa. Al cobrar, la mesa queda libre.'**
  String get cashierPedidosEntregadosEnMesaAl;

  /// No description provided for @cashierIrACaja.
  ///
  /// In es, this message translates to:
  /// **'Ir a Caja'**
  String get cashierIrACaja;

  /// No description provided for @cashierNoHayPedidosEntregadosPor.
  ///
  /// In es, this message translates to:
  /// **'No hay pedidos entregados por cobrar.'**
  String get cashierNoHayPedidosEntregadosPor;

  /// No description provided for @cashierVentas.
  ///
  /// In es, this message translates to:
  /// **'Ventas'**
  String get cashierVentas;

  /// No description provided for @cashierPedidosCobradosHorasDeLima.
  ///
  /// In es, this message translates to:
  /// **'Pedidos cobrados. Horas de Lima.'**
  String get cashierPedidosCobradosHorasDeLima;

  /// No description provided for @cashierTotalVendido.
  ///
  /// In es, this message translates to:
  /// **'Total vendido'**
  String get cashierTotalVendido;

  /// No description provided for @cashierNoHayVentasEnEste.
  ///
  /// In es, this message translates to:
  /// **'No hay ventas en este periodo.'**
  String get cashierNoHayVentasEnEste;

  /// No description provided for @cashierHistorialDeCajas.
  ///
  /// In es, this message translates to:
  /// **'Historial de cajas'**
  String get cashierHistorialDeCajas;

  /// No description provided for @cashierMontoS.
  ///
  /// In es, this message translates to:
  /// **'Monto (S/)'**
  String get cashierMontoS;

  /// No description provided for @cashierConcepto.
  ///
  /// In es, this message translates to:
  /// **'Concepto'**
  String get cashierConcepto;

  /// No description provided for @cashierEfectivoContadoS.
  ///
  /// In es, this message translates to:
  /// **'Efectivo contado (S/)'**
  String get cashierEfectivoContadoS;

  /// No description provided for @cashierEfectivoRecibidoS.
  ///
  /// In es, this message translates to:
  /// **'Efectivo recibido (S/)'**
  String get cashierEfectivoRecibidoS;

  /// No description provided for @inventoryProveedores.
  ///
  /// In es, this message translates to:
  /// **'Proveedores'**
  String get inventoryProveedores;

  /// No description provided for @inventoryNoSeBorranSeDesactivan.
  ///
  /// In es, this message translates to:
  /// **'No se borran: se desactivan para conservar el historial de compras.'**
  String get inventoryNoSeBorranSeDesactivan;

  /// No description provided for @inventoryNuevoProveedor.
  ///
  /// In es, this message translates to:
  /// **'Nuevo proveedor'**
  String get inventoryNuevoProveedor;

  /// No description provided for @inventoryEditar.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get inventoryEditar;

  /// No description provided for @inventoryAlRecibirUnaCompraEl.
  ///
  /// In es, this message translates to:
  /// **'Al recibir una compra el stock sube y el costo de cada insumo se actualiza.'**
  String get inventoryAlRecibirUnaCompraEl;

  /// No description provided for @inventoryNuevaCompra.
  ///
  /// In es, this message translates to:
  /// **'Nueva compra'**
  String get inventoryNuevaCompra;

  /// No description provided for @inventoryRecibirCompra.
  ///
  /// In es, this message translates to:
  /// **'Recibir compra'**
  String get inventoryRecibirCompra;

  /// No description provided for @inventoryStockActualElStockSolo.
  ///
  /// In es, this message translates to:
  /// **'Stock actual. El stock solo cambia con un movimiento.'**
  String get inventoryStockActualElStockSolo;

  /// No description provided for @inventoryNuevoInsumo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo insumo'**
  String get inventoryNuevoInsumo;

  /// No description provided for @inventoryNoHayInsumosParaMostrar.
  ///
  /// In es, this message translates to:
  /// **'No hay insumos para mostrar.'**
  String get inventoryNoHayInsumosParaMostrar;

  /// No description provided for @inventoryCosto.
  ///
  /// In es, this message translates to:
  /// **'Costo'**
  String get inventoryCosto;

  /// No description provided for @inventoryMovimientos.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get inventoryMovimientos;

  /// No description provided for @inventoryRecetas.
  ///
  /// In es, this message translates to:
  /// **'Recetas'**
  String get inventoryRecetas;

  /// No description provided for @inventoryNoHayPlatosEnLa.
  ///
  /// In es, this message translates to:
  /// **'No hay platos en la carta.'**
  String get inventoryNoHayPlatosEnLa;

  /// No description provided for @inventoryT0CostoNoRegistrado.
  ///
  /// In es, this message translates to:
  /// **'0 = costo no registrado.'**
  String get inventoryT0CostoNoRegistrado;

  /// No description provided for @inventorySumar.
  ///
  /// In es, this message translates to:
  /// **'Sumar'**
  String get inventorySumar;

  /// No description provided for @inventoryRestar.
  ///
  /// In es, this message translates to:
  /// **'Restar'**
  String get inventoryRestar;

  /// No description provided for @inventoryRucOpcional.
  ///
  /// In es, this message translates to:
  /// **'RUC (opcional)'**
  String get inventoryRucOpcional;

  /// No description provided for @inventoryContacto.
  ///
  /// In es, this message translates to:
  /// **'Contacto'**
  String get inventoryContacto;

  /// No description provided for @inventoryEligeElProveedorYLos.
  ///
  /// In es, this message translates to:
  /// **'Elige el proveedor y los insumos que le compras.'**
  String get inventoryEligeElProveedorYLos;

  /// No description provided for @inventoryProveedor.
  ///
  /// In es, this message translates to:
  /// **'Proveedor'**
  String get inventoryProveedor;

  /// No description provided for @inventoryCantidadYCostoPorUnidad.
  ///
  /// In es, this message translates to:
  /// **'Cantidad y costo por unidad de cada insumo.'**
  String get inventoryCantidadYCostoPorUnidad;

  /// No description provided for @inventoryQuitar.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get inventoryQuitar;

  /// No description provided for @inventoryAgregarInsumo.
  ///
  /// In es, this message translates to:
  /// **'Agregar insumo'**
  String get inventoryAgregarInsumo;

  /// No description provided for @inventoryCancelarCompra.
  ///
  /// In es, this message translates to:
  /// **'Cancelar compra'**
  String get inventoryCancelarCompra;

  /// No description provided for @inventoryInsumo.
  ///
  /// In es, this message translates to:
  /// **'Insumo'**
  String get inventoryInsumo;

  /// No description provided for @inventoryAbrir.
  ///
  /// In es, this message translates to:
  /// **'Abrir'**
  String get inventoryAbrir;

  /// No description provided for @inventoryFotoOpcional.
  ///
  /// In es, this message translates to:
  /// **'Foto (opcional)'**
  String get inventoryFotoOpcional;

  /// No description provided for @inventoryNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get inventoryNombre;

  /// No description provided for @inventoryUnidad.
  ///
  /// In es, this message translates to:
  /// **'Unidad'**
  String get inventoryUnidad;

  /// No description provided for @inventoryAgregarInsumos.
  ///
  /// In es, this message translates to:
  /// **'Agregar insumos'**
  String get inventoryAgregarInsumos;

  /// No description provided for @inventoryBuscarPorNombre.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre'**
  String get inventoryBuscarPorNombre;

  /// No description provided for @inventoryDisponibilidad.
  ///
  /// In es, this message translates to:
  /// **'Disponibilidad'**
  String get inventoryDisponibilidad;

  /// No description provided for @inventoryAnterior.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get inventoryAnterior;

  /// No description provided for @inventorySiguiente.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get inventorySiguiente;

  /// No description provided for @kitchenNoSePudoCargarEl.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el detalle.'**
  String get kitchenNoSePudoCargarEl;

  /// No description provided for @kitchenFaltaStock.
  ///
  /// In es, this message translates to:
  /// **'Falta stock'**
  String get kitchenFaltaStock;

  /// No description provided for @menuNoTienesPermisosParaAdministrar.
  ///
  /// In es, this message translates to:
  /// **'No tienes permisos para administrar la carta.'**
  String get menuNoTienesPermisosParaAdministrar;

  /// No description provided for @menuNuevoPlato.
  ///
  /// In es, this message translates to:
  /// **'Nuevo plato'**
  String get menuNuevoPlato;

  /// No description provided for @menuPlatos.
  ///
  /// In es, this message translates to:
  /// **'Platos'**
  String get menuPlatos;

  /// No description provided for @menuEditarPlato.
  ///
  /// In es, this message translates to:
  /// **'Editar plato'**
  String get menuEditarPlato;

  /// No description provided for @menuImagenNoDisponible.
  ///
  /// In es, this message translates to:
  /// **'Imagen no disponible'**
  String get menuImagenNoDisponible;

  /// No description provided for @menuPrecioS.
  ///
  /// In es, this message translates to:
  /// **'Precio (S/)'**
  String get menuPrecioS;

  /// No description provided for @menuQuitarFoto.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get menuQuitarFoto;

  /// No description provided for @menuUrlHttpsDeLaImagen.
  ///
  /// In es, this message translates to:
  /// **'URL HTTPS de la imagen (opcional)'**
  String get menuUrlHttpsDeLaImagen;

  /// No description provided for @orderTocaUnPedidoParaVer.
  ///
  /// In es, this message translates to:
  /// **'Toca un pedido para ver su detalle.'**
  String get orderTocaUnPedidoParaVer;

  /// No description provided for @orderPlato.
  ///
  /// In es, this message translates to:
  /// **'Plato'**
  String get orderPlato;

  /// No description provided for @orderCantidad.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get orderCantidad;

  /// No description provided for @orderObservacionesOpcional.
  ///
  /// In es, this message translates to:
  /// **'Observaciones (opcional)'**
  String get orderObservacionesOpcional;

  /// No description provided for @orderConfirmar.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get orderConfirmar;

  /// No description provided for @orderCancelarUnPedidoYaEntregado.
  ///
  /// In es, this message translates to:
  /// **'Cancelar un pedido ya entregado'**
  String get orderCancelarUnPedidoYaEntregado;

  /// No description provided for @orderEntiendoContinuar.
  ///
  /// In es, this message translates to:
  /// **'Entiendo, continuar'**
  String get orderEntiendoContinuar;

  /// No description provided for @orderDetalleDelPedido.
  ///
  /// In es, this message translates to:
  /// **'Detalle del pedido'**
  String get orderDetalleDelPedido;

  /// No description provided for @orderElPedidoNoExiste.
  ///
  /// In es, this message translates to:
  /// **'El pedido no existe.'**
  String get orderElPedidoNoExiste;

  /// No description provided for @orderEstePedidoYaNoAdmite.
  ///
  /// In es, this message translates to:
  /// **'Este pedido ya no admite cambios.'**
  String get orderEstePedidoYaNoAdmite;

  /// No description provided for @orderRetirar.
  ///
  /// In es, this message translates to:
  /// **'Retirar'**
  String get orderRetirar;

  /// No description provided for @orderMarcarEntregado.
  ///
  /// In es, this message translates to:
  /// **'Marcar entregado'**
  String get orderMarcarEntregado;

  /// No description provided for @orderCancelarPedido.
  ///
  /// In es, this message translates to:
  /// **'Cancelar pedido'**
  String get orderCancelarPedido;

  /// No description provided for @orderRegistrarPedido.
  ///
  /// In es, this message translates to:
  /// **'Registrar pedido'**
  String get orderRegistrarPedido;

  /// No description provided for @reportPedidosCobradosEnCajaHoras.
  ///
  /// In es, this message translates to:
  /// **'Pedidos cobrados en Caja. Horas de Lima.'**
  String get reportPedidosCobradosEnCajaHoras;

  /// No description provided for @reportPorCajero.
  ///
  /// In es, this message translates to:
  /// **'Por cajero'**
  String get reportPorCajero;

  /// No description provided for @reportAnalizarPlatosVendidos.
  ///
  /// In es, this message translates to:
  /// **'Analizar platos vendidos'**
  String get reportAnalizarPlatosVendidos;

  /// No description provided for @reportCostoYMargenEstimadosCon.
  ///
  /// In es, this message translates to:
  /// **'Costo y margen estimados con el costo vigente de los insumos.'**
  String get reportCostoYMargenEstimadosCon;

  /// No description provided for @reportNoHayPlatosVendidosEn.
  ///
  /// In es, this message translates to:
  /// **'No hay platos vendidos en este periodo.'**
  String get reportNoHayPlatosVendidosEn;

  /// No description provided for @reportJornadasYHorasPorPersona.
  ///
  /// In es, this message translates to:
  /// **'Jornadas y horas por persona. Solo informa; no calcula pagos ni sanciones.'**
  String get reportJornadasYHorasPorPersona;

  /// No description provided for @reportNoHayAsistenciasEnEste.
  ///
  /// In es, this message translates to:
  /// **'No hay asistencias en este periodo.'**
  String get reportNoHayAsistenciasEnEste;

  /// No description provided for @reportValorDelStockActualCompras.
  ///
  /// In es, this message translates to:
  /// **'Valor del stock actual, compras recibidas y mermas del periodo.'**
  String get reportValorDelStockActualCompras;

  /// No description provided for @reportMovimientosDelPeriodo.
  ///
  /// In es, this message translates to:
  /// **'Movimientos del periodo'**
  String get reportMovimientosDelPeriodo;

  /// No description provided for @reportInsumosConStockBajo.
  ///
  /// In es, this message translates to:
  /// **'Insumos con stock bajo'**
  String get reportInsumosConStockBajo;

  /// No description provided for @reportNinguno.
  ///
  /// In es, this message translates to:
  /// **'Ninguno.'**
  String get reportNinguno;

  /// No description provided for @reservationNoHayReservacionesEnEsta.
  ///
  /// In es, this message translates to:
  /// **'No hay reservaciones en esta vista.'**
  String get reservationNoHayReservacionesEnEsta;

  /// No description provided for @reservationVerPedido.
  ///
  /// In es, this message translates to:
  /// **'Ver pedido'**
  String get reservationVerPedido;

  /// No description provided for @reservationSentarYAbrirPedido.
  ///
  /// In es, this message translates to:
  /// **'Sentar y abrir pedido'**
  String get reservationSentarYAbrirPedido;

  /// No description provided for @reservationMesa.
  ///
  /// In es, this message translates to:
  /// **'Mesa'**
  String get reservationMesa;

  /// No description provided for @reservationNombreDelCliente.
  ///
  /// In es, this message translates to:
  /// **'Nombre del cliente'**
  String get reservationNombreDelCliente;

  /// No description provided for @reservationNotasOpcional.
  ///
  /// In es, this message translates to:
  /// **'Notas (opcional)'**
  String get reservationNotasOpcional;

  /// No description provided for @roleAccesoPorAsistencia.
  ///
  /// In es, this message translates to:
  /// **'Acceso por asistencia'**
  String get roleAccesoPorAsistencia;

  /// No description provided for @staffNoHayRestriccionesRegistradas.
  ///
  /// In es, this message translates to:
  /// **'No hay restricciones registradas.'**
  String get staffNoHayRestriccionesRegistradas;

  /// No description provided for @staffLevantar.
  ///
  /// In es, this message translates to:
  /// **'Levantar'**
  String get staffLevantar;

  /// No description provided for @staffTrabajadorRegistrado.
  ///
  /// In es, this message translates to:
  /// **'Trabajador registrado'**
  String get staffTrabajadorRegistrado;

  /// No description provided for @staffEnviarBienvenidaPorWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Enviar bienvenida por WhatsApp'**
  String get staffEnviarBienvenidaPorWhatsapp;

  /// No description provided for @staffFinalizar.
  ///
  /// In es, this message translates to:
  /// **'Finalizar'**
  String get staffFinalizar;

  /// No description provided for @staffPuedeRegularizarMarcaciones.
  ///
  /// In es, this message translates to:
  /// **'Puede regularizar marcaciones'**
  String get staffPuedeRegularizarMarcaciones;

  /// No description provided for @staffSuspender.
  ///
  /// In es, this message translates to:
  /// **'Suspender'**
  String get staffSuspender;

  /// No description provided for @staffDarDeBaja.
  ///
  /// In es, this message translates to:
  /// **'Dar de baja'**
  String get staffDarDeBaja;

  /// No description provided for @staffReactivar.
  ///
  /// In es, this message translates to:
  /// **'Reactivar'**
  String get staffReactivar;

  /// No description provided for @staffNoTienesPermisosParaModificar.
  ///
  /// In es, this message translates to:
  /// **'No tienes permisos para modificar este perfil.'**
  String get staffNoTienesPermisosParaModificar;

  /// No description provided for @staffDatosPersonales.
  ///
  /// In es, this message translates to:
  /// **'Datos personales'**
  String get staffDatosPersonales;

  /// No description provided for @staffNombres.
  ///
  /// In es, this message translates to:
  /// **'Nombres'**
  String get staffNombres;

  /// No description provided for @staffApellidos.
  ///
  /// In es, this message translates to:
  /// **'Apellidos'**
  String get staffApellidos;

  /// No description provided for @staffTipoDeDocumento.
  ///
  /// In es, this message translates to:
  /// **'Tipo de documento'**
  String get staffTipoDeDocumento;

  /// No description provided for @staffCorreo.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get staffCorreo;

  /// No description provided for @staffCelular.
  ///
  /// In es, this message translates to:
  /// **'Celular'**
  String get staffCelular;

  /// No description provided for @staffCelularAlternativoOpcional.
  ///
  /// In es, this message translates to:
  /// **'Celular alternativo (opcional)'**
  String get staffCelularAlternativoOpcional;

  /// No description provided for @staffPuesto.
  ///
  /// In es, this message translates to:
  /// **'Puesto'**
  String get staffPuesto;

  /// No description provided for @staffRol.
  ///
  /// In es, this message translates to:
  /// **'Rol'**
  String get staffRol;

  /// No description provided for @staffFechaDeIngreso.
  ///
  /// In es, this message translates to:
  /// **'Fecha de ingreso'**
  String get staffFechaDeIngreso;

  /// No description provided for @staffTipoDeMotivo.
  ///
  /// In es, this message translates to:
  /// **'Tipo de motivo'**
  String get staffTipoDeMotivo;

  /// No description provided for @staffMotivoConfidencial.
  ///
  /// In es, this message translates to:
  /// **'Motivo (confidencial)'**
  String get staffMotivoConfidencial;

  /// No description provided for @tableUnirMesas.
  ///
  /// In es, this message translates to:
  /// **'Unir mesas'**
  String get tableUnirMesas;

  /// No description provided for @tableNuevaMesa.
  ///
  /// In es, this message translates to:
  /// **'Nueva mesa'**
  String get tableNuevaMesa;

  /// No description provided for @tableColaborar.
  ///
  /// In es, this message translates to:
  /// **'Colaborar'**
  String get tableColaborar;

  /// No description provided for @tableEditarMesa.
  ///
  /// In es, this message translates to:
  /// **'Editar mesa'**
  String get tableEditarMesa;

  /// No description provided for @tableSepararMesas.
  ///
  /// In es, this message translates to:
  /// **'Separar mesas'**
  String get tableSepararMesas;

  /// No description provided for @tableNoHayMesasLibresPara.
  ///
  /// In es, this message translates to:
  /// **'No hay mesas libres para unir.'**
  String get tableNoHayMesasLibresPara;

  /// No description provided for @tableCapacidad.
  ///
  /// In es, this message translates to:
  /// **'Capacidad'**
  String get tableCapacidad;

  /// No description provided for @tableMesaActiva.
  ///
  /// In es, this message translates to:
  /// **'Mesa activa'**
  String get tableMesaActiva;

  /// No description provided for @userNuevoTrabajador.
  ///
  /// In es, this message translates to:
  /// **'Nuevo trabajador'**
  String get userNuevoTrabajador;

  /// No description provided for @userSinResultados.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados.'**
  String get userSinResultados;

  /// No description provided for @userBuscarPorNombreDocumentoO.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, documento o correo'**
  String get userBuscarPorNombreDocumentoO;

  /// No description provided for @userTodosLosRoles.
  ///
  /// In es, this message translates to:
  /// **'Todos los roles'**
  String get userTodosLosRoles;

  /// No description provided for @userTodosLosEstados.
  ///
  /// In es, this message translates to:
  /// **'Todos los estados'**
  String get userTodosLosEstados;

  /// No description provided for @utensilDisponiblesYEnUsoLas.
  ///
  /// In es, this message translates to:
  /// **'Disponibles y en uso. Las existencias solo cambian con un movimiento.'**
  String get utensilDisponiblesYEnUsoLas;

  /// No description provided for @utensilNuevoUtensilio.
  ///
  /// In es, this message translates to:
  /// **'Nuevo utensilio'**
  String get utensilNuevoUtensilio;

  /// No description provided for @utensilNoHayUtensiliosParaMostrar.
  ///
  /// In es, this message translates to:
  /// **'No hay utensilios para mostrar.'**
  String get utensilNoHayUtensiliosParaMostrar;

  /// No description provided for @utensilPorMesero.
  ///
  /// In es, this message translates to:
  /// **'Por mesero'**
  String get utensilPorMesero;

  /// No description provided for @utensilLoQueCadaMeseroTiene.
  ///
  /// In es, this message translates to:
  /// **'Lo que cada mesero tiene en uso ahora.'**
  String get utensilLoQueCadaMeseroTiene;

  /// No description provided for @utensilNadieTieneUtensiliosEnUso.
  ///
  /// In es, this message translates to:
  /// **'Nadie tiene utensilios en uso.'**
  String get utensilNadieTieneUtensiliosEnUso;

  /// No description provided for @utensilCostoPorUnidadS.
  ///
  /// In es, this message translates to:
  /// **'Costo por unidad (S/)'**
  String get utensilCostoPorUnidadS;

  /// No description provided for @waiterMisPedidos.
  ///
  /// In es, this message translates to:
  /// **'Mis pedidos'**
  String get waiterMisPedidos;

  /// No description provided for @adminBienvenido.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido, {p1}'**
  String adminBienvenido(Object p1);

  /// No description provided for @adminResumenGeneralDelRestaurante.
  ///
  /// In es, this message translates to:
  /// **'{p1} · resumen general del restaurante'**
  String adminResumenGeneralDelRestaurante(Object p1);

  /// No description provided for @adminUltimosPedidos.
  ///
  /// In es, this message translates to:
  /// **'Últimos pedidos'**
  String get adminUltimosPedidos;

  /// No description provided for @attendancePresentes.
  ///
  /// In es, this message translates to:
  /// **'Presentes'**
  String get attendancePresentes;

  /// No description provided for @attendancePuntuales.
  ///
  /// In es, this message translates to:
  /// **'Puntuales'**
  String get attendancePuntuales;

  /// No description provided for @attendanceAusencias.
  ///
  /// In es, this message translates to:
  /// **'Ausencias'**
  String get attendanceAusencias;

  /// No description provided for @attendancePresentesAhora.
  ///
  /// In es, this message translates to:
  /// **'Presentes ahora'**
  String get attendancePresentesAhora;

  /// No description provided for @attendanceMarcacionRegistradaYAuditada.
  ///
  /// In es, this message translates to:
  /// **'Marcación registrada y auditada.'**
  String get attendanceMarcacionRegistradaYAuditada;

  /// No description provided for @attendanceRegistrarMarcacion.
  ///
  /// In es, this message translates to:
  /// **'Registrar marcación'**
  String get attendanceRegistrarMarcacion;

  /// No description provided for @attendanceOpenstreetmap.
  ///
  /// In es, this message translates to:
  /// **'© OpenStreetMap'**
  String get attendanceOpenstreetmap;

  /// No description provided for @attendanceDistanciaAlRestauranteM.
  ///
  /// In es, this message translates to:
  /// **'Distancia al restaurante: {p1} m'**
  String attendanceDistanciaAlRestauranteM(Object p1);

  /// No description provided for @attendancePrecisionDelGpsM.
  ///
  /// In es, this message translates to:
  /// **'Precisión del GPS: ±{p1} m'**
  String attendancePrecisionDelGpsM(Object p1);

  /// No description provided for @attendanceActivos.
  ///
  /// In es, this message translates to:
  /// **'Activos ({p1})'**
  String attendanceActivos(Object p1);

  /// No description provided for @attendanceUbicacion.
  ///
  /// In es, this message translates to:
  /// **'Ubicación'**
  String get attendanceUbicacion;

  /// No description provided for @attendanceMarcacion.
  ///
  /// In es, this message translates to:
  /// **'Marcación'**
  String get attendanceMarcacion;

  /// No description provided for @attendanceUbicacionGuardada.
  ///
  /// In es, this message translates to:
  /// **'Ubicación guardada.'**
  String get attendanceUbicacionGuardada;

  /// No description provided for @attendanceSeDepuraronRegistros.
  ///
  /// In es, this message translates to:
  /// **'{p1, plural, =1{Se depuró 1 registro.} other{Se depuraron {p1} registros.}}'**
  String attendanceSeDepuraronRegistros(int p1);

  /// No description provided for @attendanceGuardarUbicacion.
  ///
  /// In es, this message translates to:
  /// **'Guardar ubicación'**
  String get attendanceGuardarUbicacion;

  /// No description provided for @attendanceSolicitarCorreccion.
  ///
  /// In es, this message translates to:
  /// **'Solicitar corrección'**
  String get attendanceSolicitarCorreccion;

  /// No description provided for @attendanceAunNoTienesMarcaciones.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes marcaciones.'**
  String get attendanceAunNoTienesMarcaciones;

  /// No description provided for @attendanceNoSePudoUsar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo usar la cámara: {p1}'**
  String attendanceNoSePudoUsar(Object p1);

  /// No description provided for @attendanceRegistrarPendienteDeRevision.
  ///
  /// In es, this message translates to:
  /// **'Registrar pendiente de revisión'**
  String get attendanceRegistrarPendienteDeRevision;

  /// No description provided for @attendanceQueCorregir.
  ///
  /// In es, this message translates to:
  /// **'Qué corregir'**
  String get attendanceQueCorregir;

  /// No description provided for @attendanceMarcacionSupervisada.
  ///
  /// In es, this message translates to:
  /// **'Marcación supervisada'**
  String get attendanceMarcacionSupervisada;

  /// No description provided for @attendanceTurnoNocturnoTerminaAl.
  ///
  /// In es, this message translates to:
  /// **'Turno nocturno: termina al día siguiente.'**
  String get attendanceTurnoNocturnoTerminaAl;

  /// No description provided for @attendanceDiasEnQueInicia.
  ///
  /// In es, this message translates to:
  /// **'Días en que inicia el turno'**
  String get attendanceDiasEnQueInicia;

  /// No description provided for @cashierAbiertaPorHoraDe.
  ///
  /// In es, this message translates to:
  /// **'Abierta por {p1}{p2} (hora de Lima).'**
  String cashierAbiertaPorHoraDe(Object p1, Object p2);

  /// No description provided for @cashierVuelto.
  ///
  /// In es, this message translates to:
  /// **'Vuelto {p1}'**
  String cashierVuelto(Object p1);

  /// No description provided for @cashierAunNoHayCajas.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay cajas registradas.'**
  String get cashierAunNoHayCajas;

  /// No description provided for @cashierAbierta.
  ///
  /// In es, this message translates to:
  /// **'Abierta'**
  String get cashierAbierta;

  /// No description provided for @cashierNota.
  ///
  /// In es, this message translates to:
  /// **'Nota: {p1}'**
  String cashierNota(Object p1);

  /// No description provided for @cashierRegistrar.
  ///
  /// In es, this message translates to:
  /// **'Registrar {p1}'**
  String cashierRegistrar(Object p1);

  /// No description provided for @cashierCobrar2.
  ///
  /// In es, this message translates to:
  /// **'Cobrar · {p1}'**
  String cashierCobrar2(Object p1);

  /// No description provided for @cashierAtendio.
  ///
  /// In es, this message translates to:
  /// **'Atendió: {p1}'**
  String cashierAtendio(Object p1);

  /// No description provided for @inventoryAunNoHayProveedores.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay proveedores.'**
  String get inventoryAunNoHayProveedores;

  /// No description provided for @inventoryInactivo.
  ///
  /// In es, this message translates to:
  /// **'Inactivo'**
  String get inventoryInactivo;

  /// No description provided for @inventoryAunNoHayCompras.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay compras.'**
  String get inventoryAunNoHayCompras;

  /// No description provided for @inventoryMotivo.
  ///
  /// In es, this message translates to:
  /// **'Motivo: {p1}'**
  String inventoryMotivo(Object p1);

  /// No description provided for @inventoryTodos.
  ///
  /// In es, this message translates to:
  /// **'Todos ({p1})'**
  String inventoryTodos(Object p1);

  /// No description provided for @inventoryStockBajo.
  ///
  /// In es, this message translates to:
  /// **'Stock bajo ({p1})'**
  String inventoryStockBajo(Object p1);

  /// No description provided for @inventoryAgotado.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get inventoryAgotado;

  /// No description provided for @inventoryStockBajo2.
  ///
  /// In es, this message translates to:
  /// **'Stock bajo'**
  String get inventoryStockBajo2;

  /// No description provided for @inventoryLosUltimos100Son.
  ///
  /// In es, this message translates to:
  /// **'Los últimos 100. Son de solo lectura: no se editan ni se borran.'**
  String get inventoryLosUltimos100Son;

  /// No description provided for @inventoryAunNoHayMovimientos.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay movimientos.'**
  String get inventoryAunNoHayMovimientos;

  /// No description provided for @inventoryInsumosPorPorcionDe.
  ///
  /// In es, this message translates to:
  /// **'Insumos por porción de cada plato. El costo y el margen los ve la administración.'**
  String get inventoryInsumosPorPorcionDe;

  /// No description provided for @inventoryCosto2.
  ///
  /// In es, this message translates to:
  /// **'Costo · {p1}'**
  String inventoryCosto2(Object p1);

  /// No description provided for @inventoryCostoPorS.
  ///
  /// In es, this message translates to:
  /// **'Costo por {p1} (S/)'**
  String inventoryCostoPorS(Object p1);

  /// No description provided for @inventoryStockActual.
  ///
  /// In es, this message translates to:
  /// **'Stock actual: {p1}'**
  String inventoryStockActual(Object p1);

  /// No description provided for @inventoryCantidad.
  ///
  /// In es, this message translates to:
  /// **'Cantidad ({p1})'**
  String inventoryCantidad(Object p1);

  /// No description provided for @inventoryNombreORazonSocial.
  ///
  /// In es, this message translates to:
  /// **'Nombre o razón social'**
  String get inventoryNombreORazonSocial;

  /// No description provided for @inventoryTelefono.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get inventoryTelefono;

  /// No description provided for @inventoryInsumo2.
  ///
  /// In es, this message translates to:
  /// **'Insumo {p1}'**
  String inventoryInsumo2(Object p1);

  /// No description provided for @inventoryReceta.
  ///
  /// In es, this message translates to:
  /// **'Receta · {p1}'**
  String inventoryReceta(Object p1);

  /// No description provided for @inventoryCantidadDeCadaInsumo.
  ///
  /// In es, this message translates to:
  /// **'Cantidad de cada insumo por porción.'**
  String get inventoryCantidadDeCadaInsumo;

  /// No description provided for @inventoryCant.
  ///
  /// In es, this message translates to:
  /// **'Cant. ({p1})'**
  String inventoryCant(Object p1);

  /// No description provided for @inventoryCostoPorPorcionS.
  ///
  /// In es, this message translates to:
  /// **'Costo por porción: S/ {p1}'**
  String inventoryCostoPorPorcionS(Object p1);

  /// No description provided for @inventoryEscanearCodigoDeBarras.
  ///
  /// In es, this message translates to:
  /// **'Escanear código de barras'**
  String get inventoryEscanearCodigoDeBarras;

  /// No description provided for @inventoryBuscandoProducto.
  ///
  /// In es, this message translates to:
  /// **'Buscando producto…'**
  String get inventoryBuscandoProducto;

  /// No description provided for @inventoryCamara.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get inventoryCamara;

  /// No description provided for @inventoryGaleria.
  ///
  /// In es, this message translates to:
  /// **'Galería'**
  String get inventoryGaleria;

  /// No description provided for @inventoryStockMinimo.
  ///
  /// In es, this message translates to:
  /// **'Stock mínimo ({p1})'**
  String inventoryStockMinimo(Object p1);

  /// No description provided for @kitchenIniciaSesionParaVer.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para ver la cocina.'**
  String get kitchenIniciaSesionParaVer;

  /// No description provided for @kitchenPedidosRegistradosDelMas.
  ///
  /// In es, this message translates to:
  /// **'Pedidos registrados, del más antiguo al más reciente. Hora de Lima.'**
  String get kitchenPedidosRegistradosDelMas;

  /// No description provided for @kitchenSinPedidosAqui.
  ///
  /// In es, this message translates to:
  /// **'Sin pedidos aquí.'**
  String get kitchenSinPedidosAqui;

  /// No description provided for @kitchenForzarListo.
  ///
  /// In es, this message translates to:
  /// **'Forzar «Listo»'**
  String get kitchenForzarListo;

  /// No description provided for @menuAdministracionDeLaCarta.
  ///
  /// In es, this message translates to:
  /// **'Administración de la carta'**
  String get menuAdministracionDeLaCarta;

  /// No description provided for @menuNuevaCategoria.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría'**
  String get menuNuevaCategoria;

  /// No description provided for @menuCategorias.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get menuCategorias;

  /// No description provided for @menuCreaUnaCategoriaAntes.
  ///
  /// In es, this message translates to:
  /// **'Crea una categoría antes de agregar platos.'**
  String get menuCreaUnaCategoriaAntes;

  /// No description provided for @menuEditarCategoria.
  ///
  /// In es, this message translates to:
  /// **'Editar categoría'**
  String get menuEditarCategoria;

  /// No description provided for @menuAunNoHayPlatos.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay platos registrados.'**
  String get menuAunNoHayPlatos;

  /// No description provided for @menuAunNoHayCategorias.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay categorías en la carta.'**
  String get menuAunNoHayCategorias;

  /// No description provided for @menuDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get menuDescripcion;

  /// No description provided for @menuCategoria.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get menuCategoria;

  /// No description provided for @orderAunNoHayPedidos.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay pedidos para mostrar.'**
  String get orderAunNoHayPedidos;

  /// No description provided for @orderResponsable.
  ///
  /// In es, this message translates to:
  /// **'Responsable: {p1}'**
  String orderResponsable(Object p1);

  /// No description provided for @orderAunNoHayProductos.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay productos en este pedido.'**
  String get orderAunNoHayProductos;

  /// No description provided for @orderAnadirPlato.
  ///
  /// In es, this message translates to:
  /// **'Añadir plato'**
  String get orderAnadirPlato;

  /// No description provided for @orderCancelarElPedidoY.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar el pedido y liberar la mesa?'**
  String get orderCancelarElPedidoY;

  /// No description provided for @orderMotivoDeLaCancelacion.
  ///
  /// In es, this message translates to:
  /// **'Motivo de la cancelación'**
  String get orderMotivoDeLaCancelacion;

  /// No description provided for @reportVentas.
  ///
  /// In es, this message translates to:
  /// **'Ventas · {p1}'**
  String reportVentas(Object p1);

  /// No description provided for @reportPorMetodoDePago.
  ///
  /// In es, this message translates to:
  /// **'Por método de pago'**
  String get reportPorMetodoDePago;

  /// No description provided for @reportPorDia.
  ///
  /// In es, this message translates to:
  /// **'Por día'**
  String get reportPorDia;

  /// No description provided for @reportPlatos.
  ///
  /// In es, this message translates to:
  /// **'Platos · {p1}'**
  String reportPlatos(Object p1);

  /// No description provided for @reportAsistencia.
  ///
  /// In es, this message translates to:
  /// **'Asistencia · {p1}'**
  String reportAsistencia(Object p1);

  /// No description provided for @reportInventarioYCostos.
  ///
  /// In es, this message translates to:
  /// **'Inventario y costos · {p1}'**
  String reportInventarioYCostos(Object p1);

  /// No description provided for @reservationIniciaSesionParaVer.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para ver reservaciones.'**
  String get reservationIniciaSesionParaVer;

  /// No description provided for @reservationHorasEnLimaCada.
  ///
  /// In es, this message translates to:
  /// **'Horas en Lima. Cada reservación ocupa la mesa 2 horas.'**
  String get reservationHorasEnLimaCada;

  /// No description provided for @reservationNuevaReservacion.
  ///
  /// In es, this message translates to:
  /// **'Nueva reservación'**
  String get reservationNuevaReservacion;

  /// No description provided for @reservationNotas.
  ///
  /// In es, this message translates to:
  /// **'Notas: {p1}'**
  String reservationNotas(Object p1);

  /// No description provided for @reservationMotivoDeCancelacion.
  ///
  /// In es, this message translates to:
  /// **'Motivo de cancelación: {p1}'**
  String reservationMotivoDeCancelacion(Object p1);

  /// No description provided for @reservationNoAsistio.
  ///
  /// In es, this message translates to:
  /// **'No asistió'**
  String get reservationNoAsistio;

  /// No description provided for @reservationCancelarLaReservacion.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar la reservación?'**
  String get reservationCancelarLaReservacion;

  /// No description provided for @reservationMesaPersonas.
  ///
  /// In es, this message translates to:
  /// **'Mesa {p1} · {p2, plural, =1{1 persona} other{{p2} personas}}'**
  String reservationMesaPersonas(Object p1, int p2);

  /// No description provided for @reservationNumeroDePersonas.
  ///
  /// In es, this message translates to:
  /// **'Número de personas'**
  String get reservationNumeroDePersonas;

  /// No description provided for @rolePermisosDe.
  ///
  /// In es, this message translates to:
  /// **'Permisos de {p1}'**
  String rolePermisosDe(Object p1);

  /// No description provided for @roleModulo.
  ///
  /// In es, this message translates to:
  /// **'Módulo'**
  String get roleModulo;

  /// No description provided for @rolePermitido.
  ///
  /// In es, this message translates to:
  /// **'Permitido: {p1}'**
  String rolePermitido(Object p1);

  /// No description provided for @roleSinPermiso.
  ///
  /// In es, this message translates to:
  /// **'Sin permiso: {p1}'**
  String roleSinPermiso(Object p1);

  /// No description provided for @staffNuevaRestriccion.
  ///
  /// In es, this message translates to:
  /// **'Nueva restricción'**
  String get staffNuevaRestriccion;

  /// No description provided for @staffRestriccion.
  ///
  /// In es, this message translates to:
  /// **'Restricción · {p1}'**
  String staffRestriccion(Object p1);

  /// No description provided for @staffJustificacionParaLevantarla.
  ///
  /// In es, this message translates to:
  /// **'Justificación para levantarla'**
  String get staffJustificacionParaLevantarla;

  /// No description provided for @staffRestriccionDeRecontratacion.
  ///
  /// In es, this message translates to:
  /// **'Restricción de recontratación'**
  String get staffRestriccionDeRecontratacion;

  /// No description provided for @staffDniOCarneDe.
  ///
  /// In es, this message translates to:
  /// **'DNI o carné de extranjería'**
  String get staffDniOCarneDe;

  /// No description provided for @staffJustificacionConfidencial.
  ///
  /// In es, this message translates to:
  /// **'Justificación (confidencial)'**
  String get staffJustificacionConfidencial;

  /// No description provided for @staffFechaDeRevision.
  ///
  /// In es, this message translates to:
  /// **'Fecha de revisión'**
  String get staffFechaDeRevision;

  /// No description provided for @staffReintentarEnvio.
  ///
  /// In es, this message translates to:
  /// **'Reintentar envío'**
  String get staffReintentarEnvio;

  /// No description provided for @staffSolicitandoElEnlaceA.
  ///
  /// In es, this message translates to:
  /// **'Solicitando el enlace a Firebase…'**
  String get staffSolicitandoElEnlaceA;

  /// No description provided for @staffElCorreoEsEl.
  ///
  /// In es, this message translates to:
  /// **'El correo es el acceso a la aplicación.'**
  String get staffElCorreoEsEl;

  /// No description provided for @staffSoloLoVeraEl.
  ///
  /// In es, this message translates to:
  /// **'Solo lo verá el Superadmin.'**
  String get staffSoloLoVeraEl;

  /// No description provided for @staffConfirmoQueDeseoRealizar.
  ///
  /// In es, this message translates to:
  /// **'Confirmo que deseo realizar esta acción.'**
  String get staffConfirmoQueDeseoRealizar;

  /// No description provided for @tableIniciaSesionParaConsultar.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para consultar mesas.'**
  String get tableIniciaSesionParaConsultar;

  /// No description provided for @tableAunNoHayMesas.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay mesas registradas.'**
  String get tableAunNoHayMesas;

  /// No description provided for @tableNumeroUnicoDeMesa.
  ///
  /// In es, this message translates to:
  /// **'Número único de mesa'**
  String get tableNumeroUnicoDeMesa;

  /// No description provided for @userRegistrandoTrabajadorYSolicitando.
  ///
  /// In es, this message translates to:
  /// **'Registrando trabajador y solicitando los correos a Firebase…'**
  String get userRegistrandoTrabajadorYSolicitando;

  /// No description provided for @userPaginaDeTrabajadores.
  ///
  /// In es, this message translates to:
  /// **'Página {p1} de {p2} · {p3, plural, =1{1 trabajador} other{{p3} trabajadores}}'**
  String userPaginaDeTrabajadores(Object p1, Object p2, int p3);

  /// No description provided for @utensilSinDisponibles.
  ///
  /// In es, this message translates to:
  /// **'Sin disponibles'**
  String get utensilSinDisponibles;

  /// No description provided for @utensilStockMinimo.
  ///
  /// In es, this message translates to:
  /// **'Stock mínimo'**
  String get utensilStockMinimo;

  /// No description provided for @msgUtensilSoloLaAdministracionGestiona.
  ///
  /// In es, this message translates to:
  /// **'Solo la administración gestiona el catálogo.'**
  String get msgUtensilSoloLaAdministracionGestiona;

  /// No description provided for @msgUtensilSoloLaAdministracionRegistra.
  ///
  /// In es, this message translates to:
  /// **'Solo la administración registra altas y ajustes.'**
  String get msgUtensilSoloLaAdministracionRegistra;

  /// No description provided for @msgUtensilEligeAlMesero.
  ///
  /// In es, this message translates to:
  /// **'Elige al mesero.'**
  String get msgUtensilEligeAlMesero;

  /// No description provided for @msgUtensilEsteMovimientoNoSe.
  ///
  /// In es, this message translates to:
  /// **'Este movimiento no se asigna a un mesero.'**
  String get msgUtensilEsteMovimientoNoSe;

  /// No description provided for @msgUtensilMotivoDe120Caracteres.
  ///
  /// In es, this message translates to:
  /// **'Motivo de 120 caracteres como máximo.'**
  String get msgUtensilMotivoDe120Caracteres;

  /// No description provided for @msgUtensilSoloHayDisponibles.
  ///
  /// In es, this message translates to:
  /// **'Solo hay {p1} disponibles.'**
  String msgUtensilSoloHayDisponibles(Object p1);

  /// No description provided for @msgUtensilElUtensilioYaNo.
  ///
  /// In es, this message translates to:
  /// **'El utensilio ya no existe.'**
  String get msgUtensilElUtensilioYaNo;

  /// No description provided for @msgUtensilElUtensilioEstaDesactivado.
  ///
  /// In es, this message translates to:
  /// **'El utensilio está desactivado.'**
  String get msgUtensilElUtensilioEstaDesactivado;

  /// No description provided for @msgUtensilNoHaySuficientesDisponibles.
  ///
  /// In es, this message translates to:
  /// **'No hay suficientes disponibles ({p1}).'**
  String msgUtensilNoHaySuficientesDisponibles(Object p1);

  /// No description provided for @msgUtensilEsaPersonaSoloTiene.
  ///
  /// In es, this message translates to:
  /// **'Esa persona solo tiene {p1} en uso de este utensilio.'**
  String msgUtensilEsaPersonaSoloTiene(Object p1);

  /// No description provided for @msgTableEligeAlMenosDos.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos dos mesas para unir.'**
  String get msgTableEligeAlMenosDos;

  /// No description provided for @msgTableSePuedenUnirHasta.
  ///
  /// In es, this message translates to:
  /// **'Se pueden unir hasta 4 mesas en un grupo.'**
  String get msgTableSePuedenUnirHasta;

  /// No description provided for @msgTableLaMesaPrincipalNo.
  ///
  /// In es, this message translates to:
  /// **'La mesa principal no puede unirse a sí misma.'**
  String get msgTableLaMesaPrincipalNo;

  /// No description provided for @msgTableYaExisteUnaMesa.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una mesa con ese número.'**
  String get msgTableYaExisteUnaMesa;

  /// No description provided for @msgTableLaMesaYaNo.
  ///
  /// In es, this message translates to:
  /// **'La mesa ya no existe.'**
  String get msgTableLaMesaYaNo;

  /// No description provided for @msgTableNoPuedesDesactivarUna2.
  ///
  /// In es, this message translates to:
  /// **'No puedes desactivar una mesa con pedido activo.'**
  String get msgTableNoPuedesDesactivarUna2;

  /// No description provided for @msgTableNoPuedesDesactivarUna.
  ///
  /// In es, this message translates to:
  /// **'No puedes desactivar una mesa unida: sepárala primero.'**
  String get msgTableNoPuedesDesactivarUna;

  /// No description provided for @msgTableEstaMesaNoTiene.
  ///
  /// In es, this message translates to:
  /// **'Esta mesa no tiene un grupo.'**
  String get msgTableEstaMesaNoTiene;

  /// No description provided for @msgTableElGrupoTieneUn.
  ///
  /// In es, this message translates to:
  /// **'El grupo tiene un pedido activo: cóbralo o cancélalo antes de separar las mesas.'**
  String get msgTableElGrupoTieneUn;

  /// No description provided for @msgStaffNoSePudoAbrir.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir WhatsApp. Verifica que esté instalado.'**
  String get msgStaffNoSePudoAbrir;

  /// No description provided for @msgStaffLosNombres.
  ///
  /// In es, this message translates to:
  /// **'Los nombres'**
  String get msgStaffLosNombres;

  /// No description provided for @msgStaffLosApellidos.
  ///
  /// In es, this message translates to:
  /// **'Los apellidos'**
  String get msgStaffLosApellidos;

  /// No description provided for @msgStaffYaExisteUnTrabajador2.
  ///
  /// In es, this message translates to:
  /// **'Ya existe un trabajador (activo o dado de baja) con ese documento.'**
  String get msgStaffYaExisteUnTrabajador2;

  /// No description provided for @msgStaffYaExisteUnTrabajador.
  ///
  /// In es, this message translates to:
  /// **'Ya existe un trabajador (activo o dado de baja) con ese correo.'**
  String get msgStaffYaExisteUnTrabajador;

  /// No description provided for @msgStaffNoPuedesAsignarEse.
  ///
  /// In es, this message translates to:
  /// **'No puedes asignar ese rol.'**
  String get msgStaffNoPuedesAsignarEse;

  /// No description provided for @msgStaffEseDocumentoYaEsta.
  ///
  /// In es, this message translates to:
  /// **'Ese documento ya está asignado a otro trabajador (activo o dado de baja).'**
  String get msgStaffEseDocumentoYaEsta;

  /// No description provided for @msgStaffElTrabajadorYaEsta.
  ///
  /// In es, this message translates to:
  /// **'El trabajador ya está en ese estado.'**
  String get msgStaffElTrabajadorYaEsta;

  /// No description provided for @msgStaffSeleccionaElMotivoDe.
  ///
  /// In es, this message translates to:
  /// **'Selecciona el motivo de la baja o suspensión.'**
  String get msgStaffSeleccionaElMotivoDe;

  /// No description provided for @msgStaffUnaRenunciaEsUna.
  ///
  /// In es, this message translates to:
  /// **'Una renuncia es una baja, no una suspensión.'**
  String get msgStaffUnaRenunciaEsUna;

  /// No description provided for @msgStaffSoloElSuperadminPuede.
  ///
  /// In es, this message translates to:
  /// **'Solo el Superadmin puede autorizar.'**
  String get msgStaffSoloElSuperadminPuede;

  /// No description provided for @msgStaffSoloSeAutorizaA.
  ///
  /// In es, this message translates to:
  /// **'Solo se autoriza a administradores.'**
  String get msgStaffSoloSeAutorizaA;

  /// No description provided for @msgStaffElDocumentoActualTiene.
  ///
  /// In es, this message translates to:
  /// **'El documento actual tiene una restricción de recontratación. Solo el Superadmin puede corregirlo para trasladarla sin perder su historial.'**
  String get msgStaffElDocumentoActualTiene;

  /// No description provided for @msgStaffElDocumentoNuevoYa.
  ///
  /// In es, this message translates to:
  /// **'El documento nuevo ya tiene su propia restricción de recontratación; no se puede trasladar otra encima.'**
  String get msgStaffElDocumentoNuevoYa;

  /// No description provided for @msgStaffLaFechaDeRevision.
  ///
  /// In es, this message translates to:
  /// **'La fecha de revisión debe ser futura.'**
  String get msgStaffLaFechaDeRevision;

  /// No description provided for @msgStaffSoloElSuperadminGestiona.
  ///
  /// In es, this message translates to:
  /// **'Solo el Superadmin gestiona restricciones de recontratación.'**
  String get msgStaffSoloElSuperadminGestiona;

  /// No description provided for @msgReservationEligeUnaMesaActiva.
  ///
  /// In es, this message translates to:
  /// **'Elige una mesa activa.'**
  String get msgReservationEligeUnaMesaActiva;

  /// No description provided for @msgReservationLaMesaEsPara.
  ///
  /// In es, this message translates to:
  /// **'La mesa {p1} es para {p2, plural, =1{1 persona} other{{p2} personas}} como máximo.'**
  String msgReservationLaMesaEsPara(Object p1, int p2);

  /// No description provided for @msgReservationLaReservacionDebeSer.
  ///
  /// In es, this message translates to:
  /// **'La reservación debe ser en una fecha y hora futuras.'**
  String get msgReservationLaReservacionDebeSer;

  /// No description provided for @msgReservationLaMesaYaEsta.
  ///
  /// In es, this message translates to:
  /// **'La mesa {p1} ya está reservada a las {p2} (cada reserva ocupa {p3} horas).'**
  String msgReservationLaMesaYaEsta(Object p1, Object p2, Object p3);

  /// No description provided for @msgReservationSoloSeConfirmanReservaciones.
  ///
  /// In es, this message translates to:
  /// **'Solo se confirman reservaciones pendientes.'**
  String get msgReservationSoloSeConfirmanReservaciones;

  /// No description provided for @msgReservationEstaReservacionYaNo.
  ///
  /// In es, this message translates to:
  /// **'Esta reservación ya no admite cambios.'**
  String get msgReservationEstaReservacionYaNo;

  /// No description provided for @msgReservationSoloSeMarcaNo.
  ///
  /// In es, this message translates to:
  /// **'Solo se marca «No asistió» pasada la hora.'**
  String get msgReservationSoloSeMarcaNo;

  /// No description provided for @msgReservationConfirmaLaReservacionAntes.
  ///
  /// In es, this message translates to:
  /// **'Confirma la reservación antes de sentar a los clientes.'**
  String get msgReservationConfirmaLaReservacionAntes;

  /// No description provided for @msgReservationLaReservacionYaNo.
  ///
  /// In es, this message translates to:
  /// **'La reservación ya no está confirmada; no se abrió ningún pedido.'**
  String get msgReservationLaReservacionYaNo;

  /// No description provided for @msgReservationLaMesaEstaOcupada.
  ///
  /// In es, this message translates to:
  /// **'La mesa {p1} está ocupada. La reservación sigue confirmada.'**
  String msgReservationLaMesaEstaOcupada(Object p1);

  /// No description provided for @msgOrderEseCambioDeEstado.
  ///
  /// In es, this message translates to:
  /// **'Ese cambio de estado de cocina no es válido.'**
  String get msgOrderEseCambioDeEstado;

  /// No description provided for @msgOrderSoloSeFuerzaEl.
  ///
  /// In es, this message translates to:
  /// **'Solo se fuerza el paso a «Listo».'**
  String get msgOrderSoloSeFuerzaEl;

  /// No description provided for @msgOrderElMotivoDebeTener.
  ///
  /// In es, this message translates to:
  /// **'El motivo debe tener de 10 a 200 caracteres.'**
  String get msgOrderElMotivoDebeTener;

  /// No description provided for @msgOrderNoSeEncontroEl.
  ///
  /// In es, this message translates to:
  /// **'No se encontró el perfil responsable.'**
  String get msgOrderNoSeEncontroEl;

  /// No description provided for @msgOrderUnPedidoDeMesa.
  ///
  /// In es, this message translates to:
  /// **'Un pedido de mesa se abre desde la mesa.'**
  String get msgOrderUnPedidoDeMesa;

  /// No description provided for @msgOrderNoPuedesColaborarEn.
  ///
  /// In es, this message translates to:
  /// **'No puedes colaborar en este pedido: ya fue registrado, ya no está activo o ya colaboras en él.'**
  String get msgOrderNoPuedesColaborarEn;

  /// No description provided for @msgOrderElPedidoYaNo.
  ///
  /// In es, this message translates to:
  /// **'El pedido ya no es editable.'**
  String get msgOrderElPedidoYaNo;

  /// No description provided for @msgOrderMaximo50PlatosDiferentes.
  ///
  /// In es, this message translates to:
  /// **'Máximo 50 platos diferentes por pedido.'**
  String get msgOrderMaximo50PlatosDiferentes;

  /// No description provided for @msgOrderElPlatoYaEsta.
  ///
  /// In es, this message translates to:
  /// **'El plato ya está agregado. Edita su cantidad.'**
  String get msgOrderElPlatoYaEsta;

  /// No description provided for @msgOrderElPlatoYaNo.
  ///
  /// In es, this message translates to:
  /// **'El plato ya no está disponible.'**
  String get msgOrderElPlatoYaNo;

  /// No description provided for @msgOrderLaCategoriaYaNo.
  ///
  /// In es, this message translates to:
  /// **'La categoría ya no está activa.'**
  String get msgOrderLaCategoriaYaNo;

  /// No description provided for @msgOrderElProductoYaFue.
  ///
  /// In es, this message translates to:
  /// **'El producto ya fue retirado.'**
  String get msgOrderElProductoYaFue;

  /// No description provided for @msgOrderLaMesaNoEsta.
  ///
  /// In es, this message translates to:
  /// **'La mesa no está activa.'**
  String get msgOrderLaMesaNoEsta;

  /// No description provided for @msgOrderOtroPedidoYaOcupa.
  ///
  /// In es, this message translates to:
  /// **'Otro pedido ya ocupa esta mesa.'**
  String get msgOrderOtroPedidoYaOcupa;

  /// No description provided for @msgOrderTransicionDeEstadoNo.
  ///
  /// In es, this message translates to:
  /// **'Transición de estado no válida.'**
  String get msgOrderTransicionDeEstadoNo;

  /// No description provided for @msgOrderElPedidoNoEsta.
  ///
  /// In es, this message translates to:
  /// **'El pedido no está en la cocina.'**
  String get msgOrderElPedidoNoEsta;

  /// No description provided for @msgOrderOtroUsuarioYaLo.
  ///
  /// In es, this message translates to:
  /// **'Otro usuario ya lo movió: ahora está «{p1}». Se actualizará.'**
  String msgOrderOtroUsuarioYaLo(Object p1);

  /// No description provided for @msgOrderEstePedidoYaDesconto.
  ///
  /// In es, this message translates to:
  /// **'Este pedido ya descontó su inventario.'**
  String get msgOrderEstePedidoYaDesconto;

  /// No description provided for @msgOrderAgregaAlMenosUn.
  ///
  /// In es, this message translates to:
  /// **'Agrega al menos un plato antes de registrar.'**
  String get msgOrderAgregaAlMenosUn;

  /// No description provided for @msgMenuNoSePudoReducir.
  ///
  /// In es, this message translates to:
  /// **'No se pudo reducir la foto lo suficiente. Elige otra más simple.'**
  String get msgMenuNoSePudoReducir;

  /// No description provided for @msgMenuNoSePudoLeer.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer la imagen. Usa una foto JPG, PNG o WebP.'**
  String get msgMenuNoSePudoLeer;

  /// No description provided for @msgMenuNoSePudoCargar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la carta: Firestore denegó la lectura de “{p1}”. Contacta al administrador para revisar las reglas publicadas.'**
  String msgMenuNoSePudoCargar(Object p1);

  /// No description provided for @msgMenuFirestoreDenegoGuardarEn.
  ///
  /// In es, this message translates to:
  /// **'Firestore denegó guardar en “{p1}”. Se requiere un perfil admin o superadmin activo, datos válidos y las reglas de la carta publicadas.'**
  String msgMenuFirestoreDenegoGuardarEn(Object p1);

  /// No description provided for @msgMenuFirestoreDenegoSeRequiere.
  ///
  /// In es, this message translates to:
  /// **'Firestore denegó {p1}. Se requiere un perfil admin o superadmin activo, una foto de hasta 100 KB y las reglas publicadas.'**
  String msgMenuFirestoreDenegoSeRequiere(Object p1);

  /// No description provided for @msgInventoryElCodigoDeBarras.
  ///
  /// In es, this message translates to:
  /// **'El código de barras no es válido.'**
  String get msgInventoryElCodigoDeBarras;

  /// No description provided for @msgInventoryNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre: {p1}'**
  String msgInventoryNombre(Object p1);

  /// No description provided for @msgInventoryElStockMinimoNo.
  ///
  /// In es, this message translates to:
  /// **'El stock mínimo no es válido.'**
  String get msgInventoryElStockMinimoNo;

  /// No description provided for @msgInventoryElCostoNoEs.
  ///
  /// In es, this message translates to:
  /// **'El costo no es válido.'**
  String get msgInventoryElCostoNoEs;

  /// No description provided for @msgInventoryLasComprasSeRegistran.
  ///
  /// In es, this message translates to:
  /// **'Las compras se registran recibiendo una compra.'**
  String get msgInventoryLasComprasSeRegistran;

  /// No description provided for @msgInventoryLaCantidadNoEs.
  ///
  /// In es, this message translates to:
  /// **'La cantidad no es válida.'**
  String get msgInventoryLaCantidadNoEs;

  /// No description provided for @msgInventoryElInsumoEstaDesactivado.
  ///
  /// In es, this message translates to:
  /// **'El insumo está desactivado.'**
  String get msgInventoryElInsumoEstaDesactivado;

  /// No description provided for @msgInventoryNoHayStockSuficiente2.
  ///
  /// In es, this message translates to:
  /// **'No hay stock suficiente ({p1}).'**
  String msgInventoryNoHayStockSuficiente2(Object p1);

  /// No description provided for @msgInventoryElStockResultanteEs.
  ///
  /// In es, this message translates to:
  /// **'El stock resultante es demasiado alto.'**
  String get msgInventoryElStockResultanteEs;

  /// No description provided for @msgInventoryTelefono20OContacto.
  ///
  /// In es, this message translates to:
  /// **'Teléfono (20) o contacto (80) demasiado largo.'**
  String get msgInventoryTelefono20OContacto;

  /// No description provided for @msgInventoryEligeUnProveedorActivo.
  ///
  /// In es, this message translates to:
  /// **'Elige un proveedor activo.'**
  String get msgInventoryEligeUnProveedorActivo;

  /// No description provided for @msgInventoryAgregaAlMenosUn.
  ///
  /// In es, this message translates to:
  /// **'Agrega al menos un insumo.'**
  String get msgInventoryAgregaAlMenosUn;

  /// No description provided for @msgInventoryUnaCompraAdmiteHasta.
  ///
  /// In es, this message translates to:
  /// **'Una compra admite hasta {p1} insumos.'**
  String msgInventoryUnaCompraAdmiteHasta(Object p1);

  /// No description provided for @msgInventoryUnInsumoSoloPuede2.
  ///
  /// In es, this message translates to:
  /// **'Un insumo solo puede aparecer una vez en la compra.'**
  String get msgInventoryUnInsumoSoloPuede2;

  /// No description provided for @msgInventoryCantidadNoValidaEn.
  ///
  /// In es, this message translates to:
  /// **'Cantidad no válida en «{p1}».'**
  String msgInventoryCantidadNoValidaEn(Object p1);

  /// No description provided for @msgInventoryCostoNoValidoEn.
  ///
  /// In es, this message translates to:
  /// **'Costo no válido en «{p1}».'**
  String msgInventoryCostoNoValidoEn(Object p1);

  /// No description provided for @msgInventoryLaCompraDebeRecibirla.
  ///
  /// In es, this message translates to:
  /// **'La compra debe recibirla otra persona de la administración.'**
  String get msgInventoryLaCompraDebeRecibirla;

  /// No description provided for @msgInventoryUnaRecetaAdmiteHasta.
  ///
  /// In es, this message translates to:
  /// **'Una receta admite hasta {p1} insumos.'**
  String msgInventoryUnaRecetaAdmiteHasta(Object p1);

  /// No description provided for @msgInventoryUnInsumoSoloPuede.
  ///
  /// In es, this message translates to:
  /// **'Un insumo solo puede aparecer una vez en la receta.'**
  String get msgInventoryUnInsumoSoloPuede;

  /// No description provided for @msgInventoryTodasLasCantidadesDeben.
  ///
  /// In es, this message translates to:
  /// **'Todas las cantidades deben ser mayores que cero.'**
  String get msgInventoryTodasLasCantidadesDeben;

  /// No description provided for @msgInventoryLaCantidadDeEs.
  ///
  /// In es, this message translates to:
  /// **'La cantidad de «{p1}» es demasiado alta.'**
  String msgInventoryLaCantidadDeEs(Object p1);

  /// No description provided for @msgInventoryElPedidoUsaMas.
  ///
  /// In es, this message translates to:
  /// **'El pedido usa más de {p1} insumos distintos y no se puede descontar de una vez. Avisa a la administración.'**
  String msgInventoryElPedidoUsaMas(Object p1);

  /// No description provided for @msgInventoryEseCodigoDeBarras.
  ///
  /// In es, this message translates to:
  /// **'Ese código de barras ya está registrado en otro insumo.'**
  String get msgInventoryEseCodigoDeBarras;

  /// No description provided for @msgInventoryElInsumoYaNo2.
  ///
  /// In es, this message translates to:
  /// **'El insumo ya no existe.'**
  String get msgInventoryElInsumoYaNo2;

  /// No description provided for @msgInventoryNoHayStockSuficiente.
  ///
  /// In es, this message translates to:
  /// **'No hay stock suficiente para esa salida.'**
  String get msgInventoryNoHayStockSuficiente;

  /// No description provided for @msgInventoryElProveedorYaNo.
  ///
  /// In es, this message translates to:
  /// **'El proveedor ya no existe.'**
  String get msgInventoryElProveedorYaNo;

  /// No description provided for @msgInventoryLaCompraTieneLineas.
  ///
  /// In es, this message translates to:
  /// **'La compra tiene líneas ilegibles y no se puede recibir.'**
  String get msgInventoryLaCompraTieneLineas;

  /// No description provided for @msgInventoryElInsumoYaNo.
  ///
  /// In es, this message translates to:
  /// **'El insumo «{p1}» ya no existe.'**
  String msgInventoryElInsumoYaNo(Object p1);

  /// No description provided for @msgInventoryEstaCompraYaNo.
  ///
  /// In es, this message translates to:
  /// **'Esta compra ya no está pendiente.'**
  String get msgInventoryEstaCompraYaNo;

  /// No description provided for @msgInventoryTuSesionYaNo.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión ya no está activa.'**
  String get msgInventoryTuSesionYaNo;

  /// No description provided for @msgCashierElFondoInicialNo.
  ///
  /// In es, this message translates to:
  /// **'El fondo inicial no es válido.'**
  String get msgCashierElFondoInicialNo;

  /// No description provided for @msgCashierElMontoNoEs.
  ///
  /// In es, this message translates to:
  /// **'El monto no es válido.'**
  String get msgCashierElMontoNoEs;

  /// No description provided for @msgCashierSoloSeCobranPedidos.
  ///
  /// In es, this message translates to:
  /// **'Solo se cobran pedidos registrados y ya entregados en la mesa.'**
  String get msgCashierSoloSeCobranPedidos;

  /// No description provided for @msgCashierElPedidoNoTiene.
  ///
  /// In es, this message translates to:
  /// **'El pedido no tiene total.'**
  String get msgCashierElPedidoNoTiene;

  /// No description provided for @msgCashierElEfectivoRecibidoNo.
  ///
  /// In es, this message translates to:
  /// **'El efectivo recibido no alcanza para el total.'**
  String get msgCashierElEfectivoRecibidoNo;

  /// No description provided for @msgCashierElEfectivoContadoNo.
  ///
  /// In es, this message translates to:
  /// **'El efectivo contado no es válido.'**
  String get msgCashierElEfectivoContadoNo;

  /// No description provided for @msgCashierHayDiferenciaEntreLo.
  ///
  /// In es, this message translates to:
  /// **'Hay diferencia entre lo contado y lo esperado: explica el motivo.'**
  String get msgCashierHayDiferenciaEntreLo;

  /// No description provided for @msgCashierNoSeEncontroTu.
  ///
  /// In es, this message translates to:
  /// **'No se encontró tu perfil.'**
  String get msgCashierNoSeEncontroTu;

  /// No description provided for @msgCashierYaHayUnaCaja.
  ///
  /// In es, this message translates to:
  /// **'Ya hay una caja abierta.'**
  String get msgCashierYaHayUnaCaja;

  /// No description provided for @msgCashierLaCajaYaNo.
  ///
  /// In es, this message translates to:
  /// **'La caja ya no está abierta.'**
  String get msgCashierLaCajaYaNo;

  /// No description provided for @msgCashierAbreLaCajaAntes.
  ///
  /// In es, this message translates to:
  /// **'Abre la caja antes de cobrar.'**
  String get msgCashierAbreLaCajaAntes;

  /// No description provided for @msgCashierEstePedidoYaFue.
  ///
  /// In es, this message translates to:
  /// **'Este pedido ya fue cobrado.'**
  String get msgCashierEstePedidoYaFue;

  /// No description provided for @msgCashierElPedidoYaNo.
  ///
  /// In es, this message translates to:
  /// **'El pedido ya no está pendiente de cobro.'**
  String get msgCashierElPedidoYaNo;

  /// No description provided for @msgCashierElPedidoAunNo.
  ///
  /// In es, this message translates to:
  /// **'El pedido aún no fue entregado en la mesa.'**
  String get msgCashierElPedidoAunNo;

  /// No description provided for @msgCashierLaMesaNoEsta.
  ///
  /// In es, this message translates to:
  /// **'La mesa no está vinculada a este pedido.'**
  String get msgCashierLaMesaNoEsta;

  /// No description provided for @msgCashierEstaCajaYaFue.
  ///
  /// In es, this message translates to:
  /// **'Esta caja ya fue cerrada.'**
  String get msgCashierEstaCajaYaFue;

  /// No description provided for @msgAttendanceNoEstasAutorizadoA2.
  ///
  /// In es, this message translates to:
  /// **'No estás autorizado a regularizar marcaciones.'**
  String get msgAttendanceNoEstasAutorizadoA2;

  /// No description provided for @msgAttendanceNoPuedesRegularizarTu.
  ///
  /// In es, this message translates to:
  /// **'No puedes regularizar tu propia asistencia.'**
  String get msgAttendanceNoPuedesRegularizarTu;

  /// No description provided for @msgAttendanceNoTienesPermisoSobre.
  ///
  /// In es, this message translates to:
  /// **'No tienes permiso sobre este trabajador.'**
  String get msgAttendanceNoTienesPermisoSobre;

  /// No description provided for @msgAttendanceDescribeElMotivoMinimo.
  ///
  /// In es, this message translates to:
  /// **'Describe el motivo (mínimo 10 caracteres).'**
  String get msgAttendanceDescribeElMotivoMinimo;

  /// No description provided for @msgAttendanceLaEntradaNoPuede.
  ///
  /// In es, this message translates to:
  /// **'La entrada no puede ser futura.'**
  String get msgAttendanceLaEntradaNoPuede;

  /// No description provided for @msgAttendanceLaSalidaDebeSer.
  ///
  /// In es, this message translates to:
  /// **'La salida debe ser posterior a la entrada.'**
  String get msgAttendanceLaSalidaDebeSer;

  /// No description provided for @msgAttendanceLaSalidaNoPuede.
  ///
  /// In es, this message translates to:
  /// **'La salida no puede ser futura.'**
  String get msgAttendanceLaSalidaNoPuede;

  /// No description provided for @msgAttendanceTuCuentaNoEsta.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta no está activa.'**
  String get msgAttendanceTuCuentaNoEsta;

  /// No description provided for @msgAttendanceFechaInvalida.
  ///
  /// In es, this message translates to:
  /// **'Fecha inválida.'**
  String get msgAttendanceFechaInvalida;

  /// No description provided for @msgAttendanceNoTienesPermisoPara.
  ///
  /// In es, this message translates to:
  /// **'No tienes permiso para configurar horarios.'**
  String get msgAttendanceNoTienesPermisoPara;

  /// No description provided for @msgAttendanceNoEstasAutorizadoA.
  ///
  /// In es, this message translates to:
  /// **'No estás autorizado a resolver correcciones.'**
  String get msgAttendanceNoEstasAutorizadoA;

  /// No description provided for @msgAttendanceEscribeUnaRespuestaPara.
  ///
  /// In es, this message translates to:
  /// **'Escribe una respuesta para el trabajador.'**
  String get msgAttendanceEscribeUnaRespuestaPara;

  /// No description provided for @msgCommonEsObligatorio.
  ///
  /// In es, this message translates to:
  /// **'{p1} es obligatorio.'**
  String msgCommonEsObligatorio(Object p1);

  /// No description provided for @msgCommonElCorreo.
  ///
  /// In es, this message translates to:
  /// **'El correo'**
  String get msgCommonElCorreo;

  /// No description provided for @msgCommonIngresaUnCorreoValido.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo válido.'**
  String get msgCommonIngresaUnCorreoValido;

  /// No description provided for @msgCommonLaContrasena.
  ///
  /// In es, this message translates to:
  /// **'La contraseña'**
  String get msgCommonLaContrasena;

  /// No description provided for @msgCommonMinimo6Caracteres.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 6 caracteres.'**
  String get msgCommonMinimo6Caracteres;

  /// No description provided for @msgCommonElDni.
  ///
  /// In es, this message translates to:
  /// **'El DNI'**
  String get msgCommonElDni;

  /// No description provided for @msgCommonElDniDebeTener.
  ///
  /// In es, this message translates to:
  /// **'El DNI debe tener 8 dígitos.'**
  String get msgCommonElDniDebeTener;

  /// No description provided for @msgCommonElCarneDeExtranjeria.
  ///
  /// In es, this message translates to:
  /// **'El carné de extranjería'**
  String get msgCommonElCarneDeExtranjeria;

  /// No description provided for @msgCommonElCarneDebeTener.
  ///
  /// In es, this message translates to:
  /// **'El carné debe tener entre 9 y 12 letras o números.'**
  String get msgCommonElCarneDebeTener;

  /// No description provided for @msgCommonElCelular.
  ///
  /// In es, this message translates to:
  /// **'El celular'**
  String get msgCommonElCelular;

  /// No description provided for @msgCommonElCelularDebeTener.
  ///
  /// In es, this message translates to:
  /// **'El celular debe tener 9 dígitos y empezar con 9.'**
  String get msgCommonElCelularDebeTener;

  /// No description provided for @msgCommonNoEsValido.
  ///
  /// In es, this message translates to:
  /// **'{p1} no es válido.'**
  String msgCommonNoEsValido(Object p1);

  /// No description provided for @msgCommonElMotivo.
  ///
  /// In es, this message translates to:
  /// **'El motivo'**
  String get msgCommonElMotivo;

  /// No description provided for @msgCommonDescribeElMotivoMinimo.
  ///
  /// In es, this message translates to:
  /// **'Describe el motivo (mínimo {p1} caracteres).'**
  String msgCommonDescribeElMotivoMinimo(Object p1);

  /// No description provided for @msgCommonNoSeRecibioRespuesta2.
  ///
  /// In es, this message translates to:
  /// **'No se recibió respuesta a tiempo. Revisa tu conexión e inténtalo de nuevo.'**
  String get msgCommonNoSeRecibioRespuesta2;

  /// No description provided for @msgCommonNoSeRecibioRespuesta.
  ///
  /// In es, this message translates to:
  /// **'No se recibió respuesta a tiempo ({p1} s). No se pudo confirmar la operación: revisa tu conexión e inténtalo de nuevo.'**
  String msgCommonNoSeRecibioRespuesta(Object p1);

  /// No description provided for @errUnexpected.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado. Intenta nuevamente.'**
  String get errUnexpected;

  /// No description provided for @errInvalidEmail.
  ///
  /// In es, this message translates to:
  /// **'El correo electrónico no es válido.'**
  String get errInvalidEmail;

  /// No description provided for @errUserDisabled.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta ha sido deshabilitada.'**
  String get errUserDisabled;

  /// No description provided for @errWrongCredentials.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos.'**
  String get errWrongCredentials;

  /// No description provided for @errTooManyRequests.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Espera unos minutos.'**
  String get errTooManyRequests;

  /// No description provided for @errNetwork.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Revisa tu red e intenta de nuevo.'**
  String get errNetwork;

  /// No description provided for @errEmailInUse.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una cuenta de acceso con ese correo. Si no tiene ficha, pide al Superadmin eliminarla en Authentication.'**
  String get errEmailInUse;

  /// No description provided for @errPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'No tienes permisos para realizar esta acción.'**
  String get errPermissionDenied;

  /// No description provided for @errUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Servicio no disponible. Intenta más tarde.'**
  String get errUnavailable;

  /// No description provided for @errQuotaExceeded.
  ///
  /// In es, this message translates to:
  /// **'Firebase alcanzó su límite de correos por hoy. Intenta más tarde.'**
  String get errQuotaExceeded;

  /// No description provided for @errInternal.
  ///
  /// In es, this message translates to:
  /// **'Firebase no pudo procesar la solicitud. Intenta de nuevo.'**
  String get errInternal;

  /// No description provided for @errUnauthorizedDomain.
  ///
  /// In es, this message translates to:
  /// **'El dominio del enlace no está autorizado en Firebase Authentication.'**
  String get errUnauthorizedDomain;

  /// No description provided for @errTimeout.
  ///
  /// In es, this message translates to:
  /// **'No se recibió respuesta a tiempo. Revisa tu conexión e inténtalo de nuevo.'**
  String get errTimeout;

  /// No description provided for @fieldThisField.
  ///
  /// In es, this message translates to:
  /// **'Este campo'**
  String get fieldThisField;

  /// No description provided for @fieldName.
  ///
  /// In es, this message translates to:
  /// **'El nombre'**
  String get fieldName;

  /// No description provided for @utensilT0CostoNoRegistrado.
  ///
  /// In es, this message translates to:
  /// **'0 = costo no registrado. Solo lo ve la administración.'**
  String get utensilT0CostoNoRegistrado;

  /// No description provided for @utensilDisponiblesEnUso.
  ///
  /// In es, this message translates to:
  /// **'Disponibles: {p1} · En uso: {p2}'**
  String utensilDisponiblesEnUso(Object p1, Object p2);

  /// No description provided for @utensilDisponiblesEnUsoTotal.
  ///
  /// In es, this message translates to:
  /// **'Disponibles {p1} · En uso {p2} · Total {p3} · mínimo {p4}'**
  String utensilDisponiblesEnUsoTotal(
    Object p1,
    Object p2,
    Object p3,
    Object p4,
  );

  /// No description provided for @tableNoSePuedeDesactivar.
  ///
  /// In es, this message translates to:
  /// **'No se puede desactivar mientras tenga un pedido activo.'**
  String get tableNoSePuedeDesactivar;

  /// No description provided for @tableEligeDe2A.
  ///
  /// In es, this message translates to:
  /// **'Elige de 2 a {p1} mesas libres. Tendrán un solo pedido y una sola cuenta.'**
  String tableEligeDe2A(Object p1);

  /// No description provided for @tableVerdeLibreRojoOcupada.
  ///
  /// In es, this message translates to:
  /// **'Verde: libre · rojo: ocupada · gris: inactiva · azul: unidas en grupo'**
  String get tableVerdeLibreRojoOcupada;

  /// No description provided for @tableMesa.
  ///
  /// In es, this message translates to:
  /// **'Mesa {p1}'**
  String tableMesa(Object p1);

  /// No description provided for @tableEsePedidoYaFue.
  ///
  /// In es, this message translates to:
  /// **'Ese pedido ya fue registrado: no admite más productos.'**
  String get tableEsePedidoYaFue;

  /// No description provided for @tableReservada.
  ///
  /// In es, this message translates to:
  /// **'Reservada {p1} · {p2}'**
  String tableReservada(Object p1, Object p2);

  /// No description provided for @staffCorrigeElDocumentoSolo.
  ///
  /// In es, this message translates to:
  /// **'Corrige el documento solo si estaba mal registrado. El trabajador conserva su historial.'**
  String get staffCorrigeElDocumentoSolo;

  /// No description provided for @staffLaConsultaAutomaticaNo.
  ///
  /// In es, this message translates to:
  /// **'La consulta automática no está disponible. Completa los datos manualmente.'**
  String get staffLaConsultaAutomaticaNo;

  /// No description provided for @staffEstadoPendienteDeActivacion.
  ///
  /// In es, this message translates to:
  /// **'Estado: Pendiente de activación. Se activará cuando defina su contraseña y verifique su correo.'**
  String get staffEstadoPendienteDeActivacion;

  /// No description provided for @staffAvisoEsteDocumentoTiene.
  ///
  /// In es, this message translates to:
  /// **'Aviso: este documento tiene una restricción de recontratación vigente. Consulta al Superadmin.'**
  String get staffAvisoEsteDocumentoTiene;

  /// No description provided for @roleConsultaDeLaMatriz.
  ///
  /// In es, this message translates to:
  /// **'Consulta de la matriz vigente. Solo lectura: se define en el código y en las reglas de Firestore.'**
  String get roleConsultaDeLaMatriz;

  /// No description provided for @reservationFechaDeLaReservacion.
  ///
  /// In es, this message translates to:
  /// **'Fecha de la reservación (Lima)'**
  String get reservationFechaDeLaReservacion;

  /// No description provided for @reservationHoraDeLaReservacion.
  ///
  /// In es, this message translates to:
  /// **'Hora de la reservación (Lima)'**
  String get reservationHoraDeLaReservacion;

  /// No description provided for @reservationHoraDeLimaCada.
  ///
  /// In es, this message translates to:
  /// **'Hora de Lima. Cada reservación ocupa la mesa 2 horas.'**
  String get reservationHoraDeLimaCada;

  /// No description provided for @reservationMesa2.
  ///
  /// In es, this message translates to:
  /// **'Mesa {p1} · {p2}'**
  String reservationMesa2(Object p1, Object p2);

  /// No description provided for @reservationRegistradaPor.
  ///
  /// In es, this message translates to:
  /// **'Registrada por {p1}'**
  String reservationRegistradaPor(Object p1);

  /// No description provided for @reportLoMasVendidoCon.
  ///
  /// In es, this message translates to:
  /// **'Lo más vendido, con costo y margen estimados según las recetas. Lee los detalles de cada pedido (hasta {p1}).'**
  String reportLoMasVendidoCon(Object p1);

  /// No description provided for @reportSoloSeAnalizaronLos.
  ///
  /// In es, this message translates to:
  /// **'Solo se analizaron los {p1} pedidos más recientes del periodo.'**
  String reportSoloSeAnalizaronLos(Object p1);

  /// No description provided for @reportMinimo.
  ///
  /// In es, this message translates to:
  /// **'Mínimo {p1} {p2}'**
  String reportMinimo(Object p1, Object p2);

  /// No description provided for @reportGeneradoHoraDeLima.
  ///
  /// In es, this message translates to:
  /// **'Generado {p1} (hora de Lima). El valor y el costo de mermas usan el costo vigente de cada insumo.'**
  String reportGeneradoHoraDeLima(Object p1);

  /// No description provided for @orderEstePedidoYaFue.
  ///
  /// In es, this message translates to:
  /// **'Este pedido ya fue entregado al cliente y no se cobró. Si lo cancelas, se perderá el registro de la venta y el stock que Cocina ya descontó NO se repondrá automáticamente (ajústalo con una merma). Quedará guardado quién lo canceló y el motivo.'**
  String get orderEstePedidoYaFue;

  /// No description provided for @orderSubtotal.
  ///
  /// In es, this message translates to:
  /// **'Subtotal: {p1}'**
  String orderSubtotal(Object p1);

  /// No description provided for @orderTotal.
  ///
  /// In es, this message translates to:
  /// **'Total: {p1}'**
  String orderTotal(Object p1);

  /// No description provided for @orderNoHayPlatosDisponibles.
  ///
  /// In es, this message translates to:
  /// **'No hay platos disponibles en categorías activas.'**
  String get orderNoHayPlatosDisponibles;

  /// No description provided for @menuLaFotoSeReduce.
  ///
  /// In es, this message translates to:
  /// **'La foto se reduce automáticamente (máx. 100 KB). Si no hay foto se usa la URL, si la hay.'**
  String get menuLaFotoSeReduce;

  /// No description provided for @menuAlDesactivarLaCategoria.
  ///
  /// In es, this message translates to:
  /// **'Al desactivar la categoría se ocultan todos sus platos de la carta pública. Los platos conservan su categoría y reaparecen al reactivarla.'**
  String get menuAlDesactivarLaCategoria;

  /// No description provided for @menuProximamenteEncontrarasPlatosEn.
  ///
  /// In es, this message translates to:
  /// **'Próximamente encontrarás platos en esta categoría.'**
  String get menuProximamenteEncontrarasPlatosEn;

  /// No description provided for @menuNuestraCarta.
  ///
  /// In es, this message translates to:
  /// **'Nuestra carta'**
  String get menuNuestraCarta;

  /// No description provided for @menuDisfrutaElMejorSabor.
  ///
  /// In es, this message translates to:
  /// **'Disfruta el mejor sabor en La Granja Azul'**
  String get menuDisfrutaElMejorSabor;

  /// No description provided for @kitchenSiFuerzasElListo.
  ///
  /// In es, this message translates to:
  /// **'Si fuerzas el «Listo» se descuenta solo lo disponible (el stock nunca queda negativo) y la excepción queda registrada con tu nombre, el motivo y los faltantes.'**
  String get kitchenSiFuerzasElListo;

  /// No description provided for @kitchenNecesitaHayFaltan.
  ///
  /// In es, this message translates to:
  /// **'• {p1}: necesita {p2} {p3}, hay {p4} (faltan {p5})'**
  String kitchenNecesitaHayFaltan(
    Object p1,
    Object p2,
    Object p3,
    Object p4,
    Object p5,
  );

  /// No description provided for @kitchenListoEsperaAlMesero.
  ///
  /// In es, this message translates to:
  /// **'Listo: espera al mesero.'**
  String get kitchenListoEsperaAlMesero;

  /// No description provided for @inventoryMarcaLosInsumosY.
  ///
  /// In es, this message translates to:
  /// **'Marca los insumos y confirma; aún no se agregan a {p1}.'**
  String inventoryMarcaLosInsumosY(Object p1);

  /// No description provided for @inventoryNoHayInsumosQue.
  ///
  /// In es, this message translates to:
  /// **'No hay insumos que coincidan.'**
  String get inventoryNoHayInsumosQue;

  /// No description provided for @inventoryPaginaDeInsumos.
  ///
  /// In es, this message translates to:
  /// **'Página {p1} de {p2} · {p3, plural, =1{1 insumo} other{{p3} insumos}}'**
  String inventoryPaginaDeInsumos(Object p1, Object p2, int p3);

  /// No description provided for @inventoryLaRecetaAdmiteComo.
  ///
  /// In es, this message translates to:
  /// **'La receta admite como máximo {p1} insumos más.'**
  String inventoryLaRecetaAdmiteComo(Object p1);

  /// No description provided for @inventoryORegistraElInsumo.
  ///
  /// In es, this message translates to:
  /// **'O registra el insumo manualmente con el formulario de abajo.'**
  String get inventoryORegistraElInsumo;

  /// No description provided for @inventoryEsteCodigoYaEsta.
  ///
  /// In es, this message translates to:
  /// **'Este código ya está registrado: {p1} ({p2}).'**
  String inventoryEsteCodigoYaEsta(Object p1, Object p2);

  /// No description provided for @inventoryNoSePudieronCargar.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los proveedores o los insumos. Cierra la ventana e inténtalo de nuevo.'**
  String get inventoryNoSePudieronCargar;

  /// No description provided for @inventoryNoHayProveedoresActivos.
  ///
  /// In es, this message translates to:
  /// **'No hay proveedores activos. Regístralos primero en la pestaña Proveedores.'**
  String get inventoryNoHayProveedoresActivos;

  /// No description provided for @inventoryTotalDeLaCompra.
  ///
  /// In es, this message translates to:
  /// **'Total de la compra'**
  String get inventoryTotalDeLaCompra;

  /// No description provided for @inventoryMinimo.
  ///
  /// In es, this message translates to:
  /// **'{p1} · mínimo {p2} {p3}'**
  String inventoryMinimo(Object p1, Object p2, Object p3);

  /// No description provided for @inventoryNoSePudoUsar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo usar la cámara ({p1}). Escribe el código abajo.'**
  String inventoryNoSePudoUsar(Object p1);

  /// No description provided for @inventoryOEscribeElCodigo.
  ///
  /// In es, this message translates to:
  /// **'O escribe el código'**
  String get inventoryOEscribeElCodigo;

  /// No description provided for @inventoryEan13Ean8OUpc.
  ///
  /// In es, this message translates to:
  /// **'EAN-13, EAN-8 o UPC'**
  String get inventoryEan13Ean8OUpc;

  /// No description provided for @cashierOtrasVentasTarjetaYape.
  ///
  /// In es, this message translates to:
  /// **'Otras ventas (tarjeta, Yape, Plin): {p1} · {p2, plural, =1{1 venta} other{{p2} ventas}}'**
  String cashierOtrasVentasTarjetaYape(Object p1, int p2);

  /// No description provided for @cashierLasUltimas60Cajas.
  ///
  /// In es, this message translates to:
  /// **'Las últimas 60 cajas. Las cajas cerradas no se modifican.'**
  String get cashierLasUltimas60Cajas;

  /// No description provided for @cashierAbiertaPor.
  ///
  /// In es, this message translates to:
  /// **'Abierta {p1} por {p2}'**
  String cashierAbiertaPor(Object p1, Object p2);

  /// No description provided for @cashierFondoEfectivoOtrosIngresos.
  ///
  /// In es, this message translates to:
  /// **'Fondo {p1} · Efectivo {p2} · Otros {p3} · Ingresos {p4} · Egresos {p5} · {p6, plural, =1{1 venta} other{{p6} ventas}}'**
  String cashierFondoEfectivoOtrosIngresos(
    Object p1,
    Object p2,
    Object p3,
    Object p4,
    Object p5,
    int p6,
  );

  /// No description provided for @cashierEsperadoContado.
  ///
  /// In es, this message translates to:
  /// **'Esperado {p1} · Contado {p2}'**
  String cashierEsperadoContado(Object p1, Object p2);

  /// No description provided for @cashierLaCajaEstaCerrada2.
  ///
  /// In es, this message translates to:
  /// **'La caja está cerrada: ábrela para cobrar.'**
  String get cashierLaCajaEstaCerrada2;

  /// No description provided for @cashierAunNoEntregados.
  ///
  /// In es, this message translates to:
  /// **'Aún no entregados'**
  String get cashierAunNoEntregados;

  /// No description provided for @cashierPlatosAtendio.
  ///
  /// In es, this message translates to:
  /// **'{p1, plural, =1{1 plato} other{{p1} platos}} · Atendió {p2}'**
  String cashierPlatosAtendio(int p1, Object p2);

  /// No description provided for @cashierLaCajaEstaCerrada.
  ///
  /// In es, this message translates to:
  /// **'La caja está cerrada. Ábrela con el efectivo del fondo inicial.'**
  String get cashierLaCajaEstaCerrada;

  /// No description provided for @attendanceParaQuienNoTiene.
  ///
  /// In es, this message translates to:
  /// **'Para quien no tiene celular: la realiza un responsable presente.'**
  String get attendanceParaQuienNoTiene;

  /// No description provided for @attendanceQrDeAsistencia.
  ///
  /// In es, this message translates to:
  /// **'QR de asistencia'**
  String get attendanceQrDeAsistencia;

  /// No description provided for @attendanceElPersonalLoEscanea.
  ///
  /// In es, this message translates to:
  /// **'El personal lo escanea con su cámara. La app registra entrada o salida según su jornada. Se renueva solo.'**
  String get attendanceElPersonalLoEscanea;

  /// No description provided for @attendanceVenceEnS.
  ///
  /// In es, this message translates to:
  /// **'Vence en {p1} s'**
  String attendanceVenceEnS(Object p1);

  /// No description provided for @attendanceEscaneaElQrDe.
  ///
  /// In es, this message translates to:
  /// **'Escanea el QR de asistencia: la app registra tu entrada o tu salida automáticamente según tu jornada.'**
  String get attendanceEscaneaElQrDe;

  /// No description provided for @attendanceRegistraTuEntradaPara.
  ///
  /// In es, this message translates to:
  /// **'Registra tu entrada para acceder a tus módulos de trabajo.'**
  String get attendanceRegistraTuEntradaPara;

  /// No description provided for @attendanceMiHistorial.
  ///
  /// In es, this message translates to:
  /// **'Mi historial'**
  String get attendanceMiHistorial;

  /// No description provided for @attendanceMisSolicitudes.
  ///
  /// In es, this message translates to:
  /// **'Mis solicitudes'**
  String get attendanceMisSolicitudes;

  /// No description provided for @attendanceUltimaUbicacionRegistradaNo.
  ///
  /// In es, this message translates to:
  /// **'Última ubicación registrada, no es tiempo real'**
  String get attendanceUltimaUbicacionRegistradaNo;

  /// No description provided for @attendanceConfiguraLaUbicacionDel.
  ///
  /// In es, this message translates to:
  /// **'Configura la ubicación del restaurante (pestaña «Ubicación») para validar la asistencia.'**
  String get attendanceConfiguraLaUbicacionDel;

  /// No description provided for @attendanceM.
  ///
  /// In es, this message translates to:
  /// **'{p1} · {p2} · {p3} m'**
  String attendanceM(Object p1, Object p2, Object p3);

  /// No description provided for @attendanceSeBorraranLasCoordenadas.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán las coordenadas de las marcaciones de hace más de {p1} días. Los registros de asistencia se conservan. No se puede deshacer.'**
  String attendanceSeBorraranLasCoordenadas(Object p1);

  /// No description provided for @attendanceUbicacionOficialDelRestaurante.
  ///
  /// In es, this message translates to:
  /// **'Ubicación oficial del restaurante'**
  String get attendanceUbicacionOficialDelRestaurante;

  /// No description provided for @attendanceCopiaLasCoordenadasDesde.
  ///
  /// In es, this message translates to:
  /// **'Copia las coordenadas desde un mapa (clic derecho en openstreetmap.org). Las marcaciones se comparan con este punto.'**
  String get attendanceCopiaLasCoordenadasDesde;

  /// No description provided for @attendanceLaUbicacionSeToma.
  ///
  /// In es, this message translates to:
  /// **'La ubicación se toma solo al registrar entrada o salida, nunca en segundo plano. Se conserva {p1} días.'**
  String attendanceLaUbicacionSeToma(Object p1);

  /// No description provided for @attendanceEntrada2.
  ///
  /// In es, this message translates to:
  /// **'Entrada {p1}'**
  String attendanceEntrada2(Object p1);

  /// No description provided for @attendanceMinTardeTurno.
  ///
  /// In es, this message translates to:
  /// **'{p1} min tarde · turno {p2}'**
  String attendanceMinTardeTurno(Object p1, Object p2);

  /// No description provided for @attendanceTurno.
  ///
  /// In es, this message translates to:
  /// **'Turno {p1} {p2}–{p3}'**
  String attendanceTurno(Object p1, Object p2, Object p3);

  /// No description provided for @attendanceInformativoNoSeAplican.
  ///
  /// In es, this message translates to:
  /// **'Informativo: no se aplican sanciones ni descuentos automáticos.'**
  String get attendanceInformativoNoSeAplican;

  /// No description provided for @commonMesasPedidosCocinaCaja.
  ///
  /// In es, this message translates to:
  /// **'Mesas, pedidos, cocina, caja e inventario con el equipo de La Granja Azul.'**
  String get commonMesasPedidosCocinaCaja;

  /// No description provided for @enumDayStatusPuntual.
  ///
  /// In es, this message translates to:
  /// **'Puntual'**
  String get enumDayStatusPuntual;

  /// No description provided for @enumDayStatusTardanza.
  ///
  /// In es, this message translates to:
  /// **'Tardanza'**
  String get enumDayStatusTardanza;

  /// No description provided for @enumDayStatusAusente.
  ///
  /// In es, this message translates to:
  /// **'Ausente'**
  String get enumDayStatusAusente;

  /// No description provided for @enumDayStatusPendiente.
  ///
  /// In es, this message translates to:
  /// **'Aún no inicia'**
  String get enumDayStatusPendiente;

  /// No description provided for @enumPaymentMethodEfectivo.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get enumPaymentMethodEfectivo;

  /// No description provided for @enumPaymentMethodTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta'**
  String get enumPaymentMethodTarjeta;

  /// No description provided for @enumPaymentMethodYape.
  ///
  /// In es, this message translates to:
  /// **'Yape'**
  String get enumPaymentMethodYape;

  /// No description provided for @enumPaymentMethodPlin.
  ///
  /// In es, this message translates to:
  /// **'Plin'**
  String get enumPaymentMethodPlin;

  /// No description provided for @enumMovementTypeIngreso.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get enumMovementTypeIngreso;

  /// No description provided for @enumMovementTypeEgreso.
  ///
  /// In es, this message translates to:
  /// **'Egreso'**
  String get enumMovementTypeEgreso;

  /// No description provided for @enumRangeToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get enumRangeToday;

  /// No description provided for @enumRangeCurrent.
  ///
  /// In es, this message translates to:
  /// **'Caja actual'**
  String get enumRangeCurrent;

  /// No description provided for @enumRangeAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get enumRangeAll;

  /// No description provided for @enumSupplyUnitKg.
  ///
  /// In es, this message translates to:
  /// **'kg'**
  String get enumSupplyUnitKg;

  /// No description provided for @enumSupplyUnitG.
  ///
  /// In es, this message translates to:
  /// **'g'**
  String get enumSupplyUnitG;

  /// No description provided for @enumSupplyUnitL.
  ///
  /// In es, this message translates to:
  /// **'l'**
  String get enumSupplyUnitL;

  /// No description provided for @enumSupplyUnitMl.
  ///
  /// In es, this message translates to:
  /// **'ml'**
  String get enumSupplyUnitMl;

  /// No description provided for @enumSupplyUnitUnd.
  ///
  /// In es, this message translates to:
  /// **'und'**
  String get enumSupplyUnitUnd;

  /// No description provided for @enumPurchaseStatusPendiente.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get enumPurchaseStatusPendiente;

  /// No description provided for @enumPurchaseStatusRecibida.
  ///
  /// In es, this message translates to:
  /// **'Recibida'**
  String get enumPurchaseStatusRecibida;

  /// No description provided for @enumPurchaseStatusCancelada.
  ///
  /// In es, this message translates to:
  /// **'Cancelada'**
  String get enumPurchaseStatusCancelada;

  /// No description provided for @enumSupplyStockFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get enumSupplyStockFilterAll;

  /// No description provided for @enumSupplyStockFilterInStock.
  ///
  /// In es, this message translates to:
  /// **'Con stock'**
  String get enumSupplyStockFilterInStock;

  /// No description provided for @enumSupplyStockFilterLow.
  ///
  /// In es, this message translates to:
  /// **'Stock bajo'**
  String get enumSupplyStockFilterLow;

  /// No description provided for @enumSupplyStockFilterOut.
  ///
  /// In es, this message translates to:
  /// **'Agotados'**
  String get enumSupplyStockFilterOut;

  /// No description provided for @enumOrderStatusAbierto.
  ///
  /// In es, this message translates to:
  /// **'Abierto'**
  String get enumOrderStatusAbierto;

  /// No description provided for @enumOrderStatusRegistrado.
  ///
  /// In es, this message translates to:
  /// **'Registrado'**
  String get enumOrderStatusRegistrado;

  /// No description provided for @enumOrderStatusPagado.
  ///
  /// In es, this message translates to:
  /// **'Pagado'**
  String get enumOrderStatusPagado;

  /// No description provided for @enumOrderStatusCancelado.
  ///
  /// In es, this message translates to:
  /// **'Cancelado'**
  String get enumOrderStatusCancelado;

  /// No description provided for @enumKitchenStatusPendiente.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get enumKitchenStatusPendiente;

  /// No description provided for @enumKitchenStatusPreparando.
  ///
  /// In es, this message translates to:
  /// **'En preparación'**
  String get enumKitchenStatusPreparando;

  /// No description provided for @enumKitchenStatusListo.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get enumKitchenStatusListo;

  /// No description provided for @enumKitchenStatusEntregado.
  ///
  /// In es, this message translates to:
  /// **'Entregado'**
  String get enumKitchenStatusEntregado;

  /// No description provided for @enumOrderKindMesa.
  ///
  /// In es, this message translates to:
  /// **'Mesa'**
  String get enumOrderKindMesa;

  /// No description provided for @enumOrderKindSinMesa.
  ///
  /// In es, this message translates to:
  /// **'Pedido sin mesa'**
  String get enumOrderKindSinMesa;

  /// No description provided for @enumOrderKindParaLlevar.
  ///
  /// In es, this message translates to:
  /// **'Para llevar'**
  String get enumOrderKindParaLlevar;

  /// No description provided for @enumReportPeriodToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get enumReportPeriodToday;

  /// No description provided for @enumReportPeriodWeek.
  ///
  /// In es, this message translates to:
  /// **'Últimos 7 días'**
  String get enumReportPeriodWeek;

  /// No description provided for @enumReportPeriodMonth30.
  ///
  /// In es, this message translates to:
  /// **'Últimos 30 días'**
  String get enumReportPeriodMonth30;

  /// No description provided for @enumReportPeriodThisMonth.
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get enumReportPeriodThisMonth;

  /// No description provided for @enumReservationStatusPendiente.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get enumReservationStatusPendiente;

  /// No description provided for @enumReservationStatusConfirmada.
  ///
  /// In es, this message translates to:
  /// **'Confirmada'**
  String get enumReservationStatusConfirmada;

  /// No description provided for @enumReservationStatusCumplida.
  ///
  /// In es, this message translates to:
  /// **'Cumplida'**
  String get enumReservationStatusCumplida;

  /// No description provided for @enumReservationStatusCancelada.
  ///
  /// In es, this message translates to:
  /// **'Cancelada'**
  String get enumReservationStatusCancelada;

  /// No description provided for @enumReservationStatusNoAsistio.
  ///
  /// In es, this message translates to:
  /// **'No asistió'**
  String get enumReservationStatusNoAsistio;

  /// No description provided for @enumViewToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get enumViewToday;

  /// No description provided for @enumViewUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Próximas'**
  String get enumViewUpcoming;

  /// No description provided for @enumViewHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get enumViewHistory;

  /// No description provided for @enumPermissionActionRead.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get enumPermissionActionRead;

  /// No description provided for @enumPermissionActionCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get enumPermissionActionCreate;

  /// No description provided for @enumPermissionActionUpdate.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get enumPermissionActionUpdate;

  /// No description provided for @enumPermissionActionDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get enumPermissionActionDelete;

  /// No description provided for @enumPermissionActionSpecial.
  ///
  /// In es, this message translates to:
  /// **'Especial'**
  String get enumPermissionActionSpecial;

  /// No description provided for @enumAppModuleDashboard.
  ///
  /// In es, this message translates to:
  /// **'Dashboard'**
  String get enumAppModuleDashboard;

  /// No description provided for @enumAppModuleStaff.
  ///
  /// In es, this message translates to:
  /// **'Personal'**
  String get enumAppModuleStaff;

  /// No description provided for @enumAppModuleRoles.
  ///
  /// In es, this message translates to:
  /// **'Roles y permisos'**
  String get enumAppModuleRoles;

  /// No description provided for @enumAppModuleMenu.
  ///
  /// In es, this message translates to:
  /// **'Carta'**
  String get enumAppModuleMenu;

  /// No description provided for @enumAppModuleTables.
  ///
  /// In es, this message translates to:
  /// **'Mesas'**
  String get enumAppModuleTables;

  /// No description provided for @enumAppModuleOrders.
  ///
  /// In es, this message translates to:
  /// **'Pedidos'**
  String get enumAppModuleOrders;

  /// No description provided for @enumAppModuleReservations.
  ///
  /// In es, this message translates to:
  /// **'Reservaciones'**
  String get enumAppModuleReservations;

  /// No description provided for @enumAppModuleKitchen.
  ///
  /// In es, this message translates to:
  /// **'Cocina'**
  String get enumAppModuleKitchen;

  /// No description provided for @enumAppModuleCashier.
  ///
  /// In es, this message translates to:
  /// **'Caja'**
  String get enumAppModuleCashier;

  /// No description provided for @enumAppModuleSupplies.
  ///
  /// In es, this message translates to:
  /// **'Insumos'**
  String get enumAppModuleSupplies;

  /// No description provided for @enumAppModulePurchasing.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get enumAppModulePurchasing;

  /// No description provided for @enumAppModuleUtensils.
  ///
  /// In es, this message translates to:
  /// **'Utensilios'**
  String get enumAppModuleUtensils;

  /// No description provided for @enumAppModuleReports.
  ///
  /// In es, this message translates to:
  /// **'Reportes'**
  String get enumAppModuleReports;

  /// No description provided for @enumAppModuleAttendance.
  ///
  /// In es, this message translates to:
  /// **'Asistencia (administración)'**
  String get enumAppModuleAttendance;

  /// No description provided for @enumAppModuleSelfAttendance.
  ///
  /// In es, this message translates to:
  /// **'Mi asistencia'**
  String get enumAppModuleSelfAttendance;

  /// No description provided for @enumAppModuleQrGenerate.
  ///
  /// In es, this message translates to:
  /// **'Generar QR de asistencia'**
  String get enumAppModuleQrGenerate;

  /// No description provided for @enumAppModuleQrScan.
  ///
  /// In es, this message translates to:
  /// **'Escanear QR de asistencia'**
  String get enumAppModuleQrScan;

  /// No description provided for @enumAppModuleRestrictions.
  ///
  /// In es, this message translates to:
  /// **'Restricciones'**
  String get enumAppModuleRestrictions;

  /// No description provided for @enumAppModuleAudit.
  ///
  /// In es, this message translates to:
  /// **'Auditoría'**
  String get enumAppModuleAudit;

  /// No description provided for @menuCacheStaleAt.
  ///
  /// In es, this message translates to:
  /// **'Carta guardada el {date}: puede estar desactualizada. Se actualizará al recuperar la conexión.'**
  String menuCacheStaleAt(String date);

  /// No description provided for @menuCacheStale.
  ///
  /// In es, this message translates to:
  /// **'Carta guardada: puede estar desactualizada. Se actualizará al recuperar la conexión.'**
  String get menuCacheStale;

  /// No description provided for @menuCacheShowingAt.
  ///
  /// In es, this message translates to:
  /// **'Mostrando la carta guardada el {date}. Se actualizará al recuperar la conexión.'**
  String menuCacheShowingAt(String date);

  /// No description provided for @menuCacheShowing.
  ///
  /// In es, this message translates to:
  /// **'Mostrando la carta guardada. Se actualizará al recuperar la conexión.'**
  String get menuCacheShowing;

  /// No description provided for @msgAttendanceEsteDispositivoNoPuede.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo no puede obtener la ubicación.'**
  String get msgAttendanceEsteDispositivoNoPuede;

  /// No description provided for @msgAttendanceLaSesionSeCerro.
  ///
  /// In es, this message translates to:
  /// **'La sesión se cerró. No se registró nada.'**
  String get msgAttendanceLaSesionSeCerro;

  /// No description provided for @msgAttendanceLaUbicacionPareceSimulada.
  ///
  /// In es, this message translates to:
  /// **'La ubicación parece simulada; no es confiable.'**
  String get msgAttendanceLaUbicacionPareceSimulada;

  /// No description provided for @msgAttendanceSoloSeConcedioUbicacion.
  ///
  /// In es, this message translates to:
  /// **'Solo se concedió ubicación aproximada. Activa la ubicación precisa e inténtalo de nuevo.'**
  String get msgAttendanceSoloSeConcedioUbicacion;

  /// No description provided for @msgAttendanceLaPrecisionDelGps.
  ///
  /// In es, this message translates to:
  /// **'La precisión del GPS es insuficiente (±{p1} m). Sal a un lugar abierto y reintenta.'**
  String msgAttendanceLaPrecisionDelGps(Object p1);

  /// No description provided for @msgAttendanceQrNoValido.
  ///
  /// In es, this message translates to:
  /// **'QR no válido.'**
  String get msgAttendanceQrNoValido;

  /// No description provided for @msgAttendanceElServidorRechazoEl.
  ///
  /// In es, this message translates to:
  /// **'El servidor rechazó el QR: venció (45 s), no corresponde a tu rol o tu cuenta no está activa.'**
  String get msgAttendanceElServidorRechazoEl;

  /// No description provided for @utensilEditarUtensilio.
  ///
  /// In es, this message translates to:
  /// **'Editar utensilio'**
  String get utensilEditarUtensilio;

  /// No description provided for @utensilNoHayMeserosCon.
  ///
  /// In es, this message translates to:
  /// **'No hay meseros con unidades en uso.'**
  String get utensilNoHayMeserosCon;

  /// No description provided for @utensilMotivoOpcional.
  ///
  /// In es, this message translates to:
  /// **'Motivo (opcional)'**
  String get utensilMotivoOpcional;

  /// No description provided for @tableEnCocina.
  ///
  /// In es, this message translates to:
  /// **'En cocina: {p1}'**
  String tableEnCocina(Object p1);

  /// No description provided for @tableOcupada.
  ///
  /// In es, this message translates to:
  /// **'Ocupada'**
  String get tableOcupada;

  /// No description provided for @tableLibre.
  ///
  /// In es, this message translates to:
  /// **'Libre'**
  String get tableLibre;

  /// No description provided for @tableUnidaALaMesa.
  ///
  /// In es, this message translates to:
  /// **'Unida a la mesa {p1}'**
  String tableUnidaALaMesa(Object p1);

  /// No description provided for @tableAbrirPedidoDelGrupo.
  ///
  /// In es, this message translates to:
  /// **'Abrir pedido del grupo'**
  String get tableAbrirPedidoDelGrupo;

  /// No description provided for @tableAbrirPedido.
  ///
  /// In es, this message translates to:
  /// **'Abrir pedido'**
  String get tableAbrirPedido;

  /// No description provided for @staffRecuperaElAccesoA.
  ///
  /// In es, this message translates to:
  /// **'Recupera el acceso a la aplicación.'**
  String get staffRecuperaElAccesoA;

  /// No description provided for @staffBloqueaElAccesoA.
  ///
  /// In es, this message translates to:
  /// **'Bloquea el acceso a la aplicación. La cuenta y el historial se conservan.'**
  String get staffBloqueaElAccesoA;

  /// No description provided for @staffSeleccionaUnMotivo.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un motivo.'**
  String get staffSeleccionaUnMotivo;

  /// No description provided for @staffEditarTrabajador.
  ///
  /// In es, this message translates to:
  /// **'Editar trabajador'**
  String get staffEditarTrabajador;

  /// No description provided for @staffActualizaLosDatosDel.
  ///
  /// In es, this message translates to:
  /// **'Actualiza los datos del trabajador.'**
  String get staffActualizaLosDatosDel;

  /// No description provided for @staffRegistraAUnaPersona.
  ///
  /// In es, this message translates to:
  /// **'Registra a una persona del equipo y asígnale un rol.'**
  String get staffRegistraAUnaPersona;

  /// No description provided for @staffConsultarYCompletarNombres.
  ///
  /// In es, this message translates to:
  /// **'Consultar y completar nombres'**
  String get staffConsultarYCompletarNombres;

  /// No description provided for @staffSeleccionaUnRol.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un rol.'**
  String get staffSeleccionaUnRol;

  /// No description provided for @staffPendienteDeActivacion.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de activación'**
  String get staffPendienteDeActivacion;

  /// No description provided for @staffLevantada2.
  ///
  /// In es, this message translates to:
  /// **'Levantada'**
  String get staffLevantada2;

  /// No description provided for @staffActivaRevisarEl.
  ///
  /// In es, this message translates to:
  /// **'Activa. Revisar el {p1}.'**
  String staffActivaRevisarEl(Object p1);

  /// No description provided for @staffLevantada.
  ///
  /// In es, this message translates to:
  /// **'Levantada.'**
  String get staffLevantada;

  /// No description provided for @roleExento.
  ///
  /// In es, this message translates to:
  /// **'Exento'**
  String get roleExento;

  /// No description provided for @roleRequiereEntrada.
  ///
  /// In es, this message translates to:
  /// **'Requiere entrada'**
  String get roleRequiereEntrada;

  /// No description provided for @reservationEditarReservacion.
  ///
  /// In es, this message translates to:
  /// **'Editar reservación'**
  String get reservationEditarReservacion;

  /// No description provided for @reservationEligeUnaMesa.
  ///
  /// In es, this message translates to:
  /// **'Elige una mesa.'**
  String get reservationEligeUnaMesa;

  /// No description provided for @reservationElegirHora.
  ///
  /// In es, this message translates to:
  /// **'Elegir hora'**
  String get reservationElegirHora;

  /// No description provided for @reportIngresoSinReceta.
  ///
  /// In es, this message translates to:
  /// **'Ingreso {p1} · sin receta'**
  String reportIngresoSinReceta(Object p1);

  /// No description provided for @reportIngresoCostoMargen.
  ///
  /// In es, this message translates to:
  /// **'Ingreso {p1} · costo {p2} · margen {p3}'**
  String reportIngresoCostoMargen(Object p1, Object p2, Object p3);

  /// No description provided for @orderPendienteDeConfirmar.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de confirmar'**
  String get orderPendienteDeConfirmar;

  /// No description provided for @orderSeleccionaUnPlatoDisponible.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un plato disponible.'**
  String get orderSeleccionaUnPlatoDisponible;

  /// No description provided for @menuSeleccionaUnaCategoria.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una categoría.'**
  String get menuSeleccionaUnaCategoria;

  /// No description provided for @menuProcesando.
  ///
  /// In es, this message translates to:
  /// **'Procesando...'**
  String get menuProcesando;

  /// No description provided for @menuCambiarFoto.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get menuCambiarFoto;

  /// No description provided for @menuElegirFoto.
  ///
  /// In es, this message translates to:
  /// **'Elegir foto'**
  String get menuElegirFoto;

  /// No description provided for @menuCategoriaActiva.
  ///
  /// In es, this message translates to:
  /// **'Categoría activa'**
  String get menuCategoriaActiva;

  /// No description provided for @menuGuardando.
  ///
  /// In es, this message translates to:
  /// **'Guardando...'**
  String get menuGuardando;

  /// No description provided for @menuActiva.
  ///
  /// In es, this message translates to:
  /// **'Activa'**
  String get menuActiva;

  /// No description provided for @menuInactiva.
  ///
  /// In es, this message translates to:
  /// **'Inactiva'**
  String get menuInactiva;

  /// No description provided for @menuDisponible.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get menuDisponible;

  /// No description provided for @menuNoDisponible.
  ///
  /// In es, this message translates to:
  /// **'No disponible'**
  String get menuNoDisponible;

  /// No description provided for @inventoryAgregarSeleccionados2.
  ///
  /// In es, this message translates to:
  /// **'Agregar seleccionados'**
  String get inventoryAgregarSeleccionados2;

  /// No description provided for @inventoryAgregarSeleccionados.
  ///
  /// In es, this message translates to:
  /// **'Agregar seleccionados ({p1})'**
  String inventoryAgregarSeleccionados(Object p1);

  /// No description provided for @inventoryEditarInsumo.
  ///
  /// In es, this message translates to:
  /// **'Editar insumo'**
  String get inventoryEditarInsumo;

  /// No description provided for @inventoryEditarProveedor.
  ///
  /// In es, this message translates to:
  /// **'Editar proveedor'**
  String get inventoryEditarProveedor;

  /// No description provided for @inventoryEligeUnProveedor.
  ///
  /// In es, this message translates to:
  /// **'Elige un proveedor.'**
  String get inventoryEligeUnProveedor;

  /// No description provided for @inventoryCostoNoRegistrado.
  ///
  /// In es, this message translates to:
  /// **'Costo no registrado'**
  String get inventoryCostoNoRegistrado;

  /// No description provided for @inventorySinReceta.
  ///
  /// In es, this message translates to:
  /// **'Sin receta'**
  String get inventorySinReceta;

  /// No description provided for @inventorySinRecetaPrecio.
  ///
  /// In es, this message translates to:
  /// **'Sin receta · precio {p1}'**
  String inventorySinRecetaPrecio(Object p1);

  /// No description provided for @cashierTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get cashierTotal;

  /// No description provided for @cashierVuelto2.
  ///
  /// In es, this message translates to:
  /// **'Vuelto: {p1}'**
  String cashierVuelto2(Object p1);

  /// No description provided for @cashierFalta.
  ///
  /// In es, this message translates to:
  /// **'Falta {p1}'**
  String cashierFalta(Object p1);

  /// No description provided for @cashierConfirmarCobro.
  ///
  /// In es, this message translates to:
  /// **'Confirmar cobro'**
  String get cashierConfirmarCobro;

  /// No description provided for @cashierCuadraExactamente.
  ///
  /// In es, this message translates to:
  /// **'Cuadra exactamente.'**
  String get cashierCuadraExactamente;

  /// No description provided for @cashierMotivoDeLaDiferencia.
  ///
  /// In es, this message translates to:
  /// **'Motivo de la diferencia (obligatorio)'**
  String get cashierMotivoDeLaDiferencia;

  /// No description provided for @cashierCuadra.
  ///
  /// In es, this message translates to:
  /// **'Cuadra'**
  String get cashierCuadra;

  /// No description provided for @cashierSobran.
  ///
  /// In es, this message translates to:
  /// **'Sobran {p1}'**
  String cashierSobran(Object p1);

  /// No description provided for @cashierFaltan.
  ///
  /// In es, this message translates to:
  /// **'Faltan {p1}'**
  String cashierFaltan(Object p1);

  /// No description provided for @cashierCajaCerrada.
  ///
  /// In es, this message translates to:
  /// **'Caja cerrada'**
  String get cashierCajaCerrada;

  /// No description provided for @attendanceLaToleranciaDebeSer.
  ///
  /// In es, this message translates to:
  /// **'La tolerancia debe ser un número.'**
  String get attendanceLaToleranciaDebeSer;

  /// No description provided for @attendanceEditarHorario.
  ///
  /// In es, this message translates to:
  /// **'Editar horario'**
  String get attendanceEditarHorario;

  /// No description provided for @attendanceRegularizarMarcacion.
  ///
  /// In es, this message translates to:
  /// **'Regularizar marcación'**
  String get attendanceRegularizarMarcacion;

  /// No description provided for @attendanceSinDefinir.
  ///
  /// In es, this message translates to:
  /// **'Sin definir'**
  String get attendanceSinDefinir;

  /// No description provided for @attendanceSinSalidaJornadaAbierta.
  ///
  /// In es, this message translates to:
  /// **'Sin salida (jornada abierta)'**
  String get attendanceSinSalidaJornadaAbierta;

  /// No description provided for @attendanceNoSePudoRegistrar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo registrar'**
  String get attendanceNoSePudoRegistrar;

  /// No description provided for @attendanceJornadaEnCurso.
  ///
  /// In es, this message translates to:
  /// **'Jornada en curso'**
  String get attendanceJornadaEnCurso;

  /// No description provided for @attendanceSinJornadaAbierta.
  ///
  /// In es, this message translates to:
  /// **'Sin jornada abierta'**
  String get attendanceSinJornadaAbierta;

  /// No description provided for @attendanceAprobarSolicitud.
  ///
  /// In es, this message translates to:
  /// **'Aprobar solicitud'**
  String get attendanceAprobarSolicitud;

  /// No description provided for @attendanceRechazarSolicitud.
  ///
  /// In es, this message translates to:
  /// **'Rechazar solicitud'**
  String get attendanceRechazarSolicitud;

  /// No description provided for @tableOrderOtherWaiter.
  ///
  /// In es, this message translates to:
  /// **'Pedido de otro mesero'**
  String get tableOrderOtherWaiter;

  /// No description provided for @tableOrderSummary.
  ///
  /// In es, this message translates to:
  /// **'Mesero: {waiter}\nPedido: {state}'**
  String tableOrderSummary(String waiter, String state);

  /// No description provided for @reportTotalSold.
  ///
  /// In es, this message translates to:
  /// **'Total vendido'**
  String get reportTotalSold;

  /// No description provided for @reportAverageTicket.
  ///
  /// In es, this message translates to:
  /// **'Ticket promedio'**
  String get reportAverageTicket;

  /// No description provided for @reportPeakHour.
  ///
  /// In es, this message translates to:
  /// **'Hora pico'**
  String get reportPeakHour;

  /// No description provided for @reportDishesSold.
  ///
  /// In es, this message translates to:
  /// **'Platos vendidos'**
  String get reportDishesSold;

  /// No description provided for @reportRevenue.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get reportRevenue;

  /// No description provided for @reportOrders.
  ///
  /// In es, this message translates to:
  /// **'Pedidos'**
  String get reportOrders;

  /// No description provided for @reportEstimatedMargin.
  ///
  /// In es, this message translates to:
  /// **'Margen estimado'**
  String get reportEstimatedMargin;

  /// No description provided for @reportDishesWithoutRecipe.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 plato sin receta: no entra al margen.} other{{count} platos sin receta: no entran al margen.}}'**
  String reportDishesWithoutRecipe(int count);

  /// No description provided for @reportPeople.
  ///
  /// In es, this message translates to:
  /// **'Personas'**
  String get reportPeople;

  /// No description provided for @reportShifts.
  ///
  /// In es, this message translates to:
  /// **'Jornadas'**
  String get reportShifts;

  /// No description provided for @reportHours.
  ///
  /// In es, this message translates to:
  /// **'Horas'**
  String get reportHours;

  /// No description provided for @reportHoursValue.
  ///
  /// In es, this message translates to:
  /// **'{p1} h'**
  String reportHoursValue(String p1);

  /// No description provided for @reportStockValue.
  ///
  /// In es, this message translates to:
  /// **'Valor del stock'**
  String get reportStockValue;

  /// No description provided for @reportPurchasesReceived.
  ///
  /// In es, this message translates to:
  /// **'Compras recibidas'**
  String get reportPurchasesReceived;

  /// No description provided for @reportPurchaseCount.
  ///
  /// In es, this message translates to:
  /// **'N.º de compras'**
  String get reportPurchaseCount;

  /// No description provided for @reportWasteCost.
  ///
  /// In es, this message translates to:
  /// **'Mermas (costo)'**
  String get reportWasteCost;

  /// No description provided for @reportLowStock.
  ///
  /// In es, this message translates to:
  /// **'Stock bajo'**
  String get reportLowStock;

  /// No description provided for @reportOutOfStock.
  ///
  /// In es, this message translates to:
  /// **'Agotados'**
  String get reportOutOfStock;

  /// No description provided for @reportTabDishes.
  ///
  /// In es, this message translates to:
  /// **'Platos'**
  String get reportTabDishes;

  /// No description provided for @reportTabAttendance.
  ///
  /// In es, this message translates to:
  /// **'Asistencia'**
  String get reportTabAttendance;

  /// No description provided for @reportTabInventory.
  ///
  /// In es, this message translates to:
  /// **'Inventario'**
  String get reportTabInventory;

  /// No description provided for @reportWorkerSummary.
  ///
  /// In es, this message translates to:
  /// **'{shifts, plural, =1{1 jornada} other{{shifts} jornadas}}{open, plural, =0{} =1{ · 1 abierta} other{ · {open} abiertas}}{regularized, plural, =0{} =1{ · 1 regularizada} other{ · {regularized} regularizadas}}'**
  String reportWorkerSummary(int shifts, int open, int regularized);

  /// No description provided for @reportTabSales.
  ///
  /// In es, this message translates to:
  /// **'Ventas'**
  String get reportTabSales;

  /// No description provided for @inventoryPrecioDeVenta.
  ///
  /// In es, this message translates to:
  /// **'Precio de venta: {p1}'**
  String inventoryPrecioDeVenta(Object p1);

  /// No description provided for @inventoryMargen.
  ///
  /// In es, this message translates to:
  /// **'Margen: {p1}'**
  String inventoryMargen(Object p1);

  /// No description provided for @msgInventoryCantidadValidaPEj.
  ///
  /// In es, this message translates to:
  /// **'Cantidad válida, p. ej. 1.5.'**
  String get msgInventoryCantidadValidaPEj;

  /// No description provided for @msgCashierMontoValidoPEj.
  ///
  /// In es, this message translates to:
  /// **'Monto válido, p. ej. 12.50.'**
  String get msgCashierMontoValidoPEj;

  /// No description provided for @msgCashierDebeSerMayorQue.
  ///
  /// In es, this message translates to:
  /// **'Debe ser mayor que cero.'**
  String get msgCashierDebeSerMayorQue;

  /// No description provided for @msgAuthFirebaseAceptoLaSolicitud.
  ///
  /// In es, this message translates to:
  /// **'Firebase aceptó la solicitud. Si el correo está registrado, el enlace llegará en unos minutos (revisa también spam).'**
  String get msgAuthFirebaseAceptoLaSolicitud;

  /// No description provided for @msgAuthFirebaseAceptoElEnvio.
  ///
  /// In es, this message translates to:
  /// **'Firebase aceptó el envío de la verificación. Revisa tu correo (y spam) en unos minutos.'**
  String get msgAuthFirebaseAceptoElEnvio;

  /// No description provided for @msgAttendanceElNombreDebeTener.
  ///
  /// In es, this message translates to:
  /// **'El nombre debe tener entre 2 y 40 caracteres.'**
  String get msgAttendanceElNombreDebeTener;

  /// No description provided for @msgAttendanceLasHorasDebenTener.
  ///
  /// In es, this message translates to:
  /// **'Las horas deben tener formato HH:mm.'**
  String get msgAttendanceLasHorasDebenTener;

  /// No description provided for @msgAttendanceLaHoraDeInicio.
  ///
  /// In es, this message translates to:
  /// **'La hora de inicio y fin no pueden ser iguales.'**
  String get msgAttendanceLaHoraDeInicio;

  /// No description provided for @msgAttendanceLaToleranciaDebeEstar.
  ///
  /// In es, this message translates to:
  /// **'La tolerancia debe estar entre 0 y 120 minutos.'**
  String get msgAttendanceLaToleranciaDebeEstar;

  /// No description provided for @msgAttendanceSeleccionaAlMenosUn.
  ///
  /// In es, this message translates to:
  /// **'Selecciona al menos un día.'**
  String get msgAttendanceSeleccionaAlMenosUn;

  /// No description provided for @msgAttendanceLaLatitudDebeEstar.
  ///
  /// In es, this message translates to:
  /// **'La latitud debe estar entre -80 y 80.'**
  String get msgAttendanceLaLatitudDebeEstar;

  /// No description provided for @msgAttendanceLaLongitudDebeEstar.
  ///
  /// In es, this message translates to:
  /// **'La longitud debe estar entre -180 y 180.'**
  String get msgAttendanceLaLongitudDebeEstar;

  /// No description provided for @msgAttendanceElRadioDebeEstar.
  ///
  /// In es, this message translates to:
  /// **'El radio debe estar entre {p1} y {p2} metros.'**
  String msgAttendanceElRadioDebeEstar(Object p1, Object p2);

  /// No description provided for @enumPunchTypeEntrada.
  ///
  /// In es, this message translates to:
  /// **'Entrada'**
  String get enumPunchTypeEntrada;

  /// No description provided for @enumPunchTypeSalida.
  ///
  /// In es, this message translates to:
  /// **'Salida'**
  String get enumPunchTypeSalida;

  /// No description provided for @enumAttendanceOriginQr.
  ///
  /// In es, this message translates to:
  /// **'QR'**
  String get enumAttendanceOriginQr;

  /// No description provided for @enumAttendanceOriginRegularizada.
  ///
  /// In es, this message translates to:
  /// **'Regularizada'**
  String get enumAttendanceOriginRegularizada;

  /// No description provided for @enumAttendanceOriginSupervisada.
  ///
  /// In es, this message translates to:
  /// **'Supervisada'**
  String get enumAttendanceOriginSupervisada;

  /// No description provided for @enumCorrectionStatusPendiente.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get enumCorrectionStatusPendiente;

  /// No description provided for @enumCorrectionStatusAprobada.
  ///
  /// In es, this message translates to:
  /// **'Aprobada'**
  String get enumCorrectionStatusAprobada;

  /// No description provided for @enumCorrectionStatusRechazada.
  ///
  /// In es, this message translates to:
  /// **'Rechazada'**
  String get enumCorrectionStatusRechazada;

  /// No description provided for @enumLocationStatusDentro.
  ///
  /// In es, this message translates to:
  /// **'Dentro del radio'**
  String get enumLocationStatusDentro;

  /// No description provided for @enumLocationStatusFuera.
  ///
  /// In es, this message translates to:
  /// **'Fuera del radio'**
  String get enumLocationStatusFuera;

  /// No description provided for @enumLocationStatusPrecision.
  ///
  /// In es, this message translates to:
  /// **'Precisión insuficiente'**
  String get enumLocationStatusPrecision;

  /// No description provided for @enumCashSectionCharge.
  ///
  /// In es, this message translates to:
  /// **'Cobrar'**
  String get enumCashSectionCharge;

  /// No description provided for @enumCashSectionBox.
  ///
  /// In es, this message translates to:
  /// **'Caja'**
  String get enumCashSectionBox;

  /// No description provided for @enumCashSectionSales.
  ///
  /// In es, this message translates to:
  /// **'Ventas'**
  String get enumCashSectionSales;

  /// No description provided for @enumCashSectionHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get enumCashSectionHistory;

  /// No description provided for @enumProductSourceOpenFoodFacts.
  ///
  /// In es, this message translates to:
  /// **'Open Food Facts'**
  String get enumProductSourceOpenFoodFacts;

  /// No description provided for @enumProductSourceUpcItemDb.
  ///
  /// In es, this message translates to:
  /// **'UPCitemdb'**
  String get enumProductSourceUpcItemDb;

  /// No description provided for @enumMovementKindEntrada.
  ///
  /// In es, this message translates to:
  /// **'Entrada'**
  String get enumMovementKindEntrada;

  /// No description provided for @enumMovementKindSalida.
  ///
  /// In es, this message translates to:
  /// **'Salida'**
  String get enumMovementKindSalida;

  /// No description provided for @enumMovementKindMerma.
  ///
  /// In es, this message translates to:
  /// **'Merma'**
  String get enumMovementKindMerma;

  /// No description provided for @enumMovementKindAjuste.
  ///
  /// In es, this message translates to:
  /// **'Ajuste'**
  String get enumMovementKindAjuste;

  /// No description provided for @enumMovementKindCompra.
  ///
  /// In es, this message translates to:
  /// **'Compra'**
  String get enumMovementKindCompra;

  /// No description provided for @enumMovementKindConsumo.
  ///
  /// In es, this message translates to:
  /// **'Consumo'**
  String get enumMovementKindConsumo;

  /// No description provided for @enumDocumentTypeDni.
  ///
  /// In es, this message translates to:
  /// **'DNI'**
  String get enumDocumentTypeDni;

  /// No description provided for @enumDocumentTypeCe.
  ///
  /// In es, this message translates to:
  /// **'Carné de extranjería'**
  String get enumDocumentTypeCe;

  /// No description provided for @enumStaffStatusActivo.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get enumStaffStatusActivo;

  /// No description provided for @enumStaffStatusSuspendido.
  ///
  /// In es, this message translates to:
  /// **'Suspendido'**
  String get enumStaffStatusSuspendido;

  /// No description provided for @enumStaffStatusBaja.
  ///
  /// In es, this message translates to:
  /// **'De baja'**
  String get enumStaffStatusBaja;

  /// No description provided for @enumLeaveReasonRenuncia.
  ///
  /// In es, this message translates to:
  /// **'Renuncia'**
  String get enumLeaveReasonRenuncia;

  /// No description provided for @enumLeaveReasonDespido.
  ///
  /// In es, this message translates to:
  /// **'Despido'**
  String get enumLeaveReasonDespido;

  /// No description provided for @enumLeaveReasonSuspension.
  ///
  /// In es, this message translates to:
  /// **'Suspensión'**
  String get enumLeaveReasonSuspension;

  /// No description provided for @enumLeaveReasonOtro.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get enumLeaveReasonOtro;

  /// No description provided for @msgUtensilEntre2Y60.
  ///
  /// In es, this message translates to:
  /// **'Entre 2 y 60 caracteres.'**
  String get msgUtensilEntre2Y60;

  /// No description provided for @msgUtensilNumeroEnteroEntre1.
  ///
  /// In es, this message translates to:
  /// **'Número entero entre 1 y {p1}.'**
  String msgUtensilNumeroEnteroEntre1(Object p1);

  /// No description provided for @msgTableNumeroEntre1Y.
  ///
  /// In es, this message translates to:
  /// **'Número entre 1 y 9999, sin ceros iniciales.'**
  String get msgTableNumeroEntre1Y;

  /// No description provided for @msgTableCapacidadEntre1Y.
  ///
  /// In es, this message translates to:
  /// **'Capacidad entre 1 y 50.'**
  String get msgTableCapacidadEntre1Y;

  /// No description provided for @msgStaffIngresaUnDni8.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un DNI (8 dígitos) o un carné de extranjería válido.'**
  String get msgStaffIngresaUnDni8;

  /// No description provided for @msgReservationNombreDe2A.
  ///
  /// In es, this message translates to:
  /// **'Nombre de 2 a 80 caracteres.'**
  String get msgReservationNombreDe2A;

  /// No description provided for @msgReservationTelefonoDe7A.
  ///
  /// In es, this message translates to:
  /// **'Teléfono de 7 a 20 dígitos (puede llevar + y espacios).'**
  String get msgReservationTelefonoDe7A;

  /// No description provided for @msgReservationEntre1Y50.
  ///
  /// In es, this message translates to:
  /// **'Entre 1 y 50 personas.'**
  String get msgReservationEntre1Y50;

  /// No description provided for @msgReservationMaximo300Caracteres.
  ///
  /// In es, this message translates to:
  /// **'Máximo 300 caracteres.'**
  String get msgReservationMaximo300Caracteres;

  /// No description provided for @msgOrderCantidadEntre1Y.
  ///
  /// In es, this message translates to:
  /// **'Cantidad entre 1 y 99.'**
  String get msgOrderCantidadEntre1Y;

  /// No description provided for @msgOrderMaximo500Caracteres.
  ///
  /// In es, this message translates to:
  /// **'Máximo 500 caracteres.'**
  String get msgOrderMaximo500Caracteres;

  /// No description provided for @msgOrderIndicaElMotivo3.
  ///
  /// In es, this message translates to:
  /// **'Indica el motivo (3 a 200 caracteres).'**
  String get msgOrderIndicaElMotivo3;

  /// No description provided for @msgMenuEsteCampoEsObligatorio.
  ///
  /// In es, this message translates to:
  /// **'Este campo es obligatorio.'**
  String get msgMenuEsteCampoEsObligatorio;

  /// No description provided for @msgMenuMaximoCaracteres.
  ///
  /// In es, this message translates to:
  /// **'Máximo {p1} caracteres.'**
  String msgMenuMaximoCaracteres(Object p1);

  /// No description provided for @msgMenuIngresaUnPrecioMayor.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un precio mayor que cero y hasta S/ 1000000.'**
  String get msgMenuIngresaUnPrecioMayor;

  /// No description provided for @msgMenuIngresaUnaUrlHttps.
  ///
  /// In es, this message translates to:
  /// **'Ingresa una URL HTTPS de imagen (máximo 2048 caracteres).'**
  String get msgMenuIngresaUnaUrlHttps;

  /// No description provided for @msgInventoryEntreYCaracteres.
  ///
  /// In es, this message translates to:
  /// **'Entre {p1} y {p2} caracteres.'**
  String msgInventoryEntreYCaracteres(Object p1, Object p2);

  /// No description provided for @msgInventoryElRucTiene11.
  ///
  /// In es, this message translates to:
  /// **'El RUC tiene 11 dígitos (o déjalo vacío).'**
  String get msgInventoryElRucTiene11;

  /// No description provided for @msgInventoryMotivoDe3A.
  ///
  /// In es, this message translates to:
  /// **'Motivo de 3 a 120 caracteres.'**
  String get msgInventoryMotivoDe3A;

  /// No description provided for @msgInventoryIngresaElCodigoDe.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el código de barras.'**
  String get msgInventoryIngresaElCodigoDe;

  /// No description provided for @msgInventoryCodigoNoValidoUsa.
  ///
  /// In es, this message translates to:
  /// **'Código no válido: usa un EAN-13, EAN-8 o UPC correcto.'**
  String get msgInventoryCodigoNoValidoUsa;

  /// No description provided for @msgIdentityElServicioDeConsulta2.
  ///
  /// In es, this message translates to:
  /// **'El servicio de consulta tardó demasiado.'**
  String get msgIdentityElServicioDeConsulta2;

  /// No description provided for @msgIdentityNoSePudoConectar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar con el servicio de consulta.'**
  String get msgIdentityNoSePudoConectar;

  /// No description provided for @msgIdentityElServicioDeConsulta.
  ///
  /// In es, this message translates to:
  /// **'El servicio de consulta no está disponible.'**
  String get msgIdentityElServicioDeConsulta;

  /// No description provided for @msgCashierConceptoDe3A.
  ///
  /// In es, this message translates to:
  /// **'Concepto de 3 a 120 caracteres.'**
  String get msgCashierConceptoDe3A;

  /// No description provided for @msgCashierMaximo200Caracteres.
  ///
  /// In es, this message translates to:
  /// **'Máximo 200 caracteres.'**
  String get msgCashierMaximo200Caracteres;

  /// No description provided for @msgAttendanceElQrVencioPide.
  ///
  /// In es, this message translates to:
  /// **'El QR venció. Pide que se muestre uno nuevo.'**
  String get msgAttendanceElQrVencioPide;

  /// No description provided for @msgAttendanceNoPuedesEscanearTu.
  ///
  /// In es, this message translates to:
  /// **'No puedes escanear tu propio QR.'**
  String get msgAttendanceNoPuedesEscanearTu;

  /// No description provided for @msgAttendanceConTuRolSolo.
  ///
  /// In es, this message translates to:
  /// **'Con tu rol solo puedes registrarte con un QR de Administración.'**
  String get msgAttendanceConTuRolSolo;

  /// No description provided for @msgAttendanceYaUsasteEsteQr.
  ///
  /// In es, this message translates to:
  /// **'Ya usaste este QR. Espera a que se muestre uno nuevo.'**
  String get msgAttendanceYaUsasteEsteQr;

  /// No description provided for @msgAttendanceLaJornadaAbiertaNo.
  ///
  /// In es, this message translates to:
  /// **'La jornada abierta no tiene registro.'**
  String get msgAttendanceLaJornadaAbiertaNo;

  /// No description provided for @msgAttendanceElGpsEstaDesactivado.
  ///
  /// In es, this message translates to:
  /// **'El GPS está desactivado. Actívalo e inténtalo de nuevo.'**
  String get msgAttendanceElGpsEstaDesactivado;

  /// No description provided for @msgAttendanceNecesitamosElPermisoDe.
  ///
  /// In es, this message translates to:
  /// **'Necesitamos el permiso de ubicación para registrar tu asistencia.'**
  String get msgAttendanceNecesitamosElPermisoDe;

  /// No description provided for @msgAttendanceElPermisoDeUbicacion.
  ///
  /// In es, this message translates to:
  /// **'El permiso de ubicación está bloqueado. Habilítalo en los ajustes del dispositivo.'**
  String get msgAttendanceElPermisoDeUbicacion;

  /// No description provided for @msgAttendanceNoSePudoObtener.
  ///
  /// In es, this message translates to:
  /// **'No se pudo obtener tu ubicación a tiempo. Inténtalo de nuevo.'**
  String get msgAttendanceNoSePudoObtener;

  /// No description provided for @msgAttendanceUbicacionNoDisponibleEn.
  ///
  /// In es, this message translates to:
  /// **'Ubicación no disponible en este dispositivo ahora mismo.'**
  String get msgAttendanceUbicacionNoDisponibleEn;

  /// No description provided for @msgAuthTuCuentaNoTiene.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta no tiene un perfil asignado. Contacta al administrador.'**
  String get msgAuthTuCuentaNoTiene;

  /// No description provided for @msgAuthTuCuentaEstaDesactivada.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta está desactivada. Contacta al administrador.'**
  String get msgAuthTuCuentaEstaDesactivada;

  /// No description provided for @orderConfirmPlaceOrder.
  ///
  /// In es, this message translates to:
  /// **'¿Registrar el pedido? Ya no podrás editarlo.'**
  String get orderConfirmPlaceOrder;

  /// No description provided for @orderRemoveItemQ.
  ///
  /// In es, this message translates to:
  /// **'¿Retirar {name}?'**
  String orderRemoveItemQ(String name);

  /// No description provided for @orderAddedBy.
  ///
  /// In es, this message translates to:
  /// **'Agregado por {name}'**
  String orderAddedBy(String name);

  /// No description provided for @orderCancelReasonLine.
  ///
  /// In es, this message translates to:
  /// **'Motivo de cancelación: {reason}'**
  String orderCancelReasonLine(String reason);

  /// No description provided for @orderKitchenLine.
  ///
  /// In es, this message translates to:
  /// **'Cocina: {status}'**
  String orderKitchenLine(String status);

  /// No description provided for @orderSinceTime.
  ///
  /// In es, this message translates to:
  /// **'(desde las {time})'**
  String orderSinceTime(String time);

  /// No description provided for @orderCollaborators.
  ///
  /// In es, this message translates to:
  /// **'Colaboran: {names}'**
  String orderCollaborators(String names);

  /// No description provided for @orderCreatedLima.
  ///
  /// In es, this message translates to:
  /// **'Creado (Lima): {date}'**
  String orderCreatedLima(String date);

  /// No description provided for @orderUpdatedLima.
  ///
  /// In es, this message translates to:
  /// **'Actualizado (Lima): {date}'**
  String orderUpdatedLima(String date);

  /// No description provided for @orderJoinedTables.
  ///
  /// In es, this message translates to:
  /// **'Mesas unidas: {tables} (una sola cuenta)'**
  String orderJoinedTables(String tables);

  /// No description provided for @scanRecorded.
  ///
  /// In es, this message translates to:
  /// **'{type} registrada'**
  String scanRecorded(String type);

  /// No description provided for @scanHint.
  ///
  /// In es, this message translates to:
  /// **'Escanea el QR de asistencia. Se registrará tu {next} automáticamente. Tu ubicación se toma solo en este momento, para comprobar que estás en el restaurante.'**
  String scanHint(String next);

  /// No description provided for @scanNextOut.
  ///
  /// In es, this message translates to:
  /// **'salida'**
  String get scanNextOut;

  /// No description provided for @scanNextIn.
  ///
  /// In es, this message translates to:
  /// **'entrada'**
  String get scanNextIn;

  /// No description provided for @attendanceInProgress.
  ///
  /// In es, this message translates to:
  /// **'en curso'**
  String get attendanceInProgress;

  /// No description provided for @attendanceWithReply.
  ///
  /// In es, this message translates to:
  /// **'{reason}\nRespuesta: {reply}'**
  String attendanceWithReply(String reason, String reply);

  /// No description provided for @attendanceShiftLine.
  ///
  /// In es, this message translates to:
  /// **'Turno: {shift}{night}'**
  String attendanceShiftLine(String shift, String night);

  /// No description provided for @attendanceNightSuffix.
  ///
  /// In es, this message translates to:
  /// **' (nocturno)'**
  String get attendanceNightSuffix;

  /// No description provided for @roleExemptInfo.
  ///
  /// In es, this message translates to:
  /// **'{role} no necesita registrar entrada: accede a sus módulos en cualquier momento.'**
  String roleExemptInfo(String role);

  /// No description provided for @roleRequiresInfo.
  ///
  /// In es, this message translates to:
  /// **'{role} accede a sus módulos operativos (mesas, pedidos, cocina, caja, inventario) solo con la entrada registrada; al registrar la salida pierde ese acceso. «Mi asistencia» siempre está disponible.'**
  String roleRequiresInfo(String role);

  /// No description provided for @userIncompleteRecord.
  ///
  /// In es, this message translates to:
  /// **'{role} · Ficha incompleta'**
  String userIncompleteRecord(String role);

  /// No description provided for @kitchenStartPreparing.
  ///
  /// In es, this message translates to:
  /// **'Empezar a preparar'**
  String get kitchenStartPreparing;

  /// No description provided for @kitchenMarkReady.
  ///
  /// In es, this message translates to:
  /// **'Marcar listo'**
  String get kitchenMarkReady;

  /// No description provided for @kitchenMarkDelivered.
  ///
  /// In es, this message translates to:
  /// **'Marcar entregado'**
  String get kitchenMarkDelivered;

  /// No description provided for @kitchenRegisteredAt.
  ///
  /// In es, this message translates to:
  /// **'{waiter} · registrado {time}'**
  String kitchenRegisteredAt(String waiter, String time);

  /// No description provided for @inventoryRecipeSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 insumo} other{{count} insumos}} · costo {cost} · precio {price} · margen {margin}'**
  String inventoryRecipeSummary(
    int count,
    String cost,
    String price,
    String margin,
  );

  /// No description provided for @inventoryMissingSupply.
  ///
  /// In es, this message translates to:
  /// **'falta un insumo'**
  String get inventoryMissingSupply;

  /// No description provided for @inventoryOrderRef.
  ///
  /// In es, this message translates to:
  /// **'Pedido {id}'**
  String inventoryOrderRef(String id);

  /// No description provided for @inventoryCostPerUnit.
  ///
  /// In es, this message translates to:
  /// **'{cost} por {unit}'**
  String inventoryCostPerUnit(String cost, String unit);

  /// No description provided for @inventoryTabSupplies.
  ///
  /// In es, this message translates to:
  /// **'Insumos'**
  String get inventoryTabSupplies;

  /// No description provided for @inventoryTabMovements.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get inventoryTabMovements;

  /// No description provided for @inventoryTabRecipes.
  ///
  /// In es, this message translates to:
  /// **'Recetas'**
  String get inventoryTabRecipes;

  /// No description provided for @purchasingTabPurchases.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get purchasingTabPurchases;

  /// No description provided for @purchasingTabSuppliers.
  ///
  /// In es, this message translates to:
  /// **'Proveedores'**
  String get purchasingTabSuppliers;

  /// No description provided for @cashierExpectedCash.
  ///
  /// In es, this message translates to:
  /// **'Efectivo esperado'**
  String get cashierExpectedCash;

  /// No description provided for @cashierOpeningFloat.
  ///
  /// In es, this message translates to:
  /// **'Fondo inicial'**
  String get cashierOpeningFloat;

  /// No description provided for @cashierCashSales.
  ///
  /// In es, this message translates to:
  /// **'Ventas en efectivo'**
  String get cashierCashSales;

  /// No description provided for @cashierOtherSalesLabel.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta / Yape / Plin'**
  String get cashierOtherSalesLabel;

  /// No description provided for @cashierIncome.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get cashierIncome;

  /// No description provided for @cashierExpenses.
  ///
  /// In es, this message translates to:
  /// **'Egresos'**
  String get cashierExpenses;

  /// No description provided for @cashierSince.
  ///
  /// In es, this message translates to:
  /// **'desde {date}'**
  String cashierSince(String date);

  /// No description provided for @cashierEnterOpeningFloat.
  ///
  /// In es, this message translates to:
  /// **'Indica el fondo inicial, p. ej. 100.00.'**
  String get cashierEnterOpeningFloat;

  /// No description provided for @msgIdentitySessionNotAllowed.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión no permite consultar. Vuelve a iniciar sesión.'**
  String get msgIdentitySessionNotAllowed;

  /// No description provided for @msgIdentitySessionInvalid.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión no es válida. Vuelve a iniciar sesión.'**
  String get msgIdentitySessionInvalid;

  /// No description provided for @msgIdentityNoPermission.
  ///
  /// In es, this message translates to:
  /// **'No tienes permiso para consultar documentos (solo Admin y Superadmin).'**
  String get msgIdentityNoPermission;

  /// No description provided for @msgIdentityQuota.
  ///
  /// In es, this message translates to:
  /// **'Se alcanzó el límite de consultas del servicio.'**
  String get msgIdentityQuota;

  /// No description provided for @msgIdentityNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró un {kind} con ese número.'**
  String msgIdentityNotFound(String kind);

  /// No description provided for @msgIdentityNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'La consulta automática no está configurada.'**
  String get msgIdentityNotConfigured;

  /// No description provided for @cashierDifferenceNone.
  ///
  /// In es, this message translates to:
  /// **'Diferencia: —'**
  String get cashierDifferenceNone;

  /// No description provided for @cashierEnterCountedCash.
  ///
  /// In es, this message translates to:
  /// **'Indica el efectivo contado, p. ej. 350.00.'**
  String get cashierEnterCountedCash;

  /// No description provided for @cashierChangeNone.
  ///
  /// In es, this message translates to:
  /// **'Vuelto: —'**
  String get cashierChangeNone;

  /// No description provided for @cashierEnterReceivedCash.
  ///
  /// In es, this message translates to:
  /// **'Indica el efectivo recibido, p. ej. 50.00.'**
  String get cashierEnterReceivedCash;

  /// No description provided for @barcodeInvalidRetry.
  ///
  /// In es, this message translates to:
  /// **'Código no válido, intenta de nuevo.'**
  String get barcodeInvalidRetry;

  /// No description provided for @barcodeUse.
  ///
  /// In es, this message translates to:
  /// **'Usar'**
  String get barcodeUse;

  /// No description provided for @staffEsteDocumentoYaSe.
  ///
  /// In es, this message translates to:
  /// **'Este documento ya se consultó. Los datos siguen en el formulario.'**
  String get staffEsteDocumentoYaSe;

  /// No description provided for @staffDatosCompletadosRevisalosY.
  ///
  /// In es, this message translates to:
  /// **'Datos completados. Revísalos y corrígelos si hace falta.'**
  String get staffDatosCompletadosRevisalosY;

  /// No description provided for @staffNoSePudoConsultar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo consultar. Puedes completar los datos manualmente.'**
  String get staffNoSePudoConsultar;

  /// No description provided for @staffEstadoActualizado.
  ///
  /// In es, this message translates to:
  /// **'Estado actualizado.'**
  String get staffEstadoActualizado;

  /// No description provided for @staffDatosGuardados.
  ///
  /// In es, this message translates to:
  /// **'Datos guardados.'**
  String get staffDatosGuardados;

  /// No description provided for @staffPermisoActualizado.
  ///
  /// In es, this message translates to:
  /// **'Permiso actualizado.'**
  String get staffPermisoActualizado;

  /// No description provided for @staffSeAbrioWhatsappEnvia.
  ///
  /// In es, this message translates to:
  /// **'Se abrió WhatsApp: envía el mensaje manualmente.'**
  String get staffSeAbrioWhatsappEnvia;

  /// No description provided for @staffCorreoParaCrearContrasena.
  ///
  /// In es, this message translates to:
  /// **'Correo para crear contraseña: Firebase aceptó el envío.'**
  String get staffCorreoParaCrearContrasena;

  /// No description provided for @staffNoSeConfirmoEl.
  ///
  /// In es, this message translates to:
  /// **'No se confirmó el envío del correo para crear contraseña.'**
  String get staffNoSeConfirmoEl;

  /// No description provided for @staffCorreoDeVerificacionFirebase.
  ///
  /// In es, this message translates to:
  /// **'Correo de verificación: Firebase aceptó el envío.'**
  String get staffCorreoDeVerificacionFirebase;

  /// No description provided for @staffNoSeConfirmoLa.
  ///
  /// In es, this message translates to:
  /// **'No se confirmó la verificación: el trabajador podrá reenviarla al iniciar sesión.'**
  String get staffNoSeConfirmoLa;

  /// No description provided for @reservationEligeLaMesaY.
  ///
  /// In es, this message translates to:
  /// **'Elige la mesa y la hora.'**
  String get reservationEligeLaMesaY;

  /// No description provided for @inventoryElProductoNoTiene.
  ///
  /// In es, this message translates to:
  /// **'El producto no tiene imagen. Puedes tomar una foto o guardarlo sin ella.'**
  String get inventoryElProductoNoTiene;

  /// No description provided for @inventoryLaImagenEncontradaNo.
  ///
  /// In es, this message translates to:
  /// **'La imagen encontrada no está disponible. Puedes tomar una foto o guardarlo sin ella.'**
  String get inventoryLaImagenEncontradaNo;

  /// No description provided for @inventoryNoSePudoObtener.
  ///
  /// In es, this message translates to:
  /// **'No se pudo obtener la foto. Inténtalo de nuevo.'**
  String get inventoryNoSePudoObtener;

  /// No description provided for @inventoryAunNoHayInsumos.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay insumos activos. Créalos primero en Insumos.'**
  String get inventoryAunNoHayInsumos;

  /// No description provided for @inventoryAgregaAlMenosUn.
  ///
  /// In es, this message translates to:
  /// **'Agrega al menos un insumo a la compra.'**
  String get inventoryAgregaAlMenosUn;

  /// No description provided for @attendanceSeleccionaElTrabajadorY.
  ///
  /// In es, this message translates to:
  /// **'Selecciona el trabajador y la hora de entrada.'**
  String get attendanceSeleccionaElTrabajadorY;

  /// No description provided for @commonModuloEnPreparacion.
  ///
  /// In es, this message translates to:
  /// **'Módulo en preparación.'**
  String get commonModuloEnPreparacion;

  /// No description provided for @commonTodosLosCamposSon.
  ///
  /// In es, this message translates to:
  /// **'Todos los campos son obligatorios, salvo los marcados como opcionales.'**
  String get commonTodosLosCamposSon;

  /// No description provided for @msgReportPersonalRetirado.
  ///
  /// In es, this message translates to:
  /// **'Personal retirado'**
  String get msgReportPersonalRetirado;

  /// No description provided for @msgInventorySinConexionNoSe.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: no se pudo consultar el producto. Puedes continuar manualmente.'**
  String get msgInventorySinConexionNoSe;

  /// No description provided for @msgCashierSinMesa.
  ///
  /// In es, this message translates to:
  /// **'Sin mesa'**
  String get msgCashierSinMesa;

  /// No description provided for @lookupIssueNotFound.
  ///
  /// In es, this message translates to:
  /// **'no tiene este producto'**
  String get lookupIssueNotFound;

  /// No description provided for @lookupIssueOffline.
  ///
  /// In es, this message translates to:
  /// **'sin conexión'**
  String get lookupIssueOffline;

  /// No description provided for @lookupIssueRateLimited.
  ///
  /// In es, this message translates to:
  /// **'límite de consultas alcanzado'**
  String get lookupIssueRateLimited;

  /// No description provided for @lookupIssueUnavailable.
  ///
  /// In es, this message translates to:
  /// **'no está disponible ahora'**
  String get lookupIssueUnavailable;

  /// No description provided for @lookupNoProduct.
  ///
  /// In es, this message translates to:
  /// **'No se encontró el producto. Continúa con el formulario manual.'**
  String get lookupNoProduct;

  /// No description provided for @lookupNoProductDetail.
  ///
  /// In es, this message translates to:
  /// **'No se encontró el producto ({detail}). Continúa con el formulario manual.'**
  String lookupNoProductDetail(String detail);

  /// No description provided for @stockInsufficient.
  ///
  /// In es, this message translates to:
  /// **'No hay stock suficiente: {detail}.'**
  String stockInsufficient(String detail);

  /// No description provided for @stockShortageLine.
  ///
  /// In es, this message translates to:
  /// **'«{name}» necesita {needed} {unit} y hay {stock}'**
  String stockShortageLine(
    String name,
    String needed,
    String unit,
    String stock,
  );

  /// No description provided for @emailRequestBusy.
  ///
  /// In es, this message translates to:
  /// **'Ya hay una solicitud en curso. Espera su resultado.'**
  String get emailRequestBusy;

  /// No description provided for @emailRequestCooldown.
  ///
  /// In es, this message translates to:
  /// **'Ya se solicitó hace poco. Podrás reintentar en {seconds} s.'**
  String emailRequestCooldown(int seconds);

  /// No description provided for @whatsappWelcome.
  ///
  /// In es, this message translates to:
  /// **'Hola {name}, te damos la bienvenida a La Granja Azul. Te enviamos dos correos a tu dirección registrada: uno para crear tu contraseña y otro para verificar tu correo. Complétalos (revisa también spam) y luego inicia sesión en la app con tu correo y tu nueva contraseña.'**
  String whatsappWelcome(String name);

  /// No description provided for @staffAltPhoneDifferent.
  ///
  /// In es, this message translates to:
  /// **'El celular alternativo debe ser distinto al principal.'**
  String get staffAltPhoneDifferent;

  /// No description provided for @ratesOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión con el servicio ({error})'**
  String ratesOffline(String error);

  /// No description provided for @ratesHttpStatus.
  ///
  /// In es, this message translates to:
  /// **'El servicio respondió {code}'**
  String ratesHttpStatus(int code);

  /// No description provided for @ratesInvalidResponse.
  ///
  /// In es, this message translates to:
  /// **'Respuesta no válida del servicio'**
  String get ratesInvalidResponse;

  /// No description provided for @ratesNoPenRates.
  ///
  /// In es, this message translates to:
  /// **'El servicio no devolvió tasas para PEN'**
  String get ratesNoPenRates;

  /// No description provided for @a11yLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando'**
  String get a11yLoading;

  /// No description provided for @cashierMixto.
  ///
  /// In es, this message translates to:
  /// **'Mixto'**
  String get cashierMixto;

  /// No description provided for @cashierMixtoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Mixto ({p1})'**
  String cashierMixtoDetalle(Object p1);

  /// No description provided for @cashierMetodoDePago.
  ///
  /// In es, this message translates to:
  /// **'Método de pago'**
  String get cashierMetodoDePago;

  /// No description provided for @cashierEligeUnMetodo.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos un método de pago.'**
  String get cashierEligeUnMetodo;

  /// No description provided for @cashierImporteCero.
  ///
  /// In es, this message translates to:
  /// **'Cada método debe tener un importe mayor que cero.'**
  String get cashierImporteCero;

  /// No description provided for @cashierPagoIncompleto.
  ///
  /// In es, this message translates to:
  /// **'Pago incompleto: faltan {p1}.'**
  String cashierPagoIncompleto(Object p1);

  /// No description provided for @cashierPagoExcede.
  ///
  /// In es, this message translates to:
  /// **'El pago excede el total por {p1}.'**
  String cashierPagoExcede(Object p1);

  /// No description provided for @cashierCobroEnCurso.
  ///
  /// In es, this message translates to:
  /// **'Este pedido ya se está cobrando. Espera a que termine.'**
  String get cashierCobroEnCurso;

  /// No description provided for @cashierElTotalCambio.
  ///
  /// In es, this message translates to:
  /// **'El total del pedido cambió. Vuelve a abrir el cobro.'**
  String get cashierElTotalCambio;

  /// No description provided for @cashierMixtoMinimoDos.
  ///
  /// In es, this message translates to:
  /// **'Un pago mixto necesita al menos dos métodos.'**
  String get cashierMixtoMinimoDos;

  /// No description provided for @cashierImporteInvalido.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un importe válido (sin negativos ni vacíos) en cada método.'**
  String get cashierImporteInvalido;

  /// No description provided for @cashierPagoCompleto.
  ///
  /// In es, this message translates to:
  /// **'Pago completo'**
  String get cashierPagoCompleto;

  /// No description provided for @cashierExcede.
  ///
  /// In es, this message translates to:
  /// **'Excede {p1}'**
  String cashierExcede(Object p1);

  /// No description provided for @cashierImporteS.
  ///
  /// In es, this message translates to:
  /// **'Importe (S/)'**
  String get cashierImporteS;

  /// No description provided for @cashierCompletarImporte.
  ///
  /// In es, this message translates to:
  /// **'Completar con lo que falta'**
  String get cashierCompletarImporte;

  /// No description provided for @cashierQuitarMetodo.
  ///
  /// In es, this message translates to:
  /// **'Quitar método'**
  String get cashierQuitarMetodo;

  /// No description provided for @cashierAgregarMetodo.
  ///
  /// In es, this message translates to:
  /// **'Agregar método'**
  String get cashierAgregarMetodo;

  /// No description provided for @cashierAsignado.
  ///
  /// In es, this message translates to:
  /// **'Asignado: {p1}'**
  String cashierAsignado(Object p1);

  /// No description provided for @cashierEfectivoRecibidoOpcional.
  ///
  /// In es, this message translates to:
  /// **'Efectivo recibido (S/, opcional)'**
  String get cashierEfectivoRecibidoOpcional;

  /// No description provided for @cashierEfectivoRecibidoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Si el cliente entrega más efectivo, se calcula el vuelto. Vacío = justo.'**
  String get cashierEfectivoRecibidoAyuda;

  /// No description provided for @cashierOperaciones.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 operación} other{{count} operaciones}}'**
  String cashierOperaciones(int count);

  /// No description provided for @cashierOperacionesMixtas.
  ///
  /// In es, this message translates to:
  /// **'operaciones mixtas'**
  String get cashierOperacionesMixtas;

  /// No description provided for @receiptBoleta.
  ///
  /// In es, this message translates to:
  /// **'Boleta'**
  String get receiptBoleta;

  /// No description provided for @receiptFactura.
  ///
  /// In es, this message translates to:
  /// **'Factura'**
  String get receiptFactura;

  /// No description provided for @receiptPendienteEmision.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de emisión'**
  String get receiptPendienteEmision;

  /// No description provided for @receiptSinNombre.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre'**
  String get receiptSinNombre;

  /// No description provided for @receiptComprobante.
  ///
  /// In es, this message translates to:
  /// **'Comprobante'**
  String get receiptComprobante;

  /// No description provided for @receiptSinComprobante.
  ///
  /// In es, this message translates to:
  /// **'Sin comprobante'**
  String get receiptSinComprobante;

  /// No description provided for @receiptDniOpcional.
  ///
  /// In es, this message translates to:
  /// **'DNI del cliente (opcional)'**
  String get receiptDniOpcional;

  /// No description provided for @receiptNombreOpcional.
  ///
  /// In es, this message translates to:
  /// **'Nombre del cliente (opcional)'**
  String get receiptNombreOpcional;

  /// No description provided for @receiptRuc.
  ///
  /// In es, this message translates to:
  /// **'RUC'**
  String get receiptRuc;

  /// No description provided for @receiptRazonSocial.
  ///
  /// In es, this message translates to:
  /// **'Razón social'**
  String get receiptRazonSocial;

  /// No description provided for @receiptDireccionFiscal.
  ///
  /// In es, this message translates to:
  /// **'Dirección fiscal'**
  String get receiptDireccionFiscal;

  /// No description provided for @receiptDniInvalido.
  ///
  /// In es, this message translates to:
  /// **'El DNI debe tener 8 dígitos.'**
  String get receiptDniInvalido;

  /// No description provided for @receiptRucObligatorio.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el RUC.'**
  String get receiptRucObligatorio;

  /// No description provided for @receiptRucInvalido.
  ///
  /// In es, this message translates to:
  /// **'RUC no válido: 11 dígitos, prefijo 10, 15, 16, 17 o 20 y dígito verificador correcto.'**
  String get receiptRucInvalido;

  /// No description provided for @receiptRazonObligatoria.
  ///
  /// In es, this message translates to:
  /// **'Ingresa la razón social (mínimo 3 caracteres).'**
  String get receiptRazonObligatoria;

  /// No description provided for @receiptDireccionObligatoria.
  ///
  /// In es, this message translates to:
  /// **'Ingresa la dirección fiscal (mínimo 5 caracteres).'**
  String get receiptDireccionObligatoria;

  /// No description provided for @receiptTextoLargo.
  ///
  /// In es, this message translates to:
  /// **'Máximo {max} caracteres.'**
  String receiptTextoLargo(int max);

  /// No description provided for @receiptAvisoPendiente.
  ///
  /// In es, this message translates to:
  /// **'Solo se registra la solicitud. Este sistema aún no emite comprobantes electrónicos: queda pendiente de emisión.'**
  String get receiptAvisoPendiente;

  /// No description provided for @receiptSolicitudRegistrada.
  ///
  /// In es, this message translates to:
  /// **'{p1} solicitada (pendiente de emisión).'**
  String receiptSolicitudRegistrada(Object p1);

  /// No description provided for @receiptPendientesDeEmision.
  ///
  /// In es, this message translates to:
  /// **'Comprobantes pendientes'**
  String get receiptPendientesDeEmision;

  /// No description provided for @receiptNoEmitidosAun.
  ///
  /// In es, this message translates to:
  /// **'Aún no se emiten electrónicamente'**
  String get receiptNoEmitidosAun;

  /// No description provided for @reportOperacionesMixtas.
  ///
  /// In es, this message translates to:
  /// **'Operaciones mixtas: {count} · {total} (ya repartidas por método)'**
  String reportOperacionesMixtas(int count, Object total);

  /// No description provided for @reportMixtasYaRepartidas.
  ///
  /// In es, this message translates to:
  /// **'Los pagos mixtos no suman un ingreso adicional: cada importe está en su método.'**
  String get reportMixtasYaRepartidas;

  /// No description provided for @reportDesglosePagosMixtos.
  ///
  /// In es, this message translates to:
  /// **'Desglose de pagos mixtos'**
  String get reportDesglosePagosMixtos;

  /// No description provided for @reportComprobantesSolicitados.
  ///
  /// In es, this message translates to:
  /// **'Comprobantes solicitados'**
  String get reportComprobantesSolicitados;

  /// No description provided for @reportSinComprobantes.
  ///
  /// In es, this message translates to:
  /// **'Ningún cliente solicitó comprobante en este periodo.'**
  String get reportSinComprobantes;

  /// No description provided for @reportComprobantesResumen.
  ///
  /// In es, this message translates to:
  /// **'Boletas: {boletas} · Facturas: {facturas} (todas pendientes de emisión)'**
  String reportComprobantesResumen(int boletas, int facturas);

  /// No description provided for @utensilCodigoDuplicado.
  ///
  /// In es, this message translates to:
  /// **'Ese código de barras ya pertenece a otro utensilio.'**
  String get utensilCodigoDuplicado;

  /// No description provided for @utensilCodigoBarras.
  ///
  /// In es, this message translates to:
  /// **'Código de barras (opcional)'**
  String get utensilCodigoBarras;

  /// No description provided for @utensilEscanearCodigo.
  ///
  /// In es, this message translates to:
  /// **'Escanear código'**
  String get utensilEscanearCodigo;

  /// No description provided for @utensilBuscarHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre o código de barras'**
  String get utensilBuscarHint;

  /// No description provided for @utensilCodigoNoEncontrado.
  ///
  /// In es, this message translates to:
  /// **'Ningún utensilio tiene el código {p1}.'**
  String utensilCodigoNoEncontrado(Object p1);

  /// No description provided for @utensilCodigoEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Código: {p1}'**
  String utensilCodigoEtiqueta(Object p1);

  /// No description provided for @utensilCodigoAyuda.
  ///
  /// In es, this message translates to:
  /// **'GTIN-13, EAN-8 o UPC. Escanéalo con la cámara o escríbelo.'**
  String get utensilCodigoAyuda;

  /// No description provided for @businessTitulo.
  ///
  /// In es, this message translates to:
  /// **'Información comercial de La Granja Azul'**
  String get businessTitulo;

  /// No description provided for @businessSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Se muestra automáticamente en la web pública (pie de página y «Quiénes somos»). Los campos vacíos no se muestran. El nombre y la identidad visual son fijos.'**
  String get businessSubtitulo;

  /// No description provided for @businessSoloDueno.
  ///
  /// In es, this message translates to:
  /// **'Solo el Superadministrador puede editar la información comercial.'**
  String get businessSoloDueno;

  /// No description provided for @businessTelefonoInvalido.
  ///
  /// In es, this message translates to:
  /// **'Teléfono no válido: usa de 6 a 15 dígitos (puede llevar +, espacios, guiones o paréntesis).'**
  String get businessTelefonoInvalido;

  /// No description provided for @businessWhatsappInvalido.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp no válido: un celular peruano de 9 dígitos (9xx xxx xxx) o un número internacional con +.'**
  String get businessWhatsappInvalido;

  /// No description provided for @businessEnlaceInvalido.
  ///
  /// In es, this message translates to:
  /// **'El enlace de {p1} no es válido: debe ser https:// y del sitio de esa red.'**
  String businessEnlaceInvalido(Object p1);

  /// No description provided for @businessLogo.
  ///
  /// In es, this message translates to:
  /// **'Logotipo'**
  String get businessLogo;

  /// No description provided for @businessLogoAyuda.
  ///
  /// In es, this message translates to:
  /// **'PNG o JPG. Se reduce a un JPEG de hasta 100 KB y se guarda en Firestore (no usa Firebase Storage).'**
  String get businessLogoAyuda;

  /// No description provided for @businessCambiarLogo.
  ///
  /// In es, this message translates to:
  /// **'Elegir logotipo'**
  String get businessCambiarLogo;

  /// No description provided for @businessQuitarLogo.
  ///
  /// In es, this message translates to:
  /// **'Quitar logotipo'**
  String get businessQuitarLogo;

  /// No description provided for @businessDatosLegales.
  ///
  /// In es, this message translates to:
  /// **'Datos legales y descripción'**
  String get businessDatosLegales;

  /// No description provided for @businessDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Descripción del restaurante'**
  String get businessDescripcion;

  /// No description provided for @businessContacto.
  ///
  /// In es, this message translates to:
  /// **'Contacto y horarios'**
  String get businessContacto;

  /// No description provided for @businessDireccion.
  ///
  /// In es, this message translates to:
  /// **'Dirección del establecimiento'**
  String get businessDireccion;

  /// No description provided for @businessTelefono.
  ///
  /// In es, this message translates to:
  /// **'Teléfono de contacto'**
  String get businessTelefono;

  /// No description provided for @businessWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp'**
  String get businessWhatsapp;

  /// No description provided for @businessWhatsappAyuda.
  ///
  /// In es, this message translates to:
  /// **'Ej.: 987 654 321 o +51 987 654 321'**
  String get businessWhatsappAyuda;

  /// No description provided for @businessCorreo.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get businessCorreo;

  /// No description provided for @businessHorarios.
  ///
  /// In es, this message translates to:
  /// **'Horarios de atención'**
  String get businessHorarios;

  /// No description provided for @businessHorariosAyuda.
  ///
  /// In es, this message translates to:
  /// **'Texto libre, p. ej. una línea por día o rango.'**
  String get businessHorariosAyuda;

  /// No description provided for @businessRedes.
  ///
  /// In es, this message translates to:
  /// **'Redes sociales'**
  String get businessRedes;

  /// No description provided for @businessRedesAyuda.
  ///
  /// In es, this message translates to:
  /// **'Enlaces completos (https://…). Déjalos vacíos si no existen.'**
  String get businessRedesAyuda;

  /// No description provided for @businessQuienesSomos.
  ///
  /// In es, this message translates to:
  /// **'Página «Quiénes somos»'**
  String get businessQuienesSomos;

  /// No description provided for @businessQuienesSomosAyuda.
  ///
  /// In es, this message translates to:
  /// **'Opcional. Si lo dejas vacío, la página solo muestra la información disponible: no se inventa nada.'**
  String get businessQuienesSomosAyuda;

  /// No description provided for @businessGuardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar información comercial'**
  String get businessGuardar;

  /// No description provided for @businessGuardando.
  ///
  /// In es, this message translates to:
  /// **'Guardando…'**
  String get businessGuardando;

  /// No description provided for @businessGuardado.
  ///
  /// In es, this message translates to:
  /// **'Información comercial guardada. La web pública se actualiza sola.'**
  String get businessGuardado;

  /// No description provided for @publicHistoria.
  ///
  /// In es, this message translates to:
  /// **'Nuestra historia'**
  String get publicHistoria;

  /// No description provided for @publicMision.
  ///
  /// In es, this message translates to:
  /// **'Misión'**
  String get publicMision;

  /// No description provided for @publicVision.
  ///
  /// In es, this message translates to:
  /// **'Visión'**
  String get publicVision;

  /// No description provided for @publicQuienesSomos.
  ///
  /// In es, this message translates to:
  /// **'Quiénes somos'**
  String get publicQuienesSomos;

  /// No description provided for @publicCartaDigital.
  ///
  /// In es, this message translates to:
  /// **'Carta digital'**
  String get publicCartaDigital;

  /// No description provided for @publicContacto.
  ///
  /// In es, this message translates to:
  /// **'Contacto'**
  String get publicContacto;

  /// No description provided for @publicHorarios.
  ///
  /// In es, this message translates to:
  /// **'Horarios de atención'**
  String get publicHorarios;

  /// No description provided for @publicSiguenos.
  ///
  /// In es, this message translates to:
  /// **'Síguenos'**
  String get publicSiguenos;

  /// No description provided for @publicExplora.
  ///
  /// In es, this message translates to:
  /// **'Explora'**
  String get publicExplora;

  /// No description provided for @publicSobreNosotros.
  ///
  /// In es, this message translates to:
  /// **'Sobre nosotros'**
  String get publicSobreNosotros;

  /// No description provided for @publicEscribenosWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Escríbenos por WhatsApp'**
  String get publicEscribenosWhatsapp;

  /// No description provided for @publicRucLinea.
  ///
  /// In es, this message translates to:
  /// **'RUC {p1}'**
  String publicRucLinea(Object p1);

  /// No description provided for @publicSinInformacion.
  ///
  /// In es, this message translates to:
  /// **'La información de La Granja Azul aún no está disponible.'**
  String get publicSinInformacion;

  /// No description provided for @dashRefrescar.
  ///
  /// In es, this message translates to:
  /// **'Actualizar datos'**
  String get dashRefrescar;

  /// No description provided for @dashVentasHoy.
  ///
  /// In es, this message translates to:
  /// **'Ventas de hoy'**
  String get dashVentasHoy;

  /// No description provided for @dashVsAyer.
  ///
  /// In es, this message translates to:
  /// **'{p1} vs ayer'**
  String dashVsAyer(Object p1);

  /// No description provided for @dashVentas7Dias.
  ///
  /// In es, this message translates to:
  /// **'Ventas de los últimos 7 días'**
  String get dashVentas7Dias;

  /// No description provided for @dashPedidosPorHora.
  ///
  /// In es, this message translates to:
  /// **'Pedidos por hora (hoy)'**
  String get dashPedidosPorHora;

  /// No description provided for @dashPedidosPorEstado.
  ///
  /// In es, this message translates to:
  /// **'Pedidos por estado (7 días)'**
  String get dashPedidosPorEstado;

  /// No description provided for @dashTopProductos.
  ///
  /// In es, this message translates to:
  /// **'Productos más vendidos de la semana'**
  String get dashTopProductos;

  /// No description provided for @dashSinVentasSemana.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay ventas registradas esta semana'**
  String get dashSinVentasSemana;

  /// No description provided for @dashSinPedidosHoy.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay pedidos hoy'**
  String get dashSinPedidosHoy;

  /// No description provided for @dashSinPedidosSemana.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay pedidos en los últimos 7 días'**
  String get dashSinPedidosSemana;

  /// No description provided for @dashSinProductos.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay productos vendidos esta semana'**
  String get dashSinProductos;

  /// No description provided for @dashUnidades.
  ///
  /// In es, this message translates to:
  /// **'{p1} uds.'**
  String dashUnidades(Object p1);

  /// No description provided for @dashPedidosN.
  ///
  /// In es, this message translates to:
  /// **'{p1} pedidos'**
  String dashPedidosN(Object p1);

  /// No description provided for @dashErrorCarga.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los datos. Pulsa «Actualizar datos» para reintentar.'**
  String get dashErrorCarga;

  /// No description provided for @dashTruncado.
  ///
  /// In es, this message translates to:
  /// **'Según los {p1} pedidos cobrados más recientes.'**
  String dashTruncado(Object p1);

  /// No description provided for @dashTotalSemana.
  ///
  /// In es, this message translates to:
  /// **'Total de la semana: {p1}'**
  String dashTotalSemana(Object p1);

  /// No description provided for @dashTotalPedidos.
  ///
  /// In es, this message translates to:
  /// **'pedidos'**
  String get dashTotalPedidos;

  /// No description provided for @pagingMostrando.
  ///
  /// In es, this message translates to:
  /// **'Mostrando {p1}-{p2} de {p3}'**
  String pagingMostrando(Object p1, Object p2, Object p3);

  /// No description provided for @pagingAnterior.
  ///
  /// In es, this message translates to:
  /// **'Página anterior'**
  String get pagingAnterior;

  /// No description provided for @pagingSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Página siguiente'**
  String get pagingSiguiente;

  /// No description provided for @pagingPagina.
  ///
  /// In es, this message translates to:
  /// **'Página {p1}'**
  String pagingPagina(Object p1);

  /// No description provided for @pagingLimpiarBusqueda.
  ///
  /// In es, this message translates to:
  /// **'Borrar búsqueda'**
  String get pagingLimpiarBusqueda;

  /// No description provided for @dishSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar platos por nombre'**
  String get dishSearchHint;

  /// No description provided for @dishSearchNoResults.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron platos para \'{p1}\''**
  String dishSearchNoResults(Object p1);

  /// No description provided for @menuFiltroCategoria.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get menuFiltroCategoria;

  /// No description provided for @menuTodasLasCategorias.
  ///
  /// In es, this message translates to:
  /// **'Todas las categorías'**
  String get menuTodasLasCategorias;

  /// No description provided for @menuSinPlatosEnCategoria.
  ///
  /// In es, this message translates to:
  /// **'Esta categoría aún no tiene platos.'**
  String get menuSinPlatosEnCategoria;

  /// No description provided for @recipesFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get recipesFilterAll;

  /// No description provided for @recipesFilterWith.
  ///
  /// In es, this message translates to:
  /// **'Con receta'**
  String get recipesFilterWith;

  /// No description provided for @recipesFilterWithout.
  ///
  /// In es, this message translates to:
  /// **'Sin receta'**
  String get recipesFilterWithout;

  /// No description provided for @recipesNingunPlato.
  ///
  /// In es, this message translates to:
  /// **'Ningún plato coincide con el filtro.'**
  String get recipesNingunPlato;

  /// No description provided for @removalEliminar.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get removalEliminar;

  /// No description provided for @removalSoloAdmin.
  ///
  /// In es, this message translates to:
  /// **'Solo el Administrador o el Superadministrador pueden eliminar registros.'**
  String get removalSoloAdmin;

  /// No description provided for @removalConfirmTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{p1}»?'**
  String removalConfirmTitulo(Object p1);

  /// No description provided for @removalConfirmMensaje.
  ///
  /// In es, this message translates to:
  /// **'Si el registro no tiene historial se borra definitivamente. Si lo tiene (pedidos, movimientos o compras), se oculta de las listas pero su historial se conserva. Quedará registrado en la auditoría.'**
  String get removalConfirmMensaje;

  /// No description provided for @removalEliminado.
  ///
  /// In es, this message translates to:
  /// **'«{p1}» eliminado.'**
  String removalEliminado(Object p1);

  /// No description provided for @removalEliminadoConHistorial.
  ///
  /// In es, this message translates to:
  /// **'«{p1}» eliminado. Se conserva su historial.'**
  String removalEliminadoConHistorial(Object p1);

  /// No description provided for @removalCategoriaConPlatos.
  ///
  /// In es, this message translates to:
  /// **'No se puede eliminar la categoría «{p1}»: tiene {p2} platos. Elimina o cambia de categoría esos platos primero.'**
  String removalCategoriaConPlatos(Object p1, Object p2);

  /// No description provided for @removalMesaOcupada.
  ///
  /// In es, this message translates to:
  /// **'La mesa {p1} tiene un pedido activo: no se puede eliminar.'**
  String removalMesaOcupada(Object p1);

  /// No description provided for @removalMesaUnida.
  ///
  /// In es, this message translates to:
  /// **'La mesa {p1} está unida a otras: sepárala antes de eliminarla.'**
  String removalMesaUnida(Object p1);

  /// No description provided for @cashierAgregarPropina.
  ///
  /// In es, this message translates to:
  /// **'Agregar propina'**
  String get cashierAgregarPropina;

  /// No description provided for @cashierMontoPropinaS.
  ///
  /// In es, this message translates to:
  /// **'Monto de propina (S/)'**
  String get cashierMontoPropinaS;

  /// No description provided for @cashierMetodoPropina.
  ///
  /// In es, this message translates to:
  /// **'Método de la propina'**
  String get cashierMetodoPropina;

  /// No description provided for @cashierTotalConsumo.
  ///
  /// In es, this message translates to:
  /// **'Total consumo'**
  String get cashierTotalConsumo;

  /// No description provided for @cashierPropina.
  ///
  /// In es, this message translates to:
  /// **'Propina'**
  String get cashierPropina;

  /// No description provided for @cashierTotalARecibir.
  ///
  /// In es, this message translates to:
  /// **'Total a recibir'**
  String get cashierTotalARecibir;

  /// No description provided for @cashierPropinaInvalida.
  ///
  /// In es, this message translates to:
  /// **'La propina debe ser mayor que 0, con máximo 2 decimales y hasta S/ 100,000.00.'**
  String get cashierPropinaInvalida;

  /// No description provided for @cashierPropinaMetodo.
  ///
  /// In es, this message translates to:
  /// **'La propina solo puede ser en efectivo, Yape o Plin.'**
  String get cashierPropinaMetodo;

  /// No description provided for @cashierPropinaNoEsVenta.
  ///
  /// In es, this message translates to:
  /// **'La propina no es venta: no va en el comprobante ni en el total del pedido.'**
  String get cashierPropinaNoEsVenta;

  /// No description provided for @cashierPropinasEn.
  ///
  /// In es, this message translates to:
  /// **'Propinas en {p1}'**
  String cashierPropinasEn(Object p1);

  /// No description provided for @cashierPropinasCierreNota.
  ///
  /// In es, this message translates to:
  /// **'Las propinas no son ventas. La de efectivo suma al efectivo esperado del cajón; Yape y Plin no pasan por el cajón.'**
  String get cashierPropinasCierreNota;

  /// No description provided for @cashierPropinasCaja.
  ///
  /// In es, this message translates to:
  /// **'Propinas · {p1}'**
  String cashierPropinasCaja(Object p1);

  /// No description provided for @reportPropinas.
  ///
  /// In es, this message translates to:
  /// **'Propinas'**
  String get reportPropinas;

  /// No description provided for @reportPropinasTotal.
  ///
  /// In es, this message translates to:
  /// **'Total de propinas: {total} · {ops}'**
  String reportPropinasTotal(Object total, Object ops);

  /// No description provided for @reportPropinasPorMetodo.
  ///
  /// In es, this message translates to:
  /// **'Por método'**
  String get reportPropinasPorMetodo;

  /// No description provided for @reportPropinasPorMesero.
  ///
  /// In es, this message translates to:
  /// **'Por mesero'**
  String get reportPropinasPorMesero;

  /// No description provided for @reportSinPropinas.
  ///
  /// In es, this message translates to:
  /// **'No se registraron propinas en este periodo.'**
  String get reportSinPropinas;

  /// No description provided for @reportPropinasNota.
  ///
  /// In es, this message translates to:
  /// **'Las propinas no suman en el total vendido, el ticket promedio ni el desglose por método de pago.'**
  String get reportPropinasNota;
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
