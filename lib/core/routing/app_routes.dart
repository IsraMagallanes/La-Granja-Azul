import 'package:flutter/material.dart';

import '../../features/roles/models/permission.dart';

/// Catálogo único de rutas. Las rutas de personal declaran el permiso que las
/// protege; el orden define la ruta de inicio de cada rol (la primera
/// accesible).
enum AppRoute {
  // Públicas y de autenticación.
  loading('/cargando'),
  publicMenu('/carta'),
  about('/quienes-somos'),
  login('/login'),
  forgotPassword('/recuperar'),
  accessDenied('/acceso-denegado'),
  verifyEmail('/verificar-correo'),

  // Personal (requieren sesión y permiso).
  dashboard(
    '/app/dashboard',
    'Dashboard',
    Icons.dashboard,
    Permission.viewDashboard,
  ),
  waiter('/app/mesero', 'Mesero', Icons.room_service, Permission.takeOrders),
  kitchen('/app/cocina', 'Cocina', Icons.soup_kitchen, Permission.useKitchen),
  cashier('/app/caja', 'Caja', Icons.point_of_sale, Permission.useCashier),
  supplies(
    '/app/insumos',
    'Insumos',
    Icons.inventory_2,
    Permission.manageSupplies,
  ),
  purchasing(
    '/app/compras',
    'Compras',
    Icons.shopping_cart,
    Permission.managePurchasing,
  ),
  utensils(
    '/app/utensilios',
    'Utensilios',
    Icons.restaurant,
    Permission.manageUtensils,
  ),
  users('/app/usuarios', 'Usuarios', Icons.group, Permission.manageStaff),
  roles(
    '/app/roles',
    'Roles y permisos',
    Icons.admin_panel_settings,
    Permission.manageRoles,
  ),
  tables('/app/mesas', 'Mesas', Icons.table_restaurant, Permission.viewTables),
  menuAdmin('/app/carta', 'Carta', Icons.menu_book, Permission.manageMenu),
  orders('/app/pedidos', 'Pedidos', Icons.receipt_long, Permission.viewOrders),
  reservations(
    '/app/reservaciones',
    'Reservaciones',
    Icons.event_seat,
    Permission.viewReservations,
  ),
  reports('/app/reportes', 'Reportes', Icons.bar_chart, Permission.viewReports),
  attendanceAdmin(
    '/app/asistencia',
    'Asistencia',
    Icons.fact_check,
    Permission.manageAttendance,
  ),
  attendanceMap(
    '/app/mapa-asistencia',
    'Mapa de asistencia',
    Icons.map,
    Permission.manageAttendance,
  ),
  myAttendance(
    '/app/mi-asistencia',
    'Mi asistencia',
    Icons.history,
    Permission.ownAttendance,
  ),
  generateQr(
    '/app/generar-qr',
    'Generar QR',
    Icons.qr_code_2,
    Permission.generateAttendanceQr,
  ),
  scanQr(
    '/app/escanear-asistencia',
    'Escanear asistencia',
    Icons.qr_code_scanner,
    Permission.scanAttendanceQr,
  ),
  restrictions(
    '/app/restricciones',
    'Restricciones',
    Icons.block,
    Permission.manageRestrictions,
  ),
  audit('/app/auditoria', 'Auditoría', Icons.history, Permission.viewAudit),

  // Preferencias personales: disponible para toda cuenta autenticada, sin
  // permiso de módulo ni jornada abierta. Va al final para no ser nunca el
  // inicio de un rol.
  settings('/app/configuracion', 'Configuración', Icons.settings);

  const AppRoute(this.path, [this.label, this.icon, this.permission]);

  final String path;
  final String? label;
  final IconData? icon;
  final Permission? permission;

  /// Rutas que toda cuenta autenticada puede abrir (no dependen del rol).
  bool get isSelfService => this == settings;

  bool get isStaff => permission != null || isSelfService;

  /// Módulos operativos del día a día: el personal que no es Admin/Superadmin
  /// solo accede a ellos con la jornada abierta (entrada registrada).
  bool get requiresShift => switch (this) {
    waiter ||
    kitchen ||
    cashier ||
    supplies ||
    purchasing ||
    utensils ||
    tables ||
    orders ||
    reservations => true,
    _ => false,
  };

  static AppRoute? fromPath(String path) {
    for (final route in values) {
      if (route.path == path) return route;
    }
    return null;
  }
}
