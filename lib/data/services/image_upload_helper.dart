import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

/// Helper to pick an image from mobile gallery/files and encode it safely
/// under Cloud Firestore size limits while preserving quality and transparency.
class ImageUploadHelper {
  static final ImagePicker _picker = ImagePicker();

  static const int _maxBytesForFirestore = 260 * 1024; // ~260 KB

  static Future<String?> pickAndEncodeImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 82,
    );

    if (picked == null) return null;

    final Uint8List rawBytes = await picked.readAsBytes();
    if (rawBytes.isEmpty) return null;

    final lowerName = picked.name.toLowerCase();
    final isPng = lowerName.endsWith('.png') || _hasPngSignature(rawBytes);

    if (rawBytes.length <= _maxBytesForFirestore) {
      final mime = isPng ? 'image/png' : 'image/jpeg';
      return 'data:$mime;base64,${base64Encode(rawBytes)}';
    }

    // Resize & compress smoothly when raw mobile photo exceeds ~260 KB
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      final mime = isPng ? 'image/png' : 'image/jpeg';
      return 'data:$mime;base64,${base64Encode(rawBytes)}';
    }

    final resized = _resizeIfNeeded(decoded, maxDimension: 820);

    if (isPng && resized.hasAlpha) {
      final pngBytes = Uint8List.fromList(img.encodePng(resized, level: 6));
      if (pngBytes.length <= 360 * 1024) {
        return 'data:image/png;base64,${base64Encode(pngBytes)}';
      }
      final smaller = _resizeIfNeeded(decoded, maxDimension: 600);
      final smallerPng = Uint8List.fromList(img.encodePng(smaller, level: 9));
      if (smallerPng.length <= 360 * 1024) {
        return 'data:image/png;base64,${base64Encode(smallerPng)}';
      }
    }

    final jpgBytes = Uint8List.fromList(img.encodeJpg(resized, quality: 80));
    return 'data:image/jpeg;base64,${base64Encode(jpgBytes)}';
  }

  static img.Image _resizeIfNeeded(
    img.Image source, {
    required int maxDimension,
  }) {
    if (source.width <= maxDimension && source.height <= maxDimension) {
      return source;
    }
    if (source.width >= source.height) {
      return img.copyResize(source, width: maxDimension);
    }
    return img.copyResize(source, height: maxDimension);
  }

  static bool _hasPngSignature(Uint8List bytes) {
    if (bytes.length < 8) return false;
    return bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47;
  }
}
