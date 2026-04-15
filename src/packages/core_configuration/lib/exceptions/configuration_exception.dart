import 'package:core/core.dart';

/// Exception thrown when configuration operations fail
class ConfigurationException extends AppException {
  const ConfigurationException({
    required super.message,
    super.code,
    super.stackTrace,
  });

  /// Exception for missing configuration keys
  const ConfigurationException.missingKey(String key)
      : super(
          message: 'Configuration key not found: $key',
          code: 'MISSING_CONFIG_KEY',
        );

  /// Exception for invalid configuration values
  const ConfigurationException.invalidValue(String key, String value)
      : super(
          message: 'Invalid configuration value for $key: $value',
          code: 'INVALID_CONFIG_VALUE',
        );

  /// Exception for remote config failures
  const ConfigurationException.remoteConfigFailed(String reason)
      : super(
          message: 'Remote config operation failed: $reason',
          code: 'REMOTE_CONFIG_FAILED',
        );
}
