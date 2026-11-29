import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/core/routing/app_routes.dart';
import 'package:granja_azul/core/routing/auth_redirect.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/roles/services/navigation_menu.dart';
import 'package:granja_azul/features/roles/services/permission_service.dart';
import 'package:granja_azul/features/roles/services/role_navigation.dart';

import '../support/fakes.dart';

const _nav = RoleNavigation(PermissionService());

Set<AppRoute> _menu(UserRole role, {bool onShift = true}) => {
  for (final s in NavigationMenu.sectionsFor(
    role,
    _nav.routesFor(role, onShift: onShift),
  ))
    for (final n in s.nodes)
      if (n is NavLeaf) n.route else ...(n as NavGroup).routes,
};

List<NavSectionId> _sections(UserRole role) => [
  for (final s in NavigationMenu.sectionsFor(role, _nav.routesFor(role))) s.id,
];

void main() {
  test('Superadmin y Admin usan el menú administrativo', () {
    for (final role in [UserRole.superadmin, UserRole.admin]) {
      expect(NavigationMenu.isAdminLayout(role), isTrue);
      expect(_sections(role), [
        NavSectionId.home,
        NavSectionId.operations,
        NavSectionId.administration,
        NavSectionId.information,
        NavSectionId.system,
      ]);
    }
  });

  test('el menú nunca muestra rutas que routesFor no autoriza', () {
    for (final role in UserRole.values) {
      for (final onShift in [true, false]) {
        expect(
          _nav.routesFor(role, onShift: onShift),
          containsAll(_menu(role, onShift: onShift)),
          reason: '${role.value} onShift=$onShift',
        );
      }
    }
  });

  test('cada ruta autorizada aparece en el menú', () {
    for (final role in UserRole.values) {
      expect(_menu(role), _nav.routesFor(role).toSet(), reason: role.value);
    }
  });

  test('Superadmin ve los grupos administrativos completos', () {
    final sections = NavigationMenu.sectionsFor(
      UserRole.superadmin,
      _nav.routesFor(UserRole.superadmin),
    );
    final groups = {
      for (final s in sections)
        for (final n in s.nodes)
          if (n is NavGroup) n.id: n.routes,
    };
    expect(groups[NavGroupId.service], [
      AppRoute.waiter,
      AppRoute.kitchen,
      AppRoute.cashier,
      AppRoute.tables,
      AppRoute.orders,
      AppRoute.reservations,
    ]);
    expect(groups[NavGroupId.people], [AppRoute.users, AppRoute.roles]);
    expect(groups[NavGroupId.security], [
      AppRoute.restrictions,
      AppRoute.audit,
    ]);
  });

  test('Admin no ve Roles y permisos ni Auditoría (sin permiso)', () {
    final m = _menu(UserRole.admin);
    expect(m, isNot(contains(AppRoute.roles)));
    expect(m, isNot(contains(AppRoute.audit)));
    expect(m, contains(AppRoute.users));
  });

  group('menú de trabajadores', () {
    const workers = [UserRole.mesero, UserRole.cocina, UserRole.cajero];
    const forbidden = [
      AppRoute.dashboard,
      AppRoute.users,
      AppRoute.roles,
      AppRoute.purchasing,
      AppRoute.reports,
      AppRoute.restrictions,
      AppRoute.audit,
      AppRoute.attendanceAdmin,
      AppRoute.attendanceMap,
    ];

    test('solo tienen Mi trabajo y Mi cuenta, sin grupos', () {
      for (final role in workers) {
        expect(NavigationMenu.isAdminLayout(role), isFalse);
        expect(_sections(role), [NavSectionId.myWork, NavSectionId.myAccount]);
        final sections = NavigationMenu.sectionsFor(role, _nav.routesFor(role));
        expect(
          sections.expand((s) => s.nodes).whereType<NavGroup>(),
          isEmpty,
          reason: role.value,
        );
      }
    });

    test('no ven módulos administrativos', () {
      for (final role in workers) {
        expect(_menu(role).intersection(forbidden.toSet()), isEmpty);
      }
    });

    test('rutas propias de cada rol', () {
      expect(_menu(UserRole.mesero), {
        AppRoute.waiter,
        AppRoute.tables,
        AppRoute.orders,
        AppRoute.reservations,
        AppRoute.utensils,
        AppRoute.myAttendance,
        AppRoute.scanQr,
        AppRoute.settings,
      });
      expect(_menu(UserRole.cocina), {
        AppRoute.kitchen,
        AppRoute.supplies,
        AppRoute.orders,
        AppRoute.myAttendance,
        AppRoute.scanQr,
        AppRoute.settings,
      });
      expect(_menu(UserRole.cajero), {
        AppRoute.cashier,
        AppRoute.orders,
        AppRoute.tables,
        AppRoute.reservations,
        AppRoute.myAttendance,
        AppRoute.scanQr,
        AppRoute.generateQr,
        AppRoute.settings,
      });
    });

    test('Generar QR solo en Cajero', () {
      for (final role in workers) {
        expect(
          _menu(role).contains(AppRoute.generateQr),
          role == UserRole.cajero,
          reason: role.value,
        );
      }
    });

    test('sin jornada abierta solo Mi cuenta', () {
      for (final role in workers) {
        final m = _menu(role, onShift: false);
        expect(m, contains(AppRoute.myAttendance));
        expect(m, isNot(contains(AppRoute.orders)));
        expect(m, isNot(contains(AppRoute.waiter)));
      }
    });
  });

  test('rutas directas restringidas siguen redirigiendo al inicio', () {
    const redirect = AuthRedirect(_nav);
    for (final role in [UserRole.mesero, UserRole.cocina, UserRole.cajero]) {
      final session = Authenticated(buildUser(role: role));
      final home = _nav.homeFor(role).path;
      for (final r in [
        AppRoute.users,
        AppRoute.roles,
        AppRoute.purchasing,
        AppRoute.reports,
        AppRoute.restrictions,
        AppRoute.audit,
        AppRoute.attendanceMap,
        AppRoute.dashboard,
      ]) {
        expect(redirect.redirect(r.path, session), home, reason: '$role $r');
      }
    }
  });
}
