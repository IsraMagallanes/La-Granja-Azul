import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/features/attendance/controllers/attendance_providers.dart';
import 'package:granja_azul/features/attendance/models/attendance_models.dart';
import 'package:granja_azul/features/attendance/models/location_models.dart';
import 'package:granja_azul/features/attendance/models/schedule.dart';
import 'package:granja_azul/features/attendance/repositories/attendance_repositories.dart';
import 'package:granja_azul/features/attendance/screens/attendance_admin_screen.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/staff/controllers/staff_providers.dart';
import 'package:granja_azul/features/users/models/app_user.dart';

import '../support/phase3_fakes.dart';

/// Repositorio administrativo mínimo: solo lo que usa la pantalla.
class _AdminRepo implements AttendanceAdminRepository {
  final corrections = <CorrectionRequest>[];
  final resolved = <(String, bool, String)>[];

  @override
  Stream<List<AttendanceRecord>> watchRange(DateTime from, DateTime to) =>
      Stream.value(const []);

  @override
  Stream<List<Schedule>> watchSchedules() => Stream.value(const []);

  @override
  Stream<AttendanceLocationConfig?> watchLocationConfig() => Stream.value(null);

  @override
  Stream<List<CorrectionRequest>> watchAllCorrections() =>
      Stream.value(corrections);

  @override
  Future<void> resolveCorrection(
    AppUser actor,
    CorrectionRequest request, {
    required bool approved,
    required String respuesta,
  }) async => resolved.add((request.id, approved, respuesta));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

const _pending = CorrectionRequest(
  id: 'c1',
  uid: 'm1',
  fecha: '2026-11-20',
  tipo: 'entrada',
  motivo: 'Olvidé marcar la entrada',
  estado: CorrectionStatus.pendiente,
);

void main() {
  late _AdminRepo repo;
  late FakeStaffRepository staff;

  setUp(() {
    repo = _AdminRepo();
    staff = FakeStaffRepository()..members.add(memberOf('m1'));
  });

  Future<void> pump(
    WidgetTester tester, {
    UserRole role = UserRole.superadmin,
    bool regularize = false,
  }) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          attendanceAdminRepositoryProvider.overrideWithValue(repo),
          staffRepositoryProvider.overrideWithValue(staff),
          sessionProvider.overrideWith(
            (ref) => Stream.value(
              Authenticated(actorOf(role, regularize: regularize)),
            ),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: AttendanceAdminScreen())),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openCorrections(WidgetTester tester) async {
    await tester.tap(find.text('Correcciones'));
    await tester.pumpAndSettle();
  }

  testWidgets('ofrece las cuatro pestañas y el resumen de hoy', (tester) async {
    await pump(tester);
    for (final t in ['Hoy', 'Historial', 'Horarios', 'Correcciones']) {
      expect(find.text(t), findsOneWidget);
    }
    expect(find.text('Presentes'), findsOneWidget);
  });

  testWidgets('correcciones sin solicitudes', (tester) async {
    await pump(tester);
    await openCorrections(tester);
    expect(find.text('Sin solicitudes.'), findsOneWidget);
  });

  testWidgets('un admin sin permiso de regularizar solo ve la solicitud', (
    tester,
  ) async {
    repo.corrections.add(_pending);
    await pump(tester, role: UserRole.admin);
    await openCorrections(tester);
    expect(find.textContaining('Olvidé marcar la entrada'), findsOneWidget);
    expect(find.byTooltip('Aprobar'), findsNothing);
    expect(find.byTooltip('Rechazar'), findsNothing);
  });

  testWidgets('el superadmin aprueba con una respuesta', (tester) async {
    repo.corrections.add(_pending);
    await pump(tester);
    await openCorrections(tester);
    await tester.tap(find.byTooltip('Aprobar'));
    await tester.pumpAndSettle();
    expect(find.text('Aprobar solicitud'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Confirmado con el turno');
    await tester.tap(find.text('Enviar'));
    await tester.pumpAndSettle();
    expect(repo.resolved, [('c1', true, 'Confirmado con el turno')]);
  });

  testWidgets('una respuesta demasiado corta se rechaza y no se envía', (
    tester,
  ) async {
    repo.corrections.add(_pending);
    await pump(tester);
    await openCorrections(tester);
    await tester.tap(find.byTooltip('Rechazar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'no');
    await tester.tap(find.text('Enviar'));
    await tester.pumpAndSettle();
    expect(repo.resolved, isEmpty);
    expect(
      find.text('Escribe una respuesta para el trabajador.'),
      findsOneWidget,
    );
  });

  testWidgets('cancelar el diálogo no resuelve nada', (tester) async {
    repo.corrections.add(_pending);
    await pump(tester);
    await openCorrections(tester);
    await tester.tap(find.byTooltip('Aprobar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repo.resolved, isEmpty);
  });
}
