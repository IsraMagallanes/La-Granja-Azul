import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../models/exchange_rates.dart';
import '../models/user_preferences.dart';
import '../repositories/preferences_repository.dart';
import '../services/device_defaults.dart';
import '../services/frankfurter_client.dart';

/// `main.dart` lo sobrescribe con Firestore; sin override guarda en memoria.
final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => InMemoryPreferencesRepository(),
);

final localPreferencesCacheProvider = Provider<LocalPreferencesCache>(
  (ref) => LocalPreferencesCache(),
);

/// Configuración regional del dispositivo (las pruebas la sobrescriben).
final deviceLocaleProvider = Provider<Locale>(
  (ref) => PlatformDispatcher.instance.locale,
);

/// Valores sugeridos por el dispositivo: base de toda cuenta sin preferencias.
final deviceDefaultsProvider = Provider<UserPreferences>(
  (ref) => DeviceDefaults.suggest(ref.watch(deviceLocaleProvider)),
);

/// Preferencias de la cuenta con sesión. Sin sesión (o al cambiar de cuenta)
/// vuelve a los valores del dispositivo, de modo que nada personal pasa de una
/// cuenta a otra.
class PreferencesController extends Notifier<UserPreferences> {
  String? _uid;

  @override
  UserPreferences build() {
    final defaults = ref.watch(deviceDefaultsProvider);
    final uid = ref.watch(
      sessionProvider.select(
        (s) => switch (s.value) {
          Authenticated(:final user) => user.uid,
          _ => null,
        },
      ),
    );
    _uid = uid;
    if (uid != null) _load(uid, defaults);
    return defaults;
  }

  Future<void> _load(String uid, UserPreferences defaults) async {
    var disposed = false;
    var gotRemote = false;
    StreamSubscription<UserPreferences?>? sub;
    ref.onDispose(() {
      disposed = true;
      sub?.cancel();
    });
    final cache = ref.read(localPreferencesCacheProvider);

    sub = ref.read(preferencesRepositoryProvider).watch(uid, defaults).listen((
      remote,
    ) {
      if (disposed || remote == null) return;
      gotRemote = true;
      state = remote;
      unawaited(cache.write(uid, remote));
    }, onError: (_) {});

    // Arranque rápido y sin conexión: la copia local de ESTA cuenta.
    final local = await cache.read(uid, defaults);
    if (!disposed && !gotRemote && local != null) state = local;
  }

  /// Aplica y guarda las preferencias. Devuelve `null` si quedaron
  /// sincronizadas; si no, el motivo (ya están aplicadas en el dispositivo y
  /// Firestore las enviará al recuperar la conexión).
  Future<String?> save(UserPreferences next) async {
    final uid = _uid;
    state = next;
    if (uid == null) return null;
    await ref.read(localPreferencesCacheProvider).write(uid, next);
    try {
      await ref
          .read(preferencesRepositoryProvider)
          .save(uid, next)
          .timeout(const Duration(seconds: 8));
      return null;
    } on TimeoutException {
      return 'sin conexión; se sincronizará al reconectar';
    } catch (e) {
      return '$e';
    }
  }
}

final preferencesProvider =
    NotifierProvider<PreferencesController, UserPreferences>(
      PreferencesController.new,
    );

// ---------------------------------------------------------------------------
// Tipos de cambio (informativos; independientes de la moneda elegida).

final frankfurterClientProvider = Provider<FrankfurterClient>((ref) {
  final client = FrankfurterClient();
  ref.onDispose(client.close);
  return client;
});

final ratesCacheProvider = Provider<RatesCache>((ref) => RatesCache());

class RatesState {
  const RatesState({this.rates, this.loading = false, this.error});

  final ExchangeRates? rates;
  final bool loading;

  /// Motivo del último intento fallido; con [rates] presentes son datos viejos.
  final String? error;

  bool get isStale => error != null && rates != null;
}

class ExchangeRatesController extends Notifier<RatesState> {
  static const maxAge = Duration(hours: 6);

  Future<void>? _inFlight;

  @override
  RatesState build() {
    Future.microtask(_init);
    return const RatesState(loading: true);
  }

  Future<void> _init() async {
    final cached = await ref.read(ratesCacheProvider).read();
    if (cached != null) state = RatesState(rates: cached, loading: true);
    final fresh =
        cached != null && DateTime.now().difference(cached.fetchedAt) < maxAge;
    if (fresh) {
      state = RatesState(rates: cached);
    } else {
      await refresh();
    }
  }

  /// Consulta Frankfurter. Si falla conserva el último dato y lo marca viejo.
  Future<void> refresh() =>
      _inFlight ??= _fetch().whenComplete(() => _inFlight = null);

  Future<void> _fetch() async {
    final previous = state.rates;
    state = RatesState(rates: previous, loading: true);
    try {
      final rates = await ref.read(frankfurterClientProvider).fetch();
      state = RatesState(rates: rates);
      unawaited(ref.read(ratesCacheProvider).write(rates));
    } catch (e) {
      state = RatesState(rates: previous, error: '$e');
    }
  }
}

final exchangeRatesProvider =
    NotifierProvider<ExchangeRatesController, RatesState>(
      ExchangeRatesController.new,
    );
