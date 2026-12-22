import 'dart:convert';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// Shared lossless-first image encoding and multi-part Firestore chunk helpers.
/// Keeps original pixels and file bytes untouched whenever possible instead of
/// aggressively resizing or JPEG-recompressing uploads.
class ImageUploadCodec {
  /// High-resolution lossless pass-through budget (~4.5 MB binary -> ~6.0M base64 chars),
  /// stored losslessly across multi-part Firestore chunks when needed.
  static const int defaultMaxBase64Chars = 6000000;

  static String detectMimeType(
    Uint8List bytes, {
    String? fileName,
    String? explicitMime,
  }) {
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }
    if (bytes.length >= 6 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46) {
      return 'image/gif';
    }
    final cleanExplicit = (explicitMime ?? '').trim().toLowerCase();
    if (cleanExplicit == 'image/png' ||
        cleanExplicit == 'image/jpeg' ||
        cleanExplicit == 'image/webp' ||
        cleanExplicit == 'image/gif') {
      return cleanExplicit;
    }
    final lowerName = (fileName ?? '').toLowerCase();
    if (lowerName.endsWith('.png')) return 'image/png';
    if (lowerName.endsWith('.webp')) return 'image/webp';
    if (lowerName.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }

  /// Returns the untouched original data URI if it fits [maxBase64Chars].
  static String? tryEncodeUntouchedOriginal(
    Uint8List rawBytes, {
    String? fileName,
    String? explicitMime,
    int maxBase64Chars = defaultMaxBase64Chars,
  }) {
    if (rawBytes.isEmpty) return null;
    final mime = detectMimeType(
      rawBytes,
      fileName: fileName,
      explicitMime: explicitMime,
    );
    const webNativeMimes = {
      'image/png',
      'image/jpeg',
      'image/webp',
      'image/gif',
    };
    if (!webNativeMimes.contains(mime)) return null;
    final directUri = 'data:$mime;base64,${base64Encode(rawBytes)}';
    if (directUri.length <= maxBase64Chars) {
      return directUri;
    }
    return null;
  }

  /// Preserves the original bytes whenever they fit [maxBase64Chars]; only
  /// scales down gently from high resolution (never upscales) when required
  /// to stay inside document/size limits.
  static String? encodeBytesLosslessFirst(
    Uint8List rawBytes, {
    String? fileName,
    String? explicitMime,
    int maxBase64Chars = defaultMaxBase64Chars,
  }) {
    final untouched = tryEncodeUntouchedOriginal(
      rawBytes,
      fileName: fileName,
      explicitMime: explicitMime,
      maxBase64Chars: maxBase64Chars,
    );
    if (untouched != null) return untouched;

    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) return null;

    final mime = detectMimeType(
      rawBytes,
      fileName: fileName,
      explicitMime: explicitMime,
    );
    if (mime == 'image/png' && decoded.hasAlpha) {
      for (final maxDim in [2400, 1920, 1600, 1440, 1080, 820, 620]) {
        final resized = resizeDownOnly(decoded, maxDimension: maxDim);
        final pngBytes = Uint8List.fromList(img.encodePng(resized, level: 7));
        final pngUri = 'data:image/png;base64,${base64Encode(pngBytes)}';
        if (pngUri.length <= maxBase64Chars) {
          return pngUri;
        }
      }
    }

    for (final step in const [
      (dim: 2400, quality: 94),
      (dim: 2048, quality: 92),
      (dim: 1600, quality: 90),
      (dim: 1280, quality: 88),
      (dim: 1080, quality: 85),
      (dim: 960, quality: 82),
      (dim: 800, quality: 76),
      (dim: 640, quality: 70),
    ]) {
      final resized = resizeDownOnly(decoded, maxDimension: step.dim);
      final jpgBytes =
          Uint8List.fromList(img.encodeJpg(resized, quality: step.quality));
      final jpgUri = 'data:image/jpeg;base64,${base64Encode(jpgBytes)}';
      if (jpgUri.length <= maxBase64Chars) {
        return jpgUri;
      }
    }

    return null;
  }

  /// Never upscales low-resolution images; only downscales when larger than [maxDimension].
  static img.Image resizeDownOnly(
    img.Image source, {
    required int maxDimension,
  }) {
    if (source.width <= maxDimension && source.height <= maxDimension) {
      return source;
    }
    if (source.width >= source.height) {
      return img.copyResize(
        source,
        width: maxDimension,
        interpolation: img.Interpolation.cubic,
      );
    }
    return img.copyResize(
      source,
      height: maxDimension,
      interpolation: img.Interpolation.cubic,
    );
  }
}

/// Lossless string chunking helpers for Firestore 1 MiB document limits.
class MediaChunkCodec {
  /// ~600 KB per Firestore doc leaves generous headroom under the 1 MiB limit.
  static const int safeSingleDocChars = 600000;

  static String stableChunkId(String prefix, String value) {
    int h1 = 0x811c9dc5;
    int h2 = 0x9e3779b9;
    for (int i = 0; i < value.length; i++) {
      final code = value.codeUnitAt(i);
      h1 = ((h1 ^ code) * 0x01000193) & 0x7fffffff;
      h2 = ((h2 ^ (code + i)) * 0x85ebca6b) & 0x7fffffff;
    }
    return '${prefix}_${h1.toRadixString(16)}_${h2.toRadixString(16)}_${value.length}';
  }

  static List<String> splitLossless(
    String value, {
    int partSize = safeSingleDocChars,
  }) {
    if (value.isEmpty) return const [];
    final List<String> parts = [];
    for (int start = 0; start < value.length; start += partSize) {
      final end =
          (start + partSize < value.length) ? start + partSize : value.length;
      parts.add(value.substring(start, end));
    }
    return parts;
  }

  static String? reassembleLossless(
    List<String> parts, {
    int? expectedLength,
  }) {
    if (parts.isEmpty) return null;
    final joined = parts.join();
    if (joined.isEmpty) return null;
    if (expectedLength != null && joined.length != expectedLength) {
      return null;
    }
    return joined;
  }
}
