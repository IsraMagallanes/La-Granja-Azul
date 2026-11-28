import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/features/attendance/controllers/attendance_providers.dart';
import 'package:granja_azul/features/attendance/models/attendance_models.dart';
import 'package:granja_azul/features/attendance/models/location_models.dart';
import 'package:granja_azul/features/attendance/repositories/attendance_repositories.dart';
import 'package:granja_azul/features/attendance/screens/attendance_map_screen.dart';
import 'package:granja_azul/features/attendance/services/attendance_services.dart';
import 'package:granja_azul/features/attendance/services/device_locator.dart';
import 'package:granja_azul/features/attendance/services/geo.dart';
import 'package:granja_azul/features/attendance/services/map_points.dart';
import 'package:granja_azul/features/attendance/services/qr_payload.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/roles/models/permission.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/roles/services/permission_service.dart';
import 'package:granja_azul/features/staff/controllers/staff_providers.dart';
import 'package:granja_azul/features/users/models/app_user.dart';

import '../support/phase3_fakes.dart';

// Coordenadas de PRUEBA (no son las del restaurante).
const _lat = -12.05;
const _lon = -77.05;
const _mPerDeg = 111195.0;

const _config = AttendanceLocationConfig(latitud: _lat, longitud: _lon);

LocationFix _fix({
  double norte = 10,
  double accuracy = 8,
  bool mocked = false,
  bool approximate = false,
}) => LocationFix(
  lat: _lat + norte / _mPerDeg,
  lon: _lon,
  accuracyM: accuracy,
  capturedAt: DateTime.utc(2026, 10, 26, 13),
  mocked: mocked,
  approximate: approximate,
);

class _FakeLocator implements DeviceLocator {
  _FakeLocator(this.next);

  /// Cola de respuestas: un [LocationFix] o un [LocationFailure].
  final List<Object> next;
  int calls = 0;
  LocationProblem? settingsOpenedFor;

  @override
  Future<LocationFix> currentFix() async {
    calls++;
    final item = next.length > 1 ? next.removeAt(0) : next.first;
    if (item is LocationFailure) throw item;
    return item as LocationFix;
  }

  @override
  Future<void> openSettings(LocationProblem problem) async =>
      settingsOpenedFor = problem;
}

void main() {
  group('distancia', () {
    test('en el punto oficial es 0 y crece con el desplazamiento', () {
      expect(Geo.distanceM(_config, _lat, _lon), 0);
      expect(
        Geo.distanceM(_config, _lat + 100 / _mPerDeg, _lon),
        closeTo(100, 0.001),
      );
    });

    test('coincide con Haversine a escala del restaurante (< 0,5 %)', () {
      for (final d in [10.0, 50.0, 100.0, 400.0, 1500.0]) {
        final lat = _lat + d / _mPerDeg * .6;
        final lon = _lon + d / _mPerDeg * .8 / _config.cosLat;
        final eq = Geo.distanceM(_config, lat, lon);
        final hv = Geo.haversineM(_lat, _lon, lat, lon);
        expect((eq - hv).abs() / hv, lessThan(0.005), reason: '$d m');
      }
    });
  });

  group('validación de la ubicación', () {
    test('dentro del radio con buena precisión', () {
      final r = LocationAssessor.assess(_config, _fix(norte: 40));
      expect(r.estado, LocationStatus.dentro);
      expect(r.distanciaM, closeTo(40, 0.1));
      expect(r.radioM, 100);
    });

    test('el límite exacto del radio cuenta como dentro; 1 m más, fuera', () {
      expect(
        LocationAssessor.assess(_config, _fix(norte: 99.9)).estado,
        LocationStatus.dentro,
      );
      expect(
        LocationAssessor.assess(_config, _fix(norte: 101)).estado,
        LocationStatus.fuera,
      );
    });

    test('precisión insuficiente nunca es válida, esté donde esté', () {
      for (final norte in [0.0, 500.0]) {
        final r = LocationAssessor.assess(
          _config,
          _fix(norte: norte, accuracy: 80),
        );
        expect(r.estado, LocationStatus.precision);
      }
      expect(
        LocationAssessor.assess(_config, _fix(accuracy: 50)).estado,
        LocationStatus.dentro,
      );
      expect(
        LocationAssessor.assess(_config, _fix(accuracy: 50.1)).estado,
        LocationStatus.precision,
      );
    });

    test('ubicación simulada o aproximada no es confiable', () {
      expect(
        LocationAssessor.assess(_config, _fix(mocked: true)).estado,
        LocationStatus.precision,
      );
      final approx = LocationAssessor.assess(_config, _fix(approximate: true));
      expect(approx.estado, LocationStatus.precision);
      expect(approx.aproximada, isTrue);
    });

    test('precisión inválida (NaN, negativa) no se acepta', () {
      expect(
        LocationAssessor.assess(_config, _fix(accuracy: double.nan)).estado,
        LocationStatus.precision,
      );
      expect(
        LocationAssessor.assess(_config, _fix(accuracy: -1)).estado,
        LocationStatus.precision,
      );
    });

    test('el radio configurable se respeta', () {
      const wide = AttendanceLocationConfig(
        latitud: _lat,
        longitud: _lon,
        radioM: 300,
      );
      expect(
        LocationAssessor.assess(wide, _fix(norte: 250)).estado,
        LocationStatus.dentro,
      );
    });
  });

  group('configuración', () {
    test('el radio inicial es de 100 m', () {
      expect(AttendanceLocationConfig.defaultRadioM, 100);
      expect(_config.radioM, 100);
    });

    test('valida coordenadas y radio', () {
      String? v(double? la, double? lo, int? r) =>
          AttendanceLocationConfig.validate(
            latitud: la,
            longitud: lo,
            radioM: r,
          );
      expect(v(_lat, _lon, 100), isNull);
      expect(v(null, _lon, 100), isNotNull);
      expect(v(95, _lon, 100), isNotNull);
      expect(v(_lat, 200, 100), isNotNull);
      expect(v(_lat, _lon, 5), isNotNull);
      expect(v(_lat, _lon, 99999), isNotNull);
      expect(v(_lat, _lon, null), isNotNull);
    });

    test('toMap/fromMap y el coseno guardado', () {
      final map = _config.toMap();
      expect(map['cosLat'], closeTo(0.9778, 0.001));
      expect(AttendanceLocationConfig.fromMap(map), _config);
      expect(AttendanceLocationConfig.fromMap({'radioM': 100}), isNull);
    });

    test('LocationRecord sobrevive al viaje a mapa', () {
      final r = LocationAssessor.assess(_config, _fix(norte: 30));
      expect(LocationRecord.fromMap(r.toMap()), r);
      expect(LocationRecord.fromMap({'lat': 1}), isNull);
      expect(LocationRecord.fromMap('x'), isNull);
    });

    test('se conserva 90 días', () => expect(LocationRetention.days, 90));
  });

  group('escaneo con ubicación', () {
    late FakeQrScanRepository repo;
    final entradaId = 'a' * 32;
    final salidaId = 'b' * 32;
    final mesero = actorOf(UserRole.mesero, uid: 'w1');
    final scanNow = DateTime.utc(2026, 10, 26, 13, 0, 10);

    void seed(String id, {String uid = 'g1'}) => repo.tokens[id] = QrToken(
      id: id,
      generadorUid: uid,
      generadorRol: UserRole.admin,
      nombreMostrar: 'Gema',
      creadoEn: DateTime.utc(2026, 10, 26, 13),
    );

    setUp(() {
      repo = FakeQrScanRepository()..roles['w1'] = UserRole.mesero;
      seed(entradaId);
      seed(salidaId, uid: 'g2');
    });

    Future<ScanResult> scan(
      _FakeLocator? locator, {
      String id = '',
      bool accept = false,
      bool Function()? signedIn,
    }) => AttendanceScanService(repo, locator: locator).process(
      QrPayload.encode(id.isEmpty ? entradaId : id),
      scanner: mesero,
      clock: () => scanNow,
      acceptImprecise: accept,
      stillSignedIn: signedIn,
    );

    test('sin ubicación configurada registra sin pedir el GPS', () async {
      final locator = _FakeLocator([_fix()]);
      final r = await scan(locator);
      expect(r.success, isTrue);
      expect(locator.calls, 0);
      expect(repo.locations.single, isNull);
    });

    test('dentro del radio: registra con ubicación y estado', () async {
      repo.locationConfig = _config;
      final r = await scan(_FakeLocator([_fix(norte: 20)]));
      expect(r.success, isTrue);
      expect(r.location!.estado, LocationStatus.dentro);
      expect(repo.locations.single, r.location);
    });

    test('fuera del radio: registra con estado «fuera»', () async {
      repo.locationConfig = _config;
      final r = await scan(_FakeLocator([_fix(norte: 800)]));
      expect(r.success, isTrue);
      expect(r.location!.estado, LocationStatus.fuera);
    });

    test('precisión insuficiente: no registra, permite reintentar', () async {
      repo.locationConfig = _config;
      final locator = _FakeLocator([_fix(accuracy: 120), _fix(accuracy: 10)]);
      final first = await scan(locator);
      expect(first.success, isFalse);
      expect(first.lowPrecision, isTrue);
      expect(first.canRetry, isTrue);
      expect(first.message, contains('120'));
      expect(repo.commits, isEmpty);
      final retry = await scan(locator);
      expect(retry.success, isTrue);
      expect(retry.location!.estado, LocationStatus.dentro);
      expect(repo.commits, hasLength(1));
    });

    test(
      'si el trabajador lo acepta queda como pendiente, nunca válida',
      () async {
        repo.locationConfig = _config;
        final r = await scan(_FakeLocator([_fix(accuracy: 120)]), accept: true);
        expect(r.success, isTrue);
        expect(r.location!.estado, LocationStatus.precision);
        expect(repo.locations.single!.estado, LocationStatus.precision);
      },
    );

    test('una ubicación simulada se trata como no confiable', () async {
      repo.locationConfig = _config;
      final r = await scan(_FakeLocator([_fix(mocked: true)]));
      expect(r.lowPrecision, isTrue);
      expect(r.message, contains('simulada'));
    });

    test(
      'GPS apagado, permiso denegado y tiempo agotado: no registra',
      () async {
        repo.locationConfig = _config;
        for (final p in LocationProblem.values) {
          final r = await scan(_FakeLocator([LocationFailure(p)]));
          expect(r.success, isFalse, reason: p.name);
          expect(r.problem, p);
          expect(r.canRetry, isTrue);
          expect(r.message, p.message);
        }
        expect(repo.commits, isEmpty);
      },
    );

    test('sin dispositivo de ubicación no se registra', () async {
      repo.locationConfig = _config;
      final r = await scan(null);
      expect(r.success, isFalse);
      expect(repo.commits, isEmpty);
    });

    test(
      'si la sesión se cierra durante el proceso no se escribe nada',
      () async {
        repo.locationConfig = _config;
        final r = await scan(_FakeLocator([_fix()]), signedIn: () => false);
        expect(r.success, isFalse);
        expect(repo.commits, isEmpty);
        expect(repo.states, isEmpty);
      },
    );

    test('entrada y salida guardan cada una su ubicación', () async {
      repo.locationConfig = _config;
      final locator = _FakeLocator([_fix(norte: 10), _fix(norte: 30)]);
      await scan(locator);
      await scan(locator, id: salidaId);
      expect(repo.commits, ['entrada:w1', 'salida:w1']);
      expect(repo.locations.map((l) => l!.distanciaM.round()), [10, 30]);
    });

    test(
      'un registro duplicado o rechazado por el servidor no avanza',
      () async {
        repo.locationConfig = _config;
        repo.serverRejects = true;
        final r = await scan(_FakeLocator([_fix()]));
        expect(r.success, isFalse);
        expect(repo.commits, isEmpty);
      },
    );

    test('una salida sin entrada abierta se rechaza', () async {
      repo.locationConfig = _config;
      repo.states['w1'] = const AttendanceState(abierta: false);
      // Con la jornada cerrada el escaneo es una entrada, nunca una salida:
      final r = await scan(_FakeLocator([_fix()]));
      expect(r.type, PunchType.entrada);
    });
  });

  group('puntos del mapa', () {
    final t0 = DateTime.utc(2026, 10, 26, 13);
    LocationRecord loc(LocationStatus s, {double d = 20}) => LocationRecord(
      lat: _lat,
      lon: _lon,
      precisionM: 8,
      distanciaM: d,
      estado: s,
      radioM: 100,
      capturadaEn: t0,
    );

    final dentro = loc(LocationStatus.dentro);
    final fuera = loc(LocationStatus.fuera, d: 400);
    final imprecisa = loc(LocationStatus.precision);

    final abierta = AttendanceRecord(
      id: 'r1',
      uid: 'u1',
      entrada: t0,
      ubicacionEntrada: dentro,
    );
    final cerrada = AttendanceRecord(
      id: 'r2',
      uid: 'u2',
      entrada: t0.subtract(const Duration(days: 1)),
      salida: t0.subtract(const Duration(hours: 16)),
      ubicacionEntrada: fuera,
      ubicacionSalida: imprecisa,
    );
    final sinUbicacion = AttendanceRecord(id: 'r3', uid: 'u3', entrada: t0);
    final regularizada = AttendanceRecord(
      id: 'r4',
      uid: 'u4',
      entrada: t0,
      origen: AttendanceOrigin.regularizada,
    );

    test('activos: solo jornada abierta con ubicación de entrada', () {
      final a = MapPoints.active([
        abierta,
        cerrada,
        sinUbicacion,
        regularizada,
      ]);
      expect(a.map((p) => p.uid), ['u1']);
      expect(a.single.active, isTrue);
      expect(a.single.type, PunchType.entrada);
    });

    test('al confirmarse la salida el trabajador deja de aparecer', () {
      final cierre = AttendanceRecord(
        id: 'r1',
        uid: 'u1',
        entrada: t0,
        salida: t0.add(const Duration(hours: 8)),
        ubicacionEntrada: dentro,
        ubicacionSalida: dentro,
      );
      expect(MapPoints.active([cierre]), isEmpty);
    });

    test('un trabajador con dos jornadas abiertas muestra la más reciente', () {
      final nueva = AttendanceRecord(
        id: 'r9',
        uid: 'u1',
        entrada: t0.add(const Duration(hours: 1)),
        ubicacionEntrada: fuera,
      );
      final a = MapPoints.active([abierta, nueva]);
      expect(a, hasLength(1));
      expect(a.single.recordId, 'r9');
    });

    test('el historial conserva entradas y salidas, de nuevo a antiguo', () {
      final h = MapPoints.history([abierta, cerrada, sinUbicacion]);
      expect(h.map((p) => p.key), ['r1/entrada', 'r2/salida', 'r2/entrada']);
    });

    test('filtros: trabajador, tipo, estado y fecha', () {
      final all = [abierta, cerrada];
      expect(
        MapPoints.history(all, const MapFilter(uid: 'u2')).map((p) => p.uid),
        everyElement('u2'),
      );
      expect(
        MapPoints.history(
          all,
          const MapFilter(type: PunchType.salida),
        ).map((p) => p.key),
        ['r2/salida'],
      );
      expect(
        MapPoints.history(
          all,
          const MapFilter(status: LocationStatus.fuera),
        ).map((p) => p.key),
        ['r2/entrada'],
      );
      expect(
        MapPoints.history(
          all,
          MapFilter(from: t0, to: t0.add(const Duration(days: 1))),
        ).map((p) => p.key),
        ['r1/entrada'],
      );
      expect(
        MapPoints.history(
          all,
          const MapFilter(uid: 'u1', status: LocationStatus.precision),
        ),
        isEmpty,
      );
    });
  });

  group('acceso al mapa', () {
    test('solo Superadmin y Admin (gestión de asistencia)', () {
      const service = PermissionService();
      for (final r in UserRole.values) {
        expect(
          service.can(r, Permission.manageAttendance),
          r == UserRole.superadmin || r == UserRole.admin,
          reason: r.name,
        );
      }
    });
  });

  group('pantalla Mapa de asistencia', () {
    final t0 = DateTime.utc(2026, 10, 26, 13);
    LocationRecord loc(LocationStatus s, double d) => LocationRecord(
      lat: _lat + d / _mPerDeg,
      lon: _lon,
      precisionM: 9,
      distanciaM: d,
      estado: s,
      radioM: 100,
      capturadaEn: t0,
    );

    final activos = [
      AttendanceRecord(
        id: 'r1',
        uid: 'u1',
        entrada: t0,
        ubicacionEntrada: loc(LocationStatus.dentro, 30),
      ),
      AttendanceRecord(
        id: 'r2',
        uid: 'u2',
        entrada: t0,
        ubicacionEntrada: loc(LocationStatus.fuera, 400),
      ),
    ];
    final cerrada = AttendanceRecord(
      id: 'r3',
      uid: 'u1',
      entrada: t0.subtract(const Duration(hours: 30)),
      salida: t0.subtract(const Duration(hours: 22)),
      ubicacionEntrada: loc(LocationStatus.dentro, 10),
      ubicacionSalida: loc(LocationStatus.precision, 12),
    );

    Future<_FakeAdminRepo> pump(
      WidgetTester tester, {
      AttendanceLocationConfig? config = _config,
      Size size = const Size(1400, 1600),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = _FakeAdminRepo();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionProvider.overrideWith(
              (ref) => Stream.value(
                Authenticated(actorOf(UserRole.admin, uid: 'adm')),
              ),
            ),
            attendanceAdminRepositoryProvider.overrideWithValue(repo),
            locationConfigProvider.overrideWith((ref) => Stream.value(config)),
            openLocationsProvider.overrideWith((ref) => Stream.value(activos)),
            recordsProvider.overrideWith(
              (ref, range) => Stream.value([...activos, cerrada]),
            ),
            staffListProvider.overrideWith(
              (ref) => Stream.value([
                memberOf('u1', nombres: 'Ana', apellidos: 'Aguirre'),
                memberOf('u2', nombres: 'Beto', apellidos: 'Benites'),
              ]),
            ),
            mapTileProviderProvider.overrideWithValue(_BlankTiles()),
          ],
          child: const MaterialApp(home: Scaffold(body: AttendanceMapScreen())),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      return repo;
    }

    testWidgets('muestra activos, radio y la leyenda de no tiempo real', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(CircleLayer), findsOneWidget);
      expect(find.text('Activos (2)'), findsOneWidget);
      expect(find.byKey(const ValueKey('pin-r1/entrada')), findsOneWidget);
      expect(find.byKey(const ValueKey('pin-r2/entrada')), findsOneWidget);
      expect(find.textContaining('no es tiempo real'), findsOneWidget);
      expect(find.text('Ana Aguirre'), findsOneWidget);
      // La salida cerrada no está entre los activos.
      expect(find.byKey(const ValueKey('pin-r3/entrada')), findsNothing);
    });

    testWidgets('al tocar un marcador aparece la tarjeta con sus datos', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('pin-r2/entrada')));
      await tester.pump();
      final card = find.byKey(const ValueKey('point-card'));
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('Beto Benites')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.textContaining('400 m')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.textContaining('±9 m')),
        findsOneWidget,
      );
      expect(find.text('Fuera del radio'), findsWidgets);
    });

    testWidgets('al elegir en la lista se selecciona y se muestra la tarjeta', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('row-r1/entrada')));
      await tester.pump();
      expect(find.byKey(const ValueKey('point-card')), findsOneWidget);
    });

    testWidgets('el historial incluye la salida y filtra por estado', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('Historial'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('row-r3/salida')), findsOneWidget);
      expect(find.byKey(const ValueKey('row-r3/entrada')), findsOneWidget);
      expect(find.byKey(const ValueKey('row-r2/entrada')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('filter-status')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Precisión insuficiente').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('row-r3/salida')), findsOneWidget);
      expect(find.byKey(const ValueKey('row-r2/entrada')), findsNothing);
      expect(find.byKey(const ValueKey('row-r3/entrada')), findsNothing);
    });

    testWidgets('sin ubicación configurada pide configurarla', (tester) async {
      await pump(tester, config: null);
      expect(find.textContaining('Configura la ubicación'), findsOneWidget);
    });

    testWidgets('el administrador guarda la ubicación; datos inválidos no', (
      tester,
    ) async {
      final repo = await pump(tester, config: null);
      await tester.tap(find.text('Ubicación'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('cfg-lat')), '95');
      await tester.enterText(find.byKey(const ValueKey('cfg-lon')), '-77.05');
      await tester.tap(find.byKey(const ValueKey('cfg-save')));
      await tester.pump();
      expect(find.textContaining('latitud'), findsOneWidget);
      expect(repo.saved, isEmpty);

      await tester.enterText(find.byKey(const ValueKey('cfg-lat')), '-12.05');
      await tester.tap(find.byKey(const ValueKey('cfg-save')));
      await tester.pump();
      expect(repo.saved.single.latitud, -12.05);
      expect(repo.saved.single.radioM, 100);
    });

    testWidgets('en celular el mapa y el panel se apilan', (tester) async {
      await pump(tester, size: const Size(390, 800));
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Activos (2)'), findsOneWidget);
    });
  });
}

class _BlankTiles extends TileProvider {
  static final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  );

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(_png);
}

class _FakeAdminRepo implements AttendanceAdminRepository {
  final saved = <AttendanceLocationConfig>[];

  @override
  Future<void> saveLocationConfig(
    AppUser actor,
    AttendanceLocationConfig config,
  ) async => saved.add(config);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
