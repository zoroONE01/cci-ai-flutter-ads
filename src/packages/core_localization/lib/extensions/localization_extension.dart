import 'package:core_localization/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Extension on BuildContext to easily access localizations
extension LocalizationExtension on BuildContext {
  /// Get the app localizations instance
  ///
  /// Usage: context.l10n.appName
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Get the current locale
  Locale get currentLocale => Localizations.localeOf(this);

  /// Check if the current locale is RTL (Right-to-Left)
  bool get isRTL => Directionality.of(this) == TextDirection.rtl;

  /// Check if the current locale is LTR (Left-to-Right)
  bool get isLTR => !isRTL;
}

/// Extension to get localization delegates
extension LocalizationDelegates on Never {
  /// Get all localization delegates needed for the app
  static List<LocalizationsDelegate<dynamic>> get delegates => [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];
}
