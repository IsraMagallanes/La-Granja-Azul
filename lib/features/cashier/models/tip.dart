import '../../../core/l10n/current_l10n.dart';
import '../../users/models/app_user.dart';
import 'cash_models.dart';

/// Propina que el cliente deja al cobrar. NO es venta: no entra en el total del
/// pedido, en el pago ni en el comprobante. Se guarda aparte (`propinas/{pedido}`).
class TipDraft {
  const TipDraft({required this.amount, required this.method});

  /// Centavos.
  final int amount;
  final PaymentMethod method;

  bool get isCash => method.isCash;
}

abstract final class TipValidation {
  /// Sin tarjeta ni pago mixto: la propina se deja en efectivo o por billetera.
  static const methods = [
    PaymentMethod.efectivo,
    PaymentMethod.yape,
    PaymentMethod.plin,
  ];
  static const max = 10000000; // S/ 100,000.00, igual que las reglas

  /// Motivo por el que la propina no se puede registrar, o `null`.
  static String? check(TipDraft tip) {
    if (tip.amount <= 0 || tip.amount > max) {
      return currentL10n.cashierPropinaInvalida;
    }
    if (!methods.contains(tip.method)) return currentL10n.cashierPropinaMetodo;
    return null;
  }
}

/// Una propina registrada, con el mesero que atendió y el cajero que la cobró.
class Tip {
  const Tip({
    required this.orderId,
    required this.tableId,
    required this.boxId,
    required this.amount,
    required this.method,
    required this.waiterId,
    required this.waiterName,
    required this.byName,
    this.at,
  });
  final String orderId;
  final String tableId;
  final String boxId;
  final int amount;
  final PaymentMethod method;
  final String waiterId;
  final String waiterName;
  final String byName;
  final DateTime? at;

  factory Tip.fromMap(String id, Map<String, dynamic> d) => Tip(
    orderId: id,
    tableId: (d['mesaId'] as String?) ?? '',
    boxId: d['cajaId'] as String,
    amount: d['monto'] as int,
    method: PaymentMethod.values.byName(d['metodo'] as String),
    waiterId: (d['meseroId'] as String?) ?? '',
    waiterName: (d['meseroNombre'] as String?) ?? '',
    byName: (d['cobradoPorNombre'] as String?) ?? '',
    at: toDateOrNull(d['creadoEn']),
  );

  /// Las propinas eliminadas (borrado lógico) no cuentan en ningún total.
  static bool isDeleted(Map<String, dynamic> d) => d['eliminado'] == true;
}
