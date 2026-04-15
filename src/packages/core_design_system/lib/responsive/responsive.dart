import 'package:flutter/widgets.dart';

/// Screen breakpoints for responsive design
class ScreenBreakpoints {
  const ScreenBreakpoints._();

  /// Mobile breakpoint (< 600)
  static const double mobile = 600;

  /// Tablet breakpoint (600-1024)
  static const double tablet = 1024;

  /// Desktop breakpoint (>= 1024)
  static const double desktop = 1024;

  /// Large desktop breakpoint (>= 1440)
  static const double largeDesktop = 1440;
}

/// Screen type enum
enum ScreenType {
  mobile,
  tablet,
  desktop,
  largeDesktop,
}

/// Responsive utility class for adaptive layouts
class Responsive {
  const Responsive._();

  /// Get current screen width
  static double width(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Get current screen height
  static double height(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// Get screen type based on width
  static ScreenType getScreenType(BuildContext context) {
    final width = Responsive.width(context);

    if (width >= ScreenBreakpoints.largeDesktop) {
      return ScreenType.largeDesktop;
    } else if (width >= ScreenBreakpoints.desktop) {
      return ScreenType.desktop;
    } else if (width >= ScreenBreakpoints.tablet) {
      return ScreenType.tablet;
    } else {
      return ScreenType.mobile;
    }
  }

  /// Check if mobile screen
  static bool isMobile(BuildContext context) {
    return width(context) < ScreenBreakpoints.mobile;
  }

  /// Check if tablet screen
  static bool isTablet(BuildContext context) {
    final w = width(context);
    return w >= ScreenBreakpoints.mobile && w < ScreenBreakpoints.desktop;
  }

  /// Check if desktop screen
  static bool isDesktop(BuildContext context) {
    return width(context) >= ScreenBreakpoints.desktop;
  }

  /// Check if large desktop screen
  static bool isLargeDesktop(BuildContext context) {
    return width(context) >= ScreenBreakpoints.largeDesktop;
  }

  /// Get value based on screen type
  static T valueWhen<T>({
    required BuildContext context,
    required T mobile,
    T? tablet,
    T? desktop,
    T? largeDesktop,
  }) {
    final screenType = getScreenType(context);

    switch (screenType) {
      case ScreenType.mobile:
        return mobile;
      case ScreenType.tablet:
        return tablet ?? mobile;
      case ScreenType.desktop:
        return desktop ?? tablet ?? mobile;
      case ScreenType.largeDesktop:
        return largeDesktop ?? desktop ?? tablet ?? mobile;
    }
  }

  /// Get responsive value with custom breakpoints
  static T responsiveValue<T>({
    required BuildContext context,
    required T defaultValue,
    T? mobile,
    T? tablet,
    T? desktop,
  }) {
    final w = width(context);

    if (w >= ScreenBreakpoints.desktop && desktop != null) {
      return desktop;
    } else if (w >= ScreenBreakpoints.mobile && tablet != null) {
      return tablet;
    } else if (mobile != null) {
      return mobile;
    }

    return defaultValue;
  }

  /// Calculate responsive font size
  static double fontSize(
    BuildContext context,
    double baseSize, {
    double? mobileSize,
    double? tabletSize,
    double? desktopSize,
  }) {
    return valueWhen<double>(
      context: context,
      mobile: mobileSize ?? baseSize,
      tablet: tabletSize ?? baseSize,
      desktop: desktopSize ?? baseSize,
    );
  }

  /// Calculate responsive spacing
  static double spacing(
    BuildContext context,
    double baseSpacing, {
    double? mobileSpacing,
    double? tabletSpacing,
    double? desktopSpacing,
  }) {
    return valueWhen<double>(
      context: context,
      mobile: mobileSpacing ?? baseSpacing,
      tablet: tabletSpacing ?? baseSpacing,
      desktop: desktopSpacing ?? baseSpacing,
    );
  }

  /// Get number of columns for grid
  static int columns(
    BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 3,
    int largeDesktop = 4,
  }) {
    return valueWhen<int>(
      context: context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }

  /// Get max content width
  static double maxContentWidth(BuildContext context) {
    return valueWhen<double>(
      context: context,
      mobile: double.infinity,
      tablet: 768,
      desktop: 1024,
      largeDesktop: 1280,
    );
  }

  /// Get horizontal padding based on screen size
  static double horizontalPadding(BuildContext context) {
    return valueWhen<double>(
      context: context,
      mobile: 16,
      tablet: 24,
      desktop: 32,
      largeDesktop: 48,
    );
  }

  /// Get vertical padding based on screen size
  static double verticalPadding(BuildContext context) {
    return valueWhen<double>(
      context: context,
      mobile: 16,
      tablet: 24,
      desktop: 32,
      largeDesktop: 40,
    );
  }
}

/// Extension on BuildContext for easier responsive access
extension ResponsiveContext on BuildContext {
  /// Get responsive utilities
  Responsive get responsive => const Responsive._();

  /// Get screen type
  ScreenType get screenType => Responsive.getScreenType(this);

  /// Check if mobile
  bool get isMobile => Responsive.isMobile(this);

  /// Check if tablet
  bool get isTablet => Responsive.isTablet(this);

  /// Check if desktop
  bool get isDesktop => Responsive.isDesktop(this);

  /// Check if large desktop
  bool get isLargeDesktop => Responsive.isLargeDesktop(this);

  /// Get screen width
  double get screenWidth => Responsive.width(this);

  /// Get screen height
  double get screenHeight => Responsive.height(this);

  /// Get value based on screen type
  T valueWhen<T>({
    required T mobile,
    T? tablet,
    T? desktop,
    T? largeDesktop,
  }) {
    return Responsive.valueWhen<T>(
      context: this,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }

  /// Get responsive value
  T responsiveValue<T>({
    required T defaultValue,
    T? mobile,
    T? tablet,
    T? desktop,
  }) {
    return Responsive.responsiveValue<T>(
      context: this,
      defaultValue: defaultValue,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }
}
