import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alsiddiq_factory/data/mock_data/factory_data.dart';
import 'package:alsiddiq_factory/data/services/catalog_service.dart';
import 'package:alsiddiq_factory/data/services/site_content_service.dart';
import 'package:alsiddiq_factory/data/services/whatsapp_inquiry_helper.dart';
import 'package:alsiddiq_factory/presentation/screens/category/category_screen.dart';
import 'package:alsiddiq_factory/presentation/screens/product_details/product_details_screen.dart';
import 'package:alsiddiq_factory/presentation/widgets/compact_whatsapp_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CatalogService.instance.init();
    await SiteContentService.instance.init();
  });

  test('WhatsAppInquiryHelper selects correct topics, direct asset URLs, and Arabic encoding', () {
    final thulthClay = FactoryData.getProductById('ac_thulth_clay')!;
    final jumbo = FactoryData.getProductById('lac_jumbo_50')!;

    // 1. Front/side/back views use «السعر والتوفر»
    expect(
      WhatsAppInquiryHelper.resolveInquirySubject('assets/images/ac_thulth_01.jpg'),
      'السعر والتوفر',
    );
    expect(
      WhatsAppInquiryHelper.resolveInquirySubject('assets/images/ac_thulth_musallah_06.jpg'),
      'السعر والتوفر',
    );

    // 2. Facade photos use «أنواع الواجهات»
    expect(
      WhatsAppInquiryHelper.resolveInquirySubject('assets/images/ac_thulth_07.jpg'),
      'أنواع الواجهات',
    );
    expect(
      WhatsAppInquiryHelper.resolveInquirySubject('assets/images/ac_thulth_musallah_08.jpg'),
      'أنواع الواجهات',
    );

    // 3. Message contains product name, type/size, topic, direct URL, and proper encoding
    final uri = WhatsAppInquiryHelper.buildWhatsAppUri(
      phone: '777416219',
      product: thulthClay,
      imageUrl: 'assets/images/ac_thulth_07.jpg',
    );
    expect(uri.startsWith('https://wa.me/967777416219?text='), isTrue);
    final decoded = Uri.decodeComponent(uri.split('?text=')[1]);
    expect(decoded, contains('مكيف ثلث طين'));
    expect(decoded, contains('المكيفات'));
    expect(decoded, contains('موضوع الاستفسار: أنواع الواجهات'));
    expect(
      decoded,
      contains('https://alsadeeq-alsayfi.pages.dev/assets/assets/images/ac_thulth_07.jpg'),
    );

    // 4. Jumbo includes size metadata automatically
    final jumboMsg = WhatsAppInquiryHelper.buildInquiryMessage(
      product: jumbo,
      imageUrl: 'assets/images/large_ac_jumbo_spec.jpg',
    );
    expect(jumboMsg, contains('مكيف صحراوي كبير للمساحات الكبيرة (جامبو)'));
    expect(jumboMsg, contains('كبير (جامبو)'));
    expect(jumboMsg, contains('موضوع الاستفسار: السعر والتوفر'));
    expect(
      jumboMsg,
      contains('https://alsadeeq-alsayfi.pages.dev/assets/assets/images/large_ac_jumbo_spec.jpg'),
    );
  });

  testWidgets('Every product photo on CategoryScreen and ProductDetailsScreen renders CompactWhatsAppButton',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Category screen shows one «استفسر عبر واتساب» button under each visible product photo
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
    expect(find.text('استفسر عبر واتساب'), findsWidgets);

    // Product details gallery (11 photos for ac_thulth_clay) shows one button per image + 2 box buttons
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductDetailsScreen(
            productId: 'ac_thulth_clay',
            onNavigate: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('استفسر عبر واتساب'), findsNWidgets(11));
    expect(find.byType(CompactWhatsAppButton), findsNWidgets(13));
  });
}
