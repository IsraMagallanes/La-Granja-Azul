import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/identity_models.dart';
import 'identity_lookup_provider.dart';
import '../../../core/l10n/current_l10n.dart';

/// Consulta Factiliza a través del servidor intermedio propio.
///
/// El token de Factiliza vive solo en ese servidor; la app envía el token de
/// sesión de Firebase del usuario. Las rutas replican las de Factiliza:
/// `GET {base}/dni/info/{dni}` y `GET {base}/cee/info/{cee}`.
class FactilizaProxyProvider implements IdentityLookupProvider {
  FactilizaProxyProvider({
    required this.baseUrl,
    required this.readSessionToken,
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Future<String?> Function() readSessionToken;
  final http.Client _client;
  final Duration timeout;

  @override
  Future<IdentityPerson> lookup(IdentityKind kind, String number) async {
    final session = await readSessionToken();
    if (session == null) {
      throw IdentityLookupException(
        IdentityFailureKind.unauthorized,
        currentL10n.msgIdentitySessionNotAllowed,
      );
    }
    final segment = kind == IdentityKind.dni ? 'dni' : 'cee';
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final uri = Uri.parse('$base/$segment/info/${Uri.encodeComponent(number)}');
    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'Authorization': 'Bearer $session'})
          .timeout(timeout);
    } on TimeoutException {
      throw _unavailable(currentL10n.msgIdentityElServicioDeConsulta2);
    } on Object {
      throw _unavailable(currentL10n.msgIdentityNoSePudoConectar);
    }
    return _parse(response, kind, number);
  }

  IdentityPerson _parse(
    http.Response response,
    IdentityKind kind,
    String number,
  ) {
    Map<String, dynamic>? body;
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) body = decoded;
    } on FormatException {
      body = null;
    }
    final data = body?['data'];
    final status = response.statusCode;
    if (status == 200 && data is Map<String, dynamic>) {
      final nombres = _text(data['nombres']);
      final paterno = _text(data['apellido_paterno']);
      final materno = _text(data['apellido_materno']);
      if (nombres.isEmpty && paterno.isEmpty && materno.isEmpty) {
        throw _notFound(kind);
      }
      final returned = _text(data['numero']);
      return IdentityPerson(
        numero: returned.isEmpty ? number : returned,
        nombres: nombres,
        apellidoPaterno: paterno,
        apellidoMaterno: materno,
      );
    }
    final message = _text(body?['message']).toLowerCase();
    if (status == 404) throw _notFound(kind);
    if (status == 401) {
      throw IdentityLookupException(
        IdentityFailureKind.unauthorized,
        currentL10n.msgIdentitySessionInvalid,
      );
    }
    if (status == 403) {
      throw IdentityLookupException(
        IdentityFailureKind.forbidden,
        currentL10n.msgIdentityNoPermission,
      );
    }
    if (status == 402 ||
        status == 429 ||
        message.contains('tope') ||
        message.contains('límite') ||
        message.contains('limite')) {
      throw IdentityLookupException(
        IdentityFailureKind.quota,
        currentL10n.msgIdentityQuota,
      );
    }
    // Factiliza documenta solo 400 para errores y no distingue "no existe" de
    // otros fallos: con un cuerpo válido se informa como no encontrado y el
    // formulario sigue disponible para el registro manual.
    if (status == 400 && body != null) throw _notFound(kind);
    throw _unavailable(currentL10n.msgIdentityElServicioDeConsulta);
  }

  static String _text(Object? value) => value is String ? value.trim() : '';

  static IdentityLookupException _notFound(IdentityKind kind) =>
      IdentityLookupException(
        IdentityFailureKind.notFound,
        currentL10n.msgIdentityNotFound(kind.label),
      );

  static IdentityLookupException _unavailable(String message) =>
      IdentityLookupException(IdentityFailureKind.unavailable, message);
}
