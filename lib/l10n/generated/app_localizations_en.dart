// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonBack => 'Back';

  @override
  String get signOut => 'Sign out';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navWaiter => 'Waiter';

  @override
  String get navKitchen => 'Kitchen';

  @override
  String get navCashier => 'Cashier';

  @override
  String get navSupplies => 'Supplies';

  @override
  String get navPurchasing => 'Purchasing';

  @override
  String get navUtensils => 'Utensils';

  @override
  String get navUsers => 'Users';

  @override
  String get navRoles => 'Roles & permissions';

  @override
  String get navTables => 'Tables';

  @override
  String get navMenuAdmin => 'Menu';

  @override
  String get navOrders => 'Orders';

  @override
  String get navReservations => 'Reservations';

  @override
  String get navReports => 'Reports';

  @override
  String get navAttendanceAdmin => 'Attendance';

  @override
  String get navAttendanceMap => 'Attendance map';

  @override
  String get navMyAttendance => 'My attendance';

  @override
  String get navGenerateQr => 'Generate QR';

  @override
  String get navScanQr => 'Scan attendance';

  @override
  String get navRestrictions => 'Restrictions';

  @override
  String get navAudit => 'Audit';

  @override
  String get navSettings => 'Settings';

  @override
  String get roleSuperadmin => 'Super administrator';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleMesero => 'Waiter';

  @override
  String get roleCocina => 'Kitchen';

  @override
  String get roleCajero => 'Cashier';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Sign in with your staff account.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'email@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get forgotPasswordLink => 'Forgot your password?';

  @override
  String get forgotSentTitle => 'Check your email';

  @override
  String get forgotSentSubtitle => 'Request sent.';

  @override
  String get forgotSentBody =>
      'Firebase accepted the request. If the email is registered, you will receive the link to set your password within a few minutes (check spam too).';

  @override
  String get backToLogin => 'Back to sign in';

  @override
  String get forgotTitle => 'Reset password';

  @override
  String get forgotSubtitle => 'We will send you a link to set a new one.';

  @override
  String get sendLink => 'Send link';

  @override
  String get verifyTitle => 'Verify your email';

  @override
  String verifyBody(String email) {
    return 'To sign in you need to verify $email. Open the link we sent you (check spam too) and then tap “I verified”.';
  }

  @override
  String get verifyDone => 'I verified';

  @override
  String get verifyNotYet =>
      'It does not appear as verified yet. Open the link in the email.';

  @override
  String get verifyResend => 'Resend verification email';

  @override
  String get verifyResendPassword => 'Resend password link';

  @override
  String get accessNoProfile =>
      'Your account has no assigned profile. Contact the administrator.';

  @override
  String get accessInactive =>
      'Your account is deactivated. Contact the administrator.';

  @override
  String get accessNoSection => 'You do not have access to this section.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle =>
      'Personal preferences for your account. They do not affect other users or the restaurant data.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAppearanceHint =>
      'Choose how the app looks on this device and in your next sign-ins.';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeSystemHint => 'Follows the device mode';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageHint =>
      'Interface language. Names and recorded data are not translated.';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get settingsCountryCurrency => 'Country and currency';

  @override
  String get settingsCountryCurrencyHint =>
      'Currency only changes how amounts are presented: stored prices remain in soles (S/).';

  @override
  String get settingsCountry => 'Country';

  @override
  String get settingsCurrency => 'Display currency';

  @override
  String get countryPe => 'Peru';

  @override
  String get countryUs => 'United States';

  @override
  String get countryEu => 'Eurozone';

  @override
  String get currencyPen => 'Peruvian sol (S/)';

  @override
  String get currencyUsd => 'US dollar (\$)';

  @override
  String get currencyEur => 'Euro (€)';

  @override
  String settingsSuggestion(String language, String country, String currency) {
    return 'Suggested by your device: $language, $country, $currency.';
  }

  @override
  String get settingsUseSuggestion => 'Use suggestion';

  @override
  String get settingsApproxNote =>
      'With a currency other than the sol, amounts show the original value in S/ and, in parentheses, an approximate, informational equivalent.';

  @override
  String get settingsSave => 'Save changes';

  @override
  String get settingsSaved => 'Preferences saved.';

  @override
  String settingsSavedLocalOnly(String error) {
    return 'Applied on this device, but they could not be synced: $error';
  }

  @override
  String get settingsUnsaved => 'You have unsaved changes.';

  @override
  String get settingsDiscard => 'Discard';

  @override
  String get ratesTitle => 'Exchange rates';

  @override
  String get ratesHint =>
      'Reference values from Frankfurter (frankfurter.dev), free to use and keyless. They are informational only: they do not change prices or records.';

  @override
  String get ratesRefresh => 'Refresh';

  @override
  String get ratesLoading => 'Fetching exchange rates…';

  @override
  String ratesOneUnit(String from) {
    return '1 $from equals';
  }

  @override
  String ratesAsOf(String date) {
    return 'Rate of $date';
  }

  @override
  String ratesCheckedAt(String date) {
    return 'Checked on $date';
  }

  @override
  String get ratesStale =>
      'Could not refresh. Showing the last available data.';

  @override
  String get ratesUnavailable =>
      'Exchange rates are not available right now and there is no saved data. The app keeps working normally.';

  @override
  String get ratesUnavailableOffline =>
      'Offline or the service is not responding.';
}
