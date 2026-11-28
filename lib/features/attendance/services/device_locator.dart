import 'dart:async';

import 'package:geolocator/geolocator.dart';

import 'geo.dart';

enum LocationProblem {
  serviceDisabled('El GPS está desactivado. Actívalo e inténtalo de nuevo.'),
  permissionDenied(
    'Necesitamos el permiso de ubicación para registrar tu asistencia.',
  ),
  permissionDeniedForever(
    'El permiso de ubicación está bloqueado. Habilítalo en los ajustes del '
    'dispositivo.',
  ),
  timeout('No se pudo obtener tu ubicación a tiempo. Inténtalo de nuevo.'),
  unavailable('Ubicación no disponible en este dispositivo ahora mismo.');

  const LocationProblem(this.message);
  final String message;
}

class LocationFailure implements Exception {
  const LocationFailure(this.problem);

  final LocationProblem problem;

  String get message => problem.message;

  @override
  String toString() => message;
}

/// Obtiene la ubicación del dispositivo en el momento de una marcación. Solo
/// se llama al registrar entrada o salida: no hay seguimiento continuo.
abstract interface class DeviceLocator {
  Future<LocationFix> currentFix();

  /// Abre los ajustes del sistema (GPS o permisos) para corregir [problem].
  Future<void> openSettings(LocationProblem problem);
}

class GeolocatorDeviceLocator implements DeviceLocator {
  const GeolocatorDeviceLocator();

  @override
  Future<LocationFix> currentFix() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationFailure(LocationProblem.serviceDisabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw const LocationFailure(LocationProblem.permissionDeniedForever);
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        throw const LocationFailure(LocationProblem.permissionDenied);
      }
      var approximate = false;
      try {
        approximate =
            await Geolocator.getLocationAccuracy() ==
            LocationAccuracyStatus.reduced;
      } catch (_) {
        // Plataforma sin esta consulta (p. ej. escritorio): se asume precisa.
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return LocationFix(
        lat: p.latitude,
        lon: p.longitude,
        accuracyM: p.accuracy,
        capturedAt: DateTime.now(),
        mocked: p.isMocked,
        approximate: approximate,
      );
    } on LocationFailure {
      rethrow;
    } on TimeoutException {
      throw const LocationFailure(LocationProblem.timeout);
    } on LocationServiceDisabledException {
      throw const LocationFailure(LocationProblem.serviceDisabled);
    } on PermissionDeniedException {
      throw const LocationFailure(LocationProblem.permissionDenied);
    } catch (_) {
      throw const LocationFailure(LocationProblem.unavailable);
    }
  }

  @override
  Future<void> openSettings(LocationProblem problem) async {
    try {
      if (problem == LocationProblem.serviceDisabled) {
        await Geolocator.openLocationSettings();
      } else {
        await Geolocator.openAppSettings();
      }
    } catch (_) {}
  }
}
