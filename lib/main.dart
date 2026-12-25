import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/services/catalog_service.dart';
import 'data/services/firestore_persistence_helper.dart';
import 'data/services/site_content_service.dart';
import 'presentation/routes/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  CatalogService.instance.seedDefaultsSync();
  SiteContentService.instance.seedDefaultsSync();
  runApp(const AlsiddiqFactoryApp());
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_bootstrapCloudAsync());
  });
}

Future<void> _bootstrapCloudAsync() async {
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
}

class AlsiddiqFactoryApp extends StatelessWidget {
  const AlsiddiqFactoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '${AppStrings.appTitle} | ${AppStrings.appSlogan}',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
      
      // Complete Arabic RTL Localization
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
    );
  }
}
