import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Integridad de los recursos de internacionalización: los dos ARB tienen las
/// mismas claves y marcadores, no hay claves duplicadas ni vacías, y todo lo
/// que el código lee de `AppLocalizations` existe.
Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

Set<String> _placeholders(String text) =>
    RegExp(r'\{(\w+)\}').allMatches(text).map((m) => m.group(1)!).toSet();

void main() {
  final es = _arb('es');
  final en = _arb('en');

  test('es y en tienen exactamente las mismas claves', () {
    expect(_keys(en).difference(_keys(es)), isEmpty, reason: 'solo en inglés');
    expect(_keys(es).difference(_keys(en)), isEmpty, reason: 'solo en español');
  });

  test('ninguna clave está duplicada en los archivos ARB', () {
    for (final lang in ['es', 'en']) {
      final raw = File('lib/l10n/app_$lang.arb').readAsStringSync();
      final seen = <String>{};
      final dups = <String>[];
      // Claves de primer nivel: dos espacios de sangría.
      for (final m in RegExp(
        r'^  "([A-Za-z0-9_@]+)":',
        multiLine: true,
      ).allMatches(raw)) {
        if (!seen.add(m.group(1)!)) dups.add(m.group(1)!);
      }
      expect(dups, isEmpty, reason: 'duplicadas en app_$lang.arb');
    }
  });

  test(
    'ningún texto está vacío y los marcadores coinciden en ambos idiomas',
    () {
      for (final key in _keys(es)) {
        final a = es[key] as String;
        final b = en[key] as String;
        expect(a.trim(), isNotEmpty, reason: 'es.$key vacío');
        expect(b.trim(), isNotEmpty, reason: 'en.$key vacío');
        expect(
          _placeholders(b),
          _placeholders(a),
          reason: 'marcadores distintos en $key',
        );
      }
    },
  );

  test('cada marcador usado está declarado en @clave', () {
    for (final key in _keys(es)) {
      final used = _placeholders(es[key] as String);
      if (used.isEmpty) continue;
      final meta = es['@$key'] as Map<String, dynamic>?;
      final declared = (meta?['placeholders'] as Map?)?.keys.toSet() ?? {};
      expect(declared, used, reason: 'declaración de marcadores en $key');
    }
  });

  test('el código solo lee claves que existen en el ARB', () {
    final known = _keys(es);
    final reads = RegExp(r'(?:l10n|currentL10n|\bl)\.([a-z][A-Za-z0-9_]*)');
    final missing = <String>{};
    final members = {
      // Miembros de AppLocalizations que no son mensajes.
      'localeName',
      'delegate',
      'localizationsDelegates',
      'supportedLocales',
      'of',
      'dart', // import '.../l10n.dart'
    };
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final path = f.path.replaceAll(r'\', '/');
      if (path.contains('l10n/generated')) continue;
      final src = f.readAsStringSync();
      // `l.` solo cuenta donde el archivo declara un `AppLocalizations l`.
      final usesShort = RegExp(r'AppLocalizations\s+l\b').hasMatch(src);
      for (final m in reads.allMatches(src)) {
        final whole = m.group(0)!;
        if (whole.startsWith('l.') && !usesShort) continue;
        final name = m.group(1)!;
        if (members.contains(name) || known.contains(name)) continue;
        // Llamada a una extensión propia (`context.l10n.localizedLabel`...).
        if (name == 'localizedLabel') continue;
        missing.add('$path → $name');
      }
    }
    expect(missing, isEmpty);
  });
}
