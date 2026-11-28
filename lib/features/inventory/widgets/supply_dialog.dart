import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../../../core/widgets/form_kit.dart';
import '../../menu/services/dish_photo_compressor.dart';
import '../barcode/product_lookup.dart';
import '../controllers/inventory_providers.dart';
import '../models/inventory_models.dart';
import '../services/inventory_service.dart';
import 'inventory_dialogs.dart' show ActionDialog, showActionDialog;

/// Alta o edición de un insumo. En edición no cambia la unidad ni el stock.
/// Al crear se puede registrar a mano o leyendo el código de barras: el nombre
/// y la imagen sugeridos por Open Food Facts / UPCitemdb se pueden editar, y
/// nada se guarda hasta confirmar.
class SupplyDialog extends ConsumerStatefulWidget {
  const SupplyDialog({super.key, this.supply});
  final Supply? supply;
  @override
  ConsumerState<SupplyDialog> createState() => _SupplyDialogState();
}

class _SupplyDialogState extends ConsumerState<SupplyDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.supply?.name);
  late final _min = TextEditingController(
    text: widget.supply == null ? '' : Qty.format(widget.supply!.minStock),
  );
  late SupplyUnit _unit = widget.supply?.unit ?? SupplyUnit.kg;
  late bool _active = widget.supply?.active ?? true;

  // Código de barras y datos sugeridos (solo al crear).
  String? _code;
  ProductSource? _suggestion;
  String? _suggestedName;
  bool _looking = false;
  String? _notice;
  Supply? _duplicate;

  // Foto: [_photo] es el JPEG ya reducido que se guardará.
  Uint8List? _photo;
  String? _imageSource; // openfoodfacts | upcitemdb | camara | galeria
  bool _photoChanged = false;
  bool _photoLoading = false;

  bool get _creating => widget.supply == null;

  @override
  void initState() {
    super.initState();
    if (!_creating) _loadStoredPhoto();
  }

  Future<void> _loadStoredPhoto() async {
    setState(() => _photoLoading = true);
    try {
      final stored = await ref
          .read(inventoryRepositoryProvider)
          .fetchSupplyPhoto(widget.supply!.id);
      if (mounted && !_photoChanged) setState(() => _photo = stored);
    } catch (_) {
      // Sin conexión: la foto se podrá cambiar, pero no se muestra la actual.
    } finally {
      if (mounted) setState(() => _photoLoading = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _min.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final code = await ref.read(barcodeReaderProvider)(context);
    if (code != null && mounted) await _applyCode(code);
  }

  Supply? _supplyWithCode(String code) {
    final all = ref.read(suppliesProvider).value ?? const <Supply>[];
    for (final s in all) {
      if (s.barcode == code) return s;
    }
    return null;
  }

  /// Procesa un código ya leído: duplicado, o nombre e imagen sugeridos.
  Future<void> _applyCode(String code) async {
    setState(() {
      _code = code;
      _duplicate = null;
      _notice = null;
      _suggestion = null;
      _looking = true;
    });
    // 1) Duplicado: primero en la lista local (funciona sin conexión) y luego
    //    en el índice de códigos de Firestore.
    var existing = _supplyWithCode(code);
    if (existing == null) {
      try {
        final id = await ref
            .read(inventoryRepositoryProvider)
            .supplyIdForBarcode(code);
        if (id != null) {
          final all = ref.read(suppliesProvider).value ?? const <Supply>[];
          existing = all.where((s) => s.id == id).firstOrNull;
        }
      } catch (_) {
        // Sin conexión: se valida otra vez al guardar (las reglas lo exigen).
      }
    }
    if (!mounted) return;
    if (existing != null) {
      setState(() {
        _duplicate = existing;
        _looking = false;
      });
      return;
    }
    // 2) Nombre e imagen sugeridos (solo eso se toma de las bases de datos).
    final result = await ref.read(productLookupServiceProvider).lookup(code);
    if (!mounted) return;
    final product = result.product;
    if (product == null) {
      setState(() {
        _looking = false;
        _notice = result.message;
      });
      return;
    }
    _name.text = product.name;
    setState(() {
      _suggestion = product.source;
      _suggestedName = product.name;
    });
    final url = product.imageUrl;
    if (url == null) {
      setState(() {
        _looking = false;
        _notice =
            'El producto no tiene imagen. Puedes tomar una foto o '
            'guardarlo sin ella.';
      });
      return;
    }
    final image = await ref.read(productImageServiceProvider).fetch(url);
    if (!mounted) return;
    setState(() {
      _looking = false;
      if (image != null) {
        _photo = image;
        _imageSource = product.source.value;
        _photoChanged = true;
      } else {
        _notice =
            'La imagen encontrada no está disponible. Puedes tomar una '
            'foto o guardarlo sin ella.';
      }
    });
  }

  void _clearCode() => setState(() {
    _code = null;
    _suggestion = null;
    _suggestedName = null;
    _duplicate = null;
    _notice = null;
    if (_imageSource == 'openfoodfacts' || _imageSource == 'upcitemdb') {
      _photo = null;
      _imageSource = null;
    }
  });

  Future<void> _pickPhoto({required bool camera}) async {
    try {
      final raw = await ref
          .read(productPhotoPickerProvider)
          .pick(camera: camera);
      if (raw == null) return;
      final jpeg = DishPhotoCompressor.fit(raw);
      if (!mounted) return;
      setState(() {
        _photo = jpeg;
        _imageSource = camera ? 'camara' : 'galeria';
        _photoChanged = true;
        _notice = null;
      });
    } on AppFailure catch (e) {
      if (mounted) setState(() => _notice = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _notice = 'No se pudo obtener la foto. Inténtalo de nuevo.',
        );
      }
    }
  }

  void _removePhoto() => setState(() {
    _photo = null;
    _imageSource = null;
    _photoChanged = true;
  });

  Future<void> _save() async {
    final service = ref.read(inventoryServiceProvider);
    final min = Qty.parse(_min.text)!;
    final supply = widget.supply;
    if (supply == null) {
      final code = _code;
      final fromService =
          _suggestion != null && _name.text.trim() == _suggestedName;
      await service.createSupply(
        _name.text,
        _unit,
        min,
        barcode: code == null
            ? null
            : SupplyBarcodeData(
                code: code,
                nameSource: fromService ? _suggestion!.value : 'manual',
                imageSource: _photo == null ? null : _imageSource,
              ),
        photo: _photo,
      );
    } else {
      await service.editSupply(
        supply,
        name: _name.text,
        minStock: min,
        active: _active,
      );
      if (_photoChanged) {
        final repo = ref.read(inventoryRepositoryProvider);
        if (_photo == null) {
          await repo.removeSupplyPhoto(supply.id);
        } else {
          await repo.saveSupplyPhoto(supply.id, _photo!);
        }
        ref.invalidate(supplyPhotoProvider(supply.id));
      }
    }
  }

  void _openDuplicate() {
    final dup = _duplicate!;
    final navigator = Navigator.of(context);
    navigator.pop(false);
    showActionDialog(navigator.context, SupplyDialog(supply: dup));
  }

  Widget _barcodeSection(BuildContext context) {
    final muted = TextStyle(color: AppColors.inkMuted, fontSize: 12.5);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.blueMist,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const ValueKey('scan-barcode'),
              onPressed: _looking ? null : _scan,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Escanear código de barras'),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'O registra el insumo manualmente con el formulario de abajo.',
            style: muted,
          ),
          if (_code != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  key: const ValueKey('barcode-chip'),
                  avatar: const Icon(Icons.qr_code, size: 18),
                  label: Text(_code!),
                  onDeleted: _looking ? null : _clearCode,
                ),
                if (_looking) ...[
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  Text('Buscando producto…', style: muted),
                ],
              ],
            ),
          ],
          if (_suggestion != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Nombre${_imageSource == _suggestion!.value ? ' e imagen' : ''}'
                ' sugeridos por ${_suggestion!.label}'
                '${_suggestion == ProductSource.openFoodFacts ? ' (imagen CC BY-SA)' : ''}. '
                'Revísalos antes de guardar.',
                key: const ValueKey('source-note'),
                style: muted,
              ),
            ),
          if (_notice != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _notice!,
                key: const ValueKey('lookup-notice'),
                style: TextStyle(color: AppColors.warnFg, fontSize: 12.5),
              ),
            ),
          if (_duplicate != null)
            Container(
              key: const ValueKey('duplicate-card'),
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warnBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Este código ya está registrado: ${_duplicate!.name} '
                      '(${_duplicate!.stockLabel}).',
                      style: TextStyle(color: AppColors.warnFg),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('open-duplicate'),
                    onPressed: _openDuplicate,
                    child: const Text('Abrir'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _photoSection(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Foto (opcional)', style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            key: const ValueKey('photo-preview'),
            width: 96,
            height: 96,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.blueSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.line),
            ),
            child: _photoLoading
                ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                : _photo != null
                ? Image.memory(
                    _photo!,
                    key: const ValueKey('photo-image'),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        Icon(Icons.broken_image, color: AppColors.blue),
                  )
                : Icon(Icons.inventory_2_outlined, color: AppColors.blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('photo-camera'),
                  onPressed: () => _pickPhoto(camera: true),
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: const Text('Cámara'),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('photo-gallery'),
                  onPressed: () => _pickPhoto(camera: false),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Galería'),
                ),
                if (_photo != null)
                  TextButton(
                    key: const ValueKey('photo-remove'),
                    onPressed: _removePhoto,
                    child: const Text('Quitar'),
                  ),
              ],
            ),
          ),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => ActionDialog(
    title: _creating ? 'Nuevo insumo' : 'Editar insumo',
    validate: () {
      if (_looking || _duplicate != null) return false;
      return _form.currentState!.validate();
    },
    onSubmit: _save,
    content: Form(
      key: _form,
      child: FieldColumn(
        children: [
          if (_creating) _barcodeSection(context),
          TextFormField(
            controller: _name,
            autofocus: true,
            maxLength: 60,
            decoration: const InputDecoration(labelText: 'Nombre'),
            validator: (v) => InventoryValidation.name(v),
          ),
          AppDropdown<SupplyUnit>(
            initialValue: _unit,
            decoration: const InputDecoration(labelText: 'Unidad'),
            items: [
              for (final u in SupplyUnit.values)
                DropdownMenuItem(value: u, child: Text(u.label)),
            ],
            onChanged: _creating ? (u) => setState(() => _unit = u!) : null,
          ),
          TextFormField(
            controller: _min,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Stock mínimo (${_unit.label})',
            ),
            validator: (v) => Qty.validate(v, allowZero: true),
          ),
          _photoSection(context),
          if (!_creating)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Activo'),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
        ],
      ),
    ),
  );
}
