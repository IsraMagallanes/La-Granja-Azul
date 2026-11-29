import '../../../core/format/money.dart';
import '../../../core/widgets/paged_items.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/time/lima_time.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../inventory/barcode/barcode_code.dart';
import '../../inventory/controllers/inventory_providers.dart'
    show barcodeReaderProvider;
import '../../inventory/widgets/inventory_dialogs.dart' show showActionDialog;
import '../../orders/widgets/order_async_view.dart';
import '../../roles/models/user_role.dart';
import '../../staff/controllers/staff_providers.dart';
import '../../removal/controllers/removal_providers.dart';
import '../../removal/widgets/delete_button.dart';
import '../controllers/utensil_providers.dart';
import '../models/utensil_models.dart';
import '../widgets/utensil_dialogs.dart';
import '../../../core/l10n/l10n.dart';

bool _isAdmin(WidgetRef ref) {
  final session = ref.read(sessionProvider).value;
  return session is Authenticated && isAdminRole(session.user.role);
}

/// Utensilios: existencias, lo que tiene cada mesero y el historial. Lo usan
/// Mesero, Admin y Superadmin. Los costos y las valoraciones solo existen para
/// la administración: las pantallas que observan `utensilCostsProvider` se
/// construyen únicamente para ella.
class UtensilsScreen extends ConsumerWidget {
  const UtensilsScreen({super.key});

  static const _tabs = [
    ('Utensilios', Icons.restaurant),
    ('Por mesero', Icons.badge),
    ('Movimientos', Icons.swap_vert),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // La administración mantiene el directorio de meseros alineado con el
    // personal (por si algún cambio anterior no lo actualizó).
    if (_isAdmin(ref)) {
      ref.listen(staffListProvider, (_, next) {
        final staff = next.value;
        if (staff == null) return;
        ref
            .read(utensilRepositoryProvider)
            .syncWaiterDirectory([
              for (final s in staff)
                if (s.role == UserRole.mesero)
                  WaiterRef(
                    s.uid,
                    s.nombreCompleto,
                    active: s.estado.canAccess,
                  ),
            ])
            .catchError((_) => 0);
      });
    }
    return _scaffold(context);
  }

  Widget _scaffold(BuildContext context) => DefaultTabController(
    length: _tabs.length,
    child: Column(
      children: [
        Material(
          color: AppColors.surface,
          child: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final t in _tabs) Tab(icon: Icon(t.$2), text: t.$1)],
          ),
        ),
        const Expanded(
          child: TabBarView(
            children: [UtensilsTab(), AssignmentsTab(), UtensilMovementsTab()],
          ),
        ),
      ],
    ),
  );
}

class UtensilsTab extends ConsumerStatefulWidget {
  const UtensilsTab({super.key});
  @override
  ConsumerState<UtensilsTab> createState() => _UtensilsTabState();
}

class _UtensilsTabState extends ConsumerState<UtensilsTab> {
  bool _onlyLow = false;
  final _search = TextEditingController();
  String _query = '';
  String? _scanned; // código escaneado que filtra la lista

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Escanea un código y filtra la lista a ese utensilio (o avisa que no existe).
  Future<void> _scan(List<Utensil> all) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final raw = await ref.read(barcodeReaderProvider)(context);
    if (raw == null || !mounted) return;
    final canonical = BarcodeCode.normalize(raw) ?? raw;
    final found = await ref
        .read(utensilServiceProvider)
        .findByBarcode(canonical, all)
        .catchError((_) => null);
    if (!mounted) return;
    if (found == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l.utensilCodigoNoEncontrado(canonical))),
      );
      return;
    }
    setState(() {
      _scanned = canonical;
      _search.clear();
      _query = '';
    });
  }

  bool _matches(Utensil u) {
    if (_scanned != null) return u.barcode == _scanned;
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return u.name.toLowerCase().contains(q) ||
        (u.barcode != null &&
            u.barcode!.contains(q.replaceAll(RegExp(r'[\s-]'), '')));
  }

  @override
  Widget build(BuildContext context) {
    final admin = _isAdmin(ref);
    final assignments =
        ref.watch(utensilAssignmentsProvider).value ??
        const <UtensilAssignment>[];
    return OrderAsyncView(
      value: ref.watch(utensilsProvider),
      onRetry: () => ref.invalidate(utensilsProvider),
      builder: (all) {
        final low = all.where((u) => u.isLow).length;
        final shown = [
          for (final u in all)
            if ((!_onlyLow || u.isLow) && _matches(u)) u,
        ];
        return PageBody(
          child: ListView(
            children: [
              SectionHeader(
                title: context.l10n.navUtensils,
                subtitle: context.l10n.utensilDisponiblesYEnUsoLas,
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (admin)
                    FilledButton.icon(
                      icon: const Icon(Icons.add),
                      onPressed: () =>
                          showActionDialog(context, const UtensilDialog()),
                      label: Text(context.l10n.utensilNuevoUtensilio),
                    ),
                  FilterPill(
                    label: context.l10n.inventoryTodos(all.length),
                    selected: !_onlyLow,
                    onTap: () => setState(() => _onlyLow = false),
                  ),
                  FilterPill(
                    label: context.l10n.inventoryStockBajo(low),
                    selected: _onlyLow,
                    onTap: () => setState(() => _onlyLow = true),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('utensil-search'),
                controller: _search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: context.l10n.utensilBuscarHint,
                  suffixIcon: IconButton(
                    key: const ValueKey('utensil-scan'),
                    tooltip: context.l10n.utensilEscanearCodigo,
                    icon: const Icon(Icons.qr_code_scanner),
                    onPressed: () => _scan(all),
                  ),
                ),
                onChanged: (v) => setState(() {
                  _query = v;
                  _scanned = null;
                }),
              ),
              if (_scanned != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      key: const ValueKey('utensil-code-chip'),
                      label: Text(
                        context.l10n.utensilCodigoEtiqueta(_scanned!),
                      ),
                      onDeleted: () => setState(() => _scanned = null),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              if (shown.isEmpty)
                StateMessage(
                  icon: Icons.restaurant,
                  title: context.l10n.utensilNoHayUtensiliosParaMostrar,
                ),
              PagedItems(
                items: shown,
                resetKey: '$_onlyLow|$_query',
                itemBuilder: (context, u) => _UtensilCard(
                  utensil: u,
                  assignments: assignments,
                  admin: admin,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _UtensilCard extends ConsumerWidget {
  const _UtensilCard({
    required this.utensil,
    required this.assignments,
    required this.admin,
  });
  final Utensil utensil;
  final List<UtensilAssignment> assignments;
  final bool admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = utensil;
    final kinds = [
      for (final k in UtensilKind.values)
        if (!k.adminOnly || admin) k,
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    u.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (!u.active)
                  StatusPill(
                    context.l10n.inventoryInactivo,
                    tone: StatusTone.neutral,
                  )
                else if (u.available <= 0)
                  StatusPill(
                    context.l10n.utensilSinDisponibles,
                    tone: StatusTone.danger,
                  )
                else if (u.isLow)
                  StatusPill(
                    context.l10n.inventoryStockBajo2,
                    tone: StatusTone.warning,
                  ),
                if (admin) _AdminEditButton(utensil: u),
                DeleteIconButton(
                  key: ValueKey('delete-utensil-${u.id}'),
                  name: u.name,
                  onRemove: (actor) =>
                      ref.read(removalServiceProvider).removeUtensil(actor, u),
                ),
              ],
            ),
            if (u.barcode != null)
              Text(
                context.l10n.utensilCodigoEtiqueta(u.barcode!),
                style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
              ),
            Text(
              context.l10n.utensilDisponiblesEnUsoTotal(
                u.available,
                u.inUse,
                u.total,
                u.minStock,
              ),
              style: TextStyle(color: AppColors.inkMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final k in kinds)
                  OutlinedButton(
                    onPressed: u.active
                        ? () => showActionDialog(
                            context,
                            UtensilMovementDialog(
                              utensil: u,
                              kind: k,
                              assignments: assignments,
                            ),
                          )
                        : null,
                    child: Text(k.label),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Editar el catálogo con el costo vigente. Solo se construye para Admin y
/// Superadmin: es el único sitio de las existencias que lee `costosUtensilios`.
class _AdminEditButton extends ConsumerWidget {
  const _AdminEditButton({required this.utensil});
  final Utensil utensil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final costs = ref.watch(utensilCostsProvider).value ?? const {};
    final current = utensil.costVersion == 0
        ? null
        : costs['${utensil.id}_${utensil.costVersion}'];
    return IconButton(
      tooltip: context.l10n.inventoryEditar,
      icon: const Icon(Icons.edit),
      onPressed: () => showActionDialog(
        context,
        UtensilDialog(utensil: utensil, currentCost: current),
      ),
    );
  }
}

class AssignmentsTab extends ConsumerWidget {
  const AssignmentsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = {
      for (final u in ref.watch(utensilsProvider).value ?? const <Utensil>[])
        u.id: u.name,
    };
    return OrderAsyncView(
      value: ref.watch(utensilAssignmentsProvider),
      onRetry: () => ref.invalidate(utensilAssignmentsProvider),
      builder: (all) {
        final byWaiter = <String, List<UtensilAssignment>>{};
        for (final a in all.where((a) => a.quantity > 0)) {
          byWaiter.putIfAbsent(a.waiterId, () => []).add(a);
        }
        return PageBody(
          child: ListView(
            children: [
              SectionHeader(
                title: context.l10n.utensilPorMesero,
                subtitle: context.l10n.utensilLoQueCadaMeseroTiene,
              ),
              if (byWaiter.isEmpty)
                StateMessage(
                  icon: Icons.badge,
                  title: context.l10n.utensilNadieTieneUtensiliosEnUso,
                ),
              PagedItems(
                items: byWaiter.values.toList(),
                itemBuilder: (context, list) => Card(
                  child: ListTile(
                    title: Text(
                      list.first.waiterName,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      [
                        for (final a in list)
                          '${a.quantity} ${names[a.utensilId] ?? 'utensilio'}',
                      ].join(' · '),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class UtensilMovementsTab extends ConsumerWidget {
  const UtensilMovementsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = _isAdmin(ref);
    return OrderAsyncView(
      value: ref.watch(utensilMovementsProvider),
      onRetry: () => ref.invalidate(utensilMovementsProvider),
      builder: (moves) => PageBody(
        child: ListView(
          children: [
            SectionHeader(
              title: context.l10n.inventoryMovimientos,
              subtitle: context.l10n.inventoryLosUltimos100Son,
            ),
            if (moves.isEmpty)
              StateMessage(
                icon: Icons.swap_vert,
                title: context.l10n.inventoryAunNoHayMovimientos,
              ),
            PagedItems(
              items: moves,
              itemBuilder: (context, m) => admin
                  ? _AdminMovementTile(movement: m)
                  : _MovementTile(movement: m),
            ),
          ],
        ),
      ),
    );
  }
}

String _detail(BuildContext context, UtensilMovement m, [int? value]) =>
    '${m.byName}${m.at == null ? '' : ' · ${LimaTime.formatDateTime(m.at!)}'}'
    '${m.waiterName == null ? '' : '\nMesero: ${m.waiterName}'}'
    '${m.reason.isEmpty ? '' : '\n${m.reason}'}'
    '${value == null ? '' : '\nValor: ${context.money(value)}'}';

class _MovementTile extends StatelessWidget {
  const _MovementTile({required this.movement, this.value});
  final UtensilMovement movement;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final m = movement;
    return Card(
      child: ListTile(
        isThreeLine: true,
        leading: Icon(
          m.kind == UtensilKind.entrega
              ? Icons.north_east
              : m.kind == UtensilKind.devolucion || m.kind == UtensilKind.alta
              ? Icons.south_west
              : Icons.report,
          color: m.kind.isLoss ? AppColors.dangerFg : null,
        ),
        title: Text('${m.kind.label} · ${m.utensilName}'),
        subtitle: Text(_detail(context, m, value)),
        trailing: Text(
          '${m.quantity}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

/// Movimiento con la valoración de pérdidas, daños y deterioros. Solo para
/// Admin y Superadmin: lee `costosUtensilios`.
class _AdminMovementTile extends ConsumerWidget {
  const _AdminMovementTile({required this.movement});
  final UtensilMovement movement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final costs = ref.watch(utensilCostsProvider).value ?? const {};
    return _MovementTile(
      movement: movement,
      value: movement.kind.isLoss ? lossValue(movement, costs) : null,
    );
  }
}
