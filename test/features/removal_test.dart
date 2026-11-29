import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/core/error/app_failure.dart';
import 'package:granja_azul/features/menu/models/dish.dart';
import 'package:granja_azul/features/menu/models/menu_category.dart';
import 'package:granja_azul/features/removal/models/removal_models.dart';
import 'package:granja_azul/features/removal/repositories/removal_repository.dart';
import 'package:granja_azul/features/removal/services/removal_service.dart';
import 'package:granja_azul/features/roles/models/user_role.dart';
import 'package:granja_azul/features/tables/models/restaurant_table.dart';
import 'package:granja_azul/features/users/models/app_user.dart';

class _FakeRepo implements RemovalRepository {
  bool references = false;
  final removed = <RemovalRequest>[];

  @override
  Future<bool> hasReferences(String c, String f, String v) async => references;

  @override
  Future<void> remove(AppUser actor, RemovalRequest request) async =>
      removed.add(request);
}

AppUser _user(UserRole role) => AppUser(
  uid: 'u',
  email: 'u@x.pe',
  nombre: 'Usuario',
  role: role,
  activo: true,
);

void main() {
  late _FakeRepo repo;
  late RecordRemovalService service;
  setUp(() {
    repo = _FakeRepo();
    service = RecordRemovalService(repo);
  });

  const category = MenuCategory(id: 'c1', name: 'Sopas');
  const dish = Dish(
    id: 'p1',
    name: 'Caldo',
    description: '',
    categoryId: 'c1',
    price: 10,
    imageUrl: '',
  );

  test('solo Admin y Superadmin pueden eliminar', () {
    expect(RecordRemovalService.canRemove(_user(UserRole.admin)), isTrue);
    expect(RecordRemovalService.canRemove(_user(UserRole.superadmin)), isTrue);
    for (final r in [UserRole.mesero, UserRole.cocina, UserRole.cajero]) {
      expect(RecordRemovalService.canRemove(_user(r)), isFalse);
    }
    expect(RecordRemovalService.canRemove(null), isFalse);
  });

  test('la capa de servicio rechaza a un rol sin permiso', () async {
    await expectLater(
      service.removeDish(_user(UserRole.mesero), dish),
      throwsA(isA<AppFailure>()),
    );
    expect(repo.removed, isEmpty);
  });

  test('un plato se elimina siempre de forma lógica', () async {
    final r = await service.removeDish(_user(UserRole.admin), dish);
    expect(r.logical, isTrue);
    expect(repo.removed.single.collection, 'carta');
  });

  test('categoría con platos activos no se elimina y dice cuántos', () async {
    await expectLater(
      service.removeCategory(_user(UserRole.admin), category, activeDishes: 3),
      throwsA(
        isA<AppFailure>().having((e) => e.message, 'mensaje', contains('3')),
      ),
    );
    expect(repo.removed, isEmpty);
  });

  test('categoría sin platos: física; con platos eliminados: lógica', () async {
    var r = await service.removeCategory(
      _user(UserRole.admin),
      category,
      activeDishes: 0,
    );
    expect(r.logical, isFalse);
    repo.references = true;
    r = await service.removeCategory(
      _user(UserRole.superadmin),
      category,
      activeDishes: 0,
    );
    expect(r.logical, isTrue);
  });

  test('una mesa ocupada o unida no se elimina', () async {
    const busy = RestaurantTable(
      id: '1',
      capacity: 4,
      active: true,
      activeOrderId: 'o1',
    );
    const joined = RestaurantTable(
      id: '2',
      capacity: 4,
      active: true,
      joinedTo: '3',
    );
    for (final t in [busy, joined]) {
      await expectLater(
        service.removeTable(_user(UserRole.admin), t),
        throwsA(isA<AppFailure>()),
      );
    }
    expect(repo.removed, isEmpty);
  });

  test('una mesa con historial se elimina de forma lógica', () async {
    const free = RestaurantTable(id: '5', capacity: 4, active: true);
    repo.references = true;
    expect(
      (await service.removeTable(_user(UserRole.admin), free)).logical,
      isTrue,
    );
    repo.references = false;
    expect(
      (await service.removeTable(_user(UserRole.admin), free)).logical,
      isFalse,
    );
  });
}
