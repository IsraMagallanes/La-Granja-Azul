import '../../users/models/app_user.dart';
import '../../../core/l10n/current_l10n.dart';
import 'receipt_request.dart';
import 'tip.dart';

/// Todos los montos de Caja son enteros en centavos de sol (sin errores de
/// redondeo binario). La interfaz los muestra con `soles()`.
abstract final class Money {
  /// «12», «12.5», «12,50» → centavos; null si no es un monto válido (máximo
  /// 7 enteros y 2 decimales, sin signo).
  static int? parse(String? text) {
    final t = (text ?? '').trim().replaceAll(',', '.');
    if (!RegExp(r'^\d{1,7}(\.\d{1,2})?$').hasMatch(t)) return null;
    final parts = t.split('.');
    final decimals = parts.length == 1 ? '00' : parts[1].padRight(2, '0');
    return int.parse(parts[0]) * 100 + int.parse(decimals);
  }

  static String? validate(String? text, {bool allowZero = false}) {
    final cents = parse(text);
    if (cents == null) return currentL10n.msgCashierMontoValidoPEj;
    if (!allowZero && cents == 0) return currentL10n.msgCashierDebeSerMayorQue;
    return null;
  }
}

enum PaymentMethod {
  efectivo,
  tarjeta,
  yape,
  plin;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    efectivo => currentL10n.enumPaymentMethodEfectivo,
    tarjeta => currentL10n.enumPaymentMethodTarjeta,
    yape => currentL10n.enumPaymentMethodYape,
    plin => currentL10n.enumPaymentMethodPlin,
  };
  bool get isCash => this == efectivo;
}

class Payment {
  const Payment({
    required this.orderId,
    required this.tableId,
    required this.boxId,
    required this.total,
    required this.method,
    required this.received,
    required this.change,
    required this.byName,
    required this.breakdown,
    this.receipt,
    this.at,
  });
  final String orderId;
  final String tableId;
  final String boxId;
  final int total;

  /// El método único del pago; `null` si el pago fue mixto (ver [breakdown]).
  final PaymentMethod? method;
  final int received;
  final int change;
  final String byName;

  /// Importe aplicado a la venta por método (la suma es [total]). Los pagos
  /// anteriores al pago mixto no lo guardan: se deriva de su método único.
  final Map<PaymentMethod, int> breakdown;

  /// Comprobante solicitado por el cliente (pendiente de emisión), si pidió uno.
  final ReceiptRequest? receipt;
  final DateTime? at;

  bool get isMixed => method == null;

  /// Importe cobrado con [m] (0 si no se usó).
  int amountIn(PaymentMethod m) => breakdown[m] ?? 0;

  /// «Yape» o «Mixto (Yape + Efectivo)».
  String get methodLabel => isMixed
      ? currentL10n.cashierMixtoDetalle(
          breakdown.keys.map((m) => m.label).join(' + '),
        )
      : method!.label;

  /// Los pedidos sin mesa y para llevar se cobran con `mesaId` vacío.
  String get placeLabel => tableId.isEmpty
      ? currentL10n.msgCashierSinMesa
      : currentL10n.tableMesa(tableId);

  factory Payment.fromMap(String id, Map<String, dynamic> d) {
    final total = d['total'] as int;
    final raw = d['metodo'] as String;
    final method = raw == 'mixto' ? null : PaymentMethod.values.byName(raw);
    final stored = d['desglose'];
    final breakdown = <PaymentMethod, int>{
      if (stored is Map)
        for (final e in stored.entries)
          PaymentMethod.values.byName(e.key as String): e.value as int
      else
        method!: total,
    };
    return Payment(
      orderId: id,
      tableId: d['mesaId'] as String,
      boxId: d['cajaId'] as String,
      total: total,
      method: method,
      received: d['recibido'] as int,
      change: d['vuelto'] as int,
      byName: (d['cobradoPorNombre'] as String?) ?? '',
      breakdown: breakdown,
      receipt: ReceiptRequest.tryFromMap(d['comprobante']),
      at: toDateOrNull(d['creadoEn']),
    );
  }
}

enum MovementType {
  ingreso,
  egreso;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    ingreso => currentL10n.enumMovementTypeIngreso,
    egreso => currentL10n.enumMovementTypeEgreso,
  };
}

class CashMovement {
  const CashMovement({
    required this.id,
    required this.boxId,
    required this.type,
    required this.amount,
    required this.concept,
    required this.byName,
    this.at,
  });
  final String id;
  final String boxId;
  final MovementType type;
  final int amount;
  final String concept;
  final String byName;
  final DateTime? at;

  factory CashMovement.fromMap(String id, Map<String, dynamic> d) =>
      CashMovement(
        id: id,
        boxId: d['cajaId'] as String,
        type: MovementType.values.byName(d['tipo'] as String),
        amount: d['monto'] as int,
        concept: d['concepto'] as String,
        byName: (d['creadoPorNombre'] as String?) ?? '',
        at: toDateOrNull(d['creadoEn']),
      );
}

/// Una caja: desde que se abre hasta que se cierra. Los campos de cierre solo
/// existen cuando está cerrada.
class CashBox {
  const CashBox({
    required this.id,
    required this.openedBy,
    required this.openedByName,
    required this.initial,
    required this.closed,
    this.openedAt,
    this.closedByName,
    this.closedAt,
    this.expected,
    this.counted,
    this.difference,
    this.cashSales,
    this.otherSales,
    this.income,
    this.expenses,
    this.salesCount,
    this.tips = const {},
    this.closeNotes = '',
  });
  final String id;
  final String openedBy;
  final String openedByName;
  final int initial;
  final bool closed;
  final DateTime? openedAt;
  final String? closedByName;
  final DateTime? closedAt;
  final int? expected;
  final int? counted;
  final int? difference;
  final int? cashSales;
  final int? otherSales;
  final int? income;
  final int? expenses;
  final int? salesCount;

  /// Propinas de la caja por método (solo las cajas cerradas con propinas).
  final Map<PaymentMethod, int> tips;
  final String closeNotes;

  int get tipsTotal => tips.values.fold(0, (a, b) => a + b);

  factory CashBox.fromMap(String id, Map<String, dynamic> d) => CashBox(
    id: id,
    openedBy: d['abiertaPor'] as String,
    openedByName: (d['abiertaPorNombre'] as String?) ?? '',
    initial: d['montoInicial'] as int,
    closed: d['estado'] == 'cerrada',
    openedAt: toDateOrNull(d['abiertaEn']),
    closedByName: d['cerradaPorNombre'] as String?,
    closedAt: toDateOrNull(d['cerradaEn']),
    expected: d['esperadoEfectivo'] as int?,
    counted: d['montoContado'] as int?,
    difference: d['diferencia'] as int?,
    cashSales: d['ventasEfectivo'] as int?,
    otherSales: d['ventasOtros'] as int?,
    income: d['ingresos'] as int?,
    expenses: d['egresos'] as int?,
    salesCount: d['cantidadVentas'] as int?,
    tips: {
      if (d['propinas'] is Map)
        for (final e in (d['propinas'] as Map).entries)
          PaymentMethod.values.byName(e.key as String): e.value as int,
    },
    closeNotes: (d['notasCierre'] as String?) ?? '',
  );
}

/// Totales de una caja a partir de sus pagos, propinas y movimientos. El
/// efectivo esperado es lo que debería haber en el cajón: fondo inicial + ventas
/// en efectivo (ya sin vuelto) + propinas en efectivo + ingresos − egresos. Las
/// propinas NO son ventas: no suman a [totalSales] ni a [salesCount].
class CashSummary {
  const CashSummary({
    required this.initial,
    required this.cashSales,
    required this.otherSales,
    required this.income,
    required this.expenses,
    required this.salesCount,
    required this.byMethod,
    this.mixedCount = 0,
    this.countByMethod = const {},
    this.tipsByMethod = const {
      PaymentMethod.efectivo: 0,
      PaymentMethod.yape: 0,
      PaymentMethod.plin: 0,
    },
    this.tipsCount = 0,
  });

  final int initial;
  final int cashSales;
  final int otherSales;
  final int income;
  final int expenses;
  final int salesCount;

  /// Importe por método: cada pago mixto se reparte entre los métodos que usó,
  /// así la suma sigue siendo el total vendido (nunca se cuenta dos veces).
  final Map<PaymentMethod, int> byMethod;

  /// Pagos mixtos y pagos que incluyeron cada método.
  final int mixedCount;
  final Map<PaymentMethod, int> countByMethod;

  /// Propinas por método (efectivo, Yape y Plin) y cuántas fueron.
  final Map<PaymentMethod, int> tipsByMethod;
  final int tipsCount;

  int get totalSales => cashSales + otherSales;
  int get cashTips => tipsByMethod[PaymentMethod.efectivo] ?? 0;

  /// Propinas que no pasan por el cajón (Yape y Plin).
  int get otherTips => tipsTotal - cashTips;
  int get tipsTotal => tipsByMethod.values.fold(0, (a, b) => a + b);
  int get expectedCash => initial + cashSales + cashTips + income - expenses;

  factory CashSummary.from({
    required int initial,
    required Iterable<Payment> payments,
    required Iterable<CashMovement> movements,
    Iterable<Tip> tips = const [],
  }) {
    final tipsByMethod = {for (final m in TipValidation.methods) m: 0};
    var tipsCount = 0;
    for (final t in tips) {
      tipsByMethod[t.method] = (tipsByMethod[t.method] ?? 0) + t.amount;
      tipsCount++;
    }
    final byMethod = {for (final m in PaymentMethod.values) m: 0};
    final counts = {for (final m in PaymentMethod.values) m: 0};
    var count = 0;
    var mixed = 0;
    for (final p in payments) {
      for (final e in p.breakdown.entries) {
        byMethod[e.key] = byMethod[e.key]! + e.value;
        counts[e.key] = counts[e.key]! + 1;
      }
      if (p.isMixed) mixed++;
      count++;
    }
    final cash = byMethod[PaymentMethod.efectivo]!;
    final all = byMethod.values.fold(0, (a, b) => a + b);
    int sum(MovementType t) =>
        movements.where((m) => m.type == t).fold(0, (a, m) => a + m.amount);
    return CashSummary(
      initial: initial,
      cashSales: cash,
      otherSales: all - cash,
      income: sum(MovementType.ingreso),
      expenses: sum(MovementType.egreso),
      salesCount: count,
      byMethod: byMethod,
      mixedCount: mixed,
      countByMethod: counts,
      tipsByMethod: tipsByMethod,
      tipsCount: tipsCount,
    );
  }
}
