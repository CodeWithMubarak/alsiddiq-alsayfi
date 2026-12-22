import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alsiddiq_factory/data/services/admin_auth_service.dart';
import 'package:alsiddiq_factory/data/services/catalog_service.dart';
import 'package:alsiddiq_factory/main_admin.dart';
import 'package:alsiddiq_factory/presentation/routes/app_router.dart';
import 'package:alsiddiq_factory/presentation/screens/admin/admin_dashboard_screen.dart';
import 'package:alsiddiq_factory/presentation/screens/admin/admin_login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CatalogService.instance.init();
    AdminAuthService.instance.debugResetTestOverride();
  });

  tearDown(() {
    AdminAuthService.instance.debugResetTestOverride();
  });

  test('AdminAuthService.isValidAdminRecord enforces role=admin and active=true', () {
    expect(
      AdminAuthService.isValidAdminRecord({'role': 'admin', 'active': true}),
      isTrue,
    );
    // Inactive admin must be rejected
    expect(
      AdminAuthService.isValidAdminRecord({'role': 'admin', 'active': false}),
      isFalse,
    );
    // Active non-admin role must be rejected
    expect(
      AdminAuthService.isValidAdminRecord({'role': 'user', 'active': true}),
      isFalse,
    );
    expect(
      AdminAuthService.isValidAdminRecord({'role': 'editor', 'active': true}),
      isFalse,
    );
    // Missing or wrong-typed active flag must be rejected
    expect(
      AdminAuthService.isValidAdminRecord({'role': 'admin', 'active': 'true'}),
      isFalse,
    );
    expect(AdminAuthService.isValidAdminRecord({'role': 'admin'}), isFalse);
    expect(AdminAuthService.isValidAdminRecord(null), isFalse);
  });

  testWidgets(
      'QR / direct admin routes stay locked without session and open login gate only',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.unauthenticated,
    );
    await tester.pumpWidget(const AlsiddiqAdminApp());
    await tester.pump();

    // Root renders login gate, never dashboard or catalog products
    expect(find.byType(AdminLoginScreen), findsOneWidget);
    expect(find.byType(AdminDashboardScreen), findsNothing);
    expect(find.text('تسجيل دخول المدير'), findsOneWidget);
    expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
    expect(find.text('إدارة المنتجات'), findsNothing);

    // Navigating directly via QR query params or /dashboard /products must still render login gate
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('/dashboard?qr=1');
    await tester.pumpAndSettle();
    expect(find.byType(AdminLoginScreen), findsOneWidget);
    expect(find.byType(AdminDashboardScreen), findsNothing);

    nav.pushNamed('/admin/products/add');
    await tester.pumpAndSettle();
    expect(find.byType(AdminLoginScreen), findsOneWidget);
    expect(find.byType(AdminDashboardScreen), findsNothing);
  });

  testWidgets(
      'Storefront router remains completely separate and exposes zero admin routes',
      (WidgetTester tester) async {
    final routePaths = appRouter.configuration.routes
        .expand((r) => [r, ...r.routes])
        .map((r) => r.toString())
        .toList();
    expect(routePaths.any((r) => r.contains('/admin')), isFalse);
  });

  testWidgets(
      'Login screen supports password visibility toggle, validation, authorized session, and closes open modals on sign out',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.unauthenticated,
    );
    await tester.pumpWidget(const AlsiddiqAdminApp());
    await tester.pump();

    // Toggle password visibility
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Empty submit validates fields cleanly
    await tester.tap(find.text('دخول إلى لوحة الإدارة'));
    await tester.pump();
    expect(find.text('يرجى إدخال بريد إلكتروني صحيح'), findsOneWidget);
    expect(find.text('يرجى إدخال كلمة المرور'), findsOneWidget);

    // Authorized active admin enters dashboard
    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.authorized,
    );
    await tester.pump();
    expect(find.byType(AdminDashboardScreen), findsOneWidget);
    expect(find.text('لوحة تحكم المدير'), findsOneWidget);

    // Open an admin dialog, then simulate mid-session signOut / expiration:
    // modal dialog must dismiss and return immediately to login gate
    await tester.tap(find.text('إدارة المنتجات'));
    await tester.pump();
    await tester.tap(find.text('إضافة منتج جديد'));
    await tester.pump();
    expect(find.byType(AlertDialog), findsOneWidget);

    await AdminAuthService.instance.signOut();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(AdminDashboardScreen), findsNothing);
    expect(find.byType(AdminLoginScreen), findsOneWidget);
    expect(find.text('تسجيل دخول المدير'), findsOneWidget);

    // Simulated page refresh with valid session restores dashboard; without session stays locked
    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.authorized,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const AlsiddiqAdminApp());
    await tester.pump();
    expect(find.byType(AdminDashboardScreen), findsOneWidget);
  });

  testWidgets(
      'Forgot Password flow sends reset email safely, hides email existence, handles network errors, and prevents double submit',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final List<String> sentEmails = [];
    Completer<void>? pendingCompleter;

    AdminAuthService.instance.debugSetTestState(
      status: AdminAuthStatus.unauthenticated,
    );
    AdminAuthService.instance.debugSetResetPasswordOverride((email) async {
      sentEmails.add(email);
      final completer = pendingCompleter;
      if (completer != null) {
        await completer.future;
      }
    });

    await tester.pumpWidget(const AlsiddiqAdminApp());
    await tester.pump();

    // Enter email in login field first, then tap Forgot Password link
    await tester.enterText(
      find.byType(TextFormField).first,
      'admin@alsadeeq.test',
    );
    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pump();

    expect(find.text('استعادة كلمة المرور'), findsOneWidget);
    expect(find.text('إرسال رابط إعادة التعيين'), findsOneWidget);
    expect(find.text('العودة إلى تسجيل الدخول'), findsOneWidget);
    // Email pre-filled from login form
    expect(find.text('admin@alsadeeq.test'), findsOneWidget);

    // Pending completer tests loading state & double-tap protection
    pendingCompleter = Completer<void>();
    await tester.tap(find.text('إرسال رابط إعادة التعيين'));
    await tester.pump();
    expect(AdminAuthService.instance.isResetBusy, isTrue);
    expect(find.text('جاري إرسال الرابط...'), findsOneWidget);
    await tester.tap(find.text('جاري إرسال الرابط...'));
    await tester.pump();
    expect(sentEmails.length, 1);

    pendingCompleter.complete();
    pendingCompleter = null;
    await tester.pumpAndSettle();
    expect(AdminAuthService.instance.isResetBusy, isFalse);
    expect(
      find.text(AdminAuthService.neutralResetConfirmationMessage),
      findsOneWidget,
    );
    // Must never authorize user or open dashboard
    expect(AdminAuthService.instance.isAuthorized, isFalse);
    expect(find.byType(AdminDashboardScreen), findsNothing);

    // user-not-found must display the exact same neutral message (anti-enumeration)
    AdminAuthService.instance.debugSetResetPasswordOverride((_) async {
      throw FirebaseAuthException(code: 'user-not-found');
    });
    await tester.enterText(
      find.byType(TextFormField).first,
      'unknown@example.com',
    );
    await tester.tap(find.text('إرسال رابط إعادة التعيين'));
    await tester.pumpAndSettle();
    expect(
      find.text(AdminAuthService.neutralResetConfirmationMessage),
      findsOneWidget,
    );

    // network-request-failed must show friendly connection error
    AdminAuthService.instance.debugSetResetPasswordOverride((_) async {
      throw FirebaseAuthException(code: 'network-request-failed');
    });
    await tester.tap(find.text('إرسال رابط إعادة التعيين'));
    await tester.pumpAndSettle();
    expect(
      find.text('تعذر الاتصال بالإنترنت، يرجى التحقق من الشبكة والمحاولة مجدداً.'),
      findsOneWidget,
    );

    // Back button returns cleanly to login view
    await tester.tap(find.text('العودة إلى تسجيل الدخول'));
    await tester.pump();
    expect(find.text('تسجيل دخول المدير'), findsOneWidget);
    expect(find.text('استعادة كلمة المرور'), findsNothing);
  });
}
