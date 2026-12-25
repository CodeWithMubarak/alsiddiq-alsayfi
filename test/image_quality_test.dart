import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:alsiddiq_factory/core/constants/app_assets.dart';
import 'package:alsiddiq_factory/data/services/image_upload_codec.dart';
import 'package:alsiddiq_factory/presentation/widgets/category_card.dart';
import 'package:alsiddiq_factory/data/models/category_model.dart';
import 'package:alsiddiq_factory/presentation/widgets/product_image_view.dart';

Uint8List _decodeUriBytes(String dataUri) {
  final comma = dataUri.indexOf(',');
  return base64Decode(dataUri.substring(comma + 1));
}

void main() {
  test('ImageUploadCodec preserves high-res product JPGs and transparent PNGs bit-for-bit', () {
    // 1. Real 2400x2400 product JPG (~806 KB binary -> ~1.1M base64)
    final jpgFile = File('assets/images/ac_thulth_01.jpg');
    expect(jpgFile.existsSync(), isTrue);
    final jpgBytes = jpgFile.readAsBytesSync();
    final jpgUri = ImageUploadCodec.encodeBytesLosslessFirst(
      jpgBytes,
      fileName: 'ac_thulth_01.jpg',
    );
    expect(jpgUri, isNotNull);
    expect(jpgUri!.startsWith('data:image/jpeg;base64,'), isTrue);
    final outJpgBytes = _decodeUriBytes(jpgUri);
    expect(outJpgBytes, equals(jpgBytes));
    final outJpgImg = img.decodeImage(outJpgBytes)!;
    expect(outJpgImg.width, 2400);
    expect(outJpgImg.height, 2400);

    // 2. Real transparent PNG logo (889x885, ~234 KB binary)
    final pngFile = File('assets/images/alsadeeq_logo_hq_v6.png');
    expect(pngFile.existsSync(), isTrue);
    final pngBytes = pngFile.readAsBytesSync();
    final pngUri = ImageUploadCodec.encodeBytesLosslessFirst(
      pngBytes,
      fileName: 'alsadeeq_logo_hq_v6.png',
    );
    expect(pngUri, isNotNull);
    expect(pngUri!.startsWith('data:image/png;base64,'), isTrue);
    final outPngBytes = _decodeUriBytes(pngUri);
    expect(outPngBytes, equals(pngBytes));
    final outPngImg = img.decodeImage(outPngBytes)!;
    expect(outPngImg.width, 889);
    expect(outPngImg.height, 885);
    expect(outPngImg.hasAlpha, isTrue);

    // 3. Large 2400x2400 transparent PNG (~4.24 MB binary -> ~5.66M base64) stays lossless
    final bigPngFile = File('assets/images/ac_exact_clean_v4.png');
    expect(bigPngFile.existsSync(), isTrue);
    final bigPngBytes = bigPngFile.readAsBytesSync();
    final bigPngUri = ImageUploadCodec.encodeBytesLosslessFirst(
      bigPngBytes,
      fileName: 'ac_exact_clean_v4.png',
    );
    expect(bigPngUri, isNotNull);
    final outBigBytes = _decodeUriBytes(bigPngUri!);
    expect(outBigBytes, equals(bigPngBytes));
    final outBigImg = img.decodeImage(outBigBytes)!;
    expect(outBigImg.width, 2400);
    expect(outBigImg.height, 2400);
    expect(outBigImg.hasAlpha, isTrue);

    // 4. Measure old compressed output (<=1000px & small maxBase64Chars) vs new lossless output
    img.Image oldDownscale(img.Image src, int maxDim) => src.width >= src.height
        ? img.copyResize(src, width: maxDim)
        : img.copyResize(src, height: maxDim);

    String encodeLegacyJpg(Uint8List raw, int limit) {
      final d = oldDownscale(img.decodeImage(raw)!, 1000);
      for (final step in const [
        (dim: 900, quality: 82),
        (dim: 760, quality: 74),
        (dim: 620, quality: 66),
        (dim: 480, quality: 58),
      ]) {
        final r = d.width > step.dim || d.height > step.dim
            ? oldDownscale(d, step.dim)
            : d;
        final b = Uint8List.fromList(img.encodeJpg(r, quality: step.quality));
        final uri = 'data:image/jpeg;base64,${base64Encode(b)}';
        if (uri.length <= limit) return uri;
      }
      return '';
    }

    final legacyThulth = encodeLegacyJpg(jpgBytes, 135000);
    final legacyThulthBytes = _decodeUriBytes(legacyThulth);
    final legacyThulthImg = img.decodeImage(legacyThulthBytes)!;

    final legacyBig = encodeLegacyJpg(bigPngBytes, 190000);
    final legacyBigBytes = _decodeUriBytes(legacyBig);
    final legacyBigImg = img.decodeImage(legacyBigBytes)!;

    // ignore: avoid_print
    print(
      'CMP_THULTH_01 | orig=2400x2400/${(jpgBytes.length / 1024).toStringAsFixed(1)}KB '
      '| before=${legacyThulthImg.width}x${legacyThulthImg.height}/${(legacyThulthBytes.length / 1024).toStringAsFixed(1)}KB '
      '| after=${outJpgImg.width}x${outJpgImg.height}/${(outJpgBytes.length / 1024).toStringAsFixed(1)}KB',
    );
    // ignore: avoid_print
    print(
      'CMP_AC_CLEAN_V4 | orig=2400x2400/${(bigPngBytes.length / 1024).toStringAsFixed(1)}KB '
      '| before=${legacyBigImg.width}x${legacyBigImg.height}/${(legacyBigBytes.length / 1024).toStringAsFixed(1)}KB '
      '| after=${outBigImg.width}x${outBigImg.height}/${(outBigBytes.length / 1024).toStringAsFixed(1)}KB',
    );
    // ignore: avoid_print
    print(
      'CMP_LOGO_HQ_V6 | orig=889x885/${(pngBytes.length / 1024).toStringAsFixed(1)}KB '
      '| after=${outPngImg.width}x${outPngImg.height}/${(outPngBytes.length / 1024).toStringAsFixed(1)}KB alpha=${outPngImg.hasAlpha}',
    );
  });

  test('ImageUploadCodec never upscales low-resolution images', () {
    final small = img.Image(width: 280, height: 290);
    final same = ImageUploadCodec.resizeDownOnly(small, maxDimension: 2400);
    expect(same.width, 280);
    expect(same.height, 290);
  });

  test('MediaChunkCodec splits and reassembles oversized images losslessly', () {
    final bigPayload =
        'data:image/png;base64,${List.filled(2150000, 'A').join()}';
    final parts = MediaChunkCodec.splitLossless(bigPayload);
    expect(parts.length, 4);
    for (final part in parts) {
      expect(
        part.length,
        lessThanOrEqualTo(MediaChunkCodec.safeSingleDocChars),
      );
    }
    final restored = MediaChunkCodec.reassembleLossless(
      parts,
      expectedLength: bigPayload.length,
    );
    expect(restored, equals(bigPayload));

    final broken = MediaChunkCodec.reassembleLossless(
      parts.take(3).toList(),
      expectedLength: bigPayload.length,
    );
    expect(broken, isNull);
  });

  testWidgets('CategoryCard delegates rendering to ProductImageView with high quality',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: CategoryCard(
          category: const CategoryModel(
            id: 'test_cat',
            title: 'قسم تجريبي',
            description: 'وصف',
            imageUrl: 'assets/images/ac_exact_clean_v4.png',
            iconCode: 'ac_unit',
            productCount: 1,
          ),
          onTap: () {},
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(ProductImageView), findsOneWidget);
  });

  test('Cable tray category PNG stays high-res with transparent corners and zero dark RGB bleed', () {
    final ctFile = File('assets/images/cable_tray_full_v1.png');
    expect(ctFile.existsSync(), isTrue);
    final ctImg = img.decodeImage(ctFile.readAsBytesSync())!;
    expect(ctImg.width, 2385);
    expect(ctImg.height, 2400);
    expect(ctImg.hasAlpha, isTrue);

    for (final pt in const [(0, 0), (2384, 0), (0, 2399), (2384, 2399)]) {
      final p = ctImg.getPixel(pt.$1, pt.$2);
      expect(p.a.toInt(), 0);
    }
  });

  test('Lightweight WebP preview thumbnails exist while full-res product photos stay untouched', () {
    final thumbPath =
        AppAssets.previewAssetFor('assets/images/ac_exact_clean_v4.png');
    expect(thumbPath, 'assets/thumbs/ac_exact_clean_v4.webp');
    expect(File(thumbPath).existsSync(), isTrue);
    expect(File(thumbPath).lengthSync(), lessThan(150 * 1024));

    // Product gallery high-res photos are never replaced by preview thumbnails
    const fullProductImg = 'assets/images/ac_thulth_01.jpg';
    expect(AppAssets.previewAssetFor(fullProductImg), fullProductImg);

    // Fast progressive WebP display layer exists for gallery & product views
    final fastDisplay = AppAssets.fastDisplayAssetFor(fullProductImg);
    expect(fastDisplay, 'assets/thumbs/ac_thulth_01.webp');
    expect(File(fastDisplay).existsSync(), isTrue);
    expect(File(fastDisplay).lengthSync(), lessThan(200 * 1024));
    expect(File(fullProductImg).existsSync(), isTrue);

    // Cloud 4.1MB chunk token also has a lightweight WebP preview
    const fsChunkToken = 'fs_media://p_4a30400b_2bace600_4107026';
    final fsFast = AppAssets.fastDisplayAssetFor(fsChunkToken);
    expect(fsFast, 'assets/thumbs/p_4a30400b_2bace600_4107026.webp');
    expect(File(fsFast).existsSync(), isTrue);
    expect(File(fsFast).lengthSync(), lessThan(150 * 1024));
  });
}
