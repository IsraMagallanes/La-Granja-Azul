import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:granja_azul/core/error/app_failure.dart';
import 'package:granja_azul/core/routing/auth_redirect.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/business/controllers/business_providers.dart';
import 'package:granja_azul/features/business/models/business_profile.dart';
import 'package:granja_azul/features/business/repositories/business_repository.dart';
import 'package:granja_azul/features/business/screens/about_screen.dart';
import 'package:granja_azul/features/business/services/business_service.dart';
import 'package:granja_azul/features/business/widgets/business_profile_section.dart';
import 'package:granja_azul/features/business/widgets/public_footer.dart';
import 'package:granja_azul/features/menu/controllers/menu_providers.dart';
import 'package:granja_azul/features/menu/services/dish_photo_picker.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/roles/services/permission_service.dart';
import 'package:granja_azul/features/roles/services/role_navigation.dart';
import 'package:granja_azul/features/users/models/app_user.dart';
import 'package:image/image.dart' as img;
import 'package:rxdart/rxdart.dart';

import '../support/fakes.dart';

class FakeBusinessRepository implements BusinessRepository {
  final profile = BehaviorSubject<BusinessProfile>.seeded(
    BusinessProfile.empty,
  );
  final logo = BehaviorSubject<Uint8List?>.seeded(null);
  final saves = <(BusinessProfile, Uint8List?, bool)>[];

  @override
  Stream<BusinessProfile> watchProfile() => profile.stream;
  @override
  Stream<Uint8List?> watchLogo() => logo.stream;
  @override
  Future<void> save(
    AppUser actor,
    BusinessProfile p, {
    Uint8List? logo,
    bool removeLogo = false,
  }) async {
    saves.add((p, logo, removeLogo));
    profile.add(p); // la web escucha el mismo documento
    if (logo != null) this.logo.add(logo);
    if (removeLogo) this.logo.add(null);
  }
}

class FakePicker implements DishPhotoPicker {
  FakePicker(this.bytes);
  final Uint8List? bytes;
  @override
  Future<Uint8List?> pick() async => bytes;
}

Uint8List pngWithTransparency({int size = 600}) {
  final image = img.Image(width: size, height: size, numChannels: 4);
  for (final p in image) {
    p
      ..r = (p.x * 255 / size).round()
      ..g = (p.y * 255 / size).round()
      ..b = 120
      ..a = p.x < size ~/ 2 ? 0 : 255;
  }
  return Uint8List.fromList(img.encodePng(image));
}

const full = BusinessProfile(
  ruc: '20123456786',
  legalName: 'Granja Azul SAC',
  description: 'Restaurante campestre.',
  address: 'Av. Principal 123, Chincha',
  phone: '056 123 456',
  whatsapp: '+51987654321',
  email: 'hola@granja.pe',
  hours: 'Lun a Dom 11:00 – 18:00',
  social: {
    SocialNetwork.facebook: 'https://facebook.com/granjaazul',
    SocialNetwork.instagram: 'https://instagram.com/granjaazul',
  },
  story: 'Nació en el campo.',
  mission: 'Servir bien.',
  vision: 'Ser referentes.',
);

void main() {
  final owner = buildUser(uid: 'o', role: UserRole.superadmin);
  late FakeBusinessRepository repo;
  setUp(() => repo = FakeBusinessRepository());
  tearDown(() async {
    await repo.profile.close();
    await repo.logo.close();
  });

  group('validación', () {
    test('RUC: formato, prefijo y dígito verificador; vacío es válido', () {
      expect(BusinessValidation.ruc(''), isNull);
      expect(BusinessValidation.ruc('20123456786'), isNull);
      expect(BusinessValidation.ruc('20123456785'), isNotNull);
      expect(BusinessValidation.ruc('2012345678'), isNotNull);
      expect(BusinessValidation.ruc('abc'), isNotNull);
    });

    test('teléfono, WhatsApp y correo', () {
      expect(BusinessValidation.phone(''), isNull);
      expect(BusinessValidation.phone('056 123 456'), isNull);
      expect(BusinessValidation.phone('+51 (1) 234-5678'), isNull);
      expect(BusinessValidation.phone('12'), isNotNull);
      expect(BusinessValidation.phone('hola'), isNotNull);
      expect(
        BusinessValidation.normalizeWhatsapp('987 654 321'),
        '+51987654321',
      );
      expect(
        BusinessValidation.normalizeWhatsapp('51987654321'),
        '+51987654321',
      );
      expect(
        BusinessValidation.normalizeWhatsapp('+51987654321'),
        '+51987654321',
      );
      expect(
        BusinessValidation.normalizeWhatsapp('+14155550123'),
        '+14155550123',
      );
      expect(BusinessValidation.normalizeWhatsapp('87654321'), isNull);
      expect(BusinessValidation.whatsapp('abc'), isNotNull);
      expect(BusinessValidation.whatsapp(''), isNull);
      expect(BusinessValidation.email(''), isNull);
      expect(BusinessValidation.email('hola@granja.pe'), isNull);
      expect(BusinessValidation.email('hola@'), isNotNull);
    });

    test('enlaces: https y el dominio de cada red', () {
      String? n(SocialNetwork s, String v) =>
          BusinessValidation.normalizeSocial(s, v);
      expect(
        n(SocialNetwork.facebook, 'facebook.com/granjaazul'),
        'https://facebook.com/granjaazul',
      );
      expect(
        n(SocialNetwork.facebook, 'https://www.facebook.com/g'),
        'https://www.facebook.com/g',
      );
      expect(n(SocialNetwork.instagram, 'https://instagram.com/g'), isNotNull);
      expect(n(SocialNetwork.tiktok, 'https://www.tiktok.com/@g'), isNotNull);
      expect(n(SocialNetwork.youtube, 'https://youtu.be/abc'), isNotNull);
      expect(n(SocialNetwork.x, 'https://x.com/g'), isNotNull);
      // no https, otra red, dominio parecido, con usuario o puerto
      expect(n(SocialNetwork.facebook, 'http://facebook.com/g'), isNull);
      expect(n(SocialNetwork.facebook, 'https://instagram.com/g'), isNull);
      expect(n(SocialNetwork.facebook, 'https://evilfacebook.com/g'), isNull);
      expect(
        n(SocialNetwork.facebook, 'https://facebook.com.evil.com/g'),
        isNull,
      );
      expect(n(SocialNetwork.facebook, 'https://u:p@facebook.com/g'), isNull);
      expect(n(SocialNetwork.facebook, 'javascript:alert(1)'), isNull);
      expect(BusinessValidation.social(SocialNetwork.facebook, ''), isNull);
    });

    test('el perfil solo guarda los campos con valor y no inventa nada', () {
      expect(BusinessProfile.empty.toMap(), isEmpty);
      expect(BusinessProfile.empty.isEmpty, isTrue);
      expect(const BusinessProfile(phone: '056 123 456').toMap(), {
        'telefono': '056 123 456',
      });
      expect(BusinessProfile.fromMap(null), BusinessProfile.empty);
      expect(BusinessProfile.fromMap(full.toMap()), full);
      expect(
        const BusinessProfile(whatsapp: '+51987654321').whatsappUri.toString(),
        'https://wa.me/51987654321',
      );
      expect(BusinessProfile.empty.whatsappUri, isNull);
    });
  });

  group('servicio y permisos', () {
    test('solo el Superadmin guarda; Admin y demás roles no', () async {
      final service = BusinessService(repo);
      for (final role in [
        UserRole.admin,
        UserRole.mesero,
        UserRole.cocina,
        UserRole.cajero,
      ]) {
        await expectLater(
          service.save(buildUser(role: role), full),
          throwsA(isA<AppFailure>()),
          reason: role.name,
        );
      }
      expect(repo.saves, isEmpty);
      await service.save(owner, full);
      expect(repo.saves, hasLength(1));
    });

    test('valida y normaliza antes de guardar', () async {
      final service = BusinessService(repo);
      await expectLater(
        service.save(owner, const BusinessProfile(ruc: '20123456785')),
        throwsA(isA<AppFailure>()),
      );
      await expectLater(
        service.save(owner, const BusinessProfile(whatsapp: '123')),
        throwsA(isA<AppFailure>()),
      );
      await expectLater(
        service.save(
          owner,
          const BusinessProfile(
            social: {SocialNetwork.facebook: 'https://instagram.com/x'},
          ),
        ),
        throwsA(isA<AppFailure>()),
      );
      expect(repo.saves, isEmpty);
      final saved = await service.save(
        owner,
        const BusinessProfile(
          whatsapp: '987 654 321',
          legalName: '  Granja Azul SAC ',
          social: {
            SocialNetwork.facebook: 'facebook.com/granjaazul',
            SocialNetwork.tiktok: '',
          },
        ),
      );
      expect(saved.whatsapp, '+51987654321');
      expect(saved.legalName, 'Granja Azul SAC');
      expect(saved.social, {
        SocialNetwork.facebook: 'https://facebook.com/granjaazul',
      });
    });

    test(
      'el logotipo se reduce a un JPEG de 100 KB o menos, con fondo blanco',
      () async {
        final png = pngWithTransparency();
        final jpeg = BusinessService.prepareLogo(png);
        expect(jpeg.length, lessThanOrEqualTo(100000));
        final decoded = img.decodeJpg(jpeg)!;
        expect(decoded.numChannels, 3);
        // el lado transparente (izquierdo) queda blanco, no negro
        final px = decoded.getPixel(5, decoded.height ~/ 2);
        expect(px.r, greaterThan(230));
        await BusinessService(repo).save(owner, full, logo: png);
        expect(repo.saves.single.$2!.length, lessThanOrEqualTo(100000));
        await expectLater(
          BusinessService(repo)
              .save(owner, full, logo: Uint8List.fromList([1, 2, 3])),
          throwsA(isA<AppFailure>()),
        );
      },
    );
  });

  group('rutas públicas', () {
    test(
      '«Quiénes somos» y la carta se abren sin sesión y con cualquier sesión',
      () {
        final redirect = AuthRedirect(const RoleNavigation(PermissionService()));
        expect(
          redirect.redirect('/quienes-somos', const Unauthenticated()),
          isNull,
        );
        expect(redirect.redirect('/carta', const Unauthenticated()), isNull);
        expect(redirect.redirect('/quienes-somos', null), isNull);
        expect(
          redirect.redirect('/app/dashboard', const Unauthenticated()),
          isNotNull,
        );
      },
    );
  });

  group('Configuración', () {
    Future<void> pump(
      WidgetTester tester,
      UserRole role, {
      Uint8List? picked,
      Size size = const Size(1000, 2600),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            businessRepositoryProvider.overrideWithValue(repo),
            dishPhotoPickerProvider.overrideWithValue(FakePicker(picked)),
            sessionProvider.overrideWith(
              (ref) =>
                  Stream.value(Authenticated(buildUser(uid: 'u', role: role))),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: BusinessProfileSection()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'solo el Superadmin ve la sección; no hay campo de nombre comercial',
      (tester) async {
        await pump(tester, UserRole.superadmin);
        expect(
          find.text('Información comercial de La Granja Azul'),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('business-ruc')), findsOneWidget);
        expect(find.text('Nombre comercial'), findsNothing);
        await tester.pumpWidget(const SizedBox());
        for (final role in [
          UserRole.admin,
          UserRole.mesero,
          UserRole.cocina,
          UserRole.cajero,
        ]) {
          await pump(tester, role);
          expect(
            find.text('Información comercial de La Granja Azul'),
            findsNothing,
            reason: role.name,
          );
          expect(
            find.byKey(const ValueKey('business-save')),
            findsNothing,
            reason: role.name,
          );
          await tester.pumpWidget(const SizedBox());
        }
      },
    );

    testWidgets('carga lo guardado, valida y guarda con normalización', (
      tester,
    ) async {
      repo.profile.add(
        const BusinessProfile(
          legalName: 'Granja Azul SAC',
          phone: '056 123 456',
        ),
      );
      await pump(tester, UserRole.superadmin);
      expect(find.text('Granja Azul SAC'), findsOneWidget);
      // RUC inválido: no guarda y muestra el error
      await tester.enterText(
        find.byKey(const ValueKey('business-ruc')),
        '20123456785',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('business-save')));
      await tester.tap(find.byKey(const ValueKey('business-save')));
      await tester.pumpAndSettle();
      expect(repo.saves, isEmpty);
      expect(find.textContaining('RUC no válido'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('business-ruc')),
        '20123456786',
      );
      await tester.enterText(
        find.byKey(const ValueKey('business-whatsapp')),
        '987654321',
      );
      await tester.enterText(
        find.byKey(const ValueKey('business-email')),
        'mal',
      );
      await tester.tap(find.byKey(const ValueKey('business-save')));
      await tester.pumpAndSettle();
      expect(repo.saves, isEmpty);
      await tester.enterText(
        find.byKey(const ValueKey('business-email')),
        'hola@granja.pe',
      );
      await tester.enterText(
        find.byKey(const ValueKey('business-social-facebook')),
        'facebook.com/granjaazul',
      );
      await tester.tap(find.byKey(const ValueKey('business-save')));
      await tester.pumpAndSettle();
      final saved = repo.saves.single.$1;
      expect(saved.ruc, '20123456786');
      expect(saved.whatsapp, '+51987654321');
      expect(
        saved.social[SocialNetwork.facebook],
        'https://facebook.com/granjaazul',
      );
      expect(saved.legalName, 'Granja Azul SAC');
      expect(find.byKey(const ValueKey('business-saved')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('carga y quita el logotipo', (tester) async {
      await pump(
        tester,
        UserRole.superadmin,
        picked: pngWithTransparency(size: 200),
      );
      expect(find.byKey(const ValueKey('business-logo-preview')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('business-pick-logo')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('business-logo-preview')),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byKey(const ValueKey('business-save')));
      await tester.tap(find.byKey(const ValueKey('business-save')));
      await tester.pumpAndSettle();
      expect(repo.saves.single.$2, isNotNull);
      expect(repo.saves.single.$2!.length, lessThanOrEqualTo(100000));
      await tester.tap(find.byKey(const ValueKey('business-remove-logo')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('business-save')));
      await tester.pumpAndSettle();
      expect(repo.saves.last.$3, isTrue);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('web pública', () {
    final opened = <Uri>[];
    Future<void> pumpPage(
      WidgetTester tester,
      Widget page, {
      Size size = const Size(1200, 900),
    }) async {
      opened.clear();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => page),
          GoRoute(path: '/carta', builder: (_, _) => const Text('CARTA')),
          GoRoute(
            path: '/quienes-somos',
            builder: (_, _) => const AboutScreen(),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            businessRepositoryProvider.overrideWithValue(repo),
            linkOpenerProvider.overrideWithValue((u) async => opened.add(u)),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
    }

    Widget footerPage() =>
        const Scaffold(body: SingleChildScrollView(child: PublicFooter()));

    testWidgets(
      'sin datos configurados no muestra textos vacíos ni inventados',
      (tester) async {
        await pumpPage(tester, footerPage());
        expect(find.text('Contacto'), findsNothing);
        expect(find.text('Horarios de atención'), findsNothing);
        expect(find.text('Síguenos'), findsNothing);
        expect(find.textContaining('RUC'), findsNothing);
        // la navegación sí existe
        expect(find.text('Quiénes somos'), findsOneWidget);
        expect(find.text('Carta digital'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('muestra solo lo configurado y se actualiza sola', (
      tester,
    ) async {
      repo.profile.add(
        const BusinessProfile(phone: '056 123 456', whatsapp: '+51987654321'),
      );
      await pumpPage(tester, footerPage());
      expect(find.text('056 123 456'), findsOneWidget);
      expect(find.text('Escríbenos por WhatsApp'), findsOneWidget);
      expect(find.text('Horarios de atención'), findsNothing);
      expect(find.textContaining('RUC'), findsNothing);
      expect(find.byKey(const ValueKey('footer-email')), findsNothing);
      // el dueño completa más datos: la web cambia sin tocar la web
      repo.profile.add(full);
      await tester.pumpAndSettle();
      expect(find.text('RUC 20123456786'), findsOneWidget);
      expect(find.text('Granja Azul SAC'), findsOneWidget);
      expect(find.text('Av. Principal 123, Chincha'), findsOneWidget);
      expect(find.text('Lun a Dom 11:00 – 18:00'), findsOneWidget);
      expect(find.text('Restaurante campestre.'), findsOneWidget);
      expect(find.text('hola@granja.pe'), findsOneWidget);
      expect(find.text('Facebook'), findsOneWidget);
      expect(find.text('Instagram'), findsOneWidget);
      expect(find.text('TikTok'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('WhatsApp, redes, teléfono y correo abren sus enlaces', (
      tester,
    ) async {
      repo.profile.add(full);
      await pumpPage(tester, footerPage());
      await tester.tap(find.byKey(const ValueKey('footer-whatsapp')));
      await tester.tap(find.byKey(const ValueKey('footer-social-facebook')));
      await tester.tap(find.byKey(const ValueKey('footer-email')));
      await tester.tap(find.byKey(const ValueKey('footer-phone')));
      expect(opened.map((u) => u.toString()), [
        'https://wa.me/51987654321',
        'https://facebook.com/granjaazul',
        'mailto:hola@granja.pe',
        'tel:056123456',
      ]);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('el logotipo configurado aparece en el pie', (tester) async {
      await pumpPage(tester, footerPage());
      expect(
        find.byKey(const ValueKey('public-logo')),
        findsNothing,
      ); // sin logo: identidad tipográfica
      repo.logo.add(
        Uint8List.fromList(img.encodePng(img.Image(width: 8, height: 8))),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('public-logo')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      '«Quiénes somos»: sin datos avisa; con datos muestra solo lo que existe',
      (tester) async {
        await pumpPage(tester, const AboutScreen());
        expect(find.byKey(const ValueKey('about-empty')), findsOneWidget);
        expect(find.text('Misión'), findsNothing);
        repo.profile.add(
          const BusinessProfile(story: 'Nació en el campo.', address: 'Av. 1'),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('about-empty')), findsNothing);
        expect(find.text('Nuestra historia'), findsOneWidget);
        expect(find.text('Nació en el campo.'), findsWidgets);
        expect(find.text('Misión'), findsNothing);
        expect(find.text('Visión'), findsNothing);
        repo.profile.add(full);
        await tester.pumpAndSettle();
        expect(find.text('Misión'), findsOneWidget);
        expect(find.text('Visión'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('los enlaces del pie llevan a «Quiénes somos» y a la carta', (
      tester,
    ) async {
      await pumpPage(tester, footerPage());
      await tester.tap(find.byKey(const ValueKey('footer-about')));
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('about-menu')));
      await tester.pumpAndSettle();
      expect(find.text('CARTA'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    for (final (name, size) in [
      ('celular', const Size(360, 800)),
      ('tablet', const Size(768, 1024)),
      ('escritorio', const Size(1400, 900)),
    ]) {
      testWidgets('se adapta a $name sin desbordes', (tester) async {
        repo.profile.add(full);
        await pumpPage(tester, const AboutScreen(), size: size);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await pumpPage(tester, footerPage(), size: size);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  });
}
