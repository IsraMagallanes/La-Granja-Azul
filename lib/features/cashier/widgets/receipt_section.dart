import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../models/receipt_request.dart';

/// Estado editable de la solicitud de comprobante del cobro.
class ReceiptDraft {
  ReceiptType? type; // null = el cliente no pide comprobante
  final document = TextEditingController();
  final name = TextEditingController();
  final businessName = TextEditingController();
  final fiscalAddress = TextEditingController();

  void dispose() {
    document.dispose();
    name.dispose();
    businessName.dispose();
    fiscalAddress.dispose();
  }

  ReceiptRequest? toRequest() {
    final t = type;
    if (t == null) return null;
    return ReceiptRequest(
      type: t,
      document: document.text.trim(),
      name: t == ReceiptType.boleta ? name.text.trim() : '',
      businessName: t == ReceiptType.factura ? businessName.text.trim() : '',
      fiscalAddress: t == ReceiptType.factura ? fiscalAddress.text.trim() : '',
    );
  }
}

/// «Comprobante»: sin comprobante, boleta o factura. Solo recoge los datos del
/// cliente: la emisión electrónica no existe todavía, y así se dice en pantalla.
class ReceiptSection extends StatelessWidget {
  const ReceiptSection({
    super.key,
    required this.draft,
    required this.enabled,
    required this.onChanged,
  });

  final ReceiptDraft draft;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = draft.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.receiptComprobante,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              key: const ValueKey('receipt-none'),
              label: Text(l.receiptSinComprobante),
              selected: type == null,
              onSelected: enabled
                  ? (_) {
                      draft.type = null;
                      onChanged();
                    }
                  : null,
            ),
            for (final t in ReceiptType.values)
              ChoiceChip(
                key: ValueKey('receipt-${t.name}'),
                label: Text(t.label),
                selected: type == t,
                onSelected: enabled
                    ? (_) {
                        draft.type = t;
                        onChanged();
                      }
                    : null,
              ),
          ],
        ),
        if (type != null) ...[
          const SizedBox(height: 8),
          if (type == ReceiptType.boleta) ...[
            TextFormField(
              key: const ValueKey('receipt-dni'),
              controller: draft.document,
              enabled: enabled,
              keyboardType: TextInputType.number,
              maxLength: 8,
              decoration: InputDecoration(labelText: l.receiptDniOpcional),
              validator: ReceiptValidation.dni,
            ),
            TextFormField(
              key: const ValueKey('receipt-name'),
              controller: draft.name,
              enabled: enabled,
              maxLength: ReceiptValidation.maxName,
              decoration: InputDecoration(labelText: l.receiptNombreOpcional),
              validator: ReceiptValidation.optionalName,
            ),
          ] else ...[
            TextFormField(
              key: const ValueKey('receipt-ruc'),
              controller: draft.document,
              enabled: enabled,
              keyboardType: TextInputType.number,
              maxLength: 11,
              decoration: InputDecoration(labelText: l.receiptRuc),
              validator: ReceiptValidation.ruc,
            ),
            TextFormField(
              key: const ValueKey('receipt-business'),
              controller: draft.businessName,
              enabled: enabled,
              maxLength: ReceiptValidation.maxName,
              decoration: InputDecoration(labelText: l.receiptRazonSocial),
              validator: ReceiptValidation.businessName,
            ),
            TextFormField(
              key: const ValueKey('receipt-address'),
              controller: draft.fiscalAddress,
              enabled: enabled,
              maxLength: ReceiptValidation.maxAddress,
              decoration: InputDecoration(labelText: l.receiptDireccionFiscal),
              validator: ReceiptValidation.fiscalAddress,
            ),
          ],
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.warnBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 18, color: AppColors.warnFg),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.receiptAvisoPendiente,
                    style: TextStyle(color: AppColors.warnFg, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
