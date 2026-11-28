import 'dart:math' as math;

import '../models/location_models.dart';

/// Lectura cruda del GPS, antes de evaluarla.
class LocationFix {
  const LocationFix({
    required this.lat,
    required this.lon,
    required this.accuracyM,
    required this.capturedAt,
    this.mocked = false,
    this.approximate = false,
  });

  final double lat;
  final double lon;
  final double accuracyM;
  final DateTime capturedAt;
  final bool mocked;
  final bool approximate;
}

/// Cálculo de distancia y validación de la ubicación de asistencia.
///
/// La distancia usa la aproximación equirectangular con el coseno de la
/// latitud oficial: a escala de un restaurante (cientos de metros) difiere de
/// la fórmula de Haversine en menos de 0,1 %, y se puede repetir exactamente
/// en `firestore.rules` (que carece de trigonometría), de modo que el servidor
/// verifica la distancia y el estado en lugar de confiar en lo que envía el
/// dispositivo.
abstract final class Geo {
  /// Metros por grado de latitud (radio medio terrestre 6 371 008,8 m).
  static const metersPerDegree = 111195.0;

  static double distanceM(
    AttendanceLocationConfig config,
    double lat,
    double lon,
  ) {
    final dy = (lat - config.latitud) * metersPerDegree;
    final dx = (lon - config.longitud) * config.cosLat * metersPerDegree;
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Distancia de Haversine (solo para contrastar la aproximación en pruebas).
  static double haversineM(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371008.8;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(lat2 - lat1);
    final dLon = rad(lon2 - lon1);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    return 2 * r * math.asin(math.sqrt(a));
  }
}

abstract final class LocationAssessor {
  static double _round1(double v) => (v * 10).roundToDouble() / 10;

  /// Evalúa [fix] contra [config]. Una ubicación solo es «dentro» o «fuera»
  /// si su precisión es suficiente y no es simulada ni aproximada; en otro
  /// caso queda como «precisión insuficiente» (pendiente de revisión), nunca
  /// como válida.
  static LocationRecord assess(
    AttendanceLocationConfig config,
    LocationFix fix,
  ) {
    final distance = Geo.distanceM(config, fix.lat, fix.lon);
    final reliable =
        !fix.mocked &&
        !fix.approximate &&
        fix.accuracyM.isFinite &&
        fix.accuracyM >= 0 &&
        fix.accuracyM <= config.precisionMaxM;
    final status = !reliable
        ? LocationStatus.precision
        : (distance <= config.radioM
              ? LocationStatus.dentro
              : LocationStatus.fuera);
    return LocationRecord(
      lat: fix.lat,
      lon: fix.lon,
      precisionM: _round1(fix.accuracyM.isFinite ? fix.accuracyM : 0),
      distanciaM: _round1(distance),
      estado: status,
      radioM: config.radioM,
      capturadaEn: fix.capturedAt,
      simulada: fix.mocked,
      aproximada: fix.approximate,
    );
  }
}
