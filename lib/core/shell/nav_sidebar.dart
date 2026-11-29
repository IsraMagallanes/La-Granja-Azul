import 'package:flutter/material.dart';

import '../../features/roles/services/navigation_menu.dart';
import '../../features/users/models/app_user.dart';
import '../l10n/l10n.dart';
import '../routing/app_routes.dart';
import '../theme/app_colors.dart';
import '../widgets/brand_mark.dart';

/// Barra lateral azul marino. Dibuja las [sections] ya resueltas por
/// `NavigationMenu` (menú administrativo u operativo según el rol); no decide
/// permisos. Extendida muestra secciones y grupos desplegables; compacta
/// (tablet) deja solo iconos, con los grupos aplanados.
class NavSidebar extends StatefulWidget {
  const NavSidebar({
    super.key,
    required this.sections,
    required this.selected,
    required this.expanded,
    required this.user,
    required this.onSelect,
  });

  final List<NavSection> sections;
  final AppRoute? selected;
  final bool expanded;
  final AppUser user;
  final ValueChanged<AppRoute> onSelect;

  @override
  State<NavSidebar> createState() => _NavSidebarState();
}

class _NavSidebarState extends State<NavSidebar> {
  final _open = <NavGroupId>{};

  @override
  void initState() {
    super.initState();
    _openSelectedGroup();
  }

  @override
  void didUpdateWidget(NavSidebar old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _openSelectedGroup();
  }

  void _openSelectedGroup() {
    for (final s in widget.sections) {
      for (final n in s.nodes) {
        if (n is NavGroup && n.routes.contains(widget.selected)) {
          _open.add(n.id);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final expanded = widget.expanded;
    final l = context.l10n;
    return Container(
      key: ValueKey(expanded ? 'sidebar-expanded' : 'sidebar-compact'),
      width: expanded ? 252 : 76,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.navyDeep, AppColors.navy],
        ),
      ),
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(expanded ? 20 : 0, 20, 12, 16),
              child: Align(
                alignment: expanded ? Alignment.centerLeft : Alignment.center,
                child: expanded
                    ? const BrandWordmark(size: 24)
                    : const BrandWordmark(size: 11),
              ),
            ),
          ),
          Container(
            height: 1,
            margin: EdgeInsets.symmetric(horizontal: expanded ? 20 : 14),
            color: AppColors.white.withValues(alpha: .1),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (var i = 0; i < widget.sections.length; i++) ...[
                  _sectionHeader(l, widget.sections[i], first: i == 0),
                  for (final node in widget.sections[i].nodes)
                    ..._nodeWidgets(node),
                ],
              ],
            ),
          ),
          if (expanded)
            Container(
              margin: const EdgeInsets.all(14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: .08),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: .12),
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  UserAvatar(widget.user.nombre),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.user.nombre,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          widget.user.role.localizedLabel(l),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionHeader(
    AppLocalizations l,
    NavSection section, {
    required bool first,
  }) {
    if (!widget.expanded) {
      return first
          ? const SizedBox(height: 4)
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              child: Container(
                height: 1,
                color: AppColors.white.withValues(alpha: .1),
              ),
            );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(14, first ? 6 : 16, 8, 6),
      child: Text(
        section.id.localizedLabel(l),
        style: TextStyle(
          color: AppColors.white.withValues(alpha: .5),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  List<Widget> _nodeWidgets(NavNode node) => switch (node) {
    NavLeaf(:final route) => [_leaf(route)],
    // Compacta: sin desplegables, los hijos van como iconos sueltos.
    NavGroup(:final routes) when !widget.expanded => [
      for (final r in routes) _leaf(r),
    ],
    NavGroup() => [_group(node)],
  };

  Widget _leaf(AppRoute route, {bool nested = false}) => _NavItem(
    icon: route.icon,
    label: route.localizedLabel(context.l10n),
    selected: route == widget.selected,
    expanded: widget.expanded,
    nested: nested,
    onTap: () => widget.onSelect(route),
  );

  Widget _group(NavGroup group) {
    final open = _open.contains(group.id);
    final hasActive = group.routes.contains(widget.selected);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final duration = reduce ? Duration.zero : const Duration(milliseconds: 220);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NavItem(
          icon: group.icon,
          label: group.id.localizedLabel(context.l10n),
          selected: false,
          highlighted: hasActive && !open,
          expanded: true,
          groupOpen: open,
          trailing: AnimatedRotation(
            turns: open ? .5 : 0,
            duration: duration,
            child: const Icon(
              Icons.keyboard_arrow_down,
              color: Colors.white70,
              size: 20,
            ),
          ),
          onTap: () => setState(() {
            open ? _open.remove(group.id) : _open.add(group.id);
          }),
        ),
        ClipRect(
          child: AnimatedSize(
            duration: duration,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: open
                ? Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final r in group.routes) _leaf(r, nested: true),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.expanded,
    required this.onTap,
    this.nested = false,
    this.highlighted = false,
    this.trailing,
    this.groupOpen,
  });

  final IconData? icon;
  final String label;
  final bool selected;
  final bool expanded;
  final bool nested;

  /// Grupo cerrado que contiene la opción activa.
  final bool highlighted;
  final Widget? trailing;

  /// Estado plegado/desplegado de un grupo (null si no es un grupo).
  final bool? groupOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected || highlighted ? AppColors.white : Colors.white70;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Semantics(
        button: true,
        selected: selected,
        expanded: groupOpen,
        child: Tooltip(
          message: label,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              decoration: BoxDecoration(
                gradient: selected
                    ? LinearGradient(
                        colors: [AppColors.blue, const Color(0xFF2F78F0)],
                      )
                    : null,
                color: highlighted
                    ? AppColors.white.withValues(alpha: .08)
                    : null,
                borderRadius: BorderRadius.circular(12),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.blue.withValues(alpha: .45),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                hoverColor: AppColors.white.withValues(alpha: .07),
                onTap: onTap,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: expanded ? 14 : 0,
                    vertical: nested ? 10 : 12,
                  ),
                  child: Row(
                    mainAxisAlignment: expanded
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: color, size: nested ? 20 : 22),
                      if (expanded) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: color,
                              fontSize: nested ? 13.5 : 14,
                              fontWeight: selected || highlighted
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        ?trailing,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class UserAvatar extends StatelessWidget {
  const UserAvatar(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 17,
    backgroundColor: AppColors.blue,
    child: Text(
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
      style: const TextStyle(
        color: AppColors.white,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
