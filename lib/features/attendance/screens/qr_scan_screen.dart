import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/time/lima_time.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../controllers/attendance_providers.dart';
import '../services/attendance_services.dart';
import '../services/scan_validator.dart';
import '../../../core/l10n/l10n.dart';

/// Escáner de asistencia (Mesero, Cocina y Cajero): abre la cámara, lee el QR
/// de un generador autorizado y registra la propia entrada o salida. No hay
/// selección manual: la jornada decide si es entrada o salida.
class QrScanScreen extends ConsumerStatefulWidget {
  const QrScanScreen({super.key});

  @override
  ConsumerState<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends ConsumerState<QrScanScreen> {
  static const _resultDuration = Duration(seconds: 4);

  MobileScannerController? _controller;
  bool _busy = false;
  ScanResult? _result;
  Timer? _clearTimer;
  String? _lastRaw;

  MobileScannerController get _scanner =>
      _controller ??= MobileScannerController(
        formats: const [BarcodeFormat.qrCode],
        detectionSpeed: DetectionSpeed.noDuplicates,
      );

  @override
  void dispose() {
    _clearTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture, Authenticated session) async {
    if (_busy) return;
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null) return;
    _lastRaw = raw;
    await _run(session, raw);
  }

  Future<void> _run(
    Authenticated session,
    String raw, {
    bool acceptImprecise = false,
  }) async {
    setState(() {
      _busy = true;
      _result = null;
    });
    final result = await ref
        .read(attendanceScanServiceProvider)
        .process(
          raw,
          scanner: session.user,
          acceptImprecise: acceptImprecise,
          // Si la sesión se cerró (o cambió) durante el proceso, no se escribe.
          stillSignedIn: () {
            final now = ref.read(sessionProvider).value;
            return now is Authenticated && now.user.uid == session.user.uid;
          },
        );
    if (!mounted) return;
    setState(() => _result = result);
    _clearTimer?.cancel();
    // Un fallo de ubicación espera la decisión del trabajador (reintentar).
    if (result.canRetry) return;
    _clearTimer = Timer(_resultDuration, _dismiss);
  }

  void _dismiss() {
    _clearTimer?.cancel();
    if (mounted) {
      setState(() {
        _result = null;
        _busy = false;
        _lastRaw = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).value;
    if (session is! Authenticated) return const SizedBox.shrink();
    // Defensa de interfaz: servicio y reglas de Firestore también lo impiden.
    if (!const QrPolicy().canScan(session.user.role)) {
      return Center(
        child: Text(context.l10n.attendanceTuRolNoRegistraAsistencia),
      );
    }
    final open = ref.watch(myStateProvider(session.user.uid)).value?.abierta;
    final next = open == true
        ? context.l10n.scanNextOut
        : context.l10n.scanNextIn;

    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _scanner,
          onDetect: (c) => _onDetect(c, session),
          errorBuilder: (context, error) => Center(
            child: Text(
              context.l10n.attendanceNoSePudoUsar(error.errorCode.name),
            ),
          ),
        ),
        if (_result == null)
          Align(
            alignment: Alignment.bottomCenter,
            child: _Hint(context.l10n.scanHint(next)),
          )
        else
          _ResultPanel(
            result: _result!,
            onRetry: _lastRaw == null ? null : () => _run(session, _lastRaw!),
            onAcceptImprecise: _lastRaw == null
                ? null
                : () => _run(session, _lastRaw!, acceptImprecise: true),
            onSettings: _result!.problem == null
                ? null
                : () => ref
                      .read(deviceLocatorProvider)
                      .openSettings(_result!.problem!),
            onCancel: _dismiss,
          ),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: Colors.black54,
    padding: const EdgeInsets.all(16),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontSize: 18),
    ),
  );
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.result,
    required this.onRetry,
    required this.onAcceptImprecise,
    required this.onSettings,
    required this.onCancel,
  });

  final ScanResult result;
  final VoidCallback? onRetry;
  final VoidCallback? onAcceptImprecise;
  final VoidCallback? onSettings;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final ok = result.success;
    final color = ok ? Colors.green.shade700 : Colors.red.shade700;
    final title = ok
        ? context.l10n.scanRecorded(result.type!.label)
        : context.l10n.attendanceNoSePudoRegistrar;
    final detail = ok ? LimaTime.formatDateTime(result.at!) : result.message;
    return ColoredBox(
      color: color.withValues(alpha: 0.94),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                ok ? Icons.check_circle : Icons.error,
                size: 96,
                color: Colors.white,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                detail,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: Colors.white),
              ),
              if (result.canRetry) ...[
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      key: const ValueKey('scan-retry'),
                      onPressed: onRetry,
                      child: Text(context.l10n.commonRetry),
                    ),
                    if (onSettings != null)
                      OutlinedButton(
                        key: const ValueKey('scan-settings'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        onPressed: onSettings,
                        child: Text(context.l10n.attendanceAbrirAjustes),
                      ),
                    if (result.lowPrecision)
                      OutlinedButton(
                        key: const ValueKey('scan-accept'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        onPressed: onAcceptImprecise,
                        child: Text(
                          context.l10n.attendanceRegistrarPendienteDeRevision,
                        ),
                      ),
                    TextButton(
                      key: const ValueKey('scan-cancel'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      onPressed: onCancel,
                      child: Text(context.l10n.commonCancel),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
