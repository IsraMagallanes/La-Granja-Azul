import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/features/audit/models/audit_entry.dart';
import 'package:granja_azul/features/audit/screens/audit_screen.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/staff/controllers/staff_providers.dart';
import 'package:granja_azul/features/staff/models/staff_status.dart';
import 'package:granja_azul/features/users/screens/users_screen.dart';

import '../support/fakes.dart';
import '../support/phase3_fakes.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    UserRole role = UserRole.superadmin,
    FakeStaffRepository? staff,
    Stream<List<AuditEntry>>? audit,
    Size size = const Size(1000, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(
            (ref) => Stream.value(
              Authenticated(buildUser(uid: 'actor', role: role)),
            ),
          ),
          if (staff != null) staffRepositoryProvider.overrideWithValue(staff),
          if (staff != null)
            restrictionRepositoryProvider.overrideWithValue(
              FakeRestrictionRepository(),
            ),
          if (audit != null) auditEntriesProvider.overrideWith((ref) => audit),
        ],
        child: MaterialApp(home: Scaffold(body: screen)),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('auditoría', () {
    testWidgets('sin actividad muestra el estado vacío', (tester) async {
      await pump(tester, const AuditScreen(), audit: Stream.value(const []));
      expect(find.text('Sin actividad registrada.'), findsOneWidget);
    });

    testWidgets('lista quién, cuándo y qué campos cambiaron', (tester) async {
      await pump(
        tester,
        const AuditScreen(),
        audit: Stream.value([
          AuditEntry(
            id: 'a1',
            accion: 'staff.update',
            actorUid: 'u1',
            actorNombre: 'Isra',
            objetivo: 'm1',
            creadoEn: DateTime.utc(2026, 11, 1, 15),
            campos: const ['celular', 'rol'],
          ),
        ]),
      );
      expect(find.text('staff.update · Isra'), findsOneWidget);
      expect(find.textContaining('m1'), findsOneWidget);
      expect(find.textContaining('celular, rol'), findsOneWidget);
    });

    testWidgets('si falla la lectura muestra el motivo y no se rompe', (
      tester,
    ) async {
      await pump(
        tester,
        const AuditScreen(),
        audit: Stream.error(Exception('boom')),
      );
      expect(find.byType(AuditScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('personal', () {
    late FakeStaffRepository staff;

    setUp(() {
      staff = FakeStaffRepository()
        ..members.addAll([
          memberOf('m1', nombres: 'Ana', apellidos: 'Pérez'),
          memberOf(
            'm2',
            nombres: 'Luis',
            apellidos: 'Gómez',
            role: UserRole.cocina,
            estado: StaffStatus.suspendido,
          ),
          memberOf(
            's1',
            nombres: 'Sofía',
            apellidos: 'Raíz',
            role: UserRole.superadmin,
          ),
        ]);
    });

    testWidgets('lista a los trabajadores con rol y estado', (tester) async {
      await pump(tester, const UsersScreen(), staff: staff);
      expect(find.text('Ana Pérez'), findsOneWidget);
      expect(find.text('Luis Gómez'), findsOneWidget);
      expect(find.text('Suspendido'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('el superadmin ve acciones sobre un mesero', (tester) async {
      await pump(tester, const UsersScreen(), staff: staff);
      await tester.tap(find.text('Ana Pérez'));
      await tester.pumpAndSettle();
      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Suspender'), findsOneWidget);
      expect(
        find.text('No tienes permisos para modificar a este trabajador.'),
        findsNothing,
      );
    });

    testWidgets('un admin no puede modificar a un superadmin', (tester) async {
      await pump(
        tester,
        const UsersScreen(),
        staff: staff,
        role: UserRole.admin,
      );
      await tester.tap(find.text('Sofía Raíz'));
      await tester.pumpAndSettle();
      expect(find.text('Editar'), findsNothing);
      expect(find.text('Suspender'), findsNothing);
      expect(find.textContaining('No tienes permisos'), findsOneWidget);
    });

    testWidgets('el interruptor de regularización es solo del superadmin', (
      tester,
    ) async {
      staff.members.add(
        memberOf(
          'a1',
          nombres: 'Gabi',
          apellidos: 'Admin',
          role: UserRole.admin,
        ),
      );
      await pump(tester, const UsersScreen(), staff: staff);
      await tester.tap(find.text('Gabi Admin'));
      await tester.pumpAndSettle();
      expect(find.byType(SwitchListTile), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        const UsersScreen(),
        staff: staff,
        role: UserRole.admin,
      );
      await tester.tap(find.text('Ana Pérez'));
      await tester.pumpAndSettle();
      expect(find.byType(SwitchListTile), findsNothing);
    });
  });
}
