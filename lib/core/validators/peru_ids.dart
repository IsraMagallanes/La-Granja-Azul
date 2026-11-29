/// Documentos de identidad tributaria del Perú. Solo comprueban el formato y el
/// dígito verificador: no consultan a la SUNAT ni confirman que el RUC exista.
abstract final class PeruIds {
  static final _digits11 = RegExp(r'^\d{11}$');
  static final _dni = RegExp(r'^\d{8}$');

  /// Prefijos de RUC vigentes: 10 persona natural, 15 y 17 otros, 16 no
  /// domiciliado y 20 persona jurídica.
  static const rucPrefixes = ['10', '15', '16', '17', '20'];
  static const _weights = [5, 4, 3, 2, 7, 6, 5, 4, 3, 2];

  /// RUC de 11 dígitos con prefijo conocido y dígito verificador (módulo 11).
  static bool isRuc(String? value) {
    final text = (value ?? '').trim();
    if (!_digits11.hasMatch(text)) return false;
    if (!rucPrefixes.contains(text.substring(0, 2))) return false;
    var sum = 0;
    for (var i = 0; i < 10; i++) {
      sum += (text.codeUnitAt(i) - 48) * _weights[i];
    }
    final check = (11 - sum % 11) % 10;
    return check == text.codeUnitAt(10) - 48;
  }

  static bool isDni(String? value) => _dni.hasMatch((value ?? '').trim());
}
