import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alsiddiq_factory/data/models/product_model.dart';
import 'package:alsiddiq_factory/data/models/subcategory_model.dart';
import 'package:alsiddiq_factory/data/services/admin_auth_service.dart';
import 'package:alsiddiq_factory/data/services/catalog_service.dart';
import 'package:alsiddiq_factory/data/services/site_content_service.dart';
import 'package:alsiddiq_factory/main.dart';
import 'package:alsiddiq_factory/presentation/screens/admin/admin_dashboard_screen.dart';
import 'package:alsiddiq_factory/presentation/screens/contact/contact_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CatalogService.instance.init();
    await SiteContentService.instance.init();
    await SiteContentService.instance.debugResetToDefaults();
    AdminAuthService.instance.debugResetTestOverride();
  });

  tearDown(() async {
    CatalogService.instance.debugSetBatchCommitOverride(null);
    await SiteContentService.instance.debugResetToDefaults();
    AdminAuthService.instance.debugResetTestOverride();
  });

  test('SiteContentService updates texts, logs revisions, protects used images, and restores previous versions', () async {
    final content = SiteContentService.instance;
    final originalTitle = content.text('appTitle');
    expect(originalTitle, 'الصديق الصيفي');

    // Update text and verify revision record
    final err = await content.updateText('homeAnnouncement', 'خصومات الصيف متاحة الآن');
    expect(err, isNull);
    expect(content.text('homeAnnouncement'), 'خصومات الصيف متاحة الآن');
    expect(content.revisions, isNotEmpty);

    final latest = content.revisions.first;
    expect(latest.targetKey, 'homeAnnouncement');
    expect(latest.beforeValue, '');
    expect(latest.afterValue, 'خصومات الصيف متاحة الآن');
    expect(latest.editedAt.isNotEmpty, isTrue);

    // Restore previous version
    final restoreErr = await content.restoreRevision(latest);
    expect(restoreErr, isNull);
    expect(content.text('homeAnnouncement'), '');

    // Image usage protection check
    const sharedImg = 'assets/images/alsadeeq_logo_hq_v6.png';
    expect(
      content.isImageUrlStillUsed(
        sharedImg,
        excludingSlotKey: 'homePromoBannerImage',
      ),
      isTrue,
    );
    expect(
      content.isImageUrlStillUsed(
        'https://example.com/unused-image-xyz.png',
        excludingSlotKey: 'homePromoBannerImage',
      ),
      isFalse,
    );
  });

  test('Subcategories CRUD, ordering, visibility, and cross-category move keep products linked', () async {
    final catalog = CatalogService.instance;
    expect(catalog.categories.length, greaterThanOrEqualTo(6));
    expect(catalog.products.length, greaterThanOrEqualTo(13));

    // Add 2 subcategories under air_conditioners
    await catalog.addSubcategory(
      const SubcategoryModel(
        id: 'sub_test_1',
        parentCategoryId: 'air_conditioners',
        title: 'مكيفات فرعية 1',
        description: 'وصف فرعي أول',
      ),
    );
    await catalog.addSubcategory(
      const SubcategoryModel(
        id: 'sub_test_2',
        parentCategoryId: 'air_conditioners',
        title: 'مكيفات فرعية 2',
      ),
    );

    expect(
      catalog.getSubcategoriesByCategory('air_conditioners').length,
      greaterThanOrEqualTo(2),
    );

    // Reorder sub_test_2 above sub_test_1
    await catalog.moveSubcategoryOrder('sub_test_2', -1);
    final subsAfterReorder =
        catalog.getSubcategoriesByCategory('air_conditioners');
    expect(subsAfterReorder.first.id, 'sub_test_2');

    // Add a product attached to sub_test_1
    await catalog.addProduct(
      const ProductModel(
        id: 'prod_linked_sub_test',
        categoryId: 'air_conditioners',
        subcategoryId: 'sub_test_1',
        name: 'منتج مرتبط بقسم فرعي',
        code: 'SUB-01',
        shortDescription: 'وصف قصير',
        detailedDescription: 'وصف تفصيلي',
        imageUrl: 'assets/images/ac_side.png',
        specifications: {},
      ),
    );

    // Move sub_test_1 to refrigerators -> linked product must move too!
    final moveErr =
        await catalog.moveSubcategoryToParent('sub_test_1', 'refrigerators');
    expect(moveErr, isNull);
    final movedSub = catalog.getSubcategoryById('sub_test_1');
    expect(movedSub?.parentCategoryId, 'refrigerators');
    final movedProd = catalog.getProductById('prod_linked_sub_test');
    expect(movedProd?.categoryId, 'refrigerators');
    expect(movedProd?.subcategoryId, 'sub_test_1');

    // Hide subcategory
    await catalog.toggleSubcategoryVisibility('sub_test_1');
    expect(
      catalog
          .getSubcategoriesByCategory('refrigerators', visibleOnly: true)
          .any((s) => s.id == 'sub_test_1'),
      isFalse,
    );

    // Clean up test entities without touching core catalog items
    await catalog.deleteSubcategory('sub_test_1');
    await catalog.deleteSubcategory('sub_test_2');
    // Product stays intact after deleting subcategory (with empty subcategoryId)
    expect(catalog.getProductById('prod_linked_sub_test')?.subcategoryId, '');
    await catalog.deleteProduct('prod_linked_sub_test');

    // Main category ordering & visibility toggle (then restore original state)
    final firstId = catalog.categories.first.id;
    final secondId = catalog.categories[1].id;
    await catalog.moveCategoryOrder(secondId, -1);
    expect(catalog.categories.first.id, secondId);
    await catalog.moveCategoryOrder(secondId, 1);
    expect(catalog.categories.first.id, firstId);

    await catalog.toggleCategoryVisibility(secondId);
    expect(
      catalog.visibleCategories.any((c) => c.id == secondId),
      isFalse,
    );
    await catalog.toggleCategoryVisibility(secondId);
    expect(
      catalog.visibleCategories.any((c) => c.id == secondId),
      isTrue,
    );
  });

  testWidgets('Storefront reflects live SiteContent changes immediately without rebuild',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const AlsiddiqFactoryApp());
    await tester.pump();
    expect(find.text('أقسام المنتجات الرئيسية'), findsOneWidget);

    // Edit home announcement & section title live
    await SiteContentService.instance.updatePageTexts({
      'homeAnnouncement': 'إعلان تجريبي حي للزوار',
      'homeCategoriesTitle': 'أقسام المصنع المحدثة',
    });
    await tester.pump();
    expect(find.text('إعلان تجريبي حي للزوار'), findsOneWidget);
    expect(find.text('أقسام المصنع المحدثة'), findsOneWidget);

    // Contact screen reflects live edits too
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContactScreen(onNavigate: (_) {}),
        ),
      ),
    );
    await tester.pump();
    await SiteContentService.instance.updateText(
      'contactHeaderTitle',
      'عنوان تواصل ديناميكي',
    );
    await tester.pump();
    expect(find.text('عنوان تواصل ديناميكي'), findsOneWidget);
  });

  testWidgets('Admin Dashboard includes Site Content card, live editor preview, save, and revision restore',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.authorized,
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

    expect(find.text('إدارة محتوى الموقع'), findsWidgets);
    expect(find.text('فتح محرر النصوص والصور'), findsOneWidget);

    // Open site content editor tab
    await tester.tap(find.text('فتح محرر النصوص والصور'));
    await tester.pumpAndSettle();
    expect(find.text('محرر محتوى الموقع المباشر'), findsOneWidget);
    expect(find.text('معاينة قبل الحفظ'), findsOneWidget);

    // Edit the site title in editor and inspect live preview before saving
    final firstField = find.byType(TextField).at(1);
    await tester.enterText(firstField, 'الصديق الصيفي الحديث');
    await tester.pump();
    expect(find.text('معاينة قبل الحفظ:'), findsOneWidget);
    expect(find.text('الصديق الصيفي الحديث'), findsWidgets);

    // Save changes and confirm live service + revision history updated
    await tester.ensureVisible(find.text('حفظ التغييرات (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ التغييرات (1)'));
    await tester.pumpAndSettle();
    expect(SiteContentService.instance.text('appTitle'), 'الصديق الصيفي الحديث');

    // Open Revisions tab & check entry exists
    await tester.ensureVisible(find.text('سجل التعديلات').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('سجل التعديلات').last);
    await tester.pumpAndSettle();
    expect(find.text('استعادة هذه النسخة'), findsWidgets);
  });

  test('Atomic batch rollback prevents saving content or categories when revision commit fails', () async {
    final content = SiteContentService.instance;
    final catalog = CatalogService.instance;
    final beforeTitle = content.text('appTitle');
    final beforeMedia = content.media('heroLogo');
    final beforeCat = catalog.categories.first;
    final beforeRevCount = content.revisions.length;

    // 1. Simulate revision/cloud batch failure on SiteContentService text update
    content.debugSetBatchCommitOverride((payload, revisions) async {
      expect(revisions.isNotEmpty, isTrue);
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
        message: 'Simulated revision failure',
      );
    });
    final textErr = await content.updateText('appTitle', 'اسم مرفوض');
    expect(textErr, isNotNull);
    expect(content.text('appTitle'), beforeTitle);
    expect(content.revisions.length, beforeRevCount);

    // 2. Simulate network failure on SiteContentService media slot update
    content.debugSetBatchCommitOverride((payload, revisions) async {
      throw Exception('Simulated network drop');
    });
    final mediaErr = await content.updateMediaSlot(
      'heroLogo',
      url: 'https://example.com/blocked.png',
      alt: 'alt blocked',
    );
    expect(mediaErr, isNotNull);
    expect(content.media('heroLogo').url, beforeMedia.url);
    expect(content.revisions.length, beforeRevCount);
    content.debugSetBatchCommitOverride(null);

    // 3. Simulate revision/cloud batch failure on CatalogService category & subcategory ops
    catalog.debugSetBatchCommitOverride((revisions) async {
      throw Exception('Simulated batch commit failure');
    });
    final catErr = await catalog.updateCategory(
      beforeCat.copyWith(title: 'قسم لم يعتمد'),
    );
    expect(catErr, isNotNull);
    expect(catalog.getCategoryById(beforeCat.id)?.title, beforeCat.title);
    expect(content.revisions.length, beforeRevCount);

    final subCountBefore = catalog.subcategories.length;
    final subErr = await catalog.addSubcategory(
      const SubcategoryModel(
        id: 'sub_failed_atomic',
        parentCategoryId: 'air_conditioners',
        title: 'فرعي فاشل',
      ),
    );
    expect(subErr, isNotNull);
    expect(catalog.subcategories.length, subCountBefore);
    expect(content.revisions.length, beforeRevCount);

    // 4. Verify moveSubcategoryToParent also rolls back cleanly on batch failure
    catalog.debugSetBatchCommitOverride(null);
    await catalog.addSubcategory(
      const SubcategoryModel(
        id: 'sub_rollback_move',
        parentCategoryId: 'air_conditioners',
        title: 'فرعي لاختبار التراجع',
      ),
    );
    await catalog.addProduct(
      const ProductModel(
        id: 'prod_rollback_move',
        categoryId: 'air_conditioners',
        subcategoryId: 'sub_rollback_move',
        name: 'منتج ثابت',
        code: 'RB-01',
        shortDescription: 'وصف',
        detailedDescription: 'تفصيل',
        imageUrl: 'assets/images/ac_side.png',
        specifications: {},
      ),
    );

    catalog.debugSetBatchCommitOverride((revisions) async {
      throw Exception('Batch move failed');
    });
    final moveErr =
        await catalog.moveSubcategoryToParent('sub_rollback_move', 'boxes');
    expect(moveErr, isNotNull);
    expect(
      catalog.getSubcategoryById('sub_rollback_move')?.parentCategoryId,
      'air_conditioners',
    );
    expect(
      catalog.getProductById('prod_rollback_move')?.categoryId,
      'air_conditioners',
    );

    catalog.debugSetBatchCommitOverride(null);
    await catalog.deleteSubcategory('sub_rollback_move');
    await catalog.deleteProduct('prod_rollback_move');
  });

  test('Revision-referenced images stay protected from deletion and restore cleanly', () async {
    final content = SiteContentService.instance;
    const imgV1 = 'https://example.com/v1_logo.png';
    const imgV2 = 'https://example.com/v2_logo.png';
    const imgV3 = 'https://example.com/v3_logo.png';

    await content.updateMediaSlot('heroLogo', url: imgV1, alt: 'Alt V1');
    await content.updateMediaSlot('heroLogo', url: imgV2, alt: 'Alt V2');
    await content.updateMediaSlot('heroLogo', url: imgV3, alt: 'Alt V3');

    // imgV1 and imgV2 are no longer active, but remain protected because revisions reference them
    expect(
      content.isImageUrlStillUsed(
        imgV1,
        candidateChunkId: 'slot_heroLogo_v1',
      ),
      isTrue,
    );
    expect(
      content.isImageUrlStillUsed(
        'https://example.com/never-used.png',
        candidateChunkId: 'slot_never',
      ),
      isFalse,
    );

    // Also test chunk reference protection
    final chunkRev = content.buildRevision(
      targetType: 'site_media',
      targetKey: 'heroLogo',
      pageId: 'identity_footer',
      pageName: 'صورة الشعار',
      beforeValue: '{"url":"sc_media://slot_old_chunk_99","alt":"Chunk Alt"}',
      afterValue: '{"url":"$imgV3","alt":"Alt V3"}',
    );
    expect(
      content.isImageUrlStillUsed(
        'data:image/png;base64,OLD',
        candidateChunkId: 'slot_old_chunk_99',
        additionalRevisions: [chunkRev],
      ),
      isTrue,
    );

    // Find revision that replaced imgV1 -> imgV2 and restore imgV1 cleanly
    final revToV1 = content.revisions.firstWhere(
      (r) => r.targetType == 'site_media' && r.beforeValue.contains(imgV1),
    );
    final restoreErr = await content.restoreRevision(revToV1);
    expect(restoreErr, isNull);
    expect(content.media('heroLogo').url, imgV1);
    expect(content.media('heroLogo').alt, 'Alt V1');
  });
}
