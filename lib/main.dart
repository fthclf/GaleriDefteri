import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'firebase_options.dart';
import 'features/authentication/presentation/screens/auth_wrapper.dart';
import 'features/dashboard/presentation/screens/main_navigation_screen.dart';
import 'core/constants/design_system.dart';
import 'core/local_storage/local_storage_service.dart';
import 'core/services/cache_service.dart';
import 'core/services/image_compression_service.dart';
import 'debug_sms_test.dart';
import 'debug_sms_bypass.dart';
import 'firebase_auth_check.dart';
import 'advanced_sms_debug.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize Hive and local storage
  await Hive.initFlutter();
  await LocalStorageService.init();
  
  // Initialize cache service
  await CacheService.init();
  
  // Clean up temporary images on startup
  await ImageCompressionService.cleanupTempImages();
  
  runApp(
    const ProviderScope(
      child: GaleriProApp(),
    ),
  );
}

class GaleriProApp extends StatelessWidget {
  const GaleriProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Galeri Pro',
      theme: MobileTheme.lightTheme,
      home: const AuthWrapper(
        authenticatedChild: MainNavigationScreen(),
      ),
      routes: {
        '/dashboard': (context) => const MainNavigationScreen(),
        '/debug-sms': (context) => const DebugSMSTest(),
        '/debug-bypass': (context) => const DebugSMSBypass(),
        '/firebase-check': (context) => const FirebaseAuthCheck(),
        '/advanced-debug': (context) => const AdvancedSMSDebug(),
      },
    );
  }
}