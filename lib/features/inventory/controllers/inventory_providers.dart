import 'dart:typed_data';

import '../../../core/paging/paging.dart';

import 'package:flutter/material.dart' show MaterialPageRoute;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../barcode/barcode_scan_page.dart';
import '../barcode/product_image.dart';
import '../barcode/product_lookup.dart';
import '../models/inventory_models.dart';
import '../repositories/inventory_repository.dart';
import '../services/inventory_service.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => throw UnimplementedError('inventoryRepositoryProvider sin override'),
);
final inventoryServiceProvider = Provider<InventoryService>(
  (ref) => InventoryService(ref.watch(inventoryRepositoryProvider)),
);

final suppliesProvider = StreamProvider.autoDispose<List<Supply>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchSupplies(),
  retry: (_, _) => null,
);
final stockMovementsProvider = StreamProvider.autoDispose<List<StockMovement>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchMovements(),
  retry: (_, _) => null,
);
final suppliersProvider = StreamProvider.autoDispose<List<Supplier>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchSuppliers(),
  retry: (_, _) => null,
);
final purchasesProvider = StreamProvider.autoDispose<List<Purchase>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchPurchases(),
  retry: (_, _) => null,
);

/// Costos de insumos. Solo Admin y Superadmin pueden leerlos: las pantallas de
/// Cocina NUNCA deben observar este proveedor.
final supplyCostsProvider = StreamProvider.autoDispose<Map<String, int>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchSupplyCosts(),
  retry: (_, _) => null,
);
final recipesProvider = StreamProvider.autoDispose<List<Recipe>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchRecipes(),
  retry: (_, _) => null,
);

/// Consulta de productos por código de barras (Open Food Facts, luego
/// UPCitemdb). Las pruebas lo sustituyen.
final productLookupServiceProvider = Provider<ProductLookupService>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return ProductLookupService(
    primary: OpenFoodFactsClient(client),
    secondary: UpcItemDbClient(client),
  );
});

final productImageServiceProvider = Provider<ProductImageService>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return ProductImageService(client);
});

final productPhotoPickerProvider = Provider<ProductPhotoPicker>(
  (ref) => ImagePickerProductPhotoPicker(),
);

/// Foto de un insumo (se pide solo al mostrarla).
final supplyPhotoProvider = FutureProvider.autoDispose
    .family<Uint8List?, String>(
      (ref, id) => ref.watch(inventoryRepositoryProvider).fetchSupplyPhoto(id),
    );

/// Abre el lector de códigos de barras y devuelve el código, o `null` si se
/// cancela. Las pruebas lo sustituyen (la cámara no existe en ellas).
typedef BarcodeReader = Future<String?> Function(BuildContext context);

final barcodeReaderProvider = Provider<BarcodeReader>(
  (ref) =>
      (context) => Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const BarcodeScanPage()),
      ),
);

/// Búsqueda, filtro (con/sin receta) y página de la pestaña Recetas. Se
/// conserva al editar una receta y al cambiar de pestaña.
final recipesQueryProvider = NotifierProvider<ListQueryController, ListQuery>(
  ListQueryController.new,
);

/// Valores del filtro de [recipesQueryProvider] (null = todas).
const recipeFilterWith = 'con';
const recipeFilterWithout = 'sin';
