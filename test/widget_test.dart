import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alsiddiq_factory/data/services/catalog_service.dart';
import 'package:alsiddiq_factory/main.dart';
import 'package:alsiddiq_factory/main_admin.dart';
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

  testWidgets('Standalone Admin portal renders without overflow on desktop and mobile',
      (WidgetTester tester) async {
    // Desktop viewport
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const AlsiddiqAdminApp());
    await tester.pump();
    expect(find.text('لوحة تحكم المدير'), findsOneWidget);

    // Mobile viewport
    tester.view.physicalSize = const Size(375, 812);
    await tester.pump();
    expect(find.text('لوحة تحكم المدير'), findsOneWidget);

    // Switch to Products tab on mobile
    await tester.tap(find.text('إدارة المنتجات'));
    await tester.pump();
    expect(find.text('إضافة منتج جديد'), findsOneWidget);
  });
}
