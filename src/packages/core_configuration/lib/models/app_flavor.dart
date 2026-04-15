/// Application flavors/environments
enum AppFlavor {
  /// Development environment
  dev,

  /// Staging environment
  staging,

  /// Production environment
  production;

  /// Whether this is a development flavor
  bool get isDev => this == AppFlavor.dev;

  /// Whether this is a staging flavor
  bool get isStaging => this == AppFlavor.staging;

  /// Whether this is a production flavor
  bool get isProduction => this == AppFlavor.production;

  /// Get flavor name as string
  String get name {
    switch (this) {
      case AppFlavor.dev:
        return 'dev';
      case AppFlavor.staging:
        return 'staging';
      case AppFlavor.production:
        return 'production';
    }
  }

  /// Parse flavor from string
  static AppFlavor fromString(String value) {
    switch (value.toLowerCase()) {
      case 'dev':
      case 'development':
        return AppFlavor.dev;
      case 'staging':
      case 'stg':
        return AppFlavor.staging;
      case 'production':
      case 'prod':
        return AppFlavor.production;
      default:
        throw ArgumentError('Unknown flavor: $value');
    }
  }
}
