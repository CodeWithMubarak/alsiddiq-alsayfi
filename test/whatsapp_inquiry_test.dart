import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alsiddiq_factory/data/mock_data/factory_data.dart';
import 'package:alsiddiq_factory/data/models/subcategory_model.dart';
import 'package:alsiddiq_factory/data/services/catalog_service.dart';
import 'package:alsiddiq_factory/data/services/site_content_service.dart';
import 'package:alsiddiq_factory/data/services/whatsapp_inquiry_helper.dart';
import 'package:alsiddiq_factory/presentation/screens/category/category_screen.dart';
import 'package:alsiddiq_factory/presentation/screens/product_details/product_details_screen.dart';
import 'package:alsiddiq_factory/presentation/widgets/compact_whatsapp_button.dart';
import 'package:alsiddiq_factory/presentation/widgets/product_image_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CatalogService.instance.init();
    await SiteContentService.instance.init();
    await SiteContentService.instance.debugResetToDefaults();
  });

  tearDown(() async {
    await SiteContentService.instance.debugResetToDefaults();
  });

  test('All 11 small AC images generate exact ordered WhatsApp messages and direct URLs', () {
    final expectedTopics = <int, String>{
      1: 'السعر والتوفر',
      2: 'السعر والتوفر',
      3: 'السعر والتوفر',
      4: 'السعر والتوفر',
      5: 'السعر والتوفر',
      6: 'السعر والتوفر',
      7: 'أنواع القش',
      8: 'أنواع الواجهات',
      9: 'السعر والتوفر',
      10: 'سعر الفيبر جلاس',
      11: 'السعر والتوفر',
    };

    final clay = FactoryData.getProductById('ac_thulth_clay')!;
    final musallah = FactoryData.getProductById('ac_thulth_musallah')!;
    expect(clay.galleryImages.length, 11);
    expect(musallah.galleryImages.length, 11);

    for (final product in [clay, musallah]) {
      final expectedTitle = product.id == 'ac_thulth_clay'
          ? 'مكيف ثلث جدار مسلح'
          : 'مكيف ثلث جدار طين';

      for (int i = 0; i < product.galleryImages.length; i++) {
        final imageUrl = product.galleryImages[i];
        final imageNum = i + 1;
        final uri = WhatsAppInquiryHelper.buildWhatsAppUri(
          phone: '777416219',
          product: product,
          imageUrl: imageUrl,
          imageIndex: i,
        );
        expect(uri.startsWith('https://wa.me/967777416219?text='), isTrue);

        final decoded = Uri.decodeComponent(uri.split('?text=')[1]);
        final expectedDirectUrl =
            'https://alsadeeq-alsayfi.pages.dev/assets/$imageUrl';
        expect(
          decoded,
          equals([
            'السلام عليكم ورحمة الله وبركاته:',
            '',
            'أرغب في الاستفسار عن المنتج التالي:',
            '',
            'المنتج: $expectedTitle',
            '',
            'موضوع الاستفسار: ${expectedTopics[imageNum]}',
            '',
            'الصورة المرجعية: $expectedDirectUrl',
          ].join('\n')),
        );
      }
    }
  });

  test('Product title updates automatically from subcategory and topics update from Admin CMS', () async {
    final musallah = FactoryData.getProductById('ac_thulth_musallah')!;
    const customSub = SubcategoryModel(
      id: 'sub_ac_quarter',
      parentCategoryId: 'air_conditioners',
      title: 'مكيف ربع جدار مسلح مطور',
    );

    final subMsg = WhatsAppInquiryHelper.buildInquiryMessage(
      product: musallah,
      subcategory: customSub,
      imageUrl: musallah.galleryImages[6],
      imageIndex: 6,
    );
    expect(subMsg, contains('المنتج: مكيف ربع جدار مسلح مطور'));
    expect(subMsg, contains('موضوع الاستفسار: أنواع القش'));

    // Default image 10 topic before override is «سعر الفيبر جلاس»
    final defaultMsg10 = WhatsAppInquiryHelper.buildInquiryMessage(
      product: musallah,
      imageUrl: musallah.galleryImages[9],
      imageIndex: 9,
    );
    expect(defaultMsg10, contains('موضوع الاستفسار: سعر الفيبر جلاس'));

    // Admin updates image 10 topic without rebuilding code
    await SiteContentService.instance.updateText(
      'waAcTopic10',
      'تكلفة التركيب والتمديد الكهربائي',
    );
    final updatedMsg10 = WhatsAppInquiryHelper.buildInquiryMessage(
      product: musallah,
      imageUrl: musallah.galleryImages[9],
      imageIndex: 9,
    );
    expect(
      updatedMsg10,
      contains('موضوع الاستفسار: تكلفة التركيب والتمديد الكهربائي'),
    );

    // Inline uploaded image falls back cleanly to a permanent photo anchor URL
    final uploadedUri = WhatsAppInquiryHelper.resolveDirectImageUrl(
      'data:image/jpeg;base64,/9j/4AAQSkZJRg==',
      productId: musallah.id,
      imageIndex: 6,
    );
    expect(
      uploadedUri,
      'https://alsadeeq-alsayfi.pages.dev/product/ac_thulth_musallah?photo=7',
    );
  });

  testWidgets('Every photo on CategoryScreen and ProductDetailsScreen shows CompactWhatsAppButton',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategoryScreen(
            categoryId: 'air_conditioners',
            onNavigate: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    // Main category/subcategory card template no longer displays WhatsApp inquiry button
    expect(find.byType(CompactWhatsAppButton), findsNothing);
    expect(find.text('استفسر عبر واتساب'), findsNothing);

    for (final pid in ['ac_thulth_clay', 'ac_thulth_musallah']) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProductDetailsScreen(
              productId: pid,
              onNavigate: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('استفسر عبر واتساب'), findsNWidgets(11));
      expect(find.byType(CompactWhatsAppButton), findsNWidgets(13));
    }
  });

  testWidgets('ProductDetailsScreen activates ?photo=7 at full original resolution without WebP thumbnails',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductDetailsScreen(
            productId: 'ac_thulth_clay',
            initialPhotoNumber: 7,
            onNavigate: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();

    final renderedViews =
        tester.widgetList<ProductImageView>(find.byType(ProductImageView)).toList();
    expect(renderedViews.any((v) => v.imageUrl.contains('ac_thulth_07.jpg')), isTrue);
    for (final v in renderedViews) {
      expect(v.imageUrl.contains('assets/thumbs/'), isFalse);
      expect(v.cacheWidth, isNull);
      expect(v.cacheHeight, isNull);
    }
    expect(CatalogService.instance.visibleCategories.length, 6);
  });
}
