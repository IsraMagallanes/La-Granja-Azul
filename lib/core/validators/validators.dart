import '../../core/l10n/current_l10n.dart';

/// Validadores de formularios reutilizables. Devuelven `null` si es válido.
abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(String? value, {String? field}) {
    if (value == null || value.trim().isEmpty) {
      return currentL10n.msgCommonEsObligatorio(
        field ?? currentL10n.fieldThisField,
      );
    }
    return null;
  }

  static String? email(String? value) {
    final empty = required(value, field: currentL10n.msgCommonElCorreo);
    if (empty != null) return empty;
    if (!_email.hasMatch(value!.trim())) {
      return currentL10n.msgCommonIngresaUnCorreoValido;
    }
    return null;
  }

  static String? password(String? value) {
    final empty = required(value, field: currentL10n.msgCommonLaContrasena);
    if (empty != null) return empty;
    if (value!.length < 6) return currentL10n.msgCommonMinimo6Caracteres;
    return null;
  }

  // --- Datos de personal. Las mismas expresiones viven en firestore.rules;
  // mantenerlas alineadas.
  static final _dni = RegExp(r'^\d{8}$');
  static final _carnetExtranjeria = RegExp(r'^[A-Z0-9]{9,12}$');
  static final _celular = RegExp(r'^9\d{8}$');
  static final _persona = RegExp(
    r"^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ][A-Za-zÁÉÍÓÚÜÑáéíóúüñ .'-]*$",
  );

  static String? dni(String? value) {
    final empty = required(value, field: currentL10n.msgCommonElDni);
    if (empty != null) return empty;
    return _dni.hasMatch(value!.trim())
        ? null
        : currentL10n.msgCommonElDniDebeTener;
  }

  /// Carné de extranjería: 9 a 12 caracteres alfanuméricos.
  static String? carnetExtranjeria(String? value) {
    final empty = required(
      value,
      field: currentL10n.msgCommonElCarneDeExtranjeria,
    );
    if (empty != null) return empty;
    return _carnetExtranjeria.hasMatch(value!.trim().toUpperCase())
        ? null
        : currentL10n.msgCommonElCarneDebeTener;
  }

  /// Celular peruano sin prefijo: 9 dígitos que empiezan con 9 (+51).
  static String? celular(String? value) {
    final empty = required(value, field: currentL10n.msgCommonElCelular);
    if (empty != null) return empty;
    return _celular.hasMatch(value!.trim())
        ? null
        : currentL10n.msgCommonElCelularDebeTener;
  }

  static String? celularOpcional(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return celular(value);
  }

  static String? persona(String? value, {String? field}) {
    final label = field ?? currentL10n.fieldName;
    final empty = required(value, field: label);
    if (empty != null) return empty;
    final text = value!.trim();
    if (text.length < 2 || text.length > 60 || !_persona.hasMatch(text)) {
      return currentL10n.msgCommonNoEsValido(label);
    }
    return null;
  }

  static String? motivo(String? value, {int min = 10}) {
    final empty = required(value, field: currentL10n.msgCommonElMotivo);
    if (empty != null) return empty;
    return value!.trim().length >= min
        ? null
        : currentL10n.msgCommonDescribeElMotivoMinimo(min);
  }
}
