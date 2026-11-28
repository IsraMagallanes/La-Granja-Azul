import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/core/error/app_failure.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/staff/models/rehire_restriction.dart';
import 'package:granja_azul/features/staff/models/document_type.dart';
import 'package:granja_azul/features/staff/services/staff_service.dart';

import '../support/phase3_fakes.dart';

void main() {
  group('corrección del documento de un trabajador existente', () {
    late FakeStaffRepository staff;
    late StaffService service;

    setUp(() {
      staff = FakeStaffRepository();
      service = StaffService(staff, FakeRestrictionRepository());
    });

    test('corrige un DNI ficticio conservando el uid', () async {
      final current = memberOf('m1', documento: '11111111');
      await service.update(
        actorOf(UserRole.admin),
        current,
        draftOf(documento: '70123456'),
      );
      expect(staff.updates, hasLength(1));
      expect(staff.updates.single.$1, 'm1');
      expect(staff.updates.single.$2.documentoNormalizado, '70123456');
    });

    test('cambia de DNI a carné de extranjería (normalizado)', () async {
      await service.update(
        actorOf(UserRole.admin),
        memberOf('m1', documento: '11111111'),
        draftOf(type: DocumentType.ce, documento: 'abc123456'),
      );
      final draft = staff.updates.single.$2;
      expect(draft.documentType, DocumentType.ce);
      expect(draft.documentoNormalizado, 'ABC123456');
    });

    test('rechaza un documento ya asignado a otro trabajador', () async {
      staff.documents.add('70123456');
      await expectLater(
        service.update(
          actorOf(UserRole.admin),
          memberOf('m1', documento: '11111111'),
          draftOf(documento: '70123456'),
        ),
        throwsA(
          isA<AppFailure>().having(
            (e) => e.message,
            'message',
            contains('ya está asignado a otro trabajador'),
          ),
        ),
      );
      expect(staff.updates, isEmpty);
    });

    test('rechaza formatos inválidos por tipo', () async {
      final current = memberOf('m1', documento: '11111111');
      for (final bad in [
        draftOf(documento: '1234'),
        draftOf(type: DocumentType.ce, documento: '12345678'),
      ]) {
        await expectLater(
          service.update(actorOf(UserRole.admin), current, bad),
          throwsA(isA<AppFailure>()),
        );
      }
      expect(staff.updates, isEmpty);
    });

    test('sin cambiar el documento no se consulta la unicidad', () async {
      // El índice del propio documento existe: no debe contar como duplicado.
      staff.documents.add('11111111');
      await service.update(
        actorOf(UserRole.admin),
        memberOf('m1', documento: '11111111'),
        draftOf(documento: '11111111'),
      );
      expect(staff.updates, hasLength(1));
    });

    test(
      'la jerarquía sigue aplicando: un admin no corrige a otro admin',
      () async {
        await expectLater(
          service.update(
            actorOf(UserRole.admin, uid: 'a1'),
            memberOf('a2', role: UserRole.admin, documento: '11111111'),
            draftOf(role: UserRole.admin, documento: '70123456'),
          ),
          throwsA(isA<AppFailure>()),
        );
      },
    );
  });

  group('restricciones de recontratación al corregir el documento', () {
    late FakeStaffRepository staff;
    late FakeRestrictionRepository restrictions;
    late StaffService service;

    RehireRestriction restriction(String doc, {bool activa = true}) =>
        RehireRestriction(
          documento: doc,
          activa: activa,
          revisarEn: '2027-01-01',
          establecidaPor: 's0',
        );

    setUp(() {
      staff = FakeStaffRepository();
      restrictions = FakeRestrictionRepository();
      service = StaffService(staff, restrictions);
    });

    test('un Admin no corrige un documento con restricción', () async {
      restrictions.restrictions['11111111'] = restriction('11111111');
      await expectLater(
        service.update(
          actorOf(UserRole.admin),
          memberOf('m1', documento: '11111111'),
          draftOf(documento: '70123456'),
        ),
        throwsA(
          isA<AppFailure>().having(
            (e) => e.message,
            'message',
            contains('Solo el Superadmin'),
          ),
        ),
      );
      expect(staff.updates, isEmpty);
    });

    test(
      'el Superadmin sí lo corrige (el repositorio traslada la restricción)',
      () async {
        restrictions.restrictions['11111111'] = restriction('11111111');
        await service.update(
          actorOf(UserRole.superadmin),
          memberOf('m1', documento: '11111111'),
          draftOf(documento: '70123456'),
        );
        expect(staff.updates, hasLength(1));
      },
    );

    test('no se duplica: el documento nuevo ya tiene restricción', () async {
      restrictions.restrictions['11111111'] = restriction('11111111');
      restrictions.restrictions['70123456'] = restriction('70123456');
      await expectLater(
        service.update(
          actorOf(UserRole.superadmin),
          memberOf('m1', documento: '11111111'),
          draftOf(documento: '70123456'),
        ),
        throwsA(isA<AppFailure>()),
      );
      expect(staff.updates, isEmpty);
    });

    test(
      'sin restricción en el documento anterior, un Admin corrige',
      () async {
        restrictions.restrictions['99999999'] = restriction('99999999');
        await service.update(
          actorOf(UserRole.admin),
          memberOf('m1', documento: '11111111'),
          draftOf(documento: '70123456'),
        );
        expect(staff.updates, hasLength(1));
      },
    );

    test('una restricción trasladada deja de estar vigente en el documento anterior', () {
      final old = RehireRestriction.fromMap('11111111', {
        'estado': 'activa',
        'establecidaPor': 's0',
        'revisarEn': '2027-01-01',
        'reemplazadaPor': '70123456',
      });
      final nueva = RehireRestriction.fromMap('70123456', {
        'estado': 'activa',
        'establecidaPor': 's1',
        'revisarEn': '2027-01-01',
        'migradaDesde': '11111111',
      });
      expect(old.activa, isFalse);
      expect(old.reemplazadaPor, '70123456');
      expect(nueva.activa, isTrue);
      expect(nueva.migradaDesde, '11111111');
    });

    test('las restricciones existentes (sin campos nuevos) no cambian', () {
      final r = RehireRestriction.fromMap('11111111', {
        'estado': 'activa',
        'establecidaPor': 's0',
        'revisarEn': '2027-01-01',
      });
      expect(r.activa, isTrue);
      expect(r.reemplazadaPor, isNull);
    });
  });
}
