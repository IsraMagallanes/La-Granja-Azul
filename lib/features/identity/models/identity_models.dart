/// Documento de identidad que se puede consultar.
enum IdentityKind {
  dni,
  ce;

  String get label => this == dni ? 'DNI' : 'carné de extranjería';
}

/// Datos de identidad devueltos por un proveedor. Solo nombres y apellidos:
/// es lo único que el sistema usa y lo mínimo necesario.
class IdentityPerson {
  const IdentityPerson({
    required this.numero,
    required this.nombres,
    required this.apellidoPaterno,
    required this.apellidoMaterno,
  });

  final String numero;
  final String nombres;
  final String apellidoPaterno;
  final String apellidoMaterno;

  String get apellidos =>
      [apellidoPaterno, apellidoMaterno].where((p) => p.isNotEmpty).join(' ');
}

enum IdentityFailureKind {
  /// Formato inválido para el tipo de documento (no se llegó a consultar).
  invalidNumber,

  /// El proveedor respondió que no existe el documento.
  notFound,

  /// No hay servicio configurado (falta la URL del servidor intermedio).
  notConfigured,

  /// Sesión no válida o vencida (el servidor rechazó el token).
  unauthorized,

  /// Sesión válida pero sin rol autorizado para consultar.
  forbidden,

  /// Cuota mensual agotada o límite de peticiones.
  quota,

  /// Sin respuesta, tiempo agotado o error del proveedor.
  unavailable,
}

/// Fallo de consulta. Nunca debe impedir el registro manual.
class IdentityLookupException implements Exception {
  const IdentityLookupException(this.kind, this.message);

  final IdentityFailureKind kind;
  final String message;

  @override
  String toString() => message;
}
