import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/firestore_paths.dart';
import '../models/exchange_rates.dart';
import '../models/user_preferences.dart';

/// Preferencias de una cuenta en su propio documento `usuarios/{uid}`.
abstract interface class PreferencesRepository {
  /// `null` mientras la cuenta no haya guardado preferencias.
  Stream<UserPreferences?> watch(String uid, UserPreferences base);

  Future<void> save(String uid, UserPreferences preferences);
}

class FirestorePreferencesRepository implements PreferencesRepository {
  FirestorePreferencesRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection(FirestorePaths.usuarios).doc(uid);

  @override
  Stream<UserPreferences?> watch(String uid, UserPreferences base) => _doc(uid)
      .snapshots()
      .map((doc) => UserPreferences.fromMap(doc.data()?['preferencias'], base));

  /// Solo toca el campo `preferencias`; las reglas rechazan cualquier otro.
  @override
  Future<void> save(String uid, UserPreferences preferences) =>
      _doc(uid).update({'preferencias': preferences.toMap()});
}

/// Sin Firestore (pruebas y entornos sin override): guarda en memoria.
class InMemoryPreferencesRepository implements PreferencesRepository {
  final _controllers = <String, StreamController<UserPreferences?>>{};
  final saved = <String, UserPreferences>{};

  /// Si se asigna, `save` falla con este error (pruebas sin conexión).
  Object? saveError;

  StreamController<UserPreferences?> _of(String uid) => _controllers
      .putIfAbsent(uid, () => StreamController<UserPreferences?>.broadcast());

  @override
  Stream<UserPreferences?> watch(String uid, UserPreferences base) async* {
    yield saved[uid];
    yield* _of(uid).stream;
  }

  @override
  Future<void> save(String uid, UserPreferences preferences) async {
    final error = saveError;
    if (error != null) throw error;
    saved[uid] = preferences;
    _of(uid).add(preferences);
  }
}

/// Copia local por cuenta: permite arrancar con las preferencias correctas sin
/// esperar a la red y conservarlas sin conexión. Nunca se comparte entre
/// cuentas: la clave lleva el uid. Un fallo del almacenamiento nunca debe
/// romper la app: se trata como «sin copia».
class LocalPreferencesCache {
  static String _key(String uid) => 'preferencias.$uid';

  Future<UserPreferences?> read(String uid, UserPreferences base) async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key(uid));
      return raw == null
          ? null
          : UserPreferences.fromMap(jsonDecode(raw), base);
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String uid, UserPreferences preferences) async {
    try {
      await (await SharedPreferences.getInstance()).setString(
        _key(uid),
        jsonEncode(preferences.toMap()),
      );
    } catch (_) {}
  }
}

/// Última respuesta de tipos de cambio, para mostrarla sin conexión.
class RatesCache {
  static const _key = 'tiposDeCambio';

  Future<ExchangeRates?> read() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      return raw == null ? null : ExchangeRates.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> write(ExchangeRates rates) async {
    try {
      await (await SharedPreferences.getInstance()).setString(
        _key,
        jsonEncode(rates.toJson()),
      );
    } catch (_) {}
  }
}
