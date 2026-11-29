import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/config/firestore_paths.dart';
import '../../../core/error/app_failure.dart';
import '../../audit/models/audit_entry.dart';
import '../../inventory/models/inventory_models.dart';
import '../../inventory/services/consumption_planner.dart';
import '../../tables/repositories/group_dissolution.dart';
import '../models/order_item.dart';
import '../models/restaurant_order.dart';
import 'order_repository.dart';
import '../../../core/l10n/current_l10n.dart';

class FirestoreOrderRepository implements OrderRepository {
  FirestoreOrderRepository(this._db, {String? Function()? currentUid})
    : _currentUid =
          currentUid ?? (() => FirebaseAuth.instance.currentUser?.uid);
  final FirebaseFirestore _db;

  /// Quien opera ahora: se guarda como autor de cada plato que agrega.
  final String? Function() _currentUid;
  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection(FirestorePaths.pedidos);
  @override
  Stream<List<RestaurantOrder>> watchOrders({String? waiterId}) {
    final Query<Map<String, dynamic>> query = waiterId == null
        ? _orders
        : _orders.where('meseroId', isEqualTo: waiterId);
    return query.snapshots().map(
      (s) => s.docs.map((d) => RestaurantOrder.fromMap(d.id, d.data())).toList()
        ..sort(
          (a, b) => (b.createdAt ?? DateTime(1970)).compareTo(
            a.createdAt ?? DateTime(1970),
          ),
        ),
    );
  }

  @override
  Stream<RestaurantOrder?> watchOrder(String id) => _orders
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? RestaurantOrder.fromMap(d.id, d.data()!) : null);
  @override
  Stream<List<OrderItem>> watchItems(String orderId) => _orders
      .doc(orderId)
      .collection('detalles')
      .snapshots()
      .map(
        (s) =>
            s.docs.map((d) => OrderItem.fromMap(d.id, d.data())).toList()
              ..sort((a, b) => a.name.compareTo(b.name)),
      );
  @override
  Future<String> openOrder(String tableId, String waiterId) async {
    // Un pedido vacío del mismo mesero en esta mesa se reutiliza: no se acumulan
    // pedidos vacíos ni puede reutilizarlo otro mesero.
    final mine = await _orders
        .where('mesaId', isEqualTo: tableId)
        .where('meseroId', isEqualTo: waiterId)
        .where('estado', isEqualTo: 'abierto')
        .get();
    for (final d in mine.docs) {
      if (d.data()['cantidadDetalles'] == 0) return d.id;
    }
    final order = _orders.doc();
    final table = _db.collection(FirestorePaths.mesas).doc(tableId);
    await _db.runTransaction((tx) async {
      final waiter = (await tx.get(
        _db.collection(FirestorePaths.usuarios).doc(waiterId),
      )).data();
      if (waiter == null) {
        throw AppFailure(currentL10n.msgOrderNoSeEncontroEl);
      }
      final data = (await tx.get(table)).data();
      if (data == null || data['activo'] != true) {
        throw AppFailure(currentL10n.msgOrderLaMesaNoEsta);
      }
      if (data['unidaA'] != null) {
        throw AppFailure(
          'La mesa $tableId está unida a la mesa ${data['unidaA']}: '
          'abre el pedido desde ahí.',
        );
      }
      if (data['pedidoActivo'] != null) {
        throw AppFailure(currentL10n.msgOrderOtroPedidoYaOcupa);
      }
      // Abrir el pedido NO ocupa la mesa: se ocupa al registrar el primer plato.
      tx.set(order, {
        'tipo': OrderKind.mesa.name,
        'mesaId': tableId,
        'meseroId': waiterId,
        'meseroNombre': waiter['nombre'],
        'estado': 'abierto',
        'creadoEn': FieldValue.serverTimestamp(),
        'actualizadoEn': FieldValue.serverTimestamp(),
        'revision': 0,
        'cantidadDetalles': 0,
        'detalleModificado': '',
      });
    });
    return order.id;
  }

  @override
  Future<String> openTakeaway(OrderKind kind, String userId) async {
    if (kind.hasTable) {
      throw AppFailure(currentL10n.msgOrderUnPedidoDeMesa);
    }
    final mine = await _orders
        .where('meseroId', isEqualTo: userId)
        .where('estado', isEqualTo: 'abierto')
        .where('tipo', isEqualTo: kind.name)
        .get();
    for (final d in mine.docs) {
      if (d.data()['cantidadDetalles'] == 0) return d.id;
    }
    final order = _orders.doc();
    await _db.runTransaction((tx) async {
      final user = (await tx.get(
        _db.collection(FirestorePaths.usuarios).doc(userId),
      )).data();
      if (user == null) {
        throw AppFailure(currentL10n.msgOrderNoSeEncontroEl);
      }
      // Sin mesa: no se lee ni se escribe ninguna mesa.
      tx.set(order, {
        'tipo': kind.name,
        'mesaId': '',
        'meseroId': userId,
        'meseroNombre': user['nombre'],
        'estado': 'abierto',
        'creadoEn': FieldValue.serverTimestamp(),
        'actualizadoEn': FieldValue.serverTimestamp(),
        'revision': 0,
        'cantidadDetalles': 0,
        'detalleModificado': '',
      });
    });
    return order.id;
  }

  @override
  Future<String> openTakeawayWithItem(
    OrderKind kind,
    String userId,
    String dishId,
    int quantity,
    String notes,
  ) async {
    if (kind.hasTable) {
      throw AppFailure(currentL10n.msgOrderUnPedidoDeMesa);
    }
    // Comprobaciones previas de solo lectura: si el plato no es válido no se crea
    // ningún pedido. La transacción del plato las repite de forma definitiva.
    final dish = (await _db.collection(FirestorePaths.carta).doc(dishId).get())
        .data();
    if (dish == null || dish['disponible'] != true) {
      throw AppFailure(currentL10n.msgOrderElPlatoYaNo);
    }
    final category =
        (await _db
                .collection(FirestorePaths.categorias)
                .doc(dish['categoriaId'] as String)
                .get())
            .data();
    if (category?['activo'] != true) {
      throw AppFailure(currentL10n.msgOrderLaCategoriaYaNo);
    }
    final id = await openTakeaway(kind, userId);
    await addItem(id, dishId, quantity, notes);
    return id;
  }

  /// Colaborar es una ESCRITURA que no lee el pedido: conocer su id no da acceso
  /// a él. Las reglas solo la aceptan si el pedido es de mesa, está abierto y es el
  /// que ocupa su mesa; una vez dentro, el colaborador ya puede leerlo.
  @override
  Future<void> collaborate(String orderId, String actorUid) async {
    final profile =
        (await _db.collection(FirestorePaths.usuarios).doc(actorUid).get())
            .data();
    if (profile == null) throw AppFailure(currentL10n.msgCashierNoSeEncontroTu);
    final name = profile['nombre'] as String;
    final audit = _db.collection(FirestorePaths.auditoria).doc();
    final batch = _db.batch()
      ..set(audit, {
        'accion': AuditAction.colaborarPedido,
        'actorUid': actorUid,
        'actorNombre': name,
        'objetivo': orderId,
        'campos': ['colaboradores'],
        'creadoEn': FieldValue.serverTimestamp(),
      })
      ..update(_orders.doc(orderId), {
        'colaboradores.$actorUid': name,
        'ultimaAuditoriaId': audit.id,
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
    try {
      await batch.commit();
    } on FirebaseException catch (e) {
      // Reintento tras un commit que sí se aplicó (red caída justo después):
      // si ya colabora, ahora puede leer el pedido y no hay nada que repetir.
      if (e.code == 'permission-denied' &&
          await _alreadyCollaborates(orderId, actorUid)) {
        return;
      }
      if (e.code == 'permission-denied' ||
          e.code == 'not-found' ||
          e.code == 'failed-precondition') {
        throw AppFailure(currentL10n.msgOrderNoPuedesColaborarEn);
      }
      rethrow;
    }
  }

  Future<bool> _alreadyCollaborates(String orderId, String actorUid) async {
    try {
      final order = (await _orders.doc(orderId).get()).data();
      return ((order?['colaboradores'] as Map?) ?? const {}).containsKey(
        actorUid,
      );
    } on FirebaseException {
      return false; // no puede leerlo: no colabora
    }
  }

  Future<void> _item(
    String orderId,
    String dishId, {
    int? quantity,
    String notes = '',
    bool create = false,
  }) => _db.runTransaction((tx) async {
    final orderRef = _orders.doc(orderId);
    final order = (await tx.get(orderRef)).data();
    if (order == null || order['estado'] != 'abierto') {
      throw AppFailure(currentL10n.msgOrderElPedidoYaNo);
    }
    // Los pedidos sin mesa (mesaId vacío) no leen ni escriben ninguna mesa.
    final tableId = order['mesaId'] as String;
    final tableRef = tableId.isEmpty
        ? null
        : _db.collection(FirestorePaths.mesas).doc(tableId);
    final table = tableRef == null ? null : (await tx.get(tableRef)).data();
    final linked = table?['pedidoActivo'];
    final itemRef = orderRef.collection('detalles').doc(dishId);
    final existing = (await tx.get(itemRef)).data();
    Map<String, dynamic>? data;
    if (create) {
      if ((order['cantidadDetalles'] as int) >= 50) {
        throw AppFailure(currentL10n.msgOrderMaximo50PlatosDiferentes);
      }
      if (existing != null) {
        throw AppFailure(currentL10n.msgOrderElPlatoYaEsta);
      }
      final dish = (await tx.get(
        _db.collection(FirestorePaths.carta).doc(dishId),
      )).data();
      if (dish == null || dish['disponible'] != true) {
        throw AppFailure(currentL10n.msgOrderElPlatoYaNo);
      }
      final category = (await tx.get(
        _db
            .collection(FirestorePaths.categorias)
            .doc(dish['categoriaId'] as String),
      )).data();
      if (category?['activo'] != true) {
        throw AppFailure(currentL10n.msgOrderLaCategoriaYaNo);
      }
      final actor = _currentUid();
      final profile = actor == null
          ? null
          : (await tx.get(_db.collection(FirestorePaths.usuarios).doc(actor)))
                .data();
      if (actor == null || profile == null) {
        throw AppFailure(currentL10n.msgCashierNoSeEncontroTu);
      }
      data = {
        'nombre': dish['nombre'],
        'precio': dish['precio'],
        'cantidad': quantity,
        'observaciones': notes,
        // Quién lo agregó y cuándo: es lo que distingue a los colaboradores.
        'agregadoPor': actor,
        'agregadoPorNombre': profile['nombre'],
        'agregadoEn': FieldValue.serverTimestamp(),
      };
    } else {
      if (existing == null) {
        throw AppFailure(currentL10n.msgOrderElProductoYaFue);
      }
      if (quantity != null) {
        data = {...existing, 'cantidad': quantity, 'observaciones': notes};
      }
    }
    final count =
        (order['cantidadDetalles'] as int) +
        (create ? 1 : (quantity == null ? -1 : 0));
    if (tableRef != null) {
      if (create && order['cantidadDetalles'] == 0) {
        // Primer plato: aquí se ocupa la mesa, si no la ocupa otro pedido.
        if (table == null || table['activo'] != true) {
          throw AppFailure(currentL10n.msgOrderLaMesaNoEsta);
        }
        if (table['unidaA'] != null) {
          throw AppFailure(
            'La mesa $tableId está unida a la mesa ${table['unidaA']}.',
          );
        }
        if (linked != null && linked != orderId) {
          throw AppFailure(currentL10n.msgOrderOtroPedidoYaOcupa);
        }
        if (linked == null) tx.update(tableRef, {'pedidoActivo': orderId});
      } else if (count == 0 && linked == orderId) {
        // Se retiró el último plato: la mesa vuelve a quedar libre.
        tx.update(tableRef, {'pedidoActivo': null});
      }
    }
    if (data == null) {
      tx.delete(itemRef);
    } else {
      tx.set(itemRef, data);
    }
    tx.update(orderRef, {
      'revision': (order['revision'] as int) + 1,
      'cantidadDetalles': count,
      'detalleModificado': dishId,
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  });
  @override
  Future<void> addItem(
    String orderId,
    String dishId,
    int quantity,
    String notes,
  ) => _item(orderId, dishId, quantity: quantity, notes: notes, create: true);
  @override
  Future<void> updateItem(
    String orderId,
    String dishId,
    int quantity,
    String notes,
  ) => _item(orderId, dishId, quantity: quantity, notes: notes);
  @override
  Future<void> removeItem(String orderId, String dishId) =>
      _item(orderId, dishId);
  @override
  Future<void> changeStatus(String orderId, OrderStatus status) {
    if (status != OrderStatus.registrado) {
      throw AppFailure(currentL10n.msgOrderTransicionDeEstadoNo);
    }
    return _close(orderId, status);
  }

  @override
  Future<void> cancelOrder(String orderId, String reason, String actorUid) =>
      _close(
        orderId,
        OrderStatus.cancelado,
        reason: reason,
        actorUid: actorUid,
      );

  @override
  Future<void> advanceKitchen(
    String orderId,
    KitchenStatus to,
    String actorUid, {
    String? forceReason,
  }) async {
    // Los platos de un pedido registrado ya no cambian (las reglas lo impiden),
    // así que se leen fuera de la transacción; recetas e insumos, dentro.
    final portions = <String, int>{};
    if (to == KitchenStatus.listo) {
      final items = await _orders.doc(orderId).collection('detalles').get();
      for (final d in items.docs) {
        portions[d.id] = d.data()['cantidad'] as int;
      }
    }
    return _db.runTransaction((tx) async {
      final ref = _orders.doc(orderId);
      final order = (await tx.get(ref)).data();
      if (order == null || order['estado'] != 'registrado') {
        throw AppFailure(currentL10n.msgOrderElPedidoNoEsta);
      }
      final from = KitchenStatus.values.byName(
        (order['estadoCocina'] as String?) ?? 'pendiente',
      );
      if (from.next != to) {
        throw AppFailure(currentL10n.msgOrderOtroUsuarioYaLo(from.label));
      }
      if (to == KitchenStatus.listo) {
        await _deductInventory(tx, orderId, portions, actorUid, forceReason);
      }
      tx.update(ref, {
        'estadoCocina': to.name,
        'revision': (order['revision'] as int) + 1,
        'actualizadoEn': FieldValue.serverTimestamp(),
        ...switch (to) {
          KitchenStatus.preparando => {
            'preparandoEn': FieldValue.serverTimestamp(),
            'cocinaPor': actorUid,
          },
          KitchenStatus.listo => {'listoEn': FieldValue.serverTimestamp()},
          KitchenStatus.entregado => {
            'entregadoEn': FieldValue.serverTimestamp(),
          },
          KitchenStatus.pendiente => const <String, dynamic>{},
        },
      });
    });
  }

  /// Fase 8B: descuenta del inventario lo que consume el pedido (receta × cantidad)
  /// dentro de la misma transacción que lo pasa a «Listo». Deja un documento de
  /// descuento con el id del pedido (de solo creación: un único descuento) y un
  /// movimiento «consumo» por insumo. Lanza si falta stock: no cambia nada.
  Future<void> _deductInventory(
    Transaction tx,
    String orderId,
    Map<String, int> portions,
    String actorUid,
    String? forceReason,
  ) async {
    final recipes = <String, Recipe?>{};
    for (final dish in portions.keys) {
      final data = (await tx.get(
        _db.collection(FirestorePaths.recetas).doc(dish),
      )).data();
      recipes[dish] = data == null ? null : Recipe.fromMap(dish, data);
    }
    final needs = ConsumptionPlanner.needs(portions, recipes);
    final supplies = <String, Supply?>{};
    for (final id in needs.keys) {
      final data = (await tx.get(
        _db.collection(FirestorePaths.insumos).doc(id),
      )).data();
      supplies[id] = data == null ? null : Supply.fromMap(id, data);
    }
    final profile = (await tx.get(
      _db.collection(FirestorePaths.usuarios).doc(actorUid),
    )).data();
    if (profile == null) throw AppFailure(currentL10n.msgCashierNoSeEncontroTu);
    final name = profile['nombre'] as String;
    final plan = ConsumptionPlanner.plan(
      needs: needs,
      supplies: supplies,
      dishesWithoutRecipe: ConsumptionPlanner.dishesWithoutRecipe(
        portions,
        recipes,
      ),
      // Con motivo (solo Admin/Superadmin; las reglas lo exigen) se descuenta lo
      // disponible en vez de rechazar.
      allowShortage: forceReason != null,
    );
    final forced = plan.shortages.isNotEmpty;
    final marker = _db
        .collection(FirestorePaths.descuentosInventario)
        .doc(orderId);
    if ((await tx.get(marker)).exists) {
      throw AppFailure(currentL10n.msgOrderEstePedidoYaDesconto);
    }
    tx.set(marker, {
      'insumos': plan.lines.length,
      'platosSinReceta': plan.dishesWithoutRecipe,
      'insumosOmitidos': plan.skippedSupplies,
      if (forced) 'forzado': true,
      'creadoPor': actorUid,
      'creadoPorNombre': name,
      'creadoEn': FieldValue.serverTimestamp(),
    });
    if (forced) {
      // Auditoría independiente de la excepción: motivo, faltantes, quién y cuándo.
      tx.set(
        _db.collection(FirestorePaths.excepcionesInventario).doc(orderId),
        {
          'motivo': forceReason,
          'faltantes': [for (final s in plan.shortages) s.toMap()],
          'creadoPor': actorUid,
          'creadoPorNombre': name,
          'creadoEn': FieldValue.serverTimestamp(),
        },
      );
    }
    for (var n = 0; n < plan.lines.length; n++) {
      final line = plan.lines[n];
      final move = _db
          .collection(FirestorePaths.movimientosInventario)
          .doc('${orderId}_$n');
      tx.set(move, {
        'insumoId': line.supply.id,
        'insumoNombre': line.supply.name,
        'tipo': MovementKind.consumo.name,
        'delta': -line.qty,
        'stockResultante': line.resulting,
        'motivo': '',
        'pedidoId': orderId,
        'linea': n,
        'creadoPor': actorUid,
        'creadoPorNombre': name,
        'creadoEn': FieldValue.serverTimestamp(),
      });
      tx.update(_db.collection(FirestorePaths.insumos).doc(line.supply.id), {
        'stock': line.resulting,
        'ultimoMovimiento': move.id,
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> _close(
    String orderId,
    OrderStatus status, {
    String? reason,
    String? actorUid,
  }) => _db.runTransaction((tx) async {
    final ref = _orders.doc(orderId);
    final order = (await tx.get(ref)).data();
    final cancelling = status == OrderStatus.cancelado;
    // Registrar: solo pedidos abiertos. Cancelar: cualquiera aún sin cobrar.
    final state = order?['estado'];
    final allowed = cancelling
        ? (state == 'abierto' || state == 'registrado')
        : state == 'abierto';
    if (order == null || !allowed) {
      throw AppFailure(
        state == 'pagado'
            ? 'El pedido ya fue cobrado y no se puede cancelar.'
            : 'El pedido ya no es editable.',
      );
    }
    if (status == OrderStatus.registrado && order['cantidadDetalles'] == 0) {
      throw AppFailure(currentL10n.msgOrderAgregaAlMenosUn);
    }
    final tableId = order['mesaId'] as String;
    final tableRef = tableId.isEmpty
        ? null
        : _db.collection(FirestorePaths.mesas).doc(tableId);
    final table = tableRef == null ? null : (await tx.get(tableRef)).data();
    final holdsTable = table?['pedidoActivo'] == orderId;
    if (!cancelling && tableRef != null && !holdsTable) {
      throw AppFailure(currentL10n.msgCashierLaMesaNoEsta);
    }
    // Si el pedido era de un grupo de mesas, cancelarlo también lo separa.
    final group = cancelling && holdsTable && actorUid != null
        ? await GroupDissolution.prepare(
            tx,
            _db,
            leaderId: tableId,
            leader: table,
            actorUid: actorUid,
            reason: 'cancelación',
          )
        : null;
    tx.update(ref, {
      'estado': status.name,
      'revision': (order['revision'] as int) + 1,
      'actualizadoEn': FieldValue.serverTimestamp(),
      if (status == OrderStatus.registrado) ...{
        'estadoCocina': KitchenStatus.pendiente.name,
        'registradoEn': FieldValue.serverTimestamp(),
      },
      if (status == OrderStatus.cancelado) ...{
        'motivoCancelacion': reason,
        'canceladoPor': actorUid,
      },
    });
    // Solo se libera la mesa si ESTE pedido la tiene: un pedido vacío que
    // nunca la ocupó no puede liberar la de otro pedido activo.
    if (cancelling && holdsTable && tableRef != null) {
      tx.update(tableRef, {'pedidoActivo': null, ...?group?.leaderFields});
      group?.apply(tx);
    }
  });
}
