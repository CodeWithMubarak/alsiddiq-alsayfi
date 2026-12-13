import 'image_upload_helper_io.dart'
    if (dart.library.js_interop) 'image_upload_helper_web.dart' as impl;

export 'image_upload_exception.dart';

/// Picks an image directly from the user's phone gallery / studio or desktop
/// file picker, compresses it safely for Cloud Firestore documents, and returns
/// a `data:image/...;base64,...` URI (or `null` if the user cancelled).
class ImageUploadHelper {
  static Future<String?> pickAndEncodeImage({
    int maxBase64Chars = 220000,
  }) {
    return impl.pickAndEncodeImagePlatform(maxBase64Chars: maxBase64Chars);
  }
}
