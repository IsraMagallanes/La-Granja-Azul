import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../../core/l10n/current_l10n.dart';

DateTime? _date(Object? raw) {
  if (raw is DateTime) return raw;
  if (raw == null) return null;
  try {
    final d = (raw as dynamic).toDate();
    return d is DateTime ? d : null;
  } on NoSuchMethodError {
    return null;
  }
}

double? _num(Object? raw) => raw is num ? raw.toDouble() : null;

/// Resultado de validar una ubicación de asistencia.
enum LocationStatus {
  dentro('dentro'),
  fuera('fuera'),
  precision('precision');

  const LocationStatus(this.value);

  final String value;

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    dentro => currentL10n.enumLocationStatusDentro,
    fuera => currentL10n.enumLocationStatusFuera,
    precision => currentL10n.enumLocationStatusPrecision,
  };

  static LocationStatus? tryParse(Object? raw) {
    for (final s in values) {
      if (s.value == raw) return s;
    }
    return null;
  }
}

/// Ubicación oficial del restaurante y tolerancias (`configuracion/asistencia`).
/// Las fija un Admin o Superadmin desde la app: no hay coordenadas por defecto.
class AttendanceLocationConfig extends Equatable {
  const AttendanceLocationConfig({
    required this.latitud,
    required this.longitud,
    this.radioM = defaultRadioM,
    this.precisionMaxM = defaultPrecisionMaxM,
  });

  static const defaultRadioM = 100;
  static const minRadioM = 20;
  static const maxRadioM = 2000;

  /// Precisión GPS máxima (metros) para dar una ubicación por confiable.
  static const defaultPrecisionMaxM = 50;

  final double latitud;
  final double longitud;
  final int radioM;
  final int precisionMaxM;

  /// Coseno de la latitud oficial, guardado junto a la configuración para que
  /// las reglas de Firestore (que no tienen trigonometría) calculen la misma
  /// distancia que la app.
  double get cosLat => math.cos(latitud * math.pi / 180);

  Map<String, Object> toMap() => {
    'latitud': latitud,
    'longitud': longitud,
    'radioM': radioM,
    'precisionMaxM': precisionMaxM,
    'cosLat': cosLat,
  };

  static AttendanceLocationConfig? fromMap(Map<String, dynamic> d) {
    final lat = _num(d['latitud']);
    final lon = _num(d['longitud']);
    if (lat == null || lon == null) return null;
    return AttendanceLocationConfig(
      latitud: lat,
      longitud: lon,
      radioM: (_num(d['radioM']) ?? defaultRadioM).round(),
      precisionMaxM: (_num(d['precisionMaxM']) ?? defaultPrecisionMaxM).round(),
    );
  }

  /// Mensaje de error si los datos no son válidos; `null` si lo son.
  static String? validate({
    required double? latitud,
    required double? longitud,
    required int? radioM,
  }) {
    if (latitud == null || latitud < -80 || latitud > 80) {
      return currentL10n.msgAttendanceLaLatitudDebeEstar;
    }
    if (longitud == null || longitud < -180 || longitud > 180) {
      return currentL10n.msgAttendanceLaLongitudDebeEstar;
    }
    if (radioM == null || radioM < minRadioM || radioM > maxRadioM) {
      return currentL10n.msgAttendanceElRadioDebeEstar(minRadioM, maxRadioM);
    }
    return null;
  }

  @override
  List<Object?> get props => [latitud, longitud, radioM, precisionMaxM];
}

/// Ubicación capturada en una marcación (entrada o salida) ya evaluada.
class LocationRecord extends Equatable {
  const LocationRecord({
    required this.lat,
    required this.lon,
    required this.precisionM,
    required this.distanciaM,
    required this.estado,
    required this.radioM,
    required this.capturadaEn,
    this.simulada = false,
    this.aproximada = false,
  });

  final double lat;
  final double lon;

  /// Precisión horizontal reportada por el GPS (metros).
  final double precisionM;

  /// Distancia al restaurante (metros), calculada con la fórmula que también
  /// verifican las reglas de Firestore.
  final double distanciaM;
  final LocationStatus estado;
  final int radioM;

  /// Hora del dispositivo al capturar (informativa; la hora oficial de la
  /// marcación es la del servidor).
  final DateTime capturadaEn;

  /// El sistema operativo marcó la ubicación como simulada (Android).
  final bool simulada;

  /// El usuario concedió solo ubicación aproximada.
  final bool aproximada;

  Map<String, Object> toMap() => {
    'lat': lat,
    'lon': lon,
    'precisionM': precisionM,
    'distanciaM': distanciaM,
    'estado': estado.value,
    'radioM': radioM,
    'capturadaEn': capturadaEn,
    'simulada': simulada,
    'aproximada': aproximada,
  };

  static LocationRecord? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final lat = _num(raw['lat']);
    final lon = _num(raw['lon']);
    final estado = LocationStatus.tryParse(raw['estado']);
    final at = _date(raw['capturadaEn']);
    if (lat == null || lon == null || estado == null || at == null) {
      return null;
    }
    return LocationRecord(
      lat: lat,
      lon: lon,
      precisionM: _num(raw['precisionM']) ?? 0,
      distanciaM: _num(raw['distanciaM']) ?? 0,
      estado: estado,
      radioM: (_num(raw['radioM']) ?? AttendanceLocationConfig.defaultRadioM)
          .round(),
      capturadaEn: at,
      simulada: raw['simulada'] == true,
      aproximada: raw['aproximada'] == true,
    );
  }

  @override
  List<Object?> get props => [
    lat,
    lon,
    precisionM,
    distanciaM,
    estado,
    radioM,
    capturadaEn,
    simulada,
    aproximada,
  ];
}

/// Conservación de las ubicaciones de asistencia.
abstract final class LocationRetention {
  /// Días que se conservan las coordenadas; pasado ese plazo un Admin las
  /// depura (el registro de asistencia en sí se conserva sin coordenadas).
  static const days = 90;
}
