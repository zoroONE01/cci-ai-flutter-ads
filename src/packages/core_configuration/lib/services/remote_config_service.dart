import 'package:core/core.dart';
import 'package:core_configuration/exceptions/configuration_exception.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

/// Service for managing Firebase Remote Config
class RemoteConfigService {
  late final FirebaseRemoteConfig _remoteConfig;
  bool _initialized = false;

  /// Initialize remote config with default settings
  Future<void> initialize({
    Duration fetchTimeout = const Duration(seconds: 10),
    Duration minimumFetchInterval = const Duration(hours: 1),
    Map<String, dynamic>? defaults,
  }) async {
    try {
      _remoteConfig = FirebaseRemoteConfig.instance;

      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: fetchTimeout,
          minimumFetchInterval: minimumFetchInterval,
        ),
      );

      if (defaults != null) {
        await _remoteConfig.setDefaults(defaults);
      }

      await fetchAndActivate();
      _initialized = true;

      logger.info('Remote config initialized successfully');
    } catch (e, stackTrace) {
      logger.error('Failed to initialize remote config', e, stackTrace);
      throw ConfigurationException.remoteConfigFailed(e.toString());
    }
  }

  /// Fetch and activate remote config
  Future<bool> fetchAndActivate() async {
    _ensureInitialized();
    try {
      final activated = await _remoteConfig.fetchAndActivate();
      logger.info('Remote config fetch and activate: $activated');
      return activated;
    } on Exception catch (e, stackTrace) {
      logger.error('Failed to fetch and activate remote config', e, stackTrace);
      return false;
    }
  }

  /// Get string value from remote config
  String getString(String key) {
    _ensureInitialized();
    try {
      return _remoteConfig.getString(key);
    } on Exception catch (e, stackTrace) {
      logger.warning(
        'Failed to get string config for key: $key',
        e,
        stackTrace,
      );
      return '';
    }
  }

  /// Get int value from remote config
  int getInt(String key) {
    _ensureInitialized();
    try {
      return _remoteConfig.getInt(key);
    } on Exception catch (e, stackTrace) {
      logger.warning(
        'Failed to get int config for key: $key',
        e,
        stackTrace,
      );
      return 0;
    }
  }

  /// Get double value from remote config
  double getDouble(String key) {
    _ensureInitialized();
    try {
      return _remoteConfig.getDouble(key);
    } on Exception catch (e, stackTrace) {
      logger.warning(
        'Failed to get double config for key: $key',
        e,
        stackTrace,
      );
      return 0;
    }
  }

  /// Get bool value from remote config
  bool getBool(String key) {
    _ensureInitialized();
    try {
      return _remoteConfig.getBool(key);
    } on Exception catch (e, stackTrace) {
      logger.warning('Failed to get bool config for key: $key', e, stackTrace);
      return false;
    }
  }

  /// Get all config values
  Map<String, dynamic> getAll() {
    _ensureInitialized();
    final all = <String, dynamic>{};
    for (final key in _remoteConfig.getAll().keys) {
      all[key] = _remoteConfig.getValue(key).asString();
    }
    return all;
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw const ConfigurationException(
        message:
            'RemoteConfigService not initialized. Call initialize() first.',
        code: 'NOT_INITIALIZED',
      );
    }
  }
}
