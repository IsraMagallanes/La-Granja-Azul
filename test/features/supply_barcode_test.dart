import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/inventory/barcode/barcode_code.dart';
import 'package:granja_azul/features/inventory/barcode/product_image.dart';
import 'package:granja_azul/features/inventory/barcode/product_lookup.dart';
import 'package:granja_azul/features/inventory/controllers/inventory_providers.dart';
import 'package:granja_azul/features/inventory/models/inventory_models.dart';
import 'package:granja_azul/features/inventory/screens/supplies_screen.dart';
import 'package:granja_azul/features/menu/controllers/menu_providers.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;

import '../support/fakes.dart';
import 'inventory_test.dart' show FakeInventoryRepository;

// EAN-13 válido de ejemplo y un UPC-A de 12 dígitos válido.
const _ean = '7501055363056';
const _upcA = '036000291452';

Uint8List _png({int size = 64}) {
  final image = img.Image(width: size, height: size);
  for (final p in image) {
    p
      ..r = (p.x * 4) % 256
      ..g = (p.y * 4) % 256
      ..b = 120;
  }
  return Uint8List.fromList(img.encodePng(image));
}

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

class _FakeSource implements ProductSourceClient {
  _FakeSource(this.outcome);
  LookupOutcome outcome;
  final codes = <String>[];

  @override
  Future<LookupOutcome> lookup(String code) async {
    codes.add(code);
    return outcome;
  }
}

LookupOutcome _found(
  ProductSource source, {
  String name = 'Aceite Primor 1 L',
  String? image = 'https://img.example/p.jpg',
}) => LookupOutcome.found(
  ProductInfo(name: name, imageUrl: image, source: source),
);

LookupOutcome _fail(LookupIssue issue) => LookupOutcome.failed(issue);

void main() {
  group('código de barras', () {
    test('acepta EAN-13, EAN-8 y UPC con dígito verificador correcto', () {
      expect(BarcodeCode.normalize(_ean), _ean);
      expect(BarcodeCode.normalize('96385074'), '96385074'); // EAN-8
      expect(BarcodeCode.normalize(_upcA), '0$_upcA'); // UPC-A → GTIN-13
    });

    test('un UPC-A y su EAN-13 con 0 delante son el mismo código', () {
      expect(BarcodeCode.normalize('0$_upcA'), BarcodeCode.normalize(_upcA));
    });

    test('expande un UPC-E al UPC-A equivalente', () {
      // UPC-E 01234531 = UPC-A 012300000451.
      expect(BarcodeCode.normalize('01234531'), '0012300000451');
    });

    test('tolera espacios y guiones al escribirlo', () {
      expect(BarcodeCode.normalize(' 750 1055-363056 '), _ean);
    });

    test('rechaza dígito verificador, longitud, letras y vacíos', () {
      expect(BarcodeCode.normalize('7501055363057'), isNull);
      expect(BarcodeCode.normalize('123'), isNull);
      expect(BarcodeCode.normalize('75010553630561'), isNull);
      expect(BarcodeCode.normalize('75010553630AB'), isNull);
      expect(BarcodeCode.normalize(''), isNull);
      expect(BarcodeCode.normalize(null), isNull);
    });

    test('validate da mensajes para el campo manual', () {
      expect(BarcodeCode.validate(''), contains('Ingresa'));
      expect(BarcodeCode.validate('123'), contains('no válido'));
      expect(BarcodeCode.validate(_ean), isNull);
    });
  });

  group('Open Food Facts', () {
    OpenFoodFactsClient client(http.Client c, {RateBudget? budget}) =>
        OpenFoodFactsClient(c, budget: budget);

    test('devuelve solo nombre (preferencia es) e imagen https', () async {
      late http.Request seen;
      final c = client(
        MockClient((r) async {
          seen = r;
          return _json({
            'status': 'success',
            'product': {
              'product_name': 'Cooking oil',
              'product_name_es': 'Aceite de cocina',
              'image_front_url': 'https://images.openfoodfacts.org/x.jpg',
              'nutriments': {'fat': 100},
              'brands': 'Marca',
            },
          });
        }),
      );
      final out = await c.lookup(_ean);
      expect(out.info!.name, 'Aceite de cocina');
      expect(out.info!.imageUrl, 'https://images.openfoodfacts.org/x.jpg');
      expect(out.info!.source, ProductSource.openFoodFacts);
      expect(seen.url.host, 'world.openfoodfacts.org');
      expect(seen.url.path, '/api/v3/product/$_ean.json');
      expect(seen.url.queryParameters['fields'], contains('product_name'));
      expect(seen.headers['User-Agent'], lookupUserAgent);
    });

    test('producto sin nombre, 404 o status failure: no encontrado', () async {
      for (final r in [
        http.Response(jsonEncode({'status': 'failure'}), 404),
        _json({'status': 'failure', 'product': null}),
        _json({
          'status': 'success',
          'product': {'product_name': '  '},
        }),
      ]) {
        final out = await client(MockClient((_) async => r)).lookup(_ean);
        expect(out.issue, LookupIssue.notFound);
      }
    });

    test('una imagen sin https se descarta, el nombre se conserva', () async {
      final out = await client(
        MockClient(
          (_) async => _json({
            'status': 'success',
            'product': {'product_name': 'Sal', 'image_front_url': 'http://x/y'},
          }),
        ),
      ).lookup(_ean);
      expect(out.info!.name, 'Sal');
      expect(out.info!.imageUrl, isNull);
    });

    test(
      '429 y fallos del servidor se distinguen; sin red es «offline»',
      () async {
        expect(
          (await client(MockClient((_) async => http.Response('', 429)))
                  .lookup(_ean))
              .issue,
          LookupIssue.rateLimited,
        );
        expect(
          (await client(MockClient((_) async => http.Response('', 503)))
                  .lookup(_ean))
              .issue,
          LookupIssue.unavailable,
        );
        expect(
          (await client(
            MockClient((_) async => throw http.ClientException('sin red')),
          ).lookup(_ean)).issue,
          LookupIssue.offline,
        );
      },
    );

    test('respeta su límite local sin llamar a la red', () async {
      var calls = 0;
      final c = client(
        MockClient((_) async {
          calls++;
          return _json({'status': 'failure'}, 404);
        }),
        budget: RateBudget(perWindow: 2, window: const Duration(minutes: 1)),
      );
      await c.lookup(_ean);
      await c.lookup(_ean);
      final third = await c.lookup(_ean);
      expect(third.issue, LookupIssue.rateLimited);
      expect(calls, 2);
    });
  });

  group('UPCitemdb', () {
    UpcItemDbClient client(http.Client c, {RateBudget? budget}) =>
        UpcItemDbClient(c, budget: budget);

    test('usa el plan gratuito y toma título e imagen https', () async {
      late http.Request seen;
      final out = await client(
        MockClient((r) async {
          seen = r;
          return _json({
            'code': 'OK',
            'items': [
              {
                'title': 'Aceite Vegetal 1L',
                'brand': 'X',
                'offers': [
                  {'price': 9.9},
                ],
                'images': [
                  'http://insecure/x.jpg',
                  'https://cdn.example/a.jpg',
                ],
              },
            ],
          });
        }),
      ).lookup(_ean);
      expect(out.info!.name, 'Aceite Vegetal 1L');
      expect(out.info!.imageUrl, 'https://cdn.example/a.jpg');
      expect(out.info!.source, ProductSource.upcItemDb);
      expect(seen.url.host, 'api.upcitemdb.com');
      expect(seen.url.path, '/prod/trial/lookup');
      expect(seen.url.queryParameters['upc'], _ean);
    });

    test('sin resultados, límite agotado o sin red', () async {
      expect(
        (await client(
          MockClient((_) async => _json({'code': 'OK', 'items': []})),
        ).lookup(_ean)).issue,
        LookupIssue.notFound,
      );
      expect(
        (await client(
          MockClient((_) async => _json({'code': 'EXCEED_LIMIT'}, 429)),
        ).lookup(_ean)).issue,
        LookupIssue.rateLimited,
      );
      expect(
        (await client(
          MockClient((_) async => throw http.ClientException('sin red')),
        ).lookup(_ean)).issue,
        LookupIssue.offline,
      );
    });

    test('espacia las consultas y respeta el tope diario', () async {
      var now = DateTime(2026, 11, 28, 10);
      var calls = 0;
      final c = client(
        MockClient((_) async {
          calls++;
          return _json({'code': 'OK', 'items': []});
        }),
        budget: RateBudget(
          perWindow: 1,
          window: const Duration(seconds: 10),
          perDay: 2,
          clock: () => now,
        ),
      );
      await c.lookup(_ean);
      expect((await c.lookup(_ean)).issue, LookupIssue.rateLimited); // ráfaga
      now = now.add(const Duration(seconds: 11));
      await c.lookup(_ean);
      now = now.add(const Duration(seconds: 11));
      expect((await c.lookup(_ean)).issue, LookupIssue.rateLimited); // tope
      expect(calls, 2);
      now = now.add(const Duration(days: 1));
      await c.lookup(_ean);
      expect(calls, 3);
    });
  });

  group('consulta combinada', () {
    test(
      'Open Food Facts primero; UPCitemdb no se consulta si basta',
      () async {
        final off = _FakeSource(_found(ProductSource.openFoodFacts));
        final upc = _FakeSource(_found(ProductSource.upcItemDb));
        final r = await ProductLookupService(
          primary: off,
          secondary: upc,
        ).lookup(_ean);
        expect(r.product!.source, ProductSource.openFoodFacts);
        expect(upc.codes, isEmpty);
      },
    );

    test('si Open Food Facts no lo tiene, usa UPCitemdb', () async {
      final r = await ProductLookupService(
        primary: _FakeSource(_fail(LookupIssue.notFound)),
        secondary: _FakeSource(_found(ProductSource.upcItemDb)),
      ).lookup(_ean);
      expect(r.product!.source, ProductSource.upcItemDb);
    });

    test(
      'si ninguno lo tiene: mensaje con el motivo de cada servicio',
      () async {
        final r = await ProductLookupService(
          primary: _FakeSource(_fail(LookupIssue.notFound)),
          secondary: _FakeSource(_fail(LookupIssue.rateLimited)),
        ).lookup(_ean);
        expect(r.product, isNull);
        expect(r.offline, isFalse);
        expect(r.message, contains('Open Food Facts'));
        expect(r.message, contains('límite'));
        expect(r.message, contains('manual'));
      },
    );

    test('sin conexión se explica y se puede seguir manualmente', () async {
      final r = await ProductLookupService(
        primary: _FakeSource(_fail(LookupIssue.offline)),
        secondary: _FakeSource(_fail(LookupIssue.offline)),
      ).lookup(_ean);
      expect(r.offline, isTrue);
      expect(r.message, contains('Sin conexión'));
    });
  });

  group('imagen del producto', () {
    ProductImageService service(Future<http.Response> Function() reply) =>
        ProductImageService(MockClient((_) => reply()));

    test(
      'descarga, comprueba y reduce a un JPEG que cabe en Firestore',
      () async {
        final bytes = await service(
          () async => http.Response.bytes(
            _png(size: 900),
            200,
            headers: {'content-type': 'image/png'},
          ),
        ).fetch('https://img.example/a.png');
        expect(bytes, isNotNull);
        expect(bytes!.length, lessThanOrEqualTo(100000));
        expect(img.decodeJpg(bytes), isNotNull);
      },
    );

    test(
      'inaccesible, no imagen, ilegible, enorme o sin https: null',
      () async {
        expect(
          await service(() async => http.Response('', 404))
              .fetch('https://x.example/a.jpg'),
          isNull,
        );
        expect(
          await service(
            () async => http.Response(
              '<html>',
              200,
              headers: {'content-type': 'text/html'},
            ),
          ).fetch('https://x.example/a.jpg'),
          isNull,
        );
        expect(
          await service(
            () async => http.Response(
              'no soy imagen',
              200,
              headers: {'content-type': 'image/jpeg'},
            ),
          ).fetch('https://x.example/a.jpg'),
          isNull,
        );
        expect(
          await service(
            () async => http.Response.bytes(
              Uint8List(ProductImageService.maxDownloadBytes + 1),
              200,
              headers: {'content-type': 'image/jpeg'},
            ),
          ).fetch('https://x.example/a.jpg'),
          isNull,
        );
        expect(
          await service(
            () async => http.Response.bytes(
              _png(),
              200,
              headers: {'content-type': 'image/png'},
            ),
          ).fetch('http://x.example/a.png'),
          isNull,
        );
        expect(
          await service(() async => throw http.ClientException('sin red'))
              .fetch('https://x.example/a.jpg'),
          isNull,
        );
      },
    );
  });

  group('formulario de insumos', () {
    late FakeInventoryRepository repo;
    late _FakeSource off;
    late _FakeSource upc;
    late _Picker picker;
    late String? scanned;
    late Uint8List image;
    late int imageCalls;

    setUp(() {
      repo = FakeInventoryRepository();
      off = _FakeSource(_fail(LookupIssue.notFound));
      upc = _FakeSource(_fail(LookupIssue.notFound));
      picker = _Picker();
      scanned = _ean;
      image = _png(size: 300);
      imageCalls = 0;
    });

    Supply existing({String? barcode}) => Supply(
      id: 'e1',
      name: 'Aceite Primor',
      unit: SupplyUnit.l,
      stock: 2500,
      minStock: 1000,
      active: true,
      barcode: barcode,
    );

    Future<void> pump(
      WidgetTester tester, {
      List<Supply> supplies = const [],
    }) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      repo.supplies.add(supplies);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            inventoryRepositoryProvider.overrideWithValue(repo),
            menuCatalogProvider.overrideWith(
              (ref) => Stream.value(const MenuCatalog([], [])),
            ),
            sessionProvider.overrideWith(
              (ref) => Stream.value(
                Authenticated(buildUser(uid: 'st', role: UserRole.cocina)),
              ),
            ),
            barcodeReaderProvider.overrideWithValue((_) async => scanned),
            productLookupServiceProvider.overrideWithValue(
              ProductLookupService(primary: off, secondary: upc),
            ),
            productImageServiceProvider.overrideWithValue(
              ProductImageService(
                MockClient((_) async {
                  imageCalls++;
                  return http.Response.bytes(
                    image,
                    200,
                    headers: {'content-type': 'image/png'},
                  );
                }),
              ),
            ),
            productPhotoPickerProvider.overrideWithValue(picker),
          ],
          child: const MaterialApp(home: Scaffold(body: SuppliesScreen())),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nuevo insumo'));
      await tester.pumpAndSettle();
    }

    Future<void> scan(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('scan-barcode')));
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
    }

    Finder nameField() => find.widgetWithText(TextFormField, 'Nombre');

    testWidgets(
      'registro manual sin código: no pide ni guarda código ni foto',
      (tester) async {
        await pump(tester);
        await tester.enterText(nameField(), 'Sal fina');
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Stock mínimo (kg)'),
          '2',
        );
        await save(tester);
        expect(repo.created!.name, 'Sal fina');
        expect(repo.createdBarcode, isNull);
        expect(repo.createdPhoto, isNull);
        expect(off.codes, isEmpty);
      },
    );

    testWidgets('producto de Open Food Facts: nombre e imagen, con su origen', (
      tester,
    ) async {
      off.outcome = _found(ProductSource.openFoodFacts);
      await pump(tester);
      await scan(tester);
      expect(off.codes, [_ean]);
      expect(upc.codes, isEmpty);
      expect(find.byKey(const ValueKey('barcode-chip')), findsOneWidget);
      expect(find.byKey(const ValueKey('photo-image')), findsOneWidget);
      expect(find.byKey(const ValueKey('source-note')), findsOneWidget);
      expect(find.textContaining('Open Food Facts'), findsOneWidget);
      expect(
        tester.widget<TextFormField>(nameField()).controller!.text,
        'Aceite Primor 1 L',
      );
      // Nada se guarda hasta confirmar.
      expect(repo.created, isNull);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Stock mínimo (kg)'),
        '1',
      );
      await save(tester);
      expect(repo.createdBarcode!.code, _ean);
      expect(repo.createdBarcode!.nameSource, 'openfoodfacts');
      expect(repo.createdBarcode!.imageSource, 'openfoodfacts');
      expect(repo.createdPhoto, isNotNull);
      expect(repo.createdPhoto!.length, lessThanOrEqualTo(100000));
    });

    testWidgets('producto de UPCitemdb cuando Open Food Facts no lo tiene', (
      tester,
    ) async {
      upc.outcome = _found(ProductSource.upcItemDb, name: 'Harina Blanca');
      await pump(tester);
      await scan(tester);
      expect(off.codes, [_ean]);
      expect(upc.codes, [_ean]);
      expect(find.textContaining('UPCitemdb'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Stock mínimo (kg)'),
        '1',
      );
      await save(tester);
      expect(repo.created!.name, 'Harina Blanca');
      expect(repo.createdBarcode!.nameSource, 'upcitemdb');
      expect(repo.createdBarcode!.imageSource, 'upcitemdb');
    });

    testWidgets(
      'producto no encontrado: aviso y formulario manual con el código',
      (tester) async {
        await pump(tester);
        await scan(tester);
        expect(find.byKey(const ValueKey('lookup-notice')), findsOneWidget);
        expect(
          find.textContaining('No se encontró el producto'),
          findsOneWidget,
        );
        await tester.enterText(nameField(), 'Producto local');
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Stock mínimo (kg)'),
          '1',
        );
        await save(tester);
        expect(repo.created!.name, 'Producto local');
        expect(repo.createdBarcode!.code, _ean);
        expect(repo.createdBarcode!.nameSource, 'manual');
        expect(repo.createdPhoto, isNull);
      },
    );

    testWidgets('producto sin imagen: se registra sin fotografía', (
      tester,
    ) async {
      off.outcome = _found(ProductSource.openFoodFacts, image: null);
      await pump(tester);
      await scan(tester);
      expect(find.byKey(const ValueKey('photo-image')), findsNothing);
      expect(find.textContaining('no tiene imagen'), findsOneWidget);
      expect(imageCalls, 0);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Stock mínimo (kg)'),
        '1',
      );
      await save(tester);
      expect(repo.createdPhoto, isNull);
      expect(repo.createdBarcode!.imageSource, isNull);
      expect(repo.createdBarcode!.nameSource, 'openfoodfacts');
    });

    testWidgets('imagen inaccesible: se conserva el nombre y se avisa', (
      tester,
    ) async {
      off.outcome = _found(ProductSource.openFoodFacts);
      image = Uint8List.fromList([1, 2, 3]); // no es una imagen
      await pump(tester);
      await scan(tester);
      expect(imageCalls, 1);
      expect(find.byKey(const ValueKey('photo-image')), findsNothing);
      expect(find.textContaining('no está disponible'), findsOneWidget);
      expect(
        tester.widget<TextFormField>(nameField()).controller!.text,
        'Aceite Primor 1 L',
      );
    });

    testWidgets('editar el nombre sugerido lo marca como manual', (
      tester,
    ) async {
      off.outcome = _found(ProductSource.openFoodFacts);
      await pump(tester);
      await scan(tester);
      await tester.enterText(nameField(), 'Aceite de la casa');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Stock mínimo (kg)'),
        '1',
      );
      await save(tester);
      expect(repo.created!.name, 'Aceite de la casa');
      expect(repo.createdBarcode!.nameSource, 'manual');
      expect(repo.createdBarcode!.imageSource, 'openfoodfacts');
    });

    testWidgets('sustituir la foto por la de la cámara y quitarla', (
      tester,
    ) async {
      off.outcome = _found(ProductSource.openFoodFacts);
      picker.next = _png(size: 700);
      await pump(tester);
      await scan(tester);
      await tester.tap(find.byKey(const ValueKey('photo-camera')));
      await tester.pumpAndSettle();
      expect(picker.cameraAsked, isTrue);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Stock mínimo (kg)'),
        '1',
      );
      await save(tester);
      expect(repo.createdBarcode!.imageSource, 'camara');
      expect(repo.createdPhoto!.length, lessThanOrEqualTo(100000));
    });

    testWidgets('quitar la imagen sugerida guarda el insumo sin foto', (
      tester,
    ) async {
      off.outcome = _found(ProductSource.openFoodFacts);
      await pump(tester);
      await scan(tester);
      await tester.tap(find.byKey(const ValueKey('photo-remove')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('photo-image')), findsNothing);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Stock mínimo (kg)'),
        '1',
      );
      await save(tester);
      expect(repo.createdPhoto, isNull);
      expect(repo.createdBarcode!.imageSource, isNull);
    });

    testWidgets('una foto elegida de la galería que no es imagen se rechaza', (
      tester,
    ) async {
      picker.next = Uint8List.fromList([9, 9, 9]);
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('photo-gallery')));
      await tester.pumpAndSettle();
      expect(find.textContaining('No se pudo leer la imagen'), findsOneWidget);
      expect(find.byKey(const ValueKey('photo-image')), findsNothing);
    });

    testWidgets(
      'código ya registrado: muestra el insumo, no guarda y permite abrirlo',
      (tester) async {
        await pump(tester, supplies: [existing(barcode: _ean)]);
        await scan(tester);
        expect(find.byKey(const ValueKey('duplicate-card')), findsOneWidget);
        expect(find.textContaining('Aceite Primor'), findsWidgets);
        expect(
          off.codes,
          isEmpty,
          reason: 'no consulta las APIs de un duplicado',
        );
        await tester.enterText(nameField(), 'Otro');
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Stock mínimo (kg)'),
          '1',
        );
        await save(tester);
        expect(repo.created, isNull);
        await tester.tap(find.byKey(const ValueKey('open-duplicate')));
        await tester.pumpAndSettle();
        expect(find.text('Editar insumo'), findsOneWidget);
        expect(
          tester.widget<TextFormField>(nameField()).controller!.text,
          'Aceite Primor',
        );
      },
    );

    testWidgets(
      'duplicado detectado en el servidor aunque la lista local no lo tenga',
      (tester) async {
        repo.barcodeOwners[_ean] = 'e1';
        await pump(tester, supplies: [existing()]);
        await scan(tester);
        expect(find.byKey(const ValueKey('duplicate-card')), findsOneWidget);
      },
    );

    testWidgets('sin conexión: se explica y se puede continuar manualmente', (
      tester,
    ) async {
      off.outcome = _fail(LookupIssue.offline);
      upc.outcome = _fail(LookupIssue.offline);
      await pump(tester);
      await scan(tester);
      expect(find.textContaining('Sin conexión'), findsOneWidget);
      await tester.enterText(nameField(), 'Fideos');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Stock mínimo (kg)'),
        '1',
      );
      await save(tester);
      expect(repo.created!.name, 'Fideos');
      expect(repo.createdBarcode!.code, _ean);
    });

    testWidgets(
      'cancelar el escaneo deja el formulario como estaba y se puede repetir',
      (tester) async {
        scanned = null;
        await pump(tester);
        await scan(tester);
        expect(find.byKey(const ValueKey('barcode-chip')), findsNothing);
        expect(off.codes, isEmpty);
        scanned = _ean;
        await scan(tester);
        expect(find.byKey(const ValueKey('barcode-chip')), findsOneWidget);
      },
    );

    testWidgets('quitar el código descarta lo sugerido', (tester) async {
      off.outcome = _found(ProductSource.openFoodFacts);
      await pump(tester);
      await scan(tester);
      await tester.tap(find.byIcon(Icons.cancel)); // eliminar del Chip
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('barcode-chip')), findsNothing);
      expect(find.byKey(const ValueKey('photo-image')), findsNothing);
    });
  });
}

class _Picker implements ProductPhotoPicker {
  Uint8List? next;
  bool cameraAsked = false;

  @override
  Future<Uint8List?> pick({required bool camera}) async {
    cameraAsked = camera;
    return next;
  }
}
