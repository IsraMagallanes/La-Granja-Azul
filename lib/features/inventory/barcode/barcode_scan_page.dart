import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/theme/app_colors.dart';
import 'barcode_code.dart';
import '../../../core/l10n/l10n.dart';

/// Lee un código de barras (EAN-13, EAN-8 o UPC) con la cámara, sin conexión
/// (la lectura es local), o permite escribirlo. Devuelve el código canónico
/// con `Navigator.pop`, o `null` si se cancela.
class BarcodeScanPage extends StatefulWidget {
  const BarcodeScanPage({super.key});

  @override
  State<BarcodeScanPage> createState() => _BarcodeScanPageState();
}

class _BarcodeScanPageState extends State<BarcodeScanPage> {
  MobileScannerController? _controller;
  final _manual = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _done = false;
  String? _message;
  String? _lastRejected;

  MobileScannerController get _scanner =>
      _controller ??= MobileScannerController(
        formats: const [
          BarcodeFormat.ean13,
          BarcodeFormat.ean8,
          BarcodeFormat.upcA,
          BarcodeFormat.upcE,
        ],
        detectionSpeed: DetectionSpeed.noDuplicates,
      );

  @override
  void dispose() {
    _controller?.dispose();
    _manual.dispose();
    super.dispose();
  }

  /// Una sola lectura por escaneo: tras aceptar un código se ignora el resto.
  void _accept(String code) {
    if (_done) return;
    _done = true;
    Navigator.of(context).pop(code);
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      final code = BarcodeCode.normalize(raw);
      if (code != null) return _accept(code);
      if (raw != null && raw != _lastRejected) {
        _lastRejected = raw;
        setState(() => _message = context.l10n.barcodeInvalidRetry);
      }
    }
  }

  void _submitManual() {
    if (!_form.currentState!.validate()) return;
    _accept(BarcodeCode.normalize(_manual.text)!);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.inventoryEscanearCodigoDeBarras),
      leading: IconButton(
        key: const ValueKey('scan-cancel'),
        tooltip: context.l10n.commonCancel,
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.of(context).pop(),
      ),
    ),
    body: Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              MobileScanner(
                controller: _scanner,
                onDetect: _onDetect,
                errorBuilder: (context, error) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      context.l10n.inventoryNoSePudoUsar(error.errorCode.name),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              if (_message != null)
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.dangerBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _message!,
                      style: TextStyle(color: AppColors.dangerFg),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Material(
          color: AppColors.surface,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _form,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('manual-code'),
                        controller: _manual,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: context.l10n.inventoryOEscribeElCodigo,
                          hintText: context.l10n.inventoryEan13Ean8OUpc,
                        ),
                        validator: BarcodeCode.validate,
                        onFieldSubmitted: (_) => _submitManual(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: FilledButton(
                        key: const ValueKey('manual-code-ok'),
                        onPressed: _submitManual,
                        child: Text(context.l10n.barcodeUse),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
