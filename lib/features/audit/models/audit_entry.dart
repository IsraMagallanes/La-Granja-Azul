import 'package:equatable/equatable.dart';

/// Registro inmutable de una acción administrativa (`auditoria/{id}`).
/// Guarda quién, cuándo, qué y qué campos cambiaron; nunca los motivos
/// confidenciales ni los valores de datos personales.
class AuditEntry extends Equatable {
  const AuditEntry({
    required this.id,
    required this.accion,
    required this.actorUid,
    required this.actorNombre,
    required this.objetivo,
    required this.creadoEn,
    this.campos = const [],
  });

  final String id;
  final String accion;
  final String actorUid;
  final String actorNombre;

  /// UID, documento o identificador de lo afectado.
  final String objetivo;
  final DateTime? creadoEn;
  final List<String> campos;

  static AuditEntry fromMap(String id, Map<String, dynamic> data) {
    DateTime? when;
    try {
      when = (data['creadoEn'] as dynamic)?.toDate() as DateTime?;
    } on NoSuchMethodError {
      when = null;
    }
    return AuditEntry(
      id: id,
      accion: (data['accion'] as String?) ?? '',
      actorUid: (data['actorUid'] as String?) ?? '',
      actorNombre: (data['actorNombre'] as String?) ?? '',
      objetivo: (data['objetivo'] as String?) ?? '',
      creadoEn: when,
      campos: [for (final c in (data['campos'] as List?) ?? const []) '$c'],
    );
  }

  @override
  List<Object?> get props => [
    id,
    accion,
    actorUid,
    actorNombre,
    objetivo,
    creadoEn,
    campos,
  ];
}

/// Acciones auditadas (valor guardado en `accion`).
abstract final class AuditAction {
  static const crearTrabajador = 'crear_trabajador';
  static const editarTrabajador = 'editar_trabajador';
  static const trasladarRestriccion = 'trasladar_restriccion';
  static const cambiarEstado = 'cambiar_estado';
  static const autorizarRegularizar = 'autorizar_regularizar';
  static const crearRestriccion = 'crear_restriccion';
  static const levantarRestriccion = 'levantar_restriccion';
  static const autorizarTerminal = 'autorizar_terminal';
  static const revocarTerminal = 'revocar_terminal';
  static const restablecerTerminal = 'restablecer_terminal';
  static const solicitarEliminacionTerminal = 'solicitar_eliminacion_terminal';
  static const eliminarTerminal = 'eliminar_terminal';
  static const guardarHorario = 'guardar_horario';
  static const configurarUbicacion = 'configurar_ubicacion';
  static const configurarNegocio = 'configurar_negocio';
  static const regularizarAsistencia = 'regularizar_asistencia';
  static const resolverCorreccion = 'resolver_correccion';
  static const eliminarCategoria = 'eliminar_categoria';
  static const eliminarPlato = 'eliminar_plato';
  static const eliminarMesa = 'eliminar_mesa';
  static const eliminarInsumo = 'eliminar_insumo';
  static const eliminarProveedor = 'eliminar_proveedor';
  static const eliminarCompra = 'eliminar_compra';
  static const eliminarReceta = 'eliminar_receta';
  static const eliminarUtensilio = 'eliminar_utensilio';
  static const crearUtensilio = 'crear_utensilio';
  static const editarUtensilio = 'editar_utensilio';
  static const colaborarPedido = 'colaborar_pedido';
  static const unirMesas = 'unir_mesas';
  static const separarMesas = 'separar_mesas';
  static const registrarPropina = 'registrar_propina';
  static const editarPropina = 'editar_propina';
  static const eliminarPropina = 'eliminar_propina';
}
