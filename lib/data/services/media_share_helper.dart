import 'media_share_helper_io.dart'
    if (dart.library.js_interop) 'media_share_helper_web.dart' as impl;

/// Optional Web Share API helper to share an image file together with the
/// inquiry text on supporting mobile browsers, falling back cleanly when unavailable.
class MediaShareHelper {
  static bool supportsFileShare() => impl.supportsFileSharePlatform();

  static Future<bool> shareImageWithText({
    required String imageUrl,
    required String text,
    required String title,
    required String fallbackFileName,
  }) {
    return impl.shareImageWithTextPlatform(
      imageUrl: imageUrl,
      text: text,
      title: title,
      fallbackFileName: fallbackFileName,
    );
  }
}
