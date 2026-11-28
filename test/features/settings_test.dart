import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/app.dart';
import 'package:granja_azul/core/format/money.dart';
import 'package:granja_azul/core/routing/app_routes.dart';
import 'package:granja_azul/core/theme/app_colors.dart';
import 'package:granja_azul/features/attendance/controllers/attendance_providers.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/roles/services/permission_service.dart';
import 'package:granja_azul/features/roles/services/role_navigation.dart';
import 'package:granja_azul/features/settings/controllers/settings_providers.dart';
import 'package:granja_azul/features/settings/models/exchange_rates.dart';
import 'package:granja_azul/features/settings/models/user_preferences.dart';
import 'package:granja_azul/features/settings/repositories/preferences_repository.dart';
import 'package:granja_azul/features/settings/services/device_defaults.dart';
import 'package:granja_azul/features/settings/services/frankfurter_client.dart';
import 'package:granja_azul/features/users/controllers/user_providers.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fakes.dart';
import '../support/phase3_fakes.dart';

/// Respuesta real de `GET /v2/rates?base=PEN&quotes=USD,EUR` (28-nov-2026).
const _sample =
    '[{"date":"2026-11-28","base":"PEN","quote":"EUR","rate":0.26289},'
    '{"date":"2026-11-27","base":"PEN","quote":"USD","rate":0.28836}]';

final _fetched = DateTime(2026, 11, 28, 9);

ExchangeRates _rates() => FrankfurterClient.parse(_sample, _fetched);

/// Toca un texto (desplazando hasta verlo) y deja que la interfaz se asiente.
Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Pulsa «Guardar cambios» y espera a que el aviso (SnackBar) se retire.
Future<void> save(WidgetTester tester) async {
  await tapText(tester, 'Guardar cambios');
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}

Future<void> _settle() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppColors.palette = AppPalette.light;
  });

  group('sugerencia del dispositivo', () {
    UserPreferences suggest(String lang, [String? country]) =>
        DeviceDefaults.suggest(Locale(lang, country));

    test('Perú → español, PE, PEN', () {
      final p = suggest('es', 'PE');
      expect(p.language, AppLanguage.es);
      expect(p.country, AppCountry.pe);
      expect(p.currency, AppCurrency.pen);
      expect(p.theme, ThemePreference.system);
    });

    test('Estados Unidos → inglés, US, USD', () {
      final p = suggest('en', 'US');
      expect(p.language, AppLanguage.en);
      expect(p.country, AppCountry.us);
      expect(p.currency, AppCurrency.usd);
    });

    test('países de la zona euro → EUR', () {
      for (final c in ['ES', 'DE', 'FR', 'IT', 'PT']) {
        final p = suggest('es', c);
        expect(p.country, AppCountry.eu, reason: c);
        expect(p.currency, AppCurrency.eur, reason: c);
      }
    });

    test(
      'sin región el país sigue al idioma; idioma desconocido → español',
      () {
        expect(suggest('en').country, AppCountry.us);
        expect(suggest('es').country, AppCountry.pe);
        expect(suggest('ja', 'JP').language, AppLanguage.es);
      },
    );
  });

  group('modelo de preferencias', () {
    test('ida y vuelta a Firestore', () {
      const p = UserPreferences(
        theme: ThemePreference.dark,
        language: AppLanguage.en,
        country: AppCountry.eu,
        currency: AppCurrency.eur,
      );
      expect(UserPreferences.fromMap(p.toMap(), UserPreferences.fallback), p);
    });

    test(
      'valores inválidos o ausentes toman la base; sin mapa devuelve null',
      () {
        const base = UserPreferences.fallback;
        final p = UserPreferences.fromMap({
          'tema': 'neon',
          'moneda': 'EUR',
        }, base)!;
        expect(p.theme, base.theme);
        expect(p.currency, AppCurrency.eur);
        expect(UserPreferences.fromMap(null, base), isNull);
        expect(UserPreferences.fromMap('x', base), isNull);
      },
    );
  });

  group('Frankfurter', () {
    test('interpreta la respuesta v2 con la fecha de cada moneda', () {
      final r = _rates();
      expect(r.perPen[AppCurrency.usd], 0.28836);
      expect(r.perPen[AppCurrency.eur], 0.26289);
      expect(r.dates[AppCurrency.usd], DateTime(2026, 11, 27));
      expect(r.dates[AppCurrency.eur], DateTime(2026, 11, 28));
      expect(r.fetchedAt, _fetched);
    });

    test('convierte entre PEN, USD y EUR (cruces incluidos)', () {
      final r = _rates();
      expect(r.rate(AppCurrency.pen, AppCurrency.pen), 1);
      expect(r.rate(AppCurrency.pen, AppCurrency.usd), closeTo(0.28836, 1e-9));
      expect(r.rate(AppCurrency.usd, AppCurrency.pen), closeTo(3.4679, 1e-3));
      expect(r.rate(AppCurrency.eur, AppCurrency.pen), closeTo(3.8038, 1e-3));
      expect(r.rate(AppCurrency.usd, AppCurrency.eur), closeTo(0.9117, 1e-3));
      // La tasa de un cruce muestra la fecha más antigua de las dos.
      expect(
        r.dateFor(AppCurrency.usd, AppCurrency.eur),
        DateTime(2026, 11, 27),
      );
      expect(
        r.dateFor(AppCurrency.pen, AppCurrency.eur),
        DateTime(2026, 11, 28),
      );
    });

    test(
      'consulta con la URL v2 gratuita, sin clave ni cabeceras privadas',
      () async {
        late http.Request seen;
        final client = FrankfurterClient(
          client: MockClient((req) async {
            seen = req;
            return http.Response(_sample, 200);
          }),
          now: () => _fetched,
        );
        final r = await client.fetch();
        expect(seen.url.host, 'api.frankfurter.dev');
        expect(seen.url.path, '/v2/rates');
        expect(seen.url.queryParameters, {'base': 'PEN', 'quotes': 'USD,EUR'});
        expect(
          seen.headers.keys.map((k) => k.toLowerCase()),
          isNot(contains('authorization')),
        );
        expect(seen.url.queryParameters.keys, isNot(contains('apikey')));
        expect(r.supports(AppCurrency.pen, AppCurrency.usd), isTrue);
      },
    );

    test(
      'errores de red, HTTP y datos no disponibles → RatesUnavailable',
      () async {
        FrankfurterClient with_(http.Response Function() r) =>
            FrankfurterClient(client: MockClient((_) async => r()));
        await expectLater(
          FrankfurterClient(
            client: MockClient(
              (_) async => throw http.ClientException('sin red'),
            ),
          ).fetch(),
          throwsA(isA<RatesUnavailable>()),
        );
        await expectLater(
          with_(() => http.Response('boom', 503)).fetch(),
          throwsA(isA<RatesUnavailable>()),
        );
        await expectLater(
          with_(() => http.Response('<html>', 200)).fetch(),
          throwsA(isA<RatesUnavailable>()),
        );
        await expectLater(
          with_(() => http.Response('[]', 200)).fetch(),
          throwsA(isA<RatesUnavailable>()),
        );
        await expectLater(
          with_(
            () => http.Response(
              jsonEncode([
                {
                  'date': '2026-11-28',
                  'base': 'PEN',
                  'quote': 'USD',
                  'rate': -1,
                },
                {'date': 'x', 'base': 'PEN', 'quote': 'EUR', 'rate': 0.2},
              ]),
              200,
            ),
          ).fetch(),
          throwsA(isA<RatesUnavailable>()),
        );
      },
    );
  });

  group('tipos de cambio: caché, errores y sin conexión', () {
    ProviderContainer containerWith(http.Client client) {
      final c = ProviderContainer(
        overrides: [
          frankfurterClientProvider.overrideWithValue(
            FrankfurterClient(client: client, now: () => DateTime.now()),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('consulta, guarda el resultado y no repite la consulta mientras es reciente', () async {
      var calls = 0;
      final c = containerWith(
        MockClient((_) async {
          calls++;
          return http.Response(_sample, 200);
        }),
      );
      c.listen(exchangeRatesProvider, (_, _) {});
      await _settle();
      expect(calls, 1);
      expect(c.read(exchangeRatesProvider).rates, isNotNull);
      expect(c.read(exchangeRatesProvider).error, isNull);

      // Otro arranque dentro de las 6 h usa lo guardado: sin nueva consulta.
      final c2 = containerWith(
        MockClient((_) async {
          calls++;
          return http.Response(_sample, 200);
        }),
      );
      c2.listen(exchangeRatesProvider, (_, _) {});
      await _settle();
      expect(calls, 1);
      expect(c2.read(exchangeRatesProvider).rates, isNotNull);
    });

    test(
      'sin conexión y con dato guardado: mantiene el último dato y su fecha',
      () async {
        // Dato guardado hace más de 6 h.
        final old = ExchangeRates(
          perPen: {AppCurrency.usd: 0.3, AppCurrency.eur: 0.27},
          dates: {
            AppCurrency.usd: DateTime(2026, 11, 20),
            AppCurrency.eur: DateTime(2026, 11, 20),
          },
          fetchedAt: DateTime.now().subtract(const Duration(days: 8)),
        );
        SharedPreferences.setMockInitialValues({
          'tiposDeCambio': jsonEncode(old.toJson()),
        });
        final c = containerWith(
          MockClient((_) async => throw http.ClientException('offline')),
        );
        c.listen(exchangeRatesProvider, (_, _) {});
        await _settle();
        final s = c.read(exchangeRatesProvider);
        expect(s.rates?.perPen[AppCurrency.usd], 0.3);
        expect(s.rates?.dates[AppCurrency.usd], DateTime(2026, 11, 20));
        expect(s.isStale, isTrue);
        expect(s.loading, isFalse);
      },
    );

    test('sin conexión y sin dato: sin tasas, sin excepción', () async {
      final c = containerWith(MockClient((_) async => http.Response('x', 500)));
      c.listen(exchangeRatesProvider, (_, _) {});
      await _settle();
      final s = c.read(exchangeRatesProvider);
      expect(s.rates, isNull);
      expect(s.error, isNotNull);
      expect(s.isStale, isFalse);
    });

    test('reintentar tras un fallo recupera las tasas', () async {
      var ok = false;
      final c = containerWith(
        MockClient(
          (_) async =>
              ok ? http.Response(_sample, 200) : http.Response('x', 500),
        ),
      );
      c.listen(exchangeRatesProvider, (_, _) {});
      await _settle();
      expect(c.read(exchangeRatesProvider).rates, isNull);
      ok = true;
      await c.read(exchangeRatesProvider.notifier).refresh();
      expect(c.read(exchangeRatesProvider).rates, isNotNull);
      expect(c.read(exchangeRatesProvider).error, isNull);
    });
  });

  group('presentación de importes', () {
    test('PEN: igual que siempre', () {
      const f = MoneyFormatter();
      expect(f.format(7650), 'S/ 76.50');
      expect(f.formatValue(12.5), 'S/ 12.50');
    });

    test('USD y EUR: importe original y equivalente aproximado', () {
      final usd = MoneyFormatter(currency: AppCurrency.usd, rates: _rates());
      final eur = MoneyFormatter(currency: AppCurrency.eur, rates: _rates());
      expect(usd.format(10000), 'S/ 100.00 (≈ \$ 28.84)');
      expect(eur.format(10000), 'S/ 100.00 (≈ € 26.29)');
    });

    test('sin tasas muestra solo el valor original (nunca inventa)', () {
      const usd = MoneyFormatter(currency: AppCurrency.usd);
      expect(usd.format(10000), 'S/ 100.00');
    });

    testWidgets('MoneyScope cambia lo que muestran los widgets', (
      tester,
    ) async {
      Widget app(MoneyFormatter f) => MaterialApp(
        home: MoneyScope(
          formatter: f,
          child: Builder(builder: (c) => Text(c.money(2500))),
        ),
      );
      await tester.pumpWidget(app(const MoneyFormatter()));
      expect(find.text('S/ 25.00'), findsOneWidget);
      await tester.pumpWidget(
        app(MoneyFormatter(currency: AppCurrency.usd, rates: _rates())),
      );
      expect(find.text('S/ 25.00 (≈ \$ 7.21)'), findsOneWidget);
    });
  });

  group('preferencias por cuenta', () {
    late StreamController<SessionState> session;
    late InMemoryPreferencesRepository repo;

    ProviderContainer make({Locale device = const Locale('es', 'PE')}) {
      session = StreamController<SessionState>();
      repo = InMemoryPreferencesRepository();
      final c = ProviderContainer(
        overrides: [
          deviceLocaleProvider.overrideWithValue(device),
          preferencesRepositoryProvider.overrideWithValue(repo),
          sessionProvider.overrideWith((ref) => session.stream),
        ],
      );
      addTearDown(() {
        c.dispose();
        session.close();
      });
      c.listen(sessionProvider, (_, _) {});
      c.listen(preferencesProvider, (_, _) {});
      return c;
    }

    Authenticated as_(String uid) =>
        Authenticated(buildUser(uid: uid, role: UserRole.mesero));

    const dark = UserPreferences(
      theme: ThemePreference.dark,
      language: AppLanguage.en,
      country: AppCountry.us,
      currency: AppCurrency.usd,
    );

    test(
      'sin sesión y sin guardado usa lo sugerido por el dispositivo',
      () async {
        final c = make(device: const Locale('en', 'US'));
        session.add(const Unauthenticated());
        await _settle();
        expect(c.read(preferencesProvider).language, AppLanguage.en);
        expect(c.read(preferencesProvider).currency, AppCurrency.usd);
      },
    );

    test(
      'cada cuenta ve las suyas y no se mezclan al cambiar de usuario',
      () async {
        final c = make();
        session.add(as_('a'));
        await _settle();
        expect(await c.read(preferencesProvider.notifier).save(dark), isNull);
        expect(c.read(preferencesProvider), dark);
        expect(repo.saved['a'], dark);

        // Cierra sesión: se limpia el estado personal.
        session.add(const Unauthenticated());
        await _settle();
        expect(c.read(preferencesProvider), c.read(deviceDefaultsProvider));

        // Entra otra cuenta sin preferencias: solo valores del dispositivo.
        session.add(as_('b'));
        await _settle();
        expect(c.read(preferencesProvider), c.read(deviceDefaultsProvider));
        expect(repo.saved.containsKey('b'), isFalse);

        // B guarda lo suyo sin afectar a A.
        const light = UserPreferences(
          theme: ThemePreference.light,
          language: AppLanguage.es,
          country: AppCountry.eu,
          currency: AppCurrency.eur,
        );
        await c.read(preferencesProvider.notifier).save(light);
        expect(repo.saved['b'], light);
        expect(repo.saved['a'], dark);

        // Al volver A, se cargan sus preferencias (no las de B).
        session.add(const Unauthenticated());
        await _settle();
        session.add(as_('a'));
        await _settle();
        expect(c.read(preferencesProvider), dark);
      },
    );

    test(
      'cambio directo de cuenta (sin pasar por sin-sesión) tampoco mezcla',
      () async {
        final c = make();
        session.add(as_('a'));
        await _settle();
        await c.read(preferencesProvider.notifier).save(dark);
        session.add(as_('b'));
        await _settle();
        expect(c.read(preferencesProvider), c.read(deviceDefaultsProvider));
      },
    );

    test(
      'al reiniciar sin conexión se usa la copia local de ESA cuenta',
      () async {
        SharedPreferences.setMockInitialValues({
          'preferencias.a': jsonEncode(dark.toMap()),
        });
        final c = make();
        session.add(as_('a'));
        await _settle();
        expect(c.read(preferencesProvider), dark);
        session.add(as_('b'));
        await _settle();
        expect(c.read(preferencesProvider), c.read(deviceDefaultsProvider));
      },
    );

    test(
      'si no se puede sincronizar, queda aplicado y se informa el motivo',
      () async {
        final c = make();
        session.add(as_('a'));
        await _settle();
        repo.saveError = 'permission-denied';
        final error = await c.read(preferencesProvider.notifier).save(dark);
        expect(error, contains('permission-denied'));
        expect(c.read(preferencesProvider), dark);
      },
    );

    test(
      'lo guardado en la nube (otro dispositivo) se refleja en vivo',
      () async {
        final c = make();
        session.add(as_('a'));
        await _settle();
        await repo.save('a', dark);
        await _settle();
        expect(c.read(preferencesProvider), dark);
      },
    );
  });

  group('configuración disponible para todos los roles', () {
    const nav = RoleNavigation(PermissionService());

    test('todos los roles la ven, con o sin jornada abierta', () {
      for (final role in UserRole.values) {
        for (final onShift in [true, false]) {
          expect(
            nav.routesFor(role, onShift: onShift),
            contains(AppRoute.settings),
            reason: '${role.value} onShift=$onShift',
          );
          expect(
            nav.canAccess(role, AppRoute.settings, onShift: onShift),
            isTrue,
          );
        }
      }
    });

    test('nunca es la pantalla de inicio de un rol', () {
      for (final role in UserRole.values) {
        expect(nav.homeFor(role), isNot(AppRoute.settings));
        expect(nav.homeFor(role, onShift: false), isNot(AppRoute.settings));
      }
    });
  });

  group('en la aplicación', () {
    final users = FakeUserRepository();
    late FakeAuthRepository auth;
    late InMemoryPreferencesRepository repo;

    Future<void> pump(
      WidgetTester tester, {
      String uid = 'u1',
      UserRole role = UserRole.admin,
      Locale device = const Locale('es', 'PE'),
      Size size = const Size(1200, 1400),
      InMemoryPreferencesRepository? prefsRepo,
      http.Client? rates,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      users.users[uid] = buildUser(uid: uid, role: role);
      auth = FakeAuthRepository(initialUid: uid);
      repo = prefsRepo ?? InMemoryPreferencesRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            deviceLocaleProvider.overrideWithValue(device),
            authRepositoryProvider.overrideWithValue(auth),
            userRepositoryProvider.overrideWithValue(users),
            workerAttendanceRepositoryProvider.overrideWithValue(
              FakeWorkerAttendanceRepository(),
            ),
            preferencesRepositoryProvider.overrideWithValue(repo),
            frankfurterClientProvider.overrideWithValue(
              FrankfurterClient(
                client:
                    rates ??
                    MockClient((_) async => http.Response(_sample, 200)),
              ),
            ),
          ],
          child: const GranjaAzulApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> openSettings(WidgetTester tester, String label) async {
      // En celular el menú vive en el cajón de navegación.
      if (find.byIcon(Icons.menu).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
      }
      // La lista del menú es perezosa: «Configuración» es la última entrada.
      // En tablet el menú es de iconos: la etiqueta está en el tooltip.
      var target = find.text(label);
      if (target.evaluate().isEmpty &&
          find.byTooltip(label).evaluate().isNotEmpty) {
        target = find.byTooltip(label);
      }
      if (target.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          target,
          120,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    ThemeMode themeMode(WidgetTester tester) =>
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

    testWidgets('cualquier rol abre Configuración y ve sus secciones', (
      tester,
    ) async {
      for (final role in UserRole.values) {
        await pump(tester, role: role);
        // Sin jornada abierta, el rol operativo solo tiene «Mi asistencia»
        // y «Configuración».
        await openSettings(tester, 'Configuración');
        expect(find.text('Apariencia'), findsOneWidget, reason: role.value);
        expect(find.text('Idioma'), findsWidgets);
        expect(find.text('País y moneda'), findsOneWidget);
        expect(find.text('Tipos de cambio'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('los tres modos de apariencia se aplican y se guardan', (
      tester,
    ) async {
      await pump(tester);
      expect(themeMode(tester), ThemeMode.system);
      await openSettings(tester, 'Configuración');

      for (final (label, mode, pref) in [
        ('Oscuro', ThemeMode.dark, 'oscuro'),
        ('Claro', ThemeMode.light, 'claro'),
        ('Automático', ThemeMode.system, 'automatico'),
      ]) {
        await tapText(tester, label);
        await save(tester);
        expect(themeMode(tester), mode, reason: label);
        expect(repo.saved['u1']!.toMap()['tema'], pref, reason: label);
      }
    });

    testWidgets('el modo oscuro usa la paleta oscura en toda la app', (
      tester,
    ) async {
      await pump(tester);
      await openSettings(tester, 'Configuración');
      await tapText(tester, 'Oscuro');
      // Sin guardar todavía no cambia nada.
      expect(AppColors.palette.brightness, Brightness.light);
      await save(tester);
      expect(AppColors.palette.brightness, Brightness.dark);
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.dark,
      );
      expect(scaffold, isNotNull);
    });

    testWidgets('cambiar a inglés traduce menú, secciones y botones', (
      tester,
    ) async {
      await pump(tester);
      await openSettings(tester, 'Configuración');
      await tapText(tester, 'English');
      await save(tester);
      expect(find.text('Settings'), findsWidgets);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Country and currency'), findsOneWidget);
      expect(find.text('Exchange rates'), findsOneWidget);
      expect(find.text('Save changes'), findsOneWidget);
      expect(find.byTooltip('Sign out'), findsWidgets);
      // El menú y el rol del usuario también.
      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Administrator'), findsWidgets);
      expect(find.text('Apariencia'), findsNothing);
      // El nombre registrado del usuario no se traduce.
      expect(find.textContaining('Usuario u1'), findsWidgets);
    });

    testWidgets('el idioma del dispositivo se sugiere al iniciar', (
      tester,
    ) async {
      await pump(tester, device: const Locale('en', 'US'));
      // Pantalla de la sesión ya iniciada: el menú aparece en inglés.
      expect(find.byTooltip('Sign out'), findsWidgets);
      expect(find.byTooltip('Cerrar sesión'), findsNothing);
    });

    testWidgets('el país propone su moneda y se puede cambiar a mano', (
      tester,
    ) async {
      await pump(tester);
      await openSettings(tester, 'Configuración');
      await tapText(tester, 'Estados Unidos');
      await save(tester);
      var saved = repo.saved['u1']!;
      expect(saved.country, AppCountry.us);
      expect(saved.currency, AppCurrency.usd);

      // Selección manual: país EE. UU. pero moneda euro.
      await tapText(tester, 'Euro (€)');
      await save(tester);
      saved = repo.saved['u1']!;
      expect(saved.country, AppCountry.us);
      expect(saved.currency, AppCurrency.eur);
    });

    testWidgets('«Usar sugerencia» restaura lo detectado en el dispositivo', (
      tester,
    ) async {
      await pump(tester, device: const Locale('es', 'ES'));
      await openSettings(tester, 'Configuración');
      expect(find.textContaining('Sugerido por tu dispositivo'), findsNothing);
      await tapText(tester, 'Perú');
      await save(tester);
      expect(repo.saved['u1']!.country, AppCountry.pe);
      expect(
        find.textContaining('Sugerido por tu dispositivo'),
        findsOneWidget,
      );
      await tapText(tester, 'Usar sugerencia');
      await save(tester);
      expect(repo.saved['u1']!.country, AppCountry.eu);
      expect(repo.saved['u1']!.currency, AppCurrency.eur);
    });

    testWidgets('descartar vuelve a lo guardado y no escribe nada', (
      tester,
    ) async {
      await pump(tester);
      await openSettings(tester, 'Configuración');
      await tapText(tester, 'Oscuro');
      expect(find.text('Tienes cambios sin guardar.'), findsOneWidget);
      await tapText(tester, 'Descartar');
      expect(find.text('Tienes cambios sin guardar.'), findsNothing);
      expect(repo.saved, isEmpty);
    });

    testWidgets('Guardar queda deshabilitado sin cambios', (tester) async {
      await pump(tester);
      await openSettings(tester, 'Configuración');
      final button = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text('Guardar cambios'),
          matching: find.byType(FilledButton),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('muestra las tasas con su fecha de actualización', (
      tester,
    ) async {
      await pump(tester);
      await openSettings(tester, 'Configuración');
      expect(find.text('0.2884 USD'), findsOneWidget);
      expect(find.text('0.2629 EUR'), findsOneWidget);
      expect(find.text('3.4679 PEN'), findsOneWidget);
      expect(find.textContaining('Tasa del'), findsWidgets);
      expect(find.textContaining('Consultado el'), findsOneWidget);
    });

    testWidgets('sin conexión y sin dato: aviso claro y la app sigue usable', (
      tester,
    ) async {
      await pump(
        tester,
        rates: MockClient((_) async => throw http.ClientException('offline')),
      );
      await openSettings(tester, 'Configuración');
      expect(find.textContaining('no están disponibles'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // Se puede seguir configurando y guardando.
      await tapText(tester, 'Oscuro');
      await save(tester);
      expect(repo.saved['u1']!.theme, ThemePreference.dark);
    });

    testWidgets(
      'sin conexión pero con dato guardado: muestra el último y su fecha',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'tiposDeCambio': jsonEncode(
            ExchangeRates(
              perPen: {AppCurrency.usd: 0.3, AppCurrency.eur: 0.27},
              dates: {
                AppCurrency.usd: DateTime(2026, 11, 20),
                AppCurrency.eur: DateTime(2026, 11, 20),
              },
              fetchedAt: DateTime.now().subtract(const Duration(days: 9)),
            ).toJson(),
          ),
        });
        await pump(
          tester,
          rates: MockClient((_) async => throw http.ClientException('offline')),
        );
        await openSettings(tester, 'Configuración');
        expect(find.textContaining('último dato disponible'), findsOneWidget);
        expect(find.text('0.3000 USD'), findsOneWidget);
        expect(find.textContaining('20 nov 2026'), findsWidgets);
      },
    );

    testWidgets(
      'con USD elegido, los importes muestran el original y su equivalente',
      (tester) async {
        await pump(tester, role: UserRole.cajero);
        users.users['u1'] = buildUser(role: UserRole.cajero);
        // Preferencias guardadas de la cuenta: USD.
        await repo.save(
          'u1',
          UserPreferences.fallback.copyWith(
            country: AppCountry.us,
            currency: AppCurrency.usd,
          ),
        );
        await tester.pumpAndSettle();
        final ctx = tester.element(find.byType(Scaffold).first);
        expect(ctx.money(10000), 'S/ 100.00 (≈ \$ 28.84)');
      },
    );

    for (final (name, size) in [
      ('celular', const Size(390, 1400)),
      ('tablet', const Size(800, 1400)),
      ('escritorio', const Size(1400, 1400)),
    ]) {
      testWidgets('se adapta a $name sin desbordes (claro y oscuro)', (
        tester,
      ) async {
        await pump(tester, size: size);
        await openSettings(tester, 'Configuración');
        expect(tester.takeException(), isNull);
        await tapText(tester, 'Oscuro');
        await save(tester);
        expect(tester.takeException(), isNull);
        await tapText(tester, 'English');
        expect(tester.takeException(), isNull);
      });
    }
  });
}
