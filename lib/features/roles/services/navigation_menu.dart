import 'package:flutter/material.dart';

import '../../../core/routing/app_routes.dart';
import '../models/user_role.dart';

enum NavSectionId {
  home,
  operations,
  administration,
  information,
  system,
  myWork,
  myAccount,
}

enum NavGroupId { service, inventory, people, attendance, security }

sealed class NavNode {
  const NavNode();
}

/// Opción directa del menú.
class NavLeaf extends NavNode {
  const NavLeaf(this.route);
  final AppRoute route;
}

/// Opción desplegable con sus rutas permitidas (nunca vacía).
class NavGroup extends NavNode {
  const NavGroup(this.id, this.icon, this.routes);
  final NavGroupId id;
  final IconData icon;
  final List<AppRoute> routes;
}

class NavSection {
  const NavSection(this.id, this.nodes);
  final NavSectionId id;
  final List<NavNode> nodes;
}

class _G {
  const _G(this.id, this.icon, this.routes);
  final NavGroupId id;
  final IconData icon;
  final List<AppRoute> routes;
}

/// Presentación del menú lateral: el menú administrativo (Superadmin y Admin)
/// y el operativo del resto del personal son diseños independientes. Solo
/// distribuye las rutas que `RoleNavigation.routesFor` ya autorizó; jamás
/// concede acceso, y toda ruta no listada en el diseño del rol queda oculta.
abstract final class NavigationMenu {
  static bool isAdminLayout(UserRole role) =>
      role == UserRole.superadmin || role == UserRole.admin;

  static const _adminSpec = <(NavSectionId, List<Object>)>[
    (NavSectionId.home, [AppRoute.dashboard]),
    (
      NavSectionId.operations,
      [
        _G(NavGroupId.service, Icons.room_service, [
          AppRoute.waiter,
          AppRoute.kitchen,
          AppRoute.cashier,
          AppRoute.tables,
          AppRoute.orders,
          AppRoute.reservations,
        ]),
        AppRoute.menuAdmin,
        _G(NavGroupId.inventory, Icons.inventory_2, [
          AppRoute.supplies,
          AppRoute.purchasing,
          AppRoute.utensils,
        ]),
      ],
    ),
    (
      NavSectionId.administration,
      [
        _G(NavGroupId.people, Icons.groups, [AppRoute.users, AppRoute.roles]),
        _G(NavGroupId.attendance, Icons.fact_check, [
          AppRoute.attendanceAdmin,
          AppRoute.attendanceMap,
          AppRoute.myAttendance,
          AppRoute.generateQr,
        ]),
        _G(NavGroupId.security, Icons.shield, [
          AppRoute.restrictions,
          AppRoute.audit,
        ]),
      ],
    ),
    (NavSectionId.information, [AppRoute.reports]),
    (NavSectionId.system, [AppRoute.settings]),
  ];

  // Menú sencillo del personal operativo. Insumos y Utensilios solo aparecen
  // a quien ya tiene ese permiso (Cocina, Mesero); no hay Compras ni
  // administración. «Configuración» son las preferencias personales.
  static const _workerSpec = <(NavSectionId, List<Object>)>[
    (NavSectionId.home, [AppRoute.dashboard]),
    (
      NavSectionId.myWork,
      [
        AppRoute.waiter,
        AppRoute.kitchen,
        AppRoute.cashier,
        AppRoute.tables,
        AppRoute.orders,
        AppRoute.reservations,
        AppRoute.menuAdmin,
        AppRoute.supplies,
        AppRoute.utensils,
      ],
    ),
    (
      NavSectionId.myAccount,
      [
        AppRoute.myAttendance,
        AppRoute.scanQr,
        AppRoute.generateQr,
        AppRoute.settings,
      ],
    ),
  ];

  /// Distribuye [allowed] (rutas ya autorizadas para [role]) en secciones.
  static List<NavSection> sectionsFor(
    UserRole role,
    Iterable<AppRoute> allowed,
  ) {
    final ok = allowed.toSet();
    final spec = isAdminLayout(role) ? _adminSpec : _workerSpec;
    final sections = <NavSection>[];
    for (final (id, items) in spec) {
      final nodes = <NavNode>[];
      for (final item in items) {
        if (item is AppRoute) {
          if (ok.contains(item)) nodes.add(NavLeaf(item));
        } else if (item is _G) {
          final routes = [
            for (final r in item.routes)
              if (ok.contains(r)) r,
          ];
          if (routes.isNotEmpty) {
            nodes.add(NavGroup(item.id, item.icon, routes));
          }
        }
      }
      if (nodes.isNotEmpty) sections.add(NavSection(id, nodes));
    }
    return sections;
  }
}
