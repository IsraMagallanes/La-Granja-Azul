import '../models/cash_models.dart';
import '../models/payment_plan.dart';
import '../models/receipt_request.dart';
import '../models/tip.dart';

/// Contrato de acceso a datos de la caja (cajas, pagos y movimientos).
/// Lo implementa [FirestoreCashRepository]; las pruebas usan dobles.
abstract interface class CashRepository {
  /// La caja abierta ahora, o null si no hay ninguna (documento candado).
  Stream<CashBox?> watchOpenBox();
  Stream<List<CashBox>> watchBoxes();
  Stream<List<Payment>> watchPayments({String? boxId, DateTime? since});
  Stream<List<CashMovement>> watchMovements(String boxId);

  /// Propinas (no son ventas) de una caja o desde una fecha; sin las eliminadas.
  Stream<List<Tip>> watchTips({String? boxId, DateTime? since});

  Future<String> openBox(int initialCents, {required String actorUid});
  Future<void> addMovement(
    String boxId,
    MovementType type,
    int cents,
    String concept, {
    required String actorUid,
  });

  /// Cobra un pedido: crea el pago, lo pasa a «pagado» y libera su mesa en una
  /// sola transacción. Si algo falla no se aplica nada.
  ///
  /// [plan] reparte el total entre los métodos de pago; [receipt] es el
  /// comprobante que pidió el cliente (solo se registra la solicitud, pendiente
  /// de emisión).
  Future<void> charge({
    required String orderId,
    required PaymentPlan plan,
    required String actorUid,
    ReceiptRequest? receipt,
  });

  Future<void> closeBox(
    String boxId, {
    required int countedCents,
    required CashSummary summary,
    required String notes,
    required String actorUid,
  });
}
