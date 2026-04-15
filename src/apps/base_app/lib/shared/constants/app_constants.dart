/// Application-wide constants
class AppConstants {
  const AppConstants._();

  /// Application name
  static const String appName = 'Base App';

  /// Splash screen duration in milliseconds
  static const int splashDuration = 2000;

  /// API timeout durations
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;

  /// Storage keys
  static const String isFirstLaunch = 'is_first_launch';
  static const String userToken = 'user_token';
  static const String userId = 'user_id';
}
