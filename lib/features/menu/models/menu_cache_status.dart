/// De dónde vienen los datos de la carta que se están mostrando.
enum MenuDataSource {
  /// Aún no se sabe (nadie ha pedido la carta).
  unknown,

  /// Confirmados por Firestore en esta sesión.
  live,

  /// Última copia guardada en SQLite; Firestore todavía no la ha confirmado
  /// (sin conexión o cargando).
  cache,
}

/// Estado de la caché local de la carta, para avisar al usuario.
class MenuCacheStatus {
  const MenuCacheStatus(this.source, {this.syncedAt, this.stale = false});

  static const unknown = MenuCacheStatus(MenuDataSource.unknown);

  final MenuDataSource source;

  /// Momento de la última sincronización correcta con Firestore.
  final DateTime? syncedAt;

  /// La copia es más antigua que el plazo aceptable (ver `CachedMenuRepository`).
  final bool stale;

  bool get showingCache => source == MenuDataSource.cache;

  @override
  bool operator ==(Object other) =>
      other is MenuCacheStatus &&
      other.source == source &&
      other.syncedAt == syncedAt &&
      other.stale == stale;

  @override
  int get hashCode => Object.hash(source, syncedAt, stale);
}
