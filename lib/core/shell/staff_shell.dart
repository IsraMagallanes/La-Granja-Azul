import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/controllers/auth_controller.dart';
import '../../features/auth/controllers/auth_providers.dart';
import '../../features/auth/models/session_state.dart';
import '../../features/roles/controllers/role_providers.dart';
import '../../features/roles/services/navigation_menu.dart';
import '../../features/users/models/app_user.dart';
import '../config/app_config.dart';
import '../l10n/l10n.dart';
import '../routing/app_routes.dart';
import '../theme/app_colors.dart';
import '../widgets/brand_mark.dart';
import '../widgets/breakpoints.dart';
import 'nav_sidebar.dart';

/// Marco responsivo del personal, según la referencia visual: panel lateral
/// azul marino con el logotipo (extendido en escritorio, de iconos en tablet),
/// barra superior blanca con el usuario, y en celular encabezado azul marino
/// con cajón de navegación. Solo lista las rutas permitidas al rol, con el menú
/// administrativo (Superadmin y Admin) o el operativo del resto del personal.
class StaffShell extends ConsumerWidget {
  const StaffShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    if (session is! Authenticated) return const SizedBox.shrink();

    final user = session.user;
    final routes = ref
        .watch(roleNavigationProvider)
        .routesFor(user.role, onShift: session.onShift);
    final sections = NavigationMenu.sectionsFor(user.role, routes);
    final location = GoRouterState.of(context).uri.path;
    final index = routes.indexWhere((r) => r.path == location);
    final title = index < 0
        ? AppConfig.appName
        : routes[index].localizedLabel(context.l10n);
    final sidebar = Breakpoints.usesRail(context);
    final expanded = Breakpoints.isWide(context);

    void go(AppRoute r) => context.go(r.path);
    void signOut() => ref.read(authControllerProvider.notifier).signOut();

    if (!sidebar) {
      return Scaffold(
        appBar: AppBar(
          toolbarHeight: 72,
          flexibleSpace: const BrandBackdrop(showPlate: false),
          title: const BrandWordmark(size: 15),
          actions: [
            IconButton(
              tooltip: context.l10n.signOut,
              icon: const Icon(Icons.logout),
              onPressed: signOut,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(
              math.max(
                40,
                MediaQuery.textScalerOf(context).scale(20) * 1.3 + 14,
              ),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        drawer: Drawer(
          backgroundColor: AppColors.navy,
          child: SafeArea(
            child: NavSidebar(
              sections: sections,
              selected: index < 0 ? null : routes[index],
              expanded: true,
              user: user,
              onSelect: (r) {
                Navigator.of(context).pop();
                go(r);
              },
            ),
          ),
        ),
        body: child,
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavSidebar(
            sections: sections,
            selected: index < 0 ? null : routes[index],
            expanded: expanded,
            user: user,
            onSelect: go,
          ),
          Expanded(
            child: Column(
              children: [
                _TopBar(
                  title: title,
                  user: user,
                  showName: expanded,
                  onSignOut: signOut,
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.user,
    required this.showName,
    required this.onSignOut,
  });

  final String title;
  final AppUser user;
  final bool showName;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    elevation: 0,
    shape: Border(bottom: BorderSide(color: AppColors.line)),
    child: SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            UserAvatar(user.nombre),
            if (showName) ...[
              const SizedBox(width: 10),
              Text(
                user.role.localizedLabel(context.l10n),
                style: TextStyle(color: AppColors.inkMuted),
              ),
            ],
            const SizedBox(width: 8),
            IconButton(
              tooltip: context.l10n.signOut,
              icon: Icon(Icons.logout, color: AppColors.inkMuted),
              onPressed: onSignOut,
            ),
          ],
        ),
      ),
    ),
  );
}
