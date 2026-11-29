import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/time/lima_time.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../roles/controllers/role_providers.dart';
import '../../roles/models/permission.dart';
import '../../users/models/app_user.dart';
import '../controllers/attendance_providers.dart';
import '../models/attendance_models.dart';
import '../widgets/correction_request_dialog.dart';
import '../../../core/l10n/l10n.dart';

/// Mi asistencia: estado de la jornada, historial, turno y correcciones. Aquí
/// NO se genera ningún QR: quien lo muestra (Superadmin, Admin, Cajero) lo hace
/// en «Generar QR»; quien registra su entrada o salida (Mesero, Cocina, Cajero)
/// lo hace escaneándolo en «Escanear asistencia».
class MyAttendanceScreen extends ConsumerWidget {
  const MyAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    if (session is! Authenticated) return const SizedBox.shrink();
    final user = session.user;
    final permissions = ref.watch(permissionServiceProvider);
    final canScan = permissions.can(user.role, Permission.scanAttendanceQr);
    final canGenerate = permissions.can(
      user.role,
      Permission.generateAttendanceQr,
    );
    final state = ref.watch(myStateProvider(user.uid)).value;
    final history = ref.watch(myHistoryProvider(user.uid));
    final corrections =
        ref.watch(myCorrectionsProvider(user.uid)).value ?? const [];
    final schedules = ref.watch(schedulesProvider).value ?? const [];
    final schedule = schedules.where((s) => s.id == user.horarioId).firstOrNull;
    final open = state?.abierta ?? false;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  open
                      ? context.l10n.attendanceJornadaEnCurso
                      : context.l10n.attendanceSinJornadaAbierta,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (schedule != null)
                  Text(
                    context.l10n.attendanceShiftLine(
                      '${schedule.nombre} · ${schedule.horaInicio}–${schedule.horaFin}',
                      schedule.esNocturno
                          ? context.l10n.attendanceNightSuffix
                          : '',
                    ),
                  ),
                if (canScan) ...[
                  const SizedBox(height: 4),
                  Text(context.l10n.attendanceEscaneaElQrDe),
                  if (!session.onShift)
                    Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        context.l10n.attendanceRegistraTuEntradaPara,
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
                if (canScan || canGenerate) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      if (canScan)
                        FilledButton.icon(
                          onPressed: () => context.go(AppRoute.scanQr.path),
                          icon: const Icon(Icons.qr_code_scanner),
                          label: Text(
                            context.l10n.attendanceEscanearQrDeAsistencia,
                          ),
                        ),
                      if (canGenerate)
                        OutlinedButton.icon(
                          onPressed: () => context.go(AppRoute.generateQr.path),
                          icon: const Icon(Icons.qr_code_2),
                          label: Text(
                            context.l10n.attendanceMostrarQrDeAsistencia,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.attendanceMiHistorial,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton.icon(
              onPressed: () => _requestCorrection(context, ref, user),
              icon: const Icon(Icons.edit_note),
              label: Text(context.l10n.attendanceSolicitarCorreccion),
            ),
          ],
        ),
        history.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(ErrorMapper.map(e).message),
          data: (records) => records.isEmpty
              ? Text(context.l10n.attendanceAunNoTienesMarcaciones)
              : Column(
                  children: [for (final r in records) _RecordTile(record: r)],
                ),
        ),
        if (corrections.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.attendanceMisSolicitudes,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final c in corrections)
            ListTile(
              dense: true,
              title: Text('${c.fecha} · ${c.tipo}'),
              subtitle: Text(
                c.respuesta == null
                    ? c.motivo
                    : context.l10n.attendanceWithReply(c.motivo, c.respuesta!),
              ),
              trailing: Chip(label: Text(c.estado.label)),
            ),
        ],
      ],
    );
  }

  Future<void> _requestCorrection(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
  ) async {
    final result = await CorrectionRequestDialog.show(context);
    if (result == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await ref
          .read(attendanceSelfServiceProvider)
          .requestCorrection(
            worker: user,
            fecha: result.fecha,
            tipo: result.tipo,
            motivo: result.motivo,
          );
      messenger.showSnackBar(SnackBar(content: Text(l10n.forgotSentSubtitle)));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ErrorMapper.map(e).message)),
      );
    }
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record});

  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final out = record.salida == null
        ? context.l10n.attendanceInProgress
        : LimaTime.formatTime(record.salida!);
    return ListTile(
      dense: true,
      leading: Icon(
        record.regularizada ? Icons.edit_calendar : Icons.qr_code_2,
      ),
      title: Text(
        '${LimaTime.dateKey(record.entrada)} · '
        '${LimaTime.formatTime(record.entrada)} → $out',
      ),
      subtitle: Text(
        record.regularizada
            ? '${record.origen.label}: ${record.motivo ?? ''}'
            : 'QR',
      ),
    );
  }
}
