// ignore_for_file: do_not_use_environment, avoid_redundant_argument_values

import 'package:core_configuration/models/app_flavor.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Environment configuration containing all app-wide settings
@immutable
class EnvironmentConfig extends Equatable {
  const EnvironmentConfig({
    required this.flavor,
    required this.apiBaseUrl,
    required this.appName,
    this.enableLogging = false,
    this.apiTimeout = 30,
    this.enableAnalytics = true,
    this.enableCrashlytics = true,
  });

  /// Create from --dart-define-from-file values
  factory EnvironmentConfig.fromDefines() {
    // Get flavor from dart-define, default to dev
    const flavorName = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
    final flavor = AppFlavor.values.firstWhere(
      (e) => e.name == flavorName,
      orElse: () => AppFlavor.dev,
    );

    return EnvironmentConfig(
      flavor: flavor,
      apiBaseUrl: const String.fromEnvironment(
        'apiBaseUrl',
        defaultValue: '',
      ),
      appName: const String.fromEnvironment(
        'appName',
        defaultValue: 'Base App',
      ),
      enableLogging: const bool.fromEnvironment(
        'enableLogging',
        defaultValue: false,
      ),
      apiTimeout: const int.fromEnvironment(
        'apiTimeout',
        defaultValue: 30,
      ),
      enableAnalytics: const bool.fromEnvironment(
        'enableAnalytics',
        defaultValue: true,
      ),
      enableCrashlytics: const bool.fromEnvironment(
        'enableCrashlytics',
        defaultValue: true,
      ),
    );
  }

  /// Current app flavor
  final AppFlavor flavor;

  /// API base URL
  final String apiBaseUrl;

  /// Application name
  final String appName;

  /// Enable debug logging
  final bool enableLogging;

  /// API timeout in seconds
  final int apiTimeout;

  /// Enable analytics
  final bool enableAnalytics;

  /// Enable crashlytics
  final bool enableCrashlytics;

  /// Current environment config instance
  static late EnvironmentConfig _instance;

  /// Get current environment config
  static EnvironmentConfig get current => _instance;

  /// Initialize environment configuration from dart defines
  static void initialize() {
    _instance = EnvironmentConfig.fromDefines();
  }

  /// Convert to JSON map
  Map<String, dynamic> toJson() => <String, dynamic>{
        'flavor': flavor.name,
        'apiBaseUrl': apiBaseUrl,
        'appName': appName,
        'enableLogging': enableLogging,
        'apiTimeout': apiTimeout,
        'enableAnalytics': enableAnalytics,
        'enableCrashlytics': enableCrashlytics,
      };

  @override
  List<Object?> get props => <Object?>[
        flavor,
        apiBaseUrl,
        appName,
        enableLogging,
        apiTimeout,
        enableAnalytics,
        enableCrashlytics,
      ];

  @override
  bool get stringify => true;
}
