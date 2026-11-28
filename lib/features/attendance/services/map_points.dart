import '../models/attendance_models.dart';
import '../models/location_models.dart';

/// Una marcación con ubicación (entrada o salida) lista para el mapa.
class MapPoint {
  const MapPoint({
    required this.recordId,
    required this.uid,
    required this.type,
    required this.at,
    required this.location,
    required this.active,
  });

  final String recordId;
  final String uid;
  final PunchType type;

  /// Hora de la marcación (la de entrada o la de salida del registro).
  final DateTime at;
  final LocationRecord location;

  /// Jornada aún abierta: su entrada aparece en el mapa de activos.
  final bool active;

  String get key => '$recordId/${type.value}';
}

/// Filtros del historial del mapa. Todos opcionales.
class MapFilter {
  const MapFilter({this.from, this.to, this.uid, this.type, this.status});

  /// Rango [from, to) de instantes UTC.
  final DateTime? from;
  final DateTime? to;
  final String? uid;
  final PunchType? type;
  final LocationStatus? status;

  bool matches(MapPoint p) =>
      (from == null || !p.at.isBefore(from!)) &&
      (to == null || p.at.isBefore(to!)) &&
      (uid == null || p.uid == uid) &&
      (type == null || p.type == type) &&
      (status == null || p.location.estado == status);
}

abstract final class MapPoints {
  /// Trabajadores con jornada abierta y entrada con ubicación. Se mantiene
  /// solo el registro más reciente de cada trabajador. Al confirmarse la
  /// salida el registro deja de estar abierto y sale de esta lista.
  static List<MapPoint> active(List<AttendanceRecord> records) {
    final latest = <String, AttendanceRecord>{};
    for (final r in records) {
      if (!r.abierta || r.ubicacionEntrada == null) continue;
      final prev = latest[r.uid];
      if (prev == null || r.entrada.isAfter(prev.entrada)) latest[r.uid] = r;
    }
    return [
      for (final r in latest.values)
        MapPoint(
          recordId: r.id,
          uid: r.uid,
          type: PunchType.entrada,
          at: r.entrada,
          location: r.ubicacionEntrada!,
          active: true,
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));
  }

  /// Entradas y salidas con ubicación, de la más reciente a la más antigua.
  static List<MapPoint> history(
    List<AttendanceRecord> records, [
    MapFilter filter = const MapFilter(),
  ]) {
    final out = <MapPoint>[];
    for (final r in records) {
      final entry = r.ubicacionEntrada;
      if (entry != null) {
        out.add(
          MapPoint(
            recordId: r.id,
            uid: r.uid,
            type: PunchType.entrada,
            at: r.entrada,
            location: entry,
            active: r.abierta,
          ),
        );
      }
      final exit = r.ubicacionSalida;
      if (exit != null && r.salida != null) {
        out.add(
          MapPoint(
            recordId: r.id,
            uid: r.uid,
            type: PunchType.salida,
            at: r.salida!,
            location: exit,
            active: false,
          ),
        );
      }
    }
    return out.where(filter.matches).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
  }
}
