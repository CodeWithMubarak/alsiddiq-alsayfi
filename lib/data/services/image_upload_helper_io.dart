import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'image_upload_codec.dart';
import 'image_upload_exception.dart';

final ImagePicker _picker = ImagePicker();

Future<String?> pickAndEncodeImagePlatform({
  int maxBase64Chars = ImageUploadCodec.defaultMaxBase64Chars,
}) async {
  // Pick original photo without forced resolution or quality loss.
  final XFile? picked = await _picker.pickImage(
    source: ImageSource.gallery,
  );

  if (picked == null) return null;

  final Uint8List rawBytes = await picked.readAsBytes();
  if (rawBytes.isEmpty) {
    throw const ImageUploadException('تعذر قراءة ملف الصورة المختار.');
  }

  final encoded = ImageUploadCodec.encodeBytesLosslessFirst(
    rawBytes,
    fileName: picked.name,
    explicitMime: picked.mimeType,
    maxBase64Chars: maxBase64Chars,
  );
  if (encoded != null) {
    return encoded;
  }

  throw const ImageUploadException(
    'صيغة الصورة غير مدعومة أو حجمها يتجاوز الحد المسموح حتى بعد الضغط الآمن.',
  );
}
