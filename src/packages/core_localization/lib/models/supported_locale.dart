import 'package:flutter/material.dart';

/// Supported locales in the application
enum SupportedLocale {
  /// English locale
  english(Locale('en'), 'English'),

  /// Vietnamese locale
  vietnamese(Locale('vi'), 'Tiếng Việt');

  const SupportedLocale(this.locale, this.displayName);

  /// The locale value
  final Locale locale;

  /// Display name for the locale
  final String displayName;

  /// Get locale from language code
  static SupportedLocale fromLanguageCode(String languageCode) =>
      SupportedLocale.values.firstWhere(
        (locale) => locale.locale.languageCode == languageCode,
        orElse: () => SupportedLocale.english,
      );

  /// Get locale from Locale object
  static SupportedLocale fromLocale(Locale locale) =>
      fromLanguageCode(locale.languageCode);

  /// Check if the given locale is supported
  static bool isSupported(Locale locale) => SupportedLocale.values.any(
    (supportedLocale) =>
        supportedLocale.locale.languageCode == locale.languageCode,
  );

  /// Get all supported locales
  static List<Locale> get supportedLocales =>
      SupportedLocale.values.map((e) => e.locale).toList();
}
