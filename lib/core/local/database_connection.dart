import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Abre la base SQLite de la app en la plataforma actual.
///
/// - **Android y Windows:** archivo SQLite nativo (`granja_azul.sqlite`) en la
///   carpeta de documentos de la aplicación.
/// - **Web:** SQLite compilado a WebAssembly (`sqlite3.wasm`) con el
///   `drift_worker.js` de `web/`; guarda en IndexedDB u OPFS según lo que
///   permita el navegador (o solo en memoria si el navegador no lo permite).
DatabaseConnection openAppDatabaseConnection() => driftDatabase(
  name: 'granja_azul',
  web: DriftWebOptions(
    sqlite3Wasm: Uri.parse('sqlite3.wasm'),
    driftWorker: Uri.parse('drift_worker.js'),
  ),
);
