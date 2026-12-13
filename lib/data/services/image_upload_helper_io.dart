import 'dart:convert';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'image_upload_exception.dart';

final ImagePicker _picker = ImagePicker();

Future<String?> pickAndEncodeImagePlatform({
  int maxBase64Chars = 220000,
}) async {
  final XFile? picked = await _picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 1000,
    maxHeight: 1000,
    imageQuality: 84,
  );

  if (picked == null) return null;

  final Uint8List rawBytes = await picked.readAsBytes();
  if (rawBytes.isEmpty) {
    throw const ImageUploadException('تعذر قراءة ملف الصورة المختار.');
  }

  final lowerName = picked.name.toLowerCase();
  final isPng = lowerName.endsWith('.png') || _hasPngSignature(rawBytes);

  final directUri =
      'data:${isPng ? 'image/png' : 'image/jpeg'};base64,${base64Encode(rawBytes)}';
  if (directUri.length <= maxBase64Chars) {
    return directUri;
  }

  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) {
    throw const ImageUploadException(
      'صيغة الصورة غير مدعومة أو حجمها كبير جداً، يرجى اختيار صورة JPG أو PNG.',
    );
  }

  if (isPng && decoded.hasAlpha) {
    for (final maxDim in [800, 620, 480]) {
      final resized = _resizeIfNeeded(decoded, maxDimension: maxDim);
      final pngBytes = Uint8List.fromList(img.encodePng(resized, level: 7));
      final pngUri = 'data:image/png;base64,${base64Encode(pngBytes)}';
      if (pngUri.length <= maxBase64Chars) {
        return pngUri;
      }
    }
  }

  for (final step in [
    (dim: 900, quality: 82),
    (dim: 760, quality: 74),
    (dim: 620, quality: 66),
    (dim: 480, quality: 58),
  ]) {
    final resized = _resizeIfNeeded(decoded, maxDimension: step.dim);
    final jpgBytes =
        Uint8List.fromList(img.encodeJpg(resized, quality: step.quality));
    final jpgUri = 'data:image/jpeg;base64,${base64Encode(jpgBytes)}';
    if (jpgUri.length <= maxBase64Chars) {
      return jpgUri;
    }
  }

  throw const ImageUploadException(
    'حجم الصورة كبير جداً بعد الضغط، يرجى اختيار صورة أصغر.',
  );
}

img.Image _resizeIfNeeded(img.Image source, {required int maxDimension}) {
  if (source.width <= maxDimension && source.height <= maxDimension) {
    return source;
  }
  if (source.width >= source.height) {
    return img.copyResize(source, width: maxDimension);
  }
  return img.copyResize(source, height: maxDimension);
}

bool _hasPngSignature(Uint8List bytes) {
  if (bytes.length < 8) return false;
  return bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47;
}
