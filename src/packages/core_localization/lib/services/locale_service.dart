import 'package:flutter/material.dart';

/// Service for managing application locale
abstract class LocaleService {
  /// Get the current locale
  Locale? get currentLocale;

  /// Set the application locale
  Future<void> setLocale(Locale locale);

  /// Get the saved locale from storage
  Future<Locale?> getSavedLocale();

  /// Clear the saved locale
  Future<void> clearLocale();

  /// Get the device locale
  Locale getDeviceLocale();
}
