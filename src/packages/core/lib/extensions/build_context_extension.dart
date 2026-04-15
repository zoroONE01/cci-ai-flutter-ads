import 'package:flutter/material.dart';

/// BuildContext extensions for easier access to common Flutter properties
extension BuildContextExtensions on BuildContext {
  // ==================== Theme ====================

  /// Get the current [ThemeData]
  ThemeData get theme => Theme.of(this);

  /// Get the current [TextTheme]
  TextTheme get textTheme => theme.textTheme;

  /// Get the current [ColorScheme]
  ColorScheme get colorScheme => theme.colorScheme;

  /// Get primary color
  Color get primaryColor => colorScheme.primary;

  /// Get secondary color
  Color get secondaryColor => colorScheme.secondary;

  /// Get background color
  Color get backgroundColor => colorScheme.surface;

  /// Get error color
  Color get errorColor => colorScheme.error;

  /// Check if dark mode is enabled
  bool get isDarkMode => theme.brightness == Brightness.dark;

  // ==================== MediaQuery ====================

  /// Get [MediaQueryData]
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// Get screen size
  Size get screenSize => mediaQuery.size;

  /// Get screen width
  double get screenWidth => screenSize.width;

  /// Get screen height
  double get screenHeight => screenSize.height;

  /// Get screen pixel ratio
  double get pixelRatio => mediaQuery.devicePixelRatio;

  /// Get status bar height
  double get statusBarHeight => mediaQuery.padding.top;

  /// Get bottom padding (safe area)
  double get bottomPadding => mediaQuery.padding.bottom;

  /// Get keyboard height
  double get keyboardHeight => mediaQuery.viewInsets.bottom;

  /// Check if keyboard is visible
  bool get isKeyboardVisible => keyboardHeight > 0;

  /// Get text scale factor
  double get textScaleFactor => mediaQuery.textScaler.scale(1.0);

  /// Check if device is in portrait mode
  bool get isPortrait => mediaQuery.orientation == Orientation.portrait;

  /// Check if device is in landscape mode
  bool get isLandscape => mediaQuery.orientation == Orientation.landscape;

  // ==================== Platform & Device ====================

  /// Check if platform is Android
  bool get isAndroid => theme.platform == TargetPlatform.android;

  /// Check if platform is iOS
  bool get isIOS => theme.platform == TargetPlatform.iOS;

  /// Check if platform is macOS
  bool get isMacOS => theme.platform == TargetPlatform.macOS;

  /// Check if platform is Windows
  bool get isWindows => theme.platform == TargetPlatform.windows;

  /// Check if platform is Linux
  bool get isLinux => theme.platform == TargetPlatform.linux;

  /// Check if platform is Fuchsia
  bool get isFuchsia => theme.platform == TargetPlatform.fuchsia;

  /// Check if device is mobile (Android or iOS)
  bool get isMobile => isAndroid || isIOS;

  /// Check if device is desktop (macOS, Windows, or Linux)
  bool get isDesktop => isMacOS || isWindows || isLinux;

  // ==================== Responsive Breakpoints ====================

  /// Check if screen width is small (< 600)
  bool get isSmallScreen => screenWidth < 600;

  /// Check if screen width is medium (600-1024)
  bool get isMediumScreen => screenWidth >= 600 && screenWidth < 1024;

  /// Check if screen width is large (>= 1024)
  bool get isLargeScreen => screenWidth >= 1024;

  /// Check if screen is mobile size (< 600)
  bool get isMobileSize => isSmallScreen;

  /// Check if screen is tablet size (600-1024)
  bool get isTabletSize => isMediumScreen;

  /// Check if screen is desktop size (>= 1024)
  bool get isDesktopSize => isLargeScreen;

  // ==================== Navigation ====================

  /// Get the [NavigatorState]
  NavigatorState get navigator => Navigator.of(this);

  /// Push a new route
  Future<T?> push<T extends Object?>(Route<T> route) {
    return navigator.push<T>(route);
  }

  /// Push a named route
  Future<T?> pushNamed<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) {
    return navigator.pushNamed<T>(routeName, arguments: arguments);
  }

  /// Push replacement route
  Future<T?> pushReplacement<T extends Object?, TO extends Object?>(
    Route<T> route, {
    TO? result,
  }) {
    return navigator.pushReplacement<T, TO>(route, result: result);
  }

  /// Push named replacement route
  Future<T?> pushReplacementNamed<T extends Object?, TO extends Object?>(
    String routeName, {
    TO? result,
    Object? arguments,
  }) {
    return navigator.pushReplacementNamed<T, TO>(
      routeName,
      result: result,
      arguments: arguments,
    );
  }

  /// Push and remove until
  Future<T?> pushAndRemoveUntil<T extends Object?>(
    Route<T> route,
    bool Function(Route<dynamic>) predicate,
  ) {
    return navigator.pushAndRemoveUntil<T>(route, predicate);
  }

  /// Push named and remove until
  Future<T?> pushNamedAndRemoveUntil<T extends Object?>(
    String routeName,
    bool Function(Route<dynamic>) predicate, {
    Object? arguments,
  }) {
    return navigator.pushNamedAndRemoveUntil<T>(
      routeName,
      predicate,
      arguments: arguments,
    );
  }

  /// Pop current route
  void pop<T extends Object?>([T? result]) {
    navigator.pop<T>(result);
  }

  /// Pop until predicate
  void popUntil(bool Function(Route<dynamic>) predicate) {
    navigator.popUntil(predicate);
  }

  /// Check if can pop
  bool get canPop => navigator.canPop();

  /// Pop to root
  void popToRoot() {
    navigator.popUntil((route) => route.isFirst);
  }

  // ==================== Focus ====================

  /// Get the [FocusNode] for this context
  FocusNode? get focusNode => FocusScope.of(this);

  /// Unfocus (dismiss keyboard)
  void unfocus() {
    FocusScope.of(this).unfocus();
  }

  /// Request focus
  void requestFocus([FocusNode? node]) {
    if (node != null) {
      FocusScope.of(this).requestFocus(node);
    } else {
      FocusScope.of(this).requestFocus();
    }
  }

  // ==================== Snackbar & Dialog ====================

  /// Show a [SnackBar]
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    SnackBar snackBar,
  ) {
    return ScaffoldMessenger.of(this).showSnackBar(snackBar);
  }

  /// Show a simple text snackbar
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showTextSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    return showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        action: action,
      ),
    );
  }

  /// Show a dialog
  Future<T?> showDialogBox<T>({
    required Widget Function(BuildContext) builder,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: this,
      barrierDismissible: barrierDismissible,
      builder: builder,
    );
  }

  /// Show a bottom sheet
  Future<T?> showBottomSheetModal<T>({
    required Widget Function(BuildContext) builder,
    bool isDismissible = true,
    bool enableDrag = true,
    Color? backgroundColor,
  }) {
    return showModalBottomSheet<T>(
      context: this,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: backgroundColor,
      builder: builder,
    );
  }

  // ==================== Localization ====================

  /// Get [Locale]
  Locale get locale => Localizations.localeOf(this);

  /// Get language code
  String get languageCode => locale.languageCode;

  /// Get country code
  String? get countryCode => locale.countryCode;
}
