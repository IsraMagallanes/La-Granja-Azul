import '../../../core/l10n/current_l10n.dart';
import '../../../core/validators/peru_ids.dart';

/// Redes sociales que acepta el perfil, con los dominios válidos de cada una.
enum SocialNetwork {
  facebook('facebook', ['facebook.com', 'fb.com']),
  instagram('instagram', ['instagram.com']),
  tiktok('tiktok', ['tiktok.com']),
  youtube('youtube', ['youtube.com', 'youtu.be']),
  x('x', ['x.com', 'twitter.com']);

  const SocialNetwork(this.field, this.domains);

  /// Campo del documento de Firestore.
  final String field;
  final List<String> domains;

  String get label => switch (this) {
    facebook => 'Facebook',
    instagram => 'Instagram',
    tiktok => 'TikTok',
    youtube => 'YouTube',
    x => 'X',
  };
}

/// Información comercial y pública de La Granja Azul (`negocio/perfil`). La
/// identidad (nombre y colores) es fija en la app: aquí no hay nombre comercial.
/// Todo es opcional; un campo vacío significa «no configurado» y la web lo oculta.
/// Nunca se rellena nada por defecto.
class BusinessProfile {
  const BusinessProfile({
    this.ruc = '',
    this.legalName = '',
    this.description = '',
    this.address = '',
    this.phone = '',
    this.whatsapp = '',
    this.email = '',
    this.hours = '',
    this.social = const {},
    this.story = '',
    this.mission = '',
    this.vision = '',
  });

  static const empty = BusinessProfile();

  final String ruc;
  final String legalName;
  final String description;
  final String address;
  final String phone;

  /// Canónico: `+51987654321`.
  final String whatsapp;
  final String email;
  final String hours;
  final Map<SocialNetwork, String> social;
  final String story;
  final String mission;
  final String vision;

  bool get isEmpty => toMap()
      .isEmpty; // sin ningún dato configurado (útil para ocultar bloques)

  bool get hasAbout =>
      story.isNotEmpty ||
      mission.isNotEmpty ||
      vision.isNotEmpty ||
      description.isNotEmpty;

  /// Enlace `wa.me` del WhatsApp, o null si no hay número.
  Uri? get whatsappUri =>
      whatsapp.isEmpty ? null : Uri.https('wa.me', '/${whatsapp.substring(1)}');

  Uri? get phoneUri => phone.isEmpty
      ? null
      : Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^0-9+]'), ''));

  Uri? get emailUri =>
      email.isEmpty ? null : Uri(scheme: 'mailto', path: email);

  /// Solo los campos con valor (no se guardan textos vacíos).
  Map<String, String> toMap() => {
    if (ruc.isNotEmpty) 'ruc': ruc,
    if (legalName.isNotEmpty) 'razonSocial': legalName,
    if (description.isNotEmpty) 'descripcion': description,
    if (address.isNotEmpty) 'direccion': address,
    if (phone.isNotEmpty) 'telefono': phone,
    if (whatsapp.isNotEmpty) 'whatsapp': whatsapp,
    if (email.isNotEmpty) 'correo': email,
    if (hours.isNotEmpty) 'horarios': hours,
    for (final e in social.entries)
      if (e.value.isNotEmpty) e.key.field: e.value,
    if (story.isNotEmpty) 'historia': story,
    if (mission.isNotEmpty) 'mision': mission,
    if (vision.isNotEmpty) 'vision': vision,
  };

  factory BusinessProfile.fromMap(Map<String, dynamic>? d) {
    if (d == null) return empty;
    String text(String key) => (d[key] as String?)?.trim() ?? '';
    return BusinessProfile(
      ruc: text('ruc'),
      legalName: text('razonSocial'),
      description: text('descripcion'),
      address: text('direccion'),
      phone: text('telefono'),
      whatsapp: text('whatsapp'),
      email: text('correo'),
      hours: text('horarios'),
      social: {
        for (final n in SocialNetwork.values)
          if (text(n.field).isNotEmpty) n: text(n.field),
      },
      story: text('historia'),
      mission: text('mision'),
      vision: text('vision'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BusinessProfile && _same(toMap(), other.toMap());

  @override
  int get hashCode => Object.hashAll(
    (toMap().entries.toList()..sort((a, b) => a.key.compareTo(b.key))).map(
      (e) => Object.hash(e.key, e.value),
    ),
  );

  static bool _same(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
}

/// Validadores del perfil comercial. Devuelven `null` si el dato es válido (o
/// está vacío: todos los campos son opcionales). Las mismas reglas viven en
/// `firestore.rules`.
abstract final class BusinessValidation {
  static const maxLegalName = 120;
  static const maxDescription = 600;
  static const maxAddress = 200;
  static const maxHours = 400;
  static const maxLong = 1500;

  static String? _max(String? v, int max) =>
      (v ?? '').trim().length > max ? currentL10n.receiptTextoLargo(max) : null;

  static String? legalName(String? v) => _max(v, maxLegalName);
  static String? description(String? v) => _max(v, maxDescription);
  static String? address(String? v) => _max(v, maxAddress);
  static String? hours(String? v) => _max(v, maxHours);
  static String? longText(String? v) => _max(v, maxLong);

  static String? ruc(String? v) {
    final t = (v ?? '').trim();
    return t.isEmpty || PeruIds.isRuc(t)
        ? null
        : currentL10n.receiptRucInvalido;
  }

  static final _phone = RegExp(r'^\+?[0-9][0-9 ()-]{5,19}$');
  static String? phone(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    final digits = t.replaceAll(RegExp(r'[^0-9]'), '').length;
    return _phone.hasMatch(t) && digits >= 6 && digits <= 15
        ? null
        : currentL10n.businessTelefonoInvalido;
  }

  /// WhatsApp canónico (`+51987654321`) o null si no es un número válido: un
  /// celular peruano (9 dígitos que empiezan con 9, con o sin 51 o +51) o un
  /// número internacional con «+».
  static String? normalizeWhatsapp(String? v) {
    final t = (v ?? '').trim().replaceAll(RegExp(r'[\s()-]'), '');
    if (RegExp(r'^9[0-9]{8}$').hasMatch(t)) return '+51$t';
    if (RegExp(r'^519[0-9]{8}$').hasMatch(t)) return '+$t';
    if (RegExp(r'^\+[0-9]{8,15}$').hasMatch(t)) return t;
    return null;
  }

  static String? whatsapp(String? v) =>
      (v ?? '').trim().isEmpty || normalizeWhatsapp(v) != null
      ? null
      : currentL10n.businessWhatsappInvalido;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static String? email(String? v) {
    final t = (v ?? '').trim();
    return t.isEmpty || _email.hasMatch(t)
        ? null
        : currentL10n.msgCommonIngresaUnCorreoValido;
  }

  /// Enlace canónico de la red (https y dominio de la red) o null si no sirve.
  /// Acepta «facebook.com/granjaazul» y le antepone https://.
  static String? normalizeSocial(SocialNetwork network, String? v) {
    var t = (v ?? '').trim();
    if (t.isEmpty) return null;
    if (!t.contains('://')) t = 'https://$t';
    final uri = Uri.tryParse(t);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    if (uri.userInfo.isNotEmpty || uri.hasPort) return null;
    final host = uri.host.toLowerCase();
    final ok = network.domains.any((d) => host == d || host.endsWith('.$d'));
    if (!ok || RegExp(r'\s').hasMatch(t) || t.length > 300) return null;
    return uri.replace(host: host).toString();
  }

  static String? social(SocialNetwork network, String? v) =>
      (v ?? '').trim().isEmpty || normalizeSocial(network, v) != null
      ? null
      : currentL10n.businessEnlaceInvalido(network.label);

  /// Primer error del perfil completo, o null.
  static String? check(BusinessProfile p) =>
      ruc(p.ruc) ??
      legalName(p.legalName) ??
      description(p.description) ??
      address(p.address) ??
      phone(p.phone) ??
      whatsapp(p.whatsapp) ??
      email(p.email) ??
      hours(p.hours) ??
      longText(p.story) ??
      longText(p.mission) ??
      longText(p.vision) ??
      [for (final e in p.social.entries) social(e.key, e.value)]
          .firstWhere((e) => e != null, orElse: () => null);
}
