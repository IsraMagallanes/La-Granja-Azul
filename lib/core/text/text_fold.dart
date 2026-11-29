/// Texto en minúsculas y sin tildes, para buscar sin distinguir mayúsculas ni
/// acentos («bufalo» encuentra «BÚFALO»). La «ñ» se pliega a «n» igual en el
/// texto y en lo que se escribe, así que ambos lados coinciden.
String foldText(String input) {
  final out = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final c = String.fromCharCode(rune);
    out.write(_map[c] ?? c);
  }
  return out.toString().trim();
}

const _groups = {
  'a': 'áàäâãåā',
  'e': 'éèëêē',
  'i': 'íìïîī',
  'o': 'óòöôõō',
  'u': 'úùüûū',
  'n': 'ñ',
  'c': 'ç',
};

final Map<String, String> _map = {
  for (final e in _groups.entries)
    for (final ch in e.value.split('')) ch: e.key,
};

/// ¿[haystack] contiene [needle] sin distinguir mayúsculas ni tildes?
bool foldedContains(String haystack, String needle) =>
    foldText(haystack).contains(foldText(needle));
