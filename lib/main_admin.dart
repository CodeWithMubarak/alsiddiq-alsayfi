import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/services/admin_auth_service.dart';
import 'data/services/catalog_service.dart';
import 'data/services/firestore_persistence_helper.dart';
import 'data/services/site_content_service.dart';
import 'firebase_options.dart';
import 'presentation/screens/admin/admin_dashboard_screen.dart';
import 'presentation/screens/admin/admin_login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    configureFirestorePersistenceSafely();
  } catch (e) {
    debugPrint('Firebase initialization notice: $e');
  }
  await Future.wait([
    CatalogService.instance.init(),
    SiteContentService.instance.init(),
  ]);
  await AdminAuthService.instance.init();
  runApp(const AlsiddiqAdminApp());
}

class AlsiddiqAdminApp extends StatefulWidget {
  const AlsiddiqAdminApp({super.key});

  @override
  State<AlsiddiqAdminApp> createState() => _AlsiddiqAdminAppState();
}

class _AlsiddiqAdminAppState extends State<AlsiddiqAdminApp> {
  final GlobalKey<NavigatorState> _navigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'adminNavigator');

  @override
  void initState() {
    super.initState();
    AdminAuthService.instance.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    AdminAuthService.instance.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    // Immediately dismiss any open modal dialogs/sub-routes if session ends
    if (!AdminAuthService.instance.isAuthorized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigatorKey.currentState?.popUntil((route) => route.isFirst);
      });
    }
  }

  Future<void> _openOfficialStore(String route) async {
    final normalized = (route.isEmpty || route == '/') ? '' : '/#$route';
    final uri = Uri.parse('https://alsadeeq-alsayfi.pages.dev$normalized');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildAuthGate() {
    return Directionality(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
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
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (_) => _buildAuthGate(),
      ),
      onUnknownRoute: (_) => MaterialPageRoute<void>(
        builder: (_) => _buildAuthGate(),
      ),
      home: _buildAuthGate(),
    );
  }
}
