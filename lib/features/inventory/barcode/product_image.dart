import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/error/app_failure.dart';
import '../../menu/services/dish_photo_compressor.dart';
import 'product_lookup.dart';

/// Descarga la imagen de un producto una sola vez y la deja lista para
/// guardarse: comprueba que sea accesible y que sea una imagen válida, y la
/// reduce a un JPEG que cabe en Firestore (≤ 100 KB, igual que las fotos de la
/// carta). Así la app no depende de enlaces externos que luego se rompan.
class ProductImageService {
  ProductImageService(this._http);

  final http.Client _http;

  static const maxDownloadBytes = 5 * 1024 * 1024;
  static const _timeout = Duration(seconds: 15);

  /// JPEG reducido, o `null` si la imagen no se puede usar (inaccesible, no
  /// es imagen, demasiado grande o ilegible). Nunca lanza.
  Future<Uint8List?> fetch(String url) async {
    try {
      final uri = Uri.parse(url);
      if (uri.scheme != 'https') return null;
      final response = await _http
          .get(uri, headers: {'User-Agent': lookupUserAgent})
          .timeout(_timeout);
      final type = response.headers['content-type'] ?? '';
      if (response.statusCode != 200 ||
          !type.startsWith('image/') ||
          response.bodyBytes.isEmpty ||
          response.bodyBytes.length > maxDownloadBytes) {
        return null;
      }
      return DishPhotoCompressor.fit(response.bodyBytes);
    } on AppFailure {
      return null;
    } catch (_) {
      return null;
    }
  }
}

/// Foto tomada con la cámara o elegida de la galería. Interfaz propia para
/// poder sustituirla en las pruebas.
abstract interface class ProductPhotoPicker {
  /// Bytes de la foto, o `null` si se canceló.
  Future<Uint8List?> pick({required bool camera});
}

class ImagePickerProductPhotoPicker implements ProductPhotoPicker {
  ImagePickerProductPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick({required bool camera}) async {
    final file = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    return file?.readAsBytes();
  }
}
