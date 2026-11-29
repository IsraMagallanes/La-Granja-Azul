import '../../../core/l10n/current_l10n.dart';
import 'cash_models.dart';
import 'tip.dart';

/// Cómo se reparte el total de una venta entre los métodos de pago. Los
/// importes son centavos aplicados a la venta (no lo entregado por el cliente):
/// el vuelto sale solo del efectivo y se calcula con [change].
class PaymentPlan {
  const PaymentPlan({
    required this.total,
    required this.lines,
    this.cashReceived,
    this.tip,
  });

  final int total;

  /// Importe aplicado por método; un método aparece una sola vez.
  final Map<PaymentMethod, int> lines;

  /// Efectivo entregado por el cliente; `null` = justo lo que corresponde.
  /// Cubre el efectivo de la venta más la propina si esta también es en efectivo.
  final int? cashReceived;

  /// Propina opcional. No forma parte de [total] ni de [lines]: la venta cuadra
  /// sola; la propina solo suma al efectivo que entrega el cliente (y al vuelto).
  final TipDraft? tip;

  bool get isMixed => lines.length > 1;

  /// Método único, o `null` si el pago es mixto.
  PaymentMethod? get single => isMixed ? null : lines.keys.first;

  int get assigned => lines.values.fold(0, (a, b) => a + b);

  /// Lo que falta por asignar (negativo si se excede).
  int get remaining => total - assigned;

  int get cashAmount => lines[PaymentMethod.efectivo] ?? 0;

  /// Propina entregada en efectivo (0 si no hay o es por Yape/Plin).
  int get cashTip => (tip?.isCash ?? false) ? tip!.amount : 0;

  /// Efectivo que debe entregar el cliente: venta en efectivo más propina en efectivo.
  int get cashDue => cashAmount + cashTip;

  /// Vuelto: efectivo entregado menos el efectivo que corresponde (consumo + propina).
  int get change {
    final received = cashReceived;
    if (received == null || cashDue == 0) return 0;
    return received - cashDue;
  }

  /// Total que debe recibir el cajero: consumo más propina.
  int get totalWithTip => total + (tip?.amount ?? 0);

  /// Vuelto que se guarda en el pago: solo si la venta tiene efectivo (así lo
  /// exigen las reglas). Con venta sin efectivo y propina en efectivo el vuelto
  /// existe en la caja pero no se asocia a la venta.
  int get saleChange => cashAmount > 0 ? change : 0;

  /// Total recibido del cliente aplicado a la venta (importe más el vuelto). La
  /// propina en efectivo no se mezcla aquí: vive en su propio registro.
  int get receivedTotal => total + saleChange;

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
    final tipError = tip == null ? null : TipValidation.check(tip!);
    if (tipError != null) return tipError;
    if (cashDue > 0) {
      final received = cashReceived;
      if (received != null && received < cashDue) {
        return currentL10n.msgCashierElEfectivoRecibidoNo;
      }
    }
    return null;
  }

  static String _money(int cents) => 'S/ ${(cents / 100).toStringAsFixed(2)}';
}
