// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonBack => 'Volver';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navWaiter => 'Mesero';

  @override
  String get navKitchen => 'Cocina';

  @override
  String get navCashier => 'Caja';

  @override
  String get navSupplies => 'Insumos';

  @override
  String get navPurchasing => 'Compras';

  @override
  String get navUtensils => 'Utensilios';

  @override
  String get navUsers => 'Usuarios';

  @override
  String get navRoles => 'Roles y permisos';

  @override
  String get navTables => 'Mesas';

  @override
  String get navMenuAdmin => 'Carta';

  @override
  String get navOrders => 'Pedidos';

  @override
  String get navReservations => 'Reservaciones';

  @override
  String get navReports => 'Reportes';

  @override
  String get navAttendanceAdmin => 'Asistencia';

  @override
  String get navAttendanceMap => 'Mapa de asistencia';

  @override
  String get navMyAttendance => 'Mi asistencia';

  @override
  String get navGenerateQr => 'Generar QR';

  @override
  String get navScanQr => 'Escanear asistencia';

  @override
  String get navRestrictions => 'Restricciones';

  @override
  String get navAudit => 'Auditoría';

  @override
  String get navSettings => 'Configuración';

  @override
  String get roleSuperadmin => 'Superadministrador';

  @override
  String get roleAdmin => 'Administrador';

  @override
  String get roleMesero => 'Mesero';

  @override
  String get roleCocina => 'Cocina';

  @override
  String get roleCajero => 'Cajero';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginSubtitle => 'Ingresa con tu cuenta del personal.';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get emailHint => 'correo@ejemplo.com';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get passwordHint => 'Ingrese su contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get loginButton => 'Ingresar';

  @override
  String get forgotPasswordLink => '¿Olvidaste tu contraseña?';

  @override
  String get forgotSentTitle => 'Revisa tu correo';

  @override
  String get forgotSentSubtitle => 'Solicitud enviada.';

  @override
  String get forgotSentBody =>
      'Firebase aceptó la solicitud. Si el correo está registrado, recibirás el enlace para definir tu contraseña en unos minutos (revisa también spam).';

  @override
  String get backToLogin => 'Volver al inicio de sesión';

  @override
  String get forgotTitle => 'Recuperar contraseña';

  @override
  String get forgotSubtitle =>
      'Te enviaremos un enlace para definir una nueva.';

  @override
  String get sendLink => 'Enviar enlace';

  @override
  String get verifyTitle => 'Verifica tu correo';

  @override
  String verifyBody(String email) {
    return 'Para entrar necesitas verificar $email. Abre el enlace que te enviamos (revisa también spam) y luego pulsa «Ya verifiqué».';
  }

  @override
  String get verifyDone => 'Ya verifiqué';

  @override
  String get verifyNotYet =>
      'Aún no aparece verificado. Abre el enlace del correo.';

  @override
  String get verifyResend => 'Reenviar correo de verificación';

  @override
  String get verifyResendPassword => 'Reenviar enlace de contraseña';

  @override
  String get accessNoProfile =>
      'Tu cuenta no tiene un perfil asignado. Contacta al administrador.';

  @override
  String get accessInactive =>
      'Tu cuenta está desactivada. Contacta al administrador.';

  @override
  String get accessNoSection => 'No tienes acceso a esta sección.';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsSubtitle =>
      'Preferencias personales de tu cuenta. No afectan a otros usuarios ni a los datos del restaurante.';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsAppearanceHint =>
      'Elige cómo se ve la aplicación en este dispositivo y en tus próximos inicios de sesión.';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Automático';

  @override
  String get themeSystemHint => 'Sigue el modo del dispositivo';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageHint =>
      'Idioma de la interfaz. Los nombres y datos registrados no se traducen.';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get settingsCountryCurrency => 'País y moneda';

  @override
  String get settingsCountryCurrencyHint =>
      'La moneda cambia solo la presentación de los importes: los precios guardados siguen en soles (S/).';

  @override
  String get settingsCountry => 'País';

  @override
  String get settingsCurrency => 'Moneda de visualización';

  @override
  String get countryPe => 'Perú';

  @override
  String get countryUs => 'Estados Unidos';

  @override
  String get countryEu => 'Zona euro';

  @override
  String get currencyPen => 'Sol peruano (S/)';

  @override
  String get currencyUsd => 'Dólar estadounidense (\$)';

  @override
  String get currencyEur => 'Euro (€)';

  @override
  String settingsSuggestion(String language, String country, String currency) {
    return 'Sugerido por tu dispositivo: $language, $country, $currency.';
  }

  @override
  String get settingsUseSuggestion => 'Usar sugerencia';

  @override
  String get settingsApproxNote =>
      'Con una moneda distinta al sol, los importes muestran el valor original en S/ y, entre paréntesis, un equivalente aproximado e informativo.';

  @override
  String get settingsSave => 'Guardar cambios';

  @override
  String get settingsSaved => 'Preferencias guardadas.';

  @override
  String settingsSavedLocalOnly(String error) {
    return 'Se aplicaron en este dispositivo, pero no se pudieron sincronizar: $error';
  }

  @override
  String get settingsUnsaved => 'Tienes cambios sin guardar.';

  @override
  String get settingsDiscard => 'Descartar';

  @override
  String get ratesTitle => 'Tipos de cambio';

  @override
  String get ratesHint =>
      'Valores de referencia de Frankfurter (frankfurter.dev), de uso gratuito y sin clave. Son solo informativos: no modifican precios ni registros.';

  @override
  String get ratesRefresh => 'Actualizar';

  @override
  String get ratesLoading => 'Consultando tipos de cambio…';

  @override
  String ratesOneUnit(String from) {
    return '1 $from equivale a';
  }

  @override
  String ratesAsOf(String date) {
    return 'Tasa del $date';
  }

  @override
  String ratesCheckedAt(String date) {
    return 'Consultado el $date';
  }

  @override
  String get ratesStale =>
      'No se pudo actualizar. Se muestra el último dato disponible.';

  @override
  String get ratesUnavailable =>
      'Los tipos de cambio no están disponibles por ahora y no hay un dato guardado. La aplicación sigue funcionando con normalidad.';

  @override
  String get ratesUnavailableOffline =>
      'Sin conexión o el servicio no responde.';
}
