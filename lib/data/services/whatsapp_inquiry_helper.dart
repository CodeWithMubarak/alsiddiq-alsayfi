import 'package:url_launcher/url_launcher.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/subcategory_model.dart';
import 'site_content_service.dart';

/// Builds pre-filled Arabic WhatsApp inquiry messages and permanent direct
/// image URLs dynamically from the active catalog product, subcategory, and
/// image position (editable live from Admin via [SiteContentService]).
class WhatsAppInquiryHelper {
  static const String publicStorefrontOrigin = 'https://alsadeeq-alsayfi.pages.dev';
  static const String defaultSalesPhone = '777416219';

  static const String subjectPriceAndAvailability = 'السعر والتوفر';
  static const String subjectStrawTypes = 'سعر القش الكرتوني والعادي';
  static const String subjectFacadeTypes = 'أنواع الواجهات';
  static const String subjectFiberglassPrice = 'سعر الفيبر جلاس';

  /// Default ordered inquiry topics for the 11 gallery images in all small
  /// air conditioner sections (`categoryId == 'air_conditioners'`).
  static const Map<int, String> defaultSmallAcImageTopics = {
    1: subjectPriceAndAvailability,
    2: subjectPriceAndAvailability,
    3: subjectPriceAndAvailability,
    4: subjectPriceAndAvailability,
    5: subjectPriceAndAvailability,
    6: subjectStrawTypes,
    7: subjectFacadeTypes,
    8: subjectFiberglassPrice,
    9: subjectPriceAndAvailability,
    10: subjectPriceAndAvailability,
    11: subjectPriceAndAvailability,
  };

  /// Returns the SiteContent key for a small AC 1-based image number (`1..11`).
  static String? topicFieldKeyForSmallAcImage(int imageNumber) {
    if (imageNumber < 1 || imageNumber > 11) return null;
    return 'waAcTopic$imageNumber';
  }

  /// Extracts the displayed product/subsection name dynamically from registered
  /// models without manual duplication.
  static String resolveProductTitle({
    required ProductModel product,
    SubcategoryModel? subcategory,
  }) {
    final subTitle = subcategory?.title.trim() ?? '';
    if (subTitle.isNotEmpty) {
      return subTitle;
    }
    final rawName = product.name.trim();
    if (product.id == 'ac_thulth_clay' && rawName == 'مكيف ثلث طين') {
      return 'مكيف ثلث جدار طين';
    }
    return rawName;
  }

  /// Resolves the inquiry subject for [imageUrl] at 0-based [imageIndex].
  /// For small air conditioners (`categoryId == 'air_conditioners'`), reads the
  /// Admin-configurable topic from [SiteContentService] (`waAcTopic1..11`)
  /// with exact ordered defaults for images 1..11.
  static String resolveInquirySubject({
    required ProductModel product,
    required String imageUrl,
    int imageIndex = 0,
    SiteContentService? siteContent,
  }) {
    final imageNumber = imageIndex + 1;
    if (product.categoryId == 'air_conditioners') {
      final fieldKey = topicFieldKeyForSmallAcImage(imageNumber);
      final defaultTopic =
          defaultSmallAcImageTopics[imageNumber] ?? subjectPriceAndAvailability;
      if (fieldKey != null) {
        final content = siteContent ?? SiteContentService.instance;
        final configured = content.nonEmptyText(fieldKey, defaultTopic);
        if (configured.isNotEmpty) return configured;
      }
      return defaultTopic;
    }

    final clean = imageUrl.trim().toLowerCase();
    if (clean.contains('facade') ||
        clean.contains('wajh') ||
        clean.contains('واجهة') ||
        clean.contains('واجهات')) {
      return subjectFacadeTypes;
    }
    return subjectPriceAndAvailability;
  }

  /// Resolves a permanent, unauthenticated direct HTTPS URL for [imageUrl].
  /// Bundled assets serve full native resolution at `/assets/assets/...`.
  static String resolveDirectImageUrl(
    String imageUrl, {
    required String productId,
    int imageIndex = 0,
    String origin = publicStorefrontOrigin,
  }) {
    final trimmed = imageUrl.trim();
    final photoNumber = imageIndex + 1;
    if (trimmed.isEmpty) {
      return '$origin/product/$productId?photo=$photoNumber';
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('assets/')) {
      return '$origin/assets/$trimmed';
    }
    // Uploaded inline data:image cannot be embedded in wa.me query text;
    // link directly to this specific product photo anchor.
    return '$origin/product/$productId?photo=$photoNumber';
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
    int imageIndex = 0,
    CategoryModel? category,
    SubcategoryModel? subcategory,
    SiteContentService? siteContent,
    String origin = publicStorefrontOrigin,
  }) {
    final productTitle = resolveProductTitle(
      product: product,
      subcategory: subcategory,
    );
    final subject = resolveInquirySubject(
      product: product,
      imageUrl: imageUrl,
      imageIndex: imageIndex,
      siteContent: siteContent,
    );
    final directUrl = resolveDirectImageUrl(
      imageUrl,
      productId: product.id,
      imageIndex: imageIndex,
      origin: origin,
    );

    return [
      'السلام عليكم ورحمة الله وبركاته:',
      '',
      'أرغب في الاستفسار عن المنتج التالي:',
      '',
      'المنتج: $productTitle',
      '',
      'موضوع الاستفسار: $subject',
      '',
      'الصورة المرجعية: $directUrl',
    ].join('\n');
  }

  static String buildWhatsAppUri({
    required String phone,
    required ProductModel product,
    required String imageUrl,
    int imageIndex = 0,
    CategoryModel? category,
    SubcategoryModel? subcategory,
    SiteContentService? siteContent,
    String origin = publicStorefrontOrigin,
  }) {
    final normalizedPhone = normalizePhoneForWaMe(phone);
    final message = buildInquiryMessage(
      product: product,
      imageUrl: imageUrl,
      imageIndex: imageIndex,
      category: category,
      subcategory: subcategory,
      siteContent: siteContent,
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
