class RestaurantTable {
  const RestaurantTable({
    required this.id,
    required this.capacity,
    required this.active,
    this.activeOrderId,
    this.group = const [],
    this.joinedTo,
  });
  final String id;
  final int capacity;
  final bool active;
  final String? activeOrderId;

  /// Mesas unidas a esta (solo en la principal del grupo).
  final List<String> group;

  /// Mesa principal a la que está unida (solo en las mesas unidas).
  final String? joinedTo;
  bool get isLeader => group.isNotEmpty;
  bool get isJoined => joinedTo != null;
  bool get inGroup => isLeader || isJoined;
  bool get occupied => activeOrderId != null;
  factory RestaurantTable.fromMap(String id, Map<String, dynamic> data) =>
      RestaurantTable(
        id: id,
        capacity: data['capacidad'] as int,
        active: data['activo'] as bool,
        activeOrderId: data['pedidoActivo'] as String?,
        group: [for (final m in (data['grupo'] as List?) ?? const []) '$m'],
        joinedTo: data['unidaA'] as String?,
      );
}
