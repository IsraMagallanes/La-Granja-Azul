import 'package:flutter/material.dart';

import '../../../core/widgets/paged_items.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/time/lima_time.dart';
import '../../staff/controllers/staff_providers.dart';
import '../../../core/l10n/l10n.dart';

/// Superadmin: registro de acciones administrativas (quién, cuándo y qué
/// campos cambiaron). No muestra motivos confidenciales ni datos personales.
class AuditScreen extends ConsumerWidget {
  const AuditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(auditEntriesProvider);
    return entries.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(ErrorMapper.map(e).message)),
      data: (list) => list.isEmpty
          ? Center(child: Text(context.l10n.auditSinActividadRegistrada))
          : ListView(
              children: [
                PagedItems(
                  items: list,
                  itemBuilder: (context, e) => Column(
                    children: [
                      const Divider(height: 1),
                      ListTile(
                        dense: true,
                        title: Text('${e.accion} · ${e.actorNombre}'),
                        subtitle: Text(
                          '${e.creadoEn == null ? '…' : LimaTime.formatDateTime(e.creadoEn!)}'
                          ' · objetivo ${e.objetivo}'
                          '${e.campos.isEmpty ? '' : ' · campos: ${e.campos.join(', ')}'}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
