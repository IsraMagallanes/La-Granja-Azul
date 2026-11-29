import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../controllers/role_providers.dart';
import '../models/permission.dart';
import '../models/user_role.dart';
import '../../../core/l10n/l10n.dart';

/// Superadmin: consulta de la matriz de roles y permisos por módulo y acción.
/// Es de solo lectura a propósito: la matriz vive en el código
/// (`PermissionService`) y se replica en `firestore.rules`; cambiarla desde la
/// app dejaría ambas desalineadas.
class RolesScreen extends ConsumerStatefulWidget {
  const RolesScreen({super.key});

  @override
  ConsumerState<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends ConsumerState<RolesScreen> {
  UserRole _role = UserRole.mesero;

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(permissionServiceProvider);
    final exempt = service.isShiftExempt(_role);
    final modules = [
      for (final m in AppModule.values)
        if (service.actionsOf(_role, m).isNotEmpty) m,
    ];

    return SingleChildScrollView(
      child: PageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: context.l10n.navRoles,
              subtitle: context.l10n.roleConsultaDeLaMatriz,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final role in UserRole.values)
                  FilterPill(
                    label: role.label,
                    selected: role == _role,
                    onTap: () => setState(() => _role = role),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            PanelCard(
              title: context.l10n.roleAccesoPorAsistencia,
              trailing: StatusPill(
                exempt
                    ? context.l10n.roleExento
                    : context.l10n.roleRequiereEntrada,
                tone: exempt ? StatusTone.info : StatusTone.warning,
              ),
              child: Text(
                exempt
                    ? context.l10n.roleExemptInfo(_role.label)
                    : context.l10n.roleRequiresInfo(_role.label),
              ),
            ),
            const SizedBox(height: 16),
            PanelCard(
              title: context.l10n.rolePermisosDe(_role.label),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text(context.l10n.roleModulo)),
                    for (final a in PermissionAction.values)
                      DataColumn(label: Text(a.label)),
                  ],
                  rows: [
                    for (final m in modules)
                      DataRow(
                        cells: [
                          DataCell(Text(m.label)),
                          for (final a in PermissionAction.values)
                            DataCell(
                              service.canDo(_role, m, a)
                                  ? Icon(
                                      Icons.check_circle,
                                      semanticLabel: context.l10n.rolePermitido(
                                        a.label,
                                      ),
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    )
                                  : Icon(
                                      Icons.remove,
                                      semanticLabel: context.l10n
                                          .roleSinPermiso(a.label),
                                      color: Theme.of(context)
                                          .colorScheme
                                          .outline,
                                    ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
