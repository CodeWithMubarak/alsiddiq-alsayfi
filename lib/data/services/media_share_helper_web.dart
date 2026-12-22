import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;
import 'image_upload_codec.dart';

bool supportsFileSharePlatform() {
  try {
    final nav = web.window.navigator;
    final sample = web.File(
      <web.BlobPart>[Uint8List(1).toJS].toJS,
      'sample.jpg',
      web.FilePropertyBag(type: 'image/jpeg'),
    );
    return nav.canShare(web.ShareData(files: <web.File>[sample].toJS));
  } catch (_) {
    return false;
  }
}

Future<bool> shareImageWithTextPlatform({
  required String imageUrl,
  required String text,
  required String title,
  required String fallbackFileName,
}) async {
  try {
    if (!supportsFileSharePlatform()) return false;

    Uint8List? bytes;
    String mime = 'image/jpeg';

    final clean = imageUrl.trim();
    if (clean.startsWith('data:image')) {
      final comma = clean.indexOf(',');
      if (comma != -1) {
        bytes = base64Decode(clean.substring(comma + 1));
        mime = ImageUploadCodec.detectMimeType(bytes, fileName: fallbackFileName);
      }
    } else if (clean.startsWith('http://') || clean.startsWith('https://')) {
      final resp = await web.window.fetch(clean.toJS).toDart;
      if (resp.ok) {
        final ab = await resp.arrayBuffer().toDart;
        bytes = ab.toDart.asUint8List();
        mime = ImageUploadCodec.detectMimeType(bytes, fileName: fallbackFileName);
      }
    }

    if (bytes == null || bytes.isEmpty) return false;

    final ext = mime == 'image/png' ? 'png' : 'jpg';
    final fileName = fallbackFileName.endsWith('.$ext')
        ? fallbackFileName
        : '$fallbackFileName.$ext';
    final file = web.File(
      <web.BlobPart>[bytes.toJS].toJS,
      fileName,
      web.FilePropertyBag(type: mime),
    );
    final shareData = web.ShareData(
      title: title,
      text: text,
      files: <web.File>[file].toJS,
    );
    if (!web.window.navigator.canShare(shareData)) return false;
    await web.window.navigator.share(shareData).toDart;
    return true;
  } catch (_) {
    return false;
  }
}
