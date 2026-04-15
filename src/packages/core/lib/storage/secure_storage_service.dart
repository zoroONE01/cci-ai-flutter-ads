import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../exceptions/exceptions.dart';

/// Secure storage service for sensitive data
class SecureStorageService {
  final FlutterSecureStorage _secureStorage;

  SecureStorageService({
    AndroidOptions? androidOptions,
    IOSOptions? iosOptions,
    WebOptions? webOptions,
    LinuxOptions? linuxOptions,
    WindowsOptions? windowsOptions,
    MacOsOptions? macOsOptions,
  }) : _secureStorage = FlutterSecureStorage(
          aOptions: androidOptions ?? _defaultAndroidOptions,
          iOptions: iosOptions ?? _defaultIOSOptions,
          webOptions: webOptions ?? _defaultWebOptions,
          lOptions: linuxOptions ?? _defaultLinuxOptions,
          wOptions: windowsOptions ?? _defaultWindowsOptions,
          mOptions: macOsOptions ?? _defaultMacOsOptions,
        );

  static AndroidOptions get _defaultAndroidOptions => const AndroidOptions(
        encryptedSharedPreferences: true,
      );

  static IOSOptions get _defaultIOSOptions => const IOSOptions(
        accessibility: KeychainAccessibility.first_unlock,
      );

  static WebOptions get _defaultWebOptions => const WebOptions();

  static LinuxOptions get _defaultLinuxOptions => const LinuxOptions();

  static WindowsOptions get _defaultWindowsOptions => const WindowsOptions();

  static MacOsOptions get _defaultMacOsOptions => const MacOsOptions();

  /// Write a value to secure storage
  Future<void> write({
    required String key,
    required String value,
  }) async {
    try {
      await _secureStorage.write(key: key, value: value);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to write data for key: $key',
        code: 'WRITE_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Read a value from secure storage
  Future<String?> read({required String key}) async {
    try {
      return await _secureStorage.read(key: key);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to read data for key: $key',
        code: 'READ_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Delete a value from secure storage
  Future<void> delete({required String key}) async {
    try {
      await _secureStorage.delete(key: key);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to delete data for key: $key',
        code: 'DELETE_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Delete all values from secure storage
  Future<void> deleteAll() async {
    try {
      await _secureStorage.deleteAll();
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to delete all secure storage data',
        code: 'DELETE_ALL_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Check if a key exists in secure storage
  Future<bool> containsKey({required String key}) async {
    try {
      return await _secureStorage.containsKey(key: key);
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to read data for key: $key',
        code: 'READ_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Read all values from secure storage
  Future<Map<String, String>> readAll() async {
    try {
      return await _secureStorage.readAll();
    } catch (e, stackTrace) {
      throw StorageException(
        message: 'Failed to read all secure storage data',
        code: 'READ_ALL_ERROR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }
}
