import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/core/error/app_failure.dart';
import 'package:granja_azul/features/auth/controllers/auth_providers.dart';
import 'package:granja_azul/features/auth/models/session_state.dart';
import 'package:granja_azul/features/inventory/controllers/inventory_actions.dart';
import 'package:granja_azul/features/inventory/controllers/inventory_providers.dart';
import 'package:granja_azul/features/reservations/controllers/reservation_actions.dart';
import 'package:granja_azul/features/reservations/controllers/reservation_providers.dart';
import 'package:granja_azul/features/reservations/models/reservation.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';

import '../support/fakes.dart';
import 'inventory_test.dart';
import 'reservations_test.dart';

ProviderContainer _container(
  SessionState session,
  FakeInventoryRepository inventory,
  FakeReservationRepository reservations,
) {
  final c = ProviderContainer(
    overrides: [
      inventoryRepositoryProvider.overrideWithValue(inventory),
      reservationRepositoryProvider.overrideWithValue(reservations),
      sessionProvider.overrideWith((ref) => Stream.value(session)),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  late FakeInventoryRepository inventory;
  late FakeReservationRepository reservations;

  setUp(() {
    inventory = FakeInventoryRepository();
    reservations = FakeReservationRepository();
  });

  group('ViewModels de acciones', () {
    test(
      'sin sesión activa, comprar y guardar recetas falla con aviso',
      () async {
        final c = _container(const Unauthenticated(), inventory, reservations);
        c.listen(sessionProvider, (_, _) {});
        await c.read(sessionProvider.future);
        final actions = c.read(inventoryActionsProvider);

        await expectLater(
          actions.createPurchase(null, const []),
          throwsA(isA<AppFailure>()),
        );
        await expectLater(
          actions.saveRecipe('d1', const []),
          throwsA(isA<AppFailure>()),
        );
      },
    );

    test(
      'al editar un insumo con foto nueva la guarda, y sin foto la quita',
      () async {
        final c = _container(
          Authenticated(buildUser(uid: 'a1', role: UserRole.admin)),
          inventory,
          reservations,
        );
        c.listen(sessionProvider, (_, _) {});
        await c.read(sessionProvider.future);
        final actions = c.read(inventoryActionsProvider);
        final s = supply();

        await actions.editSupply(
          s,
          name: 'Arroz',
          minStock: 1000,
          active: true,
          photoChanged: true,
          photo: Uint8List.fromList([1, 2, 3]),
        );
        expect(inventory.photoSaves[s.id], Uint8List.fromList([1, 2, 3]));

        await actions.editSupply(
          s,
          name: 'Arroz',
          minStock: 1000,
          active: true,
          photoChanged: true,
        );
        expect(inventory.photoSaves[s.id], isNull);
        expect(inventory.photoSaves.containsKey(s.id), isTrue);
      },
    );

    test('sin cambio de foto no toca la foto del insumo', () async {
      final c = _container(
        Authenticated(buildUser(uid: 'a1', role: UserRole.admin)),
        inventory,
        reservations,
      );
      c.listen(sessionProvider, (_, _) {});
      await c.read(sessionProvider.future);
      final s = supply();

      await c
          .read(inventoryActionsProvider)
          .editSupply(s, name: 'Arroz', minStock: 1000, active: true);
      expect(inventory.photoSaves, isEmpty);
    });

    test('sin sesión activa no se guarda ninguna reservación', () async {
      final c = _container(const Unauthenticated(), inventory, reservations);
      c.listen(sessionProvider, (_, _) {});
      await c.read(sessionProvider.future);

      await expectLater(
        c
            .read(reservationActionsProvider)
            .save(
              ReservationDraft(
                tableId: 'm1',
                customer: 'Ana',
                phone: '999999999',
                partySize: 2,
                at: DateTime.now().add(const Duration(days: 1)),
                notes: '',
              ),
            ),
        throwsA(isA<AppFailure>()),
      );
      expect(reservations.calls, isEmpty);
    });
  });
}
