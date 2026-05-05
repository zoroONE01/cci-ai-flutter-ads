import 'package:shared_preferences/shared_preferences.dart';
import '../exceptions/exceptions.dart';

/// Local storage service using SharedPreferences
class LocalStorageService {
  SharedPreferences? _prefs;

  /// Initialize the storage service
  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to initialize local storage',
        code: 'INIT_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Check if storage is initialized
  bool get isInitialized => _prefs != null;

  void _ensureInitialized() {
    if (!isInitialized) {
      throw const StorageException(
        message: 'Storage not initialized. Call init() first.',
        code: 'NOT_INITIALIZED',
      );
    }
  }

  /// Save a string value
  Future<bool> setString(String key, String value) async {
    _ensureInitialized();
    try {
      return await _prefs!.setString(key, value);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to write data for key: $key',
        code: 'WRITE_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Get a string value
  String? getString(String key) {
    _ensureInitialized();
    try {
      return _prefs!.getString(key);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to read data for key: $key',
        code: 'READ_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Save an integer value
  Future<bool> setInt(String key, int value) async {
    _ensureInitialized();
    try {
      return await _prefs!.setInt(key, value);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to write data for key: $key',
        code: 'WRITE_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Get an integer value
  int? getInt(String key) {
    _ensureInitialized();
    try {
      return _prefs!.getInt(key);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to read data for key: $key',
        code: 'READ_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Save a double value
  Future<bool> setDouble(String key, double value) async {
    _ensureInitialized();
    try {
      return await _prefs!.setDouble(key, value);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to write data for key: $key',
        code: 'WRITE_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Get a double value
  double? getDouble(String key) {
    _ensureInitialized();
    try {
      return _prefs!.getDouble(key);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to read data for key: $key',
        code: 'READ_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Save a boolean value
  Future<bool> setBool(String key, bool value) async {
    _ensureInitialized();
    try {
      return await _prefs!.setBool(key, value);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to write data for key: $key',
        code: 'WRITE_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Get a boolean value
  bool? getBool(String key) {
    _ensureInitialized();
    try {
      return _prefs!.getBool(key);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to read data for key: $key',
        code: 'READ_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Save a list of strings
  Future<bool> setStringList(String key, List<String> value) async {
    _ensureInitialized();
    try {
      return await _prefs!.setStringList(key, value);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to write data for key: $key',
        code: 'WRITE_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Get a list of strings
  List<String>? getStringList(String key) {
    _ensureInitialized();
    try {
      return _prefs!.getStringList(key);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to read data for key: $key',
        code: 'READ_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Check if a key exists
  bool containsKey(String key) {
    _ensureInitialized();
    return _prefs!.containsKey(key);
  }

  /// Remove a value
  Future<bool> remove(String key) async {
    _ensureInitialized();
    try {
      return await _prefs!.remove(key);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to delete data for key: $key',
        code: 'DELETE_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Clear all values
  Future<bool> clear() async {
    _ensureInitialized();
    try {
      return await _prefs!.clear();
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to clear storage',
        code: 'CLEAR_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Get all keys
  Set<String> getKeys() {
    _ensureInitialized();
    return _prefs!.getKeys();
  }

  /// Reload data from storage
  Future<void> reload() async {
    _ensureInitialized();
    try {
      await _prefs!.reload();
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to reload storage',
        code: 'RELOAD_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }
}
