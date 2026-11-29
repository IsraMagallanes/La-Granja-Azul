import '../../users/models/app_user.dart';
import '../../../core/l10n/current_l10n.dart';

enum OrderStatus {
  abierto,
  registrado,
  pagado,
  cancelado;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    abierto => currentL10n.enumOrderStatusAbierto,
    registrado => currentL10n.enumOrderStatusRegistrado,
    pagado => currentL10n.enumOrderStatusPagado,
    cancelado => currentL10n.enumOrderStatusCancelado,
  };
}

/// Avance de un pedido registrado en la cocina. Un pedido registrado antes de
/// la Fase 5 (sin el campo) cuenta como pendiente.
enum KitchenStatus {
  pendiente,
  preparando,
  listo,
  entregado;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    pendiente => currentL10n.enumKitchenStatusPendiente,
    preparando => currentL10n.enumKitchenStatusPreparando,
    listo => currentL10n.enumKitchenStatusListo,
    entregado => currentL10n.enumKitchenStatusEntregado,
  };

  /// El único estado al que se puede pasar desde este (null si ya terminó).
  KitchenStatus? get next => switch (this) {
    pendiente => preparando,
    preparando => listo,
    listo => entregado,
    entregado => null,
  };
}

/// Dónde se atiende el pedido. Los pedidos antiguos (sin `tipo`) son de mesa.
enum OrderKind {
  mesa,
  sinMesa,
  paraLlevar;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    mesa => currentL10n.enumOrderKindMesa,
    sinMesa => currentL10n.enumOrderKindSinMesa,
    paraLlevar => currentL10n.enumOrderKindParaLlevar,
  };

  /// Solo los pedidos de mesa ocupan y liberan una mesa.
  bool get hasTable => this == mesa;

  static OrderKind parse(String? value) => OrderKind.values.firstWhere(
    (k) => k.name == value,
    orElse: () => OrderKind.mesa,
  );
}

class RestaurantOrder {
  const RestaurantOrder({
    required this.id,
    required this.tableId,
    required this.waiterId,
    required this.waiterName,
    required this.status,
    required this.revision,
    required this.itemCount,
    this.createdAt,
    this.updatedAt,
    this.cancelReason,
    this.kitchen,
    this.registeredAt,
    this.preparingAt,
    this.readyAt,
    this.deliveredAt,
    this.kind = OrderKind.mesa,
    this.collaborators = const {},
  });
  final String id;

  /// Número de mesa; vacío en los pedidos sin mesa y para llevar.
  final String tableId;

  /// Tipo de pedido (mesa, sin mesa o para llevar).
  final OrderKind kind;

  /// Meseros que colaboran (uid → nombre). El responsable no cambia.
  final Map<String, String> collaborators;
  final String waiterId;
  final String waiterName;
  final OrderStatus status;
  final int revision;
  final int itemCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Motivo con el que se canceló (solo en pedidos cancelados).
  final String? cancelReason;

  /// Estado en cocina; solo existe en pedidos registrados.
  final KitchenStatus? kitchen;
  final DateTime? registeredAt;
  final DateTime? preparingAt;
  final DateTime? readyAt;
  final DateTime? deliveredAt;
  bool get editable => status == OrderStatus.abierto;

  /// «Mesa 4», «Pedido sin mesa» o «Para llevar», para listados y detalles.
  String get placeLabel =>
      kind.hasTable ? currentL10n.tableMesa(tableId) : kind.label;
  factory RestaurantOrder.fromMap(String id, Map<String, dynamic> d) =>
      RestaurantOrder(
        id: id,
        kind: OrderKind.parse(d['tipo'] as String?),
        collaborators: {
          for (final e in ((d['colaboradores'] as Map?) ?? const {}).entries)
            '${e.key}': '${e.value}',
        },
        tableId: d['mesaId'] as String,
        waiterId: d['meseroId'] as String,
        waiterName: d['meseroNombre'] as String,
        status: OrderStatus.values.byName(d['estado'] as String),
        revision: d['revision'] as int,
        itemCount: d['cantidadDetalles'] as int,
        createdAt: toDateOrNull(d['creadoEn']),
        updatedAt: toDateOrNull(d['actualizadoEn']),
        cancelReason: d['motivoCancelacion'] as String?,
        kitchen: (d['estado'] == 'registrado' || d['estado'] == 'pagado')
            ? KitchenStatus.values.byName(
                (d['estadoCocina'] as String?) ?? 'pendiente',
              )
            : null,
        registeredAt: toDateOrNull(d['registradoEn']),
        preparingAt: toDateOrNull(d['preparandoEn']),
        readyAt: toDateOrNull(d['listoEn']),
        deliveredAt: toDateOrNull(d['entregadoEn']),
      );
}
