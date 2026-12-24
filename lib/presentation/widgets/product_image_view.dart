import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/services/catalog_service.dart';

/// Displays an image cleanly from asset paths, network URLs, or base64 Data URIs.
class ProductImageView extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final int? cacheWidth;
  final int? cacheHeight;

  const ProductImageView({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.placeholder,
    this.cacheWidth,
    this.cacheHeight,
  });

  static final Map<String, Uint8List> _decodedCache = <String, Uint8List>{};

  static Uint8List? _decodeDataUri(String uri) {
    final cached = _decodedCache[uri];
    if (cached != null) return cached;

    try {
      final commaIndex = uri.indexOf(',');
      if (commaIndex == -1) return null;
      final base64Str = uri.substring(commaIndex + 1);
      final bytes = base64Decode(base64Str);
      if (_decodedCache.length > 80) {
        _decodedCache.clear();
      }
      _decodedCache[uri] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  Widget _fallback() {
    return placeholder ??
        const Center(
          child: Icon(
            Icons.precision_manufacturing_rounded,
            color: AppColors.primaryGreen,
            size: 40,
          ),
        );
  }

  Widget _loadingBox(Widget child) {
    return Container(
      width: width,
      height: height ?? 220,
      alignment: Alignment.center,
      color: const Color(0xFFF6FAF7),
      child: child,
    );
  }

  /// Static placeholder for bundled assets and decoded memory images so local
  /// codec decoding never mounts an indeterminate spinner that blocks tests.
  Widget _localFrameBuilder(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasSynchronouslyLoaded,
  ) {
    if (wasSynchronouslyLoaded || frame != null) {
      return child;
    }
    return _loadingBox(
      Icon(
        Icons.image_outlined,
        size: 24,
        color: AppColors.primaryGreen.withAlpha(110),
      ),
    );
  }

  Widget _networkFrameBuilder(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasSynchronouslyLoaded,
  ) {
    if (wasSynchronouslyLoaded || frame != null) {
      return child;
    }
    return _loadingBox(
      const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.primaryGreen,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) {
      return _fallback();
    }

    if (trimmed.startsWith('fs_media://') || trimmed.startsWith('sc_media://')) {
      if (CatalogService.instance.isMediaTokenMissing(trimmed)) {
        return _fallback();
      }
      return _loadingBox(
        const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primaryGreen,
          ),
        ),
      );
    }

    if (trimmed.startsWith('data:image')) {
      final bytes = _decodeDataUri(trimmed);
      if (bytes == null || bytes.isEmpty) {
        return _fallback();
      }
      return Image.memory(
        bytes,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        gaplessPlayback: true,
        isAntiAlias: true,
        filterQuality: FilterQuality.high,
        frameBuilder: _localFrameBuilder,
        errorBuilder: (context, error, stackTrace) => _fallback(),
      );
    }

    if (trimmed.startsWith('assets/')) {
      return Image.asset(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        gaplessPlayback: true,
        isAntiAlias: true,
        filterQuality: FilterQuality.high,
        frameBuilder: _localFrameBuilder,
        errorBuilder: (context, error, stackTrace) => _fallback(),
      );
    }

    return Image.network(
      trimmed,
      width: width,
      height: height,
      fit: fit,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
      gaplessPlayback: true,
      isAntiAlias: true,
      filterQuality: FilterQuality.high,
      frameBuilder: _networkFrameBuilder,
      errorBuilder: (context, error, stackTrace) => _fallback(),
    );
  }
}
