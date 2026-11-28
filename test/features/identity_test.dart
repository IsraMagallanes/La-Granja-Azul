import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/features/identity/models/identity_models.dart';
import 'package:granja_azul/features/identity/services/factiliza_proxy_provider.dart';
import 'package:granja_azul/features/identity/services/identity_lookup_provider.dart';
import 'package:granja_azul/features/identity/services/identity_lookup_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(int status, Object body) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

FactilizaProxyProvider _provider(
  Future<http.Response> Function(http.Request) handler, {
  Future<String?> Function()? token,
  Duration timeout = const Duration(seconds: 2),
}) => FactilizaProxyProvider(
  baseUrl: 'https://proxy.test/v1/',
  readSessionToken: token ?? () async => 'sesion-firebase',
  client: MockClient(handler),
  timeout: timeout,
);

Future<IdentityFailureKind> _failure(Future<Object?> call) async {
  try {
    await call;
  } on IdentityLookupException catch (e) {
    return e.kind;
  }
  fail('Debía lanzar IdentityLookupException');
}

void main() {
  group('Factiliza vía servidor intermedio', () {
    test(
      'DNI: ruta /dni/info/{dni}, token de sesión y campos del contrato',
      () async {
        late http.Request seen;
        final person = await _provider((r) async {
          seen = r;
          return _json(200, {
            'status': 200,
            'success': true,
            'message': 'Exito',
            'data': {
              'numero': '27427864',
              'nombres': 'JOSE PEDRO',
              'apellido_paterno': 'CASTILLO',
              'apellido_materno': 'TERRONES',
              'direccion': 'no se usa',
            },
          });
        }).lookup(IdentityKind.dni, '27427864');
        expect(seen.url.toString(), 'https://proxy.test/v1/dni/info/27427864');
        expect(seen.headers['Authorization'], 'Bearer sesion-firebase');
        expect(person.nombres, 'JOSE PEDRO');
        expect(person.apellidos, 'CASTILLO TERRONES');
      },
    );

    test('CE: ruta /cee/info/{cee} y respuesta sin "success"', () async {
      late Uri seen;
      final person = await _provider((r) async {
        seen = r.url;
        return _json(200, {
          'status': 200,
          'message': 'Exito',
          'data': {
            'numero': '001077238',
            'nombres': 'LUZ CELIA',
            'apellido_paterno': 'ARCILA',
            'apellido_materno': 'RIVADENEIRA',
          },
        });
      }).lookup(IdentityKind.ce, '001077238');
      expect(seen.path, '/v1/cee/info/001077238');
      expect(person.apellidos, 'ARCILA RIVADENEIRA');
    });

    test(
      '400 con cuerpo de error: no encontrado (manual disponible)',
      () async {
        final kind = await _failure(
          _provider(
            (r) async => _json(400, {
              'status': 400,
              'success': false,
              'message': 'Bad Request',
            }),
          ).lookup(IdentityKind.dni, '12345678'),
        );
        expect(kind, IdentityFailureKind.notFound);
      },
    );

    test('datos vacíos en un 200: no encontrado', () async {
      final kind = await _failure(
        _provider(
          (r) async => _json(200, {
            'status': 200,
            'data': {'numero': '1'},
          }),
        ).lookup(IdentityKind.dni, '12345678'),
      );
      expect(kind, IdentityFailureKind.notFound);
    });

    test(
      '401: sesión no válida; 403: sin permiso; mensajes distintos',
      () async {
        Future<IdentityLookupException> thrown(int status) async {
          try {
            await _provider((r) async => _json(status, {'message': 'x'}))
                .lookup(IdentityKind.dni, '12345678');
          } on IdentityLookupException catch (e) {
            return e;
          }
          fail('no lanzó');
        }

        final session = await thrown(401);
        final forbidden = await thrown(403);
        expect(session.kind, IdentityFailureKind.unauthorized);
        expect(session.message, contains('sesión'));
        expect(forbidden.kind, IdentityFailureKind.forbidden);
        expect(forbidden.message, contains('Admin y Superadmin'));
      },
    );

    test('429 (límite del servidor) y mensaje de tope: cuota', () async {
      expect(
        await _failure(
          _provider(
            (r) async => _json(429, {'message': 'Demasiadas consultas'}),
          ).lookup(IdentityKind.dni, '12345678'),
        ),
        IdentityFailureKind.quota,
      );
      expect(
        await _failure(
          _provider(
            (r) async => _json(200, {'message': 'Se alcanzó el tope mensual'}),
          ).lookup(IdentityKind.dni, '12345678'),
        ),
        IdentityFailureKind.quota,
      );
    });

    test(
      '503 del servidor intermedio (no pudo verificar permiso): no disponible',
      () async {
        expect(
          await _failure(
            _provider(
              (r) async => _json(503, {'message': 'No se pudo verificar'}),
            ).lookup(IdentityKind.dni, '12345678'),
          ),
          IdentityFailureKind.unavailable,
        );
      },
    );

    test(
      'sin red, 5xx, cuerpo ilegible o tiempo agotado: no disponible',
      () async {
        final cases = <Future<http.Response> Function(http.Request)>[
          (r) async => throw http.ClientException('sin red'),
          (r) async => _json(503, {}),
          (r) async => http.Response('<html>', 502),
          (r) => Completer<http.Response>().future,
        ];
        for (final handler in cases) {
          expect(
            await _failure(
              _provider(
                handler,
                timeout: const Duration(milliseconds: 50),
              ).lookup(IdentityKind.dni, '12345678'),
            ),
            IdentityFailureKind.unavailable,
          );
        }
      },
    );

    test('sin sesión de Firebase no se consulta', () async {
      var called = false;
      final kind = await _failure(
        _provider((r) async {
          called = true;
          return _json(200, {});
        }, token: () async => null).lookup(IdentityKind.dni, '12345678'),
      );
      expect(kind, IdentityFailureKind.unauthorized);
      expect(called, isFalse);
    });
  });

  group('IdentityLookupService', () {
    test('rechaza formatos inválidos sin consultar', () async {
      final spy = _Spy();
      final service = IdentityLookupService({
        IdentityKind.dni: spy,
        IdentityKind.ce: spy,
      });
      expect(
        await _failure(service.lookup(IdentityKind.dni, '1234')),
        IdentityFailureKind.invalidNumber,
      );
      expect(
        await _failure(service.lookup(IdentityKind.ce, 'AB-1')),
        IdentityFailureKind.invalidNumber,
      );
      expect(spy.calls, isEmpty);
    });

    test('normaliza el CE y enruta por tipo de documento', () async {
      final dni = _Spy();
      final ce = _Spy();
      final service = IdentityLookupService({
        IdentityKind.dni: dni,
        IdentityKind.ce: ce,
      });
      await service.lookup(IdentityKind.ce, ' abc123456 ');
      await service.lookup(IdentityKind.dni, '12345678');
      expect(ce.calls, ['ABC123456']);
      expect(dni.calls, ['12345678']);
    });

    test('cambiar el proveedor de un tipo no toca al otro', () async {
      final nuevo = _Spy();
      final viejo = _Spy();
      final service = IdentityLookupService({
        IdentityKind.dni: viejo,
        IdentityKind.ce: nuevo,
      });
      await service.lookup(IdentityKind.ce, '001077238');
      expect(viejo.calls, isEmpty);
      expect(nuevo.calls, ['001077238']);
    });

    test('sin proveedor configurado: no configurado y no disponible', () async {
      const service = IdentityLookupService({});
      expect(service.isAvailable(IdentityKind.dni), isFalse);
      expect(
        await _failure(service.lookup(IdentityKind.dni, '12345678')),
        IdentityFailureKind.notConfigured,
      );
    });
  });
}

class _Spy implements IdentityLookupProvider {
  final calls = <String>[];

  @override
  Future<IdentityPerson> lookup(IdentityKind kind, String number) async {
    calls.add(number);
    return IdentityPerson(
      numero: number,
      nombres: 'ANA',
      apellidoPaterno: 'PEREZ',
      apellidoMaterno: '',
    );
  }
}
