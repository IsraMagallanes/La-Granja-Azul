import 'package:flutter/widgets.dart';

import '../../features/roles/models/user_role.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/generated/app_localizations_es.dart';
import '../routing/app_routes.dart';

export '../../l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  /// Textos del idioma activo. Sin localizaciones en el árbol (p. ej. un widget
  /// de prueba aislado) se usa el español, el idioma de origen de la app.
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      AppLocalizationsEs();
}

extension AppRouteL10n on AppRoute {
  /// Nombre de la ruta en el idioma activo (solo rutas del personal).
  String localizedLabel(AppLocalizations l) => switch (this) {
    AppRoute.dashboard => l.navDashboard,
    AppRoute.waiter => l.navWaiter,
    AppRoute.kitchen => l.navKitchen,
    AppRoute.cashier => l.navCashier,
    AppRoute.supplies => l.navSupplies,
    AppRoute.purchasing => l.navPurchasing,
    AppRoute.utensils => l.navUtensils,
    AppRoute.users => l.navUsers,
    AppRoute.roles => l.navRoles,
    AppRoute.tables => l.navTables,
    AppRoute.menuAdmin => l.navMenuAdmin,
    AppRoute.orders => l.navOrders,
    AppRoute.reservations => l.navReservations,
    AppRoute.reports => l.navReports,
    AppRoute.attendanceAdmin => l.navAttendanceAdmin,
    AppRoute.attendanceMap => l.navAttendanceMap,
    AppRoute.myAttendance => l.navMyAttendance,
    AppRoute.generateQr => l.navGenerateQr,
    AppRoute.scanQr => l.navScanQr,
    AppRoute.restrictions => l.navRestrictions,
    AppRoute.audit => l.navAudit,
    AppRoute.settings => l.navSettings,
    _ => label ?? '',
  };
}

extension UserRoleL10n on UserRole {
  String localizedLabel(AppLocalizations l) => switch (this) {
    UserRole.superadmin => l.roleSuperadmin,
    UserRole.admin => l.roleAdmin,
    UserRole.mesero => l.roleMesero,
    UserRole.cocina => l.roleCocina,
    UserRole.cajero => l.roleCajero,
  };
}
