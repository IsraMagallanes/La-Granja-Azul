// Calcula la cobertura de líneas de `coverage/lcov.info` (sin código generado)
// y falla si queda por debajo del umbral.
//
//   dart run tool/coverage_check.dart coverage/lcov.info 70
//
// Solo cuenta los archivos que las pruebas llegan a cargar: un archivo que
// ninguna prueba importa no aparece en el informe de `flutter test --coverage`.
import 'dart:io';

final _generated = RegExp(
  r'lib(?:/|\\)l10n(?:/|\\)generated|\.g\.dart$|firebase_options\.dart$',
);

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln(
      'Uso: dart run tool/coverage_check.dart <lcov.info> <minimo%>',
    );
    exit(64);
  }
  final minimum = double.parse(args[1]);
  var found = 0;
  var hit = 0;
  String? file;
  var skip = false;
  for (final line in File(args[0]).readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      file = line.substring(3);
      skip = _generated.hasMatch(file);
    } else if (!skip && line.startsWith('LF:')) {
      found += int.parse(line.substring(3));
    } else if (!skip && line.startsWith('LH:')) {
      hit += int.parse(line.substring(3));
    }
  }
  if (found == 0) {
    stderr.writeln('El informe no contiene líneas.');
    exit(1);
  }
  final percent = 100 * hit / found;
  stdout.writeln(
    'Cobertura de líneas: $hit/$found = ${percent.toStringAsFixed(1)} % '
    '(mínimo $minimum %)',
  );
  if (percent < minimum) exit(1);
}
