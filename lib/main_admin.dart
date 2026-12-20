import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/services/admin_auth_service.dart';
import 'data/services/catalog_service.dart';
import 'firebase_options.dart';
import 'presentation/screens/admin/admin_dashboard_screen.dart';
import 'presentation/screens/admin/admin_login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization notice: $e');
  }
  await CatalogService.instance.init();
  await AdminAuthService.instance.init();
  runApp(const AlsiddiqAdminApp());
}

class AlsiddiqAdminApp extends StatelessWidget {
  const AlsiddiqAdminApp({super.key});

  Future<void> _openOfficialStore(String route) async {
    final normalized = (route.isEmpty || route == '/') ? '' : '/#$route';
    final uri = Uri.parse('https://alsadeeq-alsayfi.pages.dev$normalized');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'لوحة إدارة الموقع | ${AppStrings.appTitle}',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [
        Locale('ar', 'SA'),
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: ListenableBuilder(
          listenable: AdminAuthService.instance,
          builder: (context, _) {
            if (!AdminAuthService.instance.isAuthorized) {
              return AdminLoginScreen(
                onOpenStorefront: () => _openOfficialStore('/'),
              );
            }
            return AdminDashboardScreen(
              isStandalone: true,
              onNavigate: _openOfficialStore,
            );
          },
        ),
      ),
    );
  }
}
