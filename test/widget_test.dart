import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alsiddiq_factory/data/models/product_model.dart';
import 'package:alsiddiq_factory/data/services/admin_auth_service.dart';
import 'package:alsiddiq_factory/data/services/catalog_service.dart';
import 'package:alsiddiq_factory/main.dart';
import 'package:alsiddiq_factory/main_admin.dart';
import 'package:alsiddiq_factory/presentation/routes/app_router.dart';
import 'package:alsiddiq_factory/presentation/screens/admin/admin_dashboard_screen.dart';
import 'package:alsiddiq_factory/presentation/screens/category/category_screen.dart';
import 'package:alsiddiq_factory/presentation/screens/product_details/product_details_screen.dart';
import 'package:alsiddiq_factory/presentation/widgets/palm_story_section.dart';
import 'package:alsiddiq_factory/presentation/widgets/product_image_view.dart';
import 'package:alsiddiq_factory/presentation/widgets/studio_image_viewer.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CatalogService.instance.init();
  });

  testWidgets('Storefront smoke test (desktop and mobile)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const AlsiddiqFactoryApp());
    await tester.pump();
    expect(find.byType(AlsiddiqFactoryApp), findsOneWidget);
  });

  testWidgets('Large AC category & Jumbo cooler details render cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategoryScreen(
            categoryId: 'large_air_conditioners',
            onNavigate: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.text('مكيف صحراوي كبير للمساحات الكبيرة (جامبو)'),
      findsOneWidget,
    );
    expect(find.text('عرض كافة صور المنتج او الاستفسار'), findsWidgets);

    tester.view.physicalSize = const Size(375, 812);
    await tester.pump();
    expect(
      find.text('مكيف صحراوي كبير للمساحات الكبيرة (جامبو)'),
      findsOneWidget,
    );
    expect(find.text('عرض كافة صور المنتج او الاستفسار'), findsWidgets);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductDetailsScreen(
            productId: 'lac_jumbo_50',
            onNavigate: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('380 فولت / 3 فيز'), findsOneWidget);
    expect(find.text('200 لتر'), findsOneWidget);
    expect(find.text('160 متر مربع'), findsOneWidget);
  });

  testWidgets('Air conditioners section & Thulth Clay 1:1 vertical gallery render cleanly',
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
    expect(find.text('اقسام المكيفات بالاحجام المختلفة'), findsOneWidget);
    expect(find.text('مكيف ثلث جدار طين'), findsOneWidget);
    expect(find.text('مكيف ثلث جدار مسلح'), findsOneWidget);
    expect(find.text('مكيف ثلث طين'), findsNothing);
    expect(
      find.text(
        'مكيف صحراوي بحجم ثلث، مناسب لجدار الطين ويوفر تبريدًا قويًا للمساحات الواسعة.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'مكيف صحراوي بحجم ثلث، مناسب لجدار المسلح والبلك ويوفر تبريدًا قويًا للمساحات الواسعة.',
      ),
      findsOneWidget,
    );
    expect(find.text('مناسب للتركيب على جدار طين'), findsOneWidget);
    expect(find.text('مناسب للتركيب على جدار مسلح أو بلك'), findsOneWidget);
    expect(find.text('دفع هواء قوي وتبريد فعّال'), findsWidgets);
    expect(find.text('صناعة محلية بجودة موثوقة'), findsWidgets);
    expect(find.text('عرض كافة صور المنتج او الاستفسار'), findsWidgets);

    tester.view.physicalSize = const Size(375, 812);
    await tester.pump();
    expect(find.text('مناسب للتركيب على جدار طين'), findsOneWidget);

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
    expect(find.byType(AspectRatio), findsNothing);
    expect(find.text('واتساب: 777416219'), findsOneWidget);
    expect(find.text('اتصال: 777416219'), findsOneWidget);

    // Tapping a product image opens the frameless full-screen Studio viewer
    await tester.tap(find.byType(ProductImageView).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.byType(StudioImageViewer), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('1 / 11'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(StudioImageViewer),
        matching: find.byType(InteractiveViewer),
      ),
      findsOneWidget,
    );

    // 2-finger pinch out works directly inside the frameless Studio viewer
    final Rect studioRect = tester.getRect(find.byType(StudioImageViewer));
    final Offset center = studioRect.center;
    final TestGesture p1 = await tester.startGesture(
      center - const Offset(20, 0),
      pointer: 1,
    );
    final TestGesture p2 = await tester.startGesture(
      center + const Offset(20, 0),
      pointer: 2,
    );
    await tester.pump();
    await p1.moveTo(center - const Offset(80, 0));
    await p2.moveTo(center + const Offset(80, 0));
    await tester.pump();

    // Pinch back in (shrink) and verify image resets smoothly and allows swiping to next photo
    await p1.moveTo(center - const Offset(15, 0));
    await p2.moveTo(center + const Offset(15, 0));
    await tester.pump();
    await p1.up();
    await p2.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('2 / 11'), findsOneWidget);

    // Closing dismisses cleanly back to the product gallery
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(StudioImageViewer), findsNothing);
  });

  testWidgets('Inline palm story section expands cleanly on desktop and mobile',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PalmStorySection(isDesktop: true),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.text('من نخلةٍ على قارعة الطريق... وُلد رمز التميز'),
      findsOneWidget,
    );
    expect(find.text('الإنستقرام'), findsOneWidget);
    expect(find.text('الفيسبوك'), findsOneWidget);

    await tester.tap(find.text('اقرأ حكاية النخلة كاملة'));
    await tester.pump();
    expect(find.text('إخفاء تفاصيل الحكاية'), findsOneWidget);

    tester.view.physicalSize = const Size(375, 812);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PalmStorySection(isDesktop: false),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('الإنستقرام'), findsOneWidget);
  });

  testWidgets('Standalone Admin portal blocks unauthorized users and works after admin login',
      (WidgetTester tester) async {
    // Desktop viewport
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    addTearDown(AdminAuthService.instance.debugResetTestOverride);

    // 1. Unauthenticated access must show login screen only
    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.unauthenticated,
    );
    await tester.pumpWidget(const AlsiddiqAdminApp());
    await tester.pump();
    expect(find.text('تسجيل دخول المدير'), findsOneWidget);
    expect(find.text('لوحة تحكم المدير'), findsNothing);
    expect(find.text('إضافة منتج جديد'), findsNothing);

    // 2. Signed-in non-admin user must stay blocked
    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.unauthorized,
      errorMessage: 'ليس لهذا الحساب صلاحية مدير معتمدة.',
    );
    await tester.pump();
    expect(find.text('حساب غير مصرح له'), findsOneWidget);
    expect(find.text('لوحة تحكم المدير'), findsNothing);

    // 3. Verified Admin session unlocks dashboard on desktop and mobile
    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.authorized,
    );
    await tester.pump();
    expect(find.text('لوحة تحكم المدير'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);

    // Mobile viewport
    tester.view.physicalSize = const Size(375, 812);
    await tester.pump();
    expect(find.text('لوحة تحكم المدير'), findsOneWidget);

    // Switch to Products tab on mobile and open add product dialog
    await tester.ensureVisible(find.text('إدارة المنتجات'));
    await tester.pump();
    await tester.tap(find.text('إدارة المنتجات'));
    await tester.pump();
    expect(find.text('إضافة منتج جديد'), findsOneWidget);

    await tester.ensureVisible(find.text('إضافة منتج جديد'));
    await tester.pump();
    await tester.tap(find.text('إضافة منتج جديد'));
    await tester.pump();
    expect(find.text('إرفاق صورة من الجوال / الاستوديو'), findsOneWidget);
    expect(find.text('الصور التعريفية الإضافية للمنتج'), findsOneWidget);
    expect(find.text('إضافة صورة تعريفية'), findsOneWidget);

    // Close dialog & verify sign out returns to login gate
    await tester.tap(find.text('إلغاء'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.ensureVisible(find.text('تسجيل الخروج'));
    await tester.pump();
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pump();
    expect(find.text('تسجيل دخول المدير'), findsOneWidget);
    expect(find.text('لوحة تحكم المدير'), findsNothing);
  });

  test('CatalogService reads, adds, updates, and deletes products cleanly', () async {
    final catalog = CatalogService.instance;
    expect(catalog.categories.isNotEmpty, isTrue);
    expect(catalog.getProductById('ac_thulth_clay'), isNotNull);
    expect(catalog.getProductById('ac_thulth_musallah'), isNotNull);

    final manyImages = List<String>.generate(
      12,
      (i) => 'assets/images/ac_thulth_0${(i % 9) + 1}.jpg',
    );
    final created = ProductModel(
      id: 'test_prod_cf_01',
      categoryId: 'air_conditioners',
      name: 'منتج اختبار السحابة',
      code: 'TST-01',
      shortDescription: 'وصف قصير للاختبار',
      detailedDescription: 'وصف تفصيلي للاختبار',
      imageUrl: manyImages.first,
      galleryImages: manyImages,
      specifications: const {'الجهد': '220 فولت'},
    );

    await catalog.addProduct(created);
    final fetched = catalog.getProductById('test_prod_cf_01');
    expect(fetched, isNotNull);
    expect(fetched!.name, 'منتج اختبار السحابة');
    expect(fetched.galleryImages.length, 12);

    final edited = ProductModel(
      id: fetched.id,
      categoryId: fetched.categoryId,
      name: 'منتج اختبار السحابة المحدث',
      code: fetched.code,
      shortDescription: fetched.shortDescription,
      detailedDescription: fetched.detailedDescription,
      imageUrl: fetched.imageUrl,
      galleryImages: fetched.galleryImages,
      specifications: fetched.specifications,
    );
    await catalog.updateProduct(edited);
    expect(
      catalog.getProductById('test_prod_cf_01')?.name,
      'منتج اختبار السحابة المحدث',
    );

    await catalog.deleteProduct('test_prod_cf_01');
    expect(catalog.getProductById('test_prod_cf_01'), isNull);
  });

  testWidgets('Security: AdminDashboardScreen locks directly and storefront exposes no admin routes',
      (WidgetTester tester) async {
    addTearDown(AdminAuthService.instance.debugResetTestOverride);

    // 1. Storefront router has no /admin route exposed
    final routePaths = appRouter.configuration.routes
        .expand((r) => [r, ...r.routes])
        .whereType<dynamic>()
        .toList();
    expect(
      routePaths.any((r) => r.toString().contains('/admin')),
      isFalse,
    );

    // 2. Direct rendering of AdminDashboardScreen without authorization stays locked
    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.unauthenticated,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: AdminDashboardScreen(
            isStandalone: true,
            onNavigate: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('تسجيل دخول المدير'), findsOneWidget);
    expect(find.text('لوحة تحكم المدير'), findsNothing);
    expect(find.text('إدارة الأقسام الرئيسية'), findsNothing);

    // 3. Running migrations when unauthorized exits cleanly without errors
    await CatalogService.instance.runAdminMigrations();

    // 4. Login form validates empty/invalid inputs cleanly
    await tester.tap(find.text('دخول إلى لوحة الإدارة'));
    await tester.pump();
    expect(find.text('يرجى إدخال بريد إلكتروني صحيح'), findsOneWidget);
    expect(find.text('يرجى إدخال كلمة المرور'), findsOneWidget);

    // 5. Session expiration / revocation mid-session immediately locks dashboard
    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.authorized,
    );
    await tester.pump();
    expect(find.text('لوحة تحكم المدير'), findsOneWidget);

    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.unauthenticated,
    );
    await tester.pump();
    expect(find.text('تسجيل دخول المدير'), findsOneWidget);
    expect(find.text('لوحة تحكم المدير'), findsNothing);

    // 6. Storefront visitors still browse categories, products & photos unauthenticated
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
    expect(find.text('مكيف ثلث جدار طين'), findsOneWidget);
    expect(find.text('مكيف ثلث جدار مسلح'), findsOneWidget);
    expect(find.byType(ProductImageView), findsWidgets);
  });
}
