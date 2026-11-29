import '../../../core/validators/validators.dart';
import '../../../core/l10n/current_l10n.dart';

/// Documento de identidad aceptado para el personal.
enum DocumentType {
  dni('dni'),
  ce('ce');

  const DocumentType(this.value);

  final String value;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    dni => currentL10n.enumDocumentTypeDni,
    ce => currentL10n.enumDocumentTypeCe,
  };

  static DocumentType? tryParse(Object? raw) {
    for (final type in values) {
      if (type.value == raw) return type;
    }
    return null;
  }

  /// Número en su forma canónica (sin espacios; CE en mayúsculas).
  String normalize(String raw) {
    final text = raw.trim();
    return this == ce ? text.toUpperCase() : text;
  }

  String? validate(String? number) => switch (this) {
    dni => Validators.dni(number),
    ce => Validators.carnetExtranjeria(number),
  };
}
