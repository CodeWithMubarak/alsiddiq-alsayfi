import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:web/web.dart' as web;
import 'image_upload_exception.dart';

/// Fast, browser-native image picker and canvas compressor for Flutter Web.
/// Avoids slow/buggy plugin canvas callbacks on mobile Safari, Android Chrome,
/// and handles cancel/focus recovery cleanly across browsers.
Future<String?> pickAndEncodeImagePlatform({
  int maxBase64Chars = 220000,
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

  return _compressWebFile(pickedFile, maxBase64Chars: maxBase64Chars);
}

Future<String> _compressWebFile(
  web.File file, {
  required int maxBase64Chars,
}) async {
  final objectUrl = web.URL.createObjectURL(file);
  try {
    final imageElement = await _loadImageElement(objectUrl);
    final isPng = file.type.toLowerCase() == 'image/png' ||
        file.name.toLowerCase().endsWith('.png');

    if (isPng) {
      for (final maxDim in [820, 620]) {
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
    }

    for (final step in [
      (dim: 960, quality: 0.84),
      (dim: 820, quality: 0.76),
      (dim: 680, quality: 0.68),
      (dim: 540, quality: 0.58),
      (dim: 420, quality: 0.50),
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
      'حجم الصورة كبير جداً بعد الضغط، يرجى اختيار صورة أصغر.',
    );
  } catch (e) {
    if (e is ImageUploadException) rethrow;
    // Fallback to pure-Dart decoder for non-standard browser image streams
    return _fallbackDecodeFile(file, maxBase64Chars: maxBase64Chars);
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
  if (fillWhiteBackground) {
    ctx.fillStyle = '#FFFFFF'.toJS;
    ctx.fillRect(0, 0, targetW.toDouble(), targetH.toDouble());
  }
  ctx.drawImage(source, 0, 0, targetW.toDouble(), targetH.toDouble());
  return canvas;
}

Future<String> _fallbackDecodeFile(
  web.File file, {
  required int maxBase64Chars,
}) async {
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

  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) {
    throw const ImageUploadException(
      'صيغة هذه الصورة غير مدعومة (مثل HEIC)، يرجى تحويلها إلى JPG أو PNG.',
    );
  }

  for (final step in [
    (dim: 820, quality: 80),
    (dim: 640, quality: 70),
    (dim: 480, quality: 60),
  ]) {
    final img.Image resized;
    if (decoded.width <= step.dim && decoded.height <= step.dim) {
      resized = decoded;
    } else if (decoded.width >= decoded.height) {
      resized = img.copyResize(decoded, width: step.dim);
    } else {
      resized = img.copyResize(decoded, height: step.dim);
    }
    final jpgBytes =
        Uint8List.fromList(img.encodeJpg(resized, quality: step.quality));
    final uri = 'data:image/jpeg;base64,${base64Encode(jpgBytes)}';
    if (uri.length <= maxBase64Chars) return uri;
  }

  throw const ImageUploadException(
    'حجم الصورة كبير جداً، يرجى اختيار صورة أصغر.',
  );
}
