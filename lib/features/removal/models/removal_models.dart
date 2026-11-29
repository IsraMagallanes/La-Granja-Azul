/// Resultado de eliminar un registro.
class RemovalResult {
  const RemovalResult({required this.name, required this.logical});

  /// Nombre mostrado del registro eliminado.
  final String name;

  /// true: se ocultó conservando su historial; false: se borró del todo.
  final bool logical;
}

/// Un documento que se borra junto con el principal (índices, fotos, versiones
/// de costo) cuando la eliminación es física.
class RemovalExtra {
  const RemovalExtra(this.collection, this.id);
  final String collection;
  final String id;
}

/// Lo que el repositorio debe escribir, ya decidido por el servicio.
class RemovalRequest {
  const RemovalRequest({
    required this.collection,
    required this.id,
    required this.action,
    required this.logical,
    this.extras = const [],
  });

  final String collection;
  final String id;

  /// Acción de auditoría (`AuditAction.eliminar…`).
  final String action;
  final bool logical;

  /// Solo en eliminación física.
  final List<RemovalExtra> extras;
}
