import '../../../core/l10n/current_l10n.dart';

/// Códigos de barras de productos (GTIN): EAN-13, EAN-8 y UPC (A y E).
///
/// El código canónico es el que se guarda y se compara: GTIN-13 (un UPC-A de
/// 12 dígitos es el mismo producto que su EAN-13 con un 0 delante) o EAN-8.
abstract final class BarcodeCode {
  /// Dígito verificador GTIN para [body] (sin el dígito final).
  static int checkDigit(String body) {
    var sum = 0;
    for (var i = 0; i < body.length; i++) {
      final digit = body.codeUnitAt(body.length - 1 - i) - 48;
      sum += digit * (i.isEven ? 3 : 1);
    }
    return (10 - sum % 10) % 10;
  }

  static bool _checksumOk(String digits) =>
      checkDigit(digits.substring(0, digits.length - 1)) ==
      digits.codeUnitAt(digits.length - 1) - 48;

  /// Expande un UPC-E de 8 dígitos a UPC-A de 12, o `null` si no es válido.
  static String? _expandUpcE(String upcE) {
    if (upcE.length != 8 || (upcE[0] != '0' && upcE[0] != '1')) return null;
    final n = upcE[0];
    final d = upcE.substring(1, 7);
    final check = upcE[7];
    final String body;
    switch (d[5]) {
      case '0' || '1' || '2':
        body = '$n${d.substring(0, 2)}${d[5]}0000${d.substring(2, 5)}';
      case '3':
        body = '$n${d.substring(0, 3)}00000${d.substring(3, 5)}';
      case '4':
        body = '$n${d.substring(0, 4)}00000${d[4]}';
      default:
        body = '$n${d.substring(0, 5)}0000${d[5]}';
    }
    final upcA = '$body$check';
    return _checksumOk(upcA) ? upcA : null;
  }

  /// Código canónico, o `null` si [raw] no es un EAN-13, EAN-8 o UPC válido
  /// (longitud y dígito verificador).
  static String? normalize(String? raw) {
    final text = (raw ?? '').trim().replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^[0-9]+$').hasMatch(text)) return null;
    switch (text.length) {
      case 13:
        return _checksumOk(text) ? text : null;
      case 12:
        return _checksumOk(text) ? '0$text' : null;
      case 8:
        if (_checksumOk(text)) return text; // EAN-8
        final upcA = _expandUpcE(text);
        return upcA == null ? null : '0$upcA';
      default:
        return null;
    }
  }

  /// Mensaje de error para un campo de captura manual; `null` si es válido.
  static String? validate(String? raw) {
    if ((raw ?? '').trim().isEmpty) {
      return currentL10n.msgInventoryIngresaElCodigoDe;
    }
    return normalize(raw) == null
        ? currentL10n.msgInventoryCodigoNoValidoUsa
        : null;
  }
}
