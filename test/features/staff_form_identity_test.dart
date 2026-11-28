import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/features/identity/controllers/identity_providers.dart';
import 'package:granja_azul/features/identity/models/identity_models.dart';
import 'package:granja_azul/features/identity/services/identity_lookup_provider.dart';
import 'package:granja_azul/features/identity/services/identity_lookup_service.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/staff/models/staff_draft.dart';
import 'package:granja_azul/features/staff/widgets/staff_form_dialog.dart';

import '../support/phase3_fakes.dart';

class _Fake implements IdentityLookupProvider {
  _Fake(this.result);
  final Future<IdentityPerson> Function() result;
  int calls = 0;

  @override
  Future<IdentityPerson> lookup(IdentityKind kind, String number) {
    calls++;
    return result();
  }
}

Future<void> _open(
  WidgetTester tester, {
  IdentityLookupProvider? provider,
  bool editing = false,
  void Function(StaffDraft?)? onResult,
}) async {
  tester.view.physicalSize = const Size(900, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final service = IdentityLookupService({
    IdentityKind.dni: ?provider,
    IdentityKind.ce: ?provider,
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [identityLookupServiceProvider.overrideWithValue(service)],
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final draft = await StaffFormDialog.show(
                context,
                assignableRoles: const [UserRole.mesero],
                existing: editing
                    ? memberOf('m1', documento: '11111111')
                    : null,
              );
              onResult?.call(draft);
            },
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

Finder _byLabel(String label) => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.labelText == label,
  description: 'campo con etiqueta "$label"',
);

TextField _field(WidgetTester tester, String label) =>
    tester.widget<TextField>(_byLabel(label));

void main() {
  testWidgets('en edición el documento se puede corregir; el correo no', (
    tester,
  ) async {
    await _open(tester, editing: true);
    expect(_field(tester, 'DNI').enabled, isTrue);
    expect(_field(tester, 'Correo').enabled, isFalse);
    expect(find.textContaining('conserva su historial'), findsOneWidget);
  });

  testWidgets('la consulta completa nombres y apellidos, editables', (
    tester,
  ) async {
    final fake = _Fake(
      () async => const IdentityPerson(
        numero: '27427864',
        nombres: 'JOSE PEDRO',
        apellidoPaterno: 'CASTILLO',
        apellidoMaterno: 'TERRONES',
      ),
    );
    await _open(tester, provider: fake);
    await tester.enterText(_byLabel('DNI'), '27427864');
    await tester.tap(find.text('Consultar y completar nombres'));
    await tester.pumpAndSettle();
    expect(find.text('JOSE PEDRO'), findsOneWidget);
    expect(find.text('CASTILLO TERRONES'), findsOneWidget);
    expect(find.textContaining('Revísalos y corrígelos'), findsOneWidget);
    await tester.enterText(_byLabel('Nombres'), 'JOSE');
    expect(find.text('JOSE'), findsOneWidget);
  });

  testWidgets('no repite la consulta de un documento ya resuelto', (
    tester,
  ) async {
    final fake = _Fake(
      () async => const IdentityPerson(
        numero: '27427864',
        nombres: 'JOSE',
        apellidoPaterno: 'CASTILLO',
        apellidoMaterno: 'TERRONES',
      ),
    );
    await _open(tester, provider: fake);
    await tester.enterText(_byLabel('DNI'), '27427864');
    await tester.tap(find.text('Consultar y completar nombres'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Consultar y completar nombres'));
    await tester.pumpAndSettle();
    expect(fake.calls, 1);
    expect(find.textContaining('ya se consultó'), findsOneWidget);
  });

  testWidgets('si la consulta falla, avisa y permite el registro manual', (
    tester,
  ) async {
    final fake = _Fake(
      () async => throw const IdentityLookupException(
        IdentityFailureKind.unavailable,
        'El servicio de consulta tardó demasiado.',
      ),
    );
    await _open(tester, provider: fake);
    await tester.enterText(_byLabel('DNI'), '27427864');
    await tester.tap(find.text('Consultar y completar nombres'));
    await tester.pumpAndSettle();
    expect(find.textContaining('tardó demasiado'), findsOneWidget);
    expect(find.textContaining('manualmente'), findsOneWidget);
    await tester.enterText(_byLabel('Nombres'), 'Luis');
    expect(find.text('Luis'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
  });

  testWidgets('documento con formato inválido no consulta', (tester) async {
    final fake = _Fake(() async => throw StateError('no debía llamarse'));
    await _open(tester, provider: fake);
    await tester.enterText(_byLabel('DNI'), '123');
    await tester.tap(find.text('Consultar y completar nombres'));
    await tester.pumpAndSettle();
    expect(fake.calls, 0);
    expect(find.textContaining('8 dígitos'), findsWidgets);
  });

  testWidgets('sin servicio configurado: aviso y formulario manual', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text('Consultar y completar nombres'), findsNothing);
    expect(find.textContaining('no está disponible'), findsOneWidget);
    await tester.enterText(_byLabel('Nombres'), 'Luis');
    expect(find.text('Luis'), findsOneWidget);
  });
}
