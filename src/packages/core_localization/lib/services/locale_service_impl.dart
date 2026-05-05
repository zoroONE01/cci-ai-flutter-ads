import 'dart:ui';

import 'package:core_localization/models/supported_locale.dart';
import 'package:core_localization/services/locale_service.dart';

/// Implementation of LocaleService that stores locale preference
class LocaleServiceImpl implements LocaleService {
  LocaleServiceImpl({
    required this.saveLocale,
    required this.loadLocale,
    required this.deleteLocale,
  });

  /// Function to save locale to storage
  final Future<void> Function(String languageCode) saveLocale;

  /// Function to load locale from storage
  final Future<String?> Function() loadLocale;

  /// Function to delete locale from storage
  final Future<void> Function() deleteLocale;

  Locale? _currentLocale;

  @override
  Locale? get currentLocale => _currentLocale;

  @override
  Future<void> setLocale(Locale locale) async {
    if (!SupportedLocale.isSupported(locale)) {
      throw ArgumentError('Unsupported locale: ${locale.languageCode}');
    }

    _currentLocale = locale;
    await saveLocale(locale.languageCode);
  }

  @override
  Future<Locale?> getSavedLocale() async {
    try {
      final languageCode = await loadLocale();
      if (languageCode == null || languageCode.isEmpty) {
        return null;
      }

      final supportedLocale = SupportedLocale.fromLanguageCode(languageCode);
      return _currentLocale = supportedLocale.locale;
    } on Exception catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearLocale() async {
    _currentLocale = null;
    await deleteLocale();
  }

  @override
  Locale getDeviceLocale() {
    final deviceLocale = PlatformDispatcher.instance.locale;

    // Check if device locale is supported
    if (SupportedLocale.isSupported(deviceLocale)) {
      return deviceLocale;
    }

    // Default to English if device locale is not supported
    return SupportedLocale.english.locale;
  }
}
