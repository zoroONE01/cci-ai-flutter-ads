import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:core_configuration/core_configuration.dart';
import 'package:core/core.dart';
import 'package:core_firebase/core_firebase.dart';

/// Initialize the application
class AppInitializer {
  const AppInitializer._();

  /// Initialize all required services and configurations
  static Future<void> initialize() async {
    // Ensure Flutter binding is initialized
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize environment configuration from dart defines
    EnvironmentConfig.initialize();

    // Initialize Firebase
    // Note: Firebase options should be configured via FlutterFire CLI
    // Run: flutterfire configure
    try {
      await Firebase.initializeApp();
    } on Exception catch (e) {
      debugPrint('Firebase initialization failed: $e');
      // Continue without Firebase if initialization fails
    }

    // Initialize local storage
    final localStorageService = LocalStorageService();
    await localStorageService.init();

    // Set preferred orientations
    await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Configure system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    // Note: Dependency injection is handled by Riverpod providers.
  }
}
