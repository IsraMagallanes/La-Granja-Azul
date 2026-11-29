import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/l10n/current_l10n.dart';

/// Servicio del que procede el nombre y la imagen de un producto.
enum ProductSource {
  openFoodFacts('openfoodfacts'),
  upcItemDb('upcitemdb');

  const ProductSource(this.value);

  /// Etiqueta en el idioma activo.
  String get label => switch (this) {
    openFoodFacts => currentL10n.enumProductSourceOpenFoodFacts,
    upcItemDb => currentL10n.enumProductSourceUpcItemDb,
  };
  final String value;
}

/// Lo único que se toma de las bases de datos: nombre e imagen (URL).
class ProductInfo {
  const ProductInfo({required this.name, this.imageUrl, required this.source});

  final String name;
  final String? imageUrl;
  final ProductSource source;
}

/// Por qué un servicio no devolvió un producto.
enum LookupIssue {
  notFound,
  offline,
  rateLimited,
  unavailable;

  String get text => switch (this) {
    notFound => currentL10n.lookupIssueNotFound,
    offline => currentL10n.lookupIssueOffline,
    rateLimited => currentL10n.lookupIssueRateLimited,
    unavailable => currentL10n.lookupIssueUnavailable,
  };
}

class LookupOutcome {
  const LookupOutcome.found(ProductInfo this.info) : issue = null;
  const LookupOutcome.failed(LookupIssue this.issue) : info = null;

  final ProductInfo? info;
  final LookupIssue? issue;
}

/// Identificación exigida por Open Food Facts: `Nombre/versión (contacto)`.
/// Cambiar el contacto por un correo del negocio antes de publicar la app.
const lookupUserAgent = 'GranjaAzul/1.0 (pe.rgkingenieros.granja_azul)';

const _timeout = Duration(seconds: 10);

/// Límite de peticiones por ventana, en memoria. Si se agota, no se llama.
class RateBudget {
  RateBudget({
    required this.perWindow,
    required this.window,
    this.perDay,
    this.clock = DateTime.now,
  });

  final int perWindow;
  final Duration window;
  final int? perDay;
  final DateTime Function() clock;
  final _recent = <DateTime>[];
  int _today = 0;
  String _day = '';

  bool tryTake() {
    final now = clock();
    final day = '${now.year}-${now.month}-${now.day}';
    if (day != _day) {
      _day = day;
      _today = 0;
    }
    _recent.removeWhere((t) => now.difference(t) >= window);
    if (_recent.length >= perWindow || (perDay != null && _today >= perDay!)) {
      return false;
    }
    _recent.add(now);
    _today++;
    return true;
  }
}

abstract interface class ProductSourceClient {
  Future<LookupOutcome> lookup(String code);
}

LookupIssue _issueOf(Object error) =>
    error is http.ClientException || error is TimeoutException
    ? LookupIssue.offline
    : LookupIssue.unavailable;

/// Open Food Facts (API v3). Lecturas: 15 por minuto y por IP; exige un
/// User-Agent propio. Datos bajo ODbL; imágenes bajo CC BY-SA (se atribuye la
/// procedencia en la interfaz).
class OpenFoodFactsClient implements ProductSourceClient {
  OpenFoodFactsClient(
    this._http, {
    RateBudget? budget,
    this.host = 'world.openfoodfacts.org',
  }) : _budget =
           budget ??
           RateBudget(perWindow: 10, window: const Duration(minutes: 1));

  final http.Client _http;
  final RateBudget _budget;
  final String host;

  @override
  Future<LookupOutcome> lookup(String code) async {
    if (!_budget.tryTake()) {
      return const LookupOutcome.failed(LookupIssue.rateLimited);
    }
    try {
      final uri = Uri.https(host, '/api/v3/product/$code.json', {
        'fields': 'product_name,product_name_es,image_front_url',
      });
      final response = await _http
          .get(uri, headers: {'User-Agent': lookupUserAgent})
          .timeout(_timeout);
      if (response.statusCode == 404) {
        return const LookupOutcome.failed(LookupIssue.notFound);
      }
      if (response.statusCode == 429) {
        return const LookupOutcome.failed(LookupIssue.rateLimited);
      }
      if (response.statusCode != 200) {
        return const LookupOutcome.failed(LookupIssue.unavailable);
      }
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final product = body is Map ? body['product'] : null;
      if (body is! Map || body['status'] != 'success' || product is! Map) {
        return const LookupOutcome.failed(LookupIssue.notFound);
      }
      final name =
          _text(product['product_name_es']) ?? _text(product['product_name']);
      if (name == null) {
        return const LookupOutcome.failed(LookupIssue.notFound);
      }
      return LookupOutcome.found(
        ProductInfo(
          name: name,
          imageUrl: _httpsUrl(product['image_front_url']),
          source: ProductSource.openFoodFacts,
        ),
      );
    } catch (error) {
      return LookupOutcome.failed(_issueOf(error));
    }
  }
}

/// UPCitemdb, plan gratuito sin registro (`/prod/trial`): 100 consultas
/// combinadas por día y por IP, con un tope de ráfaga (se espacian 10 s).
class UpcItemDbClient implements ProductSourceClient {
  UpcItemDbClient(
    this._http, {
    RateBudget? budget,
    this.host = 'api.upcitemdb.com',
  }) : _budget =
           budget ??
           RateBudget(
             perWindow: 1,
             window: const Duration(seconds: 10),
             perDay: 90, // margen bajo las 100 diarias
           );

  final http.Client _http;
  final RateBudget _budget;
  final String host;

  @override
  Future<LookupOutcome> lookup(String code) async {
    if (!_budget.tryTake()) {
      return const LookupOutcome.failed(LookupIssue.rateLimited);
    }
    try {
      final response = await _http
          .get(
            Uri.https(host, '/prod/trial/lookup', {'upc': code}),
            headers: {
              'User-Agent': lookupUserAgent,
              'Accept': 'application/json',
            },
          )
          .timeout(_timeout);
      if (response.statusCode == 429) {
        return const LookupOutcome.failed(LookupIssue.rateLimited);
      }
      final body = _decode(response);
      if (body is Map && body['code'] == 'EXCEED_LIMIT') {
        return const LookupOutcome.failed(LookupIssue.rateLimited);
      }
      if (response.statusCode >= 500) {
        return const LookupOutcome.failed(LookupIssue.unavailable);
      }
      final items = body is Map ? body['items'] : null;
      if (response.statusCode != 200 || items is! List || items.isEmpty) {
        return const LookupOutcome.failed(LookupIssue.notFound);
      }
      final item = items.first;
      final name = item is Map ? _text(item['title']) : null;
      if (name == null) {
        return const LookupOutcome.failed(LookupIssue.notFound);
      }
      final images = item['images'];
      String? image;
      if (images is List) {
        for (final candidate in images) {
          image = _httpsUrl(candidate);
          if (image != null) break;
        }
      }
      return LookupOutcome.found(
        ProductInfo(
          name: name,
          imageUrl: image,
          source: ProductSource.upcItemDb,
        ),
      );
    } catch (error) {
      return LookupOutcome.failed(_issueOf(error));
    }
  }

  static Object? _decode(http.Response r) {
    try {
      return jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {
      return null;
    }
  }
}

String? _text(Object? value) {
  if (value is! String) return null;
  final t = value.trim().replaceAll(RegExp(r'\s+'), ' ');
  return t.isEmpty ? null : (t.length > 60 ? t.substring(0, 60).trim() : t);
}

String? _httpsUrl(Object? value) {
  if (value is! String) return null;
  final uri = Uri.tryParse(value.trim());
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
      ? uri.toString()
      : null;
}

/// Resultado de buscar un código en ambos servicios.
class ProductLookupResult {
  const ProductLookupResult({this.product, this.issues = const {}});

  final ProductInfo? product;

  /// Por servicio que no lo devolvió.
  final Map<ProductSource, LookupIssue> issues;

  bool get offline =>
      product == null &&
      issues.isNotEmpty &&
      issues.values.every((i) => i == LookupIssue.offline);

  /// Explicación para mostrar cuando no hay producto.
  String get message {
    if (product != null) return '';
    if (offline) {
      return currentL10n.msgInventorySinConexionNoSe;
    }
    final detail = [
      for (final e in issues.entries) '${e.key.label} ${e.value.text}',
    ].join('; ');
    return detail.isEmpty
        ? currentL10n.lookupNoProduct
        : currentL10n.lookupNoProductDetail(detail);
  }
}

/// Open Food Facts primero; UPCitemdb solo si el primero no devolvió un
/// producto válido (nombre).
class ProductLookupService {
  ProductLookupService({
    required ProductSourceClient primary,
    required ProductSourceClient secondary,
  }) : _primary = primary,
       _secondary = secondary;

  final ProductSourceClient _primary;
  final ProductSourceClient _secondary;

  Future<ProductLookupResult> lookup(String code) async {
    final first = await _primary.lookup(code);
    if (first.info != null) return ProductLookupResult(product: first.info);
    final second = await _secondary.lookup(code);
    if (second.info != null) return ProductLookupResult(product: second.info);
    return ProductLookupResult(
      issues: {
        ProductSource.openFoodFacts: first.issue!,
        ProductSource.upcItemDb: second.issue!,
      },
    );
  }
}
