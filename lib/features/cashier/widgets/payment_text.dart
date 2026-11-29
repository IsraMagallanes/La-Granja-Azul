import 'package:flutter/widgets.dart';

import '../../../core/format/money.dart';
import '../models/cash_models.dart';
import '../models/receipt_request.dart';

/// «Yape S/ 30.00 · Efectivo S/ 20.00»: cómo se repartió un pago.
String paymentBreakdownText(BuildContext context, Payment p) => [
  for (final e in p.breakdown.entries)
    '${e.key.label} ${context.money(e.value)}',
].join(' · ');

/// «Factura pendiente de emisión · Razón social (RUC …)».
String receiptSummaryText(BuildContext context, ReceiptRequest r) {
  final who = r.isInvoice
      ? '${r.businessName} (${r.document})'
      : [r.name, r.document].where((s) => s.isNotEmpty).join(' · ');
  return '${r.type.label} · ${r.status.label}${who.isEmpty ? '' : ' · $who'}';
}
