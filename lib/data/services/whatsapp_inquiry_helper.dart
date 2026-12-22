import 'package:url_launcher/url_launcher.dart';
import '../../data/mock_data/factory_data.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/subcategory_model.dart';

/// Builds pre-filled Arabic WhatsApp inquiry messages and direct image URLs
/// dynamically from registered catalog product and image metadata.
class WhatsAppInquiryHelper {
  static const String publicStorefrontOrigin = 'https://alsadeeq-alsayfi.pages.dev';
  static const String defaultSalesPhone = '777416219';

  static const String subjectPriceAndAvailability = 'السعر والتوفر';
  static const String subjectFacadeTypes = 'أنواع الواجهات';

  /// Image filenames/identifiers representing front grille/facade option sheets.
  static const Set<String> _facadeAssetNames = {
    'ac_thulth_07.jpg',
    'ac_thulth_musallah_08.jpg',
  };

  /// Determines the inquiry topic for [imageUrl].
  /// Facade option sheets use «أنواع الواجهات»; front/back/side/general views use «السعر والتوفر».
  static String resolveInquirySubject(String imageUrl) {
    final clean = imageUrl.trim().toLowerCase();
    for (final name in _facadeAssetNames) {
      if (clean.endsWith(name) || clean.contains('/$name')) {
        return subjectFacadeTypes;
      }
    }
    if (clean.contains('facade') ||
        clean.contains('wajh') ||
        clean.contains('واجهة') ||
        clean.contains('واجهات')) {
      return subjectFacadeTypes;
    }
    return subjectPriceAndAvailability;
  }

  /// Resolves a direct shareable HTTPS URL for [imageUrl] suitable for WhatsApp.
  static String resolveDirectImageUrl(
    String imageUrl, {
    required String productId,
    String origin = publicStorefrontOrigin,
  }) {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) {
      return '$origin/product/$productId';
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('assets/')) {
      return '$origin/assets/$trimmed';
    }
    // Inline data:image URIs cannot fit in wa.me query strings; link the product page.
    return '$origin/product/$productId';
  }

  /// Extracts product type and size metadata directly from registered models.
  static String resolveTypeAndSize({
    required ProductModel product,
    CategoryModel? category,
    SubcategoryModel? subcategory,
  }) {
    final parts = <String>[];
    final catTitle = category?.title.trim() ?? '';
    final subTitle = subcategory?.title.trim() ?? '';
    if (catTitle.isNotEmpty) {
      parts.add(catTitle);
    }
    if (subTitle.isNotEmpty && subTitle != catTitle) {
      parts.add(subTitle);
    }

    const sizeKeys = ['الحجم', 'المقاس', 'القدرة', 'السعة', 'الأبعاد', 'العرض المتوفر'];
    for (final k in sizeKeys) {
      final v = product.specifications[k]?.trim() ?? '';
      if (v.isNotEmpty) {
        parts.add('$k: $v');
        break;
      }
    }

    if (parts.isEmpty && product.code.trim().isNotEmpty) {
      parts.add('الرمز: ${product.code.trim()}');
    }
    return parts.join(' - ');
  }

  static String normalizePhoneForWaMe(String rawPhone) {
    final digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '967$defaultSalesPhone';
    if (digits.startsWith('00')) return digits.substring(2);
    if (digits.startsWith('967')) return digits;
    return '967$digits';
  }

  static String buildInquiryMessage({
    required ProductModel product,
    required String imageUrl,
    CategoryModel? category,
    SubcategoryModel? subcategory,
    String origin = publicStorefrontOrigin,
  }) {
    final effectiveCategory =
        category ?? FactoryData.getCategoryById(product.categoryId);
    final typeAndSize = resolveTypeAndSize(
      product: product,
      category: effectiveCategory,
      subcategory: subcategory,
    );
    final subject = resolveInquirySubject(imageUrl);
    final directUrl = resolveDirectImageUrl(
      imageUrl,
      productId: product.id,
      origin: origin,
    );

    final lines = <String>[
      'السلام عليكم ورحمة الله وبركاته،',
      'أرغب بالاستفسار عبر موقع مصنع الصديق الصيفي:',
      '• المنتج: ${product.name}',
      if (typeAndSize.isNotEmpty) '• النوع والحجم: $typeAndSize',
      '• موضوع الاستفسار: $subject',
      '• رابط الصورة المباشر: $directUrl',
    ];
    return lines.join('\n');
  }

  static String buildWhatsAppUri({
    required String phone,
    required ProductModel product,
    required String imageUrl,
    CategoryModel? category,
    SubcategoryModel? subcategory,
    String origin = publicStorefrontOrigin,
  }) {
    final normalizedPhone = normalizePhoneForWaMe(phone);
    final message = buildInquiryMessage(
      product: product,
      imageUrl: imageUrl,
      category: category,
      subcategory: subcategory,
      origin: origin,
    );
    return 'https://wa.me/$normalizedPhone?text=${Uri.encodeComponent(message)}';
  }

  static Future<bool> launchWhatsAppUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }
}
