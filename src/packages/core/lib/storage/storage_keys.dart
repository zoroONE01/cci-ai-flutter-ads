/// Storage keys constants
class StorageKeys {
  StorageKeys._();

  // Authentication
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userEmail = 'user_email';

  // User Preferences
  static const String theme = 'theme';
  static const String language = 'language';
  static const String isFirstLaunch = 'is_first_launch';
  static const String onboardingCompleted = 'onboarding_completed';

  // App Settings
  static const String notificationsEnabled = 'notifications_enabled';
  static const String biometricEnabled = 'biometric_enabled';
  static const String autoLoginEnabled = 'auto_login_enabled';

  // Cache
  static const String cacheVersion = 'cache_version';
  static const String lastSyncTime = 'last_sync_time';
}
