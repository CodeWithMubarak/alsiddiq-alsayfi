import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;
import 'image_upload_codec.dart';
import 'image_upload_exception.dart';

/// Fast, lossless-first browser image picker for Flutter Web.
/// Reads original bytes cleanly first and only downscales if strictly
/// required to fit [maxBase64Chars].
Future<String?> pickAndEncodeImagePlatform({
  int maxBase64Chars = ImageUploadCodec.defaultMaxBase64Chars,
}) async {
  final web.HTMLInputElement input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*'
    ..style.position = 'fixed'
    ..style.left = '-9999px'
    ..style.top = '0'
    ..style.opacity = '0'
    ..style.width = '1px'
    ..style.height = '1px';

  web.document.body?.append(input);

  final completer = Completer<web.File?>();
  bool settled = false;
  JSFunction? focusListener;

  void finish(web.File? file) {
    if (settled) return;
    settled = true;
    if (focusListener != null) {
      web.window.removeEventListener('focus', focusListener);
      focusListener = null;
    }
    input.remove();
    if (!completer.isCompleted) {
      completer.complete(file);
    }
  }

  input.onchange = (web.Event _) {
    final files = input.files;
    final web.File? selected =
        (files != null && files.length > 0) ? files.item(0) : null;
    finish(selected);
  }.toJS;

  input.oncancel = (web.Event _) {
    finish(null);
  }.toJS;

  // Fallback for mobile browsers/WebViews where input.oncancel does not fire.
  final openedAt = DateTime.now();
  focusListener = ((web.Event _) {
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (settled) return;
      if (DateTime.now().difference(openedAt).inMilliseconds < 400) return;
      final files = input.files;
      if (files == null || files.length == 0) {
        finish(null);
      }
    });
  }).toJS;
  web.window.addEventListener('focus', focusListener);

  // Trigger picker synchronously inside user tap gesture.
  input.click();

  final web.File? pickedFile = await completer.future;
  if (pickedFile == null) return null;

  return _encodeWebFileLosslessFirst(pickedFile, maxBase64Chars: maxBase64Chars);
}

Future<String> _encodeWebFileLosslessFirst(
  web.File file, {
  required int maxBase64Chars,
}) async {
  Uint8List? rawBytes;
  try {
    rawBytes = await _readFileBytes(file);
    final untouched = ImageUploadCodec.tryEncodeUntouchedOriginal(
      rawBytes,
      fileName: file.name,
      explicitMime: file.type,
      maxBase64Chars: maxBase64Chars,
    );
    if (untouched != null) {
      return untouched;
    }
  } catch (_) {
    // Continue to browser canvas decode path if direct read fails
  }

  final objectUrl = web.URL.createObjectURL(file);
  try {
    final imageElement = await _loadImageElement(objectUrl);
    final isPng = file.type.toLowerCase() == 'image/png' ||
        file.name.toLowerCase().endsWith('.png');

    if (isPng) {
      for (final maxDim in [2400, 1920, 1440, 1080, 820]) {
        final pngCanvas = _drawToCanvas(
          imageElement,
          maxDimension: maxDim,
          fillWhiteBackground: false,
        );
        final pngUrl = pngCanvas.toDataURL('image/png');
        if (pngUrl.startsWith('data:image/png') &&
            pngUrl.length <= maxBase64Chars) {
          return pngUrl;
        }
      }

      // Preserve alpha transparency via WebP before ever falling back to opaque JPEG.
      for (final step in const [
        (dim: 1600, quality: 0.92),
        (dim: 1200, quality: 0.88),
        (dim: 960, quality: 0.84),
        (dim: 820, quality: 0.78),
      ]) {
        final webpCanvas = _drawToCanvas(
          imageElement,
          maxDimension: step.dim,
          fillWhiteBackground: false,
        );
        final webpUrl = webpCanvas.toDataURL('image/webp', step.quality.toJS);
        if (webpUrl.startsWith('data:image/webp') &&
            webpUrl.length <= maxBase64Chars) {
          return webpUrl;
        }
      }
    }

    for (final step in const [
      (dim: 2400, quality: 0.94),
      (dim: 2048, quality: 0.92),
      (dim: 1600, quality: 0.90),
      (dim: 1280, quality: 0.86),
      (dim: 1080, quality: 0.82),
      (dim: 860, quality: 0.76),
      (dim: 680, quality: 0.68),
    ]) {
      final canvas = _drawToCanvas(
        imageElement,
        maxDimension: step.dim,
        fillWhiteBackground: true,
      );
      final jpgUrl = canvas.toDataURL('image/jpeg', step.quality.toJS);
      if (jpgUrl.startsWith('data:image/') &&
          jpgUrl.length <= maxBase64Chars) {
        return jpgUrl;
      }
    }

    throw const ImageUploadException(
      'حجم الصورة يتجاوز الحد المسموح بعد الضغط الآمن، يرجى اختيار صورة أصغر.',
    );
  } catch (e) {
    if (e is ImageUploadException) rethrow;
    final bytes = rawBytes ?? await _readFileBytes(file);
    final fallback = ImageUploadCodec.encodeBytesLosslessFirst(
      bytes,
      fileName: file.name,
      explicitMime: file.type,
      maxBase64Chars: maxBase64Chars,
    );
    if (fallback != null) return fallback;
    throw const ImageUploadException(
      'صيغة هذه الصورة غير مدعومة، يرجى اختيار صورة JPG أو PNG أو WebP.',
    );
  } finally {
    web.URL.revokeObjectURL(objectUrl);
  }
}

Future<web.HTMLImageElement> _loadImageElement(String url) {
  final completer = Completer<web.HTMLImageElement>();
  final imgEl = web.HTMLImageElement();
  imgEl.onLoad.listen((_) {
    if (!completer.isCompleted) {
      completer.complete(imgEl);
    }
  });
  imgEl.onError.listen((_) {
    if (!completer.isCompleted) {
      completer.completeError(
        const ImageUploadException(
          'تعذر فك ترميز الصورة في المتصفح.',
        ),
      );
    }
  });
  imgEl.src = url;
  return completer.future;
}

web.HTMLCanvasElement _drawToCanvas(
  web.HTMLImageElement source, {
  required int maxDimension,
  required bool fillWhiteBackground,
}) {
  final int origW = source.naturalWidth > 0 ? source.naturalWidth : source.width;
  final int origH =
      source.naturalHeight > 0 ? source.naturalHeight : source.height;

  if (origW <= 0 || origH <= 0) {
    throw const ImageUploadException('الصورة المختارة فارغة أو تالفة.');
  }

  int targetW = origW;
  int targetH = origH;
  // Never upscale low-resolution images.
  if (origW > maxDimension || origH > maxDimension) {
    if (origW >= origH) {
      targetW = maxDimension;
      targetH = ((origH * maxDimension) / origW).round().clamp(1, maxDimension);
    } else {
      targetH = maxDimension;
      targetW = ((origW * maxDimension) / origH).round().clamp(1, maxDimension);
    }
  }

  final canvas = web.HTMLCanvasElement()
    ..width = targetW
    ..height = targetH;
  final ctx = canvas.context2D;
  ctx.imageSmoothingEnabled = true;
  ctx.imageSmoothingQuality = 'high';
  if (fillWhiteBackground) {
    ctx.fillStyle = '#FFFFFF'.toJS;
    ctx.fillRect(0, 0, targetW.toDouble(), targetH.toDouble());
  }
  ctx.drawImage(source, 0, 0, targetW.toDouble(), targetH.toDouble());
  return canvas;
}

Future<Uint8List> _readFileBytes(web.File file) async {
  final completer = Completer<Uint8List>();
  final reader = web.FileReader();
  reader.onloadend = (web.Event _) {
    final result = reader.result;
    if (result != null) {
      final buffer = (result as JSArrayBuffer).toDart;
      completer.complete(buffer.asUint8List());
    } else {
      completer.completeError(
        const ImageUploadException('تعذر قراءة بيانات الصورة من الجهاز.'),
      );
    }
  }.toJS;
  reader.onerror = (web.Event _) {
    if (!completer.isCompleted) {
      completer.completeError(
        const ImageUploadException('فشل الوصول إلى ملف الصورة.'),
      );
    }
  }.toJS;
  reader.readAsArrayBuffer(file);

  final Uint8List rawBytes = await completer.future;
  if (rawBytes.isEmpty) {
    throw const ImageUploadException('الصورة المختارة فارغة.');
  }
  return rawBytes;
}
