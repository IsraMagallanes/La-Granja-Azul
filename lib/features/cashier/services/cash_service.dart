import '../../../core/error/app_failure.dart';
import '../../orders/models/order_item.dart';
import '../../orders/models/restaurant_order.dart';
import '../../orders/repositories/order_repository.dart';
import '../models/cash_models.dart';
import '../models/payment_plan.dart';
import '../models/receipt_request.dart';
import '../models/tip.dart';
import '../repositories/cash_repository.dart';
import '../../../core/l10n/current_l10n.dart';

abstract final class CashValidation {
  static const maxInitial = 10000000; // S/ 100,000.00, igual que las reglas
  static const maxMovement = 10000000;

  static String? concept(String? value) {
    final length = (value ?? '').trim().length;
    return length < 3 || length > 120
        ? currentL10n.msgCashierConceptoDe3A
        : null;
  }

  static String? notes(String? value) => (value ?? '').trim().length > 200
      ? currentL10n.msgCashierMaximo200Caracteres
      : null;
}

/// Reglas de la caja: apertura, movimientos manuales, cobro de pedidos y cierre.
/// Valida los datos y delega la escritura en [CashRepository].
class CashService {
  CashService(this.repository, this.orders);
  final CashRepository repository;
  final OrderRepository orders;

  /// Pedidos que se están cobrando ahora mismo: un segundo intento (doble
  /// toque, dos pantallas) se rechaza antes de llegar a Firestore. La garantía
  /// definitiva es el documento `pagos/{pedido}`, que solo puede crearse una vez.
  final _charging = <String>{};

  Future<String> openBox(int initialCents, {required String actorUid}) async {
    if (initialCents < 0 || initialCents > CashValidation.maxInitial) {
      throw AppFailure(currentL10n.msgCashierElFondoInicialNo);
    }
    return repository.openBox(initialCents, actorUid: actorUid);
  }

  Future<void> addMovement(
    CashBox box,
    MovementType type,
    int cents,
    String concept, {
    required String actorUid,
  }) async {
    final error = CashValidation.concept(concept);
    if (error != null) throw AppFailure(error);
    if (cents < 1 || cents > CashValidation.maxMovement) {
      throw AppFailure(currentL10n.msgCashierElMontoNoEs);
    }
    return repository.addMovement(
      box.id,
      type,
      cents,
      concept.trim(),
      actorUid: actorUid,
    );
  }

  /// Total de un pedido: suma de sus detalles ya guardados (no cambian una vez
  /// registrado el pedido).
  Future<int> totalOf(RestaurantOrder order) async =>
      orderTotal(await orders.watchItems(order.id).first);

  /// Cobra un pedido entregado. El pago, el cierre del pedido y la liberación
  /// de la mesa los hace el repositorio en una sola transacción: si algo
  /// falla, la mesa sigue ocupada y no queda pago.
  ///
  /// [planFor] recibe el total real del pedido y devuelve el reparto entre
  /// métodos; así el total que se cobra es siempre el de los detalles guardados.
  /// Devuelve el vuelto.
  Future<int> charge({
    required RestaurantOrder order,
    required CashBox? box,
    required PaymentPlan Function(int total) planFor,
    required String actorUid,
    ReceiptRequest? receipt,
  }) async {
    if (box == null) throw AppFailure(currentL10n.msgCashierAbreLaCajaAntes);
    if (order.status == OrderStatus.pagado) {
      throw AppFailure(currentL10n.msgCashierEstePedidoYaFue);
    }
    if (order.status != OrderStatus.registrado ||
        order.kitchen != KitchenStatus.entregado) {
      throw AppFailure(currentL10n.msgCashierSoloSeCobranPedidos);
    }
    if (!_charging.add(order.id)) {
      throw AppFailure(currentL10n.cashierCobroEnCurso);
    }
    try {
      final total = await totalOf(order);
      if (total <= 0) throw AppFailure(currentL10n.msgCashierElPedidoNoTiene);
      final plan = planFor(total);
      if (plan.total != total) {
        throw AppFailure(currentL10n.cashierElTotalCambio);
      }
      final planError = plan.error;
      if (planError != null) throw AppFailure(planError);
      if (receipt != null) {
        final receiptError = ReceiptValidation.check(receipt);
        if (receiptError != null) throw AppFailure(receiptError);
      }
      await repository.charge(
        orderId: order.id,
        plan: plan,
        actorUid: actorUid,
        receipt: receipt,
      );
      return plan.change;
    } finally {
      _charging.remove(order.id);
    }
  }

  Future<void> closeBox(
    CashBox box, {
    required int countedCents,
    required List<Payment> payments,
    required List<CashMovement> movements,
    List<Tip> tips = const [],
    required String notes,
    required String actorUid,
  }) async {
    if (countedCents < 0) {
      throw AppFailure(currentL10n.msgCashierElEfectivoContadoNo);
    }
    final summary = CashSummary.from(
      initial: box.initial,
      payments: payments,
      movements: movements,
      tips: tips,
    );
    final difference = countedCents - summary.expectedCash;
    final error = CashValidation.notes(notes);
    if (error != null) throw AppFailure(error);
    if (difference != 0 && notes.trim().length < 3) {
      throw AppFailure(currentL10n.msgCashierHayDiferenciaEntreLo);
    }
    return repository.closeBox(
      box.id,
      countedCents: countedCents,
      summary: summary,
      notes: notes.trim(),
      actorUid: actorUid,
    );
  }
}
