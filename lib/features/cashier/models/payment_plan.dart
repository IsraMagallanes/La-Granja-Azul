import '../../../core/l10n/current_l10n.dart';
import 'cash_models.dart';

/// Cómo se reparte el total de una venta entre los métodos de pago. Los
/// importes son centavos aplicados a la venta (no lo entregado por el cliente):
/// el vuelto sale solo del efectivo y se calcula con [change].
class PaymentPlan {
  const PaymentPlan({
    required this.total,
    required this.lines,
    this.cashReceived,
  });

  final int total;

  /// Importe aplicado por método; un método aparece una sola vez.
  final Map<PaymentMethod, int> lines;

  /// Efectivo entregado por el cliente; `null` = justo lo que corresponde.
  final int? cashReceived;

  bool get isMixed => lines.length > 1;

  /// Método único, o `null` si el pago es mixto.
  PaymentMethod? get single => isMixed ? null : lines.keys.first;

  int get assigned => lines.values.fold(0, (a, b) => a + b);

  /// Lo que falta por asignar (negativo si se excede).
  int get remaining => total - assigned;

  int get cashAmount => lines[PaymentMethod.efectivo] ?? 0;

  /// Vuelto: efectivo entregado menos el efectivo que corresponde.
  int get change {
    final received = cashReceived;
    if (received == null || cashAmount == 0) return 0;
    return received - cashAmount;
  }

  /// Total recibido del cliente (importe de la venta más el vuelto).
  int get receivedTotal => total + change;

  /// Primer problema del reparto, o `null` si se puede cobrar.
  String? get error {
    if (total <= 0) return currentL10n.msgCashierElPedidoNoTiene;
    if (lines.isEmpty) return currentL10n.cashierEligeUnMetodo;
    for (final amount in lines.values) {
      if (amount <= 0) return currentL10n.cashierImporteCero;
    }
    if (remaining > 0) {
      return currentL10n.cashierPagoIncompleto(_money(remaining));
    }
    if (remaining < 0) {
      return currentL10n.cashierPagoExcede(_money(-remaining));
    }
    if (cashAmount > 0) {
      final received = cashReceived;
      if (received != null && received < cashAmount) {
        return currentL10n.msgCashierElEfectivoRecibidoNo;
      }
    }
    return null;
  }

  static String _money(int cents) => 'S/ ${(cents / 100).toStringAsFixed(2)}';
}
