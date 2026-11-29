import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../controllers/table_providers.dart';
import '../models/restaurant_table.dart';
import '../services/table_service.dart';
import '../../../core/l10n/l10n.dart';

/// Elige las mesas que forman un grupo. Solo se ofrecen mesas activas, libres y
/// sin grupo: las que tienen un pedido activo no se unen automáticamente (hay que
/// cobrarlo o cancelarlo antes), así no se pierde ningún producto ni registro.
class JoinTablesDialog extends ConsumerStatefulWidget {
  const JoinTablesDialog({super.key, required this.tables});
  final List<RestaurantTable> tables;

  @override
  ConsumerState<JoinTablesDialog> createState() => _JoinTablesDialogState();
}

class _JoinTablesDialogState extends ConsumerState<JoinTablesDialog> {
  final _selected = <String>{};
  String? _error;
  bool _busy = false;

  bool _eligible(RestaurantTable t) => t.active && !t.occupied && !t.inGroup;

  List<String> get _ordered =>
      _selected.toList()..sort((a, b) => int.parse(a).compareTo(int.parse(b)));

  Future<void> _join() async {
    final session = ref.read(sessionProvider).value;
    if (session is! Authenticated) return;
    final ids = _ordered;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(tableServiceProvider)
          .join(ids.first, ids.skip(1).toList(), session.user.uid);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = ErrorMapper.map(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final eligible = widget.tables.where(_eligible).toList();
    final blocked = widget.tables
        .where((t) => t.active && (t.occupied || t.inGroup))
        .toList();
    final ids = _ordered;
    final max = TableService.maxJoined + 1;
    return AppDialog(
      icon: Icons.link,
      title: Text(context.l10n.tableUnirMesas),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.l10n.tableEligeDe2A(max)),
              const SizedBox(height: 8),
              if (eligible.isEmpty)
                Text(context.l10n.tableNoHayMesasLibresPara),
              for (final t in eligible)
                CheckboxListTile(
                  key: ValueKey('join-${t.id}'),
                  dense: true,
                  value: _selected.contains(t.id),
                  title: Text(
                    context.l10n.reservationMesaPersonas(t.id, t.capacity),
                  ),
                  onChanged:
                      _busy ||
                          (!_selected.contains(t.id) && _selected.length >= max)
                      ? null
                      : (on) => setState(
                          () => on == true
                              ? _selected.add(t.id)
                              : _selected.remove(t.id),
                        ),
                ),
              if (blocked.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'No disponibles: '
                  '${blocked.map((t) => 'Mesa ${t.id}').join(', ')}. Las mesas '
                  'con pedido activo deben cobrarse o cancelarse antes; las '
                  'unidas, separarse.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (ids.length >= 2)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Grupo: ${ids.join(' + ')} · la mesa ${ids.first} será la '
                    'principal.',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('join-confirm'),
          onPressed: _busy || ids.length < 2 ? null : _join,
          child: Text(context.l10n.tableUnirMesas),
        ),
      ],
    );
  }
}
