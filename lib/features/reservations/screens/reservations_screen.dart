import 'package:flutter/material.dart';

import '../../../core/widgets/paged_items.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/time/lima_time.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../orders/services/order_policy.dart';
import '../../orders/widgets/operation_button.dart';
import '../../orders/widgets/order_async_view.dart';
import '../../orders/widgets/order_detail.dart';
import '../controllers/reservation_providers.dart';
import '../models/reservation.dart';
import '../widgets/reservation_editor.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/current_l10n.dart';

enum _View {
  today,
  upcoming,
  history;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    today => currentL10n.enumViewToday,
    upcoming => currentL10n.enumViewUpcoming,
    history => currentL10n.enumViewHistory,
  };
}

StatusTone reservationTone(ReservationStatus status) => switch (status) {
  ReservationStatus.pendiente => StatusTone.warning,
  ReservationStatus.confirmada => StatusTone.info,
  ReservationStatus.cumplida => StatusTone.success,
  ReservationStatus.cancelada => StatusTone.danger,
  ReservationStatus.noAsistio => StatusTone.neutral,
};

class ReservationsScreen extends ConsumerStatefulWidget {
  const ReservationsScreen({super.key});
  @override
  ConsumerState<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends ConsumerState<ReservationsScreen> {
  _View _view = _View.today;

  List<Reservation> _filter(List<Reservation> all, DateTime now) {
    final today = LimaTime.dateKey(now);
    return switch (_view) {
      _View.today => [
        for (final r in all)
          if (LimaTime.dateKey(r.at) == today) r,
      ],
      _View.upcoming => [
        for (final r in all)
          if (r.status.open && LimaTime.dateKey(r.at).compareTo(today) > 0) r,
      ],
      _View.history => [
        for (final r in all.reversed)
          if (!r.status.open) r,
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).value;
    if (session is! Authenticated) {
      return Center(child: Text(context.l10n.reservationIniciaSesionParaVer));
    }
    final canManage = OrderPolicy.canOpen(session.user);
    final now = DateTime.now();
    return OrderAsyncView(
      value: ref.watch(reservationsProvider),
      onRetry: () => ref.invalidate(reservationsProvider),
      builder: (all) {
        final shown = _filter(all, now);
        return PageBody(
          child: ListView(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SectionHeader(
                      title: context.l10n.navReservations,
                      subtitle: context.l10n.reservationHorasEnLimaCada,
                    ),
                  ),
                  if (canManage)
                    FilledButton.icon(
                      icon: const Icon(Icons.add),
                      label: Text(context.l10n.reservationNuevaReservacion),
                      onPressed: () => showDialog<void>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => const ReservationEditor(),
                      ),
                    ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final v in _View.values)
                    FilterPill(
                      label: v.label,
                      selected: v == _view,
                      onTap: () => setState(() => _view = v),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (shown.isEmpty)
                StateMessage(
                  icon: Icons.event_seat,
                  title: context.l10n.reservationNoHayReservacionesEnEsta,
                ),
              PagedItems(
                items: shown,
                resetKey: _view,
                itemBuilder: (context, r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ReservationCard(
                    reservation: r,
                    canManage: canManage,
                    uid: session.user.uid,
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

class _ReservationCard extends ConsumerWidget {
  const _ReservationCard({
    required this.reservation,
    required this.canManage,
    required this.uid,
  });
  final Reservation reservation;
  final bool canManage;
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = reservation;
    final service = ref.read(reservationServiceProvider);
    final pastDue = !DateTime.now().isBefore(r.at);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.reservationMesa2(
                      r.tableId,
                      LimaTime.formatDateTime(r.at),
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                StatusPill(r.status.label, tone: reservationTone(r.status)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${r.customer} · ${r.partySize} personas · ${r.phone}',
              style: TextStyle(color: AppColors.inkMuted),
            ),
            if (r.notes.isNotEmpty)
              Text(context.l10n.reservationNotas(r.notes)),
            if (r.cancelReason != null)
              Text(
                context.l10n.reservationMotivoDeCancelacion(
                  r.cancelReason ?? '',
                ),
              ),
            Text(
              context.l10n.reservationRegistradaPor(r.createdByName),
              style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
            ),
            if (r.orderId != null)
              TextButton(
                onPressed: () => showOrderDetail(context, r.orderId!),
                child: Text(context.l10n.reservationVerPedido),
              ),
            if (canManage && r.status.open)
              Wrap(
                children: [
                  if (r.status == ReservationStatus.pendiente)
                    OperationButton(
                      label: context.l10n.orderConfirmar,
                      onPressed: () => service.confirm(r),
                    ),
                  if (r.status == ReservationStatus.confirmada)
                    OperationButton(
                      label: context.l10n.reservationSentarYAbrirPedido,
                      onPressed: () async {
                        final id = await service.seat(r, waiterUid: uid);
                        if (context.mounted) await showOrderDetail(context, id);
                      },
                    ),
                  TextButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => ReservationEditor(reservation: r),
                    ),
                    child: Text(context.l10n.inventoryEditar),
                  ),
                  if (pastDue)
                    OperationButton(
                      label: context.l10n.reservationNoAsistio,
                      onPressed: () => service.markNoShow(r),
                    ),
                  OperationButton(
                    label: context.l10n.commonCancel,
                    onPressed: () async {
                      final reason = await showDialog<String>(
                        context: context,
                        builder: (_) => ReasonDialog(
                          title: context.l10n.reservationCancelarLaReservacion,
                          action: 'Cancelar reservación',
                        ),
                      );
                      if (reason != null) await service.cancel(r, reason);
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
