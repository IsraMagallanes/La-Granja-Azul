import '../../../core/l10n/current_l10n.dart';
import '../../../core/validators/peru_ids.dart';

/// Comprobante que pide el cliente al pagar.
enum ReceiptType {
  boleta,
  factura;

  String get label => switch (this) {
    boleta => currentL10n.receiptBoleta,
    factura => currentL10n.receiptFactura,
  };
}

/// Estado de una solicitud de comprobante. Hoy el sistema NO emite
/// comprobantes electrónicos (no hay integración con la SUNAT ni con un
/// proveedor autorizado): la única situación posible es «pendiente de emisión».
/// Cuando exista una integración, la emisión deberá guardarse aparte (el pago
/// es inmutable) y aquí se añadirán los estados que correspondan.
enum ReceiptStatus {
  pendienteEmision;

  String get label => currentL10n.receiptPendienteEmision;
}

/// Datos del cliente y tipo de comprobante solicitado. No contiene número de
/// comprobante, serie, QR, XML ni PDF: eso solo lo puede generar un emisor
/// autorizado.
class ReceiptRequest {
  const ReceiptRequest({
    required this.type,
    this.document = '',
    this.name = '',
    this.businessName = '',
    this.fiscalAddress = '',
    this.status = ReceiptStatus.pendienteEmision,
  });

  final ReceiptType type;
  final ReceiptStatus status;

  /// DNI (boleta, opcional) o RUC (factura, obligatorio).
  final String document;

  /// Nombre del cliente (boleta, opcional).
  final String name;

  /// Razón social y dirección fiscal (factura).
  final String businessName;
  final String fiscalAddress;

  bool get isInvoice => type == ReceiptType.factura;

  /// Quién figura como cliente, para listas y reportes.
  String get customerLabel => isInvoice
      ? businessName
      : (name.isNotEmpty ? name : currentL10n.receiptSinNombre);

  Map<String, dynamic> toMap() => {
    'tipo': type.name,
    'estado': status.name,
    if (document.isNotEmpty) 'documento': document,
    if (!isInvoice && name.isNotEmpty) 'nombre': name,
    if (isInvoice) 'razonSocial': businessName,
    if (isInvoice) 'direccionFiscal': fiscalAddress,
  };

  static ReceiptRequest? tryFromMap(Object? raw) {
    if (raw is! Map) return null;
    final type = ReceiptType.values.asNameMap()[raw['tipo']];
    if (type == null) return null;
    String text(String key) => (raw[key] as String?) ?? '';
    return ReceiptRequest(
      type: type,
      document: text('documento'),
      name: text('nombre'),
      businessName: text('razonSocial'),
      fiscalAddress: text('direccionFiscal'),
    );
  }
}

abstract final class ReceiptValidation {
  static const maxName = 120;
  static const maxAddress = 200;

  /// Cada validador devuelve `null` si el dato es válido.
  static String? dni(String? v) {
    final t = (v ?? '').trim();
    return t.isEmpty || PeruIds.isDni(t)
        ? null
        : currentL10n.receiptDniInvalido;
  }

  static String? ruc(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return currentL10n.receiptRucObligatorio;
    return PeruIds.isRuc(t) ? null : currentL10n.receiptRucInvalido;
  }

  static String? optionalName(String? v) => (v ?? '').trim().length > maxName
      ? currentL10n.receiptTextoLargo(maxName)
      : null;

  static String? businessName(String? v) {
    final t = (v ?? '').trim();
    if (t.length < 3) return currentL10n.receiptRazonObligatoria;
    return t.length > maxName ? currentL10n.receiptTextoLargo(maxName) : null;
  }

  static String? fiscalAddress(String? v) {
    final t = (v ?? '').trim();
    if (t.length < 5) return currentL10n.receiptDireccionObligatoria;
    return t.length > maxAddress
        ? currentL10n.receiptTextoLargo(maxAddress)
        : null;
  }

  /// Primer error de la solicitud completa, o `null` si es válida.
  static String? check(ReceiptRequest r) {
    if (r.isInvoice) {
      return ruc(r.document) ??
          businessName(r.businessName) ??
          fiscalAddress(r.fiscalAddress);
    }
    return dni(r.document) ?? optionalName(r.name);
  }
}
