import '../l10n/current_l10n.dart';

/// Hora de Perú (America/Lima). Perú no usa horario de verano: el desfase es
/// siempre UTC-5, por lo que no se necesita una base de zonas horarias.
///
/// Los instantes se guardan en Firestore como `Timestamp` (UTC). Estas
/// funciones solo convierten para mostrar y para calcular "el día" de Lima.
abstract final class LimaTime {
  static const offset = Duration(hours: -5);

  /// Reloj de pared de Lima como un `DateTime` UTC (usar solo sus campos).
  static DateTime wall(DateTime instant) => instant.toUtc().add(offset);

  /// Instante real (UTC) de una hora de pared de Lima.
  static DateTime instant(
    int year,
    int month,
    int day, [
    int hour = 0,
    int minute = 0,
  ]) => DateTime.utc(year, month, day, hour, minute).subtract(offset);

  /// Inicio (00:00 Lima) del día de Lima que contiene a [at].
  static DateTime startOfDay(DateTime at) {
    final w = wall(at);
    return instant(w.year, w.month, w.day);
  }

  /// Día de Lima como `yyyy-MM-dd`.
  static String dateKey(DateTime at) {
    final w = wall(at);
    return '${w.year.toString().padLeft(4, '0')}-'
        '${w.month.toString().padLeft(2, '0')}-'
        '${w.day.toString().padLeft(2, '0')}';
  }

  /// Día de la semana ISO de Lima (1 = lunes ... 7 = domingo).
  static int weekday(DateTime at) => wall(at).weekday;

  /// Hora de Lima: 24 h en español y 12 h (a. m./p. m.) en inglés.
  static String formatTime(DateTime at) {
    final w = wall(at);
    if (_english) return _time12h(w);
    return '${w.hour.toString().padLeft(2, '0')}:'
        '${w.minute.toString().padLeft(2, '0')}';
  }

  /// Fecha y hora de Lima en el formato del idioma activo; la clave interna
  /// [dateKey] no cambia.
  static String formatDateTime(DateTime at) => _english
      ? '${_months[wall(at).month - 1]} ${wall(at).day}, ${wall(at).year} '
            '${_time12h(wall(at))}'
      : '${dateKey(at)} ${formatTime(at)}';

  static bool get _english => currentL10n.localeName.startsWith('en');

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String _time12h(DateTime w) {
    final hour = w.hour % 12 == 0 ? 12 : w.hour % 12;
    final suffix = w.hour < 12 ? 'AM' : 'PM';
    return '$hour:${w.minute.toString().padLeft(2, '0')} $suffix';
  }

  /// Instante de inicio del día de Lima a partir de `yyyy-MM-dd`.
  static DateTime? parseDateKey(String key) {
    final parsed = DateTime.tryParse(key);
    return parsed == null
        ? null
        : instant(parsed.year, parsed.month, parsed.day);
  }
}
